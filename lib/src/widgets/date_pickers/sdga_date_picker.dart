// Derived from material_ui 1.14.0: `DatePickerDialog` and `_DatePickerHeader`
// (lib/src/date_picker.dart).

import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart' show awaitNotRequired;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/src/src.dart';
import 'package:sdga_design_system/src/widgets/date_pickers/calendar_day_format.dart';
import 'package:sdga_icons/sdga_icons.dart';

part 'sdga_date_range_picker.dart';

// The M3 sizes are coming from the tokens, but are hand coded,
// as the current token DB does not contain landscape versions.
const Size _calendarPortraitDialogSize = Size(360.0, 500.0);
const Size _calendarLandscapeDialogSize = Size(528.0, 402.0);
const Size _inputPortraitDialogSize = Size(328.0, 240.0);
const Size _inputLandscapeDialogSize = Size(496, 170.0);
const Size _inputRangeLandscapeDialogSize = Size(496, 164.0);
const Duration _dialogSizeAnimationDuration = Duration(milliseconds: 200);

// 3.0 is the maximum scale factor on mobile phones. As of 07/30/24, iOS goes up
// to a max of 3.0 text scale factor, and Android goes up to 2.0. This is the
// default used for non-range date pickers. This default is changed to a lower
// value at different parts of the date pickers depending on content, and device
// orientation.
const double _kMaxTextScaleFactor = 3.0;

// The max scale factor for the date range pickers.
const double _kMaxRangeTextScaleFactor = 1.3;

// The max text scale factor for the header. This is lower than the default as
// the title text already starts at a large size.
const double _kMaxHeaderTextScaleFactor = 1.6;

// The entry button shares a line with the header text, so there is less room to
// scale up.
const double _kMaxHeaderWithEntryTextScaleFactor = 1.4;

// 14 is a common font size used to compute the effective text scale.
const double _fontSizeToScale = 14.0;

double _scalePadding(double textScaleFactor) {
  final double clampedTextScaleFactor = clampDouble(textScaleFactor, 1.0, 2.0);
  // The final padding scale factor is clamped between 1/3 and 1. For example,
  // a non-scaled padding of 24 will produce a padding between 24 and 8.
  return lerpDouble(1.0, 1.0 / 3.0, clampedTextScaleFactor - 1.0)!;
}

