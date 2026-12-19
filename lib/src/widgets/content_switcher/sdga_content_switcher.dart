import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// A widget that displays a content switcher, allowing the user
/// to switch between different items.
///
/// The [SDGAContentSwitcher] widget provides a tabbed interface
/// for switching between multiple items. It displays a list of
/// items as tabs, and the user can select one of them to display
/// its corresponding content.
///
/// {@tool sample}
///
/// ```dart
/// SDGAContentSwitcher<int>(
///   items: [1, 2, 3],
///   selectedItem: 2,
///   getText: (item) => 'Item $item',
///   onChanged: (item) {
///     print('Selected item: $item');
///   },
///   scrollable: true,
/// )
/// ```
/// {@end-tool}
class SDGAContentSwitcher<T> extends StatelessWidget {
  /// Creates a [SDGAContentSwitcher] widget
  ///
  /// The [SDGAContentSwitcher] widget itself does not maintain any
  /// state. Instead, when the selected item changes, the widget calls
  /// the [onChanged] callback. Most widgets that use the [SDGAContentSwitcher]
  /// will listen for the [onChanged] callback and rebuild the content switcher
  /// with a new [selectedItem] value to update the visual appearance and display
  /// the corresponding content.
  const SDGAContentSwitcher({
    super.key,
    required this.items,
    required this.selectedItem,
    required this.onChanged,
    required this.getText,
    this.scrollable = true,
    this.onColor = false,
    this.physics,
    this.padding,
  }) : assert(
         items.length > 0,
         'The [items] array must contain at least one item',
       );

  /// The list of items to be displayed in the content switcher.
  ///
  /// This list must contain at least one item.
  final List<T> items;

  /// The currently selected item.
  final T? selectedItem;

  /// Callback function called when the selected item is changed by the user.
  ///
  /// The new selected item is passed as an argument to the callback.
  ///
  /// If this callback is null, the content switcher will be disabled.
  final ValueChanged<T>? onChanged;

  /// A function that converts an item to a string representation for display.
  ///
  /// This function will be used to display the text for each item in the content switcher.
  final String Function(T item) getText;

  /// Determines whether the content switcher should be scrollable.
  ///
  /// If set to `true` (default), the content switcher will be scrollable if the items cannot fit within the available space.
  /// If set to `false`, the segments fill the width. They share it equally
  /// while every label's longest word fits its share; a longer label then
  /// wraps onto up to two lines, between words, and is ellipsized after
  /// that (all segments grow to the same
  /// height). When a word doesn't fit an equal share, as "Appointments" in
  /// three segments on a phone or at a large text size, each segment gets
  /// the width of its longest word and the rest is shared equally, so no
  /// word is broken. When even that is wider than the space, the switcher
  /// scrolls with one-line labels, as when `true`.
  ///
  /// Either way the segments are at least 32 pixels tall and grow with the text size.
  final bool scrollable;

  /// Indicates whether the content switcher is on a darker background.
  final bool onColor;

  /// How the scroll view should respond to user input.
  ///
  /// For example, determines how the scroll view continues to animate after the
  /// user stops dragging the scroll view.
  ///
  /// Defaults to matching platform conventions.
  final ScrollPhysics? physics;

