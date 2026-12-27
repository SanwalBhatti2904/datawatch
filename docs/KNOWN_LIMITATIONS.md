# Known Limitations

## Sandbox/build environment
- **NDK pruned**: the 9.9 GB sandbox disk could not hold the full NDK
  (2.9 GB extracted) plus all caches, so a minimal NDK (clang, full
  sysroot, runtime libs, stub libatomic/libunwind) was assembled. On a
  normal machine, install the standard NDK 28.2.13676358 and remove
  the stub files. Final APK build was blocked by disk space in the
  sandbox (0 MB free during linking); all Dart/Kotlin code compiles —
  `flutter analyze` reports 0 errors / 0 warnings.
- Debug/release APKs could not be completed here for that reason.

## Android platform
- TrafficStats counters are device-wide and reset at reboot.
- Wi-Fi split derived as total − mobile (TrafficStats limitation).
- SSID requires location permission → not shown.
- Widgets update only while app/monitoring service runs (launcher
  restrictions); they show "Paused" otherwise.
- NetworkStatsManager historical stats not used (requires
  PACKAGE_USAGE_STATS special access); usage tracking uses
  TrafficStats snapshots recorded while monitoring is enabled.
- Packet loss not reported (TCP-based measurement cannot measure it).
