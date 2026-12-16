import 'dart:math' as math;

// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

// The height of the slider itself (the part that reacts to touches). Figma
// draws the row as tall as its value text (18px); 24px is the WCAG 2.2
// minimum target size and leaves room for the hover halo of both sizes.
const double _kSliderHeight = 24.0;
// How far the hover/drag halo reaches beyond the thumb, as SDGASwitch's.
const double _kHaloSpread = 4.0;
// The keyboard focus ring: 2px wide, centred 4px outside the thumb, as
// SDGASwitch's focus border.
const double _kFocusRingWidth = 2.0;
const double _kFocusRingOffset = 4.0;
const double _kThumbBorderWidth = 1.0;

/// A control for picking one value from a continuous or discrete range by
/// dragging a thumb along a track.
///
/// [SDGASlider] is a [Slider] with the DGA styling, plus the optional field
/// parts from the DGA design: a [labelText] above, the current value after
/// the track ([showValue]) and a [helperText] below. Its parameters match
/// [Slider]'s, so it can replace one directly. To pick a range of values,
/// use [SDGARangeSlider].
///
/// The parent owns the value: [onChanged] reports the new value, and the
/// parent rebuilds the slider with it. If [onChanged] is null, the slider is
/// disabled.
///
/// The slider needs a bounded width, like a [TextField]: it fills the width
/// it's given.
///
/// {@tool snippet}
///
/// ```dart
/// SDGASlider(
///   labelText: 'Volume',
///   helperText: 'Applies to all devices',
///   min: 0,
///   max: 100,
///   value: volume,
///   onChanged: (value) => setState(() => volume = value),
/// )
/// ```
/// {@end-tool}
///
/// The track, the thumb and the arrow keys follow the ambient
/// [Directionality]: in right-to-left layouts the minimum is on the right.
///
/// See also:
///
///  * [SDGARangeSlider], for choosing a start and an end value.
///  * [Slider], the Material widget this one builds on.
class SDGASlider extends StatefulWidget {
  /// Creates an SDGA slider.
  ///
  /// [value] must be between [min] and [max]. [size] can be
  /// [SDGAWidgetSize.small] or [SDGAWidgetSize.medium].
  const SDGASlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    this.min = 0.0,
    this.max = 1.0,
    this.divisions,
    this.label,
    this.semanticFormatterCallback,
    this.focusNode,
    this.autofocus = false,
    this.size = SDGAWidgetSize.small,
    this.labelText,
    this.helperText,
    this.showValue = true,
    this.valueFormatter,
  }) : assert(min <= max),
       assert(
         value >= min && value <= max,
         'Value $value is not between minimum $min and maximum $max',
       ),
       assert(divisions == null || divisions > 0),
       assert(
         size != SDGAWidgetSize.large,
         'The DGA slider comes in small and medium sizes only.',
       );

  /// The currently selected value.
  ///
  /// Must be between [min] and [max].
  final double value;

  /// Called while the user is selecting a new value, by dragging, tapping or
  /// with the keyboard.
  ///
  /// If null, the slider is disabled.
  final ValueChanged<double>? onChanged;

  /// Called when the user starts selecting a new value.
  final ValueChanged<double>? onChangeStart;

  /// Called when the user is done selecting a new value.
  final ValueChanged<double>? onChangeEnd;

  /// The minimum value. Defaults to 0.0.
  final double min;

  /// The maximum value. Defaults to 1.0.
  final double max;

  /// The number of discrete steps between [min] and [max].
  ///
  /// If null, the slider is continuous.
  final int? divisions;

  /// The text of the value indicator shown above the thumb while it's being
  /// dragged, as in [Slider.label].
  ///
  /// It's shown only for discrete sliders (when [divisions] is set). This is
  /// not the field label; for that, use [labelText].
  final String? label;

  /// Builds the value that accessibility tools announce.
  ///
  /// Defaults to the text shown after the track (see [valueFormatter]),
  /// rather than [Slider]'s percentage.
  final SemanticFormatterCallback? semanticFormatterCallback;

  /// {@macro flutter.widgets.Focus.focusNode}
  final FocusNode? focusNode;

  /// {@macro flutter.widgets.Focus.autofocus}
  final bool autofocus;

  /// The size of the slider.
  ///
  /// * [SDGAWidgetSize.small] (default): a 4px track and a 12px thumb.
  /// * [SDGAWidgetSize.medium]: an 8px track and a 16px thumb, with a larger
  ///   label and helper text.
  final SDGAWidgetSize size;

  /// The field label shown above the slider.
  ///
  /// Accessibility tools announce it as the slider's label.
  final String? labelText;

  /// A hint shown below the slider, after DGA's "?" help icon.
  final String? helperText;

  /// Whether to show the current value after the track. Defaults to true.
  final bool showValue;

  /// Formats the value shown after the track.
  ///
  /// Defaults to as many decimal places as the range needs: none for a range
  /// of 100 or more or for whole-number steps, otherwise up to two.
  final String Function(double value)? valueFormatter;

  @override
  State<SDGASlider> createState() => _SDGASliderState();
}

