// Derived from material_ui 1.14.0: `DateRangePickerDialog`, `_CalendarDateRangePicker`, `_MonthItem` and `_InputDateRangePicker`
// (lib/src/date_picker.dart).

part of 'sdga_date_picker.dart';

const Duration _monthScrollDuration = Duration(milliseconds: 200);

const double _monthItemHeaderHeight = 58.0;
const double _monthItemFooterHeight = 12.0;
const double _monthItemRowHeight = 42.0;
const double _monthItemSpaceBetweenRows = 8.0;
const double _horizontalPadding = 8.0;
const double _maxCalendarWidthLandscape = 384.0;
const double _maxCalendarWidthPortrait = 480.0;

/// Shows a dialog containing an SDGA date range picker following the SDGA design system.
///
/// The [showSDGADateRangePicker] function displays a Material Design date range picker
/// dialog with SDGA styling, allowing users to select a start and end date. The picker
/// supports two entry modes: calendar (scrollable month grid) and text input, with
/// the ability to switch between them.
///
/// ## Return Value
///
/// Returns a [Future] that resolves to a [DateTimeRange] containing the selected
/// start and end dates when the user confirms, or null if the user cancels.
///
/// ## Date Range Selection
///
/// When first displayed:
/// - If [initialDateRange] is provided, the calendar shows that range with both dates selected
/// - Otherwise, the calendar shows the [currentDate]'s month
///
/// The [firstDate] and [lastDate] define the valid date range. Both start and end
/// dates of [initialDateRange] must fall within these bounds. All parameters use
/// only the date portion; time fields are ignored.
///
/// ## Entry Modes
///
/// The picker can operate in two modes:
/// - **Calendar mode**: A scrollable month grid for visual date range selection
/// - **Input mode**: Two text fields for typing start and end dates
///
/// Users can switch between modes via the entry mode button (if enabled).
/// Defaults to calendar mode via [initialEntryMode].
///
/// ## Customization
///
/// Restrict selectable dates using [selectableDayPredicate]. Days where this
/// returns false appear grayed out. Receives the current date being evaluated,
/// plus the current start and end dates of the selection.
///
/// Override default text labels:
/// - [helpText]: Dialog header label
/// - [cancelText]: Cancel button (input mode)
/// - [confirmText]: OK button (input mode)
/// - [saveText]: Save button (calendar mode)
/// - [errorFormatText]: Invalid date format error
/// - [errorInvalidText]: Date outside valid range error
/// - [errorInvalidRangeText]: Invalid date range error (e.g., start after end)
/// - [fieldStartHintText]/[fieldEndHintText]: Input field hints
/// - [fieldStartLabelText]/[fieldEndLabelText]: Input field labels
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
/// [SDGADateRangePickerDialog] directly.
///
/// See also:
///
///  * [showSDGADatePicker], for selecting a single date
///  * [SDGADateRangePickerDialog], for using the picker with state restoration
///  * [DateTimeRange], the object representing a date range
///  * [HijriCalendarDelegate], for alternative calendar systems
@awaitNotRequired
Future<DateTimeRange?> showSDGADateRangePicker({
  required BuildContext context,
  DateTimeRange? initialDateRange,
  required DateTime firstDate,
  required DateTime lastDate,
  DateTime? currentDate,
  DatePickerEntryMode initialEntryMode = DatePickerEntryMode.calendar,
  String? helpText,
  String? cancelText,
  String? confirmText,
  String? saveText,
  String? errorFormatText,
  String? errorInvalidText,
  String? errorInvalidRangeText,
  String? fieldStartHintText,
  String? fieldEndHintText,
  String? fieldStartLabelText,
  String? fieldEndLabelText,
  Locale? locale,
  bool barrierDismissible = true,
  String? barrierLabel,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
  TextDirection? textDirection,
  TransitionBuilder? builder,
  Offset? anchorPoint,
  TextInputType keyboardType = TextInputType.datetime,
  Icon? switchToInputEntryModeIcon,
  Icon? switchToCalendarEntryModeIcon,
  SelectableDayForRangePredicate? selectableDayPredicate,
  CalendarDelegate<DateTime> calendarDelegate =
      const SDGAGregorianCalendarDelegate(),
}) async {
  // Not calendarDelegate.datesOnly: a delegate such as HijriCalendarDelegate
  // only accepts a DateTimeRange<HijriDateTime>, but the range returned by
  // this function (or written inline) is typed DateTimeRange<DateTime>.
  initialDateRange = initialDateRange == null
      ? null
      : DateTimeRange<DateTime>(
          start: calendarDelegate.dateOnly(initialDateRange.start),
          end: calendarDelegate.dateOnly(initialDateRange.end),
        );
  firstDate = calendarDelegate.dateOnly(firstDate);
  lastDate = calendarDelegate.dateOnly(lastDate);
  assert(
    !lastDate.isBefore(firstDate),
    'lastDate $lastDate must be on or after firstDate $firstDate.',
  );
  assert(
    initialDateRange == null || !initialDateRange.start.isBefore(firstDate),
    "initialDateRange's start date must be on or after firstDate $firstDate.",
  );
  assert(
    initialDateRange == null || !initialDateRange.end.isBefore(firstDate),
    "initialDateRange's end date must be on or after firstDate $firstDate.",
  );
  assert(
    initialDateRange == null || !initialDateRange.start.isAfter(lastDate),
    "initialDateRange's start date must be on or before lastDate $lastDate.",
  );
  assert(
    initialDateRange == null || !initialDateRange.end.isAfter(lastDate),
    "initialDateRange's end date must be on or before lastDate $lastDate.",
  );
  assert(
    initialDateRange == null ||
        selectableDayPredicate == null ||
        selectableDayPredicate(
          initialDateRange.start,
          initialDateRange.start,
          initialDateRange.end,
        ),
    "initialDateRange's start date must be selectable.",
  );
  assert(
    initialDateRange == null ||
        selectableDayPredicate == null ||
        selectableDayPredicate(
          initialDateRange.end,
          initialDateRange.start,
          initialDateRange.end,
        ),
    "initialDateRange's end date must be selectable.",
  );
  currentDate = calendarDelegate.dateOnly(
    currentDate ?? calendarDelegate.now(),
  );
  assert(debugCheckHasMaterialLocalizations(context));

  Widget dialog = SDGADateRangePickerDialog(
    initialDateRange: initialDateRange,
    firstDate: firstDate,
    lastDate: lastDate,
    currentDate: currentDate,
    selectableDayPredicate: selectableDayPredicate,
    initialEntryMode: initialEntryMode,
    helpText: helpText,
    cancelText: cancelText,
    confirmText: confirmText,
    saveText: saveText,
    errorFormatText: errorFormatText,
    errorInvalidText: errorInvalidText,
    errorInvalidRangeText: errorInvalidRangeText,
    fieldStartHintText: fieldStartHintText,
    fieldEndHintText: fieldEndHintText,
    fieldStartLabelText: fieldStartLabelText,
    fieldEndLabelText: fieldEndLabelText,
    keyboardType: keyboardType,
    switchToInputEntryModeIcon: switchToInputEntryModeIcon,
    switchToCalendarEntryModeIcon: switchToCalendarEntryModeIcon,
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
  }

  return showSDGADialog<DateTimeRange>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: barrierLabel,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    useSafeArea: false,
    builder: (BuildContext context) {
      return builder == null ? dialog : builder(context, dialog);
    },
    anchorPoint: anchorPoint,
  );
}

/// Returns a locale-appropriate string to describe the start of a date range.
///
/// If `startDate` is null, then it defaults to 'Start Date', otherwise if it
/// is in the same year as the `endDate` then it will use the short month
/// day format (i.e. 'Jan 21'). Otherwise it will return the short date format
/// (i.e. 'Jan 21, 2020').
String _formatRangeStartDate(
  MaterialLocalizations localizations,
  CalendarDelegate<DateTime> calendarDelegate,
  DateTime? startDate,
  DateTime? endDate,
) {
  return startDate == null
      ? localizations.dateRangeStartLabel
      : (endDate == null || startDate.year == endDate.year)
      ? calendarDelegate.formatShortMonthDay(startDate, localizations)
      : calendarDelegate.formatShortDate(startDate, localizations);
}

/// Returns an locale-appropriate string to describe the end of a date range.
///
/// If `endDate` is null, then it defaults to 'End Date', otherwise if it
/// is in the same year as the `startDate` and the `currentDate` then it will
/// just use the short month day format (i.e. 'Jan 21'), otherwise it will
/// include the year (i.e. 'Jan 21, 2020').
String _formatRangeEndDate(
  MaterialLocalizations localizations,
  CalendarDelegate<DateTime> calendarDelegate,
  DateTime? startDate,
  DateTime? endDate,
  DateTime currentDate,
) {
  return endDate == null
      ? localizations.dateRangeEndLabel
      : (startDate != null &&
            startDate.year == endDate.year &&
            startDate.year == currentDate.year)
      ? calendarDelegate.formatShortMonthDay(endDate, localizations)
      : calendarDelegate.formatShortDate(endDate, localizations);
}

