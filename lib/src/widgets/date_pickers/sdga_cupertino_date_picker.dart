// Derived from cupertino_ui 1.1.8: `CupertinoDatePicker`
// (lib/src/date_picker.dart).

import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:sdga_design_system/src/src.dart';
import 'package:sdga_design_system/src/shared/digits.dart';

// Values derived from https://developer.apple.com/design/resources/ and on iOS
// simulators with "Debug View Hierarchy".
const double _kItemExtent = 32.0;
const double _kDatePickerPadSize = 12.0;
// The density of a date picker is different from a generic picker.
// Eyeballed from iOS.
const double _kSqueeze = 1.25;

TextStyle _themeTextStyle(BuildContext context, {bool isValid = true}) {
  const TextStyle style = SDGATextStyles.textExtraLargeRegular;
  final SDGAColorScheme colors = SDGAColorScheme.of(context);
  return isValid
      ? style.copyWith(color: colors.texts.defaultColor)
      : style.copyWith(color: colors.globals.textDefaultDisabled);
}

void _animateColumnControllerToItem(
  FixedExtentScrollController controller,
  int targetItem,
) {
  controller.animateToItem(
    targetItem,
    curve: Curves.easeInOut,
    duration: const Duration(milliseconds: 200),
  );
}

const Widget _startSelectionOverlay =
    SDGACupertinoPickerDefaultSelectionOverlay(capEndEdge: false);
const Widget _centerSelectionOverlay =
    SDGACupertinoPickerDefaultSelectionOverlay(
      capStartEdge: false,
      capEndEdge: false,
    );
const Widget _endSelectionOverlay = SDGACupertinoPickerDefaultSelectionOverlay(
  capStartEdge: false,
);

typedef _ColumnBuilder = Widget Function(
  TransitionBuilder itemPositioningBuilder,
  Widget? selectionOverlay,
);

// Lays out the date picker based on how much space each single column needs.
//
// Each column is a child of this delegate, indexed from 0 to number of columns - 1.
// Each column will be padded horizontally by 12.0 both left and right.
//
// The picker will use the full available width.
// For dateAndTime mode: the date column gets remaining width after time columns.
// For other modes: the leftmost and rightmost columns share remaining width equally.
// When useMinimalWidth is true, columns only take their natural width.
class _DatePickerLayoutDelegate extends MultiChildLayoutDelegate {
  _DatePickerLayoutDelegate({
    required this.columnWidths,
    required this.textDirectionFactor,
    this.dateColumnIndex,
    this.expandFirstAndLast = false,
    this.useMinimalWidth = false,
  });

  // The list containing widths of all columns.
  final List<double> columnWidths;

  // textDirectionFactor is 1 if text is written left to right, and -1 if right to left.
  final int textDirectionFactor;

  // The index of the date column in dateAndTime mode. If null, uses default behavior.
  final int? dateColumnIndex;

  // Whether to expand first and last columns or not
  final bool expandFirstAndLast;

  // Whether columns should only take their minimal width
  final bool useMinimalWidth;
  @override
  void performLayout(Size size) {
    final int count = columnWidths.length;
    if (count == 0) return;

    final List<double> finalWidths = List<double>.filled(count, 0.0);

    final List<double> naturalWidths = List<double>.generate(count, (i) {
      double w = columnWidths[i] + _kDatePickerPadSize * 2;
      return w;
    });

    // PRIORITY: useMinimalWidth overrides all other layout conditions
    if (useMinimalWidth) {
      // Columns only take their natural width
      for (int i = 0; i < count; i++) {
        finalWidths[i] = naturalWidths[i];
      }
    } else {
      // Original layout logic when useMinimalWidth is false
      final double totalWidth = size.width;

      if (dateColumnIndex != null) {
        // SCENARIO 1: Date column takes all remaining space
        double othersWidth = 0.0;
        for (int i = 0; i < count; i++) {
          if (i != dateColumnIndex) {
            finalWidths[i] = naturalWidths[i];
            othersWidth += finalWidths[i];
          }
        }
        finalWidths[dateColumnIndex!] = math.max(
          naturalWidths[dateColumnIndex!],
          totalWidth - othersWidth,
        );
      } else if (expandFirstAndLast) {
        // SCENARIO 2: Inner columns get min width, ends share the remainder
        double innerWidth = 0.0;
        for (int i = 1; i < count - 1; i++) {
          finalWidths[i] = naturalWidths[i];
          innerWidth += finalWidths[i];
        }

        double remainingForEnds = math.max(0.0, totalWidth - innerWidth);
        double endWidth = remainingForEnds / 2;

        // Ensure the ends are at least as wide as their natural content
        finalWidths[0] = math.max(naturalWidths[0], endWidth);
        finalWidths[count - 1] = math.max(naturalWidths[count - 1], endWidth);
      } else {
        // SCENARIO 3: Equal share distribution
        double equalWidth = totalWidth / count;
        for (int i = 0; i < count; i++) {
          finalWidths[i] = math.max(equalWidth, naturalWidths[i]);
        }
      }
    }

    // Position and Layout
    double currentHorizontalOffset = 0.0;
    for (int i = 0; i < count; i++) {
      final int index = textDirectionFactor == 1 ? i : count - i - 1;
      final double childWidth = finalWidths[index];

      layoutChild(
        index,
        BoxConstraints.tight(Size(math.max(0.0, childWidth), size.height)),
      );
      positionChild(index, Offset(currentHorizontalOffset, 0.0));

      currentHorizontalOffset += childWidth;
    }
  }

  @override
  bool shouldRelayout(_DatePickerLayoutDelegate oldDelegate) {
    return columnWidths != oldDelegate.columnWidths ||
        textDirectionFactor != oldDelegate.textDirectionFactor ||
        dateColumnIndex != oldDelegate.dateColumnIndex ||
        expandFirstAndLast != oldDelegate.expandFirstAndLast ||
        useMinimalWidth != oldDelegate.useMinimalWidth;
  }
}

// Different types of column in CupertinoDatePicker.
enum _PickerColumnType {
  // Day of month column in date mode.
  dayOfMonth,
  // Month column in date mode.
  month,
  // Year column in date mode.
  year,
  // Medium date column in dateAndTime mode.
  date,
  // Hour column in time and dateAndTime mode.
  hour,
  // minute column in time and dateAndTime mode.
  minute,
  // AM/PM column in time and dateAndTime mode.
  dayPeriod,
  // Time separator column in time and dateAndTime mode.
  timeSeparator,
}

