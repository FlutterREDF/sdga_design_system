import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// A read-only date field that opens [showSDGADatePicker] when tapped, for use
/// in a [Form].
///
/// The field shows the selected date formatted by [calendarDelegate] (or by
/// [formatDate]), and a calendar icon. Tapping it, or activating it with the
/// keyboard or a screen reader, opens the date picker dialog on the current
/// value. The picked date becomes the field's value, which [validator] and
/// [onSaved] receive through the enclosing [Form].
///
/// The type argument [T] is the date type of the calendar:
///
///  * Gregorian (the default): `SDGADatePickerFormField<DateTime>`.
///  * Hijri: pass a [HijriCalendarDelegate], or use
///    [SDGADatePickerFormField.hijri]. Every date and callback is then typed
///    [HijriDateTime], so a plain [DateTime] for [firstDate] is a compile
///    error instead of a runtime `TypeError`, and no casts are needed.
///
/// ```dart
/// Form(
///   key: formKey,
///   child: SDGADatePickerFormField(
///     firstDate: HijriDateTime.fromHijri(1440),
///     lastDate: HijriDateTime.fromHijri(1450, 12, 29),
///     calendarDelegate: const HijriCalendarDelegate(locale: 'ar'),
///     decoration: const SDGAInputDecoration(labelText: 'تاريخ الميلاد'),
///     validator: (HijriDateTime? date) =>
///         date == null ? 'الرجاء اختيار التاريخ' : null,
///     onSaved: (HijriDateTime? date) => birthDate = date,
///   ),
/// )
/// ```
///
/// ## Following a value held by a parent
///
/// When the date lives in a parent, such as a cubit or a bloc, pass it as
/// [value] instead of [initialDate]. The field follows [value] when it
/// changes: whenever a rebuild passes a [value] that is not `==` to the
/// previous build's [value] (including a change to or from null), the field
/// shows the new date. That update does not call [onChanged] and does not
/// count as a user interaction for [AutovalidateMode.onUserInteraction].
/// A date the user picks still calls [onChanged]; if the parent does not pass
/// it back as [value], the field keeps showing the picked date until [value]
/// changes again. [FormFieldState.reset] returns to the current [value].
///
/// ```dart
/// BlocBuilder<VisaCubit, VisaState>(
///   builder: (context, state) => SDGADatePickerFormField(
///     value: state.arrivalDate,
///     firstDate: DateTime(2020),
///     lastDate: DateTime(2030),
///     onChanged: context.read<VisaCubit>().arrivalDateChanged,
///     validator: (DateTime? date) =>
///         date == null ? 'Choose the arrival date' : null,
///   ),
/// )
/// ```
///
/// ## Dates outside firstDate and lastDate
///
/// [firstDate], [lastDate] and [selectableDayPredicate] only limit what the
/// user can pick. The field's value (from [initialDate], [value] or
/// [FormFieldState.didChange]) can be any date, such as an old record's date,
/// and is shown and validated as is. When the picker opens on a value it
/// would not accept, it opens on the closest date it accepts instead.
///
/// Set [validateRange] to make such a value fail validation with
/// [errorInvalidText], by default a localized "Choose a date between … and
/// …." with the dates formatted like the field text. The check runs before
/// [validator], which is only called when the value passes it:
///
/// ```dart
/// SDGADatePickerFormField(
///   value: record.visitDate,
///   firstDate: DateTime(2020),
///   lastDate: DateTime(2026, 12, 31),
///   validateRange: SDGADateRangeCheck.both,
///   validator: (DateTime? date) => date == null ? 'Choose a date' : null,
/// )
/// ```
///
/// When only one end matters, check only that end. For a birth date that
/// must not be after today, where [firstDate] is only the earliest date the
/// calendar supports, [SDGADateRangeCheck.last] fails a future date with
/// "Choose a date on or before …." and lets any earlier date through:
///
/// ```dart
/// SDGADatePickerFormField.hijri(
///   value: deceased.birthDate,
///   firstDate: HijriDateTime.fromHijri(1343),
///   lastDate: HijriDateTime.now(),
///   validateRange: SDGADateRangeCheck.last,
/// )
/// ```
///
/// ## Read-only
///
/// A [readOnly] field shows its value like a read-only text field: it keeps
/// the enabled look, can be focused and read by screen readers, and still
/// validates and saves with the [Form], but it does not open the picker.
///
/// Use [SDGAInputDatePickerFormField] instead when the user should type the
/// date.
///
/// See also:
///
///  * [showSDGADatePicker], the dialog this field opens.
///  * [SDGAInputDatePickerFormField], a text field to type a date.
///  * [HijriCalendarDelegate], for the Hijri calendar.
class SDGADatePickerFormField<T extends DateTime> extends FormField<T> {
  /// Creates a date field that opens a date picker when tapped.
  ///
  /// [calendarDelegate] defaults to [SDGAGregorianCalendarDelegate], which
  /// only works with plain [DateTime] values and writes Western digits
  /// whatever the locale (pass
  /// `SDGAGregorianCalendarDelegate(useArabicNumerals: true)` for Eastern
  /// Arabic digits). For Hijri dates, pass a
  /// [HijriCalendarDelegate] (or use [SDGADatePickerFormField.hijri]).
  ///
  /// The dates are reduced to their day with [CalendarDelegate.dateOnly].
  /// [initialDate] and [value] may be outside [firstDate] and [lastDate];
  /// only one of them can be given. Set [validateRange] to make such a value
  /// fail validation.
  SDGADatePickerFormField({
    Key? key,
    T? initialDate,
    T? value,
    required T firstDate,
    required T lastDate,
    T? currentDate,
    CalendarDelegate<T>? calendarDelegate,
    ValueChanged<T>? onChanged,
    FormFieldSetter<T>? onSaved,
    FormFieldValidator<T>? validator,
    FormFieldErrorBuilder? errorBuilder,
    String? forceErrorText,
    AutovalidateMode? autovalidateMode,
    bool? enabled,
    bool Function(T day)? selectableDayPredicate,
    SDGAInputDecoration decoration = const SDGAInputDecoration(),
    String Function(T date)? formatDate,
    DatePickerEntryMode initialEntryMode = DatePickerEntryMode.calendar,
    DatePickerMode initialDatePickerMode = DatePickerMode.day,
    String? cancelText,
    String? confirmText,
    SDGACalendarDatePickerDayBuilder? dayBuilder,
    SDGACalendarDatePickerWeekdayBuilder? weekdayBuilder,
    FocusNode? focusNode,
    bool autofocus = false,
    bool readOnly = false,
    SDGADateRangeCheck validateRange = SDGADateRangeCheck.none,
    String? errorInvalidText,
  }) : this._(
         key: key,
         initialDate: initialDate,
         value: value,
         firstDate: firstDate,
         lastDate: lastDate,
         currentDate: currentDate,
         calendarDelegate: calendarDelegate,
         onChanged: onChanged,
         onSaved: onSaved,
         validator: validator,
         errorBuilder: errorBuilder,
         forceErrorText: forceErrorText,
         autovalidateMode: autovalidateMode,
         enabled: enabled,
         selectableDayPredicate: selectableDayPredicate,
         decoration: decoration,
         formatDate: formatDate,
         initialEntryMode: initialEntryMode,
         initialDatePickerMode: initialDatePickerMode,
         cancelText: cancelText,
         confirmText: confirmText,
         dayBuilder: dayBuilder,
         weekdayBuilder: weekdayBuilder,
         focusNode: focusNode,
         autofocus: autofocus,
         readOnly: readOnly,
         validateRange: validateRange,
         errorInvalidText: errorInvalidText,
         rangeCheck: validateRange == SDGADateRangeCheck.none
             ? null
             : _RangeCheck<T>(),
       );