class _SDGASliderState extends State<SDGASlider> with _FocusHighlightTracker {
  FocusNode? _internalFocusNode;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void didUpdateWidget(SDGASlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != null && _internalFocusNode != null) {
      _internalFocusNode!.dispose();
      _internalFocusNode = null;
    }
  }

  @override
  void dispose() {
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  Object? computeFocusedThumb() =>
      highlightVisible && _focusNode.hasPrimaryFocus ? Thumb.start : null;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final _SliderMetrics metrics = _SliderMetrics.of(widget.size);
    final bool enabled = widget.onChanged != null && widget.max > widget.min;
    final String Function(double) format =
        widget.valueFormatter ??
        sdgaDefaultSliderFormatter(widget.min, widget.max, widget.divisions);

    final Widget slider = SliderTheme(
      data: _sliderTheme(
        colors,
        metrics,
        focusedThumb: focusedThumb == null ? null : Thumb.start,
      ),
      child: Slider(
        value: widget.value,
        // A slider with nothing to choose (max == min) is disabled, so its
        // thumb can't be focused or dragged either.
        onChanged: enabled ? widget.onChanged : null,
        onChangeStart: enabled ? widget.onChangeStart : null,
        onChangeEnd: enabled ? widget.onChangeEnd : null,
        min: widget.min,
        max: widget.max,
        divisions: widget.divisions,
        label: widget.label,
        semanticFormatterCallback: widget.semanticFormatterCallback ?? format,
        focusNode: _focusNode,
        autofocus: widget.autofocus,
      ),
    );

    return _SliderField(
      metrics: metrics,
      enabled: enabled,
      labelText: widget.labelText,
      helperText: widget.helperText,
      mergeLabel: true,
      slider: slider,
      trailing: widget.showValue
          ? _ValueText(
              text: format(widget.value),
              reserve: [format(widget.min), format(widget.max)],
              alignment: AlignmentDirectional.centerStart,
              enabled: enabled,
            )
          : null,
    );
  }
}

