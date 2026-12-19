// Derived from cupertino_ui 1.1.8: `CupertinoTimerPicker`
// (lib/src/date_picker.dart).

import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:sdga_design_system/src/src.dart';
import 'package:sdga_design_system/src/shared/digits.dart';

const double _kItemExtent = 32.0;
// From the picker's intrinsic content size constraint.
const double _kPickerHeight = 216.0;
// The density of a date picker is different from a generic picker.
// Eyeballed from iOS.
const double _kSqueeze = 1.25;

// The item height is 32 and the magnifier height is 34, from
// iOS simulators with "Debug View Hierarchy".
// And the magnified fontSize by [_kTimerPickerMagnification] conforms to the
// iOS 14 native style by eyeball test.
const double _kTimerPickerMagnification = 34 / 32;
// Minimum horizontal padding between [CupertinoTimerPicker]
//
// It shouldn't actually be hard-coded for direct use, and the perfect solution
// should be to calculate the values that match the magnified values by
// offAxisFraction and _kSqueeze.
// Such calculations are complex, so we'll hard-code them for now.
const double _kTimerPickerMinHorizontalPadding = SDGANumbers.spacingXL;

// The horizontal padding between the timer picker's number label and its
// corresponding unit label.
const double _kTimerPickerLabelPadSize = 8;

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

/// An SDGA countdown timer picker widget following the SDGA design system.
///
/// The [SDGACupertinoTimerPicker] displays spinners for selecting a duration,
/// with separate controls for hours, minutes, and seconds. It provides an iOS-style
/// interface with smooth scrolling, haptic feedback, and SDGA styling.
///
/// ## Features
///
/// * **Multiple modes**: Hours:Minutes:Seconds, Hours:Minutes, Minutes:Seconds
/// * **Configurable intervals**: Custom granularity for minutes and seconds
/// * **Bounded duration**: Limited to 0-23:59:59 range
/// * **Haptic feedback**: iOS-style selection feedback during scrolling
/// * **Flexible layout**: Customizable alignment and item height
/// * **Callback timing**: Control when duration changes are reported
/// * **SDGA styling**: Fully integrated with SDGA colors and typography
///
/// ## Examples
///
/// Basic timer picker in HMS (hours:minutes:seconds) mode:
///
/// ```dart
/// SDGACupertinoTimerPicker(
///   mode: CupertinoTimerPickerMode.hms,
///   onTimerDurationChanged: (Duration duration) {
///     setState(() => timerDuration = duration);
///   },
/// )
/// ```
///
/// Minutes and seconds only with 5-minute intervals:
///
/// ```dart
/// SDGACupertinoTimerPicker(
///   mode: CupertinoTimerPickerMode.ms,
///   minuteInterval: 5,
///   initialTimerDuration: Duration(minutes: 10),
///   onTimerDurationChanged: (Duration duration) {},
/// )
/// ```
///
/// Custom alignment and callback timing:
///
/// ```dart
/// SDGACupertinoTimerPicker(
///   mode: CupertinoTimerPickerMode.hm,
///   alignment: Alignment.topCenter,
///   changeReportingBehavior: ChangeReportingBehavior.onScrollEnd,
///   onTimerDurationChanged: (Duration duration) {},
/// )
/// ```
///
/// ## Size and Layout
///
/// The picker has a fixed height of 216 logical pixels. Width varies by mode:
/// * **HM and MS modes**: 320 pixels
/// * **HMS mode**: 330 pixels
///
/// If the parent provides extra space, the picker aligns according to the
/// [alignment] property.
///
/// ## Duration Constraints
///
/// The duration is bounded between 0 and 23 hours 59 minutes 59 seconds.
/// The [initialTimerDuration] must satisfy the minute and second interval
/// constraints (must be divisible by the respective intervals).
///
/// See also:
///
///  * [SDGACupertinoDatePicker], which provides date selection.
///  * [SDGACupertinoPicker], the underlying spinner widget.
///  * [CupertinoTimerPicker], the Flutter base class that this widget adapts.
class SDGACupertinoTimerPicker extends StatefulWidget {
  /// Creates an SDGA countdown timer picker widget.
  ///
  /// The [onTimerDurationChanged] callback is required to handle duration changes.
  /// The [mode] parameter controls which time components are displayed.
  SDGACupertinoTimerPicker({
    super.key,
    this.mode = CupertinoTimerPickerMode.hms,
    this.initialTimerDuration = Duration.zero,
    this.minuteInterval = 1,
    this.secondInterval = 1,
    this.alignment = Alignment.center,
    this.itemExtent = _kItemExtent,
    required this.onTimerDurationChanged,
    this.changeReportingBehavior = ChangeReportingBehavior.onScrollUpdate,
    this.useArabicNumerals = false,
  }) : assert(initialTimerDuration >= Duration.zero),
       assert(initialTimerDuration < const Duration(days: 1)),
       assert(minuteInterval > 0 && 60 % minuteInterval == 0),
       assert(secondInterval > 0 && 60 % secondInterval == 0),
       assert(initialTimerDuration.inMinutes % minuteInterval == 0),
       assert(initialTimerDuration.inSeconds % secondInterval == 0),
       assert(itemExtent > 0, 'item extent should be greater than 0');

