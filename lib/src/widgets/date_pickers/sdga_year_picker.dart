// Derived from material_ui 1.14.0: `YearPicker`
// (lib/src/calendar_date_picker.dart).

import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/src/src.dart';

const int _yearPickerColumnCount = 3;
const double _yearPickerPadding = 16.0;
const double _yearPickerRowHeight = 42.0;
const double _yearPickerRowSpacing = 4.0;

// 14 is a common font size used to compute the effective text scale.
const double _fontSizeToScale = 14.0;

/// A scrollable grid year picker following the SDGA design system.
///
/// The [SDGAYearPicker] displays a grid of selectable years within a specified
/// range. It is primarily used internally by [SDGACalendarDatePicker] and
/// [showSDGADatePicker] as part of the full date picker experience.
///
/// ## Typical Usage
///
/// This widget is rarely used standalone. It's typically integrated into larger
/// date selection workflows. For user-facing date selection, use:
/// - [SDGACalendarDatePicker] for a complete calendar with year/month navigation
/// - [showSDGADatePicker] for a full-featured date picker dialog
///
/// ## Visual Feedback
///
/// The year grid provides visual distinctions:
/// - **Current year**: Highlighted to indicate today
/// - **Selected year**: Prominently highlighted in the color scheme
/// - **Disabled years**: Grayed out to indicate they cannot be selected
///
/// ## Layout
///
/// Years are arranged in a responsive 3-column grid that adapts to text scale
/// factors. The grid auto-scrolls to show the selected year when first displayed
/// or when the selection changes.
///
/// See also:
///
///  * [SDGACalendarDatePicker], which uses this picker for year selection
///  * [showSDGADatePicker], which includes this picker in its dialog
///  * [SDGACalendarDatePicker], which provides the full calendar date picker experience
///
class SDGAYearPicker extends StatefulWidget {
  /// Creates an SDGA year picker widget.
  ///
  /// The [firstDate] and [lastDate] parameters are required and define the valid
  /// year range. The picker displays all years from [firstDate.year] to [lastDate.year]
  /// inclusive.
  ///
  /// The [selectedDate] parameter is optional. If provided, that year will be
  /// highlighted and the grid will automatically scroll to display it.
  ///
  /// See the property documentation for details about each parameter.
  SDGAYearPicker({
    super.key,
    DateTime? currentDate,
    required this.firstDate,
    required this.lastDate,
    required this.selectedDate,
    required this.onChanged,
    this.dragStartBehavior = DragStartBehavior.start,
    this.calendarDelegate = const SDGAGregorianCalendarDelegate(),
  }) : assert(!firstDate.isAfter(lastDate)),
       currentDate = calendarDelegate.dateOnly(
         currentDate ?? calendarDelegate.now(),
       );

  /// The current date (typically today).
  ///
  /// Used to highlight the current year with a subtle visual indicator,
  /// helping users quickly identify the present.
  ///
  /// Defaults to today if not specified.
  final DateTime currentDate;

  /// The earliest selectable year.
  ///
  /// The year picker displays all years from [firstDate.year] onwards.
  /// Years before this are disabled and not selectable.
  final DateTime firstDate;

  /// The latest selectable year.
  ///
  /// The year picker displays all years up to [lastDate.year] inclusive.
  /// Years after this are disabled and not selectable.
  /// Must be the same year or later than [firstDate].
  final DateTime lastDate;

  /// The currently selected year.
  ///
  /// If provided, this year is highlighted and the grid automatically scrolls
  /// to display it when the picker initializes or when this value changes.
  ///
  /// If null, no year is initially selected.
  final DateTime? selectedDate;

  /// Called when the user taps a year.
  ///
  /// The callback receives a [DateTime] representing the start of the selected year
  /// (January 1st). The original month/day from [selectedDate] is preserved if available.
  final ValueChanged<DateTime> onChanged;

  /// How the scroll position changes in response to user drag gestures.
  ///
  /// Defaults to [DragStartBehavior.start].
  final DragStartBehavior dragStartBehavior;

  /// The calendar system to use for year formatting and calculation.
  ///
  /// Defaults to [SDGAGregorianCalendarDelegate], which writes Western
  /// digits (`0`-`9`) whatever the locale; pass
  /// `SDGAGregorianCalendarDelegate(useArabicNumerals: true)` for Eastern
  /// Arabic digits. Flutter's own `GregorianCalendarDelegate()` is replaced
  /// by the default. Use [HijriCalendarDelegate]
  /// or other implementations for alternative calendar systems.
  final CalendarDelegate<DateTime> calendarDelegate;

  @override
  State<SDGAYearPicker> createState() => _SDGAYearPickerState();
}

class _SDGAYearPickerState extends State<SDGAYearPicker> {
  ScrollController? _scrollController;

