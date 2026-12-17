// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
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
  /// [calendarDelegate] defaults to [GregorianCalendarDelegate], which only
  /// works with plain [DateTime] values. For Hijri dates, pass a
  /// [HijriCalendarDelegate] (or use [SDGADatePickerFormField.hijri]).
  ///
  /// The dates are reduced to their day with [CalendarDelegate.dateOnly].
  /// [initialDate] and [value] may be outside [firstDate] and [lastDate];
  /// only one of them can be given.
  SDGADatePickerFormField({
    super.key,
    T? initialDate,
    T? value,
    required T firstDate,
    required T lastDate,
    T? currentDate,
    CalendarDelegate<T>? calendarDelegate,
    this.onChanged,
    super.onSaved,
    super.validator,
    super.errorBuilder,
    super.forceErrorText,
    AutovalidateMode? autovalidateMode,
    bool? enabled,
    this.selectableDayPredicate,
    this.decoration = const SDGAInputDecoration(),
    this.formatDate,
    this.initialEntryMode = DatePickerEntryMode.calendar,
    this.initialDatePickerMode = DatePickerMode.day,
    this.cancelText,
    this.confirmText,
    this.focusNode,
    this.autofocus = false,
    this.readOnly = false,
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
    FocusNode? focusNode,
    bool autofocus = false,
    bool readOnly = false,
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
          focusNode: focusNode,
          autofocus: autofocus,
          readOnly: readOnly,
        )
        as SDGADatePickerFormField<T>;
  }

  static CalendarDelegate<T> _gregorian<T extends DateTime>() =>
      const GregorianCalendarDelegate() as CalendarDelegate<T>;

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
  final T firstDate;

  /// The latest date the user can pick.
  ///
  /// The field's value can be later; see [SDGADatePickerFormField].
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
  /// the locale's numeric date for Gregorian (e.g. `01/15/2025` in en_US) and
  /// `dd/mm/yyyy` for Hijri (e.g. `15/07/1446`). For a date with the month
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

  @override
  FormFieldState<T> createState() => _SDGADatePickerFormFieldState<T>();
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
    final CalendarDelegate<T> delegate = _field.calendarDelegate;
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
    super.initState();
    _followsValue = _field.value != null;
    _focusNode.addListener(_handleFocusChanged);
  }

  @override
  void didUpdateWidget(SDGADatePickerFormField<T> oldWidget) {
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
    _focusNode.removeListener(_handleFocusChanged);
    _internalFocusNode?.dispose();
    _statesController.dispose();
    super.dispose();
  }

  void _handleFocusChanged() => setState(() {});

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
    final String? text = date == null
        ? null
        : field.formatDate?.call(date) ??
              _calendarDelegate.formatCompactDate(date, localizations);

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
