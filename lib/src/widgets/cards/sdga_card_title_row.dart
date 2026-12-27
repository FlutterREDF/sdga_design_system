part of 'sdga_card.dart';

/// The title row of a card with an [SDGACard.headerAction]: the title block
/// (the title and the description), the action and, on a card toggled from
/// its title row, the chevron slot (on a selectable card whose text comes
/// first, the indicator slot), from the start edge to the end edge.
///
/// The action is laid out at its own width, after the title block, when
/// that is at most half the row: the title block takes the rest, so the
/// title and the description wrap before the action. The action and the end
/// slot ([lineHeight] tall) are centered on the first line of the title,
/// which is [lineHeight] tall: when the action is taller than the line, the
/// title block moves down so that its first line stays centered on the
/// action.
///
/// An action wider than half the row (a long label, or large text) would
/// have to wrap: it goes below the title block instead, at the start edge,
/// and the title block is as wide as on a card without an action.
class _SDGACardTitleRow extends MultiChildRenderObjectWidget {
  const _SDGACardTitleRow({
    required this.lineHeight,
    this.endGap = SDGANumbers.spacingMD,
    this.slotGap = SDGANumbers.spacingXL,
    required super.children,
  }) : assert(children.length == 2 || children.length == 3);

  /// The height of the first line of the title.
  final double lineHeight;

  /// The gap between the action and the end slot: 8 before a chevron, none
  /// before an indicator slot, which is wider than its indicator.
  final double endGap;

  /// The gap between the title block and the end slot when the action is
  /// below the title block: as on a card without an action, 16 before a
  /// chevron, none before an indicator slot.
  final double slotGap;

  @override
  _RenderSDGACardTitleRow createRenderObject(BuildContext context) =>
      _RenderSDGACardTitleRow(
        lineHeight: lineHeight,
        endGap: endGap,
        slotGap: slotGap,
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSDGACardTitleRow renderObject,
  ) {
    renderObject
      ..lineHeight = lineHeight
      ..endGap = endGap
      ..slotGap = slotGap
      ..textDirection = Directionality.of(context);
  }
}

class _SDGACardTitleRowParentData extends ContainerBoxParentData<RenderBox> {}

/// The sizes and positions (from the start edge) of the children of a
/// [_RenderSDGACardTitleRow].
typedef _TitleRowLayout = ({Size size, List<Size> sizes, List<Offset> offsets});

