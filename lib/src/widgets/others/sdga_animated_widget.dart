// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class _SDGAAnimatedTween<T> extends Tween<T> {
  _SDGAAnimatedTween({super.begin, super.end, required this.lerpFunction});

  final T Function(T? a, T? b, double t) lerpFunction;

  /// Returns the value this variable has at the given animation clock value.
  @override
  T lerp(double t) => lerpFunction(begin, end, t);
}

/// A widget that implicitly animates changes to a value of type T.
///
/// This widget provides a flexible way to animate between values of any type,
/// using a custom lerp function to define the interpolation. It automatically
/// handles the animation when the value changes.
///
/// ```dart
/// SDGAAnimatedWidget<Color>(
///   duration: const Duration(milliseconds: 200),
///   value: Colors.blue,
///   lerp: (a, b, t) => Color.lerp(a, b, t) ?? Colors.transparent,
///   builder: (context, value, child) => Container(color: value),
/// )
/// ```
class SDGAAnimatedWidget<T> extends ImplicitlyAnimatedWidget {
  /// Creates an SDGAAnimatedWidget.
  ///
  /// The [duration], [value], [lerp], and [builder] parameters must not be null.
  const SDGAAnimatedWidget({
    super.key,
    required super.duration,
    required this.value,
    required this.lerp,
    required this.builder,
    this.child,
  });

  /// The value to animate to.
  ///
  /// When this value changes, the widget will automatically animate from the
  /// old value to this new value.
  final T value;

  /// Function that defines how to interpolate between two values of type T.
  ///
  /// This function is used to calculate intermediate values during animation.
  final T Function(T? a, T? b, double t) lerp;

  /// Optional child widget that will be passed to the builder.
  ///
  /// This child widget will be passed unmodified to the builder as an
  /// optimization when parts of the widget subtree do not depend on the
  /// animation.
  final Widget? child;

  /// Builder function that creates the widget tree.
  ///
  /// Called every time the animation value changes with the current context,
  /// interpolated value, and the optional child widget.
  final Widget Function(BuildContext context, T value, Widget? child) builder;

  @override
  AnimatedWidgetBaseState<SDGAAnimatedWidget> createState() =>
      _SDGAAnimatedWidgetState<T>();
}

class _SDGAAnimatedWidgetState<T>
    extends AnimatedWidgetBaseState<SDGAAnimatedWidget<T>> {
  _SDGAAnimatedTween<T>? _value;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _value =
        visitor(
              _value,
              widget.value,
              (dynamic value) => _SDGAAnimatedTween<T>(
                begin: value as T,
                lerpFunction: widget.lerp,
              ),
            )
            as _SDGAAnimatedTween<T>?;
  }

  @override
  Widget build(BuildContext context) {
    final Animation<double> animation = this.animation;
    _value?.evaluate(animation);
    return widget.builder(context, _value!.evaluate(animation)!, widget.child);
  }
}