/// Shows a dialog containing an SDGA date picker following the SDGA design system.
///
/// The [showSDGADatePicker] function displays a Material Design date picker dialog
/// with SDGA styling, allowing users to select a single date. The picker supports
/// two entry modes: calendar (month grid) and text input, with the ability to
/// switch between them.
///
/// ## Return Value
///
/// Returns a [Future] that resolves to the selected [DateTime] when the user
/// confirms the dialog, or null if the user cancels.
///
/// ## Date Selection
///
/// When first displayed:
/// - If [initialDate] is provided, the calendar shows that month with the date selected
/// - Otherwise, the calendar shows the [currentDate]'s month
///
/// The [firstDate] and [lastDate] define the valid date range. Both parameters
/// use only the date portion; time fields are ignored. [initialDate] (if provided)
/// must fall within or equal one of these boundaries. With
/// [HijriCalendarDelegate], dates before 1343 or after 1500 AH (outside
/// 1924–2077) use the arithmetic Islamic calendar and can be a day or two off
/// the official Umm al-Qura dates, so a Hijri [firstDate] of 1300 AH for a
/// birth date works but is approximate before 1343.
///
/// ## Entry Modes
///
/// The picker can operate in two modes:
/// - **Calendar mode**: A month grid for visual date selection
/// - **Input mode**: A text field for typing the date directly
///
/// Users can switch between modes via the entry mode button (if enabled).
/// Defaults to calendar mode via [initialEntryMode].
///
/// ## Customization
///
/// Restrict selectable dates using [selectableDayPredicate]. Days where this
/// returns false appear grayed out. If provided, it must return true for [initialDate].
///
/// Override default text labels:
/// - [cancelText]: Cancel button label
/// - [confirmText]: Confirm button label
/// - [errorFormatText]: Invalid date format error
/// - [errorInvalidText]: Date outside valid range error
/// - [fieldHintText]: Text field hint
/// - [fieldLabelText]: Text field label
///
/// ## Internationalization
///
/// Use [locale] to override the ambient locale, or [textDirection] for text direction.
/// If both are provided, [textDirection] takes precedence.
///
/// ## Calendar System
///
/// By default, uses the Gregorian calendar. Use [calendarDelegate] to switch to
/// other calendar systems like the Hijri calendar via [HijriCalendarDelegate].
///
/// ## State Restoration
///
/// This function does not enable state restoration. For state restoration support,
/// use [Navigator.restorablePush] or [Navigator.restorablePushNamed] with
/// [SDGADatePickerDialog] directly.
///
/// See also:
///
///  * [showSDGADateRangePicker], for selecting a date range
///  * [SDGADatePickerDialog], for using the picker with state restoration
///  * [SDGACalendarDatePicker], the underlying calendar widget
///  * [SDGAInputDatePickerFormField], for date input in forms
///  * [HijriCalendarDelegate], for alternative calendar systems
@awaitNotRequired
Future<DateTime?> showSDGADatePicker({
  required BuildContext context,
  DateTime? initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  DateTime? currentDate,
  DatePickerEntryMode initialEntryMode = DatePickerEntryMode.calendar,
  SelectableDayPredicate? selectableDayPredicate,
  String? cancelText,
  String? confirmText,
  Locale? locale,
  bool barrierDismissible = true,
  String? barrierLabel,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
  TextDirection? textDirection,
  TransitionBuilder? builder,
  DatePickerMode initialDatePickerMode = DatePickerMode.day,
  String? errorFormatText,
  String? errorInvalidText,
  String? fieldHintText,
  String? fieldLabelText,
  TextInputType? keyboardType,
  Offset? anchorPoint,
  ValueChanged<DatePickerEntryMode>? onDatePickerModeChange,
  Icon? switchToInputEntryModeIcon,
  Icon? switchToCalendarEntryModeIcon,
  SDGACalendarDatePickerDayBuilder? dayBuilder,
  SDGACalendarDatePickerWeekdayBuilder? weekdayBuilder,
  CalendarDelegate<DateTime> calendarDelegate =
      const SDGAGregorianCalendarDelegate(),
}) async {
  initialDate = initialDate == null
      ? null
      : calendarDelegate.dateOnly(initialDate);
  firstDate = calendarDelegate.dateOnly(firstDate);
  lastDate = calendarDelegate.dateOnly(lastDate);
  assert(
    !lastDate.isBefore(firstDate),
    'lastDate $lastDate must be on or after firstDate $firstDate.',
  );
  assert(
    initialDate == null || !initialDate.isBefore(firstDate),
    'initialDate $initialDate must be on or after firstDate $firstDate.',
  );
  assert(
    initialDate == null || !initialDate.isAfter(lastDate),
    'initialDate $initialDate must be on or before lastDate $lastDate.',
  );
  assert(
    selectableDayPredicate == null ||
        initialDate == null ||
        selectableDayPredicate(initialDate),
    'Provided initialDate $initialDate must satisfy provided selectableDayPredicate.',
  );
  assert(debugCheckHasMaterialLocalizations(context));

  Widget dialog = SDGADatePickerDialog(
    initialDate: initialDate,
    firstDate: firstDate,
    lastDate: lastDate,
    currentDate: currentDate,
    initialEntryMode: initialEntryMode,
    selectableDayPredicate: selectableDayPredicate,
    cancelText: cancelText,
    confirmText: confirmText,
    initialCalendarMode: initialDatePickerMode,
    errorFormatText: errorFormatText,
    errorInvalidText: errorInvalidText,
    fieldHintText: fieldHintText,
    fieldLabelText: fieldLabelText,
    keyboardType: keyboardType,
    onDatePickerModeChange: onDatePickerModeChange,
    switchToInputEntryModeIcon: switchToInputEntryModeIcon,
    switchToCalendarEntryModeIcon: switchToCalendarEntryModeIcon,
    dayBuilder: dayBuilder,
    weekdayBuilder: weekdayBuilder,
    calendarDelegate: calendarDelegate,
  );

  if (textDirection != null) {
    dialog = Directionality(textDirection: textDirection, child: dialog);
  }

  if (locale != null) {
    dialog = Localizations.override(
      context: context,
      locale: locale,
      child: dialog,
    );
  } else {
    final DatePickerThemeData datePickerTheme = DatePickerTheme.of(context);
    if (datePickerTheme.locale != null) {
      dialog = Localizations.override(
        context: context,
        locale: datePickerTheme.locale,
        child: dialog,
      );
    }
  }

  return showSDGADialog<DateTime>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: barrierLabel,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    builder: (BuildContext context) {
      return builder == null ? dialog : builder(context, dialog);
    },
    anchorPoint: anchorPoint,
  );
}

