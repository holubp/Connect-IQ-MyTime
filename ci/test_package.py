import json
import shutil
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from xml.etree import ElementTree as ET

import ciq


class PackageTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.manifest = self.root / "manifest.xml"
        shutil.copyfile("manifest.xml", self.manifest)
        self.before = self.manifest.read_bytes()
        self.version = ET.parse(self.manifest).getroot()[0].attrib["version"]

    def test_check_does_not_change_version(self):
        self.assertEqual(ciq.prepare(self.root, ""), self.version)
        self.assertEqual(self.manifest.read_bytes(), self.before)

    def test_tag_changes_only_application_version(self):
        self.assertEqual(ciq.prepare(self.root, "v6.2.13"), "6.2.13")
        self.assertEqual(self.manifest.read_bytes(), self.before.replace(
            f'version="{self.version}"'.encode(), b'version="6.2.13"'))

    def test_reject_bad_tags(self):
        for tag in ("v5.5", "5.5.3", "v5.5.3-rc1", "v05.5.3", "v1.2.3/extra", "v1.2.3\n"):
            with self.subTest(tag=tag), self.assertRaises(ValueError):
                ciq.prepare(self.root, tag)
        self.assertEqual(self.manifest.read_bytes(), self.before)

    def test_reject_unexpected_app(self):
        for original in (b"98535af6", b"MyTimeApp", b"watchface"):
            self.manifest.write_bytes(self.before.replace(original, b"wrong"))
            with self.subTest(original=original), self.assertRaises(ValueError):
                ciq.prepare(self.root, "v5.5.3")

    def test_verify_complete_export_and_reject_bad_variants(self):
        # Model a device with two hardware variants and no actual Garmin keys.
        profile = self.root / ".Garmin/ConnectIQ/Devices/fenix6"
        profile.mkdir(parents=True)
        (profile / "compiler.json").write_text(json.dumps({
            "partNumbers": [{"number": "A"}, {"number": "B"}]}))
        out = self.root / "export"
        out.mkdir()
        (out / "face.prg").write_bytes(b"program")
        (out / "settings.json").write_bytes(b"{}")
        tree = ET.parse(self.manifest)
        products = tree.find(".//{*}products")
        products.clear()
        ET.SubElement(products, "product", id="fenix6")
        tree.write(self.manifest)
        with patch.object(Path, "home", return_value=self.root):
            for parts in (["A", "B"], [], ["A"], ["A", "C"], ["A", "B", "A"]):
                products.clear()
                for part in parts:
                    ET.SubElement(products, "product", partNumber=part, sig2="signed",
                                  filename="face.prg", settings="settings.json")
                tree.write(out / "manifest.xml")
                if parts == ["A", "B"]:
                    ciq.verify(self.root, out)
                    for key in ("sig2", "filename", "settings"):
                        value = products[0].attrib.pop(key)
                        tree.write(out / "manifest.xml")
                        with self.subTest(missing=key), self.assertRaises(ValueError):
                            ciq.verify(self.root, out)
                        products[0].set(key, value)
                else:
                    with self.subTest(parts=parts), self.assertRaises(ValueError):
                        ciq.verify(self.root, out)