/// A control for picking a range of values (a start and an end) by dragging
/// two thumbs along a track.
///
/// [SDGARangeSlider] is a [RangeSlider] with the DGA styling, plus the
/// optional field parts from the DGA design: a [labelText] above, the start
/// and end values on either side of the track ([showValues]) and a
/// [helperText] below. Its parameters match [RangeSlider]'s, so it can
/// replace one directly.
///
/// The parent owns the values: [onChanged] reports the new values, and the
/// parent rebuilds the slider with them. The start thumb can't pass the end
/// thumb. If [onChanged] is null, the slider is disabled.
///
/// Each thumb takes keyboard focus on its own (Tab), and the arrow keys move
/// the focused thumb.
///
/// {@tool snippet}
///
/// ```dart
/// SDGARangeSlider(
///   labelText: 'Price',
///   min: 0,
///   max: 1000,
///   divisions: 20,
///   values: price,
///   onChanged: (values) => setState(() => price = values),
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [SDGASlider], for choosing a single value.
///  * [RangeSlider], the Material widget this one builds on.
class SDGARangeSlider extends StatefulWidget {
  /// Creates an SDGA range slider.
  ///
  /// [values] must be between [min] and [max], with the start not after the
  /// end. [size] can be [SDGAWidgetSize.small] or [SDGAWidgetSize.medium].
  SDGARangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    this.min = 0.0,
    this.max = 1.0,
    this.divisions,
    this.labels,
    this.semanticFormatterCallback,
    this.size = SDGAWidgetSize.small,
    this.labelText,
    this.helperText,
    this.showValues = true,
    this.valueFormatter,
  }) : assert(min <= max),
       assert(values.start <= values.end),
       assert(values.start >= min && values.start <= max),
       assert(values.end >= min && values.end <= max),
       assert(divisions == null || divisions > 0),
       assert(
         size != SDGAWidgetSize.large,
         'The DGA slider comes in small and medium sizes only.',
       );

  /// The currently selected start and end values.
  final RangeValues values;

  /// Called while the user is selecting new values, by dragging, tapping or
  /// with the keyboard.
  ///
  /// If null, the slider is disabled.
  final ValueChanged<RangeValues>? onChanged;

  /// Called when the user starts selecting new values.
  final ValueChanged<RangeValues>? onChangeStart;

  /// Called when the user is done selecting new values.
  final ValueChanged<RangeValues>? onChangeEnd;

  /// The minimum value. Defaults to 0.0.
  final double min;

  /// The maximum value. Defaults to 1.0.
  final double max;

  /// The number of discrete steps between [min] and [max].
  ///
  /// If null, the slider is continuous.
  final int? divisions;

  /// The texts of the value indicators shown above the thumbs while they're
  /// being dragged, as in [RangeSlider.labels].
  ///
  /// They're shown only for discrete sliders (when [divisions] is set). This
  /// is not the field label; for that, use [labelText].
  final RangeLabels? labels;

  /// Builds the values that accessibility tools announce for each thumb.
  ///
  /// Defaults to the texts shown beside the track (see [valueFormatter]),
  /// rather than [RangeSlider]'s percentage.
  final SemanticFormatterCallback? semanticFormatterCallback;

  /// The size of the slider.
  ///
  /// * [SDGAWidgetSize.small] (default): a 4px track and 12px thumbs.
  /// * [SDGAWidgetSize.medium]: an 8px track and 16px thumbs, with a larger
  ///   label and helper text.
  final SDGAWidgetSize size;

  /// The field label shown above the slider.
  ///
  /// Accessibility tools announce it as the label of the group of thumbs.
  final String? labelText;

  /// A hint shown below the slider, after DGA's "?" help icon.
  final String? helperText;

  /// Whether to show the start value before the track and the end value
  /// after it. Defaults to true.
  final bool showValues;

  /// Formats the values shown beside the track.
  ///
  /// Defaults to as many decimal places as the range needs: none for a range
  /// of 100 or more or for whole-number steps, otherwise up to two.
  final String Function(double value)? valueFormatter;

  @override
  State<SDGARangeSlider> createState() => _SDGARangeSliderState();
}

