import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/src/hijri/hijri_month_names.dart';
import 'package:sdga_design_system/src/src.dart';

/// Dates as text, written the way the SDGA date fields write them.
///
/// Use it for read-only dates (a summary, a card, a history list), so they
/// match what the user picked in an [SDGADatePickerFormField]: day first,
/// zero-padded, Western digits by default whatever the locale, and no bidi
/// marks, in Gregorian and Hijri alike.
///
/// It needs no [BuildContext] or [MaterialLocalizations].
abstract final class SDGADateFormat {
  /// [date] as `dd/MM/yyyy`, for example `18/12/2026`: the text of the SDGA
  /// date fields.
  ///
  /// A [HijriDateTime] is written with its Hijri day, month and year
  /// (`15/08/1446`), like a Hijri date field; any other [DateTime] with its
  /// Gregorian ones. Pickers and Hijri fields return [HijriDateTime]s typed
  /// as [DateTime], so their results are written in the calendar they were
  /// picked in. To show a Gregorian date in the Hijri calendar, pass
  /// `date.toHijri()`.
  ///
  /// The digits are Western (`0`-`9`) in every locale; set
  /// [useArabicNumerals] for Eastern Arabic digits (`١٨/١٢/٢٠٢٦`), as on the
  /// date delegates. The text has no bidi marks: in right-to-left text it is
  /// drawn as one left-to-right run with the day on the left, like the
  /// fields.
  ///
  /// ```dart
  /// SDGADescriptionItem.text(
  ///   label: 'تاريخ التقديم',
  ///   value: SDGADateFormat.compact(request.submittedAt),
  /// )
  /// ```
  static String compact(DateTime date, {bool useArabicNumerals = false}) {
    const MaterialLocalizations localizations = DefaultMaterialLocalizations();
    if (date is HijriDateTime) {
      return HijriCalendarDelegate(useArabicNumerals: useArabicNumerals)
          .formatCompactDate(date, localizations);
    }
    return SDGAGregorianCalendarDelegate(useArabicNumerals: useArabicNumerals)
        .formatCompactDate(date, localizations);
  }

  /// [date] with its time, for example `17/12/2026 – 02:45 PM`, or
  /// `17/12/2026 – 02:45 م` when [locale] is Arabic: [compact], an en dash,
  /// then the time. For notifications, timelines and anything that needs
  /// the hour as well as the day.
  ///
  /// The time is `hh:mm` and a 12-hour marker: «ص»/«م» for Arabic
  /// ([Locale.languageCode] `ar`), AM/PM otherwise (and when [locale] is
  /// null). Set [use24HourFormat] for `HH:mm` without a marker (`14:45`),
  /// for example from `MediaQuery.alwaysUse24HourFormatOf(context)`.
  ///
  /// The time is written as it is in [date]: call `toLocal()` first on a
  /// UTC time from a server. The digits are Western unless
  /// [useArabicNumerals] is set, as in [compact]. There are no bidi marks:
  /// in right-to-left text it reads date, time, marker from the right.
  ///
  /// ```dart
  /// Text(
  ///   SDGADateFormat.compactDateTime(
  ///     notification.sentAt.toLocal(),
  ///     locale: Localizations.localeOf(context),
  ///   ),
  /// )
  /// ```
  ///
  /// Since 2.0.0.
  static String compactDateTime(
    DateTime date, {
    Locale? locale,
    bool use24HourFormat = false,
    bool useArabicNumerals = false,
  }) {
    String two(int n) => n.toString().padLeft(2, '0');
    final String time;
    if (use24HourFormat) {
      time = '${two(date.hour)}:${two(date.minute)}';
    } else {
      final int hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
      final bool pm = date.hour >= 12;
      final String marker = locale?.languageCode == 'ar'
          ? (pm ? 'م' : 'ص')
          : (pm ? 'PM' : 'AM');
      time = '${two(hour)}:${two(date.minute)} $marker';
    }
    final String text =
        '${compact(date, useArabicNumerals: useArabicNumerals)} – $time';
    return useArabicNumerals ? _arabicDigits(text) : text;
  }

  /// [date] spelled out, for example `17 December 2026`, or
  /// `17 ديسمبر 2026` when [locale] is Arabic: for a heading, an appointment
  /// or a greeting, where the month reads better as a word.
  ///
  /// With [withWeekday] it starts with the day of the week:
  /// `Thursday, 17 December 2026` / `الخميس، 17 ديسمبر 2026`.
  ///
  /// A [HijriDateTime] is written with its Hijri day, month and year and an
  /// era: `11 Rajab 1448 AH` / `11 رجب 1448 هـ`. Pass `date.toHijri()` to
  /// show a Gregorian date in the Hijri calendar.
  ///
  /// The month and weekday are Arabic when [locale]'s language is `ar`, and
  /// English otherwise (and when [locale] is null). The digits are Western
  /// unless [useArabicNumerals] is set, as in [compact]. Unlike intl's
  /// `DateFormat`, it needs no locale data and doesn't switch to Eastern
  /// digits under Arabic.
  ///
  /// ```dart
  /// Text(
  ///   SDGADateFormat.long(
  ///     appointment.date,
  ///     locale: Localizations.localeOf(context),
  ///     withWeekday: true,
  ///   ),
  /// )
  /// ```
  ///
  /// Since 2.0.2.
  static String long(
    DateTime date, {
    Locale? locale,
    bool withWeekday = false,
    bool useArabicNumerals = false,
  }) {
    final bool arabic = locale?.languageCode == 'ar';
    final bool hijri = date is HijriDateTime;
    final List<String> months = hijri
        ? (arabic ? hijriMonthNamesAr : hijriMonthNamesEn)
        : (arabic ? _gregorianMonthsAr : _gregorianMonthsEn);
    String text = '${date.day} ${months[date.month - 1]} ${date.year}';
    if (hijri) text += arabic ? ' هـ' : ' AH';
    if (withWeekday) {
      final String weekday = (arabic
          ? _weekdaysAr
          : _weekdaysEn)[date.weekday - 1];
      text = '$weekday${arabic ? '،' : ','} $text';
    }
    return useArabicNumerals ? _arabicDigits(text) : text;
  }

  // cSpell: disable
  static const List<String> _gregorianMonthsEn = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _gregorianMonthsAr = <String>[
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  // Monday first, like DateTime.weekday.
  static const List<String> _weekdaysEn = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _weekdaysAr = <String>[
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];
  // cSpell: enable

  static String _arabicDigits(String text) => String.fromCharCodes(
    text.codeUnits.map(
      (int c) => c >= 0x30 && c <= 0x39 ? c - 0x30 + 0x0660 : c,
    ),
  );
}
