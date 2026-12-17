# Dates: pickers, dialogs and the Hijri calendar

Reference for `showSDGADatePicker`, `showSDGADateRangePicker`, `SDGADatePickerDialog`, `SDGADateRangePickerDialog`, `SDGACalendarDatePicker`, `SDGAYearPicker`, `SDGADatePickerFormField`, `SDGAInputDatePickerFormField`, `SDGACupertinoDatePicker`, `SDGACupertinoTimerPicker`, `SDGACupertinoPicker`, `HijriDateTime`, `HijriCalendarDelegate`, `HijriDateFormat` and the `toHijri()` extension. All signatures come from `lib/src/widgets/date_pickers/**`, `lib/src/widgets/inputs/sdga_date_picker_form_field.dart`, `lib/src/widgets/inputs/sdga_input_date_picker_form_field.dart` and `lib/src/hijri/**`.

## Contents

1. [Setup and localization](#1-setup-and-localization)
2. [Gregorian vs Hijri: how switching works](#2-gregorian-vs-hijri-how-switching-works)
3. [showSDGADatePicker / SDGADatePickerDialog](#3-showsdgadatepicker--sdgadatepickerdialog)
4. [showSDGADateRangePicker / SDGADateRangePickerDialog](#4-showsdgadaterangepicker--sdgadaterangepickerdialog)
5. [SDGACalendarDatePicker](#5-sdgacalendardatepicker)
6. [SDGAYearPicker](#6-sdgayearpicker)
7. [Date form fields: SDGADatePickerFormField and SDGAInputDatePickerFormField](#7-date-form-fields-sdgadatepickerformfield-and-sdgainputdatepickerformfield)
8. [Cupertino pickers (Gregorian only)](#8-cupertino-pickers-gregorian-only)
9. [HijriDateTime](#9-hijridatetime)
10. [HijriCalendarDelegate](#10-hijricalendardelegate)
11. [Formatting: formatHijri and HijriDateFormat](#11-formatting-formathijri-and-hijridateformat)
12. [Western vs Eastern Arabic digits](#12-western-vs-eastern-arabic-digits)
13. [Gotchas](#13-gotchas)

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
- **Hijri month and day names in the dialogs do not follow the app locale.** They come from `HijriCalendarDelegate(locale: 'ar' | 'en')`, which defaults to `'en'`. (Only `SDGACalendarDatePicker.hijri` follows the app locale by default, §5.) The calendar grid still takes weekday initials and `firstDayOfWeekIndex` from `MaterialLocalizations`. For an Arabic app, pass the locale explicitly:

```dart
final lang = Localizations.localeOf(context).languageCode; // 'ar' or 'en'
final delegate = HijriCalendarDelegate(locale: lang == 'ar' ? 'ar' : 'en', useArabicNumerals: false);
```

- `HijriCalendarDelegate(locale:)`, `HijriDateFormat(pattern, locale)` and `formatHijri(..., locale, ...)` treat `'ar'` and regional Arabic locales (`'ar_SA'`, `'ar-EG'`) as Arabic; anything else gives English.

## 2. Gregorian vs Hijri: how switching works

Every Material picker takes `CalendarDelegate<DateTime> calendarDelegate`, which defaults to Flutter's `const GregorianCalendarDelegate()`. To switch to Hijri:

1. Pass `calendarDelegate: const HijriCalendarDelegate()` (or one with `locale: 'ar'`).
2. Make **every** date argument a `HijriDateTime`: `firstDate`, `lastDate`, `initialDate`, `currentDate`, and the start and end of `initialDateRange`. `HijriCalendarDelegate` is a `CalendarDelegate<HijriDateTime>`, so a plain `DateTime` throws at runtime: `TypeError: 'DateTime' is not a subtype of type 'HijriDateTime'`.
3. For `showSDGADateRangePicker`, `initialDateRange` may be a `DateTimeRange` of either type argument, as long as `start`/`end` are `HijriDateTime` (a range it returned can be passed straight back). `SDGADateRangePickerDialog` used directly still needs `DateTimeRange<HijriDateTime>`.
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
- `SDGADatePickerDialog(...)` takes the same fields plus `String? restorationId` and `EdgeInsets insetPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 24)`, and is named `initialCalendarMode` instead of `initialDatePickerMode`. Use it only with `Navigator.restorablePush` for state restoration; a Hijri selection is restored as a `HijriDateTime`.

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

#### DGA usage

DGA "Date Picker" (checklist #36). These rules apply to `showSDGADatePicker`, `showSDGADateRangePicker` and `SDGACalendarDatePicker`.
- Use a date picker for scheduling, booking appointments and entering dates such as birthdates. Open it from a date field or a calendar icon. In a form, use `SDGADatePickerFormField` (§7), which is exactly that field (calendar icon, opens this picker, formats the result, `validator`/`onSaved`), for Gregorian and Hijri; don't hand-build a `readOnly` `SDGATextFormField` for it.
- Let users type the date as well as pick it: keep `initialEntryMode` at `calendar` or `input` (both show the toggle) rather than `calendarOnly`. For a date far from today, such as a birthdate, start in year mode with `initialDatePickerMode: DatePickerMode.year`.
- Set `firstDate`/`lastDate` to the real valid range and use `selectableDayPredicate` for unavailable days, so invalid dates appear disabled instead of failing after selection.
- Today is highlighted from `currentDate` and the selected date from `initialDate`; pass `initialDate` when there is a current value so the picker opens on it.
- Interactive states (Default, Hovered, Pressed, Focused, Disabled) are built in (checklist #36). Don't restyle the calendar's shape, colours or spacing.
- The actions are the built-in Cancel and Confirm buttons. Override the labels with `cancelText`/`confirmText` (`saveText` in the range picker) only to match your app's terminology; keep the same words everywhere.
- In Arabic apps, use `HijriCalendarDelegate(locale: 'ar')` when the service works in Hijri dates, and show the same calendar system in the field text as in the picker.
- The DGA Single-Month view is the dialog's month grid. The Dual-Month view (two months side by side) is not exposed by the package; the range picker shows a vertically scrolling list of months instead.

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
- Confirm (`saveText`) is enabled only when both ends are set. Input mode validates on Save, shows `errorInvalidRangeText` when start > end, and uses `calendarDelegate.parseCompactDate`. `inputOnly` mode works without a `currentDate`.
- `datePickerTheme.locale` is **not** honored here (unlike §3). Pass `locale:` yourself.
- `const SDGADateRangePickerDialog({initialDateRange, required firstDate, required lastDate, currentDate, initialEntryMode, helpText, cancelText, confirmText, saveText, errorInvalidRangeText, errorFormatText, errorInvalidText, fieldStartHintText, fieldEndHintText, fieldStartLabelText, fieldEndLabelText, keyboardType = TextInputType.datetime, restorationId, switchToInputEntryModeIcon, switchToCalendarEntryModeIcon, selectableDayPredicate, calendarDelegate = const GregorianCalendarDelegate()})` does not call `dateOnly` itself, so pass midnight dates.

```dart
// Hijri range.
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
  // range is DateTimeRange<DateTime> holding HijriDateTime objects. It can be
  // passed back as initialDateRange as is; cast the ends to read Hijri fields.
  final start = range.start as HijriDateTime;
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
  String? locale,                          // null: app locale ('ar…' gives Arabic names)
})
```

- Asserts match §3. Give it a bounded height, for example `SizedBox(height: 350)`.
- In year mode, picking a year keeps the selected day clamped to that month's length and to `[firstDate, lastDate]`. It selects that day only if `selectableDayPredicate` accepts it.
- `.hijri` uses the app locale for month and weekday names unless `locale` overrides it. With the main constructor and `calendarDelegate: const HijriCalendarDelegate(...)`, the delegate's `locale` (default `'en'`) applies and `onDateChanged` gives a `DateTime` that you must cast.
- The initial screen-reader announcement formats the date with the calendar delegate, so Hijri dates are read with Hijri month names.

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

## 7. Date form fields: SDGADatePickerFormField and SDGAInputDatePickerFormField

Two `Form` fields hold a date:

| | `SDGADatePickerFormField<T>` | `SDGAInputDatePickerFormField` |
|---|---|---|
| Input | tap (or Enter/Space, or screen-reader activate) opens `showSDGADatePicker` | the user types the date |
| Use for | most mobile forms: birth date, appointment, expiry date | power users, dates faster to type than to pick |
| Hijri | `SDGADatePickerFormField.hijri(...)` or `calendarDelegate: HijriCalendarDelegate(...)`; all values and callbacks typed `HijriDateTime` | `calendarDelegate: HijriCalendarDelegate()` + `HijriDateTime` values; callbacks typed `DateTime` (cast) |
| Value / validation | `FormField<T>`: `validator`, `onSaved`, `onChanged` get `T` | own parsing; `errorFormatText`/`errorInvalidText`, `onDateSaved` |

### SDGADatePickerFormField

```dart
SDGADatePickerFormField<T extends DateTime>({
  Key? key,
  T? initialDate,                          // the field's initial value
  T? value,                                // a value the parent holds (a cubit): the field follows it when it changes; not with initialDate
  required T firstDate,
  required T lastDate,
  T? currentDate,                          // "today" in the picker; default delegate.now()
  CalendarDelegate<T>? calendarDelegate,   // null -> GregorianCalendarDelegate (only for T = DateTime)
  ValueChanged<T>? onChanged,              // after a pick; not on cancel
  FormFieldSetter<T>? onSaved,
  FormFieldValidator<T>? validator,        // e.g. required: (d) => d == null ? '...' : null
  FormFieldErrorBuilder? errorBuilder,
  String? forceErrorText,
  AutovalidateMode? autovalidateMode,      // null -> disabled
  bool? enabled,                           // null -> decoration.enabled
  bool Function(T day)? selectableDayPredicate,
  SDGAInputDecoration decoration = const SDGAInputDecoration(),
  String Function(T date)? formatDate,     // default calendarDelegate.formatCompactDate
  DatePickerEntryMode initialEntryMode = DatePickerEntryMode.calendar,
  DatePickerMode initialDatePickerMode = DatePickerMode.day,
  String? cancelText, String? confirmText,
  FocusNode? focusNode, bool autofocus = false,
  bool readOnly = false,                   // shows the value, focusable, never opens the picker; still validates and saves
})

factory SDGADatePickerFormField.hijri({
  // same arguments, with HijriDateTime for every date and callback, plus:
  String? locale,                          // null: app language ('ar…' gives Arabic month names)
  bool useArabicNumerals = false,          // ٠-٩ in the field text and the picker
  // (no calendarDelegate)
})
```

- `T` is inferred from the dates or the delegate. With `calendarDelegate: HijriCalendarDelegate(...)` or `.hijri`, `firstDate: DateTime(2020)` is a **compile** error rather than the runtime `TypeError` of §2, and `validator`/`onSaved`/`onChanged`/`selectableDayPredicate` receive `HijriDateTime` with no cast. Use `HijriDateTime.fromHijri(y, m, d)` or `d.toHijri()` for the bounds, never `HijriDateTime(y, m, d)` (§9).
- The dates are passed through `calendarDelegate.dateOnly`. The value may be **outside** `[firstDate, lastDate]` (an old record's date): it is shown and validated as it is, and the picker opens on the nearest date it accepts (in range and passing `selectableDayPredicate`). Check the range in your `validator` when an old date must be changed.
- As with any `FormField`, changing `initialDate` later does not change the value. For a date the parent holds (a cubit), pass `value:` instead: when a rebuild passes a different `value`, the field takes it (no `onChanged`, not counted as user interaction) and `reset()` returns to it. A pick still calls `onChanged`; if the parent doesn't pass it back, the field keeps the pick.
  ```dart
  BlocBuilder<AppointmentCubit, AppointmentState>(
    builder: (context, state) => SDGADatePickerFormField(
      value: state.date,
      firstDate: state.firstDate,
      lastDate: state.lastDate,
      onChanged: context.read<AppointmentCubit>().dateChanged,
      decoration: const SDGAInputDecoration(labelText: 'تاريخ الموعد'),
    ),
  )
  ```
- Field text: `formatDate(value)`, else `calendarDelegate.formatCompactDate`, which is the locale's numeric date for Gregorian (`1/15/2025` in en_US) and zero-padded `dd/mm/yyyy` for Hijri (`15/08/1446`, or `١٥/٠٨/١٤٤٦` with `useArabicNumerals`). For month names pass e.g. `formatDate: (d) => delegate.formatShortDate(d, MaterialLocalizations.of(context))`.
- Decoration: `hintText` defaults to `MaterialLocalizations.datePickerHelpText` ("Select date" / "اختيار التاريخ"), `suffixIcon` to a calendar icon. Size, label, helper and error come from `decoration` like any SDGA input ([forms.md §2](forms.md#2-sdgainputdecoration)). A validator error replaces `decoration.errorText`.
- `enabled: false` greys the field and it does not open. `readOnly: true` shows the date like a read-only text field (not greyed), stays focusable and readable, still validates and saves, and never opens the picker; screen readers hear a read-only field, not a button.
- Semantics: one button node whose label is the label, the date (or hint) and the helper; activating it opens the picker.
- Pick results are `T` at runtime too: `HijriDateTime` for a Hijri delegate. Call `.toDateTime()` to store a Gregorian `DateTime`.

```dart
// Gregorian
SDGADatePickerFormField(
  firstDate: DateTime(1900),
  lastDate: DateTime.now(),
  initialDatePickerMode: DatePickerMode.year,      // birth date: start on years
  decoration: const SDGAInputDecoration(labelText: 'Date of birth'),
  validator: (DateTime? d) => d == null ? 'Select a date' : null,
  onSaved: (DateTime? d) => _dob = d,
)

// Hijri, typed, Arabic month names when the app is in Arabic
SDGADatePickerFormField.hijri(
  firstDate: HijriDateTime.fromHijri(1440, 1, 1),
  lastDate: HijriDateTime.fromHijri(1450, 12, 1),
  initialDate: _expiry,                             // HijriDateTime?
  decoration: const SDGAInputDecoration(labelText: 'تاريخ انتهاء الهوية'),
  validator: (HijriDateTime? d) => d == null ? 'الرجاء اختيار التاريخ' : null,
  onSaved: (HijriDateTime? d) => _expiry = d,      // d!.toDateTime() for the API
)

// Hijri with a fixed delegate: same typing
SDGADatePickerFormField(
  firstDate: HijriDateTime.fromHijri(1440),
  lastDate: HijriDateTime.fromHijri(1450),
  calendarDelegate: const HijriCalendarDelegate(locale: 'ar'),
  onChanged: (HijriDateTime d) => print('${d.hDay}/${d.hMonth}/${d.hYear}'),
)
```

### SDGAInputDatePickerFormField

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
  SDGAInputSize size = SDGAInputSize.large,  // DGA's date field only comes in large (forms.md §2)
})
```

- Gregorian text format comes from `MaterialLocalizations.formatCompactDate`/`parseCompactDate` (locale-dependent, e.g. `MM/dd/yyyy` in en_US).
- Hijri text format is zero-padded `dd/mm/yyyy` (e.g. `05/08/1446`), matching the hint. `/` or `-` are accepted as separators, ASCII, Eastern Arabic (٠-٩) and Persian (۰-۹) digits are read, and days past the real end of the month (30/1/1446 in a 29-day month) are rejected.
- Changing `initialDate` resets the text on the next frame. Each dependency change (e.g. a locale switch) re-formats the text from the last *valid* date, which discards unsaved typing.

```dart
final formKey = GlobalKey<FormState>();
Form(key: formKey, child: SDGAInputDatePickerFormField(
  firstDate: DateTime(2000), lastDate: DateTime(2100),
  onDateSaved: (d) => _dob = d,
));
// later: if (formKey.currentState!.validate()) formKey.currentState!.save();
```

#### DGA usage
- Prefer `SDGADatePickerFormField` in mobile forms: it is the DGA date field (input + calendar icon + picker). Label it, add a required `validator` when the date is mandatory, and set `initialDatePickerMode: DatePickerMode.year` for dates far from today.
- `SDGAInputDatePickerFormField` is the DGA "Date Input" part on its own: use it when typing the date is faster than picking, and pair it with the picker (§3) otherwise. Put the expected format in `fieldHintText` and write `errorFormatText`/`errorInvalidText` in the same wording style as your other field errors (see [forms.md §17](forms.md#17-recipe-a-validated-form)), for example "الرجاء إدخال التاريخ بصيغة يوم/شهر/سنة".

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

`class HijriDateTime extends DateTime`. Internally it stores the Gregorian instant. **`year`, `month`, `day` and `weekday` are overridden to return Hijri values.** `hour`, `minute` and the other time fields, `isUtc`, `millisecondsSinceEpoch`, `compareTo`/`isBefore`/`==` and `difference` behave like `DateTime`. `toString()`/`toIso8601String()` return the **Gregorian** string, so `DateTime.parse` reads back the same instant.

| Member | Meaning |
|---|---|
| `int hYear, hMonth, hDay` | Hijri fields (also returned by `year`/`month`/`day`). `hMonth` is 1..12 |
| `int hWeekday` / `weekday` | 1 = Monday … 7 = Sunday (same as Gregorian weekday) |
| `int gYear, gMonth, gDay` | Gregorian fields |
| `HijriDateTime(int gYear, [gMonth, gDay, hour, minute, second, ms, µs])` | **Gregorian** components, local time |
| `HijriDateTime.utc(...)` | Gregorian components, UTC |
| `HijriDateTime.now()` | local now |
| `HijriDateTime.fromMillisecondsSinceEpoch(int, {bool isUtc = false})` / `.fromMicrosecondsSinceEpoch(int, {bool isUtc = false})` | local time, or UTC with `isUtc: true` |
| `static HijriDateTime fromHijri(int year, [int month = 1, int day = 1])` | Hijri → local midnight. No time params. `day < 1` becomes 1, and overflow rolls into the next month |
| `static HijriDateTime fromDatetime(DateTime)` | same instant; UTC stays UTC, local stays local |
| `DateTime.toHijri()` (extension `HijriDateExtension`) | `= HijriDateTime.fromDatetime(this)` |
| `DateTime toDateTime()` | plain Gregorian `DateTime`; keeps time and UTC/local |
| `static HijriDateTime parse(String)` / `tryParse(String)` | Hijri ISO-like string: `1446-08-15`, `14460815`, `15-08-1446`, `15081446` (read as DD/MM/YYYY when YYYYMMDD is invalid), with optional `T13:27:00`, `Z`, `+03:00`. Month outside 1..12 or day outside 1..30 throws `FormatException`; day 30 of a 29-day month rolls over. `...Z` gives a UTC value |
| `add(Duration)`, `subtract(Duration)`, `toLocal()`, `toUtc()` | return `HijriDateTime`, keeping UTC/local like `DateTime` |
| `HijriDateTime copyWith({int? year, int? month, int? day, int? hour, int? minute, int? second, int? millisecond, int? microsecond, bool? isUtc})` | returns `HijriDateTime`; `year/month/day` are **Hijri** (overflow rolls like `fromHijri`); keeps time zone. Wins over the `DateTime.copyWith` extension only when the static type is `HijriDateTime` |
| `bool isBeforeSeconds(int)`, `isBeforeMinutes(int)` | `DateTime.now()` is before `this + n` |
| `String formatHijri(String format, String locale, bool useArabicNumerals)` | see §11 |

Arithmetic:

```dart
final h = HijriDateTime.fromHijri(1446, 9, 1);       // 1 Ramadan 1446 = 2025-03-01
final plus10 = h.add(const Duration(days: 10));      // 24h steps (DST zones: may shift the hour)
final safe   = h.copyWith(day: h.day + 10);          // calendar-day step, rolls months
final nextMonth = const HijriCalendarDelegate().addMonthsToMonthDate(h, 1); // 1st of next Hijri month
final days = const HijriCalendarDelegate().getDaysInMonth(1446, 9);         // 29 or 30
final greg = h.toDateTime();                         // DateTime(2025, 3, 1)
final back = DateTime(2025, 3, 1).toHijri();         // 1446/9/1
```

**Supported range:** conversion uses an Umm al-Qura table covering **1 Muharram 1343 – 29 Dhu al-Hijjah 1500 AH (1 Aug 1924 – 16 Nov 2077)**; every month in it has 29 or 30 days. Outside that range the arithmetic (tabular) Islamic calendar is used, joined to the table without a gap. Every date converts to a valid Hijri date (days 1..30), but dates outside the table can differ from official Umm al-Qura by a day or two.

## 10. HijriCalendarDelegate

```dart
const HijriCalendarDelegate({String locale = 'en', bool useArabicNumerals = false})
```

| Method | Behaviour |
|---|---|
| `now()` | `HijriDateTime.now()` |
| `dateOnly(d)` | `fromHijri(d.year, d.month, d.day)`, local midnight, strips time |
| `getMonth(y, m)` / `getDay(y, m, d)` | `fromHijri(...)` |
| `getDaysInMonth(y, m)` | days between the 1st of this month and the next, counted on UTC dates (DST-safe) |
| `monthDelta(a, b)` | `(b.year-a.year)*12 + b.month-a.month` (Hijri) |
| `addMonthsToMonthDate(d, n)` | 1st of the Hijri month `n` months away (any sign of `n`) |
| `addDaysToDate(d, n)` | adds `n` calendar days (DST-safe), keeping the time and UTC/local |
| `firstDayOffset(y, m, loc)` | uses `loc.firstDayOfWeekIndex` |
| `formatMonthYear` | `'MMMM yyyy'` → "Ramadan 1446" / "رمضان 1446" |
| `formatYear(y, loc)` | `'yyyy'` |
| `formatMediumDate` | `'DD, MMMM d'` → "Sat, Ramadan 1" (used as the dialog header) |
| `formatShortMonthDay` / `formatShortDate` / `formatFullDate` | `'MMMM d'` / `'MMMM d, yyyy'` / `'DDDD, MMMM d, yyyy'` (day unpadded) |
| `formatCompactDate` | `'dd/mm/yyyy'` → "01/09/1446" (zero-padded) |
| `parseCompactDate(s, loc)` | `d/m/y` or `d-m-y`; ASCII, Eastern Arabic or Persian digits; bidi marks ignored; month 1..12 and day 1..`getDaysInMonth`, else `null` |
| `dateHelpText` | `'dd/mm/yyyy'` (not localized) |

## 11. Formatting: formatHijri and HijriDateFormat

There are two formatters, and their tokens conflict.

**`hijri.formatHijri(format, locale, useArabicNumerals)`** does simple first-occurrence replacement. Each token is replaced once.

| Token | Output | Note |
|---|---|---|
| `dd` / `d` | day | `dd` zero-padded, `d` unpadded |
| `DDDD` / `DD` | long / short weekday ("Saturday"/"Sat", "السبت"/"سبت") | |
| `mm` / `m` | month number | `mm` zero-padded, `m` unpadded |
| `MMMM` / `MM` | long / short month name ("Ramadan"/"Ram", "رمضان"/"رمض") | |
| `yyyy` / `yy` | year / last 2 digits (zero-padded) | |

`locale` `'ar'` (or `'ar_SA'`, `'ar-EG'`) gives Arabic; anything else gives English. `useArabicNumerals` converts every number to ٠-٩.

**`HijriDateFormat(String pattern, [String? locale])`** uses intl-style patterns. The default locale is `"en"`; `"ar"` and regional Arabic locales give Arabic.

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
| `G` / `D` | era (AH / هـ) / Hijri day of year |
| `z`, `v` / `Z` | time zone name / RFC 822 offset |
| `E…E` (≥4) / `E` | weekday long / short. `c` standalone |
| `H`, `h`, `K`, `k`, `m`, `s`, `S`, `a` | time fields, same as intl |
| `Q` | quarter of the Hijri year |
| `'text'` | literal, and `''` gives a quote |

Arabic `MMMMM` uses Hijri initials. **There is no `parse` method.** To parse, use `HijriDateTime.parse` or the delegate's `parseCompactDate`.

Arabic long month names: محرم، صفر، رجب، شعبان، رمضان، شوال، ذو القعدة، ذو الحجة are the same in both formatters. Months 3–6 differ:
- `formatHijri` and the delegate: ربيع الاول، ربيع الثاني، جمادى الأول، جمادى الثاني
- `HijriDateFormat`: ربيع الأول، ربيع الثاني، جمادى الاول، جمادى الثانية

English is "Sha'aban". Months 3–6, 11 and 12 differ only in capitalization: `formatHijri` gives "Rabi' Al-Awwal" and "Dhu Al-Qi'dah", `HijriDateFormat` gives "Rabi' al-awwal" and "Dhu al-Qi'dah". If you need the exact text to match, use one formatter everywhere.

## 12. Western vs Eastern Arabic digits

Every Hijri formatter in the library writes Western digits (0-9) by default: `HijriDateFormat.useNativeDigits` and `HijriCalendarDelegate(useArabicNumerals:)` are both `false`. Gregorian text comes from `package:intl`, through `DateFormat`/`NumberFormat` directly or through `GlobalMaterialLocalizations`/`GlobalCupertinoLocalizations`. Which digits intl uses depends on the locale (verified on intl 0.20):

| App locale | intl output | Matches Hijri default? |
|---|---|---|
| `Locale('ar')`, and `ar_SA`, which falls back to `ar` | `17 ديسمبر 2026`, `1,234.5` | Yes |
| `Locale('ar', 'EG')` | `١٧ ديسمبر ٢٠٢٦`, `١٬٢٣٤٫٥` | No |

This changes the SDGA pickers, not only your own `DateFormat` calls. With `ar_EG`, the Gregorian dialog header, calendar grid and `SDGAInputDatePickerFormField` text, and the `SDGACupertinoDatePicker` wheels, use Eastern digits. A Hijri picker is not affected: its header, grid, year list and input all take their digits from `HijriCalendarDelegate(useArabicNumerals:)`, whatever the locale.

**Recommended: use `Locale('ar')`.** It shows Western digits everywhere with no setup. If you must use a regional locale that defaults to Eastern digits, turn native digits off for `DateFormat` before `runApp`. GlobalMaterialLocalizations caches its formatters when it first loads, so a later call is ignored until restart:

```dart
// `show DateFormat`: intl also exports a TextDirection that would shadow Flutter's.
import 'package:intl/intl.dart' show DateFormat;

void main() {
  // The key must be the exact intl locale name ('ar_EG'); 'ar' does not cover it.
  DateFormat.useNativeDigitsByDefaultFor('ar_EG', false);
  runApp(const MyApp());
}
```

This covers `DateFormat`, the Material picker headers, input fields and year list, and the Cupertino date picker. It does **not** cover `NumberFormat`: intl has no such switch for numbers. So `MaterialLocalizations.formatDecimal`, which draws the day numbers in the calendar grid of a Gregorian picker (as in Material's own pickers), stays Eastern under `ar_EG`. No app-level setting fixes that Gregorian grid; a Hijri grid follows its delegate instead. That is one more reason to use `Locale('ar')`.

**Eastern digits everywhere:** set the app locale to `Locale('ar', 'EG')`, so intl and the Gregorian picker grids use ٠-٩. Then opt the Hijri side in with `useArabicNumerals: true` on `HijriCalendarDelegate` and `SDGACalendarDatePicker.hijri`, `formatHijri(..., true)`, and `useNativeDigits = true` on each `HijriDateFormat`. Under plain `Locale('ar')`, `DateFormat.useNativeDigits = true` changes nothing (intl's `ar` symbols have no native zero), so Gregorian grids stay Western; Hijri pickers with `useArabicNumerals: true` are Eastern in any locale.

```dart
import 'package:intl/intl.dart' show DateFormat;

final hijri = HijriDateFormat('d MMMM y', 'ar')..useNativeDigits = true; // ٨ رجب ١٤٤٨
final greg = DateFormat.yMMMd('ar_EG');                                  // ١٧ ديسمبر ٢٠٢٦
const delegate = HijriCalendarDelegate(locale: 'ar', useArabicNumerals: true);
```

## 13. Gotchas

1. **`HijriDateTime(1446, 9, 1)` is Gregorian year 1446.** Use `HijriDateTime.fromHijri(1446, 9, 1)`. Passing it as a Hijri bound fails the `initialDate <= lastDate` assert.
2. **Mixing types throws.** In Hijri mode every date passed in must be a `HijriDateTime` (a plain `DateTime` gives a `TypeError`). Ranges passed to `showSDGADateRangePicker` only need `HijriDateTime` ends (§4).
3. **Results are Hijri-valued `DateTime`s.** `picked.year` is Hijri. Before storing, sending to a server or using `DateFormat`, call `.toDateTime()`. `toString()`/`toIso8601String()` are already Gregorian, and `HijriDateTime.copyWith` is Hijri-aware. **Still wrong (known limitation):** `DateUtils.dateOnly(h)` and the `DateTime.copyWith` extension when the static type is `DateTime` (e.g. on an uncast picker result) rebuild from the Hijri `year/month/day` and give a date in ~1446 CE. Cast to `HijriDateTime` or call `.toDateTime()` first.
4. **UTC is preserved** by `fromDatetime`, `toHijri()`, `toUtc()`, `add`, `subtract`, `copyWith` and `parse('...Z')`. The Hijri fields follow the value's own calendar date (UTC date for UTC values, local date otherwise), so the same instant can be a different Hijri day in UTC and local time.
5. **`h.add(Duration(days: n))` is 24-hour steps**, which can shift the hour across DST. For calendar days use `h.copyWith(day: h.day + n)` or `HijriCalendarDelegate().addDaysToDate(h, n)`.
6. **Range limits:** 1343–1500 AH use the Umm al-Qura table; other dates use the arithmetic calendar and may be off by a day or two from official dates. All days are valid (1..30).
7. **Dialog Hijri names follow `HijriCalendarDelegate(locale:)`, not the app.** Pass `HijriCalendarDelegate(locale: 'ar')` for Arabic. Weekday initials and button labels need `GlobalMaterialLocalizations` for Arabic.
8. **`SDGAYearPicker.onChanged` gives a month-start date**, not the selected day.
9. **`HijriDateTime.parse` accepts day 30 of a 29-day month** and rolls over, like `DateTime.parse`. The picker input field (`parseCompactDate`) rejects it.
10. **Time of day:** all Material pickers strip the time (`dateOnly`). To combine a picked date with a time, use `toDateTime()` and then `DateTime(g.year, g.month, g.day, hh, mm)`.
11. The Cupertino pickers are Gregorian only. For Hijri, use the Material pickers.
