#!/usr/bin/env bash
# Run in a disposable checkout. A release must never fall back to a test key.
set -euo pipefail
umask 077
mode=${1:?expected check or release}
tag=${2:-}
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
version=$(python3 ci/ciq.py --tag "$tag")
case "$mode" in
  check)
    openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:4096 2>"$work/keygen.log" |
      openssl pkcs8 -topk8 -nocrypt -outform DER -out "$work/key.der"
    ;;
  release)
    : "${tag:?release requires a version tag}"
    : "${CIQ_DEVELOPER_KEY_BASE64:?Set CIQ_DEVELOPER_KEY_BASE64 in the garmin-release environment}"
    printf '%s' "$CIQ_DEVELOPER_KEY_BASE64" | base64 --decode > "$work/key.der"
    unset CIQ_DEVELOPER_KEY_BASE64
    openssl rsa -inform DER -in "$work/key.der" -check -noout
    ;;
  *) exit 2 ;;
esac
openssl pkey -inform DER -in "$work/key.der" -pubout -outform DER -out "$work/public.der"
mkdir -p bin
# -e builds every product and hardware variant from the manifest.
monkeyc -f monkey.jungle -e -r -o bin/MyTime.iq -y "$work/key.der"
7z x -bd -y -o"$work/unpacked" bin/MyTime.iq > /dev/null
cmp "$work/public.der" "$work/unpacked/dev_key.pub"
openssl dgst -sha256 -keyform DER -verify "$work/public.der" \
  -signature "$work/unpacked/manifest.sig2" "$work/unpacked/manifest.xml"
python3 ci/ciq.py --verify "$work/unpacked"

if [[ "$mode" == release ]]; then
  mkdir dist
  mv bin/MyTime.iq "dist/MyTime-$version.iq"
  (cd dist && sha256sum "MyTime-$version.iq" > "MyTime-$version.iq.sha256")
else
  for device in fenix6s fenix6 fenix6xpro; do
    monkeyc -f monkey.jungle -d "$device" -t -o "bin/$device.prg" -y "$work/key.der"
  done
fi
