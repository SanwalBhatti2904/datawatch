import 'package:flutter_test/flutter_test.dart';
import 'package:datawatch/core/utils/format.dart';

void main() {
  test('bytes formatting', () {
    expect(Format.bytes(500), '500 B');
    expect(Format.bytes(1024 * 1024 * 3.2.toInt()), contains('MB'));
  });

  test('speed formatting', () {
    expect(Format.speed(1.5e6), '1.5 Mbps');
    expect(Format.speed(999.0), '999 bps');
  });

  test('latency formatting', () {
    expect(Format.latency(25.4), '25 ms');
    expect(Format.latency(-1), '—');
  });
}