class _RenderSDGACardTitleRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SDGACardTitleRowParentData>,
        RenderBoxContainerDefaultsMixin<
          RenderBox,
          _SDGACardTitleRowParentData
        > {
  _RenderSDGACardTitleRow({
    required this._lineHeight,
    required this._endGap,
    required this._slotGap,
    required this._textDirection,
  });

  /// The gap between the title block and the action, as before the chevron
  /// of a card without an action.
  static const double _titleGap = SDGANumbers.spacingXL;

  /// The gap between the title block and an action below it, as between
  /// the title and the description.
  static const double _belowGap = SDGANumbers.spacingMD;

  double get lineHeight => _lineHeight;
  double _lineHeight;
  set lineHeight(double value) {
    if (_lineHeight == value) return;
    _lineHeight = value;
    markNeedsLayout();
  }

  /// The gap between the action and the end slot.
  double get endGap => _endGap;
  double _endGap;
  set endGap(double value) {
    if (_endGap == value) return;
    _endGap = value;
    markNeedsLayout();
  }

  /// The gap between the title block and the end slot, with the action
  /// below the title block.
  double get slotGap => _slotGap;
  double _slotGap;
  set slotGap(double value) {
    if (_slotGap == value) return;
    _slotGap = value;
    markNeedsLayout();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SDGACardTitleRowParentData) {
      child.parentData = _SDGACardTitleRowParentData();
    }
  }

  List<RenderBox> get _children => getChildrenAsList();

  /// The width left for the title block and the action beside it, in a row
  /// [width] wide with an end slot [slotWidth] wide, if any.
  double _available(double width, double slotWidth, bool hasSlot) =>
      math.max(0.0, width - _titleGap - (hasSlot ? _endGap + slotWidth : 0));

  /// The width of the title block when the action is below it.
  double _stackedBlockWidth(double width, double slotWidth, bool hasSlot) =>
      math.max(0.0, width - (hasSlot ? _slotGap + slotWidth : 0));

  /// Whether the action, [actionWidth] wide at its own width, fits beside
  /// the title block in [available].
  static bool _fitsBeside(double actionWidth, double available) =>
      actionWidth <= available / 2;

  _TitleRowLayout _computeLayout(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
  ) {
    final List<RenderBox> children = _children;
    final bool hasSlot = children.length == 3;
    final double maxWidth = constraints.maxWidth;
    final Size slot = hasSlot
        ? layoutChild(children[2], const BoxConstraints())
        : Size.zero;
    final double available = _available(maxWidth, slot.width, hasSlot);
    final double actionWidth = children[1].getMaxIntrinsicWidth(
      double.infinity,
    );
    if (!_fitsBeside(actionWidth, available)) {
      // Below the title block, at the start edge.
      final double blockWidth = _stackedBlockWidth(
        maxWidth,
        slot.width,
        hasSlot,
      );
      final Size block = layoutChild(
        children[0],
        BoxConstraints.tightFor(width: blockWidth),
      );
      final Size action = layoutChild(
        children[1],
        BoxConstraints(maxWidth: blockWidth),
      );
      final double actionTop = block.height + _belowGap;
      final double height = constraints.constrainHeight(
        math.max(actionTop + action.height, slot.height),
      );
      return (
        size: constraints.constrain(Size(maxWidth, height)),
        sizes: [block, action, if (hasSlot) slot],
        offsets: [
          Offset.zero,
          Offset(0, actionTop),
          if (hasSlot) Offset(maxWidth - slot.width, 0),
        ],
      );
    }
    final Size action = layoutChild(
      children[1],
      BoxConstraints(maxWidth: available / 2),
    );
    final Size block = layoutChild(
      children[0],
      BoxConstraints.tightFor(width: math.max(0.0, available - action.width)),
    );
    // Center the action and the end slot on the title's first line.
    final double shift = (action.height - lineHeight) / 2;
    final double blockTop = math.max(0.0, shift);
    final double actionTop = math.max(0.0, -shift);
    final double height = constraints.constrainHeight(
      math.max(
        blockTop + block.height,
        math.max(actionTop + action.height, blockTop + slot.height),
      ),
    );
    final double actionStart = block.width + _titleGap;
    return (
      size: constraints.constrain(Size(maxWidth, height)),
      sizes: [block, action, if (hasSlot) slot],
      offsets: [
        Offset(0, blockTop),
        Offset(actionStart, actionTop),
        if (hasSlot) Offset(actionStart + action.width + _endGap, blockTop),
      ],
    );
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _computeLayout(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  void performLayout() {
    final _TitleRowLayout layout = _computeLayout(
      constraints,
      ChildLayoutHelper.layoutChild,
    );
    size = layout.size;
    final List<RenderBox> children = _children;
    for (int i = 0; i < children.length; i++) {
      final Offset start = layout.offsets[i];
      final double x = textDirection == TextDirection.ltr
          ? start.dx
          : size.width - start.dx - layout.sizes[i].width;
      (children[i].parentData! as _SDGACardTitleRowParentData).offset = Offset(
        x,
        start.dy,
      );
    }
  }

  double _intrinsicWidth(double Function(RenderBox child) width) {
    final List<RenderBox> children = _children;
    final bool hasSlot = children.length == 3;
    return children.map(width).fold(0.0, (a, b) => a + b) +
        _titleGap +
        (hasSlot ? _endGap : 0);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _intrinsicWidth((child) => child.getMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _intrinsicWidth((child) => child.getMaxIntrinsicWidth(height));

  double _intrinsicHeight(
    double width,
    double Function(RenderBox child, double width) height,
  ) {
    final List<RenderBox> children = _children;
    final bool hasSlot = children.length == 3;
    final double slotWidth = hasSlot
        ? children[2].getMaxIntrinsicWidth(double.infinity)
        : 0;
    final double slotHeight = hasSlot
        ? children[2].getMaxIntrinsicHeight(slotWidth)
        : 0;
    final double available = _available(width, slotWidth, hasSlot);
    final double naturalActionWidth = children[1].getMaxIntrinsicWidth(
      double.infinity,
    );
    if (!_fitsBeside(naturalActionWidth, available)) {
      final double blockWidth = _stackedBlockWidth(width, slotWidth, hasSlot);
      return math.max(
        height(children[0], blockWidth) +
            _belowGap +
            height(children[1], blockWidth),
        slotHeight,
      );
    }
    final double action = height(children[1], naturalActionWidth);
    final double block = height(children[0], available - naturalActionWidth);
    final double shift = (action - lineHeight) / 2;
    return math.max(
      math.max(0.0, shift) + math.max(block, slotHeight),
      math.max(0.0, -shift) + action,
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _intrinsicHeight(width, (child, w) => child.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _intrinsicHeight(width, (child, w) => child.getMaxIntrinsicHeight(w));

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final RenderBox block = firstChild!;
    final double? distance = block.getDistanceToActualBaseline(baseline);
    if (distance == null) return null;
    return distance +
        (block.parentData! as _SDGACardTitleRowParentData).offset.dy;
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