/// An SDGA date picker dialog widget following the SDGA design system.
///
/// The [SDGADatePickerDialog] is a customized Material Design date picker dialog
/// that integrates with the SDGA design system. It is primarily used internally
/// by [showSDGADatePicker], but can also be pushed directly onto the [Navigator]
/// stack to enable state restoration.
///
/// ## Entry Modes
///
/// Supports switching between calendar and text input entry modes, allowing
/// users to select dates visually or by typing.
///
/// ## State Restoration
///
/// Use this widget with [Navigator.restorablePush] or [Navigator.restorablePushNamed]
/// to enable state restoration of the selected date.
///
/// ## Customization
///
/// Customize button labels, error messages, and text field hints. Control which
/// dates are selectable via [selectableDayPredicate], or use alternative calendar
/// systems via [calendarDelegate].
///
/// See also:
///
///  * [showSDGADatePicker], the simpler function-based API for showing a date picker
///  * [SDGACalendarDatePicker], the underlying calendar widget
///  * [SDGAInputDatePickerFormField], for date input in forms
///  * [HijriCalendarDelegate], for using the Hijri calendar system
class SDGADatePickerDialog extends StatefulWidget {
  /// Creates an SDGA date picker dialog widget.
  ///
  /// The [firstDate] and [lastDate] parameters are required and define the valid
  /// date range. The [initialDate] (if provided) must fall within these bounds.
  /// Only the date portion of these parameters is used; time fields are ignored.
  ///
  /// See the property documentation for details about each parameter.
  SDGADatePickerDialog({
    super.key,
    DateTime? initialDate,
    required DateTime firstDate,
    required DateTime lastDate,
    DateTime? currentDate,
    this.initialEntryMode = DatePickerEntryMode.calendar,
    this.selectableDayPredicate,
    this.cancelText,
    this.confirmText,
    this.initialCalendarMode = DatePickerMode.day,
    this.errorFormatText,
    this.errorInvalidText,
    this.fieldHintText,
    this.fieldLabelText,
    this.keyboardType,
    this.restorationId,
    this.onDatePickerModeChange,
    this.switchToInputEntryModeIcon,
    this.switchToCalendarEntryModeIcon,
    this.insetPadding = const EdgeInsets.symmetric(
      horizontal: 16.0,
      vertical: 24.0,
    ),
    this.dayBuilder,
    this.weekdayBuilder,
    this.calendarDelegate = const SDGAGregorianCalendarDelegate(),
  }) : initialDate = initialDate == null
           ? null
           : calendarDelegate.dateOnly(initialDate),
       firstDate = calendarDelegate.dateOnly(firstDate),
       lastDate = calendarDelegate.dateOnly(lastDate),
       currentDate = calendarDelegate.dateOnly(
         currentDate ?? calendarDelegate.now(),
       ) {
    assert(
      !this.lastDate.isBefore(this.firstDate),
      'lastDate ${this.lastDate} must be on or after firstDate ${this.firstDate}.',
    );
    assert(
      initialDate == null || !this.initialDate!.isBefore(this.firstDate),
      'initialDate ${this.initialDate} must be on or after firstDate ${this.firstDate}.',
    );
    assert(
      initialDate == null || !this.initialDate!.isAfter(this.lastDate),
      'initialDate ${this.initialDate} must be on or before lastDate ${this.lastDate}.',
    );
    assert(
      selectableDayPredicate == null ||
          initialDate == null ||
          selectableDayPredicate!(this.initialDate!),
      'Provided initialDate ${this.initialDate} must satisfy provided selectableDayPredicate',
    );
  }

  /// The initially selected date to display in the picker.
  ///
  /// If null, no date is pre-selected. A user must select a date to submit
  /// the dialog. Must fall within [firstDate] and [lastDate] if provided.
  final DateTime? initialDate;

  /// The earliest selectable date.
  ///
  /// Only the date portion is used; time fields are ignored.
  final DateTime firstDate;

  /// The latest selectable date.
  ///
  /// Only the date portion is used; time fields are ignored.
  final DateTime lastDate;

  /// The current date highlighted in the calendar.
  ///
  /// Typically represents today's date. Appears highlighted in the day grid.
  /// Defaults to the current system date if not specified.
  final DateTime currentDate;

  /// The initial entry mode for date selection.
  ///
  /// Determines whether the picker starts in calendar or text input mode.
  /// Users can switch modes if both are enabled.
  ///
  /// Defaults to [DatePickerEntryMode.calendar].
  final DatePickerEntryMode initialEntryMode;

