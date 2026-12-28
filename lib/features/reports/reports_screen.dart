import 'dart:io';
import 'dart:ui';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/theme/colors.dart';
import '../../core/database_locator.dart';
import '../../core/utils/format.dart';
import '../../services/report_service.dart';
import '../../shared/models/app_settings.dart';
import '../../features/dashboard/monitoring_provider.dart';
import '../../shared/widgets/cards.dart';

/// Reports screen (DESIGN_SPEC §9): weekly and monthly reports with
/// honest statistics from stored data, plus PDF/CSV export.
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

enum _Period { weekly, monthly }

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  _Period _period = _Period.weekly;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Reports', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            SegmentedButton<_Period>(
              segments: const [
                ButtonSegment(value: _Period.weekly, label: Text('Weekly')),
                ButtonSegment(value: _Period.monthly, label: Text('Monthly')),
              ],
              selected: {_period},
              onSelectionChanged: (s) => setState(() => _period = s.first),
            ),
            const SizedBox(height: 16),
            _ReportBody(period: _period),
          ],
        ),
      ),
    );
  }
}

class _ReportBody extends ConsumerWidget {
  const _ReportBody({required this.period});

  final _Period period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportService = ReportService(DatabaseLocator.db);
    final settings = ref.watch(settingsProvider);
    final now = DateTime.now();

    return FutureBuilder<ReportData>(
      future: period == _Period.weekly
          ? reportService.weekly(now, now.subtract(const Duration(days: 7)))
          : reportService.monthly(now),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const DwLoading(label: 'Generating report…');
        }
        if (snap.hasError) {
          return DwErrorState(message: 'Report failed: ${snap.error}');
        }
        final report = snap.data!;
        return Column(
          children: [
            _SummaryStats(report: report),
            const SizedBox(height: 12),
            DwSectionHeader('Daily usage'),
            _ReportChart(report: report),
            const SizedBox(height: 16),
            _SpeedSection(report: report),
            const SizedBox(height: 16),
            _ComparisonCard(report: report),
            const SizedBox(height: 16),
            _ExportRow(
              report: report,
              isWeekly: period == _Period.weekly,
              settings: settings,
            ),
          ],
        );
      },
    );
  }
}

class _SummaryStats extends StatelessWidget {
  const _SummaryStats({required this.report});

  final ReportData report;

  @override
  Widget build(BuildContext context) {
    return DwCard(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _Stat(label: 'Total', value: Format.bytes(report.total)),
              ),
              Expanded(
                child: _Stat(
                  label: 'Wi-Fi',
                  value: Format.bytes(report.wifiTotal),
                ),
              ),
              Expanded(
                child: _Stat(
                  label: 'Mobile',
                  value: Format.bytes(report.mobileTotal),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: context.dividerColor),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _Stat(
                  label: 'Daily average',
                  value: Format.bytes(report.dailyAverage),
                ),
              ),
              Expanded(
                child: _Stat(
                  label: 'Peak day',
                  value: Format.bytes(report.peakDayTotal),
                ),
              ),
              Expanded(
                child: _Stat(label: 'Samples', value: '${report.sampleCount}'),
              ),
            ],
          ),
          if (report.missingDays > 0) ...[
            const SizedBox(height: 8),
            Text(
              '${report.missingDays} of ${report.daysCovered} days have no data (monitoring was off).',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: context.warning),
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 2),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      ],
    );
  }
}

class _ReportChart extends StatelessWidget {
  const _ReportChart({required this.report});

  final ReportData report;

