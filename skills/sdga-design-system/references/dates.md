# Dates: pickers, dialogs and the Hijri calendar

Reference for `showSDGADatePicker`, `showSDGADateRangePicker`, `SDGADatePickerDialog`, `SDGADateRangePickerDialog`, `SDGACalendarDatePicker`, `SDGAYearPicker`, `SDGAInputDatePickerFormField`, `SDGACupertinoDatePicker`, `SDGACupertinoTimerPicker`, `SDGACupertinoPicker`, `HijriDateTime`, `HijriCalendarDelegate`, `HijriDateFormat` and the `toHijri()` extension. All signatures come from `lib/src/widgets/date_pickers/**`, `lib/src/widgets/inputs/sdga_input_date_picker_form_field.dart` and `lib/src/hijri/**`.

## Contents

1. [Setup and localization](#1-setup-and-localization)
2. [Gregorian vs Hijri: how switching works](#2-gregorian-vs-hijri-how-switching-works)
3. [showSDGADatePicker / SDGADatePickerDialog](#3-showsdgadatepicker--sdgadatepickerdialog)
4. [showSDGADateRangePicker / SDGADateRangePickerDialog](#4-showsdgadaterangepicker--sdgadaterangepickerdialog)
5. [SDGACalendarDatePicker](#5-sdgacalendardatepicker)
6. [SDGAYearPicker](#6-sdgayearpicker)
7. [SDGAInputDatePickerFormField](#7-sdgainputdatepickerformfield)
8. [Cupertino pickers (Gregorian only)](#8-cupertino-pickers-gregorian-only)
9. [HijriDateTime](#9-hijridatetime)
10. [HijriCalendarDelegate](#10-hijricalendardelegate)
11. [Formatting: formatHijri and HijriDateFormat](#11-formatting-formathijri-and-hijridateformat)
12. [Gotchas](#12-gotchas)

---

## 1. Setup and localization

```dart
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart'; // CupertinoDatePickerMode, CupertinoTimerPickerMode
import 'package:flutter_localizations/flutter_localizations.dart'; // for Arabic UI strings
import 'package:sdga_design_system/sdga_design_system.dart';
```

- The theme must have SDGA applied (`ThemeData.light().applySDGATheme()`), because all pickers read `SDGAColorScheme.of(context)`.
- **MaterialLocalizations is required.** Every Material picker asserts `debugCheckHasMaterialLocalizations(context)`. `MaterialApp` gives you English by default. For Arabic UI strings (Cancel/OK, "Enter date", error labels, weekday initials, first day of week), add the global delegates:

```dart
MaterialApp(
  localizationsDelegates: const [
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate, // needed by SDGACupertino* pickers in ar
  ],
  supportedLocales: const [Locale('en'), Locale('ar')],
  locale: const Locale('ar'),
  theme: ThemeData.light().applySDGATheme(),
);
```

- `SDGACalendarDatePicker` and `SDGAYearPicker` also assert a `Material` ancestor and `Directionality`. The dialogs provide these. If you embed a picker inline, put it inside a `Scaffold`/`Material`.
- **Hijri month and day names do not follow the app locale.** They come from `HijriCalendarDelegate(locale: 'ar' | 'en')`, which defaults to `'en'`. The calendar grid still takes weekday initials and `firstDayOfWeekIndex` from `MaterialLocalizations`. For an Arabic app, pass the locale explicitly:

```dart
final lang = Localizations.localeOf(context).languageCode; // 'ar' or 'en'
final delegate = HijriCalendarDelegate(locale: lang == 'ar' ? 'ar' : 'en', useArabicNumerals: false);
```

- `HijriDateFormat(pattern, locale)` and `formatHijri(..., locale, ...)` check for exactly `'ar'`. Any other string, including `'ar_SA'`, gives English.

## 2. Gregorian vs Hijri: how switching works

Every Material picker takes `CalendarDelegate<DateTime> calendarDelegate`, which defaults to Flutter's `const GregorianCalendarDelegate()`. To switch to Hijri:

1. Pass `calendarDelegate: const HijriCalendarDelegate()` (or one with `locale: 'ar'`).
2. Make **every** date argument a `HijriDateTime`: `firstDate`, `lastDate`, `initialDate`, `currentDate`, and the start and end of `initialDateRange`. `HijriCalendarDelegate` is a `CalendarDelegate<HijriDateTime>`, so a plain `DateTime` throws at runtime: `TypeError: 'DateTime' is not a subtype of type 'HijriDateTime'`.
3. A range must be typed explicitly: `DateTimeRange<HijriDateTime>(start: h1, end: h2)`. An untyped `DateTimeRange(start: h1, end: h2)` written inline infers `DateTimeRange<DateTime>` and throws.
4. Results are statically typed `DateTime`/`DateTimeRange` but are `HijriDateTime` at runtime. Cast them: `final h = picked as HijriDateTime;`. Their `.year/.month/.day` are **Hijri**. Call `.toDateTime()` to get a plain Gregorian `DateTime` for storage or APIs.

Convert a Gregorian `DateTime` you already have with `HijriDateTime.fromDatetime(d)` or `d.toHijri()`. **Do not** use `HijriDateTime(y, m, d)` for Hijri values, because that constructor takes **Gregorian** components.

## 3. showSDGADatePicker / SDGADatePickerDialog

```dart
Future<DateTime?> showSDGADatePicker({
  required BuildContext context,
  DateTime? initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  DateTime? currentDate,                         // defaults to calendarDelegate.now()
  DatePickerEntryMode initialEntryMode = DatePickerEntryMode.calendar,
  SelectableDayPredicate? selectableDayPredicate, // bool Function(DateTime day)
  String? cancelText, String? confirmText,
  Locale? locale,                                 // wraps dialog in Localizations.override
  bool barrierDismissible = true, String? barrierLabel,
  bool useRootNavigator = true, RouteSettings? routeSettings,
  TextDirection? textDirection, TransitionBuilder? builder,
  DatePickerMode initialDatePickerMode = DatePickerMode.day, // or DatePickerMode.year
  String? errorFormatText, String? errorInvalidText,
  String? fieldHintText, String? fieldLabelText,
  TextInputType? keyboardType,                    // input mode; default TextInputType.datetime
  Offset? anchorPoint,
  ValueChanged<DatePickerEntryMode>? onDatePickerModeChange,
  Icon? switchToInputEntryModeIcon, Icon? switchToCalendarEntryModeIcon,
  CalendarDelegate<DateTime> calendarDelegate = const GregorianCalendarDelegate(),
})
```

- Returns the picked date (time stripped by `calendarDelegate.dateOnly`), or `null` if the user cancels or dismisses.
- Asserts (debug), applied after `dateOnly`: `lastDate >= firstDate`, `firstDate <= initialDate <= lastDate`, and `selectableDayPredicate(initialDate)` must be true. The same asserts apply in Hijri mode, comparing absolute instants.
- `initialDate == null` opens with nothing selected on the month of `currentDate`. OK then returns `null` until the user taps a day.
- Entry modes: `calendar` and `input` have a toggle button in the header. `calendarOnly` and `inputOnly` have no toggle.
- When `locale` is null, `DatePickerTheme.of(context).locale` is honored.
- `SDGADatePickerDialog(...)` takes the same fields plus `String? restorationId` and `EdgeInsets insetPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 24)`, and is named `initialCalendarMode` instead of `initialDatePickerMode`. Use it only with `Navigator.restorablePush` for state restoration. Hijri restoration is broken (see §12).

```dart
// Gregorian
final DateTime? d = await showSDGADatePicker(
  context: context,
  firstDate: DateTime(2020),
  lastDate: DateTime(2030, 12, 31),
  initialDate: DateTime.now(),
);

// Hijri
final DateTime? r = await showSDGADatePicker(
  context: context,
  firstDate: HijriDateTime.fromHijri(1440, 1, 1),
  lastDate: HijriDateTime.fromHijri(1450, 12, 1),
  initialDate: HijriDateTime.now(),
  calendarDelegate: const HijriCalendarDelegate(locale: 'ar'),
);
if (r != null) {
  final h = r as HijriDateTime;          // h.year == Hijri year
  final DateTime greg = h.toDateTime();  // Gregorian for storage
}
```

## 4. showSDGADateRangePicker / SDGADateRangePickerDialog

```dart
Future<DateTimeRange?> showSDGADateRangePicker({
  required BuildContext context,
  DateTimeRange? initialDateRange,
  required DateTime firstDate,
  required DateTime lastDate,
  DateTime? currentDate,
  DatePickerEntryMode initialEntryMode = DatePickerEntryMode.calendar,
  String? helpText, String? cancelText, String? confirmText, String? saveText,
  String? errorFormatText, String? errorInvalidText, String? errorInvalidRangeText,
  String? fieldStartHintText, String? fieldEndHintText,
  String? fieldStartLabelText, String? fieldEndLabelText,
  Locale? locale,
  bool barrierDismissible = true, String? barrierLabel,
  bool useRootNavigator = true, RouteSettings? routeSettings,
  TextDirection? textDirection, TransitionBuilder? builder, Offset? anchorPoint,
  TextInputType keyboardType = TextInputType.datetime,
  Icon? switchToInputEntryModeIcon, Icon? switchToCalendarEntryModeIcon,
  SelectableDayForRangePredicate? selectableDayPredicate,
      // bool Function(DateTime day, DateTime? selectedStartDay, DateTime? selectedEndDay)
  CalendarDelegate<DateTime> calendarDelegate = const GregorianCalendarDelegate(),
})
```

- Returns `DateTimeRange` with `start <= end`, both date-only. `start == end` is allowed (a one-day range). Returns `null` on cancel.
- Asserts: `initialDateRange.start` and `.end` are within `[firstDate, lastDate]`, and if a predicate is set, both ends satisfy it.
- Calendar mode shows a vertically scrolling list of months. Tapping selects the start. Tapping a day on or after the start sets the end. Tapping a day before the start, or any tap after a full range, restarts the selection with a new start. Days between start and end are **not** checked against `selectableDayPredicate`.
- Confirm (`saveText`) is enabled only when both ends are set. Input mode validates on Save, shows `errorInvalidRangeText` when start > end, and uses `calendarDelegate.parseCompactDate`.
- `datePickerTheme.locale` is **not** honored here (unlike §3). Pass `locale:` yourself.
- `const SDGADateRangePickerDialog({initialDateRange, required firstDate, required lastDate, currentDate, initialEntryMode, helpText, cancelText, confirmText, saveText, errorInvalidRangeText, errorFormatText, errorInvalidText, fieldStartHintText, fieldEndHintText, fieldStartLabelText, fieldEndLabelText, keyboardType = TextInputType.datetime, restorationId, switchToInputEntryModeIcon, switchToCalendarEntryModeIcon, selectableDayPredicate, calendarDelegate = const GregorianCalendarDelegate()})` does not call `dateOnly` itself, so pass midnight dates.

```dart
// Hijri range. The type argument is REQUIRED.
final range = await showSDGADateRangePicker(
  context: context,
  firstDate: HijriDateTime.fromHijri(1445, 1, 1),
  lastDate: HijriDateTime.fromHijri(1447, 12, 1),
  initialDateRange: DateTimeRange<HijriDateTime>(
    start: HijriDateTime.fromHijri(1446, 9, 1),
    end: HijriDateTime.fromHijri(1446, 9, 10),
  ),
  calendarDelegate: const HijriCalendarDelegate(),
);
if (range != null) {
  // range is DateTimeRange<DateTime> holding HijriDateTime objects.
  // Re-wrap before passing it back as initialDateRange:
  final again = DateTimeRange<HijriDateTime>(
    start: range.start as HijriDateTime, end: range.end as HijriDateTime);
}
```

## 5. SDGACalendarDatePicker

An inline month grid with a year-mode toggle. No dialog, no OK button: `onDateChanged` fires on every tap.

```dart
SDGACalendarDatePicker({
  Key? key,
  required DateTime? initialDate,          // required but nullable
  required DateTime firstDate,
  required DateTime lastDate,
  DateTime? currentDate,                   // "today" highlight; default delegate.now()
  required ValueChanged<DateTime> onDateChanged,
  ValueChanged<DateTime>? onDisplayedMonthChanged, // receives the 1st of the shown month
  DatePickerMode initialCalendarMode = DatePickerMode.day,
  SelectableDayPredicate? selectableDayPredicate,
  CalendarDelegate<DateTime> calendarDelegate = const GregorianCalendarDelegate(),
})

factory SDGACalendarDatePicker.hijri({
  Key? key,
  required HijriDateTime? initialDate,
  required HijriDateTime firstDate,
  required HijriDateTime lastDate,
  HijriDateTime? currentDate,
  required ValueChanged<HijriDateTime> onDateChanged,
  ValueChanged<HijriDateTime>? onDisplayedMonthChanged,
  DatePickerMode initialCalendarMode = DatePickerMode.day,
  SelectableDayPredicate? selectableDayPredicate,
  bool useArabicNumerals = false,
})
```

- Asserts match §3. Give it a bounded height (the example uses `SizedBox(height: 350)`).
- In year mode, picking a year keeps the selected day clamped to that month's length and to `[firstDate, lastDate]`. It selects that day only if `selectableDayPredicate` accepts it.
- `.hijri` has **no `locale` parameter**, so month names are always English. For Arabic, use the main constructor with `calendarDelegate: const HijriCalendarDelegate(locale: 'ar')`. With the main constructor, `onDateChanged` gives a `DateTime` that you must cast.

```dart
SizedBox(
  height: 350,
  child: SDGACalendarDatePicker.hijri(
    initialDate: HijriDateTime.now(),
    firstDate: HijriDateTime.fromHijri(1440, 1, 1),
    lastDate: HijriDateTime.fromHijri(1450, 12, 1),
    onDateChanged: (HijriDateTime h) => setState(() => _picked = h),
  ),
)
```

## 6. SDGAYearPicker

```dart
SDGAYearPicker({
  Key? key,
  DateTime? currentDate,                    // bold "current year"; default delegate.now()
  required DateTime firstDate,
  required DateTime lastDate,
  required DateTime? selectedDate,          // required but nullable
  required ValueChanged<DateTime> onChanged,
  DragStartBehavior dragStartBehavior = DragStartBehavior.start,
  CalendarDelegate<DateTime> calendarDelegate = const GregorianCalendarDelegate(),
})
```

- `onChanged` receives the **1st of a month** in the tapped year. The month is `selectedDate.month`, or January if null, clamped to the `firstDate`/`lastDate` month. It is not a full date, so preserve the day yourself.
- There are 3 columns, and the grid is padded with disabled years up to 18 cells. The only assert is `firstDate <= lastDate`. Needs a `Material` ancestor and bounded height.

```dart
SizedBox(height: 300, child: SDGAYearPicker(
  firstDate: HijriDateTime.fromHijri(1430, 1, 1),
  lastDate: HijriDateTime.fromHijri(1460, 1, 1),
  selectedDate: HijriDateTime.now(),
  calendarDelegate: const HijriCalendarDelegate(),
  onChanged: (d) => setState(() => _year = (d as HijriDateTime).year),
))
```

## 7. SDGAInputDatePickerFormField

A text field that parses dates through `calendarDelegate.parseCompactDate`. It must be inside a `Form`.

```dart
SDGAInputDatePickerFormField({
  Key? key,
  DateTime? initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  ValueChanged<DateTime>? onDateSubmitted,  // keyboard "done", only if valid
  ValueChanged<DateTime>? onDateSaved,      // FormState.save(), only if valid
  SelectableDayPredicate? selectableDayPredicate,
  String? errorFormatText,                  // default MaterialLocalizations.invalidDateFormatLabel
  String? errorInvalidText,                 // default dateOutOfRangeLabel
  String? fieldHintText,                    // default calendarDelegate.dateHelpText(...)
  String? fieldLabelText,                   // default MaterialLocalizations.dateInputLabel
  TextInputType? keyboardType,              // default TextInputType.datetime
  bool autofocus = false,                   // also selects the initial text once
  bool acceptEmptyDate = false,             // empty text passes validation
  FocusNode? focusNode,
  CalendarDelegate<DateTime> calendarDelegate = const GregorianCalendarDelegate(),
})
```

- Gregorian text format comes from `MaterialLocalizations.formatCompactDate`/`parseCompactDate` (locale-dependent, e.g. `MM/dd/yyyy` in en_US).
- Hijri text format is `d/m/yyyy`, the hint is `dd/mm/yyyy`, and `/` or `-` are accepted as separators. Validation only checks day 1..30 and month 1..12 (see §12).
- Changing `initialDate` resets the text on the next frame. Each dependency change (e.g. a locale switch) re-formats the text from the last *valid* date, which discards unsaved typing.

```dart
final formKey = GlobalKey<FormState>();
Form(key: formKey, child: SDGAInputDatePickerFormField(
  firstDate: DateTime(2000), lastDate: DateTime(2100),
  onDateSaved: (d) => _dob = d,
));
// later: if (formKey.currentState!.validate()) formKey.currentState!.save();
```

## 8. Cupertino pickers (Gregorian only)

These have no `calendarDelegate` and do not support Hijri. Labels come from `CupertinoLocalizations`. They need a bounded height (about 216). Show them with `showSDGAModal`.

```dart
SDGACupertinoDatePicker({
  Key? key,
  CupertinoDatePickerMode mode = CupertinoDatePickerMode.dateAndTime, // time|date|dateAndTime|monthYear; immutable after build
  required ValueChanged<DateTime> onDateTimeChanged,
  DateTime? initialDateTime,          // default DateTime.now(); later changes are ignored
  DateTime? minimumDate, DateTime? maximumDate,
  int minimumYear = 1, int? maximumYear,   // date & monthYear modes only
  int minuteInterval = 1,             // must divide 60; initial minute must be divisible by it
  bool use24hFormat = false,
  DatePickerDateOrder? dateOrder,     // override locale column order
  bool showDayOfWeek = false,         // date mode only (asserted)
  bool showTimeSeparator = false,     // time / dateAndTime only (asserted)
  double itemExtent = 32.0,
  SelectableDayPredicate? selectableDayPredicate,
  ChangeReportingBehavior changeReportingBehavior = ChangeReportingBehavior.onScrollUpdate,
  bool useMinimalColumnWidth = false,
})
```

- `onDateTimeChanged` fires while scrolling (or only at scroll end with `ChangeReportingBehavior.onScrollEnd`). Out-of-range values are grayed out and the picker snaps back. In `monthYear` mode the value is `DateTime(year, month)`.
- Debug asserts: `initialDateTime` must be within `minimumDate`/`maximumDate` and `minimumYear`/`maximumYear`, and must satisfy `selectableDayPredicate`.

```dart
SDGACupertinoTimerPicker({
  Key? key,
  CupertinoTimerPickerMode mode = CupertinoTimerPickerMode.hms, // hm | ms | hms
  Duration initialTimerDuration = Duration.zero,                // 0 <= d < 1 day
  int minuteInterval = 1, int secondInterval = 1,               // must divide 60 and the initial value
  AlignmentGeometry alignment = Alignment.center,
  double itemExtent = 32.0,
  required ValueChanged<Duration> onTimerDurationChanged,
  ChangeReportingBehavior changeReportingBehavior = ChangeReportingBehavior.onScrollUpdate,
})
```

```dart
SDGACupertinoPicker({
  Key? key,
  double diameterRatio = 1.07,
  FixedExtentScrollController? scrollController, // internal one created if null
  double squeeze = 1.45,
  ChangeReportingBehavior changeReportingBehavior = ChangeReportingBehavior.onScrollUpdate,
  required double itemExtent,
  required ValueChanged<int>? onSelectedItemChanged,
  required List<Widget> children,
  Widget? selectionOverlay = const SDGACupertinoPickerDefaultSelectionOverlay(),
  bool looping = false,
})
SDGACupertinoPicker.builder({..., required NullableIndexedWidgetBuilder itemBuilder, int? childCount, ...}) // no looping
```

```dart
showSDGAModal(context: context, builder: (context, _) => SizedBox(
  height: 216,
  child: SDGACupertinoDatePicker(
    mode: CupertinoDatePickerMode.date,
    initialDateTime: DateTime(2025, 1, 1),
    onDateTimeChanged: (d) => setState(() => _d = d),
  ),
));
```

## 9. HijriDateTime

`class HijriDateTime extends DateTime`. Internally it stores the Gregorian instant. **`year`, `month`, `day` and `weekday` are overridden to return Hijri values.** `hour`, `minute` and the other time fields, `isUtc`, `millisecondsSinceEpoch`, `compareTo`/`isBefore`/`==` and `difference` behave like `DateTime`.

| Member | Meaning |
|---|---|
| `int hYear, hMonth, hDay` | Hijri fields (also returned by `year`/`month`/`day`). `hMonth` is 1..12 |
| `int hWeekday` / `weekday` | 1 = Monday … 7 = Sunday (same as Gregorian weekday) |
| `int gYear, gMonth, gDay` | Gregorian fields |
| `HijriDateTime(int gYear, [gMonth, gDay, hour, minute, second, ms, µs])` | **Gregorian** components, local time |
| `HijriDateTime.utc(...)` | Gregorian components, UTC |
| `HijriDateTime.now()` | local now |
| `HijriDateTime.fromMillisecondsSinceEpoch(int)` / `.fromMicrosecondsSinceEpoch(int)` | local time (no `isUtc` param) |
| `static HijriDateTime fromHijri(int year, [int month = 1, int day = 1])` | Hijri → local midnight. No time params. `day < 1` becomes 1, and overflow rolls into the next month |
| `static HijriDateTime fromDatetime(DateTime)` | same instant, **always local** |
| `DateTime.toHijri()` (extension `HijriDateExtension`) | `= HijriDateTime.fromDatetime(this)` |
| `DateTime toDateTime()` | plain Gregorian `DateTime`; keeps time and UTC/local |
| `static HijriDateTime parse(String)` / `tryParse(String)` | Hijri ISO-like string: `1446-08-15`, `14460815`, `15-08-1446`, with optional `T13:27:00`, `Z`, `+03:00` |
| `add(Duration)`, `subtract(Duration)`, `toLocal()`, `toUtc()` | return `HijriDateTime` (always local, see §12) |
| `bool isBeforeSeconds(int)`, `isBeforeMinutes(int)` | `DateTime.now()` is before `this + n` |
| `String formatHijri(String format, String locale, bool useArabicNumerals)` | see §11 |

Arithmetic:

```dart
final h = HijriDateTime.fromHijri(1446, 9, 1);       // 1 Ramadan 1446 = 2025-03-01
final plus10 = h.add(const Duration(days: 10));      // 24h steps (DST caveat)
final safe   = HijriDateTime.fromHijri(h.year, h.month, h.day + 10); // calendar-day step, rolls months
final nextMonth = const HijriCalendarDelegate().addMonthsToMonthDate(h, 1); // 1st of next Hijri month
final days = const HijriCalendarDelegate().getDaysInMonth(1446, 9);         // 29 or 30 (DST caveat)
final greg = h.toDateTime();                         // DateTime(2025, 3, 1)
final back = DateTime(2025, 3, 1).toHijri();         // 1446/9/1
```

**Supported range:** conversion uses an Umm al-Qura table covering **1 Muharram 1343 – end of Dhu al-Hijjah 1500 AH (1 Aug 1924 – 16 Nov 2077)**. Outside that range an arithmetic fallback is used. Keep `firstDate`/`lastDate` inside **1343/1/1 .. 1500/12/29**. Values in the ~10 days before the table start and the ~3 months after its end are wrong (§12).

## 10. HijriCalendarDelegate

```dart
const HijriCalendarDelegate({String locale = 'en', bool useArabicNumerals = false})
```

| Method | Behaviour |
|---|---|
| `now()` | `HijriDateTime.now()` |
| `dateOnly(d)` | `fromHijri(d.year, d.month, d.day)`, local midnight, strips time |
| `getMonth(y, m)` / `getDay(y, m, d)` | `fromHijri(...)` |
| `getDaysInMonth(y, m)` | days between the 1st of this month and the next |
| `monthDelta(a, b)` | `(b.year-a.year)*12 + b.month-a.month` (Hijri) |
| `addMonthsToMonthDate(d, n)` | 1st of the Hijri month `n` months away. Wrong for most negative `n` (§12) |
| `addDaysToDate(d, n)` | `d.add(Duration(days: n))` |
| `firstDayOffset(y, m, loc)` | uses `loc.firstDayOfWeekIndex` |
| `formatMonthYear` | `'MMMM yyyy'` → "Ramadan 1446" / "رمضان 1446" |
| `formatYear(y, loc)` | `'yyyy'` |
| `formatMediumDate` | `'DD, MMMM dd'` → "Sat, Ramadan 1" (used as the dialog header) |
| `formatShortMonthDay` / `formatShortDate` / `formatFullDate` | `'MMMM dd'` / `'MMMM dd, yyyy'` / `'DDDD, MMMM dd, yyyy'` |
| `formatCompactDate` | `'dd/mm/yyyy'` → "1/9/1446" (not zero-padded) |
| `parseCompactDate(s, loc)` | `d/m/y` or `d-m-y`, **ASCII digits only**, day 1..30, month 1..12, else `null` |
| `dateHelpText` | `'dd/mm/yyyy'` (not localized) |

## 11. Formatting: formatHijri and HijriDateFormat

There are two formatters, and their tokens conflict.

**`hijri.formatHijri(format, locale, useArabicNumerals)`** does simple first-occurrence replacement. Each token is replaced once.

| Token | Output | Note |
|---|---|---|
| `dd` / `d` | day | `dd` is **not** zero-padded. `d` ignores `useArabicNumerals` |
| `DDDD` / `DD` | long / short weekday ("Saturday"/"Sat", "السبت"/"سبت") | |
| `mm` / `m` | month number | not padded |
| `MMMM` / `MM` | long / short month name ("Ramadan"/"Ram", "رمضان"/"رمض") | |
| `yyyy` / `yy` | year / last 2 digits | `yy` throws if year < 1000 |

`locale` is `'ar'` or anything else, which gives English. `useArabicNumerals` converts digits to ٠-٩.

**`HijriDateFormat(String pattern, [String? locale])`** uses intl-style patterns. The default locale is `"en"`, and only `"ar"` gives Arabic.

```dart
final f = HijriDateFormat('EEEE d MMMM y', 'ar')..useNativeDigits = true; // ٠-٩ digits (ar only)
f.format(HijriDateTime.fromHijri(1446, 8, 5)); // الثلاثاء ٥ شعبان ١٤٤٦
HijriDateFormat('dd/MM/yyyy').format(h);       // 05/08/1446  (MM = padded NUMBER here)
```

| Pattern | Meaning |
|---|---|
| `d`, `dd` | Hijri day, padded to width |
| `M`, `MM` / `MMM` / `MMMM` / `MMMMM` | month number / short / long / narrow name (`L…` standalone) |
| `y`, `yyyy` / `yy` | year / 2-digit year |
| `E…E` (≥4) / `E` | weekday long / short. `c` standalone |
| `H`, `h`, `K`, `k`, `m`, `s`, `S`, `a` | time fields, same as intl |
| `Q` | quarter of the Hijri year |
| `'text'` | literal, and `''` gives a quote |

Avoid `G` (prints AD/م), `D` (Gregorian day-of-year) and `z`/`Z`/`v` (throw `UnimplementedError`). Arabic `MMMMM` uses Gregorian initials. **There is no `parse` method**, even though the class doc shows one. To parse, use `HijriDateTime.parse` or the delegate's `parseCompactDate`.

Arabic long month names: محرم، صفر، رجب، شعبان، رمضان، شوال، ذو القعدة، ذو الحجة are the same in both formatters. Months 3–6 differ:
- `formatHijri` and the delegate: ربيع الاول، ربيع الثاني، جمادى الأول، جمادى الثاني
- `HijriDateFormat`: ربيع الأول، ربيع الثاني، جمادى الاول، جمادى الثانية

English is "Sha'aban". Months 3–6, 11 and 12 differ only in capitalization: `formatHijri` gives "Rabi' Al-Awwal" and "Dhu Al-Qi'dah", `HijriDateFormat` gives "Rabi' al-awwal" and "Dhu al-Qi'dah". If you need the exact text to match, use one formatter everywhere.

## 12. Gotchas

1. **`HijriDateTime(1446, 9, 1)` is Gregorian year 1446.** Use `HijriDateTime.fromHijri(1446, 9, 1)`. The README Hijri example and the `SDGACalendarDatePicker` dartdoc both make this mistake and fail the `initialDate <= lastDate` assert.
2. **Mixing types throws.** In Hijri mode every date passed in must be a `HijriDateTime`, and ranges must be `DateTimeRange<HijriDateTime>`. A range *returned* by the Hijri range picker is `DateTimeRange<DateTime>`, so re-wrap it before passing it back (§4).
3. **Results are Hijri-valued `DateTime`s.** `picked.year` is Hijri. Before storing, sending to a server, using `DateFormat`, `DateUtils.dateOnly`, `copyWith`, `toString` or `toIso8601String`, call `.toDateTime()`. Those APIs read the overridden getters and produce Gregorian dates in year ~1446 CE. For example, `h.copyWith(hour: 5)` returns year 1446 CE and `h.toString()` gives `1446-08-15 00:00:00.000`.
4. **UTC is not preserved.** `fromDatetime`, `toHijri()`, `add`, `subtract`, `toUtc()` and `parse('...Z')` all return *local* instances, and `toUtc().isUtc == false`. The Hijri day is computed from the local wall-clock date. Convert UTC timestamps with `.toLocal().toHijri()` and compare instants, not fields.
5. **DST timezones lose the last day of one Hijri month per year.** `getDaysInMonth` truncates across DST (e.g. Ramadan 1446 shows 28 days in America/New_York). `addDaysToDate` uses 24h durations. Saudi time (no DST) is unaffected. Don't rely on the delegate's month lengths in DST zones.
6. **Arabic numerals break input mode.** With `useArabicNumerals: true`, the compact text is ١٥/٨/١٤٤٦, but `parseCompactDate` only reads ASCII digits, so the dialog in input mode cannot be confirmed. Use `DatePickerEntryMode.calendarOnly` when `useArabicNumerals` is true.
7. **Typed day 30 in a 29-day month is accepted** and silently becomes the 1st of the next month. If you need it rejected, re-validate the result with `getDaysInMonth`.
8. **`addMonthsToMonthDate(d, n)` is wrong for negative `n` that crosses a year** (e.g. 1446/3 −12 gives 1446/3). For past months use `fromHijri` and compute `(y, m)` yourself with floor division.
9. **Range limits:** stay within 1343–1500 AH. Dates 22–31 Jul 1924 produce day −9..0, and dates from 17 Dec 2077 for about 3 months produce days 31..99. The table also has a few malformed historic months (1343/9, 1345/5, 1345/8, 1348/11, 1348/12, 1349/10, 1349/11, 1364/8) with 28 or 31 days.
10. **Hijri names ignore the app locale.** Pass `HijriCalendarDelegate(locale: 'ar')`. `SDGACalendarDatePicker.hijri` cannot set it. Weekday initials and button labels need `GlobalMaterialLocalizations` for Arabic.
11. **`SDGAYearPicker.onChanged` gives a month-start date**, not the selected day.
12. **State restoration in Hijri mode crashes.** `RestorableDateTimeN` restores a plain `DateTime`. Don't set `restorationId` on the dialogs together with `HijriCalendarDelegate`.
13. **`HijriDateTime.parse('15081446')`** is read as YYYYMMDD. Out-of-range months and days are not rejected (`1446-13-40` gives 1447/2/10). Use separators and validate.
14. **Time of day:** all Material pickers strip the time (`dateOnly`). To combine a picked date with a time, use `toDateTime()` and then `DateTime(g.year, g.month, g.day, hh, mm)`.
15. The Cupertino pickers are Gregorian only. For Hijri, use the Material pickers.