/// An SDGA date picker widget following the SDGA design system.
///
/// The [SDGACupertinoDatePicker] is a customized adaptation of Flutter's
/// [CupertinoDatePicker] that integrates with the SDGA design system. It uses
/// SDGA colors, typography, and interactive styles while maintaining iOS-style
/// date/time selection interactions.
///
/// ## Modes
///
/// The picker supports multiple selection modes via [CupertinoDatePickerMode]:
///
/// * **Date mode**: Select a date (year, month, day)
/// * **Time mode**: Select a time (hours, minutes, optional AM/PM)
/// * **Date and time mode**: Select both date and time together
/// * **Month and year mode**: Select month and year only
///
/// ## Examples
///
/// Basic date picker in date mode:
///
/// ```dart
/// SDGACupertinoDatePicker(
///   mode: CupertinoDatePickerMode.date,
///   onDateTimeChanged: (DateTime newDateTime) {
///     setState(() => selectedDate = newDateTime);
///   },
/// )
/// ```
///
/// Date and time picker with constraints:
///
/// ```dart
/// SDGACupertinoDatePicker(
///   mode: CupertinoDatePickerMode.dateAndTime,
///   onDateTimeChanged: (DateTime newDateTime) {
///     setState(() => selectedDateTime = newDateTime);
///   },
///   minimumDate: DateTime(2020, 1, 1),
///   maximumDate: DateTime(2030, 12, 31),
/// )
/// ```
///
/// Time picker in 24-hour format:
///
/// ```dart
/// SDGACupertinoDatePicker(
///   mode: CupertinoDatePickerMode.time,
///   onDateTimeChanged: (DateTime newDateTime) {
///     setState(() => selectedTime = newDateTime);
///   },
///   use24hFormat: true,
/// )
/// ```
///
/// ## Column Layout
///
/// The picker displays its columns in an order based on locale and internationalization.
/// The [dateOrder] property can override the default locale-based ordering.
///
/// Example layouts:
/// * US-English: `| July | 13 | 2012 |`
/// * Vietnamese: `| 13 | Tháng 7 | 2012 |`
///
/// ## Integration with Modal
///
/// Typically used with [showSDGAModal] to display at the bottom
/// of the screen with an overlay:
///
/// ```dart
/// showSDGAModal(
///   context: context,
///   builder: (context, _) => Container(
///     height: 216,
///     child: SDGACupertinoDatePicker(
///       mode: CupertinoDatePickerMode.date,
///       onDateTimeChanged: (DateTime newDateTime) {},
///     ),
///   ),
/// )
/// ```
///
/// ## Styling and Theming
///
/// The picker automatically adapts to the SDGA color scheme and typography
/// from the current theme context. Invalid or disabled dates/times appear
/// grayed out to indicate they cannot be selected.
///
/// See also:
///
///  * [SDGACupertinoTimerPicker], which provides the SDGA countdown timer picker.
///  * [SDGACupertinoPicker], which provides the foundational spinner widget.
///  * [CupertinoDatePicker], the Flutter base class that this widget adapts.
///  * [showSDGAModal], for displaying the picker in a modal.
class SDGACupertinoDatePicker extends StatefulWidget {
  /// Creates an SDGA date picker widget.
  ///
  /// The picker provides flexible date and time selection with SDGA styling.
  /// The [onDateTimeChanged] callback is required to handle selection changes.
  ///
  /// The [mode] parameter controls which date/time components are displayed, this value cannot change after the widget is built.
  SDGACupertinoDatePicker({
    super.key,
    this.mode = CupertinoDatePickerMode.dateAndTime,
    required this.onDateTimeChanged,
    DateTime? initialDateTime,
    this.minimumDate,
    this.maximumDate,
    this.minimumYear = 1,
    this.maximumYear,
    this.minuteInterval = 1,
    this.use24hFormat = false,
    this.dateOrder,
    this.showDayOfWeek = false,
    this.showTimeSeparator = false,
    this.itemExtent = _kItemExtent,
    this.selectableDayPredicate,
    this.changeReportingBehavior = ChangeReportingBehavior.onScrollUpdate,
    this.useMinimalColumnWidth = false,
    this.useArabicNumerals = false,
  }) : initialDateTime = initialDateTime ?? DateTime.now(),
       assert(itemExtent > 0, 'item extent should be greater than 0'),
       assert(
         minuteInterval > 0 && 60 % minuteInterval == 0,
         'minute interval is not a positive integer factor of 60',
       ),
       assert(
         mode != CupertinoDatePickerMode.dateAndTime ||
             minimumDate == null ||
             !(initialDateTime ?? DateTime.now()).isBefore(minimumDate),
         'initial date is before minimum date',
       ),
       assert(
         mode != CupertinoDatePickerMode.dateAndTime ||
             maximumDate == null ||
             !(initialDateTime ?? DateTime.now()).isAfter(maximumDate),
         'initial date is after maximum date',
       ),
       assert(
         (mode != CupertinoDatePickerMode.date &&
                 mode != CupertinoDatePickerMode.monthYear) ||
             (minimumYear >= 1 &&
                 (initialDateTime ?? DateTime.now()).year >= minimumYear),
         'initial year is not greater than minimum year, or minimum year is not positive',
       ),
       assert(
         (mode != CupertinoDatePickerMode.date &&
                 mode != CupertinoDatePickerMode.monthYear) ||
             maximumYear == null ||
             (initialDateTime ?? DateTime.now()).year <= maximumYear,
         'initial year is not smaller than maximum year',
       ),
       assert(
         (mode != CupertinoDatePickerMode.date &&
                 mode != CupertinoDatePickerMode.monthYear) ||
             minimumDate == null ||
             !minimumDate.isAfter(initialDateTime ?? DateTime.now()),
         'initial date ${initialDateTime ?? DateTime.now()} is not greater than or equal to minimumDate $minimumDate',
       ),
       assert(
         (mode != CupertinoDatePickerMode.date &&
                 mode != CupertinoDatePickerMode.monthYear) ||
             maximumDate == null ||
             !maximumDate.isBefore(initialDateTime ?? DateTime.now()),
         'initial date ${initialDateTime ?? DateTime.now()} is not less than or equal to maximumDate $maximumDate',
       ),
       assert(
         (mode == CupertinoDatePickerMode.date) || !showDayOfWeek,
         'showDayOfWeek is only supported in date mode',
       ),
       assert(
         (initialDateTime ?? DateTime.now()).minute % minuteInterval == 0,
         'initial minute is not divisible by minute interval',
       ),
       assert(
         !showTimeSeparator ||
             mode == CupertinoDatePickerMode.dateAndTime ||
             mode == CupertinoDatePickerMode.time,
         'showTimeSeparator is only supported in time or dateAndTime modes',
       ),
       assert(
         selectableDayPredicate == null ||
             initialDateTime == null ||
             selectableDayPredicate(initialDateTime),
         '$initialDateTime must satisfy provided selectableDayPredicate.',
       );

  /// The picker mode determining what can be selected.
  ///
  /// The mode controls which date/time components are displayed and selectable.
  /// Value cannot change after the widget is built.
  ///
  /// Defaults to [CupertinoDatePickerMode.dateAndTime].
  final CupertinoDatePickerMode mode;

  /// The initial date and time displayed in the picker.
  ///
  /// Defaults to the current date and time. Must conform to constraints imposed
  /// by [minimumDate], [maximumDate], [minimumYear], and [maximumYear].
  ///
  /// **Note:** Changing this value after the initial build will not update the
  /// picker's selection. The picker maintains its own selection state.
  final DateTime initialDateTime;

  /// The earliest date the user can select.
  ///
  /// When non-null, dates before this are displayed as grayed out but remain
  /// scrollable. The picker automatically snaps to this date when released.
  ///
  /// In [CupertinoDatePickerMode.time] mode, this should typically be on the
  /// same date as [initialDateTime] to constrain time selection only.
  ///
  /// Defaults to null, which allows selecting any date in the past.
  final DateTime? minimumDate;

  /// The latest date the user can select.
  ///
  /// When non-null, dates after this are displayed as grayed out but remain
  /// scrollable. The picker automatically snaps to this date when released.
  ///
  /// In [CupertinoDatePickerMode.time] mode, this should typically be on the
  /// same date as [initialDateTime] to constrain time selection only.
  ///
  /// Defaults to null, which allows selecting any date in the future.
  final DateTime? maximumDate;

  /// The earliest selectable year in date/month-year modes.
  ///
  /// Only used when mode is [CupertinoDatePickerMode.date] or
  /// [CupertinoDatePickerMode.monthYear].
  ///
  /// Defaults to 1.
  final int minimumYear;

  /// The latest selectable year in date/month-year modes.
  ///
  /// When null, no upper year limit is enforced. Only used in
  /// [CupertinoDatePickerMode.date] and [CupertinoDatePickerMode.monthYear] modes.
  ///
  /// Defaults to null.
  final int? maximumYear;

  /// The minute granularity for time selection.
  ///
  /// Controls how many minutes apart each selectable minute option is. Must be
  /// a positive integer that divides 60 evenly (1, 2, 3, 4, 5, 6, 10, 12, 15, 20, 30, 60).
  ///
  /// For example, 5 allows selecting minutes 0, 5, 10, 15, etc.
  ///
  /// Defaults to 1 (every minute selectable).
  final int minuteInterval;

  /// Whether to display time in 24-hour format.
  ///
  /// When false (default), uses 12-hour format with AM/PM selector.
  /// Only applies in [CupertinoDatePickerMode.time] and
  /// [CupertinoDatePickerMode.dateAndTime] modes.
  ///
  /// Defaults to false.
  final bool use24hFormat;

  /// The order of date columns in date-related modes.
  ///
  /// Determines the left-to-right arrangement of day, month, and year columns.
  /// When null, uses the locale's default ordering.
  ///
  /// In [CupertinoDatePickerMode.monthYear] mode, both [DatePickerDateOrder.dmy]
  /// and [DatePickerDateOrder.mdy] result in month|year order.
  ///
  /// Defaults to null (locale-dependent).
  final DatePickerDateOrder? dateOrder;

  /// Called when the user selects a new date or time.
  ///
  /// The selected [DateTime] is only reported if it's within the valid range
  /// (between [minimumDate] and [maximumDate]) and passes the
  /// [selectableDayPredicate] check (if specified).
  ///
  /// The timing of this callback depends on [changeReportingBehavior]:
  /// - [ChangeReportingBehavior.onScrollUpdate]: Called during scrolling
  /// - [ChangeReportingBehavior.onScrollEnd]: Called only when scrolling stops
  final ValueChanged<DateTime> onDateTimeChanged;

  /// Whether to display the day of week in date mode.
  ///
  /// When true, shows the day of the week (Monday, Tuesday, etc.) alongside
  /// the day of the month in the day picker column.
  ///
  /// Only applies in [CupertinoDatePickerMode.date] mode.
  ///
  /// Defaults to false.
  final bool showDayOfWeek;

  /// Whether to display a colon separator between hour and minute columns.
  ///
  /// When true, shows a ":" column between the hour and minute columns for
  /// better readability.
  ///
  /// Only applies in [CupertinoDatePickerMode.time] and
  /// [CupertinoDatePickerMode.dateAndTime] modes. Throws an assertion error
  /// if set to true in date-only or month-year modes.
  ///
  /// Defaults to false.
  final bool showTimeSeparator;

  /// Predicate function to control which days are selectable.
  ///
  /// If provided, this function is called for each day in the date picker.
  /// Days where this returns false are displayed grayed out and cannot be selected.
  ///
  /// Only applies in date-based picker modes.
  ///
  /// Defaults to null (all days within date constraints are selectable).
  final SelectableDayPredicate? selectableDayPredicate;