  /// Callback to determine which dates are selectable.
  ///
  /// If provided, days where this returns false appear grayed out and cannot
  /// be selected. Must return true for [initialDate] if specified.
  final SelectableDayPredicate? selectableDayPredicate;

  /// Custom label for the cancel/dismiss button.
  ///
  /// Defaults to the localized cancel label if null.
  final String? cancelText;

  /// Custom label for the confirm/OK button.
  ///
  /// Defaults to the localized OK label if null.
  final String? confirmText;

  /// The initial calendar view (year or day grid).
  ///
  /// Defaults to [DatePickerMode.day].
  final DatePickerMode initialCalendarMode;

  /// Error message for invalid date format in text input mode.
  ///
  /// Displayed when entered text doesn't match the expected format.
  final String? errorFormatText;

  /// Error message for invalid or out-of-range dates in text input mode.
  ///
  /// Displayed when the date is outside [firstDate]/[lastDate] or fails
  /// [selectableDayPredicate].
  final String? errorInvalidText;

  /// Hint text displayed in the date input field.
  ///
  /// Defaults to the date format hint of the calendar delegate
  /// ('dd/mm/yyyy' for the SDGA Gregorian and Hijri delegates) if null.
  final String? fieldHintText;

  /// Label text for the date input field.
  ///
  /// Defaults to the localized date format label (e.g., 'Month, Day, Year') if null.
  final String? fieldLabelText;

  /// The keyboard type for the text input field.
  ///
  /// Defaults to the appropriate type for date input if null.
  final TextInputType? keyboardType;

  /// Restoration ID for state persistence.
  ///
  /// When non-null, enables saving and restoring the selected date across
  /// app sessions. Use with [Navigator.restorablePush] or
  /// [Navigator.restorablePushNamed] to enable full state restoration.
  final String? restorationId;

  /// Called when the user toggles between calendar and text input modes.
  ///
  /// Useful for saving the user's preferred entry mode for the next time
  /// the picker is displayed.
  final ValueChanged<DatePickerEntryMode>? onDatePickerModeChange;

  /// Custom icon for switching to text input mode.
  ///
  /// Defaults to an edit icon if null.
  final Icon? switchToInputEntryModeIcon;

  /// Custom icon for switching to calendar mode.
  ///
  /// Defaults to a calendar icon if null.
  final Icon? switchToCalendarEntryModeIcon;

  /// Padding around the dialog inside the viewport.
  ///
  /// Defines the minimum space between the screen edges and dialog.
  /// Defaults to 16 pixels horizontal and 24 pixels vertical padding.
  final EdgeInsets insetPadding;

  /// {@macro sdga.calendar_date_picker.dayBuilder}
  final SDGACalendarDatePickerDayBuilder? dayBuilder;

  /// {@macro sdga.calendar_date_picker.weekdayBuilder}
  final SDGACalendarDatePickerWeekdayBuilder? weekdayBuilder;

  /// The calendar system to use for date selection.
  ///
  /// Defaults to [SDGAGregorianCalendarDelegate], which writes Western
  /// digits (`0`-`9`) whatever the locale; pass
  /// `SDGAGregorianCalendarDelegate(useArabicNumerals: true)` for Eastern
  /// Arabic digits. Flutter's own `GregorianCalendarDelegate()` is replaced
  /// by the default. Use [HijriCalendarDelegate]
  /// or other implementations for alternative calendar systems.
  final CalendarDelegate<DateTime> calendarDelegate;

  @override
  State<SDGADatePickerDialog> createState() => _SDGADatePickerDialogState();
}