  // The main constructor's body. It takes the [_RangeCheck] as a parameter
  // so that the validator given to FormField and the field share it.
  SDGADatePickerFormField._({
    super.key,
    T? initialDate,
    T? value,
    required T firstDate,
    required T lastDate,
    T? currentDate,
    CalendarDelegate<T>? calendarDelegate,
    this.onChanged,
    super.onSaved,
    FormFieldValidator<T>? validator,
    super.errorBuilder,
    super.forceErrorText,
    AutovalidateMode? autovalidateMode,
    bool? enabled,
    this.selectableDayPredicate,
    required this.decoration,
    this.formatDate,
    required this.initialEntryMode,
    required this.initialDatePickerMode,
    this.cancelText,
    this.confirmText,
    this.dayBuilder,
    this.weekdayBuilder,
    this.focusNode,
    required this.autofocus,
    required this.readOnly,
    required this.validateRange,
    this.errorInvalidText,
    required _RangeCheck<T>? rangeCheck,
  }) : assert(
         initialDate == null || value == null,
         'Pass either initialDate or value, not both.',
       ),
       assert(
         calendarDelegate != null || T == DateTime,
         'SDGADatePickerFormField<$T> needs a calendarDelegate for $T dates, '
         'for example HijriCalendarDelegate() for HijriDateTime.',
       ),
       assert(
         errorBuilder == null || decoration.errorText == null,
         'Declaring both errorBuilder and decoration.errorText is not supported.',
       ),
       _rangeCheck = rangeCheck,
       calendarDelegate = calendarDelegate ?? _gregorian<T>(),
       firstDate = (calendarDelegate ?? _gregorian<T>()).dateOnly(firstDate),
       lastDate = (calendarDelegate ?? _gregorian<T>()).dateOnly(lastDate),
       currentDate = currentDate == null
           ? null
           : (calendarDelegate ?? _gregorian<T>()).dateOnly(currentDate),
       value = value == null
           ? null
           : (calendarDelegate ?? _gregorian<T>()).dateOnly(value),
       super(
         validator: rangeCheck == null
             ? validator
             : (T? date) => rangeCheck.validate(date) ?? validator?.call(date),
         initialValue: (value ?? initialDate) == null
             ? null
             : (calendarDelegate ?? _gregorian<T>()).dateOnly(
                 (value ?? initialDate)!,
               ),
         enabled: enabled ?? decoration.enabled,
         autovalidateMode: autovalidateMode ?? AutovalidateMode.disabled,
         builder: _build<T>,
       ) {
    assert(
      !this.lastDate.isBefore(this.firstDate),
      'lastDate ${this.lastDate} must be on or after firstDate ${this.firstDate}.',
    );
  }