  /// The height of each item in the picker columns.
  ///
  /// Controls the vertical spacing and touch target size of each row.
  /// Larger values make items taller and easier to interact with.
  ///
  /// Must be greater than zero.
  ///
  /// Defaults to 32 pixels.
  final double itemExtent;

  /// When the [onDateTimeChanged] callback is invoked during scrolling.
  ///
  /// [ChangeReportingBehavior.onScrollUpdate]: Callback fires as the user scrolls
  ///
  /// [ChangeReportingBehavior.onScrollEnd]: Callback fires only when scrolling stops
  ///
  /// Defaults to [ChangeReportingBehavior.onScrollUpdate].
  final ChangeReportingBehavior changeReportingBehavior;

  /// Whether columns take only the space they need.
  ///
  /// When true, each column only takes as much width as its content requires,
  /// creating a compact layout. When false (default), columns expand to share
  /// available width equally (or based on content requirements).
  ///
  /// Useful for compact or space-constrained layouts.
  ///
  /// Defaults to false.
  final bool useMinimalColumnWidth;

  /// Whether the wheels show Eastern Arabic digits (`٠`-`٩`) rather than
  /// Western digits (`0`-`9`), whatever the app's locale.
  ///
  /// Defaults to false: the days, years, hours and minutes use Western
  /// digits even under an Arabic locale, whose [CupertinoLocalizations]
  /// write Eastern Arabic digits. Month and day names still follow the
  /// locale. Like `SDGAGregorianCalendarDelegate.useArabicNumerals`.
  final bool useArabicNumerals;

  /// [text] with the digits [useArabicNumerals] asks for.
  String _digits(String text) => dateDigits(text, eastern: useArabicNumerals);

  @override
  State<StatefulWidget> createState() {
    // ignore: no_logic_in_create_state, https://github.com/flutter/flutter/issues/70499
    return switch (mode) {
      // The `time` mode and `dateAndTime` mode of the picker share the time
      // columns, so they are placed together to one state.
      // The `date` mode has different children and is implemented in a different
      // state.
      CupertinoDatePickerMode.time => _SDGACupertinoDatePickerDateTimeState(),
      CupertinoDatePickerMode.dateAndTime =>
        _SDGACupertinoDatePickerDateTimeState(),
      CupertinoDatePickerMode.date => _SDGACupertinoDatePickerDateState(
        dateOrder: dateOrder,
      ),
      CupertinoDatePickerMode.monthYear =>
        _SDGACupertinoDatePickerMonthYearState(dateOrder: dateOrder),
    };
  }

  // Estimate the minimum width that each column needs to layout its content.
  static double _getColumnWidth(
    _PickerColumnType columnType,
    CupertinoLocalizations localizations,
    BuildContext context,
    bool showDayOfWeek, {
    bool standaloneMonth = false,
    required String Function(String text) digits,
  }) {
    final List<String> longTexts = <String>[];

    switch (columnType) {
      case _PickerColumnType.date:
        for (int i = 1; i <= 12; i++) {
          final String date = digits(
            localizations.datePickerMediumDate(DateTime(2018, i, 25)),
          );
          longTexts.add(date);
        }
      case _PickerColumnType.hour:
        for (int i = 0; i < 24; i++) {
          final String hour = digits(localizations.datePickerHour(i));
          longTexts.add(hour);
        }
      case _PickerColumnType.minute:
        for (int i = 0; i < 60; i++) {
          final String minute = digits(localizations.datePickerMinute(i));
          longTexts.add(minute);
        }
      case _PickerColumnType.dayPeriod:
        longTexts.add(localizations.anteMeridiemAbbreviation);
        longTexts.add(localizations.postMeridiemAbbreviation);
      case _PickerColumnType.dayOfMonth:
        int longestDayOfMonth = 1;
        for (int i = 1; i <= 31; i++) {
          final String dayOfMonth = digits(
            localizations.datePickerDayOfMonth(i),
          );
          longTexts.add(dayOfMonth);
          longestDayOfMonth = i;
        }
        if (showDayOfWeek) {
          for (int wd = 1; wd < DateTime.daysPerWeek; wd++) {
            final String dayOfMonth = digits(
              localizations.datePickerDayOfMonth(longestDayOfMonth, wd),
            );
            longTexts.add(dayOfMonth);
          }
        }
      case _PickerColumnType.month:
        for (int i = 1; i <= 12; i++) {
          final String month = standaloneMonth
              ? localizations.datePickerStandaloneMonth(i)
              : localizations.datePickerMonth(i);
          longTexts.add(month);
        }
      case _PickerColumnType.year:
        longTexts.add(digits(localizations.datePickerYear(2018)));
      case _PickerColumnType.timeSeparator:
        longTexts.add(':');
    }

    assert(
      longTexts.isNotEmpty && longTexts.every((String text) => text.isNotEmpty),
      'column type is not appropriate',
    );

    return getColumnWidth(texts: longTexts, context: context);
  }

  /// Returns the width of column in the picker.
  ///
  /// This method is intended for testing only. It calculates the width of the
  /// widest column in the picker based on the provided list of texts and the
  /// given [BuildContext].
  @visibleForTesting
  static double getColumnWidth({
    required List<String> texts,
    required BuildContext context,
    TextStyle? textStyle,
  }) {
    return texts
        .map(
          (String text) => TextPainter.computeMaxIntrinsicWidth(
            text: TextSpan(
              style: textStyle ?? _themeTextStyle(context),
              text: text,
            ),
            textDirection: Directionality.of(context),
          ),
        )
        .reduce(math.max);
  }
}

