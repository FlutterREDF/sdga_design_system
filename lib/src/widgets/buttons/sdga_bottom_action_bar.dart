import 'dart:math' as math;

import 'package:flutter/foundation.dart' show precisionErrorTolerance;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Scrollbar;
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_design_system/src/shared/max_width_box.dart';

/// The main actions of a screen, side by side, or stacked with the primary
/// action on top when they don't fit side by side.
///
/// Pass the actions in reading order, **the primary one last**: in a row it
/// sits at the end (on the right in English, on the left in Arabic) and each
/// action gets an equal share of the width. When an action doesn't fit its
/// share at its natural width (a narrow window, a long label, large text),
/// the actions stack at full width with the primary one on top.
///
/// It comes in two styles:
///
/// * [SDGABottomActionBar.new], a bar **fixed to the bottom** of the screen,
///   for `SDGAScaffold.bottomNavigationBar`. It has a white background
///   (`backgrounds.white`) and a top border, clears the home indicator, and
///   centers the actions at most [maxWidth] (720) wide. Use it on long screens whose main action
///   must stay in reach while the content scrolls: a service page, a
///   multi-step form.
///
///   ```dart
///   SDGAScaffold(
///     appBar: SDGAAppBar(title: const Text('New application')),
///     body: const ApplicationForm(),
///     bottomNavigationBar: SDGABottomActionBar(
///       children: [
///         SDGAButton(
///           style: SDGAButtonStyle.secondaryOutline,
///           onPressed: _back,
///           child: const Text('Back'),
///         ),
///         SDGAButton(onPressed: _next, child: const Text('Next')),
///       ],
///     ),
///   )
///   ```
///
/// * [SDGABottomActionBar.inline], the same actions **at the end of the
///   content**, without a background or border, for short single-task
///   screens (sign in, a verification code, a result). Put it in a
///   `SliverFillRemaining(hasScrollBody: false)` after the content: on a
///   phone (below 600 wide) it is pushed to the bottom of the screen, in
///   thumb reach and above the keyboard, and scrolls with the content when
///   there is no room; from 600 wide it sits right under the content
///   instead of at the bottom of a tall window.
///
///   ```dart
///   SDGAScaffold(
///     appBar: SDGAAppBar(title: const Text('Sign in')),
///     body: CustomScrollView(
///       slivers: [
///         SliverPadding(
///           padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
///           sliver: SliverToBoxAdapter(child: SignInFields()),
///         ),
///         SliverFillRemaining(
///           hasScrollBody: false,
///           child: SDGABottomActionBar.inline(
///             children: [
///               SDGAButton(onPressed: _signIn, child: const Text('Sign in')),
///             ],
///           ),
///         ),
///       ],
///     ),
///   )
///   ```
///
/// Both have the DGA side padding (16 below 600 wide, 32 from 600), so the
/// actions line up with content padded the same way; see [padding].
///
/// Give it one or two actions, three at most. Destructive actions don't
/// belong in it: put them last in the content, after a confirmation.
///
/// ## Content above the actions
///
/// [header] is shown above the actions, inside the same padding and
/// [maxWidth], 16 above them (`SDGANumbers.spacingXL`). The fixed bar's
/// background, top border and home-indicator clearance wrap both. Use it
/// for what must be done right before the actions, such as an "I reviewed
/// the offer" checkbox above Reject and Accept.
///
/// Prefer an [SDGACheckboxFormField] whose validator requires the box to
/// be checked, with the bar under the same [Form] as the screen, over an
/// Accept button that is disabled until the box is checked: a disabled
/// button doesn't say why it can't be pressed, while the validator's error
/// shows under the checkbox, inside the bar, right above the button.
///
/// ```dart
/// Form(
///   key: _formKey,
///   child: SDGAScaffold(
///     appBar: SDGAAppBar(title: const Text('Offer details')),
///     body: const OfferDetails(),
///     bottomNavigationBar: SDGABottomActionBar(
///       header: SDGACheckboxFormField(
///         labelText: 'I reviewed the offer',
///         validator: (bool? value) =>
///             value == true ? null : 'Confirm that you reviewed the offer',
///       ),
///       children: [
///         SDGAButton(
///           style: SDGAButtonStyle.secondaryOutline,
///           onPressed: _reject,
///           child: const Text('Reject'),
///         ),
///         SDGAButton(
///           onPressed: () {
///             if (_formKey.currentState!.validate()) _accept();
///           },
///           child: const Text('Accept'),
///         ),
///       ],
///     ),
///   ),
/// )
/// ```
///
/// Keep the header short (a checkbox, a line of text): on a phone the fixed
/// bar takes its height from the screen the content scrolls in. A longer
/// header, such as a three-line agreement with a policy link, or a short one
/// with large text, is limited to [headerMaxHeight] (by default a quarter of
/// the screen height in the fixed bar) and scrolls on its own, so the
/// actions stay on the screen. Better still, leave the policy text and its
/// link in the content and keep only the checkbox in the bar.
class SDGABottomActionBar extends StatelessWidget {
  /// Creates a bar fixed to the bottom of the screen, for
  /// `SDGAScaffold.bottomNavigationBar`.
  const SDGABottomActionBar({
    super.key,
    required this.children,
    this.header,
    this.headerMaxHeight,
    this.maxWidth = 720,
    this.padding,
  }) : assert(headerMaxHeight == null || headerMaxHeight > 0),
       _inline = false;

