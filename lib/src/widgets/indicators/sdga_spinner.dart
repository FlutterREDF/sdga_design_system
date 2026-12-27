// Derived from material_ui 1.14.0: `CircularProgressIndicator` and `_CircularProgressIndicatorPainter`
// (lib/src/progress_indicator.dart).

import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_design_system/src/shared/track_fill.dart';

part 'sdga_spinner_sizes.dart';

const int _kDuration = 500;

/// A widget that displays an animated loading spinner.
///
/// This widget provides a customizable loading indicator that rotates continuously
/// to show an ongoing process. It supports different sizes and styles, and can be
/// made accessible with semantic properties for screen readers.
///
/// ```dart
/// SDGASpinner(
///   size: SDGASpinnerSizes.medium,
///   style: SDGAWidgetStyle.brand,
/// )
/// ```
class SDGASpinner extends StatefulWidget {
  /// Creates an SDGASpinner.
  const SDGASpinner({
    super.key,
    this.style = SDGAWidgetStyle.brand,
    this.size = SDGASpinnerSizes.small,
    this.semanticsLabel,
    this.semanticsValue,
  });

  /// The visual style of the spinner.
  ///
  /// Determines the color scheme and appearance of the spinner. Defaults to
  /// [SDGAWidgetStyle.brand].
  final SDGAWidgetStyle style;

  /// The size configuration for the spinner.
  ///
  /// Controls both the diameter and stroke width of the spinner. Defaults to
  /// [SDGASpinnerSizes.small].
  final SDGASpinnerSizes size;

  /// The [SemanticsProperties.label] for this spinner.
  ///
  /// This value indicates the purpose of the progress bar, and will be
  /// read out by screen readers to indicate the purpose of this progress
  /// indicator.
  final String? semanticsLabel;

  /// The [SemanticsProperties.value] for this spinner.
  ///
  /// This will be used in conjunction with the [semanticsLabel] by
  /// screen reading software to identify the widget, and is primarily
  /// intended for use with determinate spinners to announce
  /// how far along they are.
  final String? semanticsValue;

  @override
  State<SDGASpinner> createState() => _SDGASpinnerState();

  Widget _buildSemanticsWrapper({
    required BuildContext context,
    required Widget child,
  }) {
    return Semantics(
      label: semanticsLabel,
      role: SemanticsRole.loadingSpinner,
      value: semanticsValue,
      child: child,
    );
  }
}

class _SDGASpinnerState extends State<SDGASpinner>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: _kDuration),
      vsync: this,
    );
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        return widget._buildSemanticsWrapper(
          context: context,
          child: SizedBox.square(
            dimension: widget.size.size,
            child: CustomPaint(
              painter: _SpinnerPainter(
                backgroundColor: _getBackgroundColor(colors),
                valueColor: _getColor(colors),
                value: _controller.value,
                strokeWidth: widget.size.strokeWidth,
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getBackgroundColor(SDGAColorScheme colors) {
    switch (widget.style) {
      case SDGAWidgetStyle.neutral:
      case SDGAWidgetStyle.brand:
        return colors.backgrounds.neutral100;
      case SDGAWidgetStyle.onColor:
        return colors.alphas.white30;
    }
  }

  Color _getColor(SDGAColorScheme colors) {
    switch (widget.style) {
      case SDGAWidgetStyle.neutral:
        return colors.backgrounds.black;
      case SDGAWidgetStyle.brand:
        return colors.brandTrackFill;
      case SDGAWidgetStyle.onColor:
        return colors.backgrounds.surfaceOnColor;
    }
  }
}

/// A spinner painted in the ambient [IconTheme] color, for use inside other
/// widgets, such as a loading [SDGAButton]. It has no semantics: the widget
/// that shows it says it is loading.
///
/// Not exported from the package; use [SDGASpinner].
class SDGAIconThemeSpinner extends StatefulWidget {
  /// Creates a spinner [dimension] wide and high.
  const SDGAIconThemeSpinner({
    super.key,
    required this.dimension,
    this.strokeWidth = 2,
  });

  /// The diameter of the spinner.
  final double dimension;

  /// The width of the spinner's stroke.
  final double strokeWidth;

  @override
  State<SDGAIconThemeSpinner> createState() => _SDGAIconThemeSpinnerState();
}

class _SDGAIconThemeSpinnerState extends State<SDGAIconThemeSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    duration: const Duration(milliseconds: _kDuration),
    vsync: this,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color color =
        IconTheme.of(context).color ??
        SDGAColorScheme.of(context).backgrounds.primary;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: widget.dimension,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (BuildContext context, Widget? child) {
            return CustomPaint(
              painter: _SpinnerPainter(
                // The track is the same color, faint, like the onColor
                // style's white track.
                backgroundColor: color.withValues(alpha: color.a * 0.3),
                valueColor: color,
                value: _controller.value,
                strokeWidth: widget.strokeWidth,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  _SpinnerPainter({
    required this.backgroundColor,
    required this.valueColor,
    required this.value,
    required this.strokeWidth,
  });

  final Color backgroundColor;
  final Color valueColor;
  final double value;
  final double strokeWidth;

  static const double _twoPi = math.pi * 2.0;
  static const double _epsilon = .001;
  // Canvas.drawArc(r, 0, 2*PI) doesn't draw anything, so just get close.
  static const double _sweep = _twoPi - _epsilon;
  static const double _startAngle = -math.pi / 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = valueColor
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final Paint backgroundPaint = Paint()
      ..color = backgroundColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    // Inset by half the stroke so the stroke is painted inside the box.
    final Rect arcRect = (Offset.zero & size).deflate(strokeWidth / 2);

    canvas.drawArc(arcRect, 0, _sweep, false, backgroundPaint);

    canvas.drawArc(
      arcRect,
      _startAngle + (value * math.pi * 2),
      math.pi / 2.0,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_SpinnerPainter oldPainter) {
    return oldPainter.backgroundColor != backgroundColor ||
        oldPainter.valueColor != valueColor ||
        oldPainter.value != value ||
        oldPainter.strokeWidth != strokeWidth;
  }
}