  /// The timer picker display mode.
  ///
  /// Controls which time components are shown:
  /// * [CupertinoTimerPickerMode.hms]: Hours, minutes, seconds
  /// * [CupertinoTimerPickerMode.hm]: Hours and minutes
  /// * [CupertinoTimerPickerMode.ms]: Minutes and seconds
  ///
  /// **Note:** Cannot be changed after the widget is built.
  ///
  /// Defaults to [CupertinoTimerPickerMode.hms].
  final CupertinoTimerPickerMode mode;

  /// The initial duration displayed in the picker.
  ///
  /// Must be between 0 and 23:59:59 inclusive. Must also be divisible by
  /// [minuteInterval] and [secondInterval] to ensure proper initialization.
  ///
  /// Defaults to [Duration.zero].
  final Duration initialTimerDuration;

  /// The minute selection granularity in the minute spinner.
  ///
  /// Controls how many minutes apart each selectable option is. Must be a
  /// positive integer that divides 60 evenly (1, 2, 3, 4, 5, 6, 10, 12, 15, 20, 30, 60).
  ///
  /// For example, 5 allows selecting minutes 0, 5, 10, 15, etc.
  ///
  /// Defaults to 1 (every minute selectable).
  final int minuteInterval;

  /// The second selection granularity in the second spinner.
  ///
  /// Controls how many seconds apart each selectable option is. Must be a
  /// positive integer that divides 60 evenly.
  ///
  /// For example, 10 allows selecting seconds 0, 10, 20, 30, etc.
  ///
  /// Defaults to 1 (every second selectable).
  final int secondInterval;

  /// Called when the user changes the selected duration.
  ///
  /// The callback receives the newly selected [Duration]. The timing of the
  /// callback depends on [changeReportingBehavior].
  ///
  /// This callback is required.
  final ValueChanged<Duration> onTimerDurationChanged;

  /// How the timer picker aligns within its parent widget.
  ///
  /// Only applies when the parent provides more space than needed. The picker
  /// will position itself according to this alignment.
  ///
  /// Defaults to [Alignment.center].
  final AlignmentGeometry alignment;

  /// The fixed height of each picker item (hour, minute, or second row).
  ///
  /// Controls the vertical spacing and touch target size. Larger values make
  /// items taller and easier to interact with.
  ///
  /// Must be greater than zero. Defaults to 32 pixels.
  final double itemExtent;

  /// When the [onTimerDurationChanged] callback is invoked during scrolling.
  ///
  /// [ChangeReportingBehavior.onScrollUpdate]: Fires continuously as the user scrolls
  ///
  /// [ChangeReportingBehavior.onScrollEnd]: Fires only when scrolling stops
  /// (native iOS 18 behavior)
  ///
  /// Defaults to [ChangeReportingBehavior.onScrollUpdate].
  final ChangeReportingBehavior changeReportingBehavior;

  /// Whether the wheels show Eastern Arabic digits (`٠`-`٩`) rather than
  /// Western digits (`0`-`9`), whatever the app's locale.
  ///
  /// Defaults to false: the hours, minutes and seconds use Western digits
  /// even under an Arabic locale, whose [CupertinoLocalizations] write
  /// Eastern Arabic digits. The unit labels still follow the locale. Like
  /// [SDGACupertinoDatePicker.useArabicNumerals].
  final bool useArabicNumerals;

