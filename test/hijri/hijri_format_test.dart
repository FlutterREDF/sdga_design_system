import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../helpers/helpers.dart';

void main() {
  final d5 = HijriDateTime.fromHijri(1446, 8, 5); // Tuesday 2025-02-04

  group('formatHijri', () {
    test('English names and numbers', () {
      expect(
        d5.formatHijri('DDDD d MMMM yyyy', 'en', false),
        "Tuesday 5 Sha'aban 1446",
      );
      expect(d5.formatHijri('DD, MMMM d', 'en', false), "Tue, Sha'aban 5");
      expect(d5.formatHijri('yyyy/m/d', 'en', false), '1446/8/5');
      expect(d5.formatHijri('yy', 'en', false), '46');
      expect(
        HijriDateTime.fromHijri(
          1446,
          9,
          1,
        ).formatHijri('MMMM yyyy', 'en', false),
        'Ramadan 1446',
      );
    });

    test('Arabic names and Eastern Arabic digits', () {
      expect(
        d5.formatHijri('DDDD MMMM yyyy', 'ar', false),
        'الثلاثاء شعبان 1446',
      );
      expect(d5.formatHijri('DD dd/mm/yy', 'ar', true), 'ثلاثاء ٠٥/٠٨/٤٦');
      expect(d5.formatHijri('MMMM yyyy', 'ar', true), 'شعبان ١٤٤٦');
      // Any locale other than exactly 'ar' is English.
      expect(d5.formatHijri('MMMM', 'fr', false), "Sha'aban");
    });

    reviewTest('Dates L5: formatHijri tokens match their documentation', () {
      // dd and mm are documented as zero-padded.
      expect(d5.formatHijri('dd/mm/yyyy', 'en', false), '05/08/1446');
      // d honours useArabicNumerals.
      expect(d5.formatHijri('d MMMM yyyy', 'ar', true), '٥ شعبان ١٤٤٦');
      // yy does not throw for 3-digit years (HijriDateTime(1440) is 843 AH).
      final early = HijriDateTime(1440, 1, 1);
      expect(early.hYear, lessThan(1000));
      expect(() => early.formatHijri('yy', 'en', false), returnsNormally);
    });
  });

  group('HijriDateFormat', () {
    test('numeric and named fields', () {
      expect(HijriDateFormat('dd/MM/yyyy').format(d5), '05/08/1446');
      expect(HijriDateFormat('d MMMM y').format(d5), "5 Sha'aban 1446");
      expect(
        HijriDateFormat('EEEE d MMMM y').format(d5),
        "Tuesday 5 Sha'aban 1446",
      );
      expect(HijriDateFormat('yy').format(d5), '46');
      expect(HijriDateFormat('Q').format(d5), '3');
      expect(HijriDateFormat('h:mm a').format(d5), '12:00 AM');
      expect(HijriDateFormat("d 'of' MMMM").format(d5), "5 of Sha'aban");
    });

    test('Arabic', () {
      expect(
        HijriDateFormat('EEEE d MMMM y', 'ar').format(d5),
        'الثلاثاء 5 شعبان 1446',
      );
      expect(HijriDateFormat('h:mm a', 'ar').format(d5), '12:00 ص');
      final native = HijriDateFormat('dd/MM/yyyy', 'ar')
        ..useNativeDigits = true;
      expect(native.format(d5), '٠٥/٠٨/١٤٤٦');
      final f = HijriDateFormat('EEEE d MMMM y', 'ar')..useNativeDigits = true;
      expect(f.format(d5), 'الثلاثاء ٥ شعبان ١٤٤٦');
    });

    reviewTest(
      'Dates L6: HijriDateFormat uses Hijri values for every field',
      () {
        expect(HijriDateFormat('G').format(d5), 'AH');
        expect(HijriDateFormat('G', 'ar').format(d5), 'هـ');
        // Hijri day of year: days of months 1..7 of 1446 plus 5.
        final start = HijriDateTime.fromHijri(1446, 1, 1);
        final dayOfYear =
            DateTime.utc(d5.gYear, d5.gMonth, d5.gDay)
                .difference(DateTime.utc(start.gYear, start.gMonth, start.gDay))
                .inDays +
            1;
        expect(HijriDateFormat('D').format(d5), '$dayOfYear');
        // Narrow Arabic month name is the initial of the Hijri month.
        expect(HijriDateFormat('MMMMM', 'ar').format(d5), 'ش');
        // Regional Arabic locales are Arabic, not English.
        expect(HijriDateFormat('MMMM', 'ar_SA').format(d5), 'شعبان');
      },
    );
  });

  group('HijriDateFormat.parse (2.0.0)', () {
    String h(HijriDateTime d) => '${d.hYear}/${d.hMonth}/${d.hDay}';
    final HijriDateTime d = HijriDateTime.fromHijri(1446, 8, 15);

    test('reads back what format writes', () {
      for (final String locale in ['en', 'ar']) {
        for (final String pattern in [
          'dd/MM/yyyy',
          'yyyy-MM-dd',
          'd MMMM y',
          'EEEE d MMMM y',
          'MMM d, y',
          'd MMMMM y',
          'yyyyMMdd',
          'ddMMyyyy',
          'D y',
          "d 'of' MMMM y G",
          'QQQ d/M/y',
        ]) {
          final HijriDateFormat format = HijriDateFormat(pattern, locale);
          final String text = format.format(d);
          final HijriDateTime? parsed = format.tryParse(text);
          // Narrow month initials repeat: they read the first month with
          // that initial.
          if (pattern.contains('MMMMM')) {
            expect(parsed, isNotNull, reason: '$pattern $locale "$text"');
            continue;
          }
          expect(
            parsed == null ? null : h(parsed),
            '1446/8/15',
            reason: '$pattern $locale "$text"',
          );
        }
      }
    });

    test('reads the time fields', () {
      final DateTime t = HijriDateFormat('dd/MM/yyyy hh:mm:ss.SSS a')
          .parse('15/08/1446 01:05:09.250 PM')
          .toDateTime();
      expect(t, DateTime(2025, 2, 14, 13, 5, 9, 250));
      expect(HijriDateFormat('d/M/y h a').parse('15/8/1446 12 AM').hour, 0);
      expect(
        HijriDateFormat('d/M/y h a', 'ar').parse('15/8/1446 12 م').hour,
        12,
      );
      expect(HijriDateFormat('d/M/y k').parse('15/8/1446 24').hour, 0);
      expect(HijriDateFormat('d/M/y H').parse('15/8/1446 23').hour, 23);
    });

    test('Z reads an offset and gives UTC', () {
      final HijriDateTime z = HijriDateFormat('yyyy-MM-dd HH:mm Z')
          .parse('1446-08-15 13:00 +0300');
      expect(z.isUtc, isTrue);
      expect(z.toDateTime(), DateTime.utc(2025, 2, 14, 10));
    });

    test('utc and parseUtc', () {
      final HijriDateFormat format = HijriDateFormat('dd/MM/yyyy');
      expect(format.parse('15/08/1446').isUtc, isFalse);
      expect(format.parse('15/08/1446', true).isUtc, isTrue);
      expect(
        format.parseUtc('15/08/1446').toDateTime(),
        DateTime.utc(2025, 2, 14),
      );
    });

    test('accepts Eastern digits and bidi marks', () {
      final HijriDateFormat format = HijriDateFormat('dd/MM/yyyy', 'ar')
        ..useNativeDigits = true;
      expect(h(format.parse(format.format(d))), '1446/8/15');
      expect(h(HijriDateFormat('dd/MM/yyyy').parse('١٥/٠٨/١٤٤٦')), '1446/8/15');
      expect(
        h(HijriDateFormat('dd\u200F/MM\u200F/y').parse('15/08/1446')),
        '1446/8/15',
      );
    });

    test('numbers can have fewer digits than the pattern', () {
      expect(h(HijriDateFormat('dd/MM/yyyy').parse('5/8/1446')), '1446/8/5');
    });

    test('yy picks the century near the current Hijri year', () {
      final int now = HijriDateTime.now().hYear;
      final int yy = now % 100;
      expect(
        HijriDateFormat('dd/MM/yy')
            .parse('01/01/${'$yy'.padLeft(2, '0')}')
            .hYear,
        now,
      );
      expect(HijriDateFormat('dd/MM/yyyy').parse('01/01/0046').hYear, 46);
    });

    test('parse rolls over and ignores trailing text, like DateFormat', () {
      final HijriDateFormat format = HijriDateFormat('dd/MM/yyyy');
      // Muharram 1446 has 29 days.
      expect(h(format.parse('30/01/1446')), '1446/2/1');
      expect(h(format.parse('15/08/1446 and more')), '1446/8/15');
    });

    test('parseStrict rejects both', () {
      final HijriDateFormat format = HijriDateFormat('dd/MM/yyyy');
      expect(() => format.parseStrict('30/01/1446'), throwsFormatException);
      expect(() => format.parseStrict('15/13/1446'), throwsFormatException);
      expect(() => format.parseStrict('15/08/1446 x'), throwsFormatException);
      expect(format.tryParseStrict('30/01/1446'), isNull);
      expect(h(format.parseStrict('29/01/1446')), '1446/1/29');
      expect(
        () =>
            HijriDateFormat('dd/MM/yyyy HH:mm').parseStrict('15/08/1446 24:00'),
        throwsFormatException,
      );
    });

    test('throws on text that does not match', () {
      final HijriDateFormat format = HijriDateFormat('d MMMM y');
      expect(() => format.parse('15 Ramadhan 1446'), throwsFormatException);
      expect(() => format.parse('15-Ramadan-1446'), throwsFormatException);
      expect(format.tryParse(''), isNull);
      expect(h(format.parse('15 Ramadan 1446')), '1446/9/15');
    });

    test('a pattern without a date gives 1 January 1970', () {
      final DateTime t = HijriDateFormat('HH:mm').parse('09:30').toDateTime();
      expect(t, DateTime(1970, 1, 1, 9, 30));
    });
  });
}