  /// Creates a Hijri date field whose dates and callbacks are all
  /// [HijriDateTime].
  ///
  /// The picker and the field text use Hijri month names in [locale] (`'ar'`
  /// or `'en'`). When [locale] is null, the app's language is used, so an
  /// Arabic app shows Arabic month names. [useArabicNumerals] writes the
  /// digits as Eastern Arabic numerals (٠-٩).
  ///
  /// [firstDate] and [lastDate] are exact (Umm al-Qura) from 1343 to 1500 AH;
  /// dates outside that range use the arithmetic Islamic calendar and can be
  /// a day or two off the official dates.
  ///
  /// The other arguments are the same as the main constructor's.
  factory SDGADatePickerFormField.hijri({
    Key? key,
    HijriDateTime? initialDate,
    HijriDateTime? value,
    required HijriDateTime firstDate,
    required HijriDateTime lastDate,
    HijriDateTime? currentDate,
    ValueChanged<HijriDateTime>? onChanged,
    FormFieldSetter<HijriDateTime>? onSaved,
    FormFieldValidator<HijriDateTime>? validator,
    FormFieldErrorBuilder? errorBuilder,
    String? forceErrorText,
    AutovalidateMode? autovalidateMode,
    bool? enabled,
    bool Function(HijriDateTime day)? selectableDayPredicate,
    SDGAInputDecoration decoration = const SDGAInputDecoration(),
    String Function(HijriDateTime date)? formatDate,
    DatePickerEntryMode initialEntryMode = DatePickerEntryMode.calendar,
    DatePickerMode initialDatePickerMode = DatePickerMode.day,
    String? cancelText,
    String? confirmText,
    SDGACalendarDatePickerDayBuilder? dayBuilder,
    SDGACalendarDatePickerWeekdayBuilder? weekdayBuilder,
    FocusNode? focusNode,
    bool autofocus = false,
    bool readOnly = false,
    SDGADateRangeCheck validateRange = SDGADateRangeCheck.none,
    String? errorInvalidText,
    String? locale,
    bool useArabicNumerals = false,
  }) {
    // A SDGADatePickerFormField<HijriDateTime> is a
    // SDGADatePickerFormField<DateTime>, which is what T is inferred as when
    // this factory is called without a type argument.
    return SDGADatePickerFormField<HijriDateTime>(
      key: key,
      initialDate: initialDate,
      value: value,
      firstDate: firstDate,
      lastDate: lastDate,
      currentDate: currentDate,
      calendarDelegate: locale == null
          ? _AppLocaleHijriCalendarDelegate(
              useArabicNumerals: useArabicNumerals,
            )
          : HijriCalendarDelegate(
              locale: locale,
              useArabicNumerals: useArabicNumerals,
            ),
      onChanged: onChanged,
      onSaved: onSaved,
      validator: validator,
      errorBuilder: errorBuilder,
      forceErrorText: forceErrorText,
      autovalidateMode: autovalidateMode,
      enabled: enabled,
      selectableDayPredicate: selectableDayPredicate,
      decoration: decoration,
      formatDate: formatDate,
      initialEntryMode: initialEntryMode,
      initialDatePickerMode: initialDatePickerMode,
      cancelText: cancelText,
      confirmText: confirmText,
      dayBuilder: dayBuilder,
      weekdayBuilder: weekdayBuilder,
      focusNode: focusNode,
      autofocus: autofocus,
      readOnly: readOnly,
      validateRange: validateRange,
      errorInvalidText: errorInvalidText,
    ) as SDGADatePickerFormField<T>;
  }

