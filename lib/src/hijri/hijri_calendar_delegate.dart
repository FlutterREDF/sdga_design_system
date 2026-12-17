// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/src/hijri/hijri_date_time.dart';
import 'package:sdga_design_system/src/shared/digits.dart';

/// A [CalendarDelegate] implementation for the Hijri (Islamic) calendar system.
///
/// The Hijri calendar is a lunar calendar consisting of 12 months with 29 or 30 days.
/// This delegate provides date interpretation, formatting, and navigation based on
/// the Hijri calendar system while maintaining compatibility with the Gregorian
/// calendar for internal date representation.
///
/// Any date can be used with this delegate. Dates within the Hijri year range
/// 1343 to 1500 (1 August 1924 to 16 November 2077) use the Umm al-Qura
/// table. Dates outside this range use the arithmetic (tabular) Islamic
/// calendar, joined to the table without a gap, so every month has 29 or 30
/// days but may differ from the official calendar by a day or two. See
/// [HijriDateTime].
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
    // Count months from 1 Muharram 1 AH. Dart's % is never negative, so this
    // works for negative offsets too.
    final int totalMonths =
        monthDate.year * 12 + (monthDate.month - 1) + monthsToAdd;
    final int newMonth = totalMonths % 12 + 1;
    final int newYear = (totalMonths - (newMonth - 1)) ~/ 12;

    return HijriDateTime.fromHijri(newYear, newMonth, 1);
  }

  @override
  HijriDateTime addDaysToDate(HijriDateTime date, int days) {
    // Add calendar days, not 24-hour durations, so DST changes cannot move
    // the time of day or land on the same day.
    return date.isUtc
        ? HijriDateTime.utc(
            date.gYear,
            date.gMonth,
            date.gDay + days,
            date.hour,
            date.minute,
            date.second,
            date.millisecond,
            date.microsecond,
          )
        : HijriDateTime(
            date.gYear,
            date.gMonth,
            date.gDay + days,
            date.hour,
            date.minute,
            date.second,
            date.millisecond,
            date.microsecond,
          );
  }

  @override
  int firstDayOffset(int year, int month, MaterialLocalizations localizations) {
    // Get the first day of the Hijri month
    final HijriDateTime firstDayOfMonth = HijriDateTime.fromHijri(
      year,
      month,
      1,
    );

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
    // Hijri months have 29 or 30 days, depending on the Umm al-Qura data.
    // Count the calendar days between this month's start and the next one's
    // on UTC dates, so a DST change cannot shorten the result.
    final HijriDateTime firstDay = HijriDateTime.fromHijri(year, month, 1);
    final HijriDateTime nextMonth = HijriDateTime.fromHijri(
      month == 12 ? year + 1 : year,
      month == 12 ? 1 : month + 1,
      1,
    );

    return DateTime.utc(nextMonth.gYear, nextMonth.gMonth, nextMonth.gDay)
        .difference(
          DateTime.utc(firstDay.gYear, firstDay.gMonth, firstDay.gDay),
        )
        .inDays;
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
    HijriDateTime date,
    MaterialLocalizations localizations,
  ) {
    // Format as "Month Year" (e.g., "Ramadan 1446")
    return date.formatHijri('MMMM yyyy', locale, useArabicNumerals);
  }

  @override
  String formatYear(int year, MaterialLocalizations localizations) {
    // Format just the year
    final HijriDateTime date = HijriDateTime.fromHijri(year, 1, 1);
    return date.formatHijri('yyyy', locale, useArabicNumerals);
  }

  /// Formats the day of the month of [date] (e.g., "8", or "٨" when
  /// [useArabicNumerals] is true).
  ///
  /// The SDGA date pickers draw the day numbers of their calendar grid with
  /// this, so the grid uses the same digits as the rest of this delegate's
  /// output whatever the app's locale. A Gregorian picker uses
  /// [MaterialLocalizations.formatDecimal] instead, like Material's pickers.
  String formatDay(HijriDateTime date, MaterialLocalizations localizations) {
    return date.formatHijri('d', locale, useArabicNumerals);
  }

  @override
  String formatMediumDate(
    HijriDateTime date,
    MaterialLocalizations localizations,
  ) {
    // Format as "DayOfWeek, Month Day" (e.g., "Wed, Ramadan 15")
    return date.formatHijri('DD, MMMM d', locale, useArabicNumerals);
  }

  @override
  String formatShortMonthDay(
    HijriDateTime date,
    MaterialLocalizations localizations,
  ) {
    // Format as "Month Day" (e.g., "Ramadan 15" or "Ram 15")
    return date.formatHijri('MMMM d', locale, useArabicNumerals);
  }

  @override
  String formatShortDate(
    HijriDateTime date,
    MaterialLocalizations localizations,
  ) {
    // Format as "Month Day, Year" (e.g., "Ramadan 15, 1446")
    return date.formatHijri('MMMM d, yyyy', locale, useArabicNumerals);
  }

  @override
  String formatFullDate(
    HijriDateTime date,
    MaterialLocalizations localizations,
  ) {
    // Format as "DayOfWeek, Month Day, Year" (e.g., "Wednesday, Ramadan 15, 1446")
    return date.formatHijri('DDDD, MMMM d, yyyy', locale, useArabicNumerals);
  }

  @override
  String formatCompactDate(
    HijriDateTime date,
    MaterialLocalizations localizations,
  ) {
    // Format as "DD/MM/YYYY" for Hijri dates
    return date.formatHijri('dd/mm/yyyy', locale, useArabicNumerals);
  }

  @override
  HijriDateTime? parseCompactDate(
    String? inputString,
    MaterialLocalizations localizations,
  ) {
    if (inputString == null || inputString.isEmpty) {
      return null;
    }

    // Accept Eastern Arabic (٠-٩) and Persian (۰-۹) digits as well as ASCII
    // ones, so the field can read its own output when useArabicNumerals is
    // true and accepts input from Arabic keyboards. Bidi marks are dropped.
    final String normalized = normalizeDigits(inputString.trim());

    // Try to parse format: DD/MM/YYYY or DD-MM-YYYY
    final List<String> parts = normalized.split(RegExp(r'[/-]'));

    if (parts.length != 3) {
      return null;
    }

    try {
      final int day = int.parse(parts[0]);
      final int month = int.parse(parts[1]);
      final int year = int.parse(parts[2]);

      // Validate ranges, including the real length of the month.
      if (year == 0 ||
          month < 1 ||
          month > 12 ||
          day < 1 ||
          day > getDaysInMonth(year, month)) {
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