class _SDGARangeSliderState extends State<SDGARangeSlider>
    with _FocusHighlightTracker {
  // An ancestor of the two focus nodes RangeSlider creates for its thumbs
  // (start first, then end). It never takes focus itself; it tells which
  // thumb is focused and handles the arrow keys, which RangeSlider doesn't.
  final FocusNode _groupNode = FocusNode(
    debugLabel: 'SDGARangeSlider',
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  void dispose() {
    _groupNode.dispose();
    super.dispose();
  }

  Thumb? get _focusedThumb {
    final FocusNode? primary = FocusManager.instance.primaryFocus;
    if (primary == null || primary.parent != _groupNode) return null;
    final int index = _groupNode.children.toList().indexOf(primary);
    return switch (index) {
      0 => Thumb.start,
      1 => Thumb.end,
      _ => null,
    };
  }

  @override
  Object? computeFocusedThumb() => highlightVisible ? _focusedThumb : null;

  bool get _enabled => widget.onChanged != null && widget.max > widget.min;

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final Thumb? thumb = _focusedThumb;
    if (thumb == null || !_enabled) return KeyEventResult.ignored;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final LogicalKeyboardKey key = event.logicalKey;
    final bool increase;
    if (key == LogicalKeyboardKey.arrowUp) {
      increase = true;
    } else if (key == LogicalKeyboardKey.arrowDown) {
      increase = false;
    } else if (key == LogicalKeyboardKey.arrowRight) {
      increase = !rtl;
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      increase = rtl;
    } else {
      return KeyEventResult.ignored;
    }

    final RangeValues values = widget.values;
    final double next = _step(
      thumb == Thumb.start ? values.start : values.end,
      increase,
    );
    // The thumbs can meet but not cross.
    final RangeValues updated = thumb == Thumb.start
        ? RangeValues(math.min(next, values.end), values.end)
        : RangeValues(values.start, math.max(next, values.start));
    if (updated != values) {
      widget.onChangeStart?.call(values);
      widget.onChanged!(updated);
      widget.onChangeEnd?.call(updated);
    }
    return KeyEventResult.handled;
  }

  // Moves [value] by one step, as Slider does for the arrow keys: one
  // division, or 5% of the range (10% on Apple platforms) if continuous.
  double _step(double value, bool increase) {
    final double min = widget.min;
    final double range = widget.max - min;
    final int? divisions = widget.divisions;
    final double unit;
    if (divisions != null) {
      unit = 1.0 / divisions;
    } else {
      switch (Theme.of(context).platform) {
        case TargetPlatform.iOS:
        case TargetPlatform.macOS:
          unit = 0.1;
        case TargetPlatform.android:
        case TargetPlatform.fuchsia:
        case TargetPlatform.linux:
        case TargetPlatform.windows:
          unit = 0.05;
      }
    }
    double t = ((value - min) / range + (increase ? unit : -unit)).clamp(
      0.0,
      1.0,
    );
    if (divisions != null) t = (t * divisions).round() / divisions;
    return min + t * range;
  }

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final _SliderMetrics metrics = _SliderMetrics.of(widget.size);
    final bool enabled = _enabled;
    final String Function(double) format =
        widget.valueFormatter ??
        sdgaDefaultSliderFormatter(widget.min, widget.max, widget.divisions);
    final List<String> reserve = [format(widget.min), format(widget.max)];

    final Widget slider = Focus(
      focusNode: _groupNode,
      // RangeSlider keeps its thumbs focusable even without onChanged, so a
      // disabled one would leave two invisible Tab stops.
      descendantsAreFocusable: enabled,
      onKeyEvent: _handleKeyEvent,
      child: SliderTheme(
        data: _sliderTheme(
          colors,
          metrics,
          focusedThumb: focusedThumb as Thumb?,
        ),
        child: RangeSlider(
          values: widget.values,
          // A slider with nothing to choose (max == min) is disabled, so its
          // thumbs can't be focused or dragged either.
          onChanged: enabled ? widget.onChanged : null,
          onChangeStart: enabled ? widget.onChangeStart : null,
          onChangeEnd: enabled ? widget.onChangeEnd : null,
          min: widget.min,
          max: widget.max,
          divisions: widget.divisions,
          labels: widget.labels,
          semanticFormatterCallback: widget.semanticFormatterCallback ?? format,
        ),
      ),
    );

    return _SliderField(
      metrics: metrics,
      enabled: enabled,
      labelText: widget.labelText,
      helperText: widget.helperText,
      mergeLabel: false,
      slider: slider,
      leading: widget.showValues
          ? _ValueText(
              text: format(widget.values.start),
              reserve: reserve,
              alignment: AlignmentDirectional.centerEnd,
              enabled: enabled,
            )
          : null,
      trailing: widget.showValues
          ? _ValueText(
              text: format(widget.values.end),
              reserve: reserve,
              alignment: AlignmentDirectional.centerStart,
              enabled: enabled,
            )
          : null,
    );
  }
}

/// Rebuilds the slider when keyboard focus moves to or away from one of its
/// thumbs, so the focus ring can be drawn. The ring shows only in keyboard
/// (traditional) highlight mode, like Flutter's focus highlights.
mixin _FocusHighlightTracker<T extends StatefulWidget> on State<T> {
  Object? focusedThumb;

  bool get highlightVisible =>
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  /// The thumb to draw the focus ring on, or null.
  Object? computeFocusedThumb();

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_update);
    FocusManager.instance.addHighlightModeListener(_handleHighlightMode);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_update);
    FocusManager.instance.removeHighlightModeListener(_handleHighlightMode);
    super.dispose();
  }

  void _handleHighlightMode(FocusHighlightMode mode) => _update();

  void _update() {
    if (!mounted) return;
    final Object? thumb = computeFocusedThumb();
    if (thumb != focusedThumb) setState(() => focusedThumb = thumb);
  }
}

/// The DGA "Small" and "Medium" measurements.
class _SliderMetrics {
  const _SliderMetrics({
    required this.trackHeight,
    required this.thumbRadius,
    required this.labelSize,
    required this.helperStyle,
  });

