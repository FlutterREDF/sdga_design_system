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
}
