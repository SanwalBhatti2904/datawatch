# DataWatch

DataWatch is an open-source Android network monitor built with Flutter and
Kotlin. It measures device-wide network activity, shows usage estimates, and
runs an optional internet speed test. Measurements and settings are stored
locally on the device.

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

- **Source:** <https://github.com/SanwalBhatti2904/datawatch>
- **License:** [MIT](LICENSE) · [GitHub license page](https://github.com/SanwalBhatti2904/datawatch/blob/main/LICENSE)
- **Privacy policy:** [PRIVACY.md](https://github.com/SanwalBhatti2904/datawatch/blob/main/PRIVACY.md)

## Features

- Current connection type and Android connectivity validation.
- Live device-wide download and upload rates.
- Live usage estimate for today, with Wi-Fi and mobile splits.
- Optional local usage history, daily/weekly/monthly reports, and allowance
  tracking.
- Internet speed test for HTTP latency, jitter, download, and upload against
  Cloudflare's public speed-test endpoint.
- PDF/CSV export and background monitoring through a permission-gated
  notification.
- Live network readings are shown in the app and notification; DataWatch has
  no Android home-screen widget system.
- Light, dark, and system themes.
- No account, ads, analytics SDK, or DataWatch-operated cloud storage.

## Measurement and privacy notes

- Traffic uses Android `TrafficStats` counters. They measure device-wide
  traffic, not traffic for DataWatch alone or carrier billing usage. Android
  or the device manufacturer may make counters unavailable; counters reset
  when the phone reboots.
- The Wi-Fi total is derived from total traffic minus mobile traffic. It is an
  estimate, not a carrier statement.
- Live usage is based on current counters. Historical charts require
  monitoring to have saved snapshots; DataWatch cannot reconstruct periods
  before tracking began.
- Speed tests contact `speed.cloudflare.com` only when the user starts a
  test. A test transfers network data and can affect a metered plan.
- Latency is an HTTP round-trip measurement, not ICMP ping. Packet loss is
  not measured.
- Settings, usage history, and exported reports are stored in a private
  app-local `DataWatch` folder; live monitor counters use app-private Android
  preferences. Android removes this private data when the app is uninstalled.
  Exporting invokes Android's share flow; the user chooses whether and where
  to share.
- On a fresh install, monitoring defaults on and Android notification
  permission is requested for the persistent background notification. The
  app can still show foreground readings if notification permission is denied;
  background monitoring may stop updating.
- Traffic counter access itself does not require Android's special
  Usage Access permission or broad shared-storage permission.

See the full [privacy policy](PRIVACY.md).

## Install and run from source

### Requirements

- Flutter 3.50 or newer.
- JDK 17 or newer (JDK 21 has been used for this project).
- Android SDK Platform 35 or newer.
- Android NDK `28.2.13676358`.
- An Android phone with Developer options and USB debugging enabled, or an
  Android emulator.

### Setup

```bash
git clone https://github.com/SanwalBhatti2904/datawatch.git
cd datawatch
flutter doctor -v
flutter pub get
flutter devices
```

Connect and authorize your phone, then run the device ID shown by
`flutter devices`:

```bash
flutter run -d <device-id>
```

For a low-memory computer, limit Gradle to two workers:

```bash
GRADLE_OPTS="-Dorg.gradle.workers.max=2 -Dorg.gradle.parallel=false" \
flutter run -d <device-id> --debug --no-pub
```

The first Android build may take several minutes while Gradle downloads
dependencies. Keep the terminal open; press `r` there for Flutter hot reload.
Build-runner generation is generally unnecessary for a fresh checkout because
generated Drift sources are checked in. If you change database table
definitions, regenerate them with:

```bash
dart run build_runner build
```

More detail is in [INSTALLATION.md](INSTALLATION.md).

## Tests and analysis

```bash
flutter test
flutter analyze
```

The current test suite passes. The analyzer reports informational lint
findings (including existing Flutter API deprecations); see
[docs/TESTING_REPORT.md](docs/TESTING_REPORT.md) for the latest recorded
results.

## Build a release

Release APKs and Play Store App Bundles require a private signing keystore.
Do not use or publish a debug-signed APK as a production release. Follow
[docs/ANDROID_RELEASE.md](docs/ANDROID_RELEASE.md) to create and protect the
key, configure local signing, build an APK for direct installation, or build
an AAB for Google Play.

The current Android application ID is `dev.datawatch.datawatch`; choose the
permanent ID before the first Play Store upload. See
[docs/KNOWN_LIMITATIONS.md](docs/KNOWN_LIMITATIONS.md) for behavior and
measurement limitations.

## Project layout

```text
lib/app/                 App theme and routing
lib/core/                Database, persistence, and utilities
lib/features/             Dashboard, usage, speed test, reports, settings
lib/services/             Connectivity, traffic, usage, speed test, reports
lib/shared/               Models, export helpers, shared widgets
android/app/src/main/     Android manifest, Kotlin bridges, and icons
test/                     Unit and widget tests
docs/                     Architecture, setup, test, limitation, release guides
```

## Contributing

Issues and pull requests are welcome. Please run `flutter test` and
`flutter analyze` before submitting changes. Never include keystores,
passwords, `android/key.properties`, local SDK paths, user databases, APKs,
or AABs in a commit. The project is distributed under the [MIT License](LICENSE).
