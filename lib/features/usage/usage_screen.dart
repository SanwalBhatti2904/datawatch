import 'dart:async';
import 'dart:ui';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/colors.dart';
import '../../core/database_locator.dart';
import '../../core/utils/format.dart';
import '../../services/usage_service.dart';
import '../../shared/models/app_settings.dart';
import '../../shared/models/usage_models.dart';
import '../../features/dashboard/monitoring_provider.dart';
import '../../shared/widgets/cards.dart';

/// Data usage screen (DESIGN_SPEC §8): summary, filters, charts,
/// allowance configuration entry point.
class UsageScreen extends ConsumerStatefulWidget {
  const UsageScreen({super.key});

  @override
  ConsumerState<UsageScreen> createState() => _UsageScreenState();
}

enum _Range { day, week, month, custom }

class _UsageScreenState extends ConsumerState<UsageScreen> {
  _Range _range = _Range.week;
  DateTime? _customStart;
  DateTime? _customEnd;
  final _liveUsageKey = GlobalKey<_LiveTodayUsageCardState>();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          await _liveUsageKey.currentState?._refresh();
          await ref
              .read(todayUsageProvider.notifier)
              .refresh(
                recordCurrent: ref.read(settingsProvider).monitoringEnabled,
              );
          if (mounted) setState(() {});
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Data usage',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              _LiveTodayUsageCard(key: _liveUsageKey),
              const SizedBox(height: 12),
              _RangeSelector(
                range: _range,
                onChanged: (r) => setState(() {
                  _range = r;
                  if (r == _Range.custom) _pickCustomRange();
                }),
              ),
              const SizedBox(height: 16),
              _UsageBody(
                range: _range,
                customStart: _customStart,
                customEnd: _customEnd,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickCustomRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now,
      initialDateRange: DateTimeRange(
        start: now.subtract(const Duration(days: 7)),
        end: now,
      ),
    );
    if (picked != null) {
      setState(() {
        _customStart = picked.start;
        _customEnd = picked.end;
      });
    } else {
      setState(() => _range = _Range.week);
    }
  }
}

class _LiveTodayUsageCard extends ConsumerStatefulWidget {
  const _LiveTodayUsageCard({super.key});

  @override
  ConsumerState<_LiveTodayUsageCard> createState() =>
      _LiveTodayUsageCardState();
}

class _LiveTodayUsageCardState extends ConsumerState<_LiveTodayUsageCard>
    with WidgetsBindingObserver {
  Timer? _timer;
  UsageSnapshot? _baseline;
  UsageSnapshot? _current;
  DateTime? _trackingDay;
  DateTime? _lastUpdated;
  Object? _error;
  bool _loading = true;
  bool _refreshing = false;
  bool _baselineStartedToday = false;
  bool _counterReset = false;
  MonitoringUsageTotals? _monitoringTotals;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) => _refresh());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    if (_refreshing) return;
    _refreshing = true;
    try {
      final service = UsageService(DatabaseLocator.db);
      final liveReading = await service.readLiveReading();
      final current = liveReading?.snapshot;
      final monitoringTotals = liveReading?.monitoringTotals;
      if (current == null) {
        if (mounted) {
          setState(() {
            _loading = false;
            _error = 'Android did not provide traffic counters.';
          });
        }
        return;
      }

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      var baseline = _baseline;
      var startedToday = _baselineStartedToday;
      if (_trackingDay != today || baseline == null) {
        final dayStartMs = today.toUtc().millisecondsSinceEpoch;
        final todaySnapshots = await DatabaseLocator.db.snapshotsBetween(
          dayStartMs,
          current.timestamp.millisecondsSinceEpoch,
        );
        if (todaySnapshots.isNotEmpty) {
          baseline = todaySnapshots.first;
          startedToday = true;
        } else {
          baseline = current;
          startedToday = false;
        }
        _trackingDay = today;
      }

      final reset =
          current.totalRx < baseline.totalRx ||
          current.totalTx < baseline.totalTx ||
          current.wifiRx < baseline.wifiRx ||
          current.wifiTx < baseline.wifiTx ||
          current.mobileRx < baseline.mobileRx ||
          current.mobileTx < baseline.mobileTx;
      if (reset) {
        baseline = current;
        startedToday = false;
      }

      if (mounted) {
        setState(() {
          _baseline = baseline;
          _current = current;
          _lastUpdated = current.timestamp;
          _monitoringTotals = monitoringTotals;
          _baselineStartedToday = startedToday;
          _counterReset = reset;
          _error = null;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e;
        });
      }
    } finally {
      _refreshing = false;
    }
  }

  int _delta(int before, int current) =>
      current >= before ? current - before : 0;

  @override
  Widget build(BuildContext context) {
    final baseline = _baseline;
    final current = _current;
    final monitoringTotals = _monitoringTotals;
    final activeMonitoringTotals = monitoringTotals?.isRunning == true
        ? monitoringTotals
        : null;
    final monitoringEnabled = ref.watch(settingsProvider).monitoringEnabled;
    if (_loading && current == null) {
      return const DwLoading(label: 'Reading live data usage…');
    }
    if (current == null || baseline == null) {
      return DwErrorState(
        message: 'Live usage is unavailable: $_error',
        onRetry: _refresh,
      );
    }

    final received =
        activeMonitoringTotals?.receivedBytes ??
        _delta(baseline.totalRx, current.totalRx);
    final sent =
        activeMonitoringTotals?.sentBytes ??
        _delta(baseline.totalTx, current.totalTx);
    final wifi =
        activeMonitoringTotals?.wifiBytes ??
        _delta(baseline.wifiRx, current.wifiRx) +
            _delta(baseline.wifiTx, current.wifiTx);
    final mobile =
        activeMonitoringTotals?.mobileBytes ??
        _delta(baseline.mobileRx, current.mobileRx) +
            _delta(baseline.mobileTx, current.mobileTx);

    return DwCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.data_usage, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Live usage today',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Refresh live usage',
                onPressed: _refreshing ? null : _refresh,
                icon: const Icon(Icons.refresh, size: 20),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            Format.bytes(received + sent),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '↓ ${Format.bytes(received)} received  ·  ↑ ${Format.bytes(sent)} sent',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Wi-Fi  ${Format.bytes(wifi)}',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              Expanded(
                child: Text(
                  'Mobile  ${Format.bytes(mobile)}',
                  textAlign: TextAlign.end,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _counterReset
                ? 'Device counters reset; live tracking restarted.'
                : monitoringTotals != null && activeMonitoringTotals != null
                ? 'Background monitoring active since ${Format.timeOfDay(activeMonitoringTotals.since)}; earlier usage is unavailable.'
                : _baselineStartedToday
                ? 'Since the first saved reading today (${Format.timeOfDay(baseline.timestamp)}).'
                : 'Tracking started now; earlier usage today is unavailable without an earlier saved reading.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (!monitoringEnabled)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Enable Usage monitoring to keep history when this page is closed.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          if (_error != null)
            Text(
              'Last refresh failed: $_error',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: context.warning),
            ),
          if (_lastUpdated != null)
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Updated ${Format.timeOfDay(_lastUpdated!)}',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
        ],
      ),
    );
  }
}

