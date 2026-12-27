# DataWatch — Privacy-First Internet & Network Monitor

Android app (Flutter + Kotlin) measuring live network traffic, internet
speed, and data usage — all locally, no account, no cloud.

## Status
See docs/TESTING_REPORT.md and docs/KNOWN_LIMITATIONS.md.

## Features
- Live download/upload rate from Android TrafficStats counters
- Real internet speed test (Cloudflare endpoints) with latency/jitter
- Daily/weekly/monthly usage from stored snapshots (Drift/SQLite)
- Weekly & monthly reports with PDF/CSV export
- Persistent monitoring notification (foreground service)
- Home-screen widgets (3 sizes)
- Device info; light/dark/system themes

## Build
Requires: Flutter 3.50+, JDK 17+, Android SDK 35, full NDK 28.2.13676358
(see KNOWN_LIMITATIONS: this sandbox lacked disk space for a complete
NDK so builds used a pruned NDK; on a normal machine just install the
standard NDK).

    flutter pub get
    dart run build_runner build --delete-conflicting-outputs
    flutter build apk --debug
    flutter build apk --release

## Run tests
    flutter test

## Project layout
    lib/
      app/          theme, router
      core/         database, storage, utils
      features/     dashboard, speed_test, usage, reports, settings, device_info
      services/     connectivity, traffic, usage, speed-test engine, reports
      shared/       models, widgets
    android/app/src/main/kotlin/dev/datawatch/
      network/       NetworkBridge (connectivity, counters)
      monitoring/    MonitoringService (foreground service)
      notifications/ NotificationBridge
      widgets/       widget providers + bridge
