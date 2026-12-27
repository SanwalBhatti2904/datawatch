import 'package:flutter/material.dart';

import '../../shared/widgets/cards.dart';

/// In-app privacy policy (TECHNICAL_SPEC §6 "transparent privacy policy").
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy policy')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          DwCard(
            child: _PolicySection(
              title: 'DataWatch privacy policy',
              body:
                  'DataWatch is a privacy-first, local-first application. This '
                  'policy describes exactly what the app does with your data.',
            ),
          ),
          SizedBox(height: 12),
          DwCard(
            child: _PolicySection(
              title: 'What we collect: nothing',
              body:
                  'DataWatch requires no account, no registration and no cloud '
                  'storage. It contains no advertisements, no analytics SDKs '
                  'and no tracking of any kind. Measurements (usage '
                  'snapshots and speed-test results) are stored in a local '
                  'SQLite database on your device only.',
            ),
          ),
          SizedBox(height: 12),
          DwCard(
            child: _PolicySection(
              title: 'Network access',
              body:
                  'The app connects to the internet only when you explicitly '
                  'start a speed test or share/export a report. Speed tests '
                  'contact Cloudflare’s public test endpoints '
                  '(speed.cloudflare.com). No other internet requests are '
                  'made.',
            ),
          ),
          SizedBox(height: 12),
          DwCard(
            child: _PolicySection(
              title: 'Permissions',
              body:
                  'INTERNET and ACCESS_NETWORK_STATE are required to measure '
                  'connectivity and traffic. Android asks for notification '
                  'permission only when you enable the optional notification '
                  'monitor; declining it leaves that monitor off. '
                  'DataWatch never requests location permissions or '
                  'phone-state identifiers. Reading the Wi-Fi network name '
                  '(SSID) requires Android location permission, so DataWatch '
                  'does not display it unless Android provides it without '
                  'additional permission.',
            ),
          ),
          SizedBox(height: 12),
          DwCard(
            child: _PolicySection(
              title: 'Your control',
              body:
                  'You can export all stored data as CSV at any time and '
                  'delete all history in Settings → Privacy. Data older '
                  'than your configured retention period is removed '
                  'automatically.',
            ),
          ),
          SizedBox(height: 12),
          DwCard(
            child: _PolicySection(
              title: 'Measurement honesty',
              body:
                  'Traffic speeds are computed from Android system counters '
                  'and represent device-wide traffic, not a single app’s '
                  'traffic. Speed-test latency is an HTTP round-trip time, '
                  'not an ICMP ping. Missing measurements are shown as '
                  'unavailable, never fabricated.',
            ),
          ),
        ],
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  const _PolicySection({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(
          body,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.45),
        ),
      ],
    );
  }
}
