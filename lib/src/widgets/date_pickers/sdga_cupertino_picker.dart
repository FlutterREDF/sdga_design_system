// Derived from cupertino_ui 1.1.8: `CupertinoPicker` and `CupertinoPickerDefaultSelectionOverlay`
// (lib/src/picker.dart).

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

// Eyeballed values comparing with a native picker to produce the right
// curvatures and densities.
const double _kDefaultDiameterRatio = 1.07;
const double _kDefaultPerspective = 0.003;
const double _kSqueeze = 1.45;

// Opacity fraction value that dims the wheel above and below the "magnifier"
// lens.
const double _kOverAndUnderCenterOpacity = 0.447;

// The duration and curve of the tap-to-scroll gesture's animation when a picker
// item is tapped.
//
// Eyeballed from an iPhone 15 Pro simulator running iOS 17.5.
const Duration _kCupertinoPickerTapToScrollDuration = Duration(
  milliseconds: 300,
);
const Curve _kCupertinoPickerTapToScrollCurve = Curves.easeInOut;

/// An SDGA wheel/spinner picker widget following the SDGA design system.
///
/// The [SDGACupertinoPicker] displays a scrollable wheel of items for selection.
/// Items are arranged vertically and the picker calls back when the selected item
/// changes. It provides a native iOS-style interaction with haptic feedback and
/// smooth animations.
///
/// ## Features
///
/// * **Wheel selection**: Scroll vertically to select from a list of items
/// * **Haptic feedback**: iOS-style selection feedback when scrolling (iOS only)
/// * **Tap to scroll**: Tap an item to animate selection to that item
/// * **Configurable overflow**: Items can loop infinitely or stop at boundaries
/// * **Lazy building**: Optional builder-based constructor for large item lists
/// * **Custom overlay**: Configurable selection highlight overlay
/// * **SDGA styling**: Fully integrated with SDGA colors and typography
///
/// ## Examples
///
/// Basic picker with static list:
///
/// ```dart
/// SDGACupertinoPicker(
///   itemExtent: 32.0,
///   onSelectedItemChanged: (int index) {
///     setState(() => selectedIndex = index);
///   },
///   children: List<Widget>.generate(
///     10,
///     (int index) => Center(child: Text('Item $index')),
///   ),
/// )
/// ```
///
/// Looping picker with custom diameter ratio:
///
/// ```dart
/// SDGACupertinoPicker(
///   itemExtent: 40.0,
///   diameterRatio: 1.2,
///   looping: true,
///   onSelectedItemChanged: (int index) {},
///   children: items,
/// )
/// ```
///
/// Large list using builder:
///
/// ```dart
/// SDGACupertinoPicker.builder(
///   itemExtent: 32.0,
///   onSelectedItemChanged: (int index) {},
///   itemBuilder: (context, index) => Center(
///     child: Text(items[index]),
///   ),
///   childCount: items.length,
/// )
/// ```
///
/// ## Layout and Sizing
///
/// The picker sizes itself to its parent. All children are given uniform height
/// as specified by [itemExtent]. The [diameterRatio] controls the perspective
/// effect: smaller values create more pronounced curvature.
///
/// ## Modal Integration
///
/// Typically used with [showCupertinoModalPopup] to display at the bottom of
/// the screen. When showing as a modal, set `semanticsDismissible: true` to
/// allow dismissing via semantics.
///
/// See also:
///
///  * [SDGACupertinoDatePicker], which uses this picker for date/time selection.
///  * [ListWheelScrollView], the underlying scrolling widget.
///  * [CupertinoPicker], the Flutter base class that this widget adapts.
///  * [SDGACupertinoPickerDefaultSelectionOverlay], for the selection highlight.
class SDGACupertinoPicker extends StatefulWidget {
  /// Creates a picker from a fixed list of children widgets.
  ///
  /// The [itemExtent] and [onSelectedItemChanged] are required.
  /// Use [SDGACupertinoPicker.builder] for dynamic or large lists.
  SDGACupertinoPicker({
    super.key,
    this.diameterRatio = _kDefaultDiameterRatio,
    this.scrollController,
    this.squeeze = _kSqueeze,
    this.changeReportingBehavior = ChangeReportingBehavior.onScrollUpdate,
    required this.itemExtent,
    required this.onSelectedItemChanged,
    required List<Widget> children,
    this.selectionOverlay = const SDGACupertinoPickerDefaultSelectionOverlay(),
    bool looping = false,
  }) : assert(
         diameterRatio > 0.0,
         RenderListWheelViewport.diameterRatioZeroMessage,
       ),
       assert(itemExtent > 0),
       assert(squeeze > 0),
       childDelegate = looping
           ? ListWheelChildLoopingListDelegate(children: children)
           : ListWheelChildListDelegate(children: children);

