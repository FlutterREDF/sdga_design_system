import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

const List<String> _en = <String>[
  'Muharram',
  'Safar',
  "Rabi' Al-Awwal",
  "Rabi' Al-Thani",
  'Jumada Al-Awwal',
  'Jumada Al-Thani',
  'Rajab',
  "Sha'aban",
  'Ramadan',
  'Shawwal',
  "Dhu Al-Qi'dah",
  'Dhu Al-Hijjah',
];

const List<String> _ar = <String>[
  'محرم',
  'صفر',
  'ربيع الأول',
  'ربيع الثاني',
  'جمادى الأولى',
  'جمادى الثانية',
  'رجب',
  'شعبان',
  'رمضان',
  'شوال',
  'ذو القعدة',
  'ذو الحجة',
];

void main() {
  group('Hijri month names', () {
    for (final (String locale, List<String> names) in [
      ('en', _en),
      ('ar', _ar),
    ]) {
      test('formatHijri and HijriDateFormat agree in $locale', () {
        final HijriDateFormat format = HijriDateFormat('MMMM', locale);
        final HijriDateFormat standalone = HijriDateFormat('LLLL', locale);
        for (int month = 1; month <= 12; month++) {
          final HijriDateTime date = HijriDateTime.fromHijri(1446, month, 1);
          final String name = date.formatHijri('MMMM', locale, false);
          expect(name, names[month - 1], reason: 'month $month');
          expect(format.format(date), name, reason: 'month $month');
          expect(standalone.format(date), name, reason: 'month $month');
        }
      });
    }

    test('the Hijri picker header uses the same names', () {
      const delegate = HijriCalendarDelegate(locale: 'ar');
      final HijriDateTime date = HijriDateTime.fromHijri(1446, 6, 1);
      expect(
        delegate.formatMonthYear(date, const DefaultMaterialLocalizations()),
        'جمادى الثانية 1446',
      );
    });
  });
}
