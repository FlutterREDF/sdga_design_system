import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../helpers/helpers.dart';

const _loc = DefaultMaterialLocalizations();
const _en = HijriCalendarDelegate();
const _ar = HijriCalendarDelegate(locale: 'ar');
const _arDigits = HijriCalendarDelegate(locale: 'ar', useArabicNumerals: true);

String _h(DateTime? d) {
  final h = d! as HijriDateTime;
  return '${h.hYear}/${h.hMonth}/${h.hDay}';
}

/// The true length of Hijri month (y, m), counted on UTC calendar days.
int _utcDaysInMonth(int y, int m) {
  final a = HijriDateTime.fromHijri(y, m, 1);
  final b = HijriDateTime.fromHijri(
    m == 12 ? y + 1 : y,
    m == 12 ? 1 : m + 1,
    1,
  );
  return DateTime.utc(
    b.gYear,
    b.gMonth,
    b.gDay,
  ).difference(DateTime.utc(a.gYear, a.gMonth, a.gDay)).inDays;
}

void main() {
  group('HijriCalendarDelegate basics', () {
    test('now / getMonth / getDay / dateOnly', () {
      final now = _en.now();
      expect(now, isA<HijriDateTime>());
      expect(_h(_en.getMonth(1446, 9)), '1446/9/1');
      expect(_h(_en.getDay(1446, 9, 15)), '1446/9/15');

      final withTime = HijriDateTime(2025, 3, 15, 13, 45, 10);
      final dateOnly = _en.dateOnly(withTime);
      expect(_h(dateOnly), _h(withTime));
      expect([dateOnly.hour, dateOnly.minute, dateOnly.second], [0, 0, 0]);
    });

    test('monthDelta counts Hijri months', () {
      final a = HijriDateTime.fromHijri(1445, 11, 20);
      expect(_en.monthDelta(a, HijriDateTime.fromHijri(1445, 11, 1)), 0);
      expect(_en.monthDelta(a, HijriDateTime.fromHijri(1446, 2, 1)), 3);
      expect(_en.monthDelta(a, HijriDateTime.fromHijri(1444, 11, 1)), -12);
    });

    test('addMonthsToMonthDate with non-negative offsets', () {
      final base = HijriDateTime.fromHijri(1446, 3, 17);
      expect(_h(_en.addMonthsToMonthDate(base, 0)), '1446/3/1');
      expect(_h(_en.addMonthsToMonthDate(base, 1)), '1446/4/1');
      expect(_h(_en.addMonthsToMonthDate(base, 9)), '1446/12/1');
      expect(_h(_en.addMonthsToMonthDate(base, 10)), '1447/1/1');
      expect(_h(_en.addMonthsToMonthDate(base, 12)), '1447/3/1');
      expect(_h(_en.addMonthsToMonthDate(base, 34)), '1449/1/1');
    });

    test('addMonthsToMonthDate with small negative offsets', () {
      final base = HijriDateTime.fromHijri(1446, 3, 1);
      expect(_h(_en.addMonthsToMonthDate(base, -1)), '1446/2/1');
      expect(_h(_en.addMonthsToMonthDate(base, -2)), '1446/1/1');
      expect(_h(_en.addMonthsToMonthDate(base, -3)), '1445/12/1');
    });

    reviewTest(
      'Dates M5: addMonthsToMonthDate with negative offsets crossing a year',
      () {
        final base = HijriDateTime.fromHijri(1446, 3, 1);
        expect(_h(_en.addMonthsToMonthDate(base, -12)), '1445/3/1');
        expect(_h(_en.addMonthsToMonthDate(base, -13)), '1445/2/1');
        expect(_h(_en.addMonthsToMonthDate(base, -14)), '1445/1/1');
        expect(_h(_en.addMonthsToMonthDate(base, -15)), '1444/12/1');
        expect(_h(_en.addMonthsToMonthDate(base, -27)), '1443/12/1');
      },
    );

    test('addDaysToDate moves by whole days', () {
      final d = HijriDateTime.fromHijri(1446, 8, 29);
      expect(_h(_en.addDaysToDate(d, 1)), '1446/9/1');
      expect(_h(_en.addDaysToDate(d, -29)), '1446/7/30');
    });

    test('firstDayOffset follows firstDayOfWeekIndex', () {
      // 1 Ramadan 1446 = Saturday 2025-03-01. Default locale starts on Sunday.
      expect(_loc.firstDayOfWeekIndex, 0);
      expect(_en.firstDayOffset(1446, 9, _loc), 6);
    });

    // Months without a DST transition in any common zone. The full-range
    // check lives in the Dates H1 test below.
    test('getDaysInMonth for months without DST transitions', () {
      expect(_en.getDaysInMonth(1446, 1), 29);
      expect(_en.getDaysInMonth(1446, 2), 30);
    });

    // Only fails in a timezone with DST (e.g. TZ=America/New_York); in
    // Asia/Riyadh local midnight differences are always whole days.
    reviewTest(
      'Dates H1: getDaysInMonth is not shortened by DST transitions',
      () {
        final mismatches = <String>[];
        for (var y = 1440; y <= 1450; y++) {
          for (var m = 1; m <= 12; m++) {
            final n = _en.getDaysInMonth(y, m);
            final real = _utcDaysInMonth(y, m);
            if (n != real) mismatches.add('$y/$m: $n != $real');
          }
        }
        expect(mismatches, isEmpty);
        expect(_en.getDaysInMonth(1446, 9), 29); // contains 2025-03-09 (US DST)
      },
    );

    // Only fails in a timezone with DST (e.g. TZ=America/New_York).
    reviewTest(
      'Dates L4: addDaysToDate adds calendar days, not 24h durations',
      () {
        for (final g in [
          DateTime(2025, 11, 2),
          DateTime(2025, 3, 9),
          DateTime(2025, 3, 30),
          DateTime(2025, 10, 26),
        ]) {
          final d = HijriDateTime(g.year, g.month, g.day);
          final next = _en.addDaysToDate(d, 1);
          final expected = DateTime(g.year, g.month, g.day + 1);
          expect(
            [next.gYear, next.gMonth, next.gDay],
            [expected.year, expected.month, expected.day],
            reason: '$g',
          );
          expect(next.hour, 0, reason: '$g');
        }
      },
    );
  });

  group('formatting', () {
    final h = HijriDateTime.fromHijri(1446, 9, 15); // Saturday

    test('English', () {
      expect(_en.formatMonthYear(h, _loc), 'Ramadan 1446');
      expect(_en.formatYear(1446, _loc), '1446');
      expect(_en.formatDay(h, _loc), '15');
      expect(_en.formatDay(HijriDateTime.fromHijri(1446, 9, 5), _loc), '5');
      expect(_en.formatMediumDate(h, _loc), 'Sat, Ramadan 15');
      expect(_en.formatShortMonthDay(h, _loc), 'Ramadan 15');
      expect(_en.formatShortDate(h, _loc), 'Ramadan 15, 1446');
      expect(_en.formatFullDate(h, _loc), 'Saturday, Ramadan 15, 1446');
      expect(_en.formatCompactDate(h, _loc), '15/09/1446');
      expect(_en.dateHelpText(_loc), 'dd/mm/yyyy');
    });

    test('Arabic', () {
      expect(_ar.formatMonthYear(h, _loc), 'رمضان 1446');
      expect(_ar.formatFullDate(h, _loc), 'السبت, رمضان 15, 1446');
      expect(_ar.formatCompactDate(h, _loc), '15/09/1446');
      expect(_ar.formatDay(h, _loc), '15');
      expect(_arDigits.formatDay(h, _loc), '١٥');
      expect(_arDigits.formatMonthYear(h, _loc), 'رمضان ١٤٤٦');
      expect(_arDigits.formatYear(1446, _loc), '١٤٤٦');
      expect(_arDigits.formatCompactDate(h, _loc), '١٥/٠٩/١٤٤٦');
    });

    reviewTest('Dates L5: compact format is zero-padded as dd/mm/yyyy', () {
      final d = HijriDateTime.fromHijri(1446, 8, 5);
      expect(_en.formatCompactDate(d, _loc), '05/08/1446');
    });
  });

  group('parseCompactDate', () {
    test('parses its own (Western digit) output and both separators', () {
      for (final d in [
        HijriDateTime.fromHijri(1446, 8, 15),
        HijriDateTime.fromHijri(1446, 1, 1),
        HijriDateTime.fromHijri(1500, 12, 29),
      ]) {
        expect(
          _h(_en.parseCompactDate(_en.formatCompactDate(d, _loc), _loc)),
          _h(d),
        );
        expect(
          _h(_ar.parseCompactDate(_ar.formatCompactDate(d, _loc), _loc)),
          _h(d),
        );
      }
      expect(_h(_en.parseCompactDate('15-8-1446', _loc)), '1446/8/15');
      expect(_h(_en.parseCompactDate('05/08/1446', _loc)), '1446/8/5');
    });

    test('rejects malformed input', () {
      for (final s in [
        null,
        '',
        'abc',
        '15/8',
        '1/2/3/4',
        '0/8/1446',
        '31/8/1446',
        '15/13/1446',
        '15/0/1446',
        'x/8/1446',
      ]) {
        expect(_en.parseCompactDate(s, _loc), isNull, reason: s);
      }
    });

    reviewTest(
      'Dates H2: with useArabicNumerals the delegate parses its own output',
      () {
        final d = HijriDateTime.fromHijri(1446, 8, 15);
        final s = _arDigits.formatCompactDate(d, _loc);
        expect(s, '١٥/٠٨/١٤٤٦');
        final parsed = _arDigits.parseCompactDate(s, _loc);
        expect(parsed, isNotNull, reason: 'could not parse "$s"');
        expect(_h(parsed), '1446/8/15');
        // Arabic-keyboard input is accepted too.
        expect(_h(_arDigits.parseCompactDate('١/٩/١٤٤٦', _loc)), '1446/9/1');
      },
    );

    reviewTest('Dates M4: day 30 is rejected in a 29-day month', () {
      expect(_en.getDaysInMonth(1446, 1), 29);
      expect(_en.parseCompactDate('30/1/1446', _loc), isNull);
      expect(_h(_en.parseCompactDate('30/2/1446', _loc)), '1446/2/30');
    });
  });
}
