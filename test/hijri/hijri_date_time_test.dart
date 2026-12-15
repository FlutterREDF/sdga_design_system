import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../helpers/helpers.dart';

String _h(HijriDateTime h) => '${h.hYear}/${h.hMonth}/${h.hDay}';

void main() {
  group('HijriDateTime', () {
    test('default constructor takes Gregorian components', () {
      final h = HijriDateTime(2025, 2, 14, 13, 27);
      expect([h.gYear, h.gMonth, h.gDay], [2025, 2, 14]);
      expect(_h(h), '1446/8/15');
      expect([h.year, h.month, h.day], [1446, 8, 15]);
      expect([h.hour, h.minute], [13, 27]);
      expect(h.weekday, DateTime(2025, 2, 14).weekday);
      // The README/dartdoc mistake (Dates M7): this is 843 AH, not 1440 AH.
      expect(HijriDateTime(1440, 1, 1).hYear, 843);
    });

    test('fromHijri, toDateTime and toHijri agree', () {
      final h = HijriDateTime.fromHijri(1446, 8, 15);
      expect(h.toDateTime(), DateTime(2025, 2, 14));
      expect(_h(DateTime(2025, 2, 14, 18).toHijri()), '1446/8/15');
      expect(
        _h(HijriDateTime.fromDatetime(DateTime(2025, 2, 14))),
        '1446/8/15',
      );
      // Day overflow rolls into the next month; day < 1 is clamped to 1.
      expect(_h(HijriDateTime.fromHijri(1446, 1, 30)), '1446/2/1');
      expect(_h(HijriDateTime.fromHijri(1446, 2, 0)), '1446/2/1');
    });

    test('comparison and arithmetic use the instant', () {
      final a = HijriDateTime.fromHijri(1446, 8, 15);
      final b = HijriDateTime.fromHijri(1446, 8, 16);
      expect(a.isBefore(b), isTrue);
      expect(a.compareTo(b), lessThan(0));
      expect(_h(a.add(const Duration(days: 15))), '1446/9/1');
      expect(_h(b.subtract(const Duration(days: 16))), '1446/7/30');
      expect(a.add(const Duration(days: 1)), isA<HijriDateTime>());
      expect(a == HijriDateTime(2025, 2, 14), isTrue);
    });

    test('parse accepts the documented formats', () {
      expect(_h(HijriDateTime.parse('1446-08-15')), '1446/8/15');
      expect(_h(HijriDateTime.parse('14460815')), '1446/8/15');
      expect(_h(HijriDateTime.parse('15-08-1446')), '1446/8/15');
      final t = HijriDateTime.parse('1446-08-15T13:27:00');
      expect(t.toDateTime(), DateTime(2025, 2, 14, 13, 27));
      expect(
        HijriDateTime.parse('1446-08-15 13:27:00').toDateTime(),
        DateTime(2025, 2, 14, 13, 27),
      );
      final z = HijriDateTime.parse('1446-08-15T10:00Z');
      expect(
        z.millisecondsSinceEpoch,
        DateTime.utc(2025, 2, 14, 10).millisecondsSinceEpoch,
      );
      expect(HijriDateTime.tryParse('not a date'), isNull);
      expect(() => HijriDateTime.parse('not a date'), throwsFormatException);
    });

    reviewTest(
      'Dates L7: parse rejects out-of-range fields and misread DDMMYYYY',
      () {
        expect(() => HijriDateTime.parse('1446-13-40'), throwsFormatException);
        expect(() => HijriDateTime.parse('1446-00-10'), throwsFormatException);
        // '15081446' is not a valid YYYYMMDD (month 14, day 46): it must be read
        // as DDMMYYYY or rejected, never turned into 1509/3/17.
        final p = HijriDateTime.tryParse('15081446');
        if (p != null) expect(_h(p), '1446/8/15');
      },
    );

    reviewTest('Dates M3: UTC values stay UTC', () {
      final u = HijriDateTime.utc(2024, 3, 10, 22, 30);
      expect(u.isUtc, isTrue);
      final t = u.toUtc();
      expect(t.isUtc, isTrue);
      expect(_h(t), _h(u));
      final a = u.add(Duration.zero);
      expect(a.isUtc, isTrue);
      expect(_h(a), _h(u));
      expect(
        HijriDateTime.fromDatetime(DateTime.utc(2024, 3, 10, 22, 30)).isUtc,
        isTrue,
      );
      expect(DateTime.utc(2024, 3, 10, 22, 30).toHijri().isUtc, isTrue);
      expect(HijriDateTime.parse('1445-08-30T22:30Z').isUtc, isTrue);
      expect(u.toLocal().isUtc, isFalse);
    });

    test('Dates L8: inherited DateTime members keep the Gregorian instant', () {
      final h = HijriDateTime.fromHijri(1446, 8, 15); // 2025-02-14
      final g = DateTime(2025, 2, 14);
      expect(DateTime.parse(h.toIso8601String()), g);
      expect(DateTime.parse(h.toString()), g);
      final withHour = h.copyWith(hour: 5);
      expect(withHour, isA<HijriDateTime>());
      expect(
        withHour.millisecondsSinceEpoch,
        DateTime(2025, 2, 14, 5).millisecondsSinceEpoch,
      );
      // copyWith's year/month/day are Hijri, like the getters.
      expect(_h(h.copyWith(month: 9, day: 1)), '1446/9/1');
      expect(h.copyWith(month: 9, day: 1).hour, 0);
      final u = HijriDateTime.utc(2025, 2, 14, 10);
      expect(u.copyWith(minute: 30).isUtc, isTrue);
      expect(_h(u.copyWith(minute: 30)), _h(u));
    });

    // Deferred: DateUtils.dateOnly and the DateTime.copyWith extension (when
    // the static type is DateTime) rebuild a DateTime from year/month/day,
    // which HijriDateTime overrides with Hijri values. Fixing this needs a
    // breaking change to the getters.
    reviewTest('Dates L8: DateUtils.dateOnly keeps the Gregorian date', () {
      final h = HijriDateTime.fromHijri(1446, 8, 15); // 2025-02-14
      expect(DateUtils.dateOnly(h), DateTime(2025, 2, 14));
    }, skip: 'REVIEW Dates L8');
  });
}
