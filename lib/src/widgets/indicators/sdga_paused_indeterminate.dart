// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Shows an indeterminate progress indicator frozen at one frame, for reduced
/// motion.
///
/// Internal to the package: used by `SDGAProgressBar` and by `SDGAProgressRing`
/// (for `SDGACircularProgressBar`'s indeterminate mode), and not exported.
///
/// Flutter's progress indicators don't read
/// [MediaQueryData.disableAnimations]. This passes [builder] a controller that
/// never runs, held at [value] (the point of the animation cycle to show), and
/// mutes the tickers below so the indicator's own unused controller doesn't
/// schedule frames.
class SDGAPausedIndeterminate extends StatefulWidget {
  /// Creates a paused indeterminate indicator.
  const SDGAPausedIndeterminate({
    super.key,
    required this.value,
    required this.builder,
  });

  /// The point of the indeterminate animation cycle to show, from 0 to 1.
  final double value;

  /// Builds the indicator with the paused controller.
  final Widget Function(AnimationController controller) builder;

  @override
  State<SDGAPausedIndeterminate> createState() =>
      _SDGAPausedIndeterminateState();
}

class _SDGAPausedIndeterminateState extends State<SDGAPausedIndeterminate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: widget.value,
  );

  @override
  void didUpdateWidget(SDGAPausedIndeterminate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) _controller.value = widget.value;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      TickerMode(enabled: false, child: widget.builder(_controller));
}