class _SDGACupertinoDatePickerDateTimeState
    extends State<SDGACupertinoDatePicker> {
  late int textDirectionFactor;
  late CupertinoLocalizations localizations;

  // Alignment based on text direction. The variable name is self descriptive,
  // however, when text direction is rtl, alignment is reversed.
  late Alignment alignCenterLeft;
  late Alignment alignCenterRight;

  // Read this out when the state is initially created. Changes in initialDateTime
  // in the widget after first build is ignored.
  late DateTime initialDateTime;

  // The difference in days between the initial date and the currently selected date.
  // 0 if the current mode does not involve a date.
  int get selectedDayFromInitial {
    switch (widget.mode) {
      case CupertinoDatePickerMode.dateAndTime:
        return dateController.hasClients ? dateController.selectedItem : 0;
      case CupertinoDatePickerMode.time:
        return 0;
      case CupertinoDatePickerMode.date:
      case CupertinoDatePickerMode.monthYear:
        break;
    }
    assert(
      false,
      '$runtimeType is only meant for dateAndTime mode or time mode',
    );
    return 0;
  }

  // The controller of the date column.
  late FixedExtentScrollController dateController;

  // The current selection of the hour picker. Values range from 0 to 23.
  int get selectedHour => _selectedHour(selectedAmPm, _selectedHourIndex);
  int get _selectedHourIndex => hourController.hasClients
      ? hourController.selectedItem % 24
      : initialDateTime.hour;
  // Calculates the selected hour given the selected indices of the hour picker
  // and the meridiem picker.
  int _selectedHour(int selectedAmPm, int selectedHour) {
    return _isHourRegionFlipped(selectedAmPm)
        ? (selectedHour + 12) % 24
        : selectedHour;
  }

  // The controller of the hour column.
  late FixedExtentScrollController hourController;

  // The current selection of the minute picker. Values range from 0 to 59.
  int get selectedMinute {
    return minuteController.hasClients
        ? minuteController.selectedItem * widget.minuteInterval % 60
        : initialDateTime.minute;
  }

  // The controller of the minute column.
  late FixedExtentScrollController minuteController;

  // Whether the current meridiem selection is AM or PM.
  //
  // We can't use the selectedItem of meridiemController as the source of truth
  // because the meridiem picker can be scrolled **animatedly** by the hour picker
  // (e.g. if you scroll from 12 to 1 in 12h format), but the meridiem change
  // should take effect immediately, **before** the animation finishes.
  late int selectedAmPm;
  // Whether the physical-region-to-meridiem mapping is flipped.
  bool get isHourRegionFlipped => _isHourRegionFlipped(selectedAmPm);
  bool _isHourRegionFlipped(int selectedAmPm) => selectedAmPm != meridiemRegion;
  // The index of the 12-hour region the hour picker is currently in.
  //
  // Used to determine whether the meridiemController should start animating.
  // Valid values are 0 and 1.
  //
  // The AM/PM correspondence of the two regions flips when the meridiem picker
  // scrolls. This variable is to keep track of the selected "physical"
  // (meridiem picker invariant) region of the hour picker. The "physical" region
  // of an item of index `i` is `i ~/ 12`.
  late int meridiemRegion;
  // The current selection of the AM/PM picker.
  //
  // - 0 means AM
  // - 1 means PM
  late FixedExtentScrollController meridiemController;

  bool isDatePickerScrolling = false;
  bool isHourPickerScrolling = false;
  bool isMinutePickerScrolling = false;
  bool isMeridiemPickerScrolling = false;

  bool get isScrolling {
    return isDatePickerScrolling ||
        isHourPickerScrolling ||
        isMinutePickerScrolling ||
        isMeridiemPickerScrolling;
  }

  // The estimated width of columns.
  final Map<int, double> estimatedColumnWidths = <int, double>{};

  @override
  void initState() {
    super.initState();
    initialDateTime = widget.initialDateTime;

    // Initially each of the "physical" regions is mapped to the meridiem region
    // with the same number, e.g., the first 12 items are mapped to the first 12
    // hours of a day. Such mapping is flipped when the meridiem picker is scrolled
    // by the user, the first 12 items are mapped to the last 12 hours of a day.
    selectedAmPm = initialDateTime.hour ~/ 12;
    meridiemRegion = selectedAmPm;

    meridiemController = FixedExtentScrollController(initialItem: selectedAmPm);
    hourController = FixedExtentScrollController(
      initialItem: initialDateTime.hour,
    );
    minuteController = FixedExtentScrollController(
      initialItem: initialDateTime.minute ~/ widget.minuteInterval,
    );
    dateController = FixedExtentScrollController();

    PaintingBinding.instance.systemFonts.addListener(_handleSystemFontsChange);
  }

  void _handleSystemFontsChange() {
    setState(() {
      // System fonts change might cause the text layout width to change.
      // Clears cached width to ensure that they get recalculated with the
      // new system fonts.
      estimatedColumnWidths.clear();
    });
  }

  @override
  void dispose() {
    dateController.dispose();
    hourController.dispose();
    minuteController.dispose();
    meridiemController.dispose();

    PaintingBinding.instance.systemFonts.removeListener(
      _handleSystemFontsChange,
    );
    super.dispose();
  }

  @override
  void didUpdateWidget(SDGACupertinoDatePicker oldWidget) {
    super.didUpdateWidget(oldWidget);

    assert(
      oldWidget.mode == widget.mode,
      "The $runtimeType's mode cannot change once it's built.",
    );

    if (!widget.use24hFormat && oldWidget.use24hFormat) {
      // Thanks to the physical and meridiem region mapping, the only thing we
      // need to update is the meridiem controller, if it's not previously attached.
      meridiemController.dispose();
      meridiemController = FixedExtentScrollController(
        initialItem: selectedAmPm,
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    textDirectionFactor = Directionality.of(context) == TextDirection.ltr
        ? 1
        : -1;
    localizations = CupertinoLocalizations.of(context);

    alignCenterLeft = textDirectionFactor == 1
        ? Alignment.centerLeft
        : Alignment.centerRight;
    alignCenterRight = textDirectionFactor == 1
        ? Alignment.centerRight
        : Alignment.centerLeft;

    estimatedColumnWidths.clear();
  }

  // Lazily calculate the column width of the column being displayed only.
  double _getEstimatedColumnWidth(_PickerColumnType columnType) {
    estimatedColumnWidths[columnType.index] ??=
        SDGACupertinoDatePicker._getColumnWidth(
          columnType,
          localizations,
          context,
          widget.showDayOfWeek,
          digits: widget._digits,
        );

    return estimatedColumnWidths[columnType.index]!;
  }

  // Gets the current date time of the picker.
  DateTime get selectedDateTime {
    return DateTime(
      initialDateTime.year,
      initialDateTime.month,
      initialDateTime.day + selectedDayFromInitial,
      selectedHour,
      selectedMinute,
    );
  }

  // Only reports datetime change when the date time is valid.
  void _onSelectedItemChange(int index) {
    final bool isDateInvalid =
        (widget.minimumDate?.isAfter(selectedDateTime) ?? false) ||
        (widget.maximumDate?.isBefore(selectedDateTime) ?? false);

    if (isDateInvalid) {
      return;
    } else if (!_isSelectableDate(selectedDateTime)) {
      return;
    }

    widget.onDateTimeChanged(selectedDateTime);
  }

  /// Returns whether the given date is selectable.
  bool _isSelectableDate(DateTime date) {
    return widget.selectableDayPredicate?.call(date) ?? true;
  }

  // Builds the date column. The date is displayed in medium date format (e.g. Fri Aug 31).
  Widget _buildMediumDatePicker(
    TransitionBuilder itemPositioningBuilder,
    Widget? selectionOverlay,
  ) {
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification notification) {
        if (notification is ScrollStartNotification) {
          isDatePickerScrolling = true;
        } else if (notification is ScrollEndNotification) {
          isDatePickerScrolling = false;
          _pickerDidStopScrolling();
        }

        return false;
      },
      child: SDGACupertinoPicker.builder(
        scrollController: dateController,
        itemExtent: widget.itemExtent,
        squeeze: _kSqueeze,
        changeReportingBehavior: widget.changeReportingBehavior,
        onSelectedItemChanged: (int index) {
          _onSelectedItemChange(index);
        },
        itemBuilder: (BuildContext context, int index) {
          final DateTime rangeStart = DateTime(
            initialDateTime.year,
            initialDateTime.month,
            initialDateTime.day + index,
          );

          // Exclusive.
          final DateTime rangeEnd = DateTime(
            initialDateTime.year,
            initialDateTime.month,
            initialDateTime.day + index + 1,
          );

          final DateTime now = DateTime.now();

          if (widget.minimumDate?.isBefore(rangeEnd) == false) {
            return null;
          }
          if (widget.maximumDate?.isAfter(rangeStart) == false) {
            return null;
          }

          final String dateText =
              rangeStart == DateTime(now.year, now.month, now.day)
              ? localizations.todayLabel
              : widget._digits(localizations.datePickerMediumDate(rangeStart));

          final bool isDisabled = !_isSelectableDate(rangeStart);
          final Widget child = itemPositioningBuilder(
            context,
            Text(
              dateText,
              style: _themeTextStyle(context, isValid: !isDisabled),
            ),
          );
          return isDisabled ? ExcludeSemantics(child: child) : child;
        },
        selectionOverlay: selectionOverlay,
      ),
    );
  }

  // With the meridiem picker set to `meridiemIndex`, and the hour picker set to
  // `hourIndex`, is it possible to change the value of the minute picker, so
  // that the resulting date stays in the valid range.
  bool _isValidHour(int meridiemIndex, int hourIndex) {
    final DateTime rangeStart = DateTime(
      initialDateTime.year,
      initialDateTime.month,
      initialDateTime.day + selectedDayFromInitial,
      _selectedHour(meridiemIndex, hourIndex),
    );

    // The end value of the range is exclusive, i.e. [rangeStart, rangeEnd).
    final DateTime rangeEnd = rangeStart.add(const Duration(hours: 1));

    return (widget.minimumDate?.isBefore(rangeEnd) ?? true) &&
        !(widget.maximumDate?.isBefore(rangeStart) ?? false);
  }

  Widget _buildHourPicker(
    TransitionBuilder itemPositioningBuilder,
    Widget? selectionOverlay,
  ) {
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification notification) {
        if (notification is ScrollStartNotification) {
          isHourPickerScrolling = true;
        } else if (notification is ScrollEndNotification) {
          isHourPickerScrolling = false;
          _pickerDidStopScrolling();
        }

        return false;
      },
      child: SDGACupertinoPicker(
        scrollController: hourController,
        itemExtent: widget.itemExtent,
        squeeze: _kSqueeze,
        changeReportingBehavior: widget.changeReportingBehavior,
        onSelectedItemChanged: (int index) {
          final bool regionChanged = meridiemRegion != index ~/ 12;
          final bool debugIsFlipped = isHourRegionFlipped;

          if (regionChanged) {
            meridiemRegion = index ~/ 12;
            selectedAmPm = 1 - selectedAmPm;
          }

          if (!widget.use24hFormat && regionChanged) {
            // Scroll the meridiem column to adjust AM/PM.
            //
            // _onSelectedItemChanged will be called when the animation finishes.
            //
            // Animation values obtained by comparing with iOS version.
            meridiemController.animateToItem(
              selectedAmPm,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          } else {
            _onSelectedItemChange(index);
          }

          assert(debugIsFlipped == isHourRegionFlipped);
        },
        looping: true,
        selectionOverlay: selectionOverlay,
        children: List<Widget>.generate(24, (int index) {
          final int hour = isHourRegionFlipped ? (index + 12) % 24 : index;
          final int displayHour = widget.use24hFormat
              ? hour
              : (hour + 11) % 12 + 1;
          final bool isDisabled = !_isValidHour(selectedAmPm, index);

          final Widget child = itemPositioningBuilder(
            context,
            Text(
              widget._digits(localizations.datePickerHour(displayHour)),
              semanticsLabel: localizations.datePickerHourSemanticsLabel(
                displayHour,
              ),
              style: _themeTextStyle(context, isValid: !isDisabled),
            ),
          );
          return isDisabled ? ExcludeSemantics(child: child) : child;
        }),
      ),
    );
  }

  Widget _buildMinutePicker(
    TransitionBuilder itemPositioningBuilder,
    Widget? selectionOverlay,
  ) {
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification notification) {
        if (notification is ScrollStartNotification) {
          isMinutePickerScrolling = true;
        } else if (notification is ScrollEndNotification) {
          isMinutePickerScrolling = false;
          _pickerDidStopScrolling();
        }

        return false;
      },
      child: SDGACupertinoPicker(
        scrollController: minuteController,
        itemExtent: widget.itemExtent,
        squeeze: _kSqueeze,
        changeReportingBehavior: widget.changeReportingBehavior,
        onSelectedItemChanged: _onSelectedItemChange,
        looping: true,
        selectionOverlay: selectionOverlay,
        children: List<Widget>.generate(60 ~/ widget.minuteInterval, (
          int index,
        ) {
          final int minute = index * widget.minuteInterval;

          final DateTime date = DateTime(
            initialDateTime.year,
            initialDateTime.month,
            initialDateTime.day + selectedDayFromInitial,
            selectedHour,
            minute,
          );

          final bool isInvalidMinute =
              (widget.minimumDate?.isAfter(date) ?? false) ||
              (widget.maximumDate?.isBefore(date) ?? false);

          final Widget child = itemPositioningBuilder(
            context,
            Text(
              widget._digits(localizations.datePickerMinute(minute)),
              semanticsLabel: localizations.datePickerMinuteSemanticsLabel(
                minute,
              ),
              style: _themeTextStyle(context, isValid: !isInvalidMinute),
            ),
          );
          return isInvalidMinute ? ExcludeSemantics(child: child) : child;
        }),
      ),
    );
  }

  Widget _buildAmPmPicker(
    TransitionBuilder itemPositioningBuilder,
    Widget? selectionOverlay,
  ) {
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification notification) {
        if (notification is ScrollStartNotification) {
          isMeridiemPickerScrolling = true;
        } else if (notification is ScrollEndNotification) {
          isMeridiemPickerScrolling = false;
          _pickerDidStopScrolling();
        }

        return false;
      },
      child: SDGACupertinoPicker(
        scrollController: meridiemController,
        itemExtent: widget.itemExtent,
        squeeze: _kSqueeze,
        changeReportingBehavior: widget.changeReportingBehavior,
        onSelectedItemChanged: (int index) {
          selectedAmPm = index;
          assert(selectedAmPm == 0 || selectedAmPm == 1);
          _onSelectedItemChange(index);
        },
        selectionOverlay: selectionOverlay,
        children: List<Widget>.generate(2, (int index) {
          final bool isDisabled = !_isValidHour(index, _selectedHourIndex);
          final Widget child = itemPositioningBuilder(
            context,
            Text(
              index == 0
                  ? localizations.anteMeridiemAbbreviation
                  : localizations.postMeridiemAbbreviation,
              style: _themeTextStyle(context, isValid: !isDisabled),
            ),
          );
          return isDisabled ? ExcludeSemantics(child: child) : child;
        }),
      ),
    );
  }

  // Builds the time separator column.
  Widget _buildTimeSeparatorWidget(
    TransitionBuilder itemPositioningBuilder,
    Widget? selectionOverlay,
  ) {
    return ExcludeSemantics(
      child: SDGACupertinoPicker(
        itemExtent: widget.itemExtent,
        squeeze: _kSqueeze,
        onSelectedItemChanged: (int index) {},
        selectionOverlay: selectionOverlay,
        children: List<Widget>.generate(1, (int index) {
          return itemPositioningBuilder(
            context,
            Text(':', style: _themeTextStyle(context)),
          );
        }),
      ),
    );
  }

  // Scrolls to the first selectable date if the current date is not selectable.
  void _scrollToFirstSelectableDate() {
    if (!_isSelectableDate(selectedDateTime)) {
      const int daysThreshold = 1;
      final DateTime targetDate = selectedDateTime.add(
        const Duration(days: daysThreshold),
      );

      _scrollToDate(
        targetDate,
        selectedDateTime,
        false,
        focusedIndex: dateController.selectedItem + daysThreshold,
      );
    }
  }

  // One or more pickers have just stopped scrolling.
  void _pickerDidStopScrolling() {
    // Call setState to update the greyed out date/hour/minute/meridiem.
    setState(() {});

    if (isScrolling) {
      return;
    }

    // Whenever scrolling lands on an invalid entry, the picker
    // automatically scrolls to a valid one.
    final DateTime selectedDate = selectedDateTime;

    final bool minCheck = widget.minimumDate?.isAfter(selectedDate) ?? false;
    final bool maxCheck = widget.maximumDate?.isBefore(selectedDate) ?? false;

    _scrollToFirstSelectableDate();
    if (minCheck || maxCheck) {
      // We have minCheck === !maxCheck.
      final DateTime targetDate = minCheck
          ? widget.minimumDate!
          : widget.maximumDate!;
      _scrollToDate(targetDate, selectedDate, minCheck);
    }
  }

  void _scrollToDate(
    DateTime newDate,
    DateTime fromDate,
    bool minCheck, {
    int? focusedIndex,
  }) {
    SchedulerBinding.instance.addPostFrameCallback((Duration timestamp) {
      if (fromDate.year != newDate.year ||
          fromDate.month != newDate.month ||
          fromDate.day != newDate.day) {
        _animateColumnControllerToItem(
          dateController,
          focusedIndex ?? selectedDayFromInitial,
        );
      }

      if (fromDate.hour != newDate.hour) {
        final bool needsMeridiemChange =
            !widget.use24hFormat && fromDate.hour ~/ 12 != newDate.hour ~/ 12;
        // In AM/PM mode, the pickers should not scroll all the way to the other hour region.
        if (needsMeridiemChange) {
          _animateColumnControllerToItem(
            meridiemController,
            1 - meridiemController.selectedItem,
          );

          // Keep the target item index in the current 12-h region.
          final int newItem =
              (hourController.selectedItem ~/ 12) * 12 +
              (hourController.selectedItem + newDate.hour - fromDate.hour) % 12;
          _animateColumnControllerToItem(hourController, newItem);
        } else {
          _animateColumnControllerToItem(
            hourController,
            hourController.selectedItem + newDate.hour - fromDate.hour,
          );
        }
      }

      if (fromDate.minute != newDate.minute) {
        final double positionDouble = newDate.minute / widget.minuteInterval;
        final int position = minCheck
            ? positionDouble.ceil()
            : positionDouble.floor();
        _animateColumnControllerToItem(minuteController, position);
      }
    }, debugLabel: 'DatePicker.scrollToDate');
  }

  @override
  Widget build(BuildContext context) {
    // Widths of the columns in this picker, ordered from left to right.
    final List<double> columnWidths = <double>[
      _getEstimatedColumnWidth(_PickerColumnType.hour),
      _getEstimatedColumnWidth(_PickerColumnType.minute),
    ];

    // Swap the hours and minutes if RTL to ensure they are in the correct position.
    final List<_ColumnBuilder> pickerBuilders =
        Directionality.of(context) == TextDirection.rtl
        ? <_ColumnBuilder>[_buildMinutePicker, _buildHourPicker]
        : <_ColumnBuilder>[_buildHourPicker, _buildMinutePicker];

    // Adds time separator column if the picker is showing time separator.
    if (widget.showTimeSeparator) {
      columnWidths.insert(
        1,
        _getEstimatedColumnWidth(_PickerColumnType.timeSeparator),
      );
      pickerBuilders.insert(1, _buildTimeSeparatorWidget);
    }
    // Adds am/pm column if the picker is not using 24h format.
    if (!widget.use24hFormat) {
      switch (localizations.datePickerDateTimeOrder) {
        case DatePickerDateTimeOrder.date_time_dayPeriod:
        case DatePickerDateTimeOrder.time_dayPeriod_date:
          pickerBuilders.add(_buildAmPmPicker);
          columnWidths.add(
            _getEstimatedColumnWidth(_PickerColumnType.dayPeriod),
          );
        case DatePickerDateTimeOrder.date_dayPeriod_time:
        case DatePickerDateTimeOrder.dayPeriod_time_date:
          pickerBuilders.insert(0, _buildAmPmPicker);
          columnWidths.insert(
            0,
            _getEstimatedColumnWidth(_PickerColumnType.dayPeriod),
          );
      }
    }

    // Adds medium date column if the picker's mode is date and time.
    if (widget.mode == CupertinoDatePickerMode.dateAndTime) {
      switch (localizations.datePickerDateTimeOrder) {
        case DatePickerDateTimeOrder.time_dayPeriod_date:
        case DatePickerDateTimeOrder.dayPeriod_time_date:
          pickerBuilders.add(_buildMediumDatePicker);
          columnWidths.add(_getEstimatedColumnWidth(_PickerColumnType.date));
        case DatePickerDateTimeOrder.date_time_dayPeriod:
        case DatePickerDateTimeOrder.date_dayPeriod_time:
          pickerBuilders.insert(0, _buildMediumDatePicker);
          columnWidths.insert(
            0,
            _getEstimatedColumnWidth(_PickerColumnType.date),
          );
      }
    }

    final List<Widget> pickers = <Widget>[];

    for (final (int i, double width) in columnWidths.indexed) {
      final (bool firstColumn, bool lastColumn) = (
        i == 0,
        i == columnWidths.length - 1,
      );
      Widget? selectionOverlay = _centerSelectionOverlay;

      if (firstColumn) {
        selectionOverlay = _startSelectionOverlay;
      } else if (lastColumn) {
        selectionOverlay = _endSelectionOverlay;
      }

      EdgeInsets padding = const EdgeInsets.only(right: _kDatePickerPadSize);
      if (lastColumn) {
        padding = padding.flipped;
      }
      if (textDirectionFactor == -1) {
        padding = padding.flipped;
      }

      pickers.add(
        LayoutId(
          id: i,
          child: pickerBuilders[i]((BuildContext context, Widget? child) {
            late final Widget constrained = ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: width + _kDatePickerPadSize,
              ),
              child: child,
            );

            return Padding(
              padding: padding,
              child: Align(
                alignment:
                    widget.mode == CupertinoDatePickerMode.dateAndTime &&
                        firstColumn
                    ? Alignment.center
                    : lastColumn
                    ? alignCenterLeft
                    : alignCenterRight,
                child: firstColumn || lastColumn ? constrained : child,
              ),
            );
          }, selectionOverlay),
        ),
      );
    }

    // Determine the date column index for dateAndTime mode
    int? dateColumnIndex;
    if (widget.mode == CupertinoDatePickerMode.dateAndTime) {
      // Find which column is the date column
      for (int i = 0; i < pickerBuilders.length; i++) {
        if (pickerBuilders[i] == _buildMediumDatePicker) {
          dateColumnIndex = i;
          break;
        }
      }
    }

    return MediaQuery.withNoTextScaling(
      child: CustomMultiChildLayout(
        delegate: _DatePickerLayoutDelegate(
          columnWidths: columnWidths,
          textDirectionFactor: textDirectionFactor,
          dateColumnIndex: dateColumnIndex,
          expandFirstAndLast: widget.mode == CupertinoDatePickerMode.time,
          useMinimalWidth: widget.useMinimalColumnWidth,
        ),
        children: pickers,
      ),
    );
  }
}