class _RangeSelector extends StatelessWidget {
  const _RangeSelector({required this.range, required this.onChanged});

  final _Range range;
  final ValueChanged<_Range> onChanged;

  static const _labels = {
    _Range.day: 'Day',
    _Range.week: 'Week',
    _Range.month: 'Month',
    _Range.custom: 'Custom',
  };

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final r in _Range.values)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: r == _Range.custom ? 0 : 6),
              child: ChoiceChip(
                label: Text(_labels[r]!),
                selected: range == r,
                onSelected: (_) => onChanged(r),
                showCheckmark: false,
              ),
            ),
          ),
      ],
    );
  }
}

class _UsageBody extends ConsumerWidget {
  const _UsageBody({required this.range, this.customStart, this.customEnd});

  final _Range range;
  final DateTime? customStart;
  final DateTime? customEnd;

  (DateTime, DateTime) get _window {
    final now = DateTime.now();
    switch (range) {
      case _Range.day:
        return (DateTime(now.year, now.month, now.day), now);
      case _Range.week:
        return (
          DateTime(
            now.year,
            now.month,
            now.day,
          ).subtract(const Duration(days: 7)),
          now,
        );
      case _Range.month:
        return (DateTime(now.year, now.month, 1), now);
      case _Range.custom:
        return (customStart ?? now, customEnd ?? now);
    }
  }

