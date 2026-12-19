import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A `ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth))` that
/// also clamps the width it measures its child's intrinsic height at.
///
/// A `ConstrainedBox` asks its child for its intrinsic height at the full
/// width it is offered, although it lays the child out at most [maxWidth]
/// wide: text then wraps into fewer lines when measured than when laid out,
/// and a parent that sizes from the intrinsic height (a
/// `SliverFillRemaining(hasScrollBody: false)`) gets too small a height.
/// This box measures the child at the width it will lay it out at.
///
/// Internal: not exported. Meant for loose constraints (under an `Align`),
/// where the child is never laid out wider than [maxWidth].
class MaxWidthBox extends SingleChildRenderObjectWidget {
  /// Lays [child] out at most [maxWidth] wide.
  const MaxWidthBox({super.key, required this.maxWidth, super.child})
    : assert(maxWidth >= 0);

  /// The widest the child gets.
  final double maxWidth;

  @override
  RenderMaxWidthBox createRenderObject(BuildContext context) =>
      RenderMaxWidthBox(maxWidth: maxWidth);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderMaxWidthBox renderObject,
  ) {
    renderObject.maxWidth = maxWidth;
  }
}

/// The render object of [MaxWidthBox]: a [RenderConstrainedBox] whose
/// intrinsic heights are measured at most [maxWidth] wide. Its layout,
/// dry layout and intrinsic widths are the [RenderConstrainedBox]'s.
class RenderMaxWidthBox extends RenderConstrainedBox {
  /// Lays its child out at most [maxWidth] wide.
  RenderMaxWidthBox({required double maxWidth, super.child})
    : super(additionalConstraints: BoxConstraints(maxWidth: maxWidth));

  /// The widest the child gets.
  double get maxWidth => additionalConstraints.maxWidth;
  set maxWidth(double value) {
    additionalConstraints = BoxConstraints(maxWidth: value);
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      super.computeMinIntrinsicHeight(math.min(width, maxWidth));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      super.computeMaxIntrinsicHeight(math.min(width, maxWidth));
}
