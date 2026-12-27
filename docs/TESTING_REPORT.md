# Testing Report

## Static analysis
`flutter analyze`: **0 errors, 0 warnings** (44 informational lints —
deprecation notices for the material_ui migration and minor style
suggestions; none blocking).

## Unit + widget tests (executed, all passing)
Command: `flutter test test/unit/ test/widget/`
Result: **19 tests, all passed** (`All tests passed!`)

Covered:
- Traffic-rate calculation with counter-reset protection (deltas,
  reset→zero not negative, empty window)
- Billing-cycle date boundaries
- Byte/speed/latency formatting
- Database round-trips on in-memory SQLite: settings persistence,
  speed-test insert/history, usage snapshot range queries
- Widget rendering: empty states, section headers

## Not executed (sandbox constraints)
- Physical/emulator device testing — no device available in sandbox.
- Final APK packaging — blocked at the native link stage by repeated
  disk-space exhaustion (9.9 GB sandbox disk; NDK + Gradle caches +
  Flutter SDK exceed it). Dart and Kotlin sources compile clean.