class _SDGACupertinoDatePickerDateState extends State<SDGACupertinoDatePicker> {
  _SDGACupertinoDatePickerDateState({required this.dateOrder});

  final DatePickerDateOrder? dateOrder;

  late int textDirectionFactor;
  late CupertinoLocalizations localizations;

  // Alignment based on text direction. The variable name is self descriptive,
  // however, when text direction is rtl, alignment is reversed.
  late Alignment alignCenterLeft;
  late Alignment alignCenterRight;

  // The currently selected values of the picker.
  late int selectedDay;
  late int selectedMonth;
  late int selectedYear;

  // The controller of the day picker. There are cases where the selected value
  // of the picker is invalid (e.g. February 30th 2018), and this dayController
  // is responsible for jumping to a valid value.
  late FixedExtentScrollController dayController;
  late FixedExtentScrollController monthController;
  late FixedExtentScrollController yearController;

  bool isDayPickerScrolling = false;
  bool isMonthPickerScrolling = false;
  bool isYearPickerScrolling = false;

  bool get isScrolling =>
      isDayPickerScrolling || isMonthPickerScrolling || isYearPickerScrolling;

  // Estimated width of columns.
  Map<int, double> estimatedColumnWidths = <int, double>{};

  @override
  void initState() {
    super.initState();
    selectedDay = widget.initialDateTime.day;
    selectedMonth = widget.initialDateTime.month;
    selectedYear = widget.initialDateTime.year;

    dayController = FixedExtentScrollController(initialItem: selectedDay - 1);
    monthController = FixedExtentScrollController(
      initialItem: selectedMonth - 1,
    );
    yearController = FixedExtentScrollController(initialItem: selectedYear);

    PaintingBinding.instance.systemFonts.addListener(_handleSystemFontsChange);
  }

