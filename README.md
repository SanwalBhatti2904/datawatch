# DataWatch

Privacy-first Android network monitor built with Flutter and Kotlin. It
shows device-wide traffic rates and usage, runs optional internet speed
tests, and stores measurements locally on the device.

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

**Project:** https://github.com/SanwalBhatti2904/datawatch

**License:** [MIT License](https://opensource.org/license/mit/)
([project copy](LICENSE),
[GitHub](https://github.com/SanwalBhatti2904/datawatch/blob/main/LICENSE))

**Privacy policy:** [PRIVACY.md](https://github.com/SanwalBhatti2904/datawatch/blob/main/PRIVACY.md)

## Features
- Live device-wide download/upload rate and connectivity status.
- Today’s usage and historical usage snapshots with Wi-Fi/mobile split.
- Speed tests against Cloudflare, with HTTP latency, jitter, download, and upload measurements.
- Local reports, CSV/PDF export, Android home-screen widgets, and optional foreground notification.
- No account, advertising, analytics SDK, or cloud storage.

## Build and test

Requires Flutter 3.50+, JDK 17 or newer, Android SDK 35+, and Android NDK
28.2.13676358. With an Android device connected:

```bash
flutter pub get
dart run build_runner build
flutter run -d <device-id>
```

Run the test suite with `flutter test`. For release signing and APK/AAB
instructions, see [docs/ANDROID_RELEASE.md](docs/ANDROID_RELEASE.md).

## Measurement notes

Traffic readings use Android device-wide `TrafficStats` counters, not
carrier billing records or per-app traffic. The counters reset on reboot.
Historical usage starts only after monitoring has recorded snapshots.
Speed-test measurements transfer data to Cloudflare when explicitly
started. See the [privacy policy](PRIVACY.md).