class _SDGADatePickerDialogState extends State<SDGADatePickerDialog>
    with RestorationMixin {
  late final _RestorableCalendarDateTimeN _selectedDate =
      _RestorableCalendarDateTimeN(widget.initialDate);
  late final _RestorableDatePickerEntryMode _entryMode =
      _RestorableDatePickerEntryMode(widget.initialEntryMode);
  final _RestorableAutovalidateMode _autovalidateMode =
      _RestorableAutovalidateMode(AutovalidateMode.disabled);

  /// [widget]'s calendar delegate, with Flutter's own
  /// [GregorianCalendarDelegate] replaced by [SDGAGregorianCalendarDelegate].
  CalendarDelegate<DateTime> get _calendarDelegate =>
      SDGAGregorianCalendarDelegate.resolve(widget.calendarDelegate);

  @override
  void dispose() {
    _selectedDate.dispose();
    _entryMode.dispose();
    _autovalidateMode.dispose();
    super.dispose();
  }

  @override
  String? get restorationId => widget.restorationId;

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(_selectedDate, 'selected_date');
    registerForRestoration(_autovalidateMode, 'autovalidateMode');
    registerForRestoration(_entryMode, 'calendar_entry_mode');
  }

  final GlobalKey _calendarPickerKey = GlobalKey();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  void _handleOk() {
    if (_entryMode.value == DatePickerEntryMode.input ||
        _entryMode.value == DatePickerEntryMode.inputOnly) {
      final FormState form = _formKey.currentState!;
      if (!form.validate()) {
        setState(() => _autovalidateMode.value = AutovalidateMode.always);
        return;
      }
      form.save();
    }
    Navigator.pop(context, _selectedDate.value);
  }

  void _handleCancel() {
    Navigator.pop(context);
  }

  void _handleOnDatePickerModeChange() {
    widget.onDatePickerModeChange?.call(_entryMode.value);
  }

  void _handleEntryModeToggle() {
    setState(() {
      switch (_entryMode.value) {
        case DatePickerEntryMode.calendar:
          _autovalidateMode.value = AutovalidateMode.disabled;
          _entryMode.value = DatePickerEntryMode.input;
          _handleOnDatePickerModeChange();
          break;
        case DatePickerEntryMode.input:
          _formKey.currentState!.save();
          _entryMode.value = DatePickerEntryMode.calendar;
          _handleOnDatePickerModeChange();
          break;
        case DatePickerEntryMode.calendarOnly:
        case DatePickerEntryMode.inputOnly:
          assert(false, 'Can not change entry mode from ${_entryMode.value}');
      }
    });
  }

  void _handleDateChanged(DateTime date) {
    setState(() => _selectedDate.value = date);
  }

  Size _dialogSize(BuildContext context) {
    bool isCalendar;
    switch (_entryMode.value) {
      case DatePickerEntryMode.calendar:
      case DatePickerEntryMode.calendarOnly:
        isCalendar = true;
        break;
      case DatePickerEntryMode.input:
      case DatePickerEntryMode.inputOnly:
        isCalendar = false;
        break;
    }

    final Orientation orientation = MediaQuery.orientationOf(context);

    if (isCalendar && orientation == Orientation.portrait) {
      return _calendarPortraitDialogSize;
    } else if (!isCalendar && orientation == Orientation.portrait) {
      return _inputPortraitDialogSize;
    } else if (isCalendar && orientation == Orientation.landscape) {
      return _calendarLandscapeDialogSize;
    } else {
      return _inputLandscapeDialogSize;
    }
  }

  static const Map<ShortcutActivator, Intent>
  _formShortcutMap = <ShortcutActivator, Intent>{
    // Pressing enter on the field will move focus to the next field or control.
    SingleActivator(LogicalKeyboardKey.enter): NextFocusIntent(),
  };

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );
    final Orientation orientation = MediaQuery.orientationOf(context);
    final bool isLandscapeOrientation = orientation == Orientation.landscape;

    // Calculate padding scale factor
    const double fontSize = _fontSizeToScale;
    final double effectiveTextScale =
        MediaQuery.textScalerOf(context).scale(fontSize) / fontSize;
    final double paddingScaleFactor = _scalePadding(effectiveTextScale);

    // Use SDGA text styles for the header title
    final Color headerForegroundColor = colors.texts.display;
    TextStyle headlineStyle = SDGATextStyles.textLargeSemiBold.copyWith(
      color: headerForegroundColor,
    );

    // Adjust for landscape input mode if needed
    if (orientation == Orientation.landscape &&
        (_entryMode.value == DatePickerEntryMode.input ||
            _entryMode.value == DatePickerEntryMode.inputOnly)) {
      headlineStyle = SDGATextStyles.textMediumSemiBold.copyWith(
        color: headerForegroundColor,
      );
    }

    final Widget actions = MediaQuery.withClampedTextScaling(
      maxScaleFactor: isLandscapeOrientation ? 1.6 : _kMaxTextScaleFactor,
      child: Padding(
        padding: EdgeInsets.only(
          top: SDGANumbers.spacingSM * paddingScaleFactor,
          bottom: SDGANumbers.spacingXL * paddingScaleFactor,
          left: SDGANumbers.spacingXL * paddingScaleFactor,
          right: SDGANumbers.spacingXL * paddingScaleFactor,
        ),
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: SDGANumbers.spacingSM,
            children: <Widget>[
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 76),
                child: SDGAButton(
                  size: SDGAWidgetSize.medium,
                  style: SDGAButtonStyle.secondaryOutline,
                  onPressed: _handleCancel,
                  child: Text(
                    widget.cancelText ?? localizations.cancelButtonLabel,
                  ),
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 76),
                child: SDGAButton(
                  size: SDGAWidgetSize.medium,
                  style: SDGAButtonStyle.primaryNeutral,
                  onPressed: _handleOk,
                  child: Text(
                    widget.confirmText ?? localizations.okButtonLabel,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    SDGACalendarDatePicker calendarDatePicker() {
      return SDGACalendarDatePicker(
        calendarDelegate: _calendarDelegate,
        key: _calendarPickerKey,
        initialDate: _selectedDate.value,
        firstDate: widget.firstDate,
        lastDate: widget.lastDate,
        currentDate: widget.currentDate,
        onDateChanged: _handleDateChanged,
        selectableDayPredicate: widget.selectableDayPredicate,
        initialCalendarMode: widget.initialCalendarMode,
        dayBuilder: widget.dayBuilder,
        weekdayBuilder: widget.weekdayBuilder,
      );
    }

    Widget inputDatePicker() {
      return Form(
        key: _formKey,
        autovalidateMode: _autovalidateMode.value,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: SDGANumbers.spacingXL * paddingScaleFactor,
          ),
          child: Shortcuts(
            shortcuts: _formShortcutMap,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Flexible(
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 2.0,
                    child: SDGAInputDatePickerFormField(
                      calendarDelegate: _calendarDelegate,
                      initialDate: _selectedDate.value,
                      firstDate: widget.firstDate,
                      lastDate: widget.lastDate,
                      onDateSubmitted: _handleDateChanged,
                      onDateSaved: _handleDateChanged,
                      selectableDayPredicate: widget.selectableDayPredicate,
                      errorFormatText: widget.errorFormatText,
                      errorInvalidText: widget.errorInvalidText,
                      fieldHintText: widget.fieldHintText,
                      fieldLabelText: widget.fieldLabelText,
                      keyboardType: widget.keyboardType,
                      autofocus: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final Widget picker;
    final Widget? entryModeButton;
    switch (_entryMode.value) {
      case DatePickerEntryMode.calendar:
        picker = calendarDatePicker();
        entryModeButton = SDGAButton.icon(
          size: SDGAWidgetSize.large,
          style: SDGAButtonStyle.subtle,
          icon:
              widget.switchToInputEntryModeIcon ??
              const Icon(SDGAIconsStroke.pencilEdit01),
          tooltip: localizations.inputDateModeButtonLabel,
          onPressed: _handleEntryModeToggle,
        );
        break;
      case DatePickerEntryMode.calendarOnly:
        picker = calendarDatePicker();
        entryModeButton = null;
        break;
      case DatePickerEntryMode.input:
        picker = inputDatePicker();
        entryModeButton = SDGAButton.icon(
          size: SDGAWidgetSize.large,
          style: SDGAButtonStyle.subtle,
          icon:
              widget.switchToCalendarEntryModeIcon ??
              const Icon(SDGAIconsStroke.calendar01),
          tooltip: localizations.calendarModeButtonLabel,
          onPressed: _handleEntryModeToggle,
        );
        break;
      case DatePickerEntryMode.inputOnly:
        picker = inputDatePicker();
        entryModeButton = null;
    }

    final Widget header = _DatePickerHeader(
      titleText: _selectedDate.value == null
          ? ''
          : _calendarDelegate.formatMediumDate(
              _selectedDate.value!,
              localizations,
            ),
      titleStyle: headlineStyle,
      orientation: orientation,
      isShort: orientation == Orientation.landscape,
      entryModeButton: entryModeButton,
    );

    // Constrain the textScaleFactor to the largest supported value to prevent
    // layout issues.
    final double textScaleFactor =
        MediaQuery.textScalerOf(context)
            .clamp(maxScaleFactor: _kMaxTextScaleFactor)
            .scale(_fontSizeToScale) /
        _fontSizeToScale;
    final Size dialogSize = _dialogSize(context) * textScaleFactor;

    Widget dialogChild = AnimatedContainer(
      width: dialogSize.width,
      height: dialogSize.height,
      duration: _dialogSizeAnimationDuration,
      curve: Curves.easeIn,
      child: MediaQuery.withClampedTextScaling(
        // Constrain the textScaleFactor to the largest supported value to prevent
        // layout issues.
        maxScaleFactor: _kMaxTextScaleFactor,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            const Size portraitDialogSize = _inputPortraitDialogSize;
            // Make sure the portrait dialog can fit the contents comfortably when
            // resized from the landscape dialog.
            final bool isFullyPortrait =
                constraints.maxHeight >=
                math.min(dialogSize.height, portraitDialogSize.height);

            switch (orientation) {
              case Orientation.portrait:
                final bool isInputMode =
                    _entryMode.value == DatePickerEntryMode.inputOnly ||
                    _entryMode.value == DatePickerEntryMode.input;
                // When the portrait dialog does not fit vertically, hide the header when the entry mode
                // is input, or hide the picker when the entry mode is not input.
                final bool showHeader = isFullyPortrait || !isInputMode;
                final bool showPicker = isFullyPortrait || isInputMode;

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (showHeader) header,
                    const SDGADivider(),
                    const SizedBox(height: SDGANumbers.spacingSM),
                    if (showPicker) ...<Widget>[
                      Expanded(child: picker),
                      actions,
                    ],
                  ],
                );
              case Orientation.landscape:
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    header,
                    const SDGAVerticalDivider(),
                    Flexible(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(
                                top: SDGANumbers.spacingMD,
                              ),
                              child: picker,
                            ),
                          ),
                          actions,
                        ],
                      ),
                    ),
                  ],
                );
            }
          },
        ),
      ),
    );

    return SDGADialog(
      insetPadding: widget.insetPadding,
      padding: EdgeInsets.zero,
      child: dialogChild,
    );
  }
}