  static CalendarDelegate<T> _gregorian<T extends DateTime>() =>
      const SDGAGregorianCalendarDelegate() as CalendarDelegate<T>;

  static Widget _build<T extends DateTime>(FormFieldState<T> field) {
    return (field as _SDGADatePickerFormFieldState<T>)._buildField();
  }

  /// The date held by a parent, such as a cubit, that the field follows.
  ///
  /// When non-null at creation, it is the field's initial value (do not also
  /// pass `initialDate`). After that, the field follows [value] when it
  /// changes: a rebuild whose [value] is not `==` to the previous build's
  /// [value] (null included) sets the field's value to it, without calling
  /// [onChanged] and without counting as a user interaction. A rebuild with
  /// the same [value] leaves the field alone, so a date the user picked stays
  /// shown until the parent passes a different [value].
  /// [FormFieldState.reset] returns to the current [value].
  ///
  /// Reduced to its day with [CalendarDelegate.dateOnly], so passing
  /// `DateTime.now()` on every build does not count as a change within a day.
  /// It may be outside [firstDate] and [lastDate].
  final T? value;

  /// The earliest date the user can pick.
  ///
  /// The field's value can be earlier; see [SDGADatePickerFormField].
  ///
  /// Hijri dates before 1 Muharram 1343 or after 1500 AH (outside 1924–2077)
  /// use the arithmetic Islamic calendar, which can be a day or two off the
  /// official Umm al-Qura dates; a Hijri `firstDate` such as
  /// `HijriDateTime.fromHijri(1300)` for a birth date works, but its early
  /// dates are approximate.
  final T firstDate;

  /// The latest date the user can pick.
  ///
  /// The field's value can be later; see [SDGADatePickerFormField]. Hijri
  /// dates after 1500 AH use the arithmetic calendar; see [firstDate].
  final T lastDate;

  /// The date highlighted as today in the picker.
  ///
  /// Defaults to [CalendarDelegate.now] of [calendarDelegate].
  final T? currentDate;

  /// The calendar of the field and of the picker it opens.
  ///
  /// Also formats the field text (see [formatDate]).
  final CalendarDelegate<T> calendarDelegate;

  /// Called when the user picks a date.
  ///
  /// Not called when the user cancels the picker.
  final ValueChanged<T>? onChanged;

  /// Decides which days can be picked. Other days are shown disabled.
  final bool Function(T day)? selectableDayPredicate;

  /// The decoration of the field: its label, hint, helper text and so on.
  ///
  /// When [SDGAInputDecoration.hintText] is null, the hint is
  /// [MaterialLocalizations.datePickerHelpText] ("Select date"). When
  /// [SDGAInputDecoration.suffixIcon] is null, it is a calendar icon.
  final SDGAInputDecoration decoration;

  /// Formats the value for the field text.
  ///
  /// Defaults to [CalendarDelegate.formatCompactDate] of [calendarDelegate]:
  /// zero-padded `dd/MM/yyyy` for Gregorian in every locale (e.g.
  /// `15/01/2025`, with Western digits unless the
  /// [SDGAGregorianCalendarDelegate] has `useArabicNumerals`) and
  /// `dd/mm/yyyy` for Hijri (e.g. `15/07/1446`). For the locale's own
  /// numeric date, pass `(d) => MaterialLocalizations.of(context)
  /// .formatCompactDate(d)`. For a date with the month
  /// name, pass for example
  /// `(d) => const HijriCalendarDelegate(locale: 'ar').formatShortDate(d, l10n)`.
  final String Function(T date)? formatDate;