  int get _chartDays => switch (range) {
    _Range.day => 1,
    _Range.week => 7,
    _Range.month => 30,
    _Range.custom =>
      ((customEnd ?? DateTime.now())
                  .difference(customStart ?? DateTime.now())
                  .inDays +
              1)
          .clamp(1, 31),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usageService = UsageService(DatabaseLocator.db);
    final (start, end) = _window;

    return FutureBuilder<List<Object>>(
      future: Future.wait([
        usageService.periodUsage(start, end),
        usageService.dailyUsage(_chartDays),
      ]),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const DwLoading(label: 'Aggregating usage…');
        }
        if (snap.hasError) {
          return DwErrorState(
            message: 'Could not read usage history: ${snap.error}',
          );
        }
        final period = snap.data![0] as UsagePeriod;
        final daily = snap.data![1] as List<DailyUsage>;
        final settings = ref.watch(settingsProvider);

        return Column(
          children: [
            _SummaryCard(period: period, settings: settings),
            const SizedBox(height: 12),
            DwSectionHeader('Daily consumption'),
            _DailyChart(daily: daily),
            const SizedBox(height: 16),
            DwSectionHeader('Wi-Fi vs mobile'),
            _SplitChart(period: period),
            const SizedBox(height: 12),
            Text(
              'Note: DataWatch measures device-wide counters — not carrier billing. '
              'Days without monitoring appear as gaps.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.period, required this.settings});

  final UsagePeriod period;
  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final (cycleStart, cycleEnd) = UsageMath.billingCycle(
      DateTime.now(),
      settings.cycleStartDay,
    );

    return DwCard(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    Text(
                      Format.bytes(period.total),
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Wi-Fi',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    Text(
                      Format.bytes(period.wifiTotal),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mobile',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    Text(
                      Format.bytes(period.mobileTotal),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: context.dividerColor),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.event, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Billing cycle: ${Format.dateShort(cycleStart)} – ${Format.dateShort(cycleEnd.subtract(const Duration(days: 1)))}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
          if (settings.dataAllowanceBytes > 0) ...[
            const SizedBox(height: 8),
            _CycleAllowance(
              allowance: settings.dataAllowanceBytes,
              cycleStart: cycleStart,
              cycleEnd: cycleEnd,
            ),
          ],
        ],
      ),
    );
  }
}

class _CycleAllowance extends StatelessWidget {
  const _CycleAllowance({
    required this.allowance,
    required this.cycleStart,
    required this.cycleEnd,
  });

  final int allowance;
  final DateTime cycleStart;
  final DateTime cycleEnd;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UsagePeriod>(
      future: UsageService(DatabaseLocator.db)
          .periodUsage(cycleStart, cycleEnd),
      builder: (context, snap) {
        final used = snap.data?.mobileTotal ?? 0;
        final percent = allowance <= 0 ? 0.0 : used * 100 / allowance;
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Mobile allowance: ${Format.bytes(used)} / ${Format.bytes(allowance)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                Text(
                  Format.percent(percent),
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: percent >= 80 ? context.warning : context.success,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: (percent / 100).clamp(0.0, 1.0),
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
              color: percent >= 80 ? context.warning : context.success,
              backgroundColor: context.dividerColor,
            ),
          ],
        );
      },
    );
  }
}

class _DailyChart extends StatelessWidget {
  const _DailyChart({required this.daily});

  final List<DailyUsage> daily;

  static const _maxBars = 14; // bounded history for low-end devices

  @override
  Widget build(BuildContext context) {
    final shown = daily.length > _maxBars
        ? daily.sublist(daily.length - _maxBars)
        : daily;
    final maxValue = shown
        .fold<int>(0, (m, d) => d.total > m ? d.total : m)
        .toDouble();
    if (maxValue <= 0) {
      return const DwEmptyState(
        icon: Icons.bar_chart,
        title: 'No usage data yet',
        message: 'Enable monitoring to record usage snapshots. Days without data show as gaps.',
      );
    }
    return SizedBox(
      height: 180,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxValue * 1.25,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, gIdx, rod, rIdx) => BarTooltipItem(
                rod.toY == 0 ? 'no data' : Format.bytes(rod.toY.toInt()),
                const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
              ),
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            topTitles: const AxisTitles(),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: (v, meta) {
                  final idx = v.toInt();
                  if (idx < 0 || idx >= shown.length) {
                    return const SizedBox.shrink();
                  }
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      Format.dateShort(shown[idx].dayLocal),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  );
                },
              ),
            ),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: [
            for (final (i, d) in shown.indexed)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: d.hasData ? d.total.toDouble() : 0,
                    color: d.hasData ? context.accent : context.dividerColor,
                    width: 12,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _SplitChart extends StatelessWidget {
  const _SplitChart({required this.period});

  final UsagePeriod period;

  @override
  Widget build(BuildContext context) {
    final wifi = period.wifiTotal;
    final mobile = period.mobileTotal;
    final total = wifi + mobile;
    if (total <= 0) {
      return const DwEmptyState(
        icon: Icons.pie_chart_outline,
        title: 'Nothing to split yet',
        message: 'Wi-Fi vs mobile split appears once usage is recorded.',
      );
    }
    return SizedBox(
      height: 160,
      child: Row(
        children: [
          Expanded(
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 34,
                sections: [
                  PieChartSectionData(
                    value: wifi.toDouble(),
                    color: context.uploadColor,
                    radius: 20,
                    title: '',
                  ),
                  PieChartSectionData(
                    value: mobile.toDouble(),
                    color: context.accent,
                    radius: 20,
                    title: '',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LegendRow(
                  color: context.uploadColor,
                  label: 'Wi-Fi',
                  value: Format.bytes(wifi),
                ),
                const SizedBox(height: 8),
                _LegendRow(
                  color: context.accent,
                  label: 'Mobile',
                  value: Format.bytes(mobile),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      ],
    );
  }
}