  void _handleSystemFontsChange() {
    setState(() {
      // System fonts change might cause the text layout width to change.
      _refreshEstimatedColumnWidths();
    });
  }

  @override
  void dispose() {
    dayController.dispose();
    monthController.dispose();
    yearController.dispose();

    PaintingBinding.instance.systemFonts.removeListener(
      _handleSystemFontsChange,
    );
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    textDirectionFactor = Directionality.of(context) == TextDirection.ltr
        ? 1
        : -1;
    localizations = CupertinoLocalizations.of(context);

    alignCenterLeft = textDirectionFactor == 1
        ? Alignment.centerLeft
        : Alignment.centerRight;
    alignCenterRight = textDirectionFactor == 1
        ? Alignment.centerRight
        : Alignment.centerLeft;

    _refreshEstimatedColumnWidths();
  }

  void _refreshEstimatedColumnWidths() {
    estimatedColumnWidths[_PickerColumnType.dayOfMonth.index] =
        SDGACupertinoDatePicker._getColumnWidth(
          _PickerColumnType.dayOfMonth,
          localizations,
          context,
          widget.showDayOfWeek,
          digits: widget._digits,
        );
    estimatedColumnWidths[_PickerColumnType.month.index] =
        SDGACupertinoDatePicker._getColumnWidth(
          _PickerColumnType.month,
          localizations,
          context,
          widget.showDayOfWeek,
          digits: widget._digits,
        );
    estimatedColumnWidths[_PickerColumnType.year.index] =
        SDGACupertinoDatePicker._getColumnWidth(
          _PickerColumnType.year,
          localizations,
          context,
          widget.showDayOfWeek,
          digits: widget._digits,
        );
  }

  // The DateTime of the last day of a given month in a given year.
  // Let `DateTime` handle the year/month overflow.
  DateTime _lastDayInMonth(int year, int month) => DateTime(year, month + 1, 0);