// A restorable [DatePickerEntryMode] value.
//
// This serializes each entry as a unique `int` value.
class _RestorableDatePickerEntryMode
    extends RestorableValue<DatePickerEntryMode> {
  _RestorableDatePickerEntryMode(DatePickerEntryMode defaultValue)
    : _defaultValue = defaultValue;

  final DatePickerEntryMode _defaultValue;

  @override
  DatePickerEntryMode createDefaultValue() => _defaultValue;

  @override
  void didUpdateValue(DatePickerEntryMode? oldValue) {
    assert(debugIsSerializableForRestoration(value.index));
    notifyListeners();
  }

  @override
  DatePickerEntryMode fromPrimitives(Object? data) =>
      DatePickerEntryMode.values[data! as int];

  @override
  Object? toPrimitives() => value.index;
}

// A restorable [AutovalidateMode] value.
//
// This serializes each entry as a unique `int` value.
/// Like [RestorableDateTimeN], but a [HijriDateTime] is restored as a
/// [HijriDateTime] instead of a plain [DateTime], so that it still matches
/// a [HijriCalendarDelegate] after state restoration.
class _RestorableCalendarDateTimeN extends RestorableValue<DateTime?> {
  _RestorableCalendarDateTimeN(DateTime? defaultValue)
    : _defaultValue = defaultValue;