/// An SDGA date range picker dialog widget following the SDGA design system.
///
/// The [SDGADateRangePickerDialog] is a customized Material Design date range
/// picker dialog that integrates with the SDGA design system. It is primarily
/// used internally by [showSDGADateRangePicker], but can also be pushed directly
/// onto the [Navigator] stack to enable state restoration.
///
/// ## Entry Modes
///
/// Supports switching between calendar and text input entry modes, allowing
/// users to select date ranges visually or by typing.
///
/// ## State Restoration
///
/// Use this widget with [Navigator.restorablePush] or [Navigator.restorablePushNamed]
/// to enable state restoration of the selected date range.
///
/// ## Customization
///
/// Customize button labels, error messages, and field hints. Control which
/// dates are selectable via [selectableDayPredicate], or use alternative calendar
/// systems via [calendarDelegate].
///
/// See also:
///
///  * [showSDGADateRangePicker], the simpler function-based API for showing a date range picker
///  * [showSDGADatePicker], for selecting a single date
///  * [DateTimeRange], the object representing a date range
///  * [HijriCalendarDelegate], for using the Hijri calendar system
class SDGADateRangePickerDialog extends StatefulWidget {
  /// Creates an SDGA date range picker dialog widget.
  ///
  /// The [firstDate] and [lastDate] parameters are required and define the valid
  /// date range. Both dates of [initialDateRange] (if provided) must fall within
  /// these bounds. Only the date portion of these parameters is used; time fields
  /// are ignored.
  ///
  /// See the property documentation for details about each parameter.
  const SDGADateRangePickerDialog({
    super.key,
    this.initialDateRange,
    required this.firstDate,
    required this.lastDate,
    this._currentDate,
    this.initialEntryMode = DatePickerEntryMode.calendar,
    this.helpText,
    this.cancelText,
    this.confirmText,
    this.saveText,
    this.errorInvalidRangeText,
    this.errorFormatText,
    this.errorInvalidText,
    this.fieldStartHintText,
    this.fieldEndHintText,
    this.fieldStartLabelText,
    this.fieldEndLabelText,
    this.keyboardType = TextInputType.datetime,
    this.restorationId,
    this.switchToInputEntryModeIcon,
    this.switchToCalendarEntryModeIcon,
    this.selectableDayPredicate,
    this.calendarDelegate = const SDGAGregorianCalendarDelegate(),
  });

  /// The initial date range to display in the picker.
  ///
  /// If provided, both [DateTimeRange.start] and [DateTimeRange.end] must
  /// fall within [firstDate] and [lastDate]. Start date must be before or equal
  /// to end date. If null, no range is pre-selected.
  final DateTimeRange? initialDateRange;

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
  /// Typically represents today's date. Appears highlighted in the month grid.
  /// Defaults to `calendarDelegate.now()` if not specified.
  DateTime get currentDate {
    return calendarDelegate.dateOnly(_currentDate ?? calendarDelegate.now());
  }

  final DateTime? _currentDate;

  /// The initial entry mode for date range selection.
  ///
  /// Determines whether the picker starts in calendar (scrollable month grid)
  /// or text input mode. Users can switch modes if both are enabled.
  ///
  /// Defaults to [DatePickerEntryMode.calendar].
  final DatePickerEntryMode initialEntryMode;

  /// Custom label for the cancel/dismiss button in text input mode.
  ///
  /// Defaults to the localized cancel label if null.
  final String? cancelText;

  /// Custom label for the OK button in text input mode.
  ///
  /// Defaults to the localized OK label if null.
  final String? confirmText;

  /// Custom label for the save button in calendar mode.
  ///
  /// Defaults to the localized save label if null.
  final String? saveText;

  /// Custom label displayed at the top of the dialog.
  ///
  /// Defaults to the localized date range picker help text if null.
  final String? helpText;

  /// Error message for invalid date ranges (e.g., start after end).
  ///
  /// Displayed in text input mode. Defaults to the localized invalid range
  /// label if null.
  final String? errorInvalidRangeText;

  /// Error message for invalid date format in text input mode.
  ///
  /// Displayed when entered text doesn't match the expected format.
  /// Defaults to the localized format error label if null.
  final String? errorFormatText;

  /// Error message for invalid or out-of-range dates in text input mode.
  ///
  /// Displayed when dates are outside [firstDate]/[lastDate] or fail
  /// [selectableDayPredicate]. Defaults to the localized out-of-range label if null.
  final String? errorInvalidText;

  /// Hint text for the start date input field.
  ///
  /// Defaults to the date format hint of the calendar delegate
  /// ('dd/mm/yyyy' for the SDGA Gregorian and Hijri delegates) if null.
  final String? fieldStartHintText;

  /// Hint text for the end date input field.
  ///
  /// Defaults to the date format hint of the calendar delegate
  /// ('dd/mm/yyyy' for the SDGA Gregorian and Hijri delegates) if null.
  final String? fieldEndHintText;

  /// Label text for the start date input field.
  ///
  /// Defaults to the localized "Start Date" label if null.
  final String? fieldStartLabelText;

  /// Label text for the end date input field.
  ///
  /// Defaults to the localized "End Date" label if null.
  final String? fieldEndLabelText;

  /// The keyboard type for the date input fields.
  ///
  /// Defaults to [TextInputType.datetime].
  final TextInputType keyboardType;

  /// Restoration ID for state persistence.
  ///
  /// When non-null, enables saving and restoring the selected date range across
  /// app sessions. Use with [Navigator.restorablePush] or
  /// [Navigator.restorablePushNamed] to enable full state restoration.
  final String? restorationId;

  /// Custom icon for switching to text input mode.
  ///
  /// Defaults to an edit icon if null.
  final Icon? switchToInputEntryModeIcon;

  /// Custom icon for switching to calendar mode.
  ///
  /// Defaults to a calendar icon if null.
  final Icon? switchToCalendarEntryModeIcon;

  /// Callback to determine which dates are selectable.
  ///
  /// If provided, days where this returns false appear grayed out. The callback
  /// receives the date being evaluated plus the current start and end dates
  /// of the selection.
  final SelectableDayForRangePredicate? selectableDayPredicate;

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
  State<SDGADateRangePickerDialog> createState() =>
      _SDGADateRangePickerDialogState();
}

