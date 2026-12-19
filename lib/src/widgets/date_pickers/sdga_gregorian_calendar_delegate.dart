import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/src/shared/digits.dart';

/// The Gregorian [CalendarDelegate] of the SDGA date pickers and date fields.
///
/// It is [GregorianCalendarDelegate] with the digits of the
/// [HijriCalendarDelegate]: every date it formats uses Western digits
/// (`0`-`9`) by default, whatever the app's locale. Set [useArabicNumerals]
/// to true for Eastern Arabic digits (`٠`-`٩`) instead.
///
/// Its numeric date ([formatCompactDate], the text of the SDGA date fields)
/// is `dd/MM/yyyy` in every locale, day first and zero-padded like the
/// Hijri one, and [parseCompactDate] reads it day first. Its other formats
/// (month and day names, the order of the words, the separators) still come
/// from [MaterialLocalizations], so they follow the app's locale.
///
/// Why it exists: the Material localizations (`material_ui`'s, which use
/// `flutter_localizations`' date symbols) register their date symbols with
/// `package:intl`, and those give every Arabic locale (`ar`, `ar_SA`,
/// `ar_EG`, ...) Eastern Arabic digits. So [MaterialLocalizations] writes
/// `١٨‏/١٢‏/٢٠٢٦` for a date under `Locale('ar')`, while its
/// [MaterialLocalizations.formatDecimal] writes `18` under `ar` but `١٨`
/// under `ar_EG`. This delegate gives one rule instead.
///
/// It is the default `calendarDelegate` of the SDGA pickers and fields
/// ([showSDGADatePicker], [showSDGADateRangePicker], [SDGACalendarDatePicker],
/// [SDGAYearPicker], [SDGADatePickerFormField], [SDGAInputDatePickerFormField]).
/// Those widgets also use it in place of Flutter's own
/// `const GregorianCalendarDelegate()` when one is passed, so switching a
/// picker between Hijri and Gregorian with Flutter's delegate keeps Western
/// digits. A subclass of [GregorianCalendarDelegate] is used as it is.
///
/// ```dart
/// // Eastern Arabic digits in a Gregorian picker: ١٨/١٢/٢٠٢٦
/// showSDGADatePicker(
///   context: context,
///   firstDate: DateTime(2020),
///   lastDate: DateTime(2030),
///   calendarDelegate: const SDGAGregorianCalendarDelegate(
///     useArabicNumerals: true,
///   ),
/// );
/// ```
///
/// See also:
///
///  * [HijriCalendarDelegate], whose `useArabicNumerals` works the same way.
///  * `SDGAWesternDigitsFormatter.convert`, which converts a string.
class SDGAGregorianCalendarDelegate extends GregorianCalendarDelegate {
  /// Creates the Gregorian calendar delegate of the SDGA pickers.
  const SDGAGregorianCalendarDelegate({this.useArabicNumerals = false});

  /// Whether formatted dates use Eastern Arabic digits (`٠`-`٩`) rather than
  /// Western digits (`0`-`9`), whatever the app's locale.
  ///
  /// Defaults to false, like [HijriCalendarDelegate.useArabicNumerals].
  final bool useArabicNumerals;

  /// Returns [delegate], or the default [SDGAGregorianCalendarDelegate] when
  /// [delegate] is exactly Flutter's [GregorianCalendarDelegate] (not a
  /// subclass).
  ///
  /// The SDGA pickers call this on their `calendarDelegate`, so they write
  /// Western digits whether the app passes nothing or Flutter's delegate.
  /// It is mostly internal plumbing: apps rarely need it, except to apply
  /// the same rule in a picker of their own built on Flutter's widgets.
  static CalendarDelegate<T> resolve<T extends DateTime>(
    CalendarDelegate<T> delegate,
  ) {
    if (delegate.runtimeType == GregorianCalendarDelegate) {
      return const SDGAGregorianCalendarDelegate() as CalendarDelegate<T>;
    }
    return delegate;
  }

  String _digits(String text) => dateDigits(text, eastern: useArabicNumerals);

  @override
  String formatMonthYear(DateTime date, MaterialLocalizations localizations) {
    return _digits(super.formatMonthYear(date, localizations));
  }

  @override
  String formatYear(int year, MaterialLocalizations localizations) {
    return _digits(super.formatYear(year, localizations));
  }