  /// [text] with the digits [useArabicNumerals] asks for.
  String _digits(String text) => dateDigits(text, eastern: useArabicNumerals);

  @override
  State<StatefulWidget> createState() => _SDGACupertinoTimerPickerState();
}

class _SDGACupertinoTimerPickerState extends State<SDGACupertinoTimerPicker> {
  late TextDirection textDirection;
  late CupertinoLocalizations localizations;

  int get textDirectionFactor => switch (textDirection) {
    TextDirection.ltr => 1,
    TextDirection.rtl => -1,
  };

  // The currently selected values of the picker.
  int? selectedHour;
  late int selectedMinute;
  int? selectedSecond;

  // On iOS the selected values won't be reported until the scrolling fully stops.
  // The values below are the latest selected values when the picker comes to a full stop.
  int? lastSelectedHour;
  int? lastSelectedMinute;
  int? lastSelectedSecond;

  final TextPainter textPainter = TextPainter();
  final List<String> numbers = List<String>.generate(10, (int i) => '${9 - i}');
  late double numberLabelWidth;
  late double numberLabelHeight;
  late double numberLabelBaseline;

  late double hourLabelWidth;
  late double minuteLabelWidth;
  late double secondLabelWidth;

  late double totalWidth;
  late double pickerColumnWidth;

  FixedExtentScrollController? _hourScrollController;
  FixedExtentScrollController? _minuteScrollController;
  FixedExtentScrollController? _secondScrollController;

  @override
  void initState() {
    super.initState();

    selectedMinute = widget.initialTimerDuration.inMinutes % 60;

    if (widget.mode != CupertinoTimerPickerMode.ms) {
      selectedHour = widget.initialTimerDuration.inHours;
    }

    if (widget.mode != CupertinoTimerPickerMode.hm) {
      selectedSecond = widget.initialTimerDuration.inSeconds % 60;
    }

    PaintingBinding.instance.systemFonts.addListener(_handleSystemFontsChange);
  }