  final double trackHeight;
  final double thumbRadius;
  final SDGALabelSize labelSize;
  final TextStyle helperStyle;

  static _SliderMetrics of(SDGAWidgetSize size) {
    switch (size) {
      case SDGAWidgetSize.small:
        return const _SliderMetrics(
          trackHeight: 4,
          thumbRadius: 6,
          labelSize: SDGALabelSize.medium,
          helperStyle: SDGATextStyles.textExtraSmallRegular,
        );
      case SDGAWidgetSize.medium:
      // `large` is rejected by an assert; it renders as medium in release.
      case SDGAWidgetSize.large:
        return const _SliderMetrics(
          trackHeight: 8,
          thumbRadius: 8,
          labelSize: SDGALabelSize.large,
          helperStyle: SDGATextStyles.textSmallRegular,
        );
    }
  }
}

SliderThemeData _sliderTheme(
  SDGAColorScheme colors,
  _SliderMetrics metrics, {
  required Thumb? focusedThumb,
}) {
  final _ThumbPainter thumbPainter = _ThumbPainter(
    radius: metrics.thumbRadius,
    borderColor: colors.borders.success,
    focusRingColor: colors.borders.black,
  );
  // Every shape is custom, so Material 2, Material 3 and the 2024 Material 3
  // slider (`year2023: false`) all look the same.
  return SliderThemeData(
    trackHeight: metrics.trackHeight,
    activeTrackColor: colors.backgrounds.primary,
    inactiveTrackColor: colors.backgrounds.neutral100,
    disabledActiveTrackColor: colors.globals.backgroundDisabledPrimary,
    disabledInactiveTrackColor: colors.globals.backgroundDisabled,
    thumbColor: colors.backgrounds.primary,
    disabledThumbColor: colors.globals.backgroundDisabledPrimary,
    overlayColor: colors.controls.rippleEffect,
    valueIndicatorColor: colors.tooltips.backgroundDark,
    valueIndicatorTextStyle: SDGATextStyles.textExtraSmallMedium.copyWith(
      color: colors.tooltips.textParagraphDark,
    ),
    showValueIndicator: ShowValueIndicator.onlyForDiscrete,
    trackShape: _TrackShape(metrics.thumbRadius),
    rangeTrackShape: _RangeTrackShape(metrics.thumbRadius),
    thumbShape: _ThumbShape(thumbPainter, focused: focusedThumb == Thumb.start),
    rangeThumbShape: _RangeThumbShape(thumbPainter, focusedThumb: focusedThumb),
    overlayShape: _HaloShape(metrics.thumbRadius),
    tickMarkShape: SliderTickMarkShape.noTickMark,
    rangeTickMarkShape: const _NoRangeTickMarkShape(),
    valueIndicatorShape: const RectangularSliderValueIndicatorShape(),
    rangeValueIndicatorShape: const RectangularRangeSliderValueIndicatorShape(),
  );
}

// Figma's track spans the whole width and the thumb sits inside it, its edge
// flush with the track's end at the minimum and maximum. So the values map
// onto the track inset by the thumb radius, and the track is painted that
// radius wider on each side.
Rect _valueRect(
  RenderBox parentBox,
  Offset offset,
  double trackHeight,
  double r,
) {
  final Size size = parentBox.size;
  return Rect.fromLTWH(
    offset.dx + r,
    offset.dy + (size.height - trackHeight) / 2,
    math.max(0.0, size.width - 2 * r),
    trackHeight,
  );
}

void _paintTrack(
  Canvas canvas,
  Rect valueRect,
  double thumbRadius,
  SliderThemeData theme,
  Animation<double> enableAnimation,
  double activeStart,
  double activeEnd,
) {
  final Rect track = Rect.fromLTRB(
    valueRect.left - thumbRadius,
    valueRect.top,
    valueRect.right + thumbRadius,
    valueRect.bottom,
  );
  const Radius radius = Radius.circular(SDGANumbers.radiusSmall);
  final Color inactive = Color.lerp(
    theme.disabledInactiveTrackColor,
    theme.inactiveTrackColor,
    enableAnimation.value,
  )!;
  final Color active = Color.lerp(
    theme.disabledActiveTrackColor,
    theme.activeTrackColor,
    enableAnimation.value,
  )!;
  canvas.drawRRect(
    RRect.fromRectAndRadius(track, radius),
    Paint()..color = inactive,
  );
  if (activeEnd > activeStart) {
    canvas.drawRRect(
      RRect.fromLTRBR(activeStart, track.top, activeEnd, track.bottom, radius),
      Paint()..color = active,
    );
  }
}