  /// The space around the segments, inside the scroll view. With
  /// `scrollable: false` the segments fill the width less this padding.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final Widget child;
    if (scrollable) {
      // 32 is the minimum height: the segments grow with the text size
      // (WCAG 1.4.4). IntrinsicHeight keeps every segment as tall as the
      // tallest one.
      child = SingleChildScrollView(
        padding: padding,
        physics: physics,
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32.0),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < items.length; i++)
                  _buildTab(i, colors, maxLines: 1),
              ],
            ),
          ),
        ),
      );
    } else {
      // The segments fill the width (see _RenderSegments); when even their
      // longest words don't fit side by side, they keep one-line widths
      // and the scroll view scrolls.
      final _AvailableWidth available = _AvailableWidth();
      final TextDirection direction = Directionality.of(context);
      child = _ReportWidth(
        available: available,
        horizontalPadding: padding?.resolve(direction).horizontal ?? 0,
        child: SingleChildScrollView(
          padding: padding,
          physics: physics,
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 32.0),
            child: _Segments(
              available: available,
              textDirection: Directionality.of(context),
              children: [
                for (int i = 0; i < items.length; i++)
                  _buildTab(i, colors, maxLines: 2),
              ],
            ),
          ),
        ),
      );
    }
    return DefaultTextStyle(
      style: SDGATextStyles.textMediumRegular,
      child: child,
    );
  }

  Widget _buildTab(int index, SDGAColorScheme colors, {required int maxLines}) {
    const Radius radius = Radius.circular(SDGANumbers.radiusMedium);
    final T item = items[index];
    final String text = getText(item);
    final bool startCorner = index == 0;
    final bool endCorner = index == items.length - 1;
    final bool isSelected = selectedItem == item;

    return SDGAAction(
      key: ValueKey(item),
      animationDuration: onColor
          ? Duration.zero
          : const Duration(milliseconds: 100),
      borderRadius: BorderRadiusDirectional.only(
        topStart: startCorner ? radius : Radius.zero,
        bottomStart: startCorner ? radius : Radius.zero,
        topEnd: endCorner ? radius : Radius.zero,
        bottomEnd: endCorner ? radius : Radius.zero,
      ),
      selected: isSelected,
      border: WidgetStateProperty.resolveWith(
        (states) => _getBorder(states, colors),
      ),
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => _getBackgroundColor(states, colors, isSelected),
      ),
      textColor: WidgetStateProperty.resolveWith(
        (states) => _getTextColor(states, colors, isSelected),
      ),
      onTap: onChanged != null ? () => onChanged?.call(item) : null,
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SDGANumbers.spacingLG,
            vertical: SDGANumbers.spacingXS,
          ),
          // Scrolling segments are as wide as their label, so it stays on
          // one line. Filling segments are at least as wide as the longest
          // word and wrap a long label between words.
          child: Text(
            text,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  BoxBorder? _getBorder(Set<WidgetState> states, SDGAColorScheme colors) {
    return SDGAUtils.resolveWidgetState(
      states,
      fallback: null,
      focused: onColor
          ? Border.all(color: colors.borders.white, width: 2)
          : SDGADoubleBorder(
              firstBorder: Border.all(
                color: colors.texts.onColorPrimary,
                width: 3,
              ),
              secondBorder: Border.all(color: colors.borders.black, width: 2),
            ),
    );
  }

  Color? _getBackgroundColor(
    Set<WidgetState> states,
    SDGAColorScheme colors,
    bool isSelected,
  ) {
    return SDGAUtils.resolveWidgetState(
      states,
      fallback: onColor
          ? colors.buttons.backgroundOnColorDefault
          : colors.buttons.backgroundNeutralDefault,
      selected: onColor
          ? colors.buttons.backgroundPrimaryDefault
          : colors.controls.neutralChecked,
      pressed: isSelected
          ? onColor
                ? colors.buttons.backgroundPrimaryPressed
                : colors.buttons.backgroundBlackPressed
          : onColor
          ? colors.buttons.backgroundTransparentPressed
          : colors.buttons.backgroundNeutralPressed,
      focused: isSelected
          ? onColor
                ? colors.buttons.backgroundPrimaryFocused
                : colors.buttons.backgroundBlackFocused
          : onColor
          ? colors.buttons.backgroundOnColorFocused
          : colors.buttons.backgroundNeutralFocused,
      hovered: isSelected
          ? onColor
                ? colors.buttons.backgroundPrimaryHovered
                : colors.buttons.backgroundBlackHovered
          : onColor
          ? colors.buttons.backgroundOnColorHovered
          : colors.buttons.backgroundNeutralHovered,
    );
  }

  Color? _getTextColor(
    Set<WidgetState> states,
    SDGAColorScheme colors,
    bool isSelected,
  ) {
    return SDGAUtils.resolveWidgetState(
      states,
      fallback: onColor
          ? colors.texts.onColorPrimary
          : colors.texts.defaultColor,
      pressed: (isSelected || onColor)
          ? colors.texts.onColorPrimary
          : colors.texts.defaultColor,
      hovered: (isSelected || onColor)
          ? colors.texts.onColorPrimary
          : colors.texts.defaultColor,
      focused: (isSelected || onColor)
          ? colors.texts.onColorPrimary
          : colors.texts.defaultColor,
      selected: colors.texts.onColorPrimary,
      disabled: !isSelected && onColor
          ? colors.globals.textDefaultOnColorDisabled
          : colors.globals.textDefaultDisabled,
    );
  }
}

/// The width the content switcher has, written by [_ReportWidth] before it
/// lays out the scroll view, and read by [_RenderSegments] inside it, whose
/// own constraints are unbounded in the scroll direction.
class _AvailableWidth {
  double width = double.infinity;

  /// The segments, marked for layout when [width] changes: the scroll view
  /// between them gives them the same constraints whatever its width.
  RenderObject? segments;
}

class _ReportWidth extends SingleChildRenderObjectWidget {
  const _ReportWidth({
    required this.available,
    required this.horizontalPadding,
    required super.child,
  });

  final _AvailableWidth available;
  final double horizontalPadding;

  @override
  _RenderReportWidth createRenderObject(BuildContext context) =>
      _RenderReportWidth(available, horizontalPadding);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderReportWidth renderObject,
  ) {
    renderObject
      ..available = available
      ..horizontalPadding = horizontalPadding;
  }
}

class _RenderReportWidth extends RenderProxyBox {
  _RenderReportWidth(this._available, this._horizontalPadding);

  double _horizontalPadding;
  set horizontalPadding(double value) {
    if (value == _horizontalPadding) return;
    _horizontalPadding = value;
    markNeedsLayout();
  }

  _AvailableWidth _available;
  set available(_AvailableWidth value) {
    if (identical(value, _available)) return;
    _available = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final double width = math.max(0, constraints.maxWidth - _horizontalPadding);
    if (width != _available.width) {
      // Mutating the subtree is allowed inside a layout callback.
      invokeLayoutCallback<BoxConstraints>((_) {
        _available.width = width;
        _available.segments?.markNeedsLayout();
      });
    }
    super.performLayout();
  }
}