  void _handleSystemFontsChange() {
    setState(() {
      // System fonts change might cause the text layout width to change.
      textPainter.markNeedsLayout();
      _measureLabelMetrics();
    });
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(
      _handleSystemFontsChange,
    );
    textPainter.dispose();

    _hourScrollController?.dispose();
    _minuteScrollController?.dispose();
    _secondScrollController?.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(SDGACupertinoTimerPicker oldWidget) {
    super.didUpdateWidget(oldWidget);

    assert(
      oldWidget.mode == widget.mode,
      "The CupertinoTimerPicker's mode cannot change once it's built",
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    textDirection = Directionality.of(context);
    localizations = CupertinoLocalizations.of(context);

    _measureLabelMetrics();
  }

  void _measureLabelMetrics() {
    textPainter.textDirection = textDirection;
    final TextStyle textStyle = _textStyleFrom(
      context,
      _kTimerPickerMagnification,
    );

    double maxWidth = double.negativeInfinity;
    String? widestNumber;

    // Assumes that:
    // - 2-digit numbers are always wider than 1-digit numbers.
    // - There's at least one number in 1-9 that's wider than or equal to 0.
    // - The widest 2-digit number is composed of 2 same 1-digit numbers
    //   that has the biggest width.
    // - If two different 1-digit numbers are of the same width, their corresponding
    //   2 digit numbers are of the same width.
    for (final String input in numbers.map(widget._digits)) {
      textPainter.text = TextSpan(text: input, style: textStyle);
      textPainter.layout();

      if (textPainter.maxIntrinsicWidth > maxWidth) {
        maxWidth = textPainter.maxIntrinsicWidth;
        widestNumber = input;
      }
    }

    textPainter.text = TextSpan(
      text: '$widestNumber$widestNumber',
      style: textStyle,
    );

    textPainter.layout();
    numberLabelWidth = textPainter.maxIntrinsicWidth;
    numberLabelHeight = textPainter.height;
    numberLabelBaseline = textPainter.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );

    minuteLabelWidth = _measureLabelsMaxWidth(
      localizations.timerPickerMinuteLabels,
      textStyle,
    );

    if (widget.mode != CupertinoTimerPickerMode.ms) {
      hourLabelWidth = _measureLabelsMaxWidth(
        localizations.timerPickerHourLabels,
        textStyle,
      );
    }

    if (widget.mode != CupertinoTimerPickerMode.hm) {
      secondLabelWidth = _measureLabelsMaxWidth(
        localizations.timerPickerSecondLabels,
        textStyle,
      );
    }
  }

  // Measures all possible time text labels and return maximum width.
  double _measureLabelsMaxWidth(List<String?> labels, TextStyle style) {
    double maxWidth = double.negativeInfinity;
    for (int i = 0; i < labels.length; i++) {
      final String? label = labels[i];
      if (label == null) {
        continue;
      }

      textPainter.text = TextSpan(text: label, style: style);
      textPainter.layout();
      if (textPainter.maxIntrinsicWidth > maxWidth) {
        maxWidth = textPainter.maxIntrinsicWidth;
      }
    }

    return maxWidth;
  }

  // Builds a text label with scale factor 1.0 and font weight semi-bold.
  // `pickerPadding ` is the additional padding the corresponding picker has to apply
  // around the `Text`, in order to extend its separators towards the closest
  // horizontal edge of the encompassing widget.
  Widget _buildLabel(String text, EdgeInsetsDirectional pickerPadding) {
    final EdgeInsetsDirectional padding = EdgeInsetsDirectional.only(
      start: numberLabelWidth + _kTimerPickerLabelPadSize + pickerPadding.start,
    );

    return IgnorePointer(
      child: Padding(
        padding: padding.resolve(textDirection),
        child: Align(
          alignment: AlignmentDirectional.centerStart.resolve(textDirection),
          child: SizedBox(
            height: numberLabelHeight,
            child: Baseline(
              baseline: numberLabelBaseline,
              baselineType: TextBaseline.alphabetic,
              child: Text(
                text,
                style: SDGATextStyles.textSmallRegular,
                maxLines: 1,
                softWrap: false,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // The picker has to be wider than its content, since the separators
  // are part of the picker.
  Widget _buildPickerNumberLabel(
    String text,
    EdgeInsetsDirectional padding,
    double labelWidth,
  ) {
    final double contentWidth =
        numberLabelWidth + _kTimerPickerLabelPadSize + labelWidth;
    return SizedBox(
      width: contentWidth + padding.horizontal,
      child: Padding(
        padding: padding.resolve(textDirection),
        child: Align(
          alignment: AlignmentDirectional.centerStart.resolve(textDirection),
          child: SizedBox(
            width: numberLabelWidth,
            child: Align(
              alignment: AlignmentDirectional.centerEnd.resolve(textDirection),
              child: Text(
                text,
                softWrap: false,
                maxLines: 1,
                overflow: TextOverflow.visible,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHourPicker(
    EdgeInsetsDirectional additionalPadding,
    Widget? selectionOverlay,
  ) {
    _hourScrollController ??= FixedExtentScrollController(
      initialItem: selectedHour!,
    );
    return SDGACupertinoPicker(
      scrollController: _hourScrollController,
      itemExtent: widget.itemExtent,
      squeeze: _kSqueeze,
      changeReportingBehavior: widget.changeReportingBehavior,
      onSelectedItemChanged: (int index) {
        setState(() {
          selectedHour = index;
          widget.onTimerDurationChanged(
            Duration(
              hours: selectedHour!,
              minutes: selectedMinute,
              seconds: selectedSecond ?? 0,
            ),
          );
        });
      },
      selectionOverlay: selectionOverlay,
      children: List<Widget>.generate(24, (int index) {
        final String label = localizations.timerPickerHourLabel(index) ?? '';
        final String semanticsLabel = textDirectionFactor == 1
            ? widget._digits(localizations.timerPickerHour(index)) + label
            : label + widget._digits(localizations.timerPickerHour(index));

        return Semantics(
          label: semanticsLabel,
          excludeSemantics: true,
          child: _buildPickerNumberLabel(
            widget._digits(localizations.timerPickerHour(index)),
            additionalPadding,
            hourLabelWidth,
          ),
        );
      }),
    );
  }

  Widget _buildHourColumn(
    EdgeInsetsDirectional additionalPadding,
    Widget? selectionOverlay,
  ) {
    additionalPadding = EdgeInsetsDirectional.only(
      start: math.max(additionalPadding.start, 0),
      end: math.max(additionalPadding.end, 0),
    );

    return Stack(
      children: <Widget>[
        NotificationListener<ScrollEndNotification>(
          onNotification: (ScrollEndNotification notification) {
            setState(() {
              lastSelectedHour = selectedHour;
            });
            return false;
          },
          child: _buildHourPicker(additionalPadding, selectionOverlay),
        ),
        _buildLabel(
          localizations.timerPickerHourLabel(
                lastSelectedHour ?? selectedHour!,
              ) ??
              '',
          additionalPadding,
        ),
      ],
    );
  }

  Widget _buildMinutePicker(
    EdgeInsetsDirectional additionalPadding,
    Widget? selectionOverlay,
  ) {
    _minuteScrollController ??= FixedExtentScrollController(
      initialItem: selectedMinute ~/ widget.minuteInterval,
    );
    return SDGACupertinoPicker(
      scrollController: _minuteScrollController,
      itemExtent: widget.itemExtent,
      squeeze: _kSqueeze,
      looping: true,
      changeReportingBehavior: widget.changeReportingBehavior,
      onSelectedItemChanged: (int index) {
        setState(() {
          selectedMinute = index * widget.minuteInterval;
          widget.onTimerDurationChanged(
            Duration(
              hours: selectedHour ?? 0,
              minutes: selectedMinute,
              seconds: selectedSecond ?? 0,
            ),
          );
        });
      },
      selectionOverlay: selectionOverlay,
      children: List<Widget>.generate(60 ~/ widget.minuteInterval, (int index) {
        final int minute = index * widget.minuteInterval;
        final String label = localizations.timerPickerMinuteLabel(minute) ?? '';
        final String semanticsLabel = textDirectionFactor == 1
            ? widget._digits(localizations.timerPickerMinute(minute)) + label
            : label + widget._digits(localizations.timerPickerMinute(minute));

        return Semantics(
          label: semanticsLabel,
          excludeSemantics: true,
          child: _buildPickerNumberLabel(
            widget._digits(localizations.timerPickerMinute(minute)),
            additionalPadding,
            minuteLabelWidth,
          ),
        );
      }),
    );
  }

  Widget _buildMinuteColumn(
    EdgeInsetsDirectional additionalPadding,
    Widget? selectionOverlay,
  ) {
    additionalPadding = EdgeInsetsDirectional.only(
      start: math.max(additionalPadding.start, 0),
      end: math.max(additionalPadding.end, 0),
    );

    return Stack(
      children: <Widget>[
        NotificationListener<ScrollEndNotification>(
          onNotification: (ScrollEndNotification notification) {
            setState(() {
              lastSelectedMinute = selectedMinute;
            });
            return false;
          },
          child: _buildMinutePicker(additionalPadding, selectionOverlay),
        ),
        _buildLabel(
          localizations.timerPickerMinuteLabel(
                lastSelectedMinute ?? selectedMinute,
              ) ??
              '',
          additionalPadding,
        ),
      ],
    );
  }

  Widget _buildSecondPicker(
    EdgeInsetsDirectional additionalPadding,
    Widget? selectionOverlay,
  ) {
    _secondScrollController ??= FixedExtentScrollController(
      initialItem: selectedSecond! ~/ widget.secondInterval,
    );
    return SDGACupertinoPicker(
      scrollController: _secondScrollController,
      itemExtent: widget.itemExtent,
      squeeze: _kSqueeze,
      looping: true,
      changeReportingBehavior: widget.changeReportingBehavior,
      onSelectedItemChanged: (int index) {
        setState(() {
          selectedSecond = index * widget.secondInterval;
          widget.onTimerDurationChanged(
            Duration(
              hours: selectedHour ?? 0,
              minutes: selectedMinute,
              seconds: selectedSecond!,
            ),
          );
        });
      },
      selectionOverlay: selectionOverlay,
      children: List<Widget>.generate(60 ~/ widget.secondInterval, (int index) {
        final int second = index * widget.secondInterval;
        final String label = localizations.timerPickerSecondLabel(second) ?? '';
        final String semanticsLabel = textDirectionFactor == 1
            ? widget._digits(localizations.timerPickerSecond(second)) + label
            : label + widget._digits(localizations.timerPickerSecond(second));

        return Semantics(
          label: semanticsLabel,
          excludeSemantics: true,
          child: _buildPickerNumberLabel(
            widget._digits(localizations.timerPickerSecond(second)),
            additionalPadding,
            secondLabelWidth,
          ),
        );
      }),
    );
  }

  Widget _buildSecondColumn(
    EdgeInsetsDirectional additionalPadding,
    Widget? selectionOverlay,
  ) {
    additionalPadding = EdgeInsetsDirectional.only(
      start: math.max(additionalPadding.start, 0),
      end: math.max(additionalPadding.end, 0),
    );

    return Stack(
      children: <Widget>[
        NotificationListener<ScrollEndNotification>(
          onNotification: (ScrollEndNotification notification) {
            setState(() {
              lastSelectedSecond = selectedSecond;
            });
            return false;
          },
          child: _buildSecondPicker(additionalPadding, selectionOverlay),
        ),
        _buildLabel(
          localizations.timerPickerSecondLabel(
                lastSelectedSecond ?? selectedSecond!,
              ) ??
              '',
          additionalPadding,
        ),
      ],
    );
  }

  // Returns [SDGATextStyles.textMediumRegular] and magnifies the fontSize
  // by [magnification].
  TextStyle _textStyleFrom(BuildContext context, [double magnification = 1.0]) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    const TextStyle textStyle = SDGATextStyles.textMediumRegular;

    return textStyle.copyWith(
      color: colors.texts.defaultColor,
      fontSize: textStyle.fontSize! * magnification,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        // The timer picker can be divided into columns corresponding to hour,
        // minute, and second. Each column consists of a scrollable and a fixed
        // label on top of it.
        List<Widget> columns;

        // Take full available width and divide it evenly between columns
        totalWidth = constraints.maxWidth;
        pickerColumnWidth =
            totalWidth / (widget.mode == CupertinoTimerPickerMode.hms ? 3 : 2);

        final double baseLabelContentWidth =
            numberLabelWidth + _kTimerPickerLabelPadSize;
        final double minuteLabelContentWidth =
            baseLabelContentWidth + minuteLabelWidth;

        switch (widget.mode) {
          case CupertinoTimerPickerMode.hm:
            // Both columns centered within their respective halves.
            final double hourLabelContentWidth =
                baseLabelContentWidth + hourLabelWidth;

            // Center the content within each column, but ensure edge padding
            // is at least _kTimerPickerMinHorizontalPadding.
            double hourColumnStartPadding =
                (pickerColumnWidth - hourLabelContentWidth) / 2;
            if (hourColumnStartPadding < _kTimerPickerMinHorizontalPadding) {
              hourColumnStartPadding = _kTimerPickerMinHorizontalPadding;
            }
            final double hourColumnEndPadding =
                pickerColumnWidth -
                hourColumnStartPadding -
                hourLabelContentWidth;

            double minuteColumnEndPadding =
                (pickerColumnWidth - minuteLabelContentWidth) / 2;
            if (minuteColumnEndPadding < _kTimerPickerMinHorizontalPadding) {
              minuteColumnEndPadding = _kTimerPickerMinHorizontalPadding;
            }
            final double minuteColumnStartPadding =
                pickerColumnWidth -
                minuteColumnEndPadding -
                minuteLabelContentWidth;

            Widget? hourSelectionOverlay = _startSelectionOverlay;
            Widget? minuteSelectionOverlay = _endSelectionOverlay;

            columns = <Widget>[
              _buildHourColumn(
                EdgeInsetsDirectional.only(
                  start: hourColumnStartPadding,
                  end: math.max(hourColumnEndPadding, 0),
                ),
                hourSelectionOverlay,
              ),
              _buildMinuteColumn(
                EdgeInsetsDirectional.only(
                  start: math.max(minuteColumnStartPadding, 0),
                  end: minuteColumnEndPadding,
                ),
                minuteSelectionOverlay,
              ),
            ];
          case CupertinoTimerPickerMode.ms:
            // Both columns centered within their respective halves.
            final double secondLabelContentWidth =
                baseLabelContentWidth + secondLabelWidth;

            double minuteColumnStartPadding =
                (pickerColumnWidth - minuteLabelContentWidth) / 2;
            if (minuteColumnStartPadding < _kTimerPickerMinHorizontalPadding) {
              minuteColumnStartPadding = _kTimerPickerMinHorizontalPadding;
            }
            final double minuteColumnEndPadding =
                pickerColumnWidth -
                minuteColumnStartPadding -
                minuteLabelContentWidth;

            double secondColumnEndPadding =
                (pickerColumnWidth - secondLabelContentWidth) / 2;
            if (secondColumnEndPadding < _kTimerPickerMinHorizontalPadding) {
              secondColumnEndPadding = _kTimerPickerMinHorizontalPadding;
            }
            final double secondColumnStartPadding =
                pickerColumnWidth -
                secondColumnEndPadding -
                secondLabelContentWidth;

            Widget? minuteSelectionOverlay = _startSelectionOverlay;
            Widget? secondSelectionOverlay = _endSelectionOverlay;

            columns = <Widget>[
              _buildMinuteColumn(
                EdgeInsetsDirectional.only(
                  start: minuteColumnStartPadding,
                  end: math.max(minuteColumnEndPadding, 0),
                ),
                minuteSelectionOverlay,
              ),
              _buildSecondColumn(
                EdgeInsetsDirectional.only(
                  start: math.max(secondColumnStartPadding, 0),
                  end: secondColumnEndPadding,
                ),
                secondSelectionOverlay,
              ),
            ];
          case CupertinoTimerPickerMode.hms:
            // Hour at start, Minute centered, Second at end.
            final double hourLabelContentWidth =
                baseLabelContentWidth + hourLabelWidth;
            final double secondLabelContentWidth =
                baseLabelContentWidth + secondLabelWidth;

            // Hour: pinned to start edge with spacingXL padding.
            final double hourColumnEndPadding = math.max(
              pickerColumnWidth -
                  hourLabelContentWidth -
                  _kTimerPickerMinHorizontalPadding,
              0,
            );

            // Minute: centered within the middle column.
            final double minuteColumnPadding =
                (pickerColumnWidth - minuteLabelContentWidth) / 2;

            // Second: pinned to end edge with spacingXL padding.
            final double secondColumnStartPadding = math.max(
              pickerColumnWidth -
                  secondLabelContentWidth -
                  _kTimerPickerMinHorizontalPadding,
              0,
            );

            Widget? hourSelectionOverlay = _startSelectionOverlay;
            Widget? minuteSelectionOverlay = _centerSelectionOverlay;
            Widget? secondSelectionOverlay = _endSelectionOverlay;

            columns = <Widget>[
              _buildHourColumn(
                EdgeInsetsDirectional.only(
                  start: _kTimerPickerMinHorizontalPadding,
                  end: hourColumnEndPadding,
                ),
                hourSelectionOverlay,
              ),
              _buildMinuteColumn(
                EdgeInsetsDirectional.only(
                  start: math.max(minuteColumnPadding, 0),
                  end: math.max(minuteColumnPadding, 0),
                ),
                minuteSelectionOverlay,
              ),
              _buildSecondColumn(
                EdgeInsetsDirectional.only(
                  start: secondColumnStartPadding,
                  end: _kTimerPickerMinHorizontalPadding,
                ),
                secondSelectionOverlay,
              ),
            ];
        }

        Widget contents = SizedBox(
          width: totalWidth,
          height: _kPickerHeight,
          child: DefaultTextStyle(
            style: _textStyleFrom(context),
            child: Row(
              children: columns
                  .map((Widget child) => Expanded(child: child))
                  .toList(growable: false),
            ),
          ),
        );

        // Text scaling is fixed to match the native iOS date picker.
        return MediaQuery.withNoTextScaling(child: contents);
      },
    );
  }
}