  Widget _buildDayPicker(
    TransitionBuilder itemPositioningBuilder,
    Widget? selectionOverlay,
  ) {
    final int daysInCurrentMonth = _lastDayInMonth(
      selectedYear,
      selectedMonth,
    ).day;
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification notification) {
        if (notification is ScrollStartNotification) {
          isDayPickerScrolling = true;
        } else if (notification is ScrollEndNotification) {
          isDayPickerScrolling = false;
          _pickerDidStopScrolling();
        }

        return false;
      },
      child: SDGACupertinoPicker(
        scrollController: dayController,
        itemExtent: widget.itemExtent,
        squeeze: _kSqueeze,
        changeReportingBehavior: widget.changeReportingBehavior,
        onSelectedItemChanged: (int index) {
          selectedDay = index + 1;
          if (_isCurrentDateValid) {
            widget.onDateTimeChanged(
              DateTime(selectedYear, selectedMonth, selectedDay),
            );
          }
        },
        looping: true,
        selectionOverlay: selectionOverlay,
        children: List<Widget>.generate(31, (int index) {
          final int day = index + 1;
          final int? dayOfWeek = widget.showDayOfWeek
              ? DateTime(selectedYear, selectedMonth, day).weekday
              : null;
          final bool isInvalidDay =
              (day > daysInCurrentMonth) ||
              (widget.minimumDate?.year == selectedYear &&
                  widget.minimumDate!.month == selectedMonth &&
                  widget.minimumDate!.day > day) ||
              (widget.maximumDate?.year == selectedYear &&
                  widget.maximumDate!.month == selectedMonth &&
                  widget.maximumDate!.day < day);
          final Widget child = itemPositioningBuilder(
            context,
            Text(
              widget._digits(
                localizations.datePickerDayOfMonth(day, dayOfWeek),
              ),
              style: _themeTextStyle(context, isValid: !isInvalidDay),
            ),
          );
          return isInvalidDay ? ExcludeSemantics(child: child) : child;
        }),
      ),
    );
  }

  Widget _buildMonthPicker(
    TransitionBuilder itemPositioningBuilder,
    Widget? selectionOverlay,
  ) {
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification notification) {
        if (notification is ScrollStartNotification) {
          isMonthPickerScrolling = true;
        } else if (notification is ScrollEndNotification) {
          isMonthPickerScrolling = false;
          _pickerDidStopScrolling();
        }

        return false;
      },
      child: SDGACupertinoPicker(
        scrollController: monthController,
        itemExtent: widget.itemExtent,
        squeeze: _kSqueeze,
        changeReportingBehavior: widget.changeReportingBehavior,
        onSelectedItemChanged: (int index) {
          selectedMonth = index + 1;
          if (_isCurrentDateValid) {
            widget.onDateTimeChanged(
              DateTime(selectedYear, selectedMonth, selectedDay),
            );
          }
        },
        looping: true,
        selectionOverlay: selectionOverlay,
        children: List<Widget>.generate(12, (int index) {
          final int month = index + 1;
          final bool isInvalidMonth =
              (widget.minimumDate?.year == selectedYear &&
                  widget.minimumDate!.month > month) ||
              (widget.maximumDate?.year == selectedYear &&
                  widget.maximumDate!.month < month);
          final String monthName =
              (widget.mode == CupertinoDatePickerMode.monthYear)
              ? localizations.datePickerStandaloneMonth(month)
              : localizations.datePickerMonth(month);

          final Widget child = itemPositioningBuilder(
            context,
            Text(
              monthName,
              style: _themeTextStyle(context, isValid: !isInvalidMonth),
            ),
          );
          return isInvalidMonth ? ExcludeSemantics(child: child) : child;
        }),
      ),
    );
  }

  Widget _buildYearPicker(
    TransitionBuilder itemPositioningBuilder,
    Widget? selectionOverlay,
  ) {
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification notification) {
        if (notification is ScrollStartNotification) {
          isYearPickerScrolling = true;
        } else if (notification is ScrollEndNotification) {
          isYearPickerScrolling = false;
          _pickerDidStopScrolling();
        }

        return false;
      },
      child: SDGACupertinoPicker.builder(
        scrollController: yearController,
        itemExtent: widget.itemExtent,
        squeeze: _kSqueeze,
        changeReportingBehavior: widget.changeReportingBehavior,
        onSelectedItemChanged: (int index) {
          selectedYear = index;
          if (_isCurrentDateValid) {
            widget.onDateTimeChanged(
              DateTime(selectedYear, selectedMonth, selectedDay),
            );
          }
        },
        itemBuilder: (BuildContext context, int year) {
          if (year < widget.minimumYear) {
            return null;
          }

          if (widget.maximumYear != null && year > widget.maximumYear!) {
            return null;
          }

          final bool isValidYear =
              (widget.minimumDate == null ||
                  widget.minimumDate!.year <= year) &&
              (widget.maximumDate == null || widget.maximumDate!.year >= year);

          final Widget child = itemPositioningBuilder(
            context,
            Text(
              widget._digits(localizations.datePickerYear(year)),
              style: _themeTextStyle(context, isValid: isValidYear),
            ),
          );
          return isValidYear ? child : ExcludeSemantics(child: child);
        },
        selectionOverlay: selectionOverlay,
      ),
    );
  }

  bool get _isCurrentDateValid {
    // The current date selection represents a range [minSelectedData, maxSelectDate].
    final DateTime minSelectedDate = DateTime(
      selectedYear,
      selectedMonth,
      selectedDay,
    );
    final DateTime maxSelectedDate = DateTime(
      selectedYear,
      selectedMonth,
      selectedDay + 1,
    );

    final bool minCheck = widget.minimumDate?.isBefore(maxSelectedDate) ?? true;
    final bool maxCheck =
        widget.maximumDate?.isBefore(minSelectedDate) ?? false;

    return minCheck && !maxCheck && minSelectedDate.day == selectedDay;
  }

  // One or more pickers have just stopped scrolling.
  void _pickerDidStopScrolling() {
    // Call setState to update the greyed out days/months/years, as the currently
    // selected year/month may have changed.
    setState(() {});

    if (isScrolling) {
      return;
    }

    // Whenever scrolling lands on an invalid entry, the picker
    // automatically scrolls to a valid one.
    final DateTime minSelectDate = DateTime(
      selectedYear,
      selectedMonth,
      selectedDay,
    );
    final DateTime maxSelectDate = DateTime(
      selectedYear,
      selectedMonth,
      selectedDay + 1,
    );

    final bool minCheck = widget.minimumDate?.isBefore(maxSelectDate) ?? true;
    final bool maxCheck = widget.maximumDate?.isBefore(minSelectDate) ?? false;

    if (!minCheck || maxCheck) {
      // We have minCheck === !maxCheck.
      final DateTime targetDate = minCheck
          ? widget.maximumDate!
          : widget.minimumDate!;
      _scrollToDate(targetDate);
      return;
    }

    // Some months have less days (e.g. February). Go to the last day of that month
    // if the selectedDay exceeds the maximum.
    if (minSelectDate.day != selectedDay) {
      final DateTime lastDay = _lastDayInMonth(selectedYear, selectedMonth);
      _scrollToDate(lastDay);
    }
  }

  void _scrollToDate(DateTime newDate) {
    SchedulerBinding.instance.addPostFrameCallback((Duration timestamp) {
      if (selectedYear != newDate.year) {
        _animateColumnControllerToItem(yearController, newDate.year);
      }

      if (selectedMonth != newDate.month) {
        _animateColumnControllerToItem(monthController, newDate.month - 1);
      }

      if (selectedDay != newDate.day) {
        _animateColumnControllerToItem(dayController, newDate.day - 1);
      }
    }, debugLabel: 'DatePicker.scrollToDate');
  }

  @override
  Widget build(BuildContext context) {
    List<_ColumnBuilder> pickerBuilders = <_ColumnBuilder>[];
    List<double> columnWidths = <double>[];

    final DatePickerDateOrder datePickerDateOrder =
        dateOrder ?? localizations.datePickerDateOrder;

    switch (datePickerDateOrder) {
      case DatePickerDateOrder.mdy:
        pickerBuilders = <_ColumnBuilder>[
          _buildMonthPicker,
          _buildDayPicker,
          _buildYearPicker,
        ];
        columnWidths = <double>[
          estimatedColumnWidths[_PickerColumnType.month.index]!,
          estimatedColumnWidths[_PickerColumnType.dayOfMonth.index]!,
          estimatedColumnWidths[_PickerColumnType.year.index]!,
        ];
      case DatePickerDateOrder.dmy:
        pickerBuilders = <_ColumnBuilder>[
          _buildDayPicker,
          _buildMonthPicker,
          _buildYearPicker,
        ];
        columnWidths = <double>[
          estimatedColumnWidths[_PickerColumnType.dayOfMonth.index]!,
          estimatedColumnWidths[_PickerColumnType.month.index]!,
          estimatedColumnWidths[_PickerColumnType.year.index]!,
        ];
      case DatePickerDateOrder.ymd:
        pickerBuilders = <_ColumnBuilder>[
          _buildYearPicker,
          _buildMonthPicker,
          _buildDayPicker,
        ];
        columnWidths = <double>[
          estimatedColumnWidths[_PickerColumnType.year.index]!,
          estimatedColumnWidths[_PickerColumnType.month.index]!,
          estimatedColumnWidths[_PickerColumnType.dayOfMonth.index]!,
        ];
      case DatePickerDateOrder.ydm:
        pickerBuilders = <_ColumnBuilder>[
          _buildYearPicker,
          _buildDayPicker,
          _buildMonthPicker,
        ];
        columnWidths = <double>[
          estimatedColumnWidths[_PickerColumnType.year.index]!,
          estimatedColumnWidths[_PickerColumnType.dayOfMonth.index]!,
          estimatedColumnWidths[_PickerColumnType.month.index]!,
        ];
    }

    final List<Widget> pickers = <Widget>[];

    for (final (int i, _) in columnWidths.indexed) {
      final (bool firstColumn, bool lastColumn) = (
        i == 0,
        i == columnWidths.length - 1,
      );

      Widget? selectionOverlay = _centerSelectionOverlay;

      if (firstColumn) {
        selectionOverlay = _startSelectionOverlay;
      } else if (lastColumn) {
        selectionOverlay = _endSelectionOverlay;
      }

      pickers.add(
        LayoutId(
          id: i,
          child: pickerBuilders[i]((BuildContext context, Widget? child) {
            return Padding(
              padding: EdgeInsets.symmetric(
                horizontal: !firstColumn && !lastColumn
                    ? SDGANumbers.spacingMD
                    : SDGANumbers.spacingXL,
              ),
              child: Align(
                alignment: firstColumn
                    ? alignCenterLeft
                    : lastColumn
                    ? alignCenterRight
                    : Alignment.center,
                child: child,
              ),
            );
          }, selectionOverlay),
        ),
      );
    }

    return MediaQuery.withNoTextScaling(
      child: CustomMultiChildLayout(
        delegate: _DatePickerLayoutDelegate(
          columnWidths: columnWidths,
          textDirectionFactor: textDirectionFactor,
          useMinimalWidth: widget.useMinimalColumnWidth,
        ),
        children: pickers,
      ),
    );
  }
}