  /// Formats the day of the month of [date] (e.g., "18", or "١٨" when
  /// [useArabicNumerals] is true).
  ///
  /// The SDGA date pickers draw the day numbers of their calendar grid with
  /// this, like [HijriCalendarDelegate.formatDay].
  String formatDay(DateTime date, MaterialLocalizations localizations) {
    return _digits(localizations.formatDecimal(date.day));
  }

  @override
  String formatMediumDate(DateTime date, MaterialLocalizations localizations) {
    return _digits(super.formatMediumDate(date, localizations));
  }

  @override
  String formatShortMonthDay(
    DateTime date,
    MaterialLocalizations localizations,
  ) {
    return _digits(super.formatShortMonthDay(date, localizations));
  }

  @override
  String formatShortDate(DateTime date, MaterialLocalizations localizations) {
    return _digits(super.formatShortDate(date, localizations));
  }

  @override
  String formatFullDate(DateTime date, MaterialLocalizations localizations) {
    return _digits(super.formatFullDate(date, localizations));
  }

  /// Formats [date] as `dd/MM/yyyy`, day first and zero-padded (e.g.,
  /// `05/01/2025`, or `٠٥/٠١/٢٠٢٥` when [useArabicNumerals] is true), in
  /// every locale.
  ///
  /// Saudi government services write numeric dates day first in Arabic and
  /// English, and [HijriCalendarDelegate.formatCompactDate] writes
  /// `dd/mm/yyyy` too, so a field reads the same in both calendars. Like the
  /// Hijri text, it has no bidi marks: under a right-to-left locale it is
  /// drawn as one left-to-right run, `05/01/2025`, as the Hijri date is.
  ///
  /// The SDGA date fields show this text, and their input mode reads it
  /// back with [parseCompactDate]. For the locale's own numeric format,
  /// pass a `formatDate` built on [MaterialLocalizations.formatCompactDate]
  /// to the field.
  @override
  String formatCompactDate(DateTime date, MaterialLocalizations localizations) {
    final String day = date.day.toString().padLeft(2, '0');
    final String month = date.month.toString().padLeft(2, '0');
    final String year = date.year.toString().padLeft(4, '0');
    return _digits('$day/$month/$year');
  }

  /// Parses a date typed day first, as [formatCompactDate] writes it:
  /// `18/12/2026`, `18-12-2026`, `18.12.2026` or `5/1/2026`, in every
  /// locale.
  ///
  /// Western, Eastern Arabic and Persian digits are all accepted, with or
  /// without bidi marks, so the field reads its own text whichever digits
  /// it shows and accepts what an Arabic keyboard types (or text pasted from
  /// [MaterialLocalizations.formatCompactDate] of an Arabic locale).
  ///
  /// Month-first text is not: under English `12/18/2026` is rejected, since
  /// 18 is not a month, and `01/02/2026` is 1 February.
  @override
  DateTime? parseCompactDate(
    String? inputString,
    MaterialLocalizations localizations,
  ) {
    if (inputString == null || inputString.trim().isEmpty) return null;
    // Only three numbers with date separators between them, so a typo or
    // trailing text is rejected as Flutter's parser rejects it.
    final String bare = normalizeDigits(
      inputString,
    ).replaceAll(RegExp('[\u200E\u200F\u061C\u202A-\u202E\u2066-\u2069]'), '');
    if (!_shape.hasMatch(bare)) return null;
    final List<String> parts = _numbers(bare);
    if (parts.length != 3) return null;

    final int? day = int.tryParse(parts[0]);
    final int? month = int.tryParse(parts[1]);
    final int? year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;
    if (year < 1 || month < 1 || month > 12) return null;
    if (day < 1 || day > getDaysInMonth(year, month)) return null;
    return DateTime(year, month, day);
  }

  /// The hint of a field that takes a typed date: `dd/mm/yyyy`, in every
  /// locale, like [HijriCalendarDelegate.dateHelpText].
  @override
  String dateHelpText(MaterialLocalizations localizations) => 'dd/mm/yyyy';

  static final RegExp _shape = RegExp(
    r'^\s*[0-9]+\s*[/.-]\s*[0-9]+\s*[/.-]\s*[0-9]+\s*$',
  );

  // The runs of digits in [text], as Western digits.
  static List<String> _numbers(String text) =>
      RegExp(r'[0-9]+')
          .allMatches(normalizeDigits(text))
          .map((Match match) => match[0]!)
          .toList();
}