class _SDGADateRangePickerDialogState extends State<SDGADateRangePickerDialog>
    with RestorationMixin {
  late final _RestorableDatePickerEntryMode _entryMode =
      _RestorableDatePickerEntryMode(widget.initialEntryMode);
  late final _RestorableCalendarDateTimeN _selectedStart =
      _RestorableCalendarDateTimeN(widget.initialDateRange?.start);
  late final _RestorableCalendarDateTimeN _selectedEnd =
      _RestorableCalendarDateTimeN(widget.initialDateRange?.end);
  final RestorableBool _autoValidate = RestorableBool(false);

  /// [widget]'s calendar delegate, with Flutter's own
  /// [GregorianCalendarDelegate] replaced by [SDGAGregorianCalendarDelegate].
  CalendarDelegate<DateTime> get _calendarDelegate =>
      SDGAGregorianCalendarDelegate.resolve(widget.calendarDelegate);
  final GlobalKey _calendarPickerKey = GlobalKey();
  final GlobalKey<_InputDateRangePickerState> _inputPickerKey =
      GlobalKey<_InputDateRangePickerState>();

  @override
  String? get restorationId => widget.restorationId;

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(_entryMode, 'entry_mode');
    registerForRestoration(_selectedStart, 'selected_start');
    registerForRestoration(_selectedEnd, 'selected_end');
    registerForRestoration(_autoValidate, 'autovalidate');
  }

  @override
  void dispose() {
    _entryMode.dispose();
    _selectedStart.dispose();
    _selectedEnd.dispose();
    _autoValidate.dispose();
    super.dispose();
  }

  void _handleOk() {
    if (_entryMode.value == DatePickerEntryMode.input ||
        _entryMode.value == DatePickerEntryMode.inputOnly) {
      final _InputDateRangePickerState picker = _inputPickerKey.currentState!;
      if (!picker.validate()) {
        setState(() {
          _autoValidate.value = true;
        });
        return;
      }
    }
    final DateTimeRange? selectedRange = _hasSelectedDateRange
        ? DateTimeRange(start: _selectedStart.value!, end: _selectedEnd.value!)
        : null;

    Navigator.pop(context, selectedRange);
  }

  void _handleCancel() {
    Navigator.pop(context);
  }

  void _handleEntryModeToggle() {
    setState(() {
      switch (_entryMode.value) {
        case DatePickerEntryMode.calendar:
          _autoValidate.value = false;
          _entryMode.value = DatePickerEntryMode.input;
          break;
        case DatePickerEntryMode.input:
          // Validate the range dates
          if (_selectedStart.value != null &&
              _selectedEnd.value != null &&
              _selectedStart.value!.isAfter(_selectedEnd.value!)) {
            _selectedEnd.value = null;
          }
          if (_selectedStart.value != null &&
              !_isDaySelectable(_selectedStart.value!)) {
            _selectedStart.value = null;
            // With no valid start date, having an end date makes no sense for the UI.
            _selectedEnd.value = null;
          } else if (_selectedEnd.value != null &&
              !_isDaySelectable(_selectedEnd.value!)) {
            _selectedEnd.value = null;
          }
          _entryMode.value = DatePickerEntryMode.calendar;
          break;
        case DatePickerEntryMode.calendarOnly:
        case DatePickerEntryMode.inputOnly:
          assert(false, 'Can not change entry mode from $_entryMode');
      }
    });
  }

  bool _isDaySelectable(DateTime day) {
    if (day.isBefore(widget.firstDate) || day.isAfter(widget.lastDate)) {
      return false;
    }
    if (widget.selectableDayPredicate == null) {
      return true;
    }
    return widget.selectableDayPredicate!(
      day,
      _selectedStart.value,
      _selectedEnd.value,
    );
  }

  void _handleStartDateChanged(DateTime? date) {
    setState(() => _selectedStart.value = date);
  }

  void _handleEndDateChanged(DateTime? date) {
    setState(() => _selectedEnd.value = date);
  }

  bool get _hasSelectedDateRange =>
      _selectedStart.value != null && _selectedEnd.value != null;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final Orientation orientation = MediaQuery.orientationOf(context);
    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );
    final Widget contents;
    final Size size;
    final EdgeInsets insetPadding;
    final bool showEntryModeButton =
        _entryMode.value == DatePickerEntryMode.calendar ||
        _entryMode.value == DatePickerEntryMode.input;
    switch (_entryMode.value) {
      case DatePickerEntryMode.calendar:
      case DatePickerEntryMode.calendarOnly:
        contents = _CalendarRangePickerDialog(
          key: _calendarPickerKey,
          calendarDelegate: _calendarDelegate,
          selectedStartDate: _selectedStart.value,
          selectedEndDate: _selectedEnd.value,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          selectableDayPredicate: widget.selectableDayPredicate,
          currentDate: widget.currentDate,
          onStartDateChanged: _handleStartDateChanged,
          onEndDateChanged: _handleEndDateChanged,
          onConfirm: _hasSelectedDateRange ? _handleOk : null,
          onCancel: _handleCancel,
          entryModeButton: showEntryModeButton
              ? SDGAButton.icon(
                  size: SDGAWidgetSize.large,
                  style: SDGAButtonStyle.subtle,
                  icon:
                      widget.switchToInputEntryModeIcon ??
                      const Icon(SDGAIconsStroke.pencilEdit01),
                  tooltip: localizations.inputDateModeButtonLabel,
                  onPressed: _handleEntryModeToggle,
                )
              : null,
          confirmText: widget.saveText ?? localizations.saveButtonLabel,
          helpText: widget.helpText ?? localizations.dateRangePickerHelpText,
        );
        size = MediaQuery.sizeOf(context);
        insetPadding = EdgeInsets.zero;
        break;
      case DatePickerEntryMode.input:
      case DatePickerEntryMode.inputOnly:
        contents = _InputDateRangePickerDialog(
          calendarDelegate: _calendarDelegate,
          selectedStartDate: _selectedStart.value,
          selectedEndDate: _selectedEnd.value,
          currentDate: widget.currentDate,
          picker: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SDGANumbers.spacingXL,
            ),
            child: Center(
              child: _InputDateRangePicker(
                key: _inputPickerKey,
                calendarDelegate: _calendarDelegate,
                initialStartDate: _selectedStart.value,
                initialEndDate: _selectedEnd.value,
                firstDate: widget.firstDate,
                lastDate: widget.lastDate,
                selectableDayPredicate: widget.selectableDayPredicate,
                onStartDateChanged: _handleStartDateChanged,
                onEndDateChanged: _handleEndDateChanged,
                autofocus: true,
                autovalidate: _autoValidate.value,
                helpText: widget.helpText,
                errorInvalidRangeText: widget.errorInvalidRangeText,
                errorFormatText: widget.errorFormatText,
                errorInvalidText: widget.errorInvalidText,
                fieldStartHintText: widget.fieldStartHintText,
                fieldEndHintText: widget.fieldEndHintText,
                fieldStartLabelText: widget.fieldStartLabelText,
                fieldEndLabelText: widget.fieldEndLabelText,
                keyboardType: widget.keyboardType,
              ),
            ),
          ),
          onConfirm: _handleOk,
          onCancel: _handleCancel,
          entryModeButton: showEntryModeButton
              ? SDGAButton.icon(
                  size: SDGAWidgetSize.large,
                  style: SDGAButtonStyle.subtle,
                  icon:
                      widget.switchToCalendarEntryModeIcon ??
                      const Icon(SDGAIconsStroke.calendar01),
                  tooltip: localizations.calendarModeButtonLabel,
                  onPressed: _handleEntryModeToggle,
                )
              : null,
          confirmText: widget.confirmText ?? localizations.okButtonLabel,
          cancelText: widget.cancelText ?? localizations.cancelButtonLabel,
          helpText: widget.helpText ?? localizations.dateRangePickerHelpText,
        );
        size = orientation == Orientation.portrait
            ? _inputPortraitDialogSize
            : _inputRangeLandscapeDialogSize;
        insetPadding = const EdgeInsets.symmetric(
          horizontal: 16.0,
          vertical: 24.0,
        );
    }

    final EdgeInsets effectivePadding =
        MediaQuery.viewInsetsOf(context) + insetPadding;
    final bool isCalendar =
        _entryMode.value == DatePickerEntryMode.calendar ||
        _entryMode.value == DatePickerEntryMode.calendarOnly;

    final Widget dialogChild = Align(
      alignment: Alignment.center,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.forms.fieldBackgroundDefault,
          boxShadow: SDGAShadows.shadow3XL,
          borderRadius: isCalendar
              ? BorderRadius.zero
              : const BorderRadius.all(
                  Radius.circular(SDGANumbers.radiusLarge),
                ),
        ),
        child: AnimatedContainer(
          width: size.width,
          height: size.height,
          duration: _dialogSizeAnimationDuration,
          curve: Curves.easeIn,
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: _kMaxRangeTextScaleFactor,
            child: Builder(
              builder: (BuildContext context) {
                return contents;
              },
            ),
          ),
        ),
      ),
    );

    return AnimatedPadding(
      padding: effectivePadding,
      duration: const Duration(milliseconds: 100),
      curve: Curves.decelerate,
      child: MediaQuery.removeViewInsets(
        removeLeft: true,
        removeTop: true,
        removeRight: true,
        removeBottom: true,
        context: context,
        child: Material(type: MaterialType.transparency, child: dialogChild),
      ),
    );
  }
}

class _CalendarRangePickerDialog extends StatelessWidget {
  const _CalendarRangePickerDialog({
    super.key,
    required this.selectedStartDate,
    required this.selectedEndDate,
    required this.firstDate,
    required this.lastDate,
    required this.currentDate,
    required this.onStartDateChanged,
    required this.onEndDateChanged,
    required this.onConfirm,
    required this.onCancel,
    required this.confirmText,
    required this.helpText,
    required this.selectableDayPredicate,
    required this.calendarDelegate,
    this.entryModeButton,
  });

  final DateTime? selectedStartDate;
  final DateTime? selectedEndDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final SelectableDayForRangePredicate? selectableDayPredicate;
  final DateTime? currentDate;
  final ValueChanged<DateTime> onStartDateChanged;
  final ValueChanged<DateTime?> onEndDateChanged;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final String confirmText;
  final String helpText;
  final CalendarDelegate<DateTime> calendarDelegate;
  final Widget? entryModeButton;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );
    final Orientation orientation = MediaQuery.orientationOf(context);

    final Color headerForeground = colors.texts.defaultColor;
    final Color headerDisabledForeground = colors.globals.textDefaultDisabled;
    const TextStyle headlineStyle = SDGATextStyles.textExtraLargeMedium;
    final TextStyle headlineHelpStyle = SDGATextStyles.textExtraSmallRegular
        .apply(color: headerForeground);
    final String startDateText = _formatRangeStartDate(
      localizations,
      calendarDelegate,
      selectedStartDate,
      selectedEndDate,
    );
    final String endDateText = _formatRangeEndDate(
      localizations,
      calendarDelegate,
      selectedStartDate,
      selectedEndDate,
      calendarDelegate.now(),
    );
    final TextStyle startDateStyle = headlineStyle.apply(
      color: selectedStartDate != null
          ? headerForeground
          : headerDisabledForeground,
    );
    final TextStyle endDateStyle = headlineStyle.apply(
      color: selectedEndDate != null
          ? headerForeground
          : headerDisabledForeground,
    );

    return SafeArea(
      top: false,
      left: false,
      right: false,
      child: SDGAScaffold(
        backgroundColor: colors.forms.fieldBackgroundDefault,
        appBar: SDGAAppBar(
          backgroundColor: colors.forms.fieldBackgroundDefault,
          leading: SDGAButton.close(
            onPressed: onCancel,
            removeBackground: true,
            size: SDGACloseButtonSize.medium,
          ),
          actions: <Widget>[
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (orientation == Orientation.landscape &&
                    entryModeButton != null)
                  entryModeButton!,
                SDGAButton(
                  style: SDGAButtonStyle.subtle,
                  onPressed: onConfirm,
                  child: Text(confirmText),
                ),
              ],
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size(double.infinity, 64),
            child: Row(
              children: <Widget>[
                const SizedBox(width: SDGANumbers.spacingXL),
                Expanded(
                  child: Semantics(
                    // SDGA: localized "to" (Flutter hard-codes English).
                    label:
                        '$helpText ${SDGALocalizations.of(context).dateRangeSemanticLabel(startDateText, endDateText)}',
                    excludeSemantics: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          helpText,
                          style: headlineHelpStyle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: SDGANumbers.spacingSM),
                        Row(
                          children: <Widget>[
                            Text(
                              startDateText,
                              style: startDateStyle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(' - ', style: startDateStyle),
                            Flexible(
                              child: Text(
                                endDateText,
                                style: endDateStyle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: SDGANumbers.spacingXL),
                      ],
                    ),
                  ),
                ),
                if (orientation == Orientation.portrait &&
                    entryModeButton != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SDGANumbers.spacingMD,
                    ),
                    child: entryModeButton!,
                  ),
              ],
            ),
          ),
        ),
        body: _CalendarDateRangePicker(
          initialStartDate: selectedStartDate,
          initialEndDate: selectedEndDate,
          firstDate: firstDate,
          lastDate: lastDate,
          currentDate: currentDate,
          onStartDateChanged: onStartDateChanged,
          onEndDateChanged: onEndDateChanged,
          selectableDayPredicate: selectableDayPredicate,
          calendarDelegate: calendarDelegate,
        ),
      ),
    );
  }
}