  /// Creates the actions at the end of the content, for a
  /// `SliverFillRemaining(hasScrollBody: false)` after it.
  ///
  /// Given more height than it needs (as in `SliverFillRemaining`), it
  /// aligns the actions at the bottom on a phone (a window below 600 wide)
  /// and at the top from 600. Given an unbounded height (in a `Column` or a
  /// scroll view) it is as tall as the actions and its padding.
  ///
  /// The bottom safe-area inset is added below the padding, so the actions
  /// clear the home indicator when they end the screen.
  const SDGABottomActionBar.inline({
    super.key,
    required this.children,
    this.header,
    this.headerMaxHeight,
    this.maxWidth = 480,
    this.padding,
  }) : assert(headerMaxHeight == null || headerMaxHeight > 0),
       _inline = true;

  /// The actions, usually [SDGAButton]s, in reading order with the primary
  /// action last.
  final List<Widget> children;

  /// Shown above [children], e.g. an agreement checkbox.
  ///
  /// It may be as wide as the actions (at most [maxWidth], inside [padding]),
  /// starts at the start edge, comes before the actions in reading and
  /// focus order, and has 16 (`SDGANumbers.spacingXL`) between it and them.
  /// See "Content above the actions" above.
  final Widget? header;

  /// The most height the [header] takes; a taller header scrolls on its
  /// own, with a scrollbar, inside that height.
  ///
  /// Defaults to a quarter of the screen height
  /// ([defaultHeaderMaxHeightFraction] of [MediaQueryData.size]) for the
  /// fixed bar, so that the actions stay visible on a short phone, in
  /// landscape and with large text, and to no limit for
  /// [SDGABottomActionBar.inline], which scrolls with the content. Pass
  /// [double.infinity] for no limit.
  ///
  /// The checkbox of a header that scrolls is still focused and validated
  /// as usual; focusing it scrolls it into view.
  ///
  /// Since 2.0.0.
  final double? headerMaxHeight;

  /// The part of the screen height the [header] of the fixed bar takes at
  /// most when [headerMaxHeight] is null: a quarter.
  static const double defaultHeaderMaxHeightFraction = 0.25;

  /// The maximum width of the actions, centered in the available width.
  ///
  /// Defaults to 720 (the DGA paragraph width) for the fixed bar and 480
  /// (the width of a sign-in or result screen) for
  /// [SDGABottomActionBar.inline]. Match the width of the content above.
  final double maxWidth;

  /// The space around the actions.
  ///
  /// Defaults to the DGA side padding (16 below 600 wide, 32 from 600) on
  /// both sides, and 12 above and below in the fixed bar, or 24 above (the
  /// gap from the content) and 16 below in [SDGABottomActionBar.inline].
  /// Pass [EdgeInsets.zero] for an inline bar in content that is already
  /// padded.
  final EdgeInsetsGeometry? padding;

  final bool _inline;

  /// Below this window width the bar uses its phone layout (the DGA "Small"
  /// breakpoint).
  static const double compactBreakpoint = SDGABreakpoints.medium;