  /// Creates a picker from a builder callback for dynamic or large lists.
  ///
  /// Children are lazily built as they become visible in the viewport,
  /// improving performance for large lists. The [itemBuilder] is called
  /// for each visible index and results are cached for reuse.
  SDGACupertinoPicker.builder({
    super.key,
    this.diameterRatio = _kDefaultDiameterRatio,
    this.scrollController,
    this.squeeze = _kSqueeze,
    this.changeReportingBehavior = ChangeReportingBehavior.onScrollUpdate,
    required this.itemExtent,
    required this.onSelectedItemChanged,
    required NullableIndexedWidgetBuilder itemBuilder,
    int? childCount,
    this.selectionOverlay = const SDGACupertinoPickerDefaultSelectionOverlay(),
  }) : assert(
         diameterRatio > 0.0,
         RenderListWheelViewport.diameterRatioZeroMessage,
       ),
       assert(itemExtent > 0),
       assert(squeeze > 0),
       childDelegate = ListWheelChildBuilderDelegate(
         builder: itemBuilder,
         childCount: childCount,
       );

  /// The perspective ratio between the picker's height and the cylinder diameter.
  ///
  /// Smaller values (closer to 1.0) create more pronounced 3D perspective
  /// curvature in the wheel. Larger values make the wheel flatter.
  ///
  /// Defaults to 1.07 (eyeballed from native iOS pickers).
  final double diameterRatio;

  /// Controller for programmatic access and initial selection.
  ///
  /// Allows reading the currently selected item index, changing the selection
  /// programmatically, and setting the initial selected item.
  ///
  /// If null, an internal [FixedExtentScrollController] is created automatically.
  ///
  /// Defaults to null.
  final FixedExtentScrollController? scrollController;

  /// The fixed height of each picker item.
  ///
  /// All children are given this exact height. Used to calculate scrolling
  /// offsets and item positioning.
  ///
  /// Must be greater than zero.
  final double itemExtent;

  /// The scaling factor that adjusts the apparent distance between items.
  ///
  /// Values greater than 1.0 compress items together (squeeze them), making
  /// the wheel appear denser. Controls the perspective scaling effect.
  ///
  /// Defaults to 1.45.
  final double squeeze;

  /// When the [onSelectedItemChanged] callback fires during scrolling.
  ///
  /// [ChangeReportingBehavior.onScrollUpdate]: Fires continuously as the user scrolls
  ///
  /// [ChangeReportingBehavior.onScrollEnd]: Fires only when scrolling stops
  ///
  /// Defaults to [ChangeReportingBehavior.onScrollUpdate].
  final ChangeReportingBehavior changeReportingBehavior;

  /// Called when the user selects a different item in the picker.
  ///
  /// The callback receives the zero-based index of the newly selected item.
  /// The timing depends on [changeReportingBehavior].
  ///
  /// Defaults to null.
  final ValueChanged<int>? onSelectedItemChanged;

  /// The strategy for building and caching child widgets.
  ///
  /// Automatically created based on the constructor used:
  /// - [SDGACupertinoPicker]: Uses [ListWheelChildListDelegate] or
  ///   [ListWheelChildLoopingListDelegate]
  /// - [SDGACupertinoPicker.builder]: Uses [ListWheelChildBuilderDelegate]
  final ListWheelChildDelegate childDelegate;