/// Displays a scrollable calendar grid that allows a user to select a range
/// of dates.
class _CalendarDateRangePicker extends StatefulWidget {
  /// Creates a scrollable calendar grid for picking date ranges.
  _CalendarDateRangePicker({
    DateTime? initialStartDate,
    DateTime? initialEndDate,
    required DateTime firstDate,
    required DateTime lastDate,
    required this.selectableDayPredicate,
    DateTime? currentDate,
    required this.onStartDateChanged,
    required this.onEndDateChanged,
    required this.calendarDelegate,
  }) : initialStartDate = initialStartDate != null
           ? calendarDelegate.dateOnly(initialStartDate)
           : null,
       initialEndDate = initialEndDate != null
           ? calendarDelegate.dateOnly(initialEndDate)
           : null,
       firstDate = calendarDelegate.dateOnly(firstDate),
       lastDate = calendarDelegate.dateOnly(lastDate),
       currentDate = calendarDelegate.dateOnly(
         currentDate ?? calendarDelegate.now(),
       ) {
    assert(
      this.initialStartDate == null ||
          this.initialEndDate == null ||
          !this.initialStartDate!.isAfter(initialEndDate!),
      'initialStartDate must be on or before initialEndDate.',
    );
    assert(
      !this.lastDate.isBefore(this.firstDate),
      'firstDate must be on or before lastDate.',
    );
  }

  /// The [DateTime] that represents the start of the initial date range selection.
  final DateTime? initialStartDate;

  /// The [DateTime] that represents the end of the initial date range selection.
  final DateTime? initialEndDate;

  /// The earliest allowable [DateTime] that the user can select.
  final DateTime firstDate;

  /// The latest allowable [DateTime] that the user can select.
  final DateTime lastDate;

  /// Function to provide full control over which [DateTime] can be selected.
  final SelectableDayForRangePredicate? selectableDayPredicate;

  /// The [DateTime] representing today. It will be highlighted in the day grid.
  final DateTime currentDate;

  /// Called when the user changes the start date of the selected range.
  final ValueChanged<DateTime>? onStartDateChanged;

  /// Called when the user changes the end date of the selected range.
  final ValueChanged<DateTime?>? onEndDateChanged;

  /// {@macro material_ui.calendar_date_picker.calendarDelegate}
  final CalendarDelegate<DateTime> calendarDelegate;

  @override
  State<_CalendarDateRangePicker> createState() =>
      _CalendarDateRangePickerState();
}

class _CalendarDateRangePickerState extends State<_CalendarDateRangePicker> {
  final GlobalKey _scrollViewKey = GlobalKey();
  final Key _sliverAfterKey = UniqueKey();
  DateTime? _startDate;
  DateTime? _endDate;
  int _initialMonthIndex = 0;
  late ScrollController _controller;
  late bool _showWeekBottomDivider;

