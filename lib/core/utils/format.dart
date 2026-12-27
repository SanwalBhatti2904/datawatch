
import 'package:intl/intl.dart';

/// Formats byte counts and speeds with consistent units
/// (DESIGN_SPEC §4 tabular numerals; TECHNICAL_SPEC §5 display units).
class Format {
  Format._();

  /// Bytes → human readable (decimal MB/GB by default).
  static String bytes(int bytes, {bool binary = false}) {
    if (bytes < 0) return '—';
    if (bytes < 1024) return '$bytes B';
    const unitsDecimal = ['KB', 'MB', 'GB', 'TB'];
    const unitsBinary = ['KiB', 'MiB', 'GiB', 'TiB'];
    final units = binary ? unitsBinary : unitsDecimal;
    final divisor = binary ? 1024.0 : 1000.0;
    var value = bytes.toDouble();
    var unit = -1;
    do {
      value /= divisor;
      unit++;
    } while (value >= divisor && unit < units.length - 1);
    return '${value.toStringAsFixed(value >= 100 ? 0 : 1)} ${units[unit]}';
  }

  /// Bits per second → 'x Mbps' / 'x kbps'.
  static String speed(double bps) {
    if (bps < 0 || bps.isNaN) return '—';
    if (bps >= 1e9) return '${(bps / 1e9).toStringAsFixed(2)} Gbps';
    if (bps >= 1e6) return '${(bps / 1e6).toStringAsFixed(1)} Mbps';
    if (bps >= 1e3) return '${(bps / 1e3).toStringAsFixed(0)} kbps';
    return '${bps.toStringAsFixed(0)} bps';
  }

  /// Milliseconds → 'x ms'.
  static String latency(double ms) {
    if (ms.isNaN || ms < 0) return '—';
    if (ms >= 1000) return '${(ms / 1000).toStringAsFixed(2)} s';
    return '${ms.toStringAsFixed(0)} ms';
  }

  /// Short time for "last updated" labels.
  static String timeOfDay(DateTime dt) =>
      DateFormat('HH:mm:ss').format(dt.toLocal());

  static String date(DateTime dt) => DateFormat('EEE, MMM d').format(dt);

  static String dateShort(DateTime dt) => DateFormat('MMM d').format(dt);

  static String dateTime(DateTime dt) =>
      DateFormat('EEE, MMM d, HH:mm').format(dt.toLocal());

  static String monthDay(DateTime dt) => DateFormat('d MMM').format(dt);

  /// Percent for allowance progress.
  static String percent(double value) => '${value.toStringAsFixed(0)}%';
}
