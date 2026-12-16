import 'dart:math' as math;

// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_design_system/src/widgets/indicators/sdga_paused_indeterminate.dart';

const Duration _kValueAnimationDuration = Duration(milliseconds: 300);

// With reduced motion, the indeterminate spin is paused at this point of its
// cycle, where it shows a short arc that reads as "loading", not as a value.
const double _kReducedMotionAnimationValue = 0.55;

// The smallest value passed to the indicator for a non-zero progress, so the
// arc's round caps still paint a dot.
const double _kMinArcValue = 0.001;

/// The ring shared by [SDGACircularProgressBar] and [SDGARadialStepper]: a
/// [CircularProgressIndicator] with round caps that stay inside the arc, a
/// configurable start angle and direction, RTL mirroring and an animated
/// value.
///
/// Not exported from the package; use the widgets above.
class SDGAProgressRing extends StatelessWidget {
  /// Creates a progress ring.
  const SDGAProgressRing({
    super.key,
    required this.value,
    required this.diameter,
    required this.strokeWidth,
    required this.trackColor,
    required this.color,
    this.startAngle = 0.0,
    this.clockwise = true,
    this.semanticsLabel,
    this.semanticsValue,
  });

  /// The progress, from 0.0 to 1.0, or null for an indeterminate spinner.
  ///
  /// Changes are animated, unless [MediaQueryData.disableAnimations] is set.
  final double? value;

  /// The outer diameter of the ring.
  final double diameter;

  /// The width of the ring. The ring is drawn inside [diameter].
  final double strokeWidth;

  /// The color of the track behind the arc.
  final Color trackColor;

  /// The color of the arc.
  final Color color;

  /// Where the arc starts in left-to-right layouts, in radians clockwise
  /// from 12 o'clock. For example `-pi / 2` starts at 9 o'clock.
  final double startAngle;

  /// Whether the arc grows clockwise in left-to-right layouts.
  ///
  /// In right-to-left layouts the whole ring is mirrored: the start angle
  /// and the direction.
  final bool clockwise;

  /// Passed to [CircularProgressIndicator.semanticsLabel].
  final String? semanticsLabel;

  /// Passed to [CircularProgressIndicator.semanticsValue].
  final String? semanticsValue;

  @override
  Widget build(BuildContext context) {
    final double? target = value?.clamp(0.0, 1.0);
    final bool animate = !MediaQuery.disableAnimationsOf(context);
    if (target == null) {
      if (animate) return _ring(context, null);
      return SDGAPausedIndeterminate(
        value: _kReducedMotionAnimationValue,
        builder: (controller) => _ring(context, null, controller),
      );
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: target),
      duration: animate ? _kValueAnimationDuration : Duration.zero,
      curve: Curves.easeInOut,
      builder: (BuildContext context, double animated, Widget? _) =>
          _ring(context, animated),
    );
  }

  Widget _ring(
    BuildContext context,
    double? value, [
    AnimationController? controller,
  ]) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;

    // CircularProgressIndicator starts at 12 o'clock, grows clockwise and
    // draws its round caps past both ends of the arc. Turn it to the start
    // angle plus one cap, and shorten the arc by two caps, so the rounded
    // ends stay inside the arc. A full ring is drawn whole (two caps meeting
    // would leave a notch), and a tiny value still shows as a dot.
    //
    // A counter-clockwise ring is a mirrored clockwise one, so mirror the
    // start angle too. RTL mirrors the result once more.
    double angle = clockwise ? startAngle : -startAngle;
    double? indicatorValue = value;
    if (value != null) {
      final double radius = (diameter - strokeWidth) / 2;
      final double capAngle = strokeWidth / 2 / radius;
      angle += capAngle;
      if (value < 1.0) {
        indicatorValue = math.max(_kMinArcValue, value - capAngle / math.pi);
      }
    }

    return Transform.flip(
      flipX: rtl == clockwise,
      child: Transform.rotate(
        angle: angle,
        child: CircularProgressIndicator(
          value: indicatorValue,
          controller: controller,
          backgroundColor: trackColor,
          // At 0 even an empty arc would paint a round dot.
          color: value == 0 ? const Color(0x00000000) : color,
          strokeWidth: strokeWidth,
          strokeAlign: CircularProgressIndicator.strokeAlignInside,
          strokeCap: StrokeCap.round,
          // Keep the Material 3 (2024) track gap and padding out of the SDGA
          // look, whatever the app's ProgressIndicatorTheme says.
          trackGap: 0,
          padding: EdgeInsets.zero,
          constraints: BoxConstraints.tight(Size.square(diameter)),
          semanticsLabel: semanticsLabel,
          semanticsValue: semanticsValue,
        ),
      ),
    );
  }
}