  @override
  void initState() {
    super.initState();
    _controller = ScrollController();
    _controller.addListener(_scrollListener);

    _startDate = widget.initialStartDate;
    _endDate = widget.initialEndDate;

    // Calculate the index for the initially displayed month. This is needed to
    // divide the list of months into two `SliverList`s.
    final DateTime initialDate = widget.initialStartDate ?? widget.currentDate;
    if (!initialDate.isBefore(widget.firstDate) &&
        !initialDate.isAfter(widget.lastDate)) {
      _initialMonthIndex = widget.calendarDelegate.monthDelta(
        widget.firstDate,
        initialDate,
      );
    }

    _showWeekBottomDivider = _initialMonthIndex != 0;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_controller.offset <= _controller.position.minScrollExtent) {
      setState(() {
        _showWeekBottomDivider = false;
      });
    } else if (!_showWeekBottomDivider) {
      setState(() {
        _showWeekBottomDivider = true;
      });
    }
  }

  int get _numberOfMonths =>
      widget.calendarDelegate.monthDelta(widget.firstDate, widget.lastDate) + 1;

  void _vibrate() {
    switch (Theme.of(context).platform) {
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
        HapticFeedback.vibrate();
        break;
      case TargetPlatform.iOS:
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        break;
    }
  }

  // This updates the selected date range using this logic:
  //
  // * From the unselected state, selecting one date creates the start date.
  //   * If the next selection is before the start date, reset date range and
  //     set the start date to that selection.
  //   * If the next selection is on or after the start date, set the end date
  //     to that selection.
  // * After both start and end dates are selected, any subsequent selection
  //   resets the date range and sets start date to that selection.
  void _updateSelection(DateTime date) {
    _vibrate();
    setState(() {
      if (_startDate != null &&
          _endDate == null &&
          !date.isBefore(_startDate!)) {
        _endDate = date;
        widget.onEndDateChanged?.call(_endDate);
      } else {
        _startDate = date;
        widget.onStartDateChanged?.call(_startDate!);
        if (_endDate != null) {
          _endDate = null;
          widget.onEndDateChanged?.call(_endDate);
        }
      }
    });
  }

  Widget _buildMonthItem(
    BuildContext context,
    int index,
    bool beforeInitialMonth,
  ) {
    final int monthIndex = beforeInitialMonth
        ? _initialMonthIndex - index - 1
        : _initialMonthIndex + index;
    final DateTime month = widget.calendarDelegate.addMonthsToMonthDate(
      widget.firstDate,
      monthIndex,
    );
    return _MonthItem(
      calendarDelegate: widget.calendarDelegate,
      selectedDateStart: _startDate,
      selectedDateEnd: _endDate,
      currentDate: widget.currentDate,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      displayedMonth: month,
      onChanged: _updateSelection,
      selectableDayPredicate: widget.selectableDayPredicate,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        const _DayHeaders(),
        if (_showWeekBottomDivider) const Divider(height: 0),
        Expanded(
          child: _CalendarKeyboardNavigator(
            calendarDelegate: widget.calendarDelegate,
            firstDate: widget.firstDate,
            lastDate: widget.lastDate,
            initialFocusedDay:
                _startDate ?? widget.initialStartDate ?? widget.currentDate,
            // In order to prevent performance issues when displaying the
            // correct initial month, 2 `SliverList`s are used to split the
            // months. The first item in the second SliverList is the initial
            // month to be displayed.
            child: CustomScrollView(
              key: _scrollViewKey,
              controller: _controller,
              center: _sliverAfterKey,
              slivers: <Widget>[
                SliverList.builder(
                  itemCount: _initialMonthIndex,
                  itemBuilder: (BuildContext context, int index) =>
                      _buildMonthItem(context, index, true),
                ),
                SliverList.builder(
                  key: _sliverAfterKey,
                  itemCount: _numberOfMonths - _initialMonthIndex,
                  itemBuilder: (BuildContext context, int index) =>
                      _buildMonthItem(context, index, false),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CalendarKeyboardNavigator extends StatefulWidget {
  const _CalendarKeyboardNavigator({
    required this.child,
    required this.firstDate,
    required this.lastDate,
    required this.initialFocusedDay,
    required this.calendarDelegate,
  });

  final Widget child;
  final DateTime firstDate;
  final DateTime lastDate;
  final DateTime initialFocusedDay;
  final CalendarDelegate<DateTime> calendarDelegate;

  @override
  _CalendarKeyboardNavigatorState createState() =>
      _CalendarKeyboardNavigatorState();
}

class _CalendarKeyboardNavigatorState
    extends State<_CalendarKeyboardNavigator> {
  final Map<ShortcutActivator, Intent> _shortcutMap =
      const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.arrowLeft): DirectionalFocusIntent(
          TraversalDirection.left,
        ),
        SingleActivator(LogicalKeyboardKey.arrowRight): DirectionalFocusIntent(
          TraversalDirection.right,
        ),
        SingleActivator(LogicalKeyboardKey.arrowDown): DirectionalFocusIntent(
          TraversalDirection.down,
        ),
        SingleActivator(LogicalKeyboardKey.arrowUp): DirectionalFocusIntent(
          TraversalDirection.up,
        ),
      };
  late Map<Type, Action<Intent>> _actionMap;
  late FocusNode _dayGridFocus;
  TraversalDirection? _dayTraversalDirection;
  DateTime? _focusedDay;

  @override
  void initState() {
    super.initState();

    _actionMap = <Type, Action<Intent>>{
      NextFocusIntent: CallbackAction<NextFocusIntent>(
        onInvoke: _handleGridNextFocus,
      ),
      PreviousFocusIntent: CallbackAction<PreviousFocusIntent>(
        onInvoke: _handleGridPreviousFocus,
      ),
      DirectionalFocusIntent: CallbackAction<DirectionalFocusIntent>(
        onInvoke: _handleDirectionFocus,
      ),
    };
    _dayGridFocus = FocusNode(debugLabel: 'Day Grid');
  }

  @override
  void dispose() {
    _dayGridFocus.dispose();
    super.dispose();
  }

  void _handleGridFocusChange(bool focused) {
    setState(() {
      if (focused) {
        _focusedDay ??= widget.initialFocusedDay;
      }
    });
  }

  /// Move focus to the next element after the day grid.
  void _handleGridNextFocus(NextFocusIntent intent) {
    _dayGridFocus.requestFocus();
    _dayGridFocus.nextFocus();
  }

  /// Move focus to the previous element before the day grid.
  void _handleGridPreviousFocus(PreviousFocusIntent intent) {
    _dayGridFocus.requestFocus();
    _dayGridFocus.previousFocus();
  }

  /// Move the internal focus date in the direction of the given intent.
  ///
  /// This will attempt to move the focused day to the next selectable day in
  /// the given direction. If the new date is not in the current month, then
  /// the page view will be scrolled to show the new date's month.
  ///
  /// For horizontal directions, it will move forward or backward a day (depending
  /// on the current [TextDirection]). For vertical directions it will move up and
  /// down a week at a time.
  void _handleDirectionFocus(DirectionalFocusIntent intent) {
    assert(_focusedDay != null);
    setState(() {
      final DateTime? nextDate = _nextDateInDirection(
        _focusedDay!,
        intent.direction,
      );
      if (nextDate != null) {
        _focusedDay = nextDate;
        _dayTraversalDirection = intent.direction;
      }
    });
  }

  static const Map<TraversalDirection, int> _directionOffset =
      <TraversalDirection, int>{
        TraversalDirection.up: -DateTime.daysPerWeek,
        TraversalDirection.right: 1,
        TraversalDirection.down: DateTime.daysPerWeek,
        TraversalDirection.left: -1,
      };

  int _dayDirectionOffset(
    TraversalDirection traversalDirection,
    TextDirection textDirection,
  ) {
    // Swap left and right if the text direction if RTL
    if (textDirection == TextDirection.rtl) {
      if (traversalDirection == TraversalDirection.left) {
        traversalDirection = TraversalDirection.right;
      } else if (traversalDirection == TraversalDirection.right) {
        traversalDirection = TraversalDirection.left;
      }
    }
    return _directionOffset[traversalDirection]!;
  }

  DateTime? _nextDateInDirection(DateTime date, TraversalDirection direction) {
    final TextDirection textDirection = Directionality.of(context);
    final DateTime nextDate = widget.calendarDelegate.addDaysToDate(
      date,
      _dayDirectionOffset(direction, textDirection),
    );
    if (!nextDate.isBefore(widget.firstDate) &&
        !nextDate.isAfter(widget.lastDate)) {
      return nextDate;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return FocusableActionDetector(
      shortcuts: _shortcutMap,
      actions: _actionMap,
      focusNode: _dayGridFocus,
      onFocusChange: _handleGridFocusChange,
      child: _FocusedDate(
        calendarDelegate: widget.calendarDelegate,
        date: _dayGridFocus.hasFocus ? _focusedDay : null,
        scrollDirection: _dayGridFocus.hasFocus ? _dayTraversalDirection : null,
        child: widget.child,
      ),
    );
  }
}

/// InheritedWidget indicating what the current focused date is for its children.
// See also: _FocusedDate in sdga_calendar_date_picker.dart
class _FocusedDate extends InheritedWidget {
  const _FocusedDate({
    required super.child,
    required this.calendarDelegate,
    this.date,
    this.scrollDirection,
  });

  final CalendarDelegate<DateTime> calendarDelegate;
  final DateTime? date;
  final TraversalDirection? scrollDirection;

  @override
  bool updateShouldNotify(_FocusedDate oldWidget) {
    return !calendarDelegate.isSameDay(date, oldWidget.date) ||
        scrollDirection != oldWidget.scrollDirection;
  }

  static _FocusedDate? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_FocusedDate>();
  }
}

class _DayHeaders extends StatelessWidget {
  const _DayHeaders();

  /// Builds widgets showing abbreviated days of week. The first widget in the
  /// returned list corresponds to the first day of week for the current locale.
  ///
  /// Examples:
  ///
  ///     ┌ Sunday is the first day of week in the US (en_US)
  ///     |
  ///     S M T W T F S  ← the returned list contains these widgets
  ///     _ _ _ _ _ 1 2
  ///     3 4 5 6 7 8 9
  ///
  ///     ┌ But it's Monday in the UK (en_GB)
  ///     |
  ///     M T W T F S S  ← the returned list contains these widgets
  ///     _ _ _ _ 1 2 3
  ///     4 5 6 7 8 9 10
  ///
  List<Widget> _getDayHeaders(
    TextStyle headerStyle,
    MaterialLocalizations localizations,
  ) {
    final List<Widget> result = <Widget>[];
    for (
      int i = localizations.firstDayOfWeekIndex;
      result.length < DateTime.daysPerWeek;
      i = (i + 1) % DateTime.daysPerWeek
    ) {
      final String weekday = localizations.narrowWeekdays[i];
      result.add(
        ExcludeSemantics(
          child: Center(child: Text(weekday, style: headerStyle)),
        ),
      );
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData themeData = Theme.of(context);
    final ColorScheme colorScheme = themeData.colorScheme;
    final TextStyle textStyle = themeData.textTheme.titleSmall!.apply(
      color: colorScheme.onSurface,
    );
    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );
    final List<Widget> labels = _getDayHeaders(textStyle, localizations);

    // Add leading and trailing boxes for edges of the custom grid layout.
    labels.insert(0, const SizedBox.shrink());
    labels.add(const SizedBox.shrink());

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.orientationOf(context) == Orientation.landscape
            ? _maxCalendarWidthLandscape
            : _maxCalendarWidthPortrait,
        maxHeight: _monthItemRowHeight,
      ),
      child: GridView.custom(
        shrinkWrap: true,
        gridDelegate: _monthItemGridDelegate,
        childrenDelegate: SliverChildListDelegate(
          labels,
          addRepaintBoundaries: false,
        ),
      ),
    );
  }
}

class _MonthItemGridDelegate extends SliverGridDelegate {
  const _MonthItemGridDelegate();

  @override
  SliverGridLayout getLayout(SliverConstraints constraints) {
    final double tileWidth = math.max(
      (constraints.crossAxisExtent - 2 * _horizontalPadding) /
          DateTime.daysPerWeek,
      0.0,
    );
    return _MonthSliverGridLayout(
      crossAxisCount: DateTime.daysPerWeek + 2,
      dayChildWidth: tileWidth,
      edgeChildWidth: _horizontalPadding,
      reverseCrossAxis: axisDirectionIsReversed(constraints.crossAxisDirection),
    );
  }

  @override
  bool shouldRelayout(_MonthItemGridDelegate oldDelegate) => false;
}

const _MonthItemGridDelegate _monthItemGridDelegate = _MonthItemGridDelegate();

class _MonthSliverGridLayout extends SliverGridLayout {
  /// Creates a layout that uses equally sized and spaced tiles for each day of
  /// the week and an additional edge tile for padding at the start and end of
  /// each row.
  ///
  /// This is necessary to facilitate the painting of the range highlight
  /// correctly.
  const _MonthSliverGridLayout({
    required this.crossAxisCount,
    required this.dayChildWidth,
    required this.edgeChildWidth,
    required this.reverseCrossAxis,
  }) : assert(crossAxisCount > 0),
       assert(dayChildWidth >= 0),
       assert(edgeChildWidth >= 0);

  /// The number of children in the cross axis.
  final int crossAxisCount;

  /// The width in logical pixels of the day child widgets.
  final double dayChildWidth;

  /// The width in logical pixels of the edge child widgets.
  final double edgeChildWidth;

  /// Whether the children should be placed in the opposite order of increasing
  /// coordinates in the cross axis.
  ///
  /// For example, if the cross axis is horizontal, the children are placed from
  /// left to right when [reverseCrossAxis] is false and from right to left when
  /// [reverseCrossAxis] is true.
  ///
  /// Typically set to the return value of [axisDirectionIsReversed] applied to
  /// the [SliverConstraints.crossAxisDirection].
  final bool reverseCrossAxis;

  /// The number of logical pixels from the leading edge of one row to the
  /// leading edge of the next row.
  double get _rowHeight {
    return _monthItemRowHeight + _monthItemSpaceBetweenRows;
  }

  /// The height in logical pixels of the children widgets.
  double get _childHeight {
    return _monthItemRowHeight;
  }

  @override
  int getMinChildIndexForScrollOffset(double scrollOffset) {
    return crossAxisCount * (scrollOffset ~/ _rowHeight);
  }

  @override
  int getMaxChildIndexForScrollOffset(double scrollOffset) {
    final int mainAxisCount = (scrollOffset / _rowHeight).ceil();
    return math.max(0, crossAxisCount * mainAxisCount - 1);
  }

  double _getCrossAxisOffset(double crossAxisStart, bool isPadding) {
    if (reverseCrossAxis) {
      return ((crossAxisCount - 2) * dayChildWidth + 2 * edgeChildWidth) -
          crossAxisStart -
          (isPadding ? edgeChildWidth : dayChildWidth);
    }
    return crossAxisStart;
  }

  @override
  SliverGridGeometry getGeometryForChildIndex(int index) {
    final int adjustedIndex = index % crossAxisCount;
    final bool isEdge =
        adjustedIndex == 0 || adjustedIndex == crossAxisCount - 1;
    final double crossAxisStart = math.max(
      0,
      (adjustedIndex - 1) * dayChildWidth + edgeChildWidth,
    );

    return SliverGridGeometry(
      scrollOffset: (index ~/ crossAxisCount) * _rowHeight,
      crossAxisOffset: _getCrossAxisOffset(crossAxisStart, isEdge),
      mainAxisExtent: _childHeight,
      crossAxisExtent: isEdge ? edgeChildWidth : dayChildWidth,
    );
  }

  @override
  double computeMaxScrollOffset(int childCount) {
    assert(childCount >= 0);
    final int mainAxisCount = ((childCount - 1) ~/ crossAxisCount) + 1;
    final double mainAxisSpacing = _rowHeight - _childHeight;
    return _rowHeight * mainAxisCount - mainAxisSpacing;
  }
}

/// Displays the days of a given month and allows choosing a date range.
///
/// The days are arranged in a rectangular grid with one column for each day of
/// the week.
class _MonthItem extends StatefulWidget {
  /// Creates a month item.
  _MonthItem({
    required this.selectedDateStart,
    required this.selectedDateEnd,
    required this.currentDate,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    required this.displayedMonth,
    required this.selectableDayPredicate,
    required this.calendarDelegate,
  }) : assert(!firstDate.isAfter(lastDate)),
       assert(
         selectedDateStart == null || !selectedDateStart.isBefore(firstDate),
       ),
       assert(selectedDateEnd == null || !selectedDateEnd.isBefore(firstDate)),
       assert(
         selectedDateStart == null || !selectedDateStart.isAfter(lastDate),
       ),
       assert(selectedDateEnd == null || !selectedDateEnd.isAfter(lastDate)),
       assert(
         selectedDateStart == null ||
             selectedDateEnd == null ||
             !selectedDateStart.isAfter(selectedDateEnd),
       );

  /// The currently selected start date.
  ///
  /// This date is highlighted in the picker.
  final DateTime? selectedDateStart;

  /// The currently selected end date.
  ///
  /// This date is highlighted in the picker.
  final DateTime? selectedDateEnd;

  /// The current date at the time the picker is displayed.
  final DateTime currentDate;

  /// Called when the user picks a day.
  final ValueChanged<DateTime> onChanged;

  /// The earliest date the user is permitted to pick.
  final DateTime firstDate;

  /// The latest date the user is permitted to pick.
  final DateTime lastDate;

  /// The month whose days are displayed by this picker.
  final DateTime displayedMonth;

  final SelectableDayForRangePredicate? selectableDayPredicate;

  /// {@macro material_ui.calendar_date_picker.calendarDelegate}
  final CalendarDelegate<DateTime> calendarDelegate;

  @override
  _MonthItemState createState() => _MonthItemState();
}

class _MonthItemState extends State<_MonthItem> {
  /// List of [FocusNode]s, one for each day of the month.
  late List<FocusNode> _dayFocusNodes;

  @override
  void initState() {
    super.initState();
    final int daysInMonth = widget.calendarDelegate.getDaysInMonth(
      widget.displayedMonth.year,
      widget.displayedMonth.month,
    );
    _dayFocusNodes = List<FocusNode>.generate(
      daysInMonth,
      (int index) =>
          FocusNode(skipTraversal: true, debugLabel: 'Day ${index + 1}'),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Check to see if the focused date is in this month, if so focus it.
    final DateTime? focusedDate = _FocusedDate.maybeOf(context)?.date;
    if (focusedDate != null &&
        widget.calendarDelegate.isSameMonth(
          widget.displayedMonth,
          focusedDate,
        )) {
      _dayFocusNodes[focusedDate.day - 1].requestFocus();
    }
  }

  @override
  void dispose() {
    for (final FocusNode node in _dayFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  Color _highlightColor(BuildContext context) {
    return SDGAColorScheme.of(context).forms.datecellBackground100;
  }

  void _dayFocusChanged(bool focused) {
    if (focused) {
      final TraversalDirection? focusDirection = _FocusedDate.maybeOf(context)
          ?.scrollDirection;
      if (focusDirection != null) {
        ScrollPositionAlignmentPolicy policy =
            ScrollPositionAlignmentPolicy.explicit;
        switch (focusDirection) {
          case TraversalDirection.up:
          case TraversalDirection.left:
            policy = ScrollPositionAlignmentPolicy.keepVisibleAtStart;
            break;
          case TraversalDirection.right:
          case TraversalDirection.down:
            policy = ScrollPositionAlignmentPolicy.keepVisibleAtEnd;
            break;
        }
        Scrollable.ensureVisible(
          primaryFocus!.context!,
          duration: _monthScrollDuration,
          alignmentPolicy: policy,
        );
      }
    }
  }

  Widget _buildDayItem(
    BuildContext context,
    DateTime dayToBuild,
    int firstDayOffset,
    int daysInMonth,
  ) {
    final int day = dayToBuild.day;

    final bool isDisabled =
        dayToBuild.isAfter(widget.lastDate) ||
        dayToBuild.isBefore(widget.firstDate) ||
        widget.selectableDayPredicate != null &&
            !widget.selectableDayPredicate!(
              dayToBuild,
              widget.selectedDateStart,
              widget.selectedDateEnd,
            );
    final bool isRangeSelected =
        widget.selectedDateStart != null && widget.selectedDateEnd != null;
    final bool isSelectedDayStart =
        widget.selectedDateStart != null &&
        dayToBuild.isAtSameMomentAs(widget.selectedDateStart!);
    final bool isSelectedDayEnd =
        widget.selectedDateEnd != null &&
        dayToBuild.isAtSameMomentAs(widget.selectedDateEnd!);
    final bool isInRange =
        isRangeSelected &&
        dayToBuild.isAfter(widget.selectedDateStart!) &&
        dayToBuild.isBefore(widget.selectedDateEnd!);
    final bool isOneDayRange =
        isRangeSelected && widget.selectedDateStart == widget.selectedDateEnd;
    final bool isToday = widget.calendarDelegate.isSameDay(
      widget.currentDate,
      dayToBuild,
    );

    return _DayItem(
      calendarDelegate: widget.calendarDelegate,
      day: dayToBuild,
      focusNode: _dayFocusNodes[day - 1],
      onChanged: widget.onChanged,
      onFocusChange: _dayFocusChanged,
      highlightColor: _highlightColor(context),
      isDisabled: isDisabled,
      isRangeSelected: isRangeSelected,
      isSelectedDayStart: isSelectedDayStart,
      isSelectedDayEnd: isSelectedDayEnd,
      isInRange: isInRange,
      isOneDayRange: isOneDayRange,
      isToday: isToday,
    );
  }

  Widget _buildEdgeBox(BuildContext context, bool isHighlighted) {
    const Widget empty = LimitedBox(
      maxWidth: 0.0,
      maxHeight: 0.0,
      child: SizedBox.expand(),
    );
    return isHighlighted
        ? ColoredBox(color: _highlightColor(context), child: empty)
        : empty;
  }

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );
    final int year = widget.displayedMonth.year;
    final int month = widget.displayedMonth.month;
    final int daysInMonth = widget.calendarDelegate.getDaysInMonth(year, month);
    final int dayOffset = widget.calendarDelegate.firstDayOffset(
      year,
      month,
      localizations,
    );
    final int weeks = ((daysInMonth + dayOffset) / DateTime.daysPerWeek).ceil();
    final double gridHeight =
        weeks * _monthItemRowHeight + (weeks - 1) * _monthItemSpaceBetweenRows;
    final List<Widget> dayItems = <Widget>[];

    // 1-based day of month, e.g. 1-31 for January, and 1-29 for February on
    // a leap year.
    for (int day = 0 - dayOffset + 1; day <= daysInMonth; day += 1) {
      if (day < 1) {
        dayItems.add(
          const LimitedBox(
            maxWidth: 0.0,
            maxHeight: 0.0,
            child: SizedBox.expand(),
          ),
        );
      } else {
        final DateTime dayToBuild = widget.calendarDelegate.getDay(
          year,
          month,
          day,
        );
        final Widget dayItem = _buildDayItem(
          context,
          dayToBuild,
          dayOffset,
          daysInMonth,
        );
        dayItems.add(dayItem);
      }
    }

    // Add the leading/trailing edge containers to each week in order to
    // correctly extend the range highlight.
    final List<Widget> paddedDayItems = <Widget>[];
    for (int i = 0; i < weeks; i++) {
      final int start = i * DateTime.daysPerWeek;
      final int end = math.min(start + DateTime.daysPerWeek, dayItems.length);
      final List<Widget> weekList = dayItems.sublist(start, end);

      final DateTime dateAfterLeadingPadding = widget.calendarDelegate.getDay(
        year,
        month,
        start - dayOffset + 1,
      );
      // Only color the edge container if it is after the start date and
      // on/before the end date.
      final bool isLeadingInRange =
          !(dayOffset > 0 && i == 0) &&
          widget.selectedDateStart != null &&
          widget.selectedDateEnd != null &&
          dateAfterLeadingPadding.isAfter(widget.selectedDateStart!) &&
          !dateAfterLeadingPadding.isAfter(widget.selectedDateEnd!);
      weekList.insert(0, _buildEdgeBox(context, isLeadingInRange));

      // Only add a trailing edge container if it is for a full week and not a
      // partial week.
      if (end < dayItems.length ||
          (end == dayItems.length &&
              dayItems.length % DateTime.daysPerWeek == 0)) {
        final DateTime dateBeforeTrailingPadding = widget.calendarDelegate
            .getDay(year, month, end - dayOffset);
        // Only color the edge container if it is on/after the start date and
        // before the end date.
        final bool isTrailingInRange =
            widget.selectedDateStart != null &&
            widget.selectedDateEnd != null &&
            !dateBeforeTrailingPadding.isBefore(widget.selectedDateStart!) &&
            dateBeforeTrailingPadding.isBefore(widget.selectedDateEnd!);
        weekList.add(_buildEdgeBox(context, isTrailingInRange));
      }

      paddedDayItems.addAll(weekList);
    }

    final double maxWidth =
        MediaQuery.orientationOf(context) == Orientation.landscape
        ? _maxCalendarWidthLandscape
        : _maxCalendarWidthPortrait;
    return Column(
      children: <Widget>[
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth)
              .tighten(height: _monthItemHeaderHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: ExcludeSemantics(
                child: Text(
                  widget.calendarDelegate.formatMonthYear(
                    widget.displayedMonth,
                    localizations,
                  ),
                  style: SDGATextStyles.textMediumRegular.apply(
                    color: colors.texts.defaultColor,
                  ),
                ),
              ),
            ),
          ),
        ),
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: maxWidth,
            maxHeight: gridHeight,
          ),
          child: GridView.custom(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: _monthItemGridDelegate,
            childrenDelegate: SliverChildListDelegate(
              paddedDayItems,
              addRepaintBoundaries: false,
            ),
          ),
        ),
        const SizedBox(height: _monthItemFooterHeight),
      ],
    );
  }
}

