import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/colors.dart';
import '../../core/utils/format.dart';
import '../../shared/models/connection_info.dart';
import '../../shared/models/traffic_sample.dart';
import '../../shared/models/usage_models.dart';
import '../../shared/widgets/cards.dart';
import '../../core/database_locator.dart';
import '../../services/notification_service.dart';
import 'monitoring_provider.dart';

/// Dashboard (DESIGN_SPEC §6): connection, live speeds, today's usage,
/// quick actions, recent activity.
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with WidgetsBindingObserver {
  final _notifications = NotificationMonitorService();
  bool _startupMonitorChecked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _startSampling();
        _setupStartupMonitoring();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Pause sampling when backgrounded: battery-friendly (TECHNICAL_SPEC §8).
    final controller = ref.read(monitoringProvider.notifier);
    if (state == AppLifecycleState.resumed) {
      controller.resetBaseline();
      _startSampling();
      controller.refresh();
      ref
          .read(todayUsageProvider.notifier)
          .refresh(recordCurrent: ref.read(settingsProvider).monitoringEnabled);
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      controller.stopPeriodic();
    }
  }

  Future<void> _setupStartupMonitoring() async {
    if (_startupMonitorChecked) return;
    await ref.read(settingsProvider.notifier).initialized;
    if (!mounted) return;
    final settings = ref.read(settingsProvider);
    final firstSetup = await _notifications.isStartupSetupPending();
    if (!mounted) return;
    if (!firstSetup &&
        (!settings.monitoringEnabled || !settings.notificationEnabled)) {
      _startupMonitorChecked = true;
      return;
    }
    if (await _notifications.isRunning()) {
      _startupMonitorChecked = true;
      if (firstSetup) {
        try {
          await ref
              .read(settingsProvider.notifier)
              .update(
                settings.copyWith(
                  monitoringEnabled: true,
                  notificationEnabled: await _notifications
                      .notificationsEnabled(),
                ),
              );
          await _notifications.completeStartupSetup();
          await ref.read(monitoringProvider.notifier).refresh();
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Could not save monitoring preference: $e'),
              ),
            );
          }
        }
      }
      return;
    }
    if (!mounted) return;
    var permissionGranted = await _notifications.notificationsEnabled();
    if (!permissionGranted &&
        (firstSetup || settings.notificationEnabled) &&
        mounted) {
      permissionGranted = await ensureMonitoringNotificationPermission(
        context,
        _notifications,
      );
    }
    if (!mounted) return;
    final shouldMonitor = firstSetup || settings.monitoringEnabled;
    if (firstSetup || settings.notificationEnabled != permissionGranted) {
      try {
        await ref
            .read(settingsProvider.notifier)
            .update(
              settings.copyWith(
                monitoringEnabled: shouldMonitor,
                notificationEnabled: permissionGranted,
              ),
            );
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not save monitoring preference: $e')),
          );
        }
        return;
      }
    }
    _startupMonitorChecked = true;
    if (firstSetup) await _notifications.completeStartupSetup();
    if (!permissionGranted || !shouldMonitor) return;
    final started = await _notifications.startMonitoring(intervalMs: 10000);
    if (!started) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Android could not start background monitoring.'),
        ),
      );
      return;
    }
    if (!mounted) return;
    await ref.read(monitoringProvider.notifier).refresh();
  }

  void _startSampling() {
    final seconds = ref.read(settingsProvider).samplingIntervalSeconds;
    ref
        .read(monitoringProvider.notifier)
        .startPeriodic(Duration(seconds: seconds));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(settingsProvider, (previous, next) {
      if (previous != null &&
          previous.samplingIntervalSeconds != next.samplingIntervalSeconds) {
        _startSampling();
      }
    });

    final reading = ref.watch(monitoringProvider);
    final todayUsage = ref.watch(todayUsageProvider);

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          await ref.read(monitoringProvider.notifier).refresh();
          await ref.read(todayUsageProvider.notifier).refresh();
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _Header(connection: reading.valueOrNull?.connection),
            const SizedBox(height: 12),
            _ConnectionCard(reading: reading.valueOrNull),
            const SizedBox(height: 12),
            _LiveSpeedCard(reading: reading.valueOrNull),
            const SizedBox(height: 12),
            _TodayUsageCard(
              usage: todayUsage.valueOrNull,
              error: todayUsage.error,
            ),
            const SizedBox(height: 12),
            _QuickActions(refresh: _refresh),
            const SizedBox(height: 12),
            const _RecentActivity(),
          ],
        ),
      ),
    );
  }

  Future<void> _refresh() async {
    await ref.read(monitoringProvider.notifier).refresh();
    await ref.read(todayUsageProvider.notifier).refresh();
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.connection});

  final ConnectionInfo? connection;

  @override
  Widget build(BuildContext context) {
    final conn = connection;
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: context.accent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.monitor_heart, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DataWatch',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              if (conn != null) ...[
                const SizedBox(height: 2),
                Text(
                  conn.hasInternet && conn.isValidated
                      ? 'Online · ${conn.type.label}'
                      : conn.hasInternet
                      ? '${conn.type.label} (not validated)'
                      : 'Offline',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: conn.hasInternet && conn.isValidated
                        ? context.success
                        : context.warning,
                  ),
                ),
              ],
            ],
          ),
        ),
        IconButton(
          tooltip: 'Settings',
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => context.go('/settings'),
        ),
      ],
    );
  }
}

