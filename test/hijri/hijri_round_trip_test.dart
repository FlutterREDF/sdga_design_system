import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../helpers/helpers.dart';

/// First and last Gregorian days covered by the Umm al-Qura table
/// (1 Muharram 1343 .. 29 Dhu al-Hijjah 1500).
final _tableStart = DateTime(1924, 8, 1);
final _tableEnd = DateTime(2077, 11, 16);

/// Months whose table entries are 28 or 31 days long (REVIEW Dates M1).
const _malformedMonths = {
  (1343, 9), (1345, 5), (1345, 8), (1348, 11),
  (1348, 12), (1349, 10), (1349, 11), (1364, 8),
};

String _h(HijriDateTime h) => '${h.hYear}/${h.hMonth}/${h.hDay}';
String _g(DateTime d) => '${d.year}-${d.month}-${d.day}';

/// The true number of days in Hijri month (y, m), computed on UTC
/// calendar days so DST cannot shorten it.
int _utcDaysInMonth(int y, int m) {
  final a = HijriDateTime.fromHijri(y, m, 1);
  final b = HijriDateTime.fromHijri(m == 12 ? y + 1 : y, m == 12 ? 1 : m + 1, 1);
  return DateTime.utc(b.gYear, b.gMonth, b.gDay)
      .difference(DateTime.utc(a.gYear, a.gMonth, a.gDay))
      .inDays;
}

void main() {
  test('known Umm al-Qura anchors', () {
    const anchors = [
      // hijri y, m, d -> gregorian y, m, d
      [1343, 1, 1, 1924, 8, 1],
      [1445, 9, 1, 2024, 3, 11],
      [1446, 1, 1, 2024, 7, 7],
      [1446, 9, 1, 2025, 3, 1],
      [1446, 10, 1, 2025, 3, 30],
      [1447, 1, 1, 2025, 6, 26],
    ];
    for (final a in anchors) {
      final h = HijriDateTime.fromHijri(a[0], a[1], a[2]);
      expect([h.gYear, h.gMonth, h.gDay], [a[3], a[4], a[5]], reason: '$a');
      final back = DateTime(a[3], a[4], a[5]).toHijri();
      expect([back.hYear, back.hMonth, back.hDay], [a[0], a[1], a[2]], reason: '$a');
    }
  });

  test('Gregorian -> Hijri -> Gregorian for every day in the table range', () {
    var days = 0;
    final failures = <String>[];
    HijriDateTime? prev;
    for (var d = _tableStart;
        !d.isAfter(_tableEnd);
        d = DateTime(d.year, d.month, d.day + 1)) {
      days++;
      final h = HijriDateTime(d.year, d.month, d.day);
      final back = HijriDateTime.fromHijri(h.hYear, h.hMonth, h.hDay);
      if (back.gYear != d.year || back.gMonth != d.month || back.gDay != d.day) {
        failures.add('rt ${_g(d)} -> ${_h(h)} -> ${_g(back.toDateTime())}');
      }
      if (h.hWeekday != d.weekday) failures.add('weekday ${_g(d)}');

      final inBadMonth = _malformedMonths.contains((h.hYear, h.hMonth)) ||
          (prev != null && _malformedMonths.contains((prev.hYear, prev.hMonth)));
      if (!inBadMonth) {
        if (h.hDay < 1 || h.hDay > 30) failures.add('day ${_g(d)} -> ${_h(h)}');
        if (prev != null) {
          final sameMonth = h.hYear == prev.hYear &&
              h.hMonth == prev.hMonth &&
              h.hDay == prev.hDay + 1;
          final nextMonth = h.hDay == 1 &&
              (prev.hDay == 29 || prev.hDay == 30) &&
              ((h.hYear == prev.hYear && h.hMonth == prev.hMonth + 1) ||
                  (h.hYear == prev.hYear + 1 && h.hMonth == 1 && prev.hMonth == 12));
          if (!sameMonth && !nextMonth) {
            failures.add('sequence ${_h(prev)} -> ${_h(h)} at ${_g(d)}');
          }
        }
      }
      prev = h;
    }
    expect(days, greaterThan(55000));
    expect(failures.take(20), isEmpty, reason: '${failures.length} failures');
    expect(_h(prev!), '1500/12/${prev.hDay}');
  });

  test('Hijri -> Gregorian -> Hijri for every day of 1343..1500', () {
    final failures = <String>[];
    for (var y = 1343; y <= 1500; y++) {
      for (var m = 1; m <= 12; m++) {
        final len = _utcDaysInMonth(y, m);
        if (!_malformedMonths.contains((y, m)) && (len < 29 || len > 30)) {
          failures.add('length $y/$m = $len');
        }
        for (var d = 1; d <= len; d++) {
          final h = HijriDateTime.fromHijri(y, m, d);
          if (h.hYear != y || h.hMonth != m || h.hDay != d) {
            failures.add('$y/$m/$d -> ${_g(h.toDateTime())} -> ${_h(h)}');
          }
          if (h.year != y || h.month != m || h.day != d) {
            failures.add('getters $y/$m/$d');
          }
        }
      }
    }
    expect(failures.take(20), isEmpty, reason: '${failures.length} failures');
  });

  reviewTest('Dates M1: the Umm al-Qura table has no 28- or 31-day months', () {
    for (final (y, m) in _malformedMonths) {
      expect(_utcDaysInMonth(y, m), inInclusiveRange(29, 30), reason: '$y/$m');
    }
    // Day 31 is never produced and day 29 always exists.
    final h = DateTime(1926, 12, 6).toHijri();
    expect(h.hDay, lessThanOrEqualTo(30), reason: _h(h));
    final d29 = HijriDateTime.fromHijri(1343, 9, 29);
    expect(_h(d29), '1343/9/29');
  }, skip: 'REVIEW Dates M1');

  reviewTest('Dates M2: dates after the table end never get day > 30', () {
    final failures = <String>[];
    HijriDateTime? prev;
    for (var d = _tableEnd.add(const Duration(days: 1));
        d.isBefore(DateTime(2078, 6, 1));
        d = DateTime(d.year, d.month, d.day + 1)) {
      final h = d.toHijri();
      if (h.hDay < 1 || h.hDay > 30) failures.add('${_g(d)} -> ${_h(h)}');
      if (prev != null && h.hDay != prev.hDay + 1 && h.hDay != 1) {
        failures.add('sequence ${_h(prev)} -> ${_h(h)}');
      }
      prev = h;
    }
    expect(failures.take(5), isEmpty, reason: '${failures.length} failures');
    final first = HijriDateTime.fromHijri(1501, 2, 1);
    expect(_h(first), '1501/2/1');
  }, skip: 'REVIEW Dates M2');

  reviewTest('Dates M9: dates just before 1 Muharram 1343 get valid days', () {
    for (var d = DateTime(1924, 7, 15);
        d.isBefore(_tableStart);
        d = DateTime(d.year, d.month, d.day + 1)) {
      final h = d.toHijri();
      expect(h.hDay, inInclusiveRange(1, 30), reason: '${_g(d)} -> ${_h(h)}');
      expect((h.hYear, h.hMonth), (1342, 12), reason: '${_g(d)} -> ${_h(h)}');
    }
    final h = HijriDateTime.fromHijri(1342, 12, 20);
    expect(_h(h), '1342/12/20');
  }, skip: 'REVIEW Dates M9');
}