class _DayItem extends StatefulWidget {
  const _DayItem({
    required this.day,
    required this.focusNode,
    required this.onChanged,
    required this.onFocusChange,
    required this.highlightColor,
    required this.isDisabled,
    required this.isRangeSelected,
    required this.isSelectedDayStart,
    required this.isSelectedDayEnd,
    required this.isInRange,
    required this.isOneDayRange,
    required this.isToday,
    required this.calendarDelegate,
  });

  final DateTime day;

  final FocusNode focusNode;

  final ValueChanged<DateTime> onChanged;

  final ValueChanged<bool> onFocusChange;

  final Color highlightColor;

  final bool isDisabled;

  final bool isRangeSelected;

  final bool isSelectedDayStart;

  final bool isSelectedDayEnd;

  final bool isInRange;

  final bool isOneDayRange;

  final bool isToday;

  final CalendarDelegate<DateTime> calendarDelegate;

  @override
  State<_DayItem> createState() => _DayItemState();
}

class _DayItemState extends State<_DayItem> {
  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );
    final TextDirection textDirection = Directionality.of(context);

    final bool isSelected =
        widget.isSelectedDayStart || widget.isSelectedDayEnd;

    final TextStyle itemStyle = widget.isToday
        ? SDGATextStyles.textMediumBold
        : SDGATextStyles.textMediumRegular;

    final WidgetStateProperty<Color> textColor = SDGADatePickerStyles.textColor(
      colors: colors,
      isCurrentDate: widget.isToday,
      isSelected: isSelected,
    );

    final WidgetStateProperty<Color> background =
        SDGADatePickerStyles.background(
          colors: colors,
          isCurrentDate: widget.isToday,
          isSelected: isSelected,
        );

    final WidgetStateProperty<BoxBorder?> border = SDGADatePickerStyles.border(
      colors: colors,
      isCurrentDate: widget.isToday,
      isSelected: isSelected,
    );

    final String dayText = formatCalendarDay(
      widget.calendarDelegate,
      widget.day,
      localizations,
    );
    final String semanticLabelSuffix = widget.isToday
        ? ', ${localizations.currentDateLabel}'
        : '';
    String semanticLabel =
        '$dayText, ${widget.calendarDelegate.formatFullDate(widget.day, localizations)}$semanticLabelSuffix';
    if (widget.isSelectedDayStart) {
      semanticLabel = localizations.dateRangeStartDateSemanticLabel(
        semanticLabel,
      );
    } else if (widget.isSelectedDayEnd) {
      semanticLabel = localizations.dateRangeEndDateSemanticLabel(
        semanticLabel,
      );
    }

    Widget dayWidget = Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: SDGAAction(
          onTap: !widget.isDisabled ? () => widget.onChanged(widget.day) : null,
          selected: isSelected,
          focusNode: widget.focusNode,
          onFocusChange: widget.onFocusChange,
          borderRadius: const BorderRadius.all(
            Radius.circular(SDGANumbers.radiusFull),
          ),
          border: border,
          textColor: textColor,
          backgroundColor: background,
          child: Center(
            child: Semantics(
              label: semanticLabel,
              selected: isSelected,
              button: true,
              enabled: !widget.isDisabled,
              child: Text(dayText, style: itemStyle),
            ),
          ),
        ),
      ),
    );

    _HighlightPainter? highlightPainter;

    if (isSelected && widget.isRangeSelected && !widget.isOneDayRange) {
      final _HighlightPainterStyle style = widget.isSelectedDayStart
          ? _HighlightPainterStyle.highlightTrailing
          : _HighlightPainterStyle.highlightLeading;
      highlightPainter = _HighlightPainter(
        color: widget.highlightColor,
        style: style,
        textDirection: textDirection,
      );
    } else if (widget.isInRange) {
      highlightPainter = _HighlightPainter(
        color: widget.highlightColor,
        style: _HighlightPainterStyle.highlightAll,
        textDirection: textDirection,
      );
    }

    if (highlightPainter != null) {
      dayWidget = CustomPaint(painter: highlightPainter, child: dayWidget);
    }

    return dayWidget;
  }
}

