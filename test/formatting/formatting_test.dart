import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show Intl;
import 'package:sdga_design_system/sdga_design_system.dart';

void main() {
  group('SDGADateFormat.long', () {
    final DateTime thursday = DateTime(2026, 12, 17);
    test('Gregorian, English and Arabic, with or without the weekday', () {
      expect(SDGADateFormat.long(thursday), '17 December 2026');
      expect(
        SDGADateFormat.long(thursday, locale: const Locale('ar', 'SA')),
        '17 ديسمبر 2026',
      );
      expect(
        SDGADateFormat.long(thursday, withWeekday: true),
        'Thursday, 17 December 2026',
      );
      expect(
        SDGADateFormat.long(
          thursday,
          locale: const Locale('ar'),
          withWeekday: true,
        ),
        'الخميس، 17 ديسمبر 2026',
      );
      expect(
        SDGADateFormat.long(
          thursday,
          locale: const Locale('ar'),
          useArabicNumerals: true,
        ),
        '١٧ ديسمبر ٢٠٢٦',
      );
    });

    test('Hijri dates use Hijri months and an era', () {
      final HijriDateTime hijri = HijriDateTime.fromHijri(1448, 7, 11);
      expect(SDGADateFormat.long(hijri), '11 Rajab 1448 AH');
      expect(
        SDGADateFormat.long(hijri, locale: const Locale('ar')),
        '11 رجب 1448 هـ',
      );
      final String weekday = SDGADateFormat.long(
        hijri,
        locale: const Locale('ar'),
        withWeekday: true,
      );
      expect(weekday, endsWith('، 11 رجب 1448 هـ'));
      expect(
        weekday,
        startsWith(
          SDGADateFormat.long(
            hijri.toDateTime(),
            locale: const Locale('ar'),
            withWeekday: true,
          ).split('،').first,
        ),
      );
    });
  });

  group('SDGADateFormat.compactDateTime', () {
    final DateTime afternoon = DateTime(2026, 12, 17, 14, 45);
    test('12-hour time with an English or Arabic marker', () {
      expect(
        SDGADateFormat.compactDateTime(afternoon),
        '17/12/2026 – 02:45 PM',
      );
      expect(
        SDGADateFormat.compactDateTime(afternoon, locale: const Locale('ar')),
        '17/12/2026 – 02:45 م',
      );
      expect(
        SDGADateFormat.compactDateTime(
          DateTime(2026, 12, 17, 0, 5),
          locale: const Locale('ar', 'SA'),
        ),
        '17/12/2026 – 12:05 ص',
      );
      expect(
        SDGADateFormat.compactDateTime(DateTime(2026, 12, 17, 12)),
        '17/12/2026 – 12:00 PM',
      );
    });

    test('24-hour time, Hijri dates and Eastern digits', () {
      expect(
        SDGADateFormat.compactDateTime(afternoon, use24HourFormat: true),
        '17/12/2026 – 14:45',
      );
      final HijriDateTime hijri = HijriDateTime.fromDatetime(
        HijriDateTime.fromHijri(
          1446,
          8,
          5,
        ).toDateTime().add(const Duration(hours: 9, minutes: 30)),
      );
      expect(
        SDGADateFormat.compactDateTime(hijri, locale: const Locale('ar')),
        '05/08/1446 – 09:30 ص',
      );
      expect(
        SDGADateFormat.compactDateTime(
          afternoon,
          locale: const Locale('ar'),
          useArabicNumerals: true,
        ),
        '١٧/١٢/٢٠٢٦ – ٠٢:٤٥ م',
      );
    });
  });

  group('SDGADateFormat.compact', () {
    test('writes a Gregorian date day first with Western digits', () {
      expect(SDGADateFormat.compact(DateTime(2026, 12, 18)), '18/12/2026');
      expect(SDGADateFormat.compact(DateTime(2025, 1, 5, 13)), '05/01/2025');
    });

    test('writes a HijriDateTime with its Hijri fields', () {
      final HijriDateTime h = HijriDateTime.fromHijri(1446, 8, 5);
      expect(SDGADateFormat.compact(h), '05/08/1446');
      // Typed as DateTime, as pickers return it.
      final DateTime picked = h;
      expect(SDGADateFormat.compact(picked), '05/08/1446');
      expect(SDGADateFormat.compact(h.toDateTime()), '04/02/2025');
    });

    test('useArabicNumerals writes Eastern Arabic digits', () {
      expect(
        SDGADateFormat.compact(DateTime(2026, 12, 18), useArabicNumerals: true),
        '١٨/١٢/٢٠٢٦',
      );
      expect(
        SDGADateFormat.compact(
          HijriDateTime.fromHijri(1446, 8, 5),
          useArabicNumerals: true,
        ),
        '٠٥/٠٨/١٤٤٦',
      );
    });

    test('matches the date delegates', () {
      const DefaultMaterialLocalizations l = DefaultMaterialLocalizations();
      final DateTime g = DateTime(2024, 3, 9);
      expect(
        SDGADateFormat.compact(g),
        const SDGAGregorianCalendarDelegate().formatCompactDate(g, l),
      );
      final HijriDateTime h = g.toHijri();
      expect(
        SDGADateFormat.compact(h),
        const HijriCalendarDelegate().formatCompactDate(h, l),
      );
    });

    test('has no bidi marks', () {
      expect(
        SDGADateFormat.compact(DateTime(2026, 12, 18)),
        isNot(matches(RegExp('[\\u200E\\u200F\\u061C]'))),
      );
    });
  });

  group('SDGANumberFormat', () {
    test('decimal groups thousands and keeps up to two decimals', () {
      expect(SDGANumberFormat.decimal(1234567.5), '1,234,567.5');
      expect(SDGANumberFormat.decimal(3), '3');
      expect(SDGANumberFormat.decimal(3.14159), '3.14');
      expect(SDGANumberFormat.decimal(-1200), '-1,200');
      expect(SDGANumberFormat.decimal(3, decimalDigits: 2), '3.00');
      expect(SDGANumberFormat.decimal(2.5, decimalDigits: 0), '3');
      expect(SDGANumberFormat.decimal(1234567, grouping: false), '1234567');
    });

    test('percent takes a value in percent', () {
      expect(SDGANumberFormat.percent(6.95), '6.95%');
      expect(SDGANumberFormat.percent(3.5), '3.5%');
      expect(SDGANumberFormat.percent(100), '100%');
      expect(SDGANumberFormat.percent(15, decimalDigits: 1), '15.0%');
      expect(SDGANumberFormat.percent(1250), '1,250%');
    });

    test('useArabicNumerals writes Eastern digits and separators', () {
      expect(
        SDGANumberFormat.decimal(1234567.5, useArabicNumerals: true),
        '١٬٢٣٤٬٥٦٧٫٥',
      );
      expect(SDGANumberFormat.percent(6.95, useArabicNumerals: true), '٦٫٩٥٪');
    });

    test('Western digits whatever the default locale', () {
      final String? previous = Intl.defaultLocale;
      Intl.defaultLocale = 'ar_EG';
      addTearDown(() => Intl.defaultLocale = previous);
      expect(SDGANumberFormat.percent(6.95), '6.95%');
      expect(SDGANumberFormat.decimal(1234.5), '1,234.5');
    });

    test('tryParse reads numbers written as text', () {
      expect(SDGANumberFormat.tryParse('1,234.50'), 1234.5);
      expect(SDGANumberFormat.tryParse('1,500'), 1500);
      expect(SDGANumberFormat.tryParse('1,500'), isA<int>());
      expect(SDGANumberFormat.tryParse('1,500.00'), isA<double>());
      expect(SDGANumberFormat.tryParse('١٬٢٣٤٫٥'), 1234.5);
      expect(SDGANumberFormat.tryParse(' 3000 '), 3000);
      expect(SDGANumberFormat.tryParse('\u20C1 3,000'), 3000);
      expect(SDGANumberFormat.tryParse('\u200e-1,200'), -1200);
      expect(SDGANumberFormat.tryParse('\u22121.5'), -1.5);
      expect(SDGANumberFormat.tryParse('.5'), 0.5);
      expect(SDGANumberFormat.tryParse('+5'), 5);
      expect(SDGANumberFormat.tryParse('\uFDFC 1,000'), 1000);
      expect(SDGANumberFormat.tryParse('\u202B1,000\u202C'), 1000);
      expect(SDGANumberFormat.tryParse('١٬٢٣٤٬٥٦٧'), 1234567);
      // Too large for an int: a double rather than null.
      expect(
        SDGANumberFormat.tryParse('99999999999999999999'),
        99999999999999999999.0,
      );
      // What decimal writes, tryParse reads.
      expect(
        SDGANumberFormat.tryParse(SDGANumberFormat.decimal(1234567.25)),
        1234567.25,
      );
      expect(
        SDGANumberFormat.tryParse(
          SDGANumberFormat.decimal(-1234.5, useArabicNumerals: true),
        ),
        -1234.5,
      );
      for (final String text in <String>[
        '',
        '-',
        '.',
        'abc',
        '12a',
        '1.2.3',
        '1-2',
        'SAR 10',
        // A comma that doesn't separate groups of three digits.
        '1,5',
        ',5',
        '1,,000',
        '1,0000',
        '12,34',
        '1.234,5',
        '١٬٥',
      ]) {
        expect(SDGANumberFormat.tryParse(text), isNull, reason: text);
      }
    });
  });
}
