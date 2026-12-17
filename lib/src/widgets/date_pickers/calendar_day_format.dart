// Internal helper shared by the calendar and date range pickers.
//
// Not exported from the package: `date_pickers.dart` doesn't export this
// file, so import it by its path.

// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/src/hijri/hijri.dart';

/// The day of the month of [day] as the day grid of a picker shows it.
///
/// A [HijriCalendarDelegate] formats it with [HijriCalendarDelegate.formatDay],
/// so the grid follows the delegate's `useArabicNumerals` like its header.
/// Any other delegate uses [MaterialLocalizations.formatDecimal], as
/// Material's own pickers do.
String formatCalendarDay(
  CalendarDelegate<DateTime> calendarDelegate,
  DateTime day,
  MaterialLocalizations localizations,
) {
  if (calendarDelegate is HijriCalendarDelegate) {
    return calendarDelegate.formatDay(
      day is HijriDateTime ? day : HijriDateTime.fromDatetime(day),
      localizations,
    );
  }
  return localizations.formatDecimal(day.day);
}