class _SDGACupertinoDatePickerMonthYearState
    extends State<SDGACupertinoDatePicker> {
  _SDGACupertinoDatePickerMonthYearState({required this.dateOrder});

  final DatePickerDateOrder? dateOrder;

  late int textDirectionFactor;
  late CupertinoLocalizations localizations;

  // Alignment based on text direction. The variable name is self descriptive,
  // however, when text direction is rtl, alignment is reversed.
  late Alignment alignCenterLeft;
  late Alignment alignCenterRight;

  // The currently selected values of the picker.
  late int selectedYear;
  late int selectedMonth;

  // The controller of the day picker. There are cases where the selected value
  // of the picker is invalid (e.g. February 30th 2018), and this monthController
  // is responsible for jumping to a valid value.
  late FixedExtentScrollController monthController;
  late FixedExtentScrollController yearController;

  bool isMonthPickerScrolling = false;
  bool isYearPickerScrolling = false;

  bool get isScrolling => isMonthPickerScrolling || isYearPickerScrolling;

  // Estimated width of columns.
  Map<int, double> estimatedColumnWidths = <int, double>{};

  @override
  void initState() {
    super.initState();
    selectedMonth = widget.initialDateTime.month;
    selectedYear = widget.initialDateTime.year;

    monthController = FixedExtentScrollController(
      initialItem: selectedMonth - 1,
    );
    yearController = FixedExtentScrollController(initialItem: selectedYear);

    PaintingBinding.instance.systemFonts.addListener(_handleSystemFontsChange);
  }

  void _handleSystemFontsChange() {
    setState(() {
      // System fonts change might cause the text layout width to change.
      _refreshEstimatedColumnWidths();
    });
  }

  @override
  void dispose() {
    monthController.dispose();
    yearController.dispose();

    PaintingBinding.instance.systemFonts.removeListener(
      _handleSystemFontsChange,
    );
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    textDirectionFactor = Directionality.of(context) == TextDirection.ltr
        ? 1
        : -1;
    localizations = CupertinoLocalizations.of(context);

    alignCenterLeft = textDirectionFactor == 1
        ? Alignment.centerLeft
        : Alignment.centerRight;
    alignCenterRight = textDirectionFactor == 1
        ? Alignment.centerRight
        : Alignment.centerLeft;

    _refreshEstimatedColumnWidths();
  }

  void _refreshEstimatedColumnWidths() {
    estimatedColumnWidths[_PickerColumnType.month.index] =
        SDGACupertinoDatePicker._getColumnWidth(
          _PickerColumnType.month,
          localizations,
          context,
          false,
          standaloneMonth: widget.mode == CupertinoDatePickerMode.monthYear,
          digits: widget._digits,
        );
    estimatedColumnWidths[_PickerColumnType.year.index] =
        SDGACupertinoDatePicker._getColumnWidth(
          _PickerColumnType.year,
          localizations,
          context,
          false,
          digits: widget._digits,
        );
  }

  Widget _buildMonthPicker(
    TransitionBuilder itemPositioningBuilder,
    Widget? selectionOverlay,
  ) {
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification notification) {
        if (notification is ScrollStartNotification) {
          isMonthPickerScrolling = true;
        } else if (notification is ScrollEndNotification) {
          isMonthPickerScrolling = false;
          _pickerDidStopScrolling();
        }

        return false;
      },
      child: SDGACupertinoPicker(
        scrollController: monthController,
        itemExtent: _kItemExtent,
        squeeze: _kSqueeze,
        changeReportingBehavior: widget.changeReportingBehavior,
        onSelectedItemChanged: (int index) {
          selectedMonth = index + 1;
          if (_isCurrentDateValid) {
            widget.onDateTimeChanged(DateTime(selectedYear, selectedMonth));
          }
        },
        looping: true,
        selectionOverlay: selectionOverlay,
        children: List<Widget>.generate(12, (int index) {
          final int month = index + 1;
          final bool isInvalidMonth =
              (widget.minimumDate?.year == selectedYear &&
                  widget.minimumDate!.month > month) ||
              (widget.maximumDate?.year == selectedYear &&
                  widget.maximumDate!.month < month);
          final String monthName =
              (widget.mode == CupertinoDatePickerMode.monthYear)
              ? localizations.datePickerStandaloneMonth(month)
              : localizations.datePickerMonth(month);

          final Widget child = itemPositioningBuilder(
            context,
            Text(
              monthName,
              style: _themeTextStyle(context, isValid: !isInvalidMonth),
            ),
          );
          return isInvalidMonth ? ExcludeSemantics(child: child) : child;
        }),
      ),
    );
  }

  Widget _buildYearPicker(
    TransitionBuilder itemPositioningBuilder,
    Widget? selectionOverlay,
  ) {
    return NotificationListener<ScrollNotification>(
      onNotification: (ScrollNotification notification) {
        if (notification is ScrollStartNotification) {
          isYearPickerScrolling = true;
        } else if (notification is ScrollEndNotification) {
          isYearPickerScrolling = false;
          _pickerDidStopScrolling();
        }

        return false;
      },
      child: SDGACupertinoPicker.builder(
        scrollController: yearController,
        itemExtent: _kItemExtent,
        changeReportingBehavior: widget.changeReportingBehavior,
        onSelectedItemChanged: (int index) {
          selectedYear = index;
          if (_isCurrentDateValid) {
            widget.onDateTimeChanged(DateTime(selectedYear, selectedMonth));
          }
        },
        itemBuilder: (BuildContext context, int year) {
          if (year < widget.minimumYear) {
            return null;
          }

          if (widget.maximumYear != null && year > widget.maximumYear!) {
            return null;
          }

          final bool isValidYear =
              (widget.minimumDate == null ||
                  widget.minimumDate!.year <= year) &&
              (widget.maximumDate == null || widget.maximumDate!.year >= year);

          final Widget child = itemPositioningBuilder(
            context,
            Text(
              widget._digits(localizations.datePickerYear(year)),
              style: _themeTextStyle(context, isValid: isValidYear),
            ),
          );
          return isValidYear ? child : ExcludeSemantics(child: child);
        },
        selectionOverlay: selectionOverlay,
      ),
    );
  }

  bool get _isCurrentDateValid {
    // The current date selection represents a range [minSelectedData, maxSelectDate].
    final DateTime minSelectedDate = DateTime(selectedYear, selectedMonth);
    final DateTime maxSelectedDate = DateTime(
      selectedYear,
      selectedMonth,
      widget.initialDateTime.day + 1,
    );

    final bool minCheck = widget.minimumDate?.isBefore(maxSelectedDate) ?? true;
    final bool maxCheck =
        widget.maximumDate?.isBefore(minSelectedDate) ?? false;

    return minCheck && !maxCheck;
  }

  // One or more pickers have just stopped scrolling.
  void _pickerDidStopScrolling() {
    // Call setState to update the greyed out days/months/years, as the currently
    // selected year/month may have changed.
    setState(() {});

    if (isScrolling) {
      return;
    }

    // Whenever scrolling lands on an invalid entry, the picker
    // automatically scrolls to a valid one.
    final DateTime minSelectDate = DateTime(selectedYear, selectedMonth);
    final DateTime maxSelectDate = DateTime(
      selectedYear,
      selectedMonth,
      widget.initialDateTime.day + 1,
    );

    final bool minCheck = widget.minimumDate?.isBefore(maxSelectDate) ?? true;
    final bool maxCheck = widget.maximumDate?.isBefore(minSelectDate) ?? false;

    if (!minCheck || maxCheck) {
      // We have minCheck === !maxCheck.
      final DateTime targetDate = minCheck
          ? widget.maximumDate!
          : widget.minimumDate!;
      _scrollToDate(targetDate);
      return;
    }
  }

  void _scrollToDate(DateTime newDate) {
    SchedulerBinding.instance.addPostFrameCallback((Duration timestamp) {
      if (selectedYear != newDate.year) {
        _animateColumnControllerToItem(yearController, newDate.year);
      }

      if (selectedMonth != newDate.month) {
        _animateColumnControllerToItem(monthController, newDate.month - 1);
      }
    }, debugLabel: 'DatePicker.scrollToDate');
  }

  @override
  Widget build(BuildContext context) {
    List<_ColumnBuilder> pickerBuilders = <_ColumnBuilder>[];
    List<double> columnWidths = <double>[];

    final DatePickerDateOrder datePickerDateOrder =
        dateOrder ?? localizations.datePickerDateOrder;

    switch (datePickerDateOrder) {
      case DatePickerDateOrder.mdy:
      case DatePickerDateOrder.dmy:
        pickerBuilders = <_ColumnBuilder>[_buildMonthPicker, _buildYearPicker];
        columnWidths = <double>[
          estimatedColumnWidths[_PickerColumnType.month.index]!,
          estimatedColumnWidths[_PickerColumnType.year.index]!,
        ];
      case DatePickerDateOrder.ymd:
      case DatePickerDateOrder.ydm:
        pickerBuilders = <_ColumnBuilder>[_buildYearPicker, _buildMonthPicker];
        columnWidths = <double>[
          estimatedColumnWidths[_PickerColumnType.year.index]!,
          estimatedColumnWidths[_PickerColumnType.month.index]!,
        ];
    }

    final List<Widget> pickers = <Widget>[];

    for (final (int i, _) in columnWidths.indexed) {
      final (bool firstColumn, bool lastColumn) = (
        i == 0,
        i == columnWidths.length - 1,
      );

      Widget? selectionOverlay = _centerSelectionOverlay;

      if (firstColumn) {
        selectionOverlay = _startSelectionOverlay;
      } else if (lastColumn) {
        selectionOverlay = _endSelectionOverlay;
      }

      pickers.add(
        LayoutId(
          id: i,
          child: pickerBuilders[i]((BuildContext context, Widget? child) {
            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: SDGANumbers.spacingMD,
              ),
              child: Align(alignment: Alignment.center, child: child),
            );
          }, selectionOverlay),
        ),
      );
    }

    return MediaQuery.withNoTextScaling(
      child: CustomMultiChildLayout(
        delegate: _DatePickerLayoutDelegate(
          columnWidths: columnWidths,
          textDirectionFactor: textDirectionFactor,
          useMinimalWidth: widget.useMinimalColumnWidth,
        ),
        children: pickers,
      ),
    );
  }
}
