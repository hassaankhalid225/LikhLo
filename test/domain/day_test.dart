import 'package:flutter_test/flutter_test.dart';
import 'package:likhlo/domain/day.dart';

void main() {
  test('days round-trip and ignore the time of day', () {
    expect(epochDay(DateTime(1970)), 0);
    expect(epochDay(DateTime(1970, 1, 2, 23, 59)), 1);
    expect(epochDay(DateTime(1969, 12, 31, 23)), -1);
    for (final d in [DateTime(2024, 2, 29), DateTime(2026, 12, 31)]) {
      expect(dateFromEpochDay(epochDay(d)), d);
    }
  });

  test('ISO text is strict', () {
    final day = epochDay(DateTime(2026, 6, 15));
    expect(isoDay(day), '2026-06-15');
    expect(parseIsoDay('2026-06-15'), day);
    for (final bad in ['2026-02-30', '2026-13-01', '15-06-2026', '2026-6-1']) {
      expect(parseIsoDay(bad), isNull, reason: bad);
    }
  });
}