  final DateTime? _defaultValue;

  @override
  DateTime? createDefaultValue() => _defaultValue;

  @override
  void didUpdateValue(DateTime? oldValue) {
    assert(debugIsSerializableForRestoration(toPrimitives()));
    notifyListeners();
  }

  @override
  DateTime? fromPrimitives(Object? data) {
    if (data == null) return null;
    if (data is List<Object?>) {
      // [millisecondsSinceEpoch, isUtc, isHijri]
      final int milliseconds = data[0]! as int;
      final bool isUtc = data[1] == 1;
      return data[2] == 1
          ? HijriDateTime.fromMillisecondsSinceEpoch(milliseconds, isUtc: isUtc)
          : DateTime.fromMillisecondsSinceEpoch(milliseconds, isUtc: isUtc);
    }
    return DateTime.fromMillisecondsSinceEpoch(data as int);
  }

  @override
  Object? toPrimitives() {
    final DateTime? date = value;
    if (date == null) return null;
    return <int>[
      date.millisecondsSinceEpoch,
      if (date.isUtc) 1 else 0,
      if (date is HijriDateTime) 1 else 0,
    ];
  }
}

class _RestorableAutovalidateMode extends RestorableValue<AutovalidateMode> {
  _RestorableAutovalidateMode(AutovalidateMode defaultValue)
    : _defaultValue = defaultValue;

  final AutovalidateMode _defaultValue;