  /// The entry mode the picker opens in. See [showSDGADatePicker].
  final DatePickerEntryMode initialEntryMode;

  /// Whether the picker opens on the day grid or the year grid. See
  /// [showSDGADatePicker].
  final DatePickerMode initialDatePickerMode;

  /// The label of the picker's cancel button.
  final String? cancelText;

  /// The label of the picker's confirm button.
  final String? confirmText;

  /// Builds the content of each day in the picker's calendar, as
  /// [SDGACalendarDatePicker.dayBuilder]. The day is a [HijriDateTime] in a
  /// Hijri field.
  final SDGACalendarDatePickerDayBuilder? dayBuilder;

  /// Builds the weekday headers of the picker's calendar, as
  /// [SDGACalendarDatePicker.weekdayBuilder].
  final SDGACalendarDatePickerWeekdayBuilder? weekdayBuilder;

  /// {@macro flutter.widgets.Focus.focusNode}
  final FocusNode? focusNode;

  /// {@macro flutter.widgets.Focus.autofocus}
  final bool autofocus;

  /// Whether the date can only be read, not changed.
  ///
  /// A read-only field keeps the look of an enabled field, like a read-only
  /// [SDGATextField] or [SDGADropdownInput]. Tapping it only focuses it; it
  /// never opens the picker. It can still be focused with the keyboard, is
  /// read by screen readers as a read-only field (not a button), and is still
  /// validated and saved by the enclosing [Form].
  ///
  /// Defaults to false.
  final bool readOnly;

  /// Which ends of the range a value must respect to pass validation.
  ///
  /// With [SDGADateRangeCheck.both], a non-null value earlier than
  /// [firstDate] or later than [lastDate] fails validation with
  /// [errorInvalidText], and [validator] is not called for it.
  /// [SDGADateRangeCheck.first] only fails values earlier than [firstDate],
  /// and [SDGADateRangeCheck.last] only values later than [lastDate]: use it
  /// when [firstDate] is just the earliest date the calendar supports, such
  /// as a birth date that must not be in the future.
  ///
  /// Whenever it is not [SDGADateRangeCheck.none], a value rejected by
  /// [selectableDayPredicate] fails too. A value that passes, and a null
  /// value, go on to [validator] as usual: make the date required there.
  ///
  /// Defaults to [SDGADateRangeCheck.none]: the value is validated by
  /// [validator] only, so a date outside [firstDate] and [lastDate] (an old
  /// record, for example) is valid unless [validator] says otherwise.
  final SDGADateRangeCheck validateRange;

  /// The error text shown when the value fails the [validateRange] check:
  /// outside a checked end of [firstDate]–[lastDate], or rejected by
  /// [selectableDayPredicate]. The same name as
  /// [InputDatePickerFormField.errorInvalidText].
  ///
  /// Defaults to a localized text with the dates formatted like the field
  /// text (see [formatDate]): [SDGALocalizations.dateOutOfRangeErrorText]
  /// for [SDGADateRangeCheck.both], for example "Choose a date between
  /// 01/01/2020 and 31/12/2026.", [SDGALocalizations.dateBeforeFirstErrorText]
  /// for [SDGADateRangeCheck.first] ("Choose a date on or after 01/01/2020."),
  /// [SDGALocalizations.dateAfterLastErrorText] for
  /// [SDGADateRangeCheck.last] ("Choose a date on or before 31/12/2026."),
  /// or [SDGALocalizations.dateNotSelectableErrorText] for a date that
  /// passes the range check but that [selectableDayPredicate] rejects.
  final String? errorInvalidText;

  /// Connects the validator given to [FormField] to the field's state, which
  /// has the context the default error text needs. Null when [validateRange]
  /// is [SDGADateRangeCheck.none].
  final _RangeCheck<T>? _rangeCheck;

  @override
  FormFieldState<T> createState() => _SDGADatePickerFormFieldState<T>();
}

