import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart' as pw_pdf;
import 'package:pdf/pdf.dart' show PdfColors;
import 'package:pdf/widgets.dart' as pw;

import '../core/storage/app_database.dart';
import '../core/utils/format.dart';
import '../shared/models/app_settings.dart';
import '../shared/models/speed_test_record.dart';
import '../shared/models/usage_models.dart';
import 'usage_service.dart';

/// Aggregated report data for a period, computed ONLY from stored
/// measurements (TECHNICAL_SPEC §4.5–4.6).
class ReportData {
  ReportData({
    required this.title,
    required this.start,
    required this.end,
    required this.wifiRx,
    required this.wifiTx,
    required this.mobileRx,
    required this.mobileTx,
    required this.daily,
    required this.speedTests,
    required this.sampleCount,
    required this.daysCovered,
    required this.missingDays,
    required this.previousTotal,
  });

  final String title;
  final DateTime start;
  final DateTime end;

  final int wifiRx;
  final int wifiTx;
  final int mobileRx;
  final int mobileTx;

  final List<DailyUsage> daily;
  final List<SpeedTestRecord> speedTests;

  final int sampleCount;
  final int daysCovered;
  final int missingDays;
  final int previousTotal;

  int get wifiTotal => wifiRx + wifiTx;
  int get mobileTotal => mobileRx + mobileTx;
  int get total => wifiTotal + mobileTotal;

  int get daysWithUsage =>
      daily.where((d) => d.hasData && d.total > 0).length;

  int get dailyAverage =>
      daysWithUsage <= 0 ? 0 : (total / daysWithUsage).round();

  int get peakDayTotal =>
      daily.isEmpty ? 0 : daily.map((d) => d.total).reduce((a, b) => a > b ? a : b);

  DateTime? get peakDay =>
      daily.isEmpty ? null : daily.reduce((a, b) => a.total >= b.total ? a : b).dayLocal;

  DateTime? get lowDay {
    final withData = daily.where((d) => d.hasData).toList();
    if (withData.isEmpty) return null;
    return withData.reduce((a, b) => a.total <= b.total ? a : b).dayLocal;
  }

  int get lowDayTotal {
    final withData = daily.where((d) => d.hasData).toList();
    if (withData.isEmpty) return 0;
    return withData.map((d) => d.total).reduce((a, b) => a < b ? a : b);
  }

  List<SpeedTestRecord> get completed =>
      speedTests.where((t) => t.isCompleted).toList();

  double get avgDownload => completed.isEmpty
      ? 0
      : completed.map((t) => t.downloadBps).reduce((a, b) => a + b) /
          completed.length;

  double get avgUpload => completed.isEmpty
      ? 0
      : completed.map((t) => t.uploadBps).reduce((a, b) => a + b) /
          completed.length;

  double get bestDownload =>
      completed.isEmpty ? 0 : completed.map((t) => t.downloadBps).reduce((a, b) => a > b ? a : b);

  double? get avgLatency {
    final lats = completed.map((t) => t.latencyMs).whereType<double>().toList();
    if (lats.isEmpty) return null;
    return lats.reduce((a, b) => a + b) / lats.length;
  }

  double? get avgJitter {
    final js = completed.map((t) => t.jitterMs).whereType<double>().toList();
    if (js.isEmpty) return null;
    return js.reduce((a, b) => a + b) / js.length;
  }
}

/// Builds weekly/monthly reports, PDF and CSV exports
/// (TECHNICAL_SPEC §4.5–4.6).
class ReportService {
  ReportService(this._db);

  final AppDatabase _db;

  /// Weekly report for the 7 days ending [end].
  Future<ReportData> weekly(DateTime end, [DateTime? startOverride]) async {
    final start = startOverride ?? DateTime(end.year, end.month, end.day).subtract(const Duration(days: 7));
    return _build('Weekly report', start, end, 7);
  }