/// Determines which style to use to paint the highlight.
enum _HighlightPainterStyle {
  /// Paints nothing.
  none,

  /// Paints a rectangle that occupies the leading half of the space.
  highlightLeading,

  /// Paints a rectangle that occupies the trailing half of the space.
  highlightTrailing,

  /// Paints a rectangle that occupies all available space.
  highlightAll,
}

/// This custom painter will add a background highlight to its child.
///
/// This highlight will be drawn depending on the [style], [color], and
/// [textDirection] supplied. It will either paint a rectangle on the
/// left/right, a full rectangle, or nothing at all. This logic is determined by
/// a combination of the [style] and [textDirection].
class _HighlightPainter extends CustomPainter {
  _HighlightPainter({
    required this.color,
    this.style = _HighlightPainterStyle.none,
    this.textDirection,
  });

  final Color color;
  final _HighlightPainterStyle style;
  final TextDirection? textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (style == _HighlightPainterStyle.none) {
      return;
    }

    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    bool rtl;
    switch (textDirection) {
      case TextDirection.rtl:
      case null:
        rtl = true;
        break;
      case TextDirection.ltr:
        rtl = false;
        break;
    }

    switch (style) {
      case _HighlightPainterStyle.highlightLeading:
        if (rtl) {
          canvas.drawRect(
            Rect.fromLTWH(size.width / 2, 0, size.width / 2, size.height),
            paint,
          );
        } else {
          canvas.drawRect(
            Rect.fromLTWH(0, 0, size.width / 2, size.height),
            paint,
          );
        }
        break;
      case _HighlightPainterStyle.highlightTrailing:
        if (!rtl) {
          canvas.drawRect(
            Rect.fromLTWH(size.width / 2, 0, size.width / 2, size.height),
            paint,
          );
        } else {
          canvas.drawRect(
            Rect.fromLTWH(0, 0, size.width / 2, size.height),
            paint,
          );
        }
        break;
      case _HighlightPainterStyle.highlightAll:
        canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
        break;
      case _HighlightPainterStyle.none:
        break;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class _InputDateRangePickerDialog extends StatelessWidget {
  const _InputDateRangePickerDialog({
    required this.selectedStartDate,
    required this.selectedEndDate,
    required this.currentDate,
    required this.picker,
    required this.onConfirm,
    required this.onCancel,
    required this.confirmText,
    required this.cancelText,
    required this.helpText,
    required this.entryModeButton,
    required this.calendarDelegate,
  });

  final DateTime? selectedStartDate;
  final DateTime? selectedEndDate;
  final DateTime? currentDate;
  final Widget picker;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;
  final String? confirmText;
  final String? cancelText;
  final String? helpText;
  final Widget? entryModeButton;
  final CalendarDelegate<DateTime> calendarDelegate;

  String _formatDateRange(
    BuildContext context,
    DateTime? start,
    DateTime? end,
    DateTime now,
  ) {
    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );
    final String startText = _formatRangeStartDate(
      localizations,
      calendarDelegate,
      start,
      end,
    );
    final String endText = _formatRangeEndDate(
      localizations,
      calendarDelegate,
      start,
      end,
      now,
    );
    if (start == null || end == null) {
      return localizations.unspecifiedDateRange;
    }
    switch (Directionality.of(context)) {
      case TextDirection.rtl:
        return '$endText - $startText';
      case TextDirection.ltr:
        return '$startText - $endText';
    }
  }

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );
    final Orientation orientation = MediaQuery.orientationOf(context);

    final TextStyle headlineStyle = SDGATextStyles.textLargeMedium.copyWith(
      color: colors.texts.defaultColor,
    );

    final String dateText = _formatDateRange(
      context,
      selectedStartDate,
      selectedEndDate,
      currentDate!,
    );
    final String semanticDateText =
        selectedStartDate != null && selectedEndDate != null
        // SDGA: a localized "start to end" instead of Flutter's "start - end".
        ? SDGALocalizations.of(context).dateRangeSemanticLabel(
            calendarDelegate.formatMediumDate(
              selectedStartDate!,
              localizations,
            ),
            calendarDelegate.formatMediumDate(selectedEndDate!, localizations),
          )
        : '';

    final Widget header = _DatePickerHeader(
      titleText: dateText,
      titleSemanticsLabel: semanticDateText,
      titleStyle: headlineStyle,
      orientation: orientation,
      isShort: orientation == Orientation.landscape,
      entryModeButton: entryModeButton,
    );