class _ConnectionCard extends StatelessWidget {
  const _ConnectionCard({required this.reading});

  final LiveReading? reading;

  @override
  Widget build(BuildContext context) {
    final r = reading;
    if (r == null) {
      return const DwLoading(label: 'Reading connection state…');
    }
    final conn = r.connection;
    final online = conn.hasInternet;
    final validated = conn.isValidated;

    return DwCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                online ? Icons.wifi : Icons.wifi_off,
                color: online ? context.accent : context.error,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  online ? 'Connected' : 'Disconnected',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              DwStatusPill(
                label: validated
                    ? 'Validated'
                    : online
                    ? 'Unvalidated'
                    : 'Offline',
                color: validated ? context.success : context.warning,
                icon: validated ? Icons.check_circle : Icons.help_outline,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            conn.detail,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (conn.linkDownBandwidthKbps != null &&
              conn.linkDownBandwidthKbps! > 0) ...[
            const SizedBox(height: 4),
            Text(
              'Link capacity est.: ~${(conn.linkDownBandwidthKbps! / 1000).toStringAsFixed(0)} Mbps down / ~${((conn.linkUpBandwidthKbps ?? 0) / 1000).toStringAsFixed(0)} Mbps up',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.schedule, size: 14),
              const SizedBox(width: 4),
              Text(
                'Updated ${Format.timeOfDay(r.timestamp)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (!r.isFresh) ...[
                const SizedBox(width: 8),
                DwStatusPill(label: 'Stale', color: context.warning),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _LiveSpeedCard extends StatelessWidget {
  const _LiveSpeedCard({required this.reading});

  final LiveReading? reading;

  @override
  Widget build(BuildContext context) {
    final r = reading;
    if (r == null) {
      return const DwLoading(label: 'Measuring live traffic…');
    }
    if (r.error != null &&
        r.counterSource == TrafficCounterSource.unavailable) {
      return DwEmptyState(
        icon: Icons.bar_chart,
        title: 'Live speeds unavailable',
        message: r.error!,
      );
    }
    if (!r.ratesKnown) {
      return const DwCard(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Center(
            child: Text('Establishing baseline… first reading in ~2 seconds'),
          ),
        ),
      );
    }
    return DwCard(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _SpeedMetric(
                  icon: Icons.arrow_downward,
                  label: 'Download',
                  value: Format.speed(r.downloadBps),
                  color: context.downloadColor,
                ),
              ),
              Container(width: 1, height: 56, color: context.dividerColor),
              Expanded(
                child: _SpeedMetric(
                  icon: Icons.arrow_upward,
                  label: 'Upload',
                  value: Format.speed(r.uploadBps),
                  color: context.uploadColor,
                ),
              ),
            ],
          ),
          if (r.countersReset)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Traffic counters were reset (reboot or network change); rate restarted from a fresh baseline.',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: context.warning),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Device-wide live traffic · TrafficStats counters',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpeedMetric extends StatelessWidget {
  const _SpeedMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 6),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}

class _TodayUsageCard extends ConsumerWidget {
  const _TodayUsageCard({required this.usage, this.error});

  final UsagePeriod? usage;
  final Object? error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (error != null) {
      return DwErrorState(
        message: 'Could not calculate today’s usage: $error',
        onRetry: () => ref.read(todayUsageProvider.notifier).refresh(),
      );
    }
    if (usage == null) {
      return const DwLoading(label: 'Calculating today’s usage…');
    }
    final settings = ref.watch(settingsProvider);
    final hasAllowance =
        settings.dataAllowanceBytes > 0 && usage!.mobileTotal > 0;

    return DwCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.today, size: 18),
              const SizedBox(width: 8),
              Text(
                'Today’s usage',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      Format.bytes(usage!.total),
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '↓ ${Format.bytes(usage!.rxTotal)} · ↑ ${Format.bytes(usage!.txTotal)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Expanded(child: _TransportSplit(usage: usage!)),
            ],
          ),
          if (hasAllowance)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: _AllowanceBar(
                usedBytes: usage!.mobileTotal,
                allowanceBytes: settings.dataAllowanceBytes,
                threshold: settings.warningThresholdPercent,
              ),
            ),
          const SizedBox(height: 8),
          Text(
            usage!.sampleCount > 1
                ? 'From ${usage!.sampleCount} snapshots today'
                : 'Monitoring is off — usage tracking starts when you enable monitoring',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _TransportSplit extends StatelessWidget {
  const _TransportSplit({required this.usage});

  final UsagePeriod usage;

  @override
  Widget build(BuildContext context) {
    final total = (usage.wifiTotal + usage.mobileTotal).toDouble();
    final wifiFrac = total <= 0 ? 0.0 : usage.wifiTotal / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text('Wi-Fi', style: Theme.of(context).textTheme.labelMedium),
        LinearProgressIndicator(
          value: wifiFrac,
          minHeight: 6,
          backgroundColor: context.dividerColor,
          borderRadius: BorderRadius.circular(3),
          color: context.uploadColor,
        ),
        const SizedBox(height: 6),
        Text('Mobile', style: Theme.of(context).textTheme.labelMedium),
        LinearProgressIndicator(
          value: total <= 0 ? 0.0 : usage.mobileTotal / total,
          minHeight: 6,
          backgroundColor: context.dividerColor,
          borderRadius: BorderRadius.circular(3),
          color: context.accent,
        ),
        const SizedBox(height: 6),
        Text(
          '${Format.bytes(usage.wifiTotal)} · ${Format.bytes(usage.mobileTotal)}',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      ],
    );
  }
}

class _AllowanceBar extends StatelessWidget {
  const _AllowanceBar({
    required this.usedBytes,
    required this.allowanceBytes,
    required this.threshold,
  });

