# Known limitations

## Network and usage measurements

- Android `TrafficStats` counters represent traffic for the whole device,
  not DataWatch or another individual app. They are not carrier billing
  records.
- Android/device-manufacturer behavior can make counters unavailable.
- Traffic counters reset on reboot. The app detects decreases and restarts
  its live-rate baseline.
- The Wi-Fi split is estimated as total device traffic minus mobile counters;
  treat the transport split as an estimate.
- Today's live usage can use current counters, but historical graphs need
  saved snapshots. Historical totals before monitoring starts cannot be
  reconstructed. Flutter saves snapshots while the app is sampling; the
  foreground service separately keeps a live since-start-of-monitoring total
  for its notification. It cannot reconstruct usage from earlier in the day
  before monitoring started.
- `NetworkStatsManager` history is not used; it needs special usage-access
  handling and is not part of this app's permission flow.
- SSID is not shown because the app does not request location permission.
- Packet loss is not measured. Speed-test latency is an HTTP round trip, not
  ICMP ping.
- Speed tests require internet access and contact Cloudflare's public
  `speed.cloudflare.com` endpoint only after the user starts a test. Test
  traffic consumes data and results vary by server, device, and network.

## Android background behavior

- Fresh installs default monitoring on and ask for Android notification
  permission at startup. The user can disable monitoring in Settings.
- Android may stop or limit long-running services. Android 15 limits
  `dataSync` foreground-service runtime; OEM battery controls can stop the
  service sooner. Notification updates depend on Android allowing the app to
  run in the background.
- Android and device manufacturers may restrict background execution.
  Battery-optimization policies can affect update timing.
- DataWatch stores its database and exported reports in app-private storage
  under `DataWatch`. This requires no shared-storage permission and is
  deleted by Android on uninstall. Exported reports can be shared elsewhere
  only when the user chooses a destination in the system share UI.

## Release and distribution

- Current `applicationId`: `dev.datawatch.datawatch`. Choose the permanent
  application ID before the first Play Store upload; changing it afterward
  creates a separate app.
- Release builds require a private keystore and ignored local
  `android/key.properties`; debug builds are for testing only.
- Google Play requirements change. Review current Play Console Data safety
  and foreground-service declarations before submitting.
