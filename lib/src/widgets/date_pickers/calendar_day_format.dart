// Internal helper shared by the calendar and date range pickers.
//
// Not exported from the package: `date_pickers.dart` doesn't export this
// file, so import it by its path.

import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/src/hijri/hijri.dart';
import 'package:sdga_design_system/src/widgets/date_pickers/sdga_gregorian_calendar_delegate.dart';

/// The day of the month of [day] as the day grid of a picker shows it.
///
/// A [HijriCalendarDelegate] formats it with [HijriCalendarDelegate.formatDay],
/// and a [SDGAGregorianCalendarDelegate] with
/// [SDGAGregorianCalendarDelegate.formatDay], so the grid follows the
/// delegate's `useArabicNumerals` like its header. Any other delegate uses
/// [MaterialLocalizations.formatDecimal], as Material's own pickers do.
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
  if (calendarDelegate is SDGAGregorianCalendarDelegate) {
    return calendarDelegate.formatDay(day, localizations);
  }
  return localizations.formatDecimal(day.day);
}