  /// Monthly report for [month]'s calendar month (local timezone).
  Future<ReportData> monthly(DateTime month) async {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1);
    return _build('Monthly report', start, end, DateTime(month.year, month.month + 1, 0).day);
  }

  Future<ReportData> _build(String title, DateTime start, DateTime end, int days) async {
    final usage = UsageService(_db);

    final period = await usage.periodUsage(start, end);
    final daily = await usage.dailyUsage(days);

    final startMs = start.toUtc().millisecondsSinceEpoch;
    final endMs = end.toUtc().millisecondsSinceEpoch;
    final tests = await _db.speedTestsBetween(startMs, endMs);

    // Previous period comparison (same length, immediately before).
    final prevLen = end.difference(start);
    final prevPeriod = await usage.periodUsage(
      start.subtract(prevLen),
      start,
    );

    final missing = daily.where((d) => !d.hasData).length;

    return ReportData(
      title: title,
      start: start,
      end: end,
      wifiRx: period.wifiRx,
      wifiTx: period.wifiTx,
      mobileRx: period.mobileRx,
      mobileTx: period.mobileTx,
      daily: daily,
      speedTests: tests,
      sampleCount: period.sampleCount,
      daysCovered: days,
      missingDays: missing,
      previousTotal: prevPeriod.total,
    );
  }

  // -----------------------------------------------------------------
  // CSV export
  // -----------------------------------------------------------------

  String buildCsv(ReportData r) {
    final buf = StringBuffer();
    buf.writeln('DataWatch ${r.title}');
    buf.writeln('period,${DateFormat('yyyy-MM-dd').format(r.start)},${DateFormat('yyyy-MM-dd').format(r.end)}');
    buf.writeln();
    buf.writeln('summary,value_bytes');
    buf.writeln('wifi_rx,${r.wifiRx}');
    buf.writeln('wifi_tx,${r.wifiTx}');
    buf.writeln('mobile_rx,${r.mobileRx}');
    buf.writeln('mobile_tx,${r.mobileTx}');
    buf.writeln('total,${r.total}');
    buf.writeln('daily_average,${r.dailyAverage}');
    buf.writeln('peak_day_total,${r.peakDayTotal}');
    buf.writeln('samples,${r.sampleCount}');
    buf.writeln('days_with_data,${r.daysWithUsage}');
    buf.writeln('missing_days,${r.missingDays}');
    buf.writeln();
    buf.writeln('daily_usage');
    buf.writeln('date,wifi_bytes,mobile_bytes,total_bytes,has_data');
    for (final d in r.daily) {
      buf.writeln(
          '${DateFormat('yyyy-MM-dd').format(d.dayLocal)},${d.wifiTotal},${d.mobileTotal},${d.total},${d.hasData}');
    }
    buf.writeln();
    buf.writeln('speed_tests');
    buf.writeln(
        'completed_at_utc,network_type,server,download_bps,upload_bps,latency_ms,jitter_ms,bytes_total,status');
    for (final t in r.speedTests) {
      buf.writeln(
          '${t.completedAt.toUtc().toIso8601String()},${t.networkType},${t.serverName},${t.downloadBps.toStringAsFixed(0)},${t.uploadBps.toStringAsFixed(0)},${t.latencyMs?.toStringAsFixed(1) ?? ''},${t.jitterMs?.toStringAsFixed(1) ?? ''},${t.totalBytes},${t.status}');
    }
    return buf.toString();
  }

  // -----------------------------------------------------------------
  // PDF export
  // -----------------------------------------------------------------

  Future<Uint8List> buildPdf(ReportData r, AppSettings settings) async {
    final doc = pw.Document();

    final theme = pw.ThemeData.withFont(
      base: pw.Font.helvetica(),
      bold: pw.Font.helveticaBold(),
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: pw_pdf.PdfPageFormat.a4,
        theme: theme,
        build: (ctx) => [
          pw.Header(
            level: 0,
            child: pw.Text('DataWatch ${r.title}',
                style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
          ),
          pw.Paragraph(
              text:
                  'Period: ${DateFormat('yyyy-MM-dd').format(r.start)} – ${DateFormat('yyyy-MM-dd').format(r.end)} · generated ${DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now())}'),
          pw.Paragraph(
              text:
                  'All figures come from measurements stored on this device. Days without monitoring appear as missing data.'),
          pw.SizedBox(height: 12),
          _pdfTable('Usage summary', [
            ['Metric', 'Value'],
            ['Wi-Fi received', Format.bytes(r.wifiRx)],
            ['Wi-Fi sent', Format.bytes(r.wifiTx)],
            ['Mobile received', Format.bytes(r.mobileRx)],
            ['Mobile sent', Format.bytes(r.mobileTx)],
            ['Total usage', Format.bytes(r.total)],
            ['Daily average', Format.bytes(r.dailyAverage)],
            ['Peak day', r.peakDay != null ? '${DateFormat('yyyy-MM-dd').format(r.peakDay!)} (${Format.bytes(r.peakDayTotal)})' : '—'],
            ['Lowest day', r.lowDay != null ? '${DateFormat('yyyy-MM-dd').format(r.lowDay!)} (${Format.bytes(r.lowDayTotal)})' : '—'],
            ['Snapshots', '${r.sampleCount}'],
            ['Days with data', '${r.daysWithUsage} / ${r.daysCovered}'],
            ['Missing days', '${r.missingDays}'],
            ['Previous period', Format.bytes(r.previousTotal)],
          ]),
          pw.SizedBox(height: 16),
          _pdfTable('Speed tests', [
            ['Metric', 'Value'],
            ['Completed tests', '${r.completed.length}'],
            ['Average download', Format.speed(r.avgDownload)],
            ['Average upload', Format.speed(r.avgUpload)],
            ['Best download', Format.speed(r.bestDownload)],
            ['Average latency', r.avgLatency != null ? Format.latency(r.avgLatency!) : '—'],
            ['Average jitter', r.avgJitter != null ? Format.latency(r.avgJitter!) : '—'],
          ]),
          pw.SizedBox(height: 16),
          _pdfTable('Daily usage', [
            ['Date', 'Wi-Fi', 'Mobile', 'Total', 'Data'],
            for (final d in r.daily)
              [
                DateFormat('yyyy-MM-dd').format(d.dayLocal),
                Format.bytes(d.wifiTotal),
                Format.bytes(d.mobileTotal),
                Format.bytes(d.total),
                d.hasData ? 'yes' : 'no data',
              ],
          ]),
          if (settings.dataAllowanceBytes > 0) ...[
            pw.SizedBox(height: 16),
            _pdfTable('Allowance', [
              ['Metric', 'Value'],
              ['Mobile allowance', Format.bytes(settings.dataAllowanceBytes)],
              ['Mobile used (cycle-to-date)', Format.bytes(r.mobileTotal)],
              [
                'Allowance used',
                '${(r.mobileTotal * 100 / settings.dataAllowanceBytes).toStringAsFixed(0)}%'
              ],
            ]),
          ],
          pw.Footer(
              title: pw.Text(
                  'Generated locally by DataWatch · datawatch-report')),
        ],
      ),
    );

    return doc.save();
  }

  pw.Widget _pdfTable(String title, List<List<String>> rows) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(title,
            style: const pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 6),
        pw.TableHelper.fromTextArray(
          headerStyle: const pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
          cellStyle: const pw.TextStyle(fontSize: 9),
          headerDecoration: pw.BoxDecoration(color: PdfColors.grey200),
          data: rows,
          border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
        ),
      ],
    );
  }
}
