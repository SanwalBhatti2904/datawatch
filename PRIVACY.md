# DataWatch Privacy Policy

DataWatch has no account, ads, analytics SDK, or DataWatch-operated cloud
database. It does not send measurements to a DataWatch server.

- All measurements are stored in a local SQLite database on the device.
- DataWatch makes remote HTTP requests to Cloudflare's
  `speed.cloudflare.com` endpoints only when you explicitly start a speed
  test. A test transfers data and may count against a metered data plan.
- Exporting data opens Android's share flow. DataWatch does not choose the
  recipient; the user selects the destination.
- Android permissions: `INTERNET`, `ACCESS_NETWORK_STATE`, and
  `ACCESS_WIFI_STATE` support network measurements. `POST_NOTIFICATIONS`,
  `FOREGROUND_SERVICE`, and `FOREGROUND_SERVICE_DATA_SYNC` support the
  optional user-started monitoring notification/service.
- Android shows a permission prompt only when you turn on the optional
  notification monitor. Declining it leaves the monitor off; the rest of
  the app remains available.
- DataWatch does not request location or phone-state permissions and does not
  collect device identifiers.
- Export or delete stored history in Settings → Privacy.

Traffic readings are device-wide Android counter deltas, not per-app usage or
carrier billing records. Android traffic counters reset on reboot; Wi-Fi
usage is estimated as total minus mobile usage. Historical usage only covers
periods for which monitoring recorded snapshots. Speed-test latency is HTTP
round-trip time, not ICMP ping; packet loss is not measured.

Public policy: https://github.com/SanwalBhatti2904/datawatch/blob/main/PRIVACY.md