  @override
  Widget build(BuildContext context) {
    final daily = report.daily;
    if (daily.isEmpty) {
      return const DwEmptyState(
        icon: Icons.bar_chart,
        title: 'No usage recorded',
        message: 'Enable monitoring to collect daily usage data.',
      );
    }
    final maxVal = daily.fold<double>(
      0,
      (m, d) => d.total > m ? d.total.toDouble() : m,
    );
    return SizedBox(
      height: 160,
      child: BarChart(
        BarChartData(
          maxY: maxVal * 1.25,
          alignment: BarChartAlignment.spaceAround,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (g, gi, rod, ri) => BarTooltipItem(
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
                reservedSize: 24,
                interval: (daily.length / 7).ceilToDouble().clamp(1, 7),
                getTitlesWidget: (v, meta) {
                  final idx = v.toInt();
                  if (idx < 0 || idx >= daily.length)
                    return const SizedBox.shrink();
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      Format.dateShort(daily[idx].dayLocal),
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
            for (final (i, d) in daily.indexed)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: d.hasData ? d.total.toDouble() : 0,
                    color: d.hasData ? context.accent : context.dividerColor,
                    width: 10,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(3),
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

class _SpeedSection extends StatelessWidget {
  const _SpeedSection({required this.report});

  final ReportData report;

  @override
  Widget build(BuildContext context) {
    final tests = report.speedTests;
    return DwCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Speed tests', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (tests.isEmpty)
            Text(
              'No speed tests in this period.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: _Stat(
                    label: 'Count',
                    value: '${tests.where((t) => t.isCompleted).length}',
                  ),
                ),
                Expanded(
                  child: _Stat(
                    label: 'Avg ↓',
                    value: Format.speed(report.avgDownload),
                  ),
                ),
                Expanded(
                  child: _Stat(
                    label: 'Avg ↑',
                    value: Format.speed(report.avgUpload),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _Stat(
                    label: 'Best ↓',
                    value: Format.speed(report.bestDownload),
                  ),
                ),
                Expanded(
                  child: _Stat(
                    label: 'Avg latency',
                    value: report.avgLatency != null
                        ? Format.latency(report.avgLatency!)
                        : '—',
                  ),
                ),
                Expanded(
                  child: _Stat(
                    label: 'Avg jitter',
                    value: report.avgJitter != null
                        ? Format.latency(report.avgJitter!)
                        : '—',
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ComparisonCard extends StatelessWidget {
  const _ComparisonCard({required this.report});

  final ReportData report;

  @override
  Widget build(BuildContext context) {
    final prev = report.previousTotal;
    final delta = report.total - prev;
    final up = delta > 0;
    return DwCard(
      child: Row(
        children: [
          Icon(
            up
                ? Icons.trending_up
                : delta < 0
                ? Icons.trending_down
                : Icons.trending_flat,
            color: up ? context.warning : context.success,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'vs previous period',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                Text(
                  prev <= 0
                      ? 'No previous data to compare'
                      : '${delta >= 0 ? '+' : ''}${Format.bytes(delta)} (${prev > 0 ? (delta * 100 / prev).toStringAsFixed(0) : 0}%)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExportRow extends StatelessWidget {
  const _ExportRow({
    required this.report,
    required this.isWeekly,
    required this.settings,
  });

  final ReportData report;
  final bool isWeekly;
  final AppSettings settings;

  Future<void> _export(BuildContext context, String kind) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Export ${isWeekly ? "weekly" : "monthly"} report ($kind)'),
        content: Text(
          'The file will be saved in the private DataWatch folder in app storage and the '
          'system share sheet will open so you can send it anywhere you like. '
          'All data comes from this device only.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Export'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final service = ReportService(DatabaseLocator.db);
    final documents = await getApplicationDocumentsDirectory();
    final dir = Directory('${documents.path}/DataWatch');
    await dir.create(recursive: true);
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final File file;
    if (kind == 'PDF') {
      final pdfBytes = await service.buildPdf(report, settings);
      file = File(
        '${dir.path}/datawatch_${isWeekly ? 'weekly' : 'monthly'}_$stamp.pdf',
      );
      await file.writeAsBytes(pdfBytes);
    } else {
      final csv = service.buildCsv(report);
      file = File(
        '${dir.path}/datawatch_${isWeekly ? 'weekly' : 'monthly'}_$stamp.csv',
      );
      await file.writeAsString(csv);
    }
    if (context.mounted) {
      await Share.shareXFiles([
        XFile(file.path),
      ], text: 'DataWatch ${isWeekly ? "weekly" : "monthly"} report');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Exported: ${file.path.split('/').last}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _export(context, 'PDF'),
            icon: const Icon(Icons.picture_as_pdf),
            label: const Text('PDF'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _export(context, 'CSV'),
            icon: const Icon(Icons.table_view),
            label: const Text('CSV'),
          ),
        ),
      ],
    );
  }
}