class _TrackShape extends SliderTrackShape {
  const _TrackShape(this.thumbRadius);

  final double thumbRadius;

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) => _valueRect(parentBox, offset, sliderTheme.trackHeight!, thumbRadius);

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final Rect rect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
    );
    // The active part runs from the minimum end to the thumb.
    final bool ltr = textDirection == TextDirection.ltr;
    _paintTrack(
      context.canvas,
      rect,
      thumbRadius,
      sliderTheme,
      enableAnimation,
      ltr ? rect.left - thumbRadius : thumbCenter.dx,
      ltr ? thumbCenter.dx : rect.right + thumbRadius,
    );
  }
}

class _RangeTrackShape extends RangeSliderTrackShape {
  const _RangeTrackShape(this.thumbRadius);

  final double thumbRadius;

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) => _valueRect(parentBox, offset, sliderTheme.trackHeight!, thumbRadius);

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset startThumbCenter,
    required Offset endThumbCenter,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final Rect rect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
    );
    _paintTrack(
      context.canvas,
      rect,
      thumbRadius,
      sliderTheme,
      enableAnimation,
      math.min(startThumbCenter.dx, endThumbCenter.dx),
      math.max(startThumbCenter.dx, endThumbCenter.dx),
    );
  }
}

/// Paints a DGA thumb: a filled circle with a 1px inside border, plus the
/// keyboard focus ring.
class _ThumbPainter {
  const _ThumbPainter({
    required this.radius,
    required this.borderColor,
    required this.focusRingColor,
  });

  final double radius;
  final Color borderColor;
  final Color focusRingColor;

  void paint(
    Canvas canvas,
    Offset center,
    SliderThemeData theme,
    Animation<double> enableAnimation, {
    required bool focused,
  }) {
    final double t = enableAnimation.value;
    final Color disabled = theme.disabledThumbColor!;
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = Color.lerp(disabled, theme.thumbColor, t)!,
    );
    // A disabled thumb has no visible border.
    canvas.drawCircle(
      center,
      radius - _kThumbBorderWidth / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _kThumbBorderWidth
        ..color = Color.lerp(disabled, borderColor, t)!,
    );
    if (focused && t > 0) {
      canvas.drawCircle(
        center,
        radius + _kFocusRingOffset,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _kFocusRingWidth
          ..color = focusRingColor,
      );
    }
  }
}

class _ThumbShape extends SliderComponentShape {
  const _ThumbShape(this.painter, {required this.focused});

  final _ThumbPainter painter;
  final bool focused;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      Size.fromRadius(painter.radius);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    painter.paint(
      context.canvas,
      center,
      sliderTheme,
      enableAnimation,
      focused: focused,
    );
  }
}

class _RangeThumbShape extends RangeSliderThumbShape {
  const _RangeThumbShape(this.painter, {required this.focusedThumb});

  final _ThumbPainter painter;
  final Thumb? focusedThumb;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      Size.fromRadius(painter.radius);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    bool isDiscrete = false,
    bool isEnabled = false,
    bool isOnTop = false,
    TextDirection textDirection = TextDirection.ltr,
    required SliderThemeData sliderTheme,
    Thumb thumb = Thumb.start,
    bool isPressed = false,
  }) {
    painter.paint(
      context.canvas,
      center,
      sliderTheme,
      enableAnimation,
      focused: focusedThumb == thumb,
    );
  }
}

/// The halo drawn behind a thumb while it's hovered, dragged or focused, in
/// the controls' ripple color (as SDGASwitch's hover halo).
///
/// Its height sets the slider's height, [_kSliderHeight].
class _HaloShape extends SliderComponentShape {
  const _HaloShape(this.thumbRadius);

  final double thumbRadius;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      Size(2 * (thumbRadius + _kHaloSpread), _kSliderHeight);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final double t = activationAnimation.value;
    if (t == 0) return;
    context.canvas.drawCircle(
      center,
      thumbRadius + _kHaloSpread * t,
      Paint()..color = sliderTheme.overlayColor!,
    );
  }
}

class _NoRangeTickMarkShape extends RangeSliderTickMarkShape {
  const _NoRangeTickMarkShape();