/// Which ends of [SDGADatePickerFormField.firstDate] and
/// [SDGADatePickerFormField.lastDate] a [SDGADatePickerFormField] value must
/// respect to pass validation. See [SDGADatePickerFormField.validateRange].
///
/// Any value other than [none] also fails a date that the field's
/// `selectableDayPredicate` rejects: the predicate is not an end of the
/// range, so it is checked whichever end is.
enum SDGADateRangeCheck {
  /// No check: the value is validated by the field's `validator` only.
  none,

  /// Only dates before `firstDate` fail, with "Choose a date on or after …."
  /// ([SDGALocalizations.dateBeforeFirstErrorText]). Dates after `lastDate`
  /// pass.
  first,

  /// Only dates after `lastDate` fail, with "Choose a date on or before …."
  /// ([SDGALocalizations.dateAfterLastErrorText]). Dates before `firstDate`
  /// pass, for example a birth date before the earliest date the Hijri
  /// calendar supports.
  last,

  /// Dates before `firstDate` or after `lastDate` fail, with "Choose a date
  /// between … and …." ([SDGALocalizations.dateOutOfRangeErrorText]).
  both,
}

/// The [SDGADatePickerFormField.validateRange] check, run by the field's
/// validator before the app's one.
class _RangeCheck<T extends DateTime> {
  // Every mounted field built from the same widget: one widget instance can
  // be placed twice, and either may be removed first. They share the
  // widget's settings, so any of them gives the same message.
  final List<_SDGADatePickerFormFieldState<T>> _states =
      <_SDGADatePickerFormFieldState<T>>[];

  void attach(_SDGADatePickerFormFieldState<T> state) {
    _states
      ..remove(state)
      ..add(state);
  }

  void detach(_SDGADatePickerFormFieldState<T> state) => _states.remove(state);

  String? validate(T? date) =>
      _states.isEmpty ? null : _states.last._rangeError(date);
}

/// The [HijriCalendarDelegate] of [SDGADatePickerFormField.hijri] when it has
/// no `locale`: the field replaces it with one in the app's language.
class _AppLocaleHijriCalendarDelegate extends HijriCalendarDelegate {
  const _AppLocaleHijriCalendarDelegate({super.useArabicNumerals});
}