  /// The overlay widget highlighting the currently selected item.
  ///
  /// Typically a semi-transparent frame that visually marks which item is
  /// selected. The overlay is vertically centered and sized to match the
  /// item height.
  ///
  /// If null, no overlay is displayed. Defaults to
  /// [SDGACupertinoPickerDefaultSelectionOverlay].
  final Widget? selectionOverlay;

  @override
  State<StatefulWidget> createState() => _SDGACupertinoPickerState();
}

class _SDGACupertinoPickerState extends State<SDGACupertinoPicker> {
  // Initial value set to skip haptic feedback for the first item.
  late int _lastHapticIndex = _effectiveController.initialItem;
  int? _lastMiddlePosition;
  FixedExtentScrollController? _controller;
  bool _enableHapticFeedback = true;

  FixedExtentScrollController get _effectiveController =>
      widget.scrollController ?? _controller!;

  @override
  void initState() {
    super.initState();
    if (widget.scrollController == null) {
      _controller = FixedExtentScrollController();
    }

    _effectiveController.addListener(_handleScroll);
  }

  @override
  void didUpdateWidget(SDGACupertinoPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.scrollController != null && oldWidget.scrollController == null) {
      _controller?.dispose();
      _controller = null;
      widget.scrollController!.addListener(_handleScroll);
    } else if (widget.scrollController == null &&
        oldWidget.scrollController != null) {
      assert(_controller == null);
      oldWidget.scrollController!.removeListener(_handleScroll);
      _controller = FixedExtentScrollController();
      _controller!.addListener(_handleScroll);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    if (widget.scrollController != null) {
      widget.scrollController!.removeListener(_handleScroll);
    }
    super.dispose();
  }

  void _handleHapticFeedback(int index) {
    if (!_enableHapticFeedback) {
      return;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        if (index != _lastHapticIndex) {
          _lastHapticIndex = index;
          HapticFeedback.selectionClick();
          SystemSound.play(SystemSoundType.tick);
        }
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        // No haptic feedback on these platforms.
        return;
    }
  }

  void _handleScroll() {
    final int index = _effectiveController.selectedItem;

    // This switches from the current index to the next index
    // when we pass the middle of the item.
    final double fractionalOffset =
        _effectiveController.offset / widget.itemExtent;
    final int currentPosition = fractionalOffset.floor();

    final double currentItemOffset = fractionalOffset - index;
    // Check that we either passed in the middle of the new item or
    // that we are very close.
    // The second check is to avoid the rounding error when the
    // scroll position is very close to the middle of the item,
    // but not exactly in the middle.
    if (currentPosition != _lastMiddlePosition ||
        currentItemOffset.abs() <= 0.1) {
      // Middle is checked with currentPosition, but we pass the real index
      // to avoid multiple haptics for the same item and to avoid
      // calling haptic feedback when overscrolling.
      _handleHapticFeedback(index);
    }

    _lastMiddlePosition = currentPosition;
  }

  Future<void> _handleChildTap(int index) async {
    _enableHapticFeedback = false;
    await _effectiveController.animateToItem(
      index,
      duration: _kCupertinoPickerTapToScrollDuration,
      curve: _kCupertinoPickerTapToScrollCurve,
    );
    // The picker can be disposed while the animation runs (for example when
    // its route is popped); the controller can't be read after that.
    if (!mounted) {
      return;
    }
    _enableHapticFeedback = true;
    _lastHapticIndex = _effectiveController.selectedItem;
  }

