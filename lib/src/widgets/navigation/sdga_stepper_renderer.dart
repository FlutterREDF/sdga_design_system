// Derived from Flutter 3.50.3: `RenderFlex`
// (packages/flutter/lib/src/rendering/flex.dart).

part of 'sdga_stepper.dart';

class _StepperParentData extends ContainerBoxParentData<RenderBox> {}

class _Stepper extends MultiChildRenderObjectWidget {
  const _Stepper({
    super.children,
    this.direction = Axis.horizontal,
    this.constraints,
    this.padding = SDGANumbers.spacingXL,
  });

  final Axis direction;
  final double padding;
  final BoxConstraints? constraints;

  @override
  _RenderStepper createRenderObject(BuildContext context) {
    return _RenderStepper(
      textDirection: Directionality.maybeOf(context),
      direction: direction,
      padding: padding,
      childConstraints: constraints,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderStepper renderObject,
  ) {
    renderObject
      .._textDirection = Directionality.maybeOf(context)
      .._direction = direction
      .._padding = padding
      .._childConstraints = constraints
      ..markNeedsLayout();
  }
}

class _RenderStepper extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _StepperParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _StepperParentData>,
        DebugOverflowIndicatorMixin {
  _RenderStepper({
    required double padding,
    Axis direction = Axis.horizontal,
    TextDirection? textDirection,
    BoxConstraints? childConstraints,
    List<RenderBox>? children,
  }) : _padding = padding,
       _direction = direction,
       _textDirection = textDirection,
       _childConstraints = childConstraints {
    addAll(children);
  }

  double _padding;
  Axis _direction;
  TextDirection? _textDirection;
  BoxConstraints? _childConstraints;

  // Set during layout if overflow occurred on the main axis.
  double _overflow = 0;
  // Check whether any meaningful overflow is present. Values below an epsilon
  // are treated as not overflowing.
  bool get _hasOverflow => _overflow > precisionErrorTolerance;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _StepperParentData) {
      child.parentData = _StepperParentData();
    }
  }

  bool get _isVertical => _direction == Axis.vertical;

  /// The child's natural size along the stepper's axis, given its size
  /// across it.
  double _childMainSize(RenderBox child, double crossSize) => _isVertical
      ? child.getMaxIntrinsicHeight(crossSize)
      : child.getMaxIntrinsicWidth(crossSize);

  /// The (main, cross) size [child] gets in [performLayout] when the steps
  /// have [_childConstraints] (each step is laid out on its own with them).
  (double, double) _constrainedChildSize(RenderBox child) {
    final BoxConstraints c = _childConstraints!;
    final double minMain = (_isVertical ? c.minHeight : c.minWidth) + _padding;
    final double maxMain = (_isVertical ? c.maxHeight : c.maxWidth) + _padding;
    final double minCross = _isVertical ? c.minWidth : c.minHeight;
    final double maxCross = _isVertical ? c.maxWidth : c.maxHeight;
    // A step's indicator stretches to the step's max main size (to draw the
    // line to the next step) when it is bounded.
    double mainSize(double natural) =>
        maxMain.isFinite ? maxMain : clampDouble(natural, minMain, maxMain);
    if (_isVertical) {
      // The width is picked first, then the labels wrap to it.
      final double cross = clampDouble(
        child.getMaxIntrinsicWidth(double.infinity),
        minCross,
        maxCross,
      );
      return (mainSize(child.getMaxIntrinsicHeight(cross)), cross);
    } else {
      final double main = mainSize(child.getMaxIntrinsicWidth(double.infinity));
      final double cross = clampDouble(
        child.getMaxIntrinsicHeight(main),
        minCross,
        maxCross,
      );
      return (main, cross);
    }
  }

  /// The intrinsic size along the stepper's axis, for [crossExtent] across
  /// it.
  ///
  /// Mirrors [_computeSizes]: without [_childConstraints], every step gets
  /// the size of the largest one plus [_padding]. The steps of a horizontal
  /// stepper get an unbounded width (their labels don't wrap), and those of
  /// a vertical one wrap their labels to the available width.
  double _intrinsicMainSize(double crossExtent) {
    if (_childConstraints != null) {
      double total = 0.0;
      for (
        RenderBox? child = firstChild;
        child != null;
        child = childAfter(child)
      ) {
        total += _constrainedChildSize(child).$1;
      }
      return total;
    }
    double largest = 0.0;
    int count = 0;
    for (
      RenderBox? child = firstChild;
      child != null;
      child = childAfter(child)
    ) {
      count++;
      largest = math.max(
        largest,
        _childMainSize(child, _isVertical ? crossExtent : double.infinity),
      );
    }
    return count * (largest + _padding);
  }

  /// The intrinsic size across the stepper's axis. The steps' cross size
  /// doesn't depend on the stepper's main size.
  double _intrinsicCrossSize({required bool min}) {
    double largest = 0.0;
    for (
      RenderBox? child = firstChild;
      child != null;
      child = childAfter(child)
    ) {
      final double cross;
      if (_childConstraints != null) {
        cross = _constrainedChildSize(child).$2;
      } else if (_isVertical) {
        // Labels wrap to the width, so the smallest width is the widest
        // step's min intrinsic width.
        cross = min
            ? child.getMinIntrinsicWidth(double.infinity)
            : child.getMaxIntrinsicWidth(double.infinity);
      } else {
        cross = child.getMaxIntrinsicHeight(double.infinity);
      }
      largest = math.max(largest, cross);
    }
    return largest;
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _isVertical ? _intrinsicCrossSize(min: true) : _intrinsicMainSize(height);

  @override
  double computeMaxIntrinsicWidth(double height) => _isVertical
      ? _intrinsicCrossSize(min: false)
      : _intrinsicMainSize(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _isVertical ? _intrinsicMainSize(width) : _intrinsicCrossSize(min: true);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _isVertical ? _intrinsicMainSize(width) : _intrinsicCrossSize(min: false);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    switch (_direction) {
      case Axis.horizontal:
        return defaultComputeDistanceToHighestActualBaseline(baseline);
      case Axis.vertical:
        return defaultComputeDistanceToFirstActualBaseline(baseline);
    }
  }

  double _getMainSize(Size size) {
    switch (_direction) {
      case Axis.horizontal:
        return size.width;
      case Axis.vertical:
        return size.height;
    }
  }

  BoxConstraints _constraintsForNonFlexChild(BoxConstraints constraints) {
    switch (_direction) {
      case Axis.horizontal:
        return BoxConstraints(maxHeight: constraints.maxHeight);
      case Axis.vertical:
        return BoxConstraints(maxWidth: constraints.maxWidth);
    }
  }

  @override
  @protected
  Size computeDryLayout(covariant BoxConstraints constraints) {
    return _computeSizes(
      constraints: constraints,
      layoutChild: ChildLayoutHelper.dryLayoutChild,
      getBaseline: ChildLayoutHelper.getDryBaseline,
    ).axisSize.toSize(_direction);
  }

  _LayoutSizes _computeSizes({
    required BoxConstraints constraints,
    required ChildLayouter layoutChild,
    required ChildBaselineGetter getBaseline,
  }) {
    final BoxConstraints childConstraints;
    if (_childConstraints != null) {
      final Size padding = Size(_padding, 0).toSize(_direction);
      childConstraints = BoxConstraints(
        minWidth: _childConstraints!.minWidth + padding.width,
        maxWidth: _childConstraints!.maxWidth + padding.width,
        minHeight: _childConstraints!.minHeight + padding.height,
        maxHeight: _childConstraints!.maxHeight + padding.height,
      );
    } else {
      final BoxConstraints nonFlexChildConstraints =
          _constraintsForNonFlexChild(constraints);

      Size largestSize = Size.zero;
      for (
        RenderBox? child = firstChild;
        child != null;
        child = childAfter(child)
      ) {
        final Size childSize = layoutChild(child, nonFlexChildConstraints);
        largestSize = Size(
          math.max(largestSize.width, childSize.width),
          math.max(largestSize.height, childSize.height),
        );
      }
      final Size padding = Size(_padding, 0).toSize(_direction);
      childConstraints = BoxConstraints.tightFor(
        width: largestSize.width + padding.width,
        height: largestSize.height + padding.height,
      );
    }

    Size accumulatedSize = Size.zero;
    for (
      RenderBox? child = firstChild;
      child != null;
      child = childAfter(child)
    ) {
      final Size childSize = layoutChild(
        child,
        childConstraints,
      ).toSize(_direction);
      accumulatedSize = Size(
        accumulatedSize.width + childSize.width,
        math.max(accumulatedSize.height, childSize.height),
      );
    }

    final Size constrainedSize = accumulatedSize.applyConstraints(
      constraints,
      _direction,
    );
    return _LayoutSizes(
      axisSize: constrainedSize,
      mainAxisFreeSpace:
          constrainedSize.mainAxisExtent - accumulatedSize.mainAxisExtent,
    );
  }

  @override
  void performLayout() {
    final BoxConstraints constraints = this.constraints;
    final _LayoutSizes sizes = _computeSizes(
      constraints: constraints,
      layoutChild: ChildLayoutHelper.layoutChild,
      getBaseline: ChildLayoutHelper.getBaseline,
    );

    size = sizes.axisSize.toSize(_direction);
    _overflow = math.max(0.0, -sizes.mainAxisFreeSpace);

    final double remainingSpace = math.max(0.0, sizes.mainAxisFreeSpace);
    final bool flipMainAxis =
        _textDirection == TextDirection.rtl && _direction == Axis.horizontal;
    final RenderBox? Function(RenderBox child) nextChild = flipMainAxis
        ? childBefore
        : childAfter;
    final RenderBox? topLeftChild = flipMainAxis ? lastChild : firstChild;
    double childMainPosition = flipMainAxis ? remainingSpace : 0;

    for (
      RenderBox? child = topLeftChild;
      child != null;
      child = nextChild(child)
    ) {
      final _StepperParentData childParentData =
          child.parentData! as _StepperParentData;
      switch (_direction) {
        case Axis.horizontal:
          childParentData.offset = Offset(childMainPosition, 0.0);
          break;
        case Axis.vertical:
          // Steps sit at the start edge when the stepper is wider than them.
          childParentData.offset = Offset(
            _textDirection == TextDirection.rtl
                ? size.width - child.size.width
                : 0.0,
            childMainPosition,
          );
          break;
      }
      childMainPosition += _getMainSize(child.size);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return defaultHitTestChildren(result, position: position);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_hasOverflow) {
      _paint(context, offset);
      return;
    }

    // There's no point in drawing the children if we're empty.
    if (size.isEmpty) {
      return;
    }

    _clipRectLayer.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      _paint,
      clipBehavior: Clip.none,
      oldLayer: _clipRectLayer.layer,
    );

    assert(() {
      final List<DiagnosticsNode> debugOverflowHints = <DiagnosticsNode>[
        ErrorDescription(
          'The overflowing $runtimeType has an orientation of $_direction.',
        ),
        ErrorDescription(
          'The edge of the $runtimeType that is overflowing has been marked '
          'in the rendering with a yellow and black striped pattern. This is '
          'usually caused by the contents being too big for the $runtimeType.',
        ),
      ];

      // Simulate a child rect that overflows by the right amount. This child
      // rect is never used for drawing, just for determining the overflow
      // location and amount.

      final Rect overflowChildRect;
      switch (_direction) {
        case Axis.horizontal:
          overflowChildRect = Rect.fromLTWH(
            0.0,
            0.0,
            size.width + _overflow,
            0.0,
          );
          break;
        case Axis.vertical:
          overflowChildRect = Rect.fromLTWH(
            0.0,
            0.0,
            0.0,
            size.height + _overflow,
          );
          break;
      }
      paintOverflowIndicator(
        context,
        offset,
        Offset.zero & size,
        overflowChildRect,
        overflowHints: debugOverflowHints,
      );
      return true;
    }());
  }

  void _paint(PaintingContext context, Offset offset) {
    RenderBox? child = firstChild;
    while (child != null) {
      final _StepperParentData childParentData =
          child.parentData! as _StepperParentData;
      context.paintChild(child, childParentData.offset + offset);
      // context.canvas.drawRect(
      //   (childParentData.offset + offset) & child.size,
      //   Paint()
      //     ..color = Colors.red
      //     ..style = PaintingStyle.stroke,
      // );
      child = childParentData.nextSibling;
    }
  }

  final LayerHandle<ClipRectLayer> _clipRectLayer =
      LayerHandle<ClipRectLayer>();

  @override
  void dispose() {
    _clipRectLayer.layer = null;
    super.dispose();
  }
}

extension _SizeExt on Size {
  double get mainAxisExtent => width;

  Size toSize(Axis direction) => _convert(this, direction);

  Size applyConstraints(BoxConstraints constraints, Axis direction) {
    final BoxConstraints effectiveConstraints;
    switch (direction) {
      case Axis.horizontal:
        effectiveConstraints = constraints;
        break;
      case Axis.vertical:
        effectiveConstraints = constraints.flipped;
        break;
    }

    return effectiveConstraints.constrain(this);
  }

  static Size _convert(Size size, Axis direction) {
    switch (direction) {
      case Axis.horizontal:
        return size;
      case Axis.vertical:
        return size.flipped;
    }
  }
}

class _LayoutSizes {
  _LayoutSizes({required this.axisSize, required this.mainAxisFreeSpace});

  final Size axisSize;

  final double mainAxisFreeSpace;
}
