# MyTime Watch Face for Garmin ConnectIQ



Mintenance version of MyTime Gamin watch face originally developed by mfanki.

## GitHub builds and releases

The [Connect IQ workflow](https://github.com/holubp/Connect-IQ-MyTime/actions/workflows/connect-iq.yml)
checks pushes, pull requests and manual runs. It validates XML and packaging,
runs any Node.js regression tests under `tests/`, and exports the watch face for
every hardware variant in `manifest.xml` using a disposable key. The simulator
runs Monkey C tests on `fenix6s`, `fenix6` and `fenix6xpro` to cover 240, 260
and 280 pixel displays. These tests check layout selection and clock hand
coordinates. Check appearance, memory use and battery performance on a watch.

The SDK and device archive are pinned by SHA-256 in `ci/sdk.sh`. To run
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
   tag for it. Manual workflow runs only perform verification.
2. After verification passes, inspect the tagged source, build scripts and
   workflow before approving the `garmin-release` deployment. Signing fails
   if the key is missing or invalid.
3. Download the versioned `.iq` and its `.sha256` file from
   [GitHub Releases](https://github.com/holubp/Connect-IQ-MyTime/releases).
   Run `sha256sum -c MyTime-*.iq.sha256` in the download directory and upload
   the verified package to the existing MyTime listing in the
   [Garmin developer dashboard](https://apps-developer.garmin.com/developer/dashboard).
   Store submission remains manual.