  /// Draws the selectionOverlay.
  Widget _buildSelectionOverlay(Widget selectionOverlay) {
    return IgnorePointer(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints.expand(height: widget.itemExtent),
          child: selectionOverlay,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);

    assert(RenderListWheelViewport.defaultPerspective == _kDefaultPerspective);
    final Widget result = DefaultTextStyle(
      style: SDGATextStyles.textExtraLargeRegular.copyWith(
        color: colors.texts.defaultColor,
      ),
      child: Stack(
        children: <Widget>[
          if (widget.selectionOverlay != null)
            _buildSelectionOverlay(widget.selectionOverlay!),
          Positioned.fill(
            child: _CupertinoPickerSemantics(
              scrollController: _effectiveController,
              child: ListWheelScrollView.useDelegate(
                controller: _effectiveController,
                physics: const FixedExtentScrollPhysics(),
                diameterRatio: widget.diameterRatio,
                overAndUnderCenterOpacity: _kOverAndUnderCenterOpacity,
                itemExtent: widget.itemExtent,
                squeeze: widget.squeeze,
                onSelectedItemChanged: widget.onSelectedItemChanged,
                dragStartBehavior: DragStartBehavior.down,
                changeReportingBehavior: widget.changeReportingBehavior,
                childDelegate: _CupertinoPickerListWheelChildDelegateWrapper(
                  widget.childDelegate,
                  onTappedChild: _handleChildTap,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    return result;
  }
}

/// A default selection overlay for [SDGACupertinoPicker]s.
///
/// It draws a gray rounded rectangle to highlight the currently selected item.
///
/// This widget is typically only used in [SDGACupertinoPicker.selectionOverlay].
/// In a multi-column picker, the selection overlay is a single rounded
/// rectangle that spans the entire multi-column picker.
/// To achieve the same effect using [SDGACupertinoPickerDefaultSelectionOverlay],
/// the additional margin and corner radii on the left or the right side can be
/// disabled by turning off [capStartEdge] and [capEndEdge], so this selection
/// overlay visually connects with selection overlays of adjoining
/// [SDGACupertinoPicker]s (i.e., other "column"s).
///
/// See also:
///
///  * [SDGACupertinoPicker], which uses this widget as its default [SDGACupertinoPicker.selectionOverlay].
class SDGACupertinoPickerDefaultSelectionOverlay extends StatelessWidget {
  /// Creates a selection overlay that highlights the currently selected item
  /// of a [SDGACupertinoPicker].
  ///
  /// The [capStartEdge] and [capEndEdge] arguments decide whether to use
  /// rounded corners on the left and right side of the rectangular
  /// overlay, and they both default to true.
  const SDGACupertinoPickerDefaultSelectionOverlay({
    super.key,
    this.capStartEdge = true,
    this.capEndEdge = true,
  });

  /// Whether to use the default use rounded corners and margin on the start side.
  final bool capStartEdge;

  /// Whether to use the default use rounded corners and margin on the end side.
  final bool capEndEdge;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    const Radius radius = Radius.circular(SDGANumbers.radiusLarge);
    final BorderSide side = BorderSide(
      color: colors.backgrounds.primary,
      width: 2,
    );

    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: SDGAPickerSelectionBorder(
          side: side,
          radius: radius,
          capStart: capStartEdge,
          capEnd: capEndEdge,
        ),
        color: colors.backgrounds.primary50,
      ),
    );
  }
}

// Turns the scroll semantics of the ListView into a single adjustable semantics
// node. This is done by removing all of the child semantics of the scroll
// wheel and using the scroll indexes to look up the current, previous, and
// next semantic label. This label is then turned into the value of a new
// adjustable semantic node, with adjustment callbacks wired to move the
// scroll controller.
class _CupertinoPickerSemantics extends SingleChildRenderObjectWidget {
  const _CupertinoPickerSemantics({
    super.child,
    required this.scrollController,
  });

  final FixedExtentScrollController scrollController;

  @override
  RenderObject createRenderObject(BuildContext context) {
    assert(debugCheckHasDirectionality(context));
    return _RenderCupertinoPickerSemantics(
      scrollController,
      Directionality.of(context),
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderCupertinoPickerSemantics renderObject,
  ) {
    assert(debugCheckHasDirectionality(context));
    renderObject
      ..textDirection = Directionality.of(context)
      ..controller = scrollController;
  }
}

class _RenderCupertinoPickerSemantics extends RenderProxyBox {
  _RenderCupertinoPickerSemantics(
    FixedExtentScrollController controller,
    this._textDirection,
  ) {
    _updateController(null, controller);
  }

  FixedExtentScrollController get controller => _controller;
  late FixedExtentScrollController _controller;
  set controller(FixedExtentScrollController value) =>
      _updateController(_controller, value);

  // This method exists to allow controller to be non-null. It is only called with a null oldValue from constructor.
  void _updateController(
    FixedExtentScrollController? oldValue,
    FixedExtentScrollController value,
  ) {
    if (value == oldValue) {
      return;
    }
    if (oldValue != null) {
      oldValue.removeListener(_handleScrollUpdate);
    } else {
      _currentIndex = value.initialItem;
    }
    value.addListener(_handleScrollUpdate);
    _controller = value;
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (textDirection == value) {
      return;
    }
    _textDirection = value;
    markNeedsSemanticsUpdate();
  }

  int _currentIndex = 0;

  void _handleIncrease() {
    controller.jumpToItem(_currentIndex + 1);
  }

  void _handleDecrease() {
    controller.jumpToItem(_currentIndex - 1);
  }

  void _handleScrollUpdate() {
    if (controller.selectedItem == _currentIndex) {
      return;
    }
    _currentIndex = controller.selectedItem;
    markNeedsSemanticsUpdate();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config.isSemanticBoundary = true;
    config.textDirection = textDirection;
  }

  @override
  void assembleSemanticsNode(
    SemanticsNode node,
    SemanticsConfiguration config,
    Iterable<SemanticsNode> children,
  ) {
    if (children.isEmpty) {
      return super.assembleSemanticsNode(node, config, children);
    }
    final SemanticsNode scrollable = children.first;
    final Map<int, SemanticsNode> indexedChildren = <int, SemanticsNode>{};
    scrollable.visitChildren((SemanticsNode child) {
      assert(child.indexInParent != null);
      indexedChildren[child.indexInParent!] = child;
      return true;
    });
    if (indexedChildren[_currentIndex] == null) {
      return node.updateWith(config: config);
    }
    final String currentLabel = indexedChildren[_currentIndex]!.label;
    // If the current item has an empty label (e.g., wrapped with ExcludeSemantics),
    // don't set any semantics configuration to avoid assertion errors.
    // The semantics system requires that if "value" is empty, "increasedValue"
    // and "decreasedValue" must also be empty, and no increase/decrease actions
    // should be set.
    if (currentLabel.isEmpty) {
      return node.updateWith(config: config);
    }
    config.value = currentLabel;
    final SemanticsNode? previousChild = indexedChildren[_currentIndex - 1];
    final SemanticsNode? nextChild = indexedChildren[_currentIndex + 1];
    // Only set increase/decrease actions if the adjacent item has a non-empty label.
    // Items wrapped with ExcludeSemantics will have empty labels and should not
    // be navigable via accessibility actions.
    if (nextChild != null && nextChild.label.isNotEmpty) {
      config.increasedValue = nextChild.label;
      config.onIncrease = _handleIncrease;
    }
    if (previousChild != null && previousChild.label.isNotEmpty) {
      config.decreasedValue = previousChild.label;
      config.onDecrease = _handleDecrease;
    }
    node.updateWith(config: config);
  }

  @override
  void dispose() {
    super.dispose();
    controller.removeListener(_handleScrollUpdate);
  }
}

class _CupertinoPickerListWheelChildDelegateWrapper
    implements ListWheelChildDelegate {
  _CupertinoPickerListWheelChildDelegateWrapper(
    this._wrapped, {
    required this.onTappedChild,
  });
  final ListWheelChildDelegate _wrapped;
  final void Function(int index) onTappedChild;

  @override
  Widget? build(BuildContext context, int index) {
    final Widget? child = _wrapped.build(context, index);
    if (child == null) {
      return child;
    }
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      excludeFromSemantics: true,
      onTap: () => onTappedChild(index),
      child: child,
    );
  }

  @override
  int? get estimatedChildCount => _wrapped.estimatedChildCount;

  @override
  bool shouldRebuild(
    covariant _CupertinoPickerListWheelChildDelegateWrapper oldDelegate,
  ) => _wrapped.shouldRebuild(oldDelegate._wrapped);

  @override
  int trueIndexOf(int index) => _wrapped.trueIndexOf(index);
}