class _Segments extends MultiChildRenderObjectWidget {
  const _Segments({
    required this.available,
    required this.textDirection,
    required super.children,
  });

  final _AvailableWidth available;
  final TextDirection textDirection;

  @override
  _RenderSegments createRenderObject(BuildContext context) =>
      _RenderSegments(available, textDirection);

  @override
  void updateRenderObject(BuildContext context, _RenderSegments renderObject) {
    renderObject
      ..available = available
      ..textDirection = textDirection;
  }
}

class _SegmentParentData extends ContainerBoxParentData<RenderBox> {}

/// Lays the segments out side by side, all as tall as the tallest one, in
/// the width [_AvailableWidth] reports:
///
/// - equal widths while every segment's longest word fits its share;
/// - otherwise each segment gets the width of its longest word (its min
///   intrinsic width, padding included) and the rest is shared equally, so
///   labels wrap only between words;
/// - when even that is too wide, each segment is as wide as its label on
///   one line, and the scroll view around it scrolls.
class _RenderSegments extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SegmentParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SegmentParentData> {
  _RenderSegments(this._available, this._textDirection) {
    _available.segments = this;
  }

  _AvailableWidth _available;
  set available(_AvailableWidth value) {
    if (identical(value, _available)) return;
    if (identical(_available.segments, this)) _available.segments = null;
    _available = value;
    _available.segments = this;
    markNeedsLayout();
  }

  @override
  void dispose() {
    if (identical(_available.segments, this)) _available.segments = null;
    super.dispose();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SegmentParentData) {
      child.parentData = _SegmentParentData();
    }
  }

  List<RenderBox> get _children {
    final List<RenderBox> result = [];
    RenderBox? child = firstChild;
    while (child != null) {
      result.add(child);
      child = childAfter(child);
    }
    return result;
  }

  List<double> _widths(double available) {
    final List<RenderBox> children = _children;
    if (children.isEmpty) return const [];
    if (!available.isFinite) {
      return [
        for (final RenderBox c in children)
          c.getMaxIntrinsicWidth(double.infinity),
      ];
    }
    final List<double> words = [
      for (final RenderBox c in children)
        c.getMinIntrinsicWidth(double.infinity).ceilToDouble(),
    ];
    final double share = available / children.length;
    if (words.every((double w) => w <= share)) {
      return List<double>.filled(children.length, share);
    }
    final double needed = words.fold(0, (double a, double b) => a + b);
    if (needed <= available) {
      final double extra = (available - needed) / children.length;
      return [for (final double w in words) w + extra];
    }
    return [
      for (final RenderBox c in children)
        c.getMaxIntrinsicWidth(double.infinity).ceilToDouble(),
    ];
  }

  double _availableFor(BoxConstraints constraints) =>
      constraints.hasBoundedWidth ? constraints.maxWidth : _available.width;

  double _height(List<double> widths) {
    double height = 0;
    final List<RenderBox> children = _children;
    for (int i = 0; i < children.length; i++) {
      final double h = children[i].getMaxIntrinsicHeight(widths[i]);
      if (h > height) height = h;
    }
    return height;
  }

  @override
  double computeMinIntrinsicWidth(double height) => _children.fold(
    0,
    (double a, RenderBox c) => a + c.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicWidth(double height) => _children.fold(
    0,
    (double a, RenderBox c) => a + c.getMaxIntrinsicWidth(height),
  );

  @override
  double computeMinIntrinsicHeight(double width) => _height(_widths(width));

  @override
  double computeMaxIntrinsicHeight(double width) => _height(_widths(width));

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final List<double> widths = _widths(_availableFor(constraints));
    final double width = widths.fold(0, (double a, double b) => a + b);
    return constraints.constrain(
      Size(width, math.max(_height(widths), constraints.minHeight)),
    );
  }

  @override
  void performLayout() {
    final List<RenderBox> children = _children;
    final List<double> widths = _widths(_availableFor(constraints));
    // First as tall as each needs, then all as tall as the tallest.
    double height = constraints.minHeight;
    for (int i = 0; i < children.length; i++) {
      children[i].layout(
        BoxConstraints.tightFor(width: widths[i]),
        parentUsesSize: true,
      );
      height = math.max(height, children[i].size.height);
    }
    final double total = widths.fold(0, (double a, double b) => a + b);
    double x = _textDirection == TextDirection.rtl ? total : 0;
    for (int i = 0; i < children.length; i++) {
      children[i].layout(
        BoxConstraints.tight(Size(widths[i], height)),
        parentUsesSize: true,
      );
      final _SegmentParentData data =
          children[i].parentData! as _SegmentParentData;
      if (_textDirection == TextDirection.rtl) {
        x -= widths[i];
        data.offset = Offset(x, 0);
      } else {
        data.offset = Offset(x, 0);
        x += widths[i];
      }
    }
    size = constraints.constrain(Size(total, height));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
