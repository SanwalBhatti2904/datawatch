# Testing report

## Automated checks

Last checked against the current source:

- `flutter test`: **15 tests passed**.
- `flutter analyze`: **0 errors and 0 warnings**, with **47 informational
  lint findings**. Findings are mainly Flutter API deprecation notices and
  style suggestions; the analyzer command may return a non-zero status due to
  informational findings.
- `flutter build apk --release --no-pub`: completed successfully; signed APK
  was produced at `build/app/outputs/flutter-apk/app-release.apk`.

The release signing guard was also checked: invoking
`:app:validateSigningRelease` without local signing configuration stops with
an actionable message instead of silently using the debug key.

## Test coverage

- Traffic-rate and counter-reset handling.
- Usage period deltas and billing-cycle boundaries.
- Formatting of bytes, speed, and latency.
- In-memory SQLite settings, speed-test history, and usage snapshot storage.
- Settings state update and persistence.
- Speed-test cancellation closes in-flight HTTP requests.
- Shared dashboard empty-state widgets.

## Device testing

The app has been run on a physical OPPO CPH2577 running Android 15 (API 35).
The project owner reported successful app launch and operation on that phone.
Run a signed release on the target device before distributing it; verify
notification permission allow/deny, service start/stop, app upgrade, and
local-data preservation explicitly.

## Not covered by these automated checks

- Play Console policy review, Data safety form, or foreground-service review.
- Carrier-billing accuracy: Android exposes device counters, not carrier
  account data.
- All OEM background-service behaviors.
- Real-world speed-test accuracy across networks and Cloudflare availability.