    final Widget actions = Padding(
      padding: const EdgeInsetsDirectional.only(
        start: SDGANumbers.spacingMD,
        end: SDGANumbers.spacingXL,
        bottom: SDGANumbers.spacingLG,
      ),
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: OverflowBar(
          spacing: 8,
          children: <Widget>[
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 76),
              child: SDGAButton(
                size: SDGAWidgetSize.medium,
                style: SDGAButtonStyle.secondaryOutline,
                onPressed: onCancel,
                child: Text(cancelText ?? localizations.cancelButtonLabel),
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 76),
              child: SDGAButton(
                size: SDGAWidgetSize.medium,
                style: SDGAButtonStyle.primaryNeutral,
                onPressed: onConfirm,
                child: Text(confirmText ?? localizations.okButtonLabel),
              ),
            ),
          ],
        ),
      ),
    );

    final double textScaleFactor =
        MediaQuery.textScalerOf(context)
            .clamp(maxScaleFactor: _kMaxRangeTextScaleFactor)
            .scale(_fontSizeToScale) /
        _fontSizeToScale;
    final Size dialogSize = _inputPortraitDialogSize * textScaleFactor;
    switch (orientation) {
      case Orientation.portrait:
        return LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            const Size portraitDialogSize = _inputPortraitDialogSize;
            // Make sure the portrait dialog can fit the contents comfortably when
            // resized from the landscape dialog.
            final bool isFullyPortrait =
                constraints.maxHeight >=
                math.min(dialogSize.height, portraitDialogSize.height);

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              // When the portrait dialog does not fit vertically, hide the header.
              children: <Widget>[
                if (isFullyPortrait) header,
                Expanded(child: picker),
                actions,
              ],
            );
          },
        );

      case Orientation.landscape:
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            header,
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(child: picker),
                  actions,
                ],
              ),
            ),
          ],
        );
    }
  }
}

/// Provides a pair of text fields that allow the user to enter the start and
/// end dates that represent a range of dates.
class _InputDateRangePicker extends StatefulWidget {
  /// Creates a row with two text fields configured to accept the start and end dates
  /// of a date range.
  _InputDateRangePicker({
    super.key,
    DateTime? initialStartDate,
    DateTime? initialEndDate,
    required DateTime firstDate,
    required DateTime lastDate,
    required this.onStartDateChanged,
    required this.onEndDateChanged,
    required this.selectableDayPredicate,
    required this.calendarDelegate,
    this.helpText,
    this.errorFormatText,
    this.errorInvalidText,
    this.errorInvalidRangeText,
    this.fieldStartHintText,
    this.fieldEndHintText,
    this.fieldStartLabelText,
    this.fieldEndLabelText,
    this.autofocus = false,
    this.autovalidate = false,
    this.keyboardType = TextInputType.datetime,
  }) : initialStartDate = initialStartDate == null
           ? null
           : calendarDelegate.dateOnly(initialStartDate),
       initialEndDate = initialEndDate == null
           ? null
           : calendarDelegate.dateOnly(initialEndDate),
       firstDate = calendarDelegate.dateOnly(firstDate),
       lastDate = calendarDelegate.dateOnly(lastDate);

  /// The [DateTime] that represents the start of the initial date range selection.
  final DateTime? initialStartDate;

  /// The [DateTime] that represents the end of the initial date range selection.
  final DateTime? initialEndDate;

  /// The earliest allowable [DateTime] that the user can select.
  final DateTime firstDate;

  /// The latest allowable [DateTime] that the user can select.
  final DateTime lastDate;

  /// Called when the user changes the start date of the selected range.
  final ValueChanged<DateTime?>? onStartDateChanged;

  /// Called when the user changes the end date of the selected range.
  final ValueChanged<DateTime?>? onEndDateChanged;

  /// The text that is displayed at the top of the header.
  ///
  /// This is used to indicate to the user what they are selecting a date for.
  final String? helpText;

  /// Error text used to indicate the text in a field is not a valid date.
  final String? errorFormatText;

  /// Error text used to indicate the date in a field is not in the valid range
  /// of [firstDate] - [lastDate].
  final String? errorInvalidText;

  /// Error text used to indicate the dates given don't form a valid date
  /// range (i.e. the start date is after the end date).
  final String? errorInvalidRangeText;

  /// Hint text shown when the start date field is empty.
  final String? fieldStartHintText;

  /// Hint text shown when the end date field is empty.
  final String? fieldEndHintText;

  /// Label used for the start date field.
  final String? fieldStartLabelText;

  /// Label used for the end date field.
  final String? fieldEndLabelText;

  /// {@macro flutter.widgets.editableText.autofocus}
  final bool autofocus;

  /// If true, the date fields will validate and update their error text
  /// immediately after every change. Otherwise, you must call
  /// [_InputDateRangePickerState.validate] to validate.
  final bool autovalidate;

  /// {@macro material_ui.datePickerDialog}
  final TextInputType keyboardType;

  final SelectableDayForRangePredicate? selectableDayPredicate;

  /// {@macro material_ui.calendar_date_picker.calendarDelegate}
  final CalendarDelegate<DateTime> calendarDelegate;

  @override
  _InputDateRangePickerState createState() => _InputDateRangePickerState();
}

/// The current state of an [_InputDateRangePicker]. Can be used to
/// [validate] the date field entries.
class _InputDateRangePickerState extends State<_InputDateRangePicker> {
  late String _startInputText;
  late String _endInputText;
  DateTime? _startDate;
  DateTime? _endDate;
  late TextEditingController _startController;
  late TextEditingController _endController;
  String? _startErrorText;
  String? _endErrorText;
  bool _autoSelected = false;

  @override
  void initState() {
    super.initState();
    _startDate = widget.initialStartDate;
    _startController = TextEditingController();
    _endDate = widget.initialEndDate;
    _endController = TextEditingController();
  }

  @override
  void dispose() {
    _startController.dispose();
    _endController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );
    if (_startDate != null) {
      _startInputText = widget.calendarDelegate.formatCompactDate(
        _startDate!,
        localizations,
      );
      final bool selectText = widget.autofocus && !_autoSelected;
      _updateController(_startController, _startInputText, selectText);
      _autoSelected = selectText;
    }

    if (_endDate != null) {
      _endInputText = widget.calendarDelegate.formatCompactDate(
        _endDate!,
        localizations,
      );
      _updateController(_endController, _endInputText, false);
    }
  }

  /// Validates that the text in the start and end fields represent a valid
  /// date range.
  ///
  /// Will return true if the range is valid. If not, it will
  /// return false and display an appropriate error message under one of the
  /// text fields.
  bool validate() {
    String? startError = _validateDate(_startDate);
    final String? endError = _validateDate(_endDate);
    if (startError == null && endError == null) {
      if (_startDate!.isAfter(_endDate!)) {
        startError =
            widget.errorInvalidRangeText ??
            MaterialLocalizations.of(context).invalidDateRangeLabel;
      }
    }
    setState(() {
      _startErrorText = startError;
      _endErrorText = endError;
    });
    return startError == null && endError == null;
  }

  DateTime? _parseDate(String? text) {
    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );
    return widget.calendarDelegate.parseCompactDate(text, localizations);
  }

  String? _validateDate(DateTime? date) {
    if (date == null) {
      return widget.errorFormatText ??
          MaterialLocalizations.of(context).invalidDateFormatLabel;
    } else if (!_isDaySelectable(date)) {
      return widget.errorInvalidText ??
          MaterialLocalizations.of(context).dateOutOfRangeLabel;
    }
    return null;
  }

  bool _isDaySelectable(DateTime day) {
    if (day.isBefore(widget.firstDate) || day.isAfter(widget.lastDate)) {
      return false;
    }
    if (widget.selectableDayPredicate == null) {
      return true;
    }
    return widget.selectableDayPredicate!(day, _startDate, _endDate);
  }

  void _updateController(
    TextEditingController controller,
    String text,
    bool selectText,
  ) {
    TextEditingValue textEditingValue = controller.value.copyWith(text: text);
    if (selectText) {
      textEditingValue = textEditingValue.copyWith(
        selection: TextSelection(baseOffset: 0, extentOffset: text.length),
      );
    }
    controller.value = textEditingValue;
  }

  void _handleStartChanged(String text) {
    setState(() {
      _startInputText = text;
      _startDate = _parseDate(text);
      widget.onStartDateChanged?.call(_startDate);
    });
    if (widget.autovalidate) {
      validate();
    }
  }

  void _handleEndChanged(String text) {
    setState(() {
      _endInputText = text;
      _endDate = _parseDate(text);
      widget.onEndDateChanged?.call(_endDate);
    });
    if (widget.autovalidate) {
      validate();
    }
  }

  @override
  Widget build(BuildContext context) {
    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: SDGATextField(
            controller: _startController,
            decoration: SDGAInputDecoration(
              hintText:
                  widget.fieldStartHintText ??
                  widget.calendarDelegate.dateHelpText(localizations),
              labelText:
                  widget.fieldStartLabelText ??
                  localizations.dateRangeStartLabel,
              errorText: _startErrorText,
            ),
            keyboardType: widget.keyboardType,
            onChanged: _handleStartChanged,
            autofocus: widget.autofocus,
            inputFormatters: widget.calendarDelegate.keyboardInputFormatters(
              localizations,
            ),
          ),
        ),
        const SizedBox(width: SDGANumbers.spacingMD),
        Expanded(
          child: SDGATextField(
            controller: _endController,
            decoration: SDGAInputDecoration(
              hintText:
                  widget.fieldEndHintText ??
                  widget.calendarDelegate.dateHelpText(localizations),
              labelText:
                  widget.fieldEndLabelText ?? localizations.dateRangeEndLabel,
              errorText: _endErrorText,
            ),
            keyboardType: widget.keyboardType,
            onChanged: _handleEndChanged,
            inputFormatters: widget.calendarDelegate.keyboardInputFormatters(
              localizations,
            ),
          ),
        ),
      ],
    );
  }
}