  @override
  Widget build(BuildContext context) {
    final bool compact = MediaQuery.sizeOf(context).width < compactBreakpoint;
    final double side = compact
        ? SDGANumbers.spacingXL
        : SDGANumbers.spacing4XL;
    final Widget layout = _SDGAActionLayout(
      spacing: SDGANumbers.spacingLG,
      runSpacing: SDGANumbers.spacingMD,
      children: children,
    );
    // Measures the intrinsic height (a SliverFillRemaining sizes an inline
    // bar from it) at most maxWidth wide, as it is laid out.
    final Widget actions = MaxWidthBox(
      maxWidth: maxWidth,
      child: header == null
          ? layout
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SDGABottomActionBarHeader(
                  maxHeight:
                      headerMaxHeight ??
                      (_inline
                          ? double.infinity
                          : MediaQuery.sizeOf(context).height *
                                defaultHeaderMaxHeightFraction),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: header,
                  ),
                ),
                const SizedBox(height: SDGANumbers.spacingXL),
                layout,
              ],
            ),
    );

    if (_inline) {
      return SafeArea(
        top: false,
        left: false,
        right: false,
        child: Padding(
          padding:
              padding ??
              EdgeInsets.fromLTRB(
                side,
                SDGANumbers.spacing3XL,
                side,
                SDGANumbers.spacingXL,
              ),
          child: Align(
            alignment: compact ? Alignment.bottomCenter : Alignment.topCenter,
            child: actions,
          ),
        ),
      );
    }

    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.backgrounds.white,
        border: Border(top: BorderSide(color: colors.borders.neutralSecondary)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding:
              padding ??
              EdgeInsets.symmetric(
                horizontal: side,
                vertical: SDGANumbers.spacingLG,
              ),
          child: Center(heightFactor: 1, child: actions),
        ),
      ),
    );
  }
}

/// The header of an [SDGABottomActionBar]: at most [maxHeight] tall, and
/// scrolling with a scrollbar when it is taller.
class _SDGABottomActionBarHeader extends StatefulWidget {
  const _SDGABottomActionBarHeader({
    required this.maxHeight,
    required this.child,
  });

  final double maxHeight;
  final Widget child;

  @override
  State<_SDGABottomActionBarHeader> createState() =>
      _SDGABottomActionBarHeaderState();
}