class _SDGADatePickerFormFieldState<T extends DateTime>
    extends FormFieldState<T> {
  final WidgetStatesController _statesController = WidgetStatesController();
  FocusNode? _internalFocusNode;
  bool _isHovering = false;
  bool _isPicking = false;
  HijriCalendarDelegate? _localizedHijriDelegate;

  /// Whether the field has been given a [SDGADatePickerFormField.value], so
  /// that [reset] returns to it.
  bool _followsValue = false;

  SDGADatePickerFormField<T> get _field =>
      super.widget as SDGADatePickerFormField<T>;

  FocusNode get _focusNode =>
      _field.focusNode ?? (_internalFocusNode ??= FocusNode());

  /// The field's calendar, in the app's language for a
  /// [SDGADatePickerFormField.hijri] field without a `locale`.
  CalendarDelegate<T> get _calendarDelegate {
    final CalendarDelegate<T> delegate = SDGAGregorianCalendarDelegate.resolve(
      _field.calendarDelegate,
    );
    if (delegate is! _AppLocaleHijriCalendarDelegate) return delegate;
    final String locale =
        Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
    final HijriCalendarDelegate? cached = _localizedHijriDelegate;
    final bool useArabicNumerals =
        (delegate as HijriCalendarDelegate).useArabicNumerals;
    if (cached != null &&
        cached.locale == locale &&
        cached.useArabicNumerals == useArabicNumerals) {
      return cached as CalendarDelegate<T>;
    }
    return (_localizedHijriDelegate = HijriCalendarDelegate(
          locale: locale,
          useArabicNumerals: useArabicNumerals,
        ))
        as CalendarDelegate<T>;
  }

  @override
  void initState() {
    _field._rangeCheck?.attach(this);
    super.initState();
    _followsValue = _field.value != null;
    _focusNode.addListener(_handleFocusChanged);
  }

  @override
  void didUpdateWidget(SDGADatePickerFormField<T> oldWidget) {
    if (!identical(oldWidget._rangeCheck, _field._rangeCheck)) {
      oldWidget._rangeCheck?.detach(this);
    }
    _field._rangeCheck?.attach(this);
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != _field.focusNode) {
      (oldWidget.focusNode ?? _internalFocusNode)?.removeListener(
        _handleFocusChanged,
      );
      _focusNode.addListener(_handleFocusChanged);
    }
    if (_field.value != oldWidget.value) {
      // The parent changed the date: take it like FormFieldState.setValue,
      // without onChanged and without counting a user interaction. The build
      // that follows didUpdateWidget shows it.
      _followsValue = true;
      setValue(_field.value);
    }
    if (_field.readOnly && _isHovering) _isHovering = false;
  }

  @override
  void reset() {
    super.reset();
    // FormFieldState.reset puts back initialValue, which is the value of the
    // widget the field was created with or rebuilt with; set the current one
    // explicitly so a parent-held value always wins.
    if (_followsValue) setValue(_field.value);
  }

  @override
  void dispose() {
    _field._rangeCheck?.detach(this);
    _focusNode.removeListener(_handleFocusChanged);
    _internalFocusNode?.dispose();
    _statesController.dispose();
    super.dispose();
  }

  void _handleFocusChanged() => setState(() {});

  /// Formats [date] like the field text.
  String _format(T date) =>
      _field.formatDate?.call(date) ??
      _calendarDelegate.formatCompactDate(
        date,
        MaterialLocalizations.of(context),
      );

  /// The [SDGADatePickerFormField.validateRange] error of [date]: null when
  /// [date] is null or a date the user could pick.
  String? _rangeError(T? date) {
    if (date == null) return null;
    final SDGADatePickerFormField<T> field = _field;
    final SDGADateRangeCheck check = field.validateRange;
    if (check == SDGADateRangeCheck.none) return null;
    final T day = _calendarDelegate.dateOnly(date);
    final bool tooEarly =
        check != SDGADateRangeCheck.last && day.isBefore(field.firstDate);
    final bool tooLate =
        check != SDGADateRangeCheck.first && day.isAfter(field.lastDate);
    final bool inRange = !tooEarly && !tooLate;
    final bool Function(T day)? predicate = field.selectableDayPredicate;
    if (inRange && (predicate == null || predicate(day))) return null;
    if (field.errorInvalidText != null) return field.errorInvalidText;
    final SDGALocalizations localizations = SDGALocalizations.of(context);
    if (inRange) return localizations.dateNotSelectableErrorText;
    return switch (check) {
      SDGADateRangeCheck.first => localizations.dateBeforeFirstErrorText(
        _format(field.firstDate),
      ),
      SDGADateRangeCheck.last => localizations.dateAfterLastErrorText(
        _format(field.lastDate),
      ),
      _ => localizations.dateOutOfRangeErrorText(
        _format(field.firstDate),
        _format(field.lastDate),
      ),
    };
  }

  void _handleHover(bool hovering) {
    if (hovering != _isHovering) setState(() => _isHovering = hovering);
  }

  /// The date the picker opens on: the value when the picker accepts it,
  /// otherwise the closest date it accepts (or null if it accepts none).
  ///
  /// Like Material's showDatePicker, [showSDGADatePicker] needs its
  /// initialDate within firstDate and lastDate and accepted by
  /// selectableDayPredicate, while the field's value can be any date.
  T? _pickerInitialDate() {
    final T? value = this.value;
    if (value == null) return null;
    final SDGADatePickerFormField<T> field = _field;
    final CalendarDelegate<T> delegate = _calendarDelegate;
    T date = delegate.dateOnly(value);
    if (date.isBefore(field.firstDate)) {
      date = field.firstDate;
    } else if (date.isAfter(field.lastDate)) {
      date = field.lastDate;
    }
    final bool Function(T day)? predicate = field.selectableDayPredicate;
    if (predicate == null || predicate(date)) return date;
    // Search outward, one day at a time, for the closest selectable day.
    for (int i = 1; ; i++) {
      final T after = delegate.addDaysToDate(date, i);
      final T before = delegate.addDaysToDate(date, -i);
      final bool afterInRange = !after.isAfter(field.lastDate);
      final bool beforeInRange = !before.isBefore(field.firstDate);
      if (!afterInRange && !beforeInRange) return null;
      if (afterInRange && predicate(after)) return after;
      if (beforeInRange && predicate(before)) return before;
    }
  }

  Future<void> _pickDate() async {
    if (_isPicking || _field.readOnly) return;
    _isPicking = true;
    final SDGADatePickerFormField<T> field = _field;
    final bool Function(T day)? predicate = field.selectableDayPredicate;
    final DateTime? picked;
    try {
      picked = await showSDGADatePicker(
        context: context,
        initialDate: _pickerInitialDate(),
        firstDate: field.firstDate,
        lastDate: field.lastDate,
        currentDate: field.currentDate,
        selectableDayPredicate: predicate == null
            ? null
            : (DateTime day) => predicate(day as T),
        initialEntryMode: field.initialEntryMode,
        initialDatePickerMode: field.initialDatePickerMode,
        cancelText: field.cancelText,
        confirmText: field.confirmText,
        dayBuilder: field.dayBuilder,
        weekdayBuilder: field.weekdayBuilder,
        calendarDelegate: _calendarDelegate,
      );
    } finally {
      _isPicking = false;
    }
    if (picked == null || !mounted) return;
    final T date = picked as T;
    didChange(date);
    field.onChanged?.call(date);
  }

  Widget _buildField() {
    final SDGADatePickerFormField<T> field = _field;
    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final T? date = value;
    final String? text = date == null ? null : _format(date);

    SDGAInputDecoration decoration = field.decoration;
    final String? errorText = this.errorText;
    // A custom error widget on the decoration already puts the field in its
    // error state and cannot be combined with errorText, so it wins.
    if (errorText != null && decoration.error == null) {
      decoration = field.errorBuilder != null
          ? decoration.copyWith(error: field.errorBuilder!(context, errorText))
          : decoration.copyWith(errorText: errorText);
    }
    decoration = decoration.copyWith(
      enabled: field.enabled,
      hintText: decoration.hintText ?? localizations.datePickerHelpText,
      suffixIcon:
          decoration.suffixIcon ??
          // Taps on the icon and the text reach the SDGAAction behind them.
          const IgnorePointer(child: Icon(SDGAIconsStroke.calendar01)),
    );

    final bool hasError =
        decoration.errorText != null || decoration.error != null;
    _statesController.update(WidgetState.disabled, !field.enabled);
    _statesController.update(WidgetState.hovered, _isHovering);
    _statesController.update(WidgetState.focused, _focusNode.hasFocus);
    _statesController.update(WidgetState.error, hasError);

    final bool readOnly = field.readOnly;
    final bool interactive = field.enabled && !readOnly;
    final Widget container = readOnly
        // Like a read-only text field: focusable (with the keyboard, a
        // screen reader or a tap), but nothing to press or open.
        ? Focus(
            focusNode: _focusNode,
            autofocus: field.autofocus,
            canRequestFocus: field.enabled,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: field.enabled ? _focusNode.requestFocus : null,
            ),
          )
        : MouseRegion(
            cursor: interactive
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            opaque: false,
            onEnter: (_) => _handleHover(true),
            onExit: (_) => _handleHover(false),
            child: SDGAAction(
              focusNode: _focusNode,
              autofocus: field.autofocus,
              onTap: interactive ? _pickDate : null,
              backgroundColor: WidgetStateProperty.resolveWith(
                (states) => SDGAUtils.resolveWidgetState<Color?>(
                  states,
                  fallback: null,
                  pressed: colors.forms.fieldBackgroundPressed,
                ),
              ),
              borderRadius: const BorderRadius.all(
                Radius.circular(SDGANumbers.radiusSmall),
              ),
            ),
          );

    return MergeSemantics(
      // The decorator leaves its container (the SDGAAction) out of the
      // semantics tree, so the tap and focus are described here.
      child: Semantics(
        button: !readOnly,
        readOnly: readOnly,
        enabled: field.enabled,
        focusable: field.enabled,
        focused: _focusNode.hasFocus,
        onTap: interactive ? _pickDate : null,
        onFocus: readOnly && field.enabled ? _focusNode.requestFocus : null,
        child: IgnorePointer(
          ignoring: !field.enabled,
          child: SDGAInputDecorator(
            decoration: decoration,
            isEmpty: text == null,
            isFocused: _focusNode.hasFocus,
            isHovering: _isHovering,
            statesController: _statesController,
            container: container,
            child: text == null
                ? null
                : IgnorePointer(
                    child: Text(
                      text,
                      style: decoration.size.textStyle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