  // The approximate number of years necessary to fill the available space.
  static const int minYears = 18;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController(
      initialScrollOffset: _scrollOffsetForYear(
        widget.selectedDate ?? widget.firstDate,
      ),
    );
  }

  @override
  void dispose() {
    _scrollController?.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(SDGAYearPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedDate != oldWidget.selectedDate &&
        widget.selectedDate != null) {
      _scrollController!.jumpTo(_scrollOffsetForYear(widget.selectedDate!));
    }
  }

  double _scrollOffsetForYear(DateTime date) {
    final int initialYearIndex = date.year - widget.firstDate.year;
    final int initialYearRow = initialYearIndex ~/ _yearPickerColumnCount;
    // Move the offset down by 2 rows to approximately center it.
    final int centeredYearRow = initialYearRow - 2;
    return _itemCount < minYears ? 0 : centeredYearRow * _yearPickerRowHeight;
  }

  Widget _buildYearItem(BuildContext context, int index) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);

    // Backfill the _YearPicker with disabled years if necessary.
    final int offset = _itemCount < minYears ? (minYears - _itemCount) ~/ 2 : 0;
    final int year = widget.firstDate.year + index - offset;
    final bool isSelected = year == widget.selectedDate?.year;
    final bool isCurrentYear = year == widget.currentDate.year;
    final bool isDisabled =
        year < widget.firstDate.year || year > widget.lastDate.year;

    final TextStyle itemStyle = isCurrentYear
        ? SDGATextStyles.textMediumBold
        : SDGATextStyles.textMediumRegular;

    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );

    DateTime date = widget.calendarDelegate.getMonth(
      year,
      widget.selectedDate?.month ?? DateTime.january,
    );
    if (!isDisabled) {
      if (date.isBefore(
        widget.calendarDelegate.getMonth(
          widget.firstDate.year,
          widget.firstDate.month,
        ),
      )) {
        // Ignore firstDate.day because we're just working in years and months here.
        date = widget.calendarDelegate.getMonth(year, widget.firstDate.month);
      } else if (date.isAfter(widget.lastDate)) {
        // No need to ignore the day here because it can only be bigger than what we care about.
        date = widget.calendarDelegate.getMonth(year, widget.lastDate.month);
      }
    }

    final WidgetStateProperty<Color> textColor = SDGADatePickerStyles.textColor(
      colors: colors,
      isCurrentDate: isCurrentYear,
      isSelected: isSelected,
    );

    final WidgetStateProperty<Color> background =
        SDGADatePickerStyles.background(
          colors: colors,
          isCurrentDate: isCurrentYear,
          isSelected: isSelected,
        );

    final WidgetStateProperty<BoxBorder?> border = SDGADatePickerStyles.border(
      colors: colors,
      isCurrentDate: isCurrentYear,
      isSelected: isSelected,
    );

    return SDGAAction(
      key: ValueKey<int>(year),
      onTap: !isDisabled ? () => widget.onChanged(date) : null,
      selected: isSelected,
      borderRadius: const BorderRadius.all(
        Radius.circular(SDGANumbers.radiusSmall),
      ),
      border: border,
      textColor: textColor,
      backgroundColor: background,
      child: Center(
        child: Semantics(
          selected: isSelected,
          enabled: !isDisabled,
          button: true,
          child: Text(
            SDGAGregorianCalendarDelegate.resolve(widget.calendarDelegate)
                .formatYear(year, localizations),
            style: itemStyle,
          ),
        ),
      ),
    );
  }

  int get _itemCount {
    return widget.lastDate.year - widget.firstDate.year + 1;
  }

  @override
  Widget build(BuildContext context) {
    assert(debugCheckHasMaterial(context));
    return Column(
      spacing: SDGANumbers.spacingLG,
      children: <Widget>[
        const SDGADivider(),
        Expanded(
          child: GridView.builder(
            controller: _scrollController,
            dragStartBehavior: widget.dragStartBehavior,
            gridDelegate: _YearPickerGridDelegate(context),
            itemBuilder: _buildYearItem,
            itemCount: math.max(_itemCount, minYears),
            padding: const EdgeInsets.symmetric(horizontal: _yearPickerPadding),
          ),
        ),
        const SDGADivider(),
      ],
    );
  }
}

class _YearPickerGridDelegate extends SliverGridDelegate {
  const _YearPickerGridDelegate(this.context);

  final BuildContext context;

  @override
  SliverGridLayout getLayout(SliverConstraints constraints) {
    final double textScaleFactor =
        MediaQuery.textScalerOf(context)
            .clamp(maxScaleFactor: 3.0)
            .scale(_fontSizeToScale) /
        _fontSizeToScale;
    final int scaledYearPickerColumnCount = textScaleFactor > 1.65
        ? _yearPickerColumnCount - 1
        : _yearPickerColumnCount;
    final double tileWidth = math.max(
      (constraints.crossAxisExtent -
              (scaledYearPickerColumnCount - 1) * _yearPickerRowSpacing) /
          scaledYearPickerColumnCount,
      0.0,
    );
    final double scaledYearPickerRowHeight = textScaleFactor > 1
        ? _yearPickerRowHeight + ((textScaleFactor - 1) * 9)
        : _yearPickerRowHeight;
    return SliverGridRegularTileLayout(
      childCrossAxisExtent: tileWidth,
      childMainAxisExtent: scaledYearPickerRowHeight,
      crossAxisCount: scaledYearPickerColumnCount,
      crossAxisStride: tileWidth + _yearPickerRowSpacing,
      mainAxisStride: scaledYearPickerRowHeight,
      reverseCrossAxis: axisDirectionIsReversed(constraints.crossAxisDirection),
    );
  }

  @override
  bool shouldRelayout(_YearPickerGridDelegate oldDelegate) => false;
}