  final int usedBytes;
  final int allowanceBytes;
  final int threshold;

  @override
  Widget build(BuildContext context) {
    final frac = allowanceBytes <= 0
        ? 0.0
        : (usedBytes / allowanceBytes).clamp(0.0, 1.0);
    final percent = allowanceBytes <= 0
        ? 0.0
        : usedBytes * 100 / allowanceBytes;
    final overWarn = percent >= threshold;
    final color = overWarn ? context.warning : context.success;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Mobile allowance: ${Format.bytes(usedBytes)} of ${Format.bytes(allowanceBytes)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            Text(
              Format.percent(percent),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: frac,
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
          backgroundColor: context.dividerColor,
          color: color,
        ),
      ],
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.refresh});

  final Future<void> Function() refresh;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DwSectionHeader('Quick actions'),
        Row(
          children: [
            Expanded(
              child: _ActionChip(
                icon: Icons.speed,
                label: 'Speed test',
                color: context.accent,
                onTap: () => context.go('/speed-test'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ActionChip(
                icon: Icons.data_usage,
                label: 'Usage',
                color: context.uploadColor,
                onTap: () => context.go('/usage'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ActionChip(
                icon: Icons.assessment,
                label: 'Reports',
                color: context.accentSecondary,
                onTap: () => context.go('/reports'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentActivity extends ConsumerWidget {
  const _RecentActivity();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder(
      future: ref.watch(_recentTestsProvider.future),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const SizedBox.shrink();
        }
        final tests = snap.data ?? const [];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DwSectionHeader(
              'Recent activity',
              action: TextButton(
                onPressed: () => context.go('/speed-test'),
                child: const Text('View history'),
              ),
            ),
            if (tests.isEmpty)
              const DwEmptyState(
                icon: Icons.history,
                title: 'No recent activity',
                message:
                    'Run a speed test or enable monitoring to build history.',
              )
            else
              DwCard(
                child: Column(
                  children: [
                    for (final (i, t) in tests.indexed.take(3)) ...[
                      if (i > 0)
                        Divider(height: 1, color: context.dividerColor),
                      if (i > 0) const SizedBox(height: 8),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        leading: Icon(
                          t.networkType == 'wifi'
                              ? Icons.wifi
                              : Icons.cell_tower,
                          size: 20,
                          color: context.accent,
                        ),
                        title: Text(
                          '${Format.speed(t.downloadBps)} ↓ · ${Format.speed(t.uploadBps)} ↑',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                        ),
                        subtitle: Text(
                          '${t.serverName} · ${Format.dateTime(t.completedAt)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      if (i < tests.length - 1 && i < 2)
                        const SizedBox(height: 8),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

final _recentTestsProvider = FutureProvider.autoDispose((ref) async {
  return DatabaseLocator.db.speedTestHistory(limit: 3);
});
