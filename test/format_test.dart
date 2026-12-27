import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_test/flutter_test.dart';
import 'package:deskfit/core/format.dart';

void main() {
  group('dates', () {
    test('dateKey pads month and day', () {
      expect(dateKey(DateTime(2026, 1, 5)), '2026-01-05');
    });

    test('parseKey reads valid keys and rejects bad ones', () {
      expect(parseKey('2026-01-05'), DateTime(2026, 1, 5));
      expect(parseKey('not a date'), isNull);
      expect(parseKey(null), isNull);
    });

    test('sameDay ignores the time of day', () {
      expect(
        sameDay(DateTime(2026, 5, 1, 8), DateTime(2026, 5, 1, 23)),
        isTrue,
      );
      expect(sameDay(DateTime(2026, 5, 1), DateTime(2026, 5, 2)), isFalse);
    });

    test('addDays crosses month and year boundaries', () {
      expect(addDays(DateTime(2026, 12, 31), 1), DateTime(2027, 1, 1));
      expect(addDays(DateTime(2026, 3, 1), -1), DateTime(2026, 2, 28));
    });

    test('daysBetween counts whole days', () {
      expect(daysBetween(DateTime(2026, 12, 27), DateTime(2026, 12, 28)), 1);
      expect(daysBetween(DateTime(2026, 12, 28), DateTime(2026, 12, 27)), -1);
      expect(daysBetween(DateTime(2026, 3, 28), DateTime(2026, 3, 30)), 2);
    });

    test('dayRelative names today, tomorrow and yesterday', () {
      expect(dayRelative(today()), 'Today');
      expect(dayRelative(addDays(today(), 1)), 'Tomorrow');
      expect(dayRelative(addDays(today(), -1)), 'Yesterday');
    });

    test('rangeLabel shortens ranges inside one month', () {
      expect(
        rangeLabel(DateTime(2026, 10, 14), DateTime(2026, 10, 20)),
        'Oct 14–20',
      );
      expect(
        rangeLabel(DateTime(2026, 10, 28), DateTime(2026, 11, 3)),
        'Oct 28–Nov 3',
      );
    });
  });

  group('numbers and units', () {
    test('frac clamps between 0 and 1 and handles zero goals', () {
      expect(frac(5, 10), 0.5);
      expect(frac(20, 10), 1.0);
      expect(frac(1, 0), 0.0);
    });

    test('fmtMl adds thousands separators', () {
      expect(fmtMl(250), '250 ml');
      expect(fmtMl(1200), '1,200 ml');
    });

    test('fmtL converts millilitres to litres', () {
      expect(fmtL(1200), '1.2 L');
      expect(fmtL(2000, 0), '2 L');
      expect(fmtL(1890, 2), '1.89 L');
    });
  });

  group('time', () {
    test('hhmm pads hours and minutes', () {
      expect(hhmm(const TimeOfDay(hour: 7, minute: 5)), '07:05');
    });

    test('parseTime reads HH:mm and falls back to 09:00', () {
      expect(parseTime('07:30'), const TimeOfDay(hour: 7, minute: 30));
      expect(parseTime('abc'), const TimeOfDay(hour: 9, minute: 0));
      expect(parseTime('9'), const TimeOfDay(hour: 9, minute: 0));
    });

    test('clock formats seconds as mm:ss and never goes negative', () {
      expect(clock(42), '00:42');
      expect(clock(3725), '62:05');
      expect(clock(-5), '00:00');
    });
  });

  group('daysLabel', () {
    test('describes common selections', () {
      expect(daysLabel([1, 2, 3, 4, 5]), 'Monday to Friday');
      expect(daysLabel([1, 2, 3, 4, 5, 6, 7]), 'Every day');
      expect(daysLabel([]), 'No days selected');
      expect(daysLabel([6]), 'Saturday');
    });

    test('sorts days and lists gaps', () {
      expect(daysLabel([3, 1, 2]), 'Monday to Wednesday');
      expect(daysLabel([1, 3, 5]), 'Monday, Wednesday, Friday');
    });
  });
}
