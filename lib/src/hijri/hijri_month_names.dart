// The Hijri month names shared by `HijriDateTime.formatHijri` (and so the
// Hijri pickers, through `HijriCalendarDelegate`) and `HijriDateFormat`, so
// the two formatters can't spell a month differently.
//
// Internal: `hijri.dart` doesn't export this file, so import it by its path.

// cSpell: disable

/// The long English Hijri month names, Muharram first.
///
/// The transliteration the Hijri pickers have always shown.
const List<String> hijriMonthNamesEn = <String>[
  'Muharram',
  'Safar',
  'Rabi\' Al-Awwal',
  'Rabi\' Al-Thani',
  'Jumada Al-Awwal',
  'Jumada Al-Thani',
  'Rajab',
  'Sha\'aban',
  'Ramadan',
  'Shawwal',
  'Dhu Al-Qi\'dah',
  'Dhu Al-Hijjah',
];

/// The long Arabic Hijri month names, محرم first.
///
/// Months 4 and 6 are "الثاني" / "الثانية", as both formatters wrote them
/// before they shared this table, and جمادى takes the feminine forms
/// (الأولى، الثانية).
const List<String> hijriMonthNamesAr = <String>[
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