class _SDGABottomActionBarHeaderState
    extends State<_SDGABottomActionBarHeader> {
  // Its own controller, so that the header doesn't take the
  // PrimaryScrollController of the screen's content.
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.maxHeight == double.infinity) return widget.child;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: widget.maxHeight),
      child: Scrollbar(
        controller: _controller,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _controller,
          primary: false,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Lays its children out in a row of equal widths when each fits its share
/// at its natural width, or else in a full-width column in reverse order
/// (the last child, the primary action, on top).
class _SDGAActionLayout extends MultiChildRenderObjectWidget {
  const _SDGAActionLayout({
    required this.spacing,
    required this.runSpacing,
    required super.children,
  });

  /// The gap between children in a row.
  final double spacing;

  /// The gap between children in a column.
  final double runSpacing;

  @override
  _RenderSDGAActionLayout createRenderObject(BuildContext context) {
    return _RenderSDGAActionLayout(
      spacing: spacing,
      runSpacing: runSpacing,
      textDirection: Directionality.of(context),
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSDGAActionLayout renderObject,
  ) {
    renderObject
      ..spacing = spacing
      ..runSpacing = runSpacing
      ..textDirection = Directionality.of(context);
  }
}

class _SDGAActionLayoutParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderSDGAActionLayout extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SDGAActionLayoutParentData>,
        RenderBoxContainerDefaultsMixin<
          RenderBox,
          _SDGAActionLayoutParentData
        > {
  _RenderSDGAActionLayout({
    required this._spacing,
    required this._runSpacing,
    required this._textDirection,
  });

  double get spacing => _spacing;
  double _spacing;
  set spacing(double value) {
    if (_spacing == value) return;
    _spacing = value;
    markNeedsLayout();
  }

  double get runSpacing => _runSpacing;
  double _runSpacing;
  set runSpacing(double value) {
    if (_runSpacing == value) return;
    _runSpacing = value;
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
    if (child.parentData is! _SDGAActionLayoutParentData) {
      child.parentData = _SDGAActionLayoutParentData();
    }
  }

  List<RenderBox> get _children {
    final List<RenderBox> result = <RenderBox>[];
    RenderBox? child = firstChild;
    while (child != null) {
      result.add(child);
      child = childAfter(child);
    }
    return result;
  }

  /// The widest natural width of the children.
  double _widestChild() {
    double widest = 0;
    for (final RenderBox child in _children) {
      widest = math.max(widest, child.getMaxIntrinsicWidth(double.infinity));
    }
    return widest;
  }

  /// The width of a row in which every child gets its natural width.
  double _naturalRowWidth() =>
      _widestChild() * childCount + spacing * (childCount - 1);

  /// The width each child gets in a row [width] wide.
  double _slotWidth(double width) =>
      (width - spacing * (childCount - 1)) / childCount;

  /// Whether every child fits its share of a row [width] wide.
  bool _fitsInRow(double width) {
    if (!width.isFinite) return true;
    return _widestChild() <= _slotWidth(width) + precisionErrorTolerance;
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    double widest = 0;
    for (final RenderBox child in _children) {
      widest = math.max(widest, child.getMinIntrinsicWidth(double.infinity));
    }
    return widest;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    if (childCount == 0) return 0;
    return _naturalRowWidth();
  }

  double _height(double width) {
    if (childCount == 0) return 0;
    if (_fitsInRow(width)) {
      final double slot = width.isFinite ? _slotWidth(width) : _widestChild();
      double tallest = 0;
      for (final RenderBox child in _children) {
        tallest = math.max(tallest, child.getMaxIntrinsicHeight(slot));
      }
      return tallest;
    }
    double total = runSpacing * (childCount - 1);
    for (final RenderBox child in _children) {
      total += child.getMaxIntrinsicHeight(width);
    }
    return total;
  }

  @override
  double computeMinIntrinsicHeight(double width) => _height(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _height(width);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    return defaultComputeDistanceToHighestActualBaseline(baseline);
  }

  // The highest baseline of the children at their dry offsets, like
  // [computeDistanceToActualBaseline] after layout.
  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    double? result;
    _layout(
      constraints,
      dry: true,
      onChild: (child, childConstraints, offset) {
        final double? distance = child.getDryBaseline(
          childConstraints,
          baseline,
        );
        if (distance == null) return;
        final double candidate = distance + offset.dy;
        result = result == null ? candidate : math.min(result!, candidate);
      },
    );
    return result;
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    return _layout(constraints, dry: true);
  }

  @override
  void performLayout() {
    size = _layout(
      constraints,
      dry: false,
      onChild: (child, _, offset) {
        (child.parentData! as _SDGAActionLayoutParentData).offset = offset;
      },
    );
  }

  /// Lays the children out, for real or [dry], and returns the size.
  ///
  /// [onChild] gets each child with its constraints and offset.
  Size _layout(
    BoxConstraints constraints, {
    required bool dry,
    void Function(
      RenderBox child,
      BoxConstraints childConstraints,
      Offset offset,
    )?
    onChild,
  }) {
    if (childCount == 0) return constraints.smallest;
    final double width = constraints.maxWidth.isFinite
        ? constraints.maxWidth
        : math.max(constraints.minWidth, _naturalRowWidth());
    final bool row = _fitsInRow(width);

    BoxConstraints constraintsFor(double childWidth) =>
        BoxConstraints.tightFor(width: childWidth);

    Size layoutChild(RenderBox child, BoxConstraints childConstraints) {
      if (dry) return child.getDryLayout(childConstraints);
      child.layout(childConstraints, parentUsesSize: true);
      return child.size;
    }

    final List<RenderBox> children = _children;
    if (row) {
      final double slot = _slotWidth(width);
      final BoxConstraints childConstraints = constraintsFor(slot);
      final List<double> heights = [
        for (final RenderBox child in children)
          layoutChild(child, childConstraints).height,
      ];
      final double height = heights.fold(0, math.max);
      if (onChild != null) {
        for (var i = 0; i < children.length; i++) {
          final double start = i * (slot + spacing);
          final double x = textDirection == TextDirection.ltr
              ? start
              : width - start - slot;
          onChild(
            children[i],
            childConstraints,
            Offset(x, (height - heights[i]) / 2),
          );
        }
      }
      return constraints.constrain(Size(width, height));
    }

    // Stacked: the last child (the primary action) on top.
    final BoxConstraints childConstraints = constraintsFor(width);
    double y = 0;
    for (final RenderBox child in children.reversed) {
      if (child != children.last) y += runSpacing;
      final double height = layoutChild(child, childConstraints).height;
      onChild?.call(child, childConstraints, Offset(0, y));
      y += height;
    }
    return constraints.constrain(Size(width, y));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return defaultHitTestChildren(result, position: position);
  }
}