  @override
  Size getPreferredSize({
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
  }) => Size.zero;

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset startThumbCenter,
    required Offset endThumbCenter,
    bool isEnabled = false,
    required TextDirection textDirection,
  }) {}
}

/// Formats values with as many decimals as the range needs, so that the
/// text keeps the same width while the thumb moves.
///
/// Internal to the package (hidden from the public API): also used by
/// `SDGAFilterSection.rangeSlider` for its screen-reader values.
String Function(double) sdgaDefaultSliderFormatter(
  double min,
  double max,
  int? divisions,
) {
  final double range = max - min;
  int decimals;
  if (divisions != null) {
    // Enough decimals for one step, up to 2.
    final double step = range / divisions;
    decimals = 2;
    for (var d = 0; d < 2; d++) {
      final double scaled = step * math.pow(10, d);
      if ((scaled - scaled.roundToDouble()).abs() < 1e-9) {
        decimals = d;
        break;
      }
    }
  } else if (range >= 100) {
    decimals = 0;
  } else if (range >= 10) {
    decimals = 1;
  } else {
    decimals = 2;
  }
  // Whole minimum too, or the steps don't land on whole numbers.
  if (decimals == 0 && min != min.roundToDouble()) decimals = 2;
  return (double value) => value.toStringAsFixed(decimals);
}

/// The value next to the track. It reserves the width of the widest of
/// [reserve] (the formatted minimum and maximum), so the track doesn't
/// change length while the thumb moves.
class _ValueText extends StatelessWidget {
  const _ValueText({
    required this.text,
    required this.reserve,
    required this.alignment,
    required this.enabled,
  });

  final String text;
  final List<String> reserve;
  final AlignmentDirectional alignment;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final TextStyle style = SDGATextStyles.textExtraSmallRegular.copyWith(
      color: enabled
          ? colors.texts.primaryParagraph
          : colors.globals.textDefaultDisabled,
    );
    // The slider announces its value, so the text is hidden from
    // accessibility tools.
    return ExcludeSemantics(
      child: Stack(
        alignment: alignment,
        children: [
          for (final String r in reserve)
            Visibility(
              visible: false,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: Text(r, style: style, maxLines: 1),
            ),
          Text(text, style: style, maxLines: 1),
        ],
      ),
    );
  }
}

/// Lays out the DGA slider field: label, slider row and helper text, 4px
/// apart.
class _SliderField extends StatelessWidget {
  const _SliderField({
    required this.metrics,
    required this.enabled,
    required this.labelText,
    required this.helperText,
    required this.mergeLabel,
    required this.slider,
    this.leading,
    this.trailing,
  });

  final _SliderMetrics metrics;
  final bool enabled;
  final String? labelText;
  final String? helperText;

  /// Whether to merge the label into the slider's semantics node (single
  /// slider). A range slider has a node per thumb, so its label goes on a
  /// container around them instead.
  final bool mergeLabel;
  final Widget slider;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    const Widget gap = SizedBox(height: SDGANumbers.spacingXS);
    final String? labelText = this.labelText;
    final String? helperText = this.helperText;

    final Widget row = Row(
      children: [
        if (leading != null) ...[
          leading!,
          const SizedBox(width: SDGANumbers.spacingSM),
        ],
        Expanded(child: slider),
        if (trailing != null) ...[
          const SizedBox(width: SDGANumbers.spacingSM),
          trailing!,
        ],
      ],
    );

    Widget field = row;
    if (labelText != null) {
      final Widget label = SDGALabel(
        labelText,
        size: metrics.labelSize,
        disabled: !enabled,
      );
      field = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          mergeLabel ? label : ExcludeSemantics(child: label),
          gap,
          row,
        ],
      );
      field = mergeLabel
          ? MergeSemantics(child: field)
          : Semantics(container: true, label: labelText, child: field);
    }

    if (helperText == null) return field;

    final Color helperColor = enabled
        ? colors.texts.primaryParagraph
        : colors.globals.textDefaultDisabled;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field,
        gap,
        Row(
          children: [
            // DGA's helper text uses the "?" (help) icon.
            Icon(SDGAIconsStroke.helpCircle, size: 16, color: helperColor),
            const SizedBox(width: SDGANumbers.spacingMD),
            Expanded(
              child: Text(
                helperText,
                style: metrics.helperStyle.copyWith(color: helperColor),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