  @override
  AutovalidateMode createDefaultValue() => _defaultValue;

  @override
  void didUpdateValue(AutovalidateMode? oldValue) {
    assert(debugIsSerializableForRestoration(value.index));
    notifyListeners();
  }

  @override
  AutovalidateMode fromPrimitives(Object? data) =>
      AutovalidateMode.values[data! as int];

  @override
  Object? toPrimitives() => value.index;
}

/// Re-usable widget that displays the selected date (in large font) and the
/// help text above it.
///
/// These types include:
///
/// * Single Date picker with calendar mode.
/// * Single Date picker with text input mode.
/// * Date Range picker with text input mode.
class _DatePickerHeader extends StatelessWidget {
  /// Creates a header for use in a date picker dialog.
  const _DatePickerHeader({
    required this.titleText,
    required this.titleStyle,
    required this.orientation,
    this.titleSemanticsLabel,
    this.isShort = false,
    this.entryModeButton,
  });

  static const double _datePickerHeaderLandscapeWidth = 152.0;
  static const double _datePickerHeaderPortraitHeight = 66.0;

  /// The text that is displayed at the center of the header.
  final String titleText;

  /// The semantic label associated with the [titleText].
  final String? titleSemanticsLabel;

  /// The [TextStyle] that the title text is displayed with.
  final TextStyle? titleStyle;

  /// The orientation is used to decide how to layout its children.
  final Orientation orientation;

  /// Indicates the header is being displayed in a shorter/narrower context.
  ///
  /// This will be used to tighten up the space between the help text and date
  /// text if `true`. Additionally, it will use a smaller typography style if
  /// `true`.
  ///
  /// This is necessary for displaying the manual input mode in
  /// landscape orientation, in order to account for the keyboard height.
  final bool isShort;

  final Widget? entryModeButton;

  @override
  Widget build(BuildContext context) {
    final double currentScale =
        MediaQuery.textScalerOf(context).scale(_fontSizeToScale) /
        _fontSizeToScale;
    final double maxHeaderTextScaleFactor = math.min(
      currentScale,
      entryModeButton != null
          ? _kMaxHeaderWithEntryTextScaleFactor
          : _kMaxHeaderTextScaleFactor,
    );
    final double textScaleFactor =
        MediaQuery.textScalerOf(context)
            .clamp(maxScaleFactor: maxHeaderTextScaleFactor)
            .scale(_fontSizeToScale) /
        _fontSizeToScale;
    final double scaledFontSize = MediaQuery.textScalerOf(context)
        .scale(titleStyle?.fontSize ?? 32);
    final double headerScaleFactor = textScaleFactor > 1
        ? textScaleFactor
        : 1.0;

    final Text title = Text(
      titleText,
      semanticsLabel: titleSemanticsLabel ?? titleText,
      style: titleStyle,
      maxLines: orientation == Orientation.portrait
          ? (scaledFontSize > 70 ? 2 : 1)
          : scaledFontSize > 40
          ? 4
          : 3,
      overflow: TextOverflow.ellipsis,
      textScaler: MediaQuery.textScalerOf(context)
          .clamp(maxScaleFactor: textScaleFactor),
    );

    final double fontScaleAdjustedHeaderHeight = headerScaleFactor > 1.3
        ? headerScaleFactor - 0.2
        : 1.0;

    switch (orientation) {
      case Orientation.portrait:
        return Semantics(
          container: true,
          child: SizedBox(
            height:
                _datePickerHeaderPortraitHeight * fontScaleAdjustedHeaderHeight,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: SDGANumbers.spacingXL,
                end: SDGANumbers.spacingMD,
                bottom: SDGANumbers.spacingSM,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SizedBox(height: SDGANumbers.spacingXL),
                  Row(
                    children: <Widget>[
                      Expanded(child: title),
                      if (entryModeButton != null)
                        Semantics(container: true, child: entryModeButton),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      case Orientation.landscape:
        return Semantics(
          container: true,
          child: SizedBox(
            width: _datePickerHeaderLandscapeWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SizedBox(height: SDGANumbers.spacingXL),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SDGANumbers.spacingXL,
                    ),
                    child: title,
                  ),
                ),
                if (entryModeButton != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: SDGANumbers.spacingMD,
                      end: SDGANumbers.spacingSM,
                      bottom: SDGANumbers.spacingMD,
                    ),
                    child: Semantics(container: true, child: entryModeButton),
                  ),
              ],
            ),
          ),
        );
    }
  }
}
