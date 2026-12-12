# MyTime Watch Face for Garmin ConnectIQ



Maintenance version of the MyTime Garmin watch face originally developed by mfanki.

## Testing on a fenix 7X Pro

The [GitHub prereleases](https://github.com/holubp/Connect-IQ-MyTime/releases)
include a USB test build for the fēnix 7X Pro (`fenix7xpro`, part `006-B4376-00`).

1. Download the `.prg`, its `.prg.debug.xml` and `SHA256SUMS` from the same
   prerelease. Verify both files with `sha256sum -c SHA256SUMS`.
2. Connect the watch by USB. Copy **only the .prg** to `GARMIN/APPS`, keeping
   its filename. Eject the watch and select **MyTime** in the watch face menu.
   Keep the companion XML on your computer for crash diagnosis.
3. Check that the time remains visible without sensor data. Try sleep and
   wake, Do Not Disturb, disconnecting the phone and reconnecting it.
   The build ships with empty service keys. Online weather and elevation
   depend on your settings. See the [test checklist](tests/README.md).
4. If the watch face crashes, save `GARMIN/APPS/LOGS/CIQ_LOG.YML` and
   `CIQ_LOG.BAK` promptly if present. Share the relevant MyTime entries
   privately with the tag, installation method, firmware, filename, time and
   what you were doing. Remove credentials, locations and unrelated entries.

Use the matching companion XML for USB builds. For store builds, use the
hardware-specific `debug.xml` from the exact signed `.iq` that was uploaded.
For example, the 7X Pro map is `006-B4376-00/debug.xml`. Keep track of the
GitHub tag because Garmin uses a numeric version (`5.5.3` for `v5.5.3-rc.1`).

## GitHub builds and releases

The [Connect IQ workflow](https://github.com/holubp/Connect-IQ-MyTime/actions/workflows/connect-iq.yml)
checks pushes, pull requests and manual runs. It validates XML and packaging,
runs the Node.js regression tests under `tests/`, and exports the watch face for
every hardware variant in `manifest.xml` using a disposable key. The simulator
runs Monkey C tests on `fenix6s`, `fenix6`, `fenix6xpro` and `fenix7xpro` to
cover 240, 260 and 280 pixel displays. These tests check layout selection
and clock hand coordinates. It then starts the 7X Pro USB build and saves a
screenshot. Check appearance, memory use and battery performance on a watch.

The SDK and device archive are pinned by SHA-256 in `ci/sdk.sh`. The simulator
also needs the device fonts. `ci/fonts.sh` extracts only the required fēnix
bitmap fonts from a pinned [Connect IQ tester](https://github.com/matco/connectiq-tester)
layer. The signing job does not use this layer. To run
the package checks locally, use `python3 -B -m unittest discover -s ci -v`.
Run `ci/export.sh` only in a disposable checkout. A version tag changes
the application version in that checkout.

### Configure signing once

Keep the original unencrypted DER developer key for the MyTime listing
outside the repository and retain a backup. Set `CIQ_DEVELOPER_KEY_BASE64`
as an environment secret in `garmin-release`. From a trusted shell with
GitHub CLI authenticated, set `DEVELOPER_KEY` to the local path and run

```sh
openssl rsa -inform DER -in "$DEVELOPER_KEY" -noout -check &&
  openssl base64 -A -in "$DEVELOPER_KEY" |
  gh secret set CIQ_DEVELOPER_KEY_BASE64 --env garmin-release --repo holubp/Connect-IQ-MyTime
```

### Release a version

1. Choose a verified commit on `main` and push a new `vMAJOR.MINOR.PATCH`
   tag for it. Append `-rc.1`, `-rc.2`, etc. for a GitHub prerelease with
   the 7X Pro USB build and its symbols. Manual runs only perform verification.
2. After verification passes, inspect the tagged source, build scripts and
   workflow before approving the `garmin-release` deployment. Signing fails
   if the key is missing or invalid.
3. Download the versioned `.iq` and its `.sha256` file from
   [GitHub Releases](https://github.com/holubp/Connect-IQ-MyTime/releases).
   Run `sha256sum -c MyTime-*.iq.sha256` in the download directory. After
   testing and approval, upload the verified package to the existing MyTime listing in the
   [Garmin developer dashboard](https://apps-developer.garmin.com/developer/dashboard).
   Store submission remains manual.
