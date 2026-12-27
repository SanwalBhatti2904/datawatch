import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/format.dart';
import '../../features/dashboard/monitoring_provider.dart';
import '../../services/notification_service.dart';
import '../../shared/models/app_settings.dart';
import '../../shared/services/usage_export.dart';
import '../../shared/widgets/cards.dart';

/// Settings screen (DESIGN_SPEC §10) organized in logical groups.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _notifications = NotificationMonitorService();

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text('Settings', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),

          DwSectionHeader('Appearance'),
          DwCard(
            child: Column(
              children: [
                for (final mode in ['system', 'light', 'dark'])
                  RadioListTile<String>(
                    value: mode,
                    groupValue: settings.themeMode,
                    title: Text(switch (mode) {
                      'system' => 'System default',
                      'light' => 'Light theme',
                      _ => 'Dark theme',
                    }),
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (v) => _update(themeMode: v),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          DwSectionHeader('Monitoring'),
          DwCard(
            child: Column(
              children: [
                SwitchListTile(
                  value: settings.monitoringEnabled,
                  title: const Text('Usage monitoring'),
                  subtitle: const Text(
                    'Record periodic usage snapshots while the app is open',
                  ),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (v) => _update(monitoringEnabled: v),
                ),
                ListTile(
                  title: const Text('Sampling interval'),
                  subtitle: Text(
                    'Every ${settings.samplingIntervalSeconds} seconds (foreground)',
                  ),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  trailing: DropdownButton<int>(
                    value: settings.samplingIntervalSeconds.clamp(1, 60),
                    items: const [
                      DropdownMenuItem(value: 1, child: Text('1 s')),
                      DropdownMenuItem(value: 2, child: Text('2 s')),
                      DropdownMenuItem(value: 5, child: Text('5 s')),
                      DropdownMenuItem(value: 10, child: Text('10 s')),
                      DropdownMenuItem(value: 30, child: Text('30 s')),
                      DropdownMenuItem(value: 60, child: Text('60 s')),
                    ],
                    onChanged: (v) => _update(samplingIntervalSeconds: v),
                  ),
                ),
                SwitchListTile(
                  value: settings.notificationEnabled,
                  title: const Text('Notification monitor'),
                  subtitle: const Text(
                    'Persistent notification with live speeds (foreground service)',
                  ),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  onChanged: _toggleNotification,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          DwSectionHeader('Data usage'),
          DwCard(
            child: Column(
              children: [
                ListTile(
                  title: const Text('Monthly data allowance'),
                  subtitle: Text(
                    settings.dataAllowanceBytes > 0
                        ? Format.bytes(settings.dataAllowanceBytes)
                        : 'Not configured',
                  ),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _pickAllowance(settings),
                ),
                ListTile(
                  title: const Text('Billing-cycle start day'),
                  subtitle: Text('Day ${settings.cycleStartDay} of each month'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  trailing: DropdownButton<int>(
                    value: settings.cycleStartDay.clamp(1, 28),
                    items: [
                      for (final d in [1, 5, 10, 15, 20, 25, 28])
                        DropdownMenuItem(value: d, child: Text('$d')),
                    ],
                    onChanged: (v) => _update(cycleStartDay: v),
                  ),
                ),
                ListTile(
                  title: const Text('Warning threshold'),
                  subtitle: Text(
                    '${settings.warningThresholdPercent}% of allowance',
                  ),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  trailing: SizedBox(
                    width: 120,
                    child: Slider(
                      value: settings.warningThresholdPercent.toDouble(),
                      min: 50,
                      max: 95,
                      divisions: 9,
                      label: '${settings.warningThresholdPercent}%',
                      onChanged: (v) =>
                          _update(warningThresholdPercent: v.round()),
                    ),
                  ),
                ),
                RadioListTile<String>(
                  value: 'decimal',
                  groupValue: settings.displayUnits,
                  title: const Text('Decimal units (KB/MB/GB)'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (v) => _update(displayUnits: v),
                ),
                RadioListTile<String>(
                  value: 'binary',
                  groupValue: settings.displayUnits,
                  title: const Text('Binary units (KiB/MiB/GiB)'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (v) => _update(displayUnits: v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          DwSectionHeader('Privacy'),
          DwCard(
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'All data is stored locally on this device. No account, no cloud, '
                    'no analytics. Speed tests contact only Cloudflare’s test server.',
                  ),
                ),
                ListTile(
                  title: const Text('Data retention'),
                  subtitle: Text('${settings.retentionDays} days'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  trailing: DropdownButton<int>(
                    value: settings.retentionDays,
                    items: [
                      for (final d in [7, 30, 90, 365])
                        DropdownMenuItem(value: d, child: Text('$d')),
                    ],
                    onChanged: (v) => _update(retentionDays: v),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.file_download),
                  title: const Text('Export data (CSV)'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  onTap: () => exportUsageCsv(context),
                ),
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: null),
                  title: const Text('Delete all history'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  onTap: _confirmDelete,
                ),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacy policy'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  onTap: () => context.go('/settings/privacy'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          DwSectionHeader('Application'),
          DwCard(
            child: Column(
              children: [
                ListTile(
                  title: const Text('Device information'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/settings/device'),
                ),
                const ListTile(
                  title: Text('Version'),
                  subtitle: Text('1.0.0 (1)'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                ListTile(
                  title: const Text('About DataWatch'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _showAbout,
                ),
                ListTile(
                  title: const Text('Open-source licenses'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showLicensePage(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _update({
    String? themeMode,
    bool? notificationEnabled,
    bool? monitoringEnabled,
    int? samplingIntervalSeconds,
    int? cycleStartDay,
    int? dataAllowanceBytes,
    int? warningThresholdPercent,
    int? retentionDays,
    String? displayUnits,
  }) async {
    final notifier = ref.read(settingsProvider.notifier);
    final settings = ref
        .read(settingsProvider)
        .copyWith(
          themeMode: themeMode,
          monitoringEnabled: monitoringEnabled,
          notificationEnabled: notificationEnabled,
          samplingIntervalSeconds: samplingIntervalSeconds,
          cycleStartDay: cycleStartDay,
          dataAllowanceBytes: dataAllowanceBytes,
          warningThresholdPercent: warningThresholdPercent,
          retentionDays: retentionDays,
          displayUnits: displayUnits,
        );
    try {
      await notifier.update(settings);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not save settings: $e')));
      }
    }
  }

  Future<void> _toggleNotification(bool enable) async {
    try {
      if (enable) {
        if (!await _notifications.notificationsEnabled()) {
          if (!mounted || !await _confirmNotificationPermission()) return;
          final permission = await _notifications.requestPermission();
          if (!mounted) return;
          if (permission != NotificationPermissionStatus.granted) {
            if (permission == NotificationPermissionStatus.settingsRequired) {
              await _offerNotificationSettings();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Notification permission was not granted. Monitoring remains off.',
                  ),
                ),
              );
            }
            return;
          }
          if (!await _notifications.notificationsEnabled()) {
            await _offerNotificationSettings();
            return;
          }
        }
        final interval =
            ref.read(settingsProvider).samplingIntervalSeconds * 1000;
        if (!await _notifications.startMonitoring(intervalMs: interval)) {
          throw StateError('Android could not start the monitoring service.');
        }
      } else {
        if (!await _notifications.stopMonitoring()) {
          throw StateError('Android could not stop the monitoring service.');
        }
      }
      await _update(notificationEnabled: enable);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update notification monitor: $e')),
        );
      }
    }
  }

  Future<bool> _confirmNotificationPermission() async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Allow monitoring notifications?'),
          content: const Text(
            'DataWatch can show a persistent notification with live network '
            'speeds while its optional background monitor is running. '
            'This permission is only used for that notification.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Not now'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Continue'),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _offerNotificationSettings() async {
    final openSettings = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Notifications are disabled'),
        content: const Text(
          'Android is not allowing DataWatch notifications. Enable them in '
          'the app notification settings, then turn on Notification monitor again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (openSettings == true) await _notifications.openNotificationSettings();
  }

  Future<void> _pickAllowance(AppSettings settings) async {
    final controller = TextEditingController(
      text: settings.dataAllowanceBytes > 0
          ? (settings.dataAllowanceBytes / 1e9).toStringAsFixed(1)
          : '',
    );
    final gb = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Monthly data allowance (GB)'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            hintText: 'e.g. 5',
            suffixText: 'GB',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(ctx, double.tryParse(controller.text.trim())),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (gb != null) {
      _update(dataAllowanceBytes: (gb * 1e9).round());
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete all history?'),
        content: const Text(
          'All usage snapshots and speed-test results will be removed '
          'from this device. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(settingsProvider.notifier).deleteHistory();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('History deleted')));
      }
    }
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'DataWatch',
      applicationVersion: '1.0.0 (1)',
      applicationIcon: const Icon(Icons.monitor_heart, size: 36),
      applicationLegalese:
          'Privacy-first internet & network monitor. '
          'Released under the MIT License.',
      children: const [
        SizedBox(height: 12),
        Text(
          'DataWatch measures network performance and data usage locally. '
          'Feedback: open a discussion on the project repository.',
        ),
      ],
    );
  }
}

void showLicensePage(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => const LicensePage(
        applicationName: 'DataWatch',
        applicationVersion: '1.0.0 (1)',
      ),
    ),
  );
}
