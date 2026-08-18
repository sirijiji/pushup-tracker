import 'package:flutter_test/flutter_test.dart';

import 'package:pushup_tracker/models/day_log.dart';

void main() {
  group('DayLog key formatting', () {
    test('formats device-local dates as ISO date keys', () {
      expect(DayLog.formatKey(DateTime(2026, 8, 18)), '2026-08-18');
      expect(DayLog.formatKey(DateTime(2026, 8, 18, 23, 30)), '2026-08-18');
      expect(DayLog.formatKey(DateTime(2026, 1, 3)), '2026-01-03');
    });

    test('parses ISO date keys back to date-only local dates', () {
      final day = DayLog.parseKey('2026-08-18');
      expect(day, DateTime(2026, 8, 18));
      expect(day, DayLog.dateKey(day));
    });
  });

  group('DayLog serialization round-trip', () {
    test('encode then decode preserves every count', () {
      final original = DayLog(
        entries: {
          DateTime(2026, 8, 16): 24,
          DateTime(2026, 8, 17): 50,
          DateTime(2026, 8, 18): 3,
        },
      );

      final decoded = DayLog.decode(original.encode());

      expect(decoded.countFor(DateTime(2026, 8, 16)), 24);
      expect(decoded.countFor(DateTime(2026, 8, 17)), 50);
      expect(decoded.countFor(DateTime(2026, 8, 18)), 3);
      expect(decoded.entries, original.entries);
    });

    test('decode rejects non-map JSON', () {
      expect(() => DayLog.decode('[1, 2, 3]'), throwsFormatException);
    });
  });

  group('DayLog add and reset', () {
    test('add accumulates counts for a day', () {
      final log = DayLog();
      log.add(DateTime(2026, 8, 18), 1);
      log.add(DateTime(2026, 8, 18, 9, 15), 10);
      expect(log.countFor(DateTime(2026, 8, 18)), 11);
    });

    test('reset clears a day and leaves others intact', () {
      final log = DayLog(
        entries: {DateTime(2026, 8, 17): 30, DateTime(2026, 8, 18): 12},
      );
      log.reset(DateTime(2026, 8, 18));
      expect(log.countFor(DateTime(2026, 8, 18)), 0);
      expect(log.countFor(DateTime(2026, 8, 17)), 30);
    });
  });
}
