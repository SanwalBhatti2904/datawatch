# DataWatch Privacy Policy

DataWatch collects nothing. No account, no cloud database, no ads, no
analytics SDKs, no tracking.

- All measurements are stored in a local SQLite database on the device.
- Internet access happens only when you start a speed test (Cloudflare
  speed.cloudflare.com endpoints) or share an exported report.
- Permissions: INTERNET, ACCESS_NETWORK_STATE (measure connectivity);
  POST_NOTIFICATIONS (only for the optional monitoring notification);
  FOREGROUND_SERVICE (only while monitoring is enabled).
- Android shows a permission prompt only when you turn on the optional
  notification monitor. Declining it leaves the monitor off; the rest of
  the app remains available.
- No location permission, no READ_PHONE_STATE, no device identifiers.
- Export or delete all data in Settings → Privacy at any time.

Latency shown is an HTTP round-trip time (honestly labeled), not ICMP
ping. Traffic rates are device-wide Android counter deltas, not a
single app's traffic.

Public policy: https://github.com/SanwalBhatti2904/datawatch/blob/main/PRIVACY.md
