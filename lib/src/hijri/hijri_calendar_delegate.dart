import 'package:flutter/material.dart';
import 'package:sdga_design_system/src/hijri/hijri_date_time.dart';

/// A [CalendarDelegate] implementation for the Hijri (Islamic) calendar system.
///
/// The Hijri calendar is a lunar calendar consisting of 12 months with 29 or 30 days.
/// This delegate provides date interpretation, formatting, and navigation based on
/// the Hijri calendar system while maintaining compatibility with the Gregorian
/// calendar for internal date representation.
///
/// Any date can be used with this delegate. Dates within the Hijri year range
/// 1343 to 1500 (approximately 1924 to 2077 CE) use Umm al-Quara tabular data
/// and are most accurate. Dates outside this range fall back to an algorithmic
/// calculation and may be less precise.
///
/// Example:
/// ```dart
/// final delegate = HijriCalendarDelegate();
/// final hijriDate = delegate.now();
/// print('Hijri: ${hijriDate.hYear}/${hijriDate.hMonth}/${hijriDate.hDay}');
/// ```
///
/// See also:
/// * [CalendarDelegate], the base class for defining custom calendars.
/// * [GregorianCalendarDelegate], the default Gregorian calendar implementation.
/// * [HijriDateTime], the date-time class used by this delegate.
class HijriCalendarDelegate extends CalendarDelegate<HijriDateTime> {
  /// Creates a calendar delegate that uses the Hijri (Islamic) calendar.
  ///
  /// The [locale] parameter determines the language for month and day names
  /// (defaults to 'en' for English). Use 'ar' for Arabic.
  ///
  /// The [useArabicNumerals] parameter determines whether to use Arabic
  /// (Eastern Arabic) numerals or Western numerals in formatted strings.
  const HijriCalendarDelegate({
    this.locale = 'en',
    this.useArabicNumerals = false,
  });

  /// The locale code used for formatting (e.g., "en" or "ar").
  ///
  /// This determines the language for month names and day names.
  final String locale;

  /// Whether to use Arabic (Eastern Arabic) numerals in formatted output.
  final bool useArabicNumerals;

  @override
  HijriDateTime now() => HijriDateTime.now();

  @override
  HijriDateTime dateOnly(HijriDateTime date) {
    return HijriDateTime.fromHijri(date.year, date.month, date.day);
  }

  @override
  int monthDelta(HijriDateTime startDate, HijriDateTime endDate) {
    return (endDate.year - startDate.year) * 12 +
        endDate.month -
        startDate.month;
  }

  @override
  HijriDateTime addMonthsToMonthDate(HijriDateTime monthDate, int monthsToAdd) {
    // Calculate new Hijri month and year
    int totalMonths = monthDate.month + monthsToAdd;
    int newYear = monthDate.year + (totalMonths - 1) ~/ 12;
    int newMonth = ((totalMonths - 1) % 12) + 1;

    // Handle negative month values
    if (totalMonths <= 0) {
      newYear = monthDate.year + (totalMonths ~/ 12) - 1;
      newMonth = 12 + (totalMonths % 12);
      if (newMonth == 0) {
        newMonth = 12;
      }
    }

    return HijriDateTime.fromHijri(newYear, newMonth, 1);
  }

  @override
  HijriDateTime addDaysToDate(HijriDateTime date, int days) {
    return date.add(Duration(days: days));
  }

  @override
  int firstDayOffset(int year, int month, MaterialLocalizations localizations) {
    // Get the first day of the Hijri month
    final HijriDateTime firstDayOfMonth =
        HijriDateTime.fromHijri(year, month, 1);

    // Convert Flutter's weekday (1 = Monday, 7 = Sunday) to calendar offset
    // firstDayOfWeek is 0 for Sunday, 1 for Monday, etc.
    final int firstDayOfWeek = localizations.firstDayOfWeekIndex;

    // firstDayOfMonth.weekday: 1 = Monday, 7 = Sunday
    // We need to calculate offset from firstDayOfWeek
    int offset = (firstDayOfMonth.weekday - firstDayOfWeek) % 7;
    if (offset < 0) {
      offset += 7;
    }

    return offset;
  }

  @override
  int getDaysInMonth(int year, int month) {
    // In the Hijri calendar, months alternate between 29 and 30 days
    // However, the exact number depends on moon sighting
    // We'll calculate by checking the actual difference between months
    final HijriDateTime firstDay = HijriDateTime.fromHijri(year, month, 1);
    final HijriDateTime nextMonth = HijriDateTime.fromHijri(
      month == 12 ? year + 1 : year,
      month == 12 ? 1 : month + 1,
      1,
    );

    return nextMonth.difference(firstDay).inDays;
  }

  @override
  HijriDateTime getMonth(int year, int month) {
    return HijriDateTime.fromHijri(year, month, 1);
  }

  @override
  HijriDateTime getDay(int year, int month, int day) {
    return HijriDateTime.fromHijri(year, month, day);
  }

  @override
  String formatMonthYear(
      HijriDateTime date, MaterialLocalizations localizations) {
    // Format as "Month Year" (e.g., "Ramadan 1446")
    return date.formatHijri('MMMM yyyy', locale, useArabicNumerals);
  }

  @override
  String formatYear(int year, MaterialLocalizations localizations) {
    // Format just the year
    final HijriDateTime date = HijriDateTime.fromHijri(year, 1, 1);
    return date.formatHijri('yyyy', locale, useArabicNumerals);
  }

  @override
  String formatMediumDate(
      HijriDateTime date, MaterialLocalizations localizations) {
    // Format as "DayOfWeek, Month Day" (e.g., "Wed, Ramadan 15")
    return date.formatHijri('DD, MMMM dd', locale, useArabicNumerals);
  }

  @override
  String formatShortMonthDay(
      HijriDateTime date, MaterialLocalizations localizations) {
    // Format as "Month Day" (e.g., "Ramadan 15" or "Ram 15")
    return date.formatHijri('MMMM dd', locale, useArabicNumerals);
  }

  @override
  String formatShortDate(
      HijriDateTime date, MaterialLocalizations localizations) {
    // Format as "Month Day, Year" (e.g., "Ramadan 15, 1446")
    return date.formatHijri('MMMM dd, yyyy', locale, useArabicNumerals);
  }

  @override
  String formatFullDate(
      HijriDateTime date, MaterialLocalizations localizations) {
    // Format as "DayOfWeek, Month Day, Year" (e.g., "Wednesday, Ramadan 15, 1446")
    return date.formatHijri('DDDD, MMMM dd, yyyy', locale, useArabicNumerals);
  }

  @override
  String formatCompactDate(
      HijriDateTime date, MaterialLocalizations localizations) {
    // Format as "DD/MM/YYYY" for Hijri dates
    return date.formatHijri('dd/mm/yyyy', locale, useArabicNumerals);
  }

  @override
  HijriDateTime? parseCompactDate(
      String? inputString, MaterialLocalizations localizations) {
    if (inputString == null || inputString.isEmpty) {
      return null;
    }

    // Try to parse format: DD/MM/YYYY or DD-MM-YYYY
    final List<String> parts = inputString.split(RegExp(r'[/-]'));

    if (parts.length != 3) {
      return null;
    }

    try {
      final int day = int.parse(parts[0]);
      final int month = int.parse(parts[1]);
      final int year = int.parse(parts[2]);

      // Validate ranges
      if (month < 1 || month > 12 || day < 1 || day > 30) {
        return null;
      }

      return HijriDateTime.fromHijri(year, month, day);
    } catch (e) {
      return null;
    }
  }

  @override
  String dateHelpText(MaterialLocalizations localizations) {
    // Return format hint for Hijri dates
    return 'dd/mm/yyyy';
  }
}
