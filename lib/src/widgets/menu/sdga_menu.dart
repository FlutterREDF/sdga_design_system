// Derived from material_ui 1.14.0: `MenuAnchor`, `_Submenu`, `_MenuLayout`
// and `_MenuPanel` (lib/src/menu_anchor.dart), and Flutter 3.50.0's
// `MenuController` (packages/flutter/lib/src/widgets/raw_menu_anchor.dart).

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

part 'sdga_menu_item.dart';
part 'sdga_menu_actions.dart';

// How close to the edge of the safe area the menu will be placed.
const double _kMenuViewPadding = 8;

// The width of a [SDGAMenu.builder] menu whose constraints don't have a tight
// width (its lazily built items can't be measured).
const double _kBuilderMenuWidth = 240;

/// The type of builder function used by [SDGAMenu.builder] to build the
/// widget that the [SDGAMenu] surrounds.
///
/// The `context` is the context that the widget is being built in.
///
/// The `controller` is the [MenuController] that can be used to open and close
/// the menu with.
///
/// The `child` is an optional child supplied as the [SDGAMenu.child]
/// attribute. The child is intended to be incorporated in the result of the
/// function.
typedef SDGAMenuBuilder = Widget Function(
  BuildContext context,
  SDGAMenuController controller,
  Widget? child,
);

/// The type of builder function used by [SDGAMenu.buildItems] to build the
/// widget that the [SDGAMenu] surrounds.
///
/// The `context` is the context that the widget is being built in.
///
/// The `controller` is the [MenuController] that can be used to open and close
/// the menu with.
typedef SDGAMenuBuildItems = List<Widget> Function(
  BuildContext context,
  SDGAMenuController controller,
);

/// Signature for a function that creates a widget for a given index, e.g., in a
/// list, but may return null.
///
/// Used by [SDGAMenu.itemBuilder] and other APIs that
/// use lazily-generated widgets where the child count is not known
/// ahead of time.
///
/// Unlike most builders, this callback can return null, indicating the index
/// is out of range. Whether and when this is valid depends on the semantics
/// of the builder.
typedef SDGAMenuIndexedWidgetBuilder = Widget? Function(
  BuildContext context,
  int index,
);

// Navigation shortcuts that we need to make sure are active when menus are
// open.
const Map<ShortcutActivator, Intent> _kMenuTraversalShortcuts =
    <ShortcutActivator, Intent>{
      SingleActivator(LogicalKeyboardKey.gameButtonA): ActivateIntent(),
      SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
      SingleActivator(LogicalKeyboardKey.tab): NextFocusIntent(),
      SingleActivator(LogicalKeyboardKey.tab, shift: true):
          PreviousFocusIntent(),
      SingleActivator(LogicalKeyboardKey.arrowDown): DirectionalFocusIntent(
        TraversalDirection.down,
      ),
      SingleActivator(LogicalKeyboardKey.arrowUp): DirectionalFocusIntent(
        TraversalDirection.up,
      ),
      SingleActivator(LogicalKeyboardKey.arrowLeft): DirectionalFocusIntent(
        TraversalDirection.left,
      ),
      SingleActivator(LogicalKeyboardKey.arrowRight): DirectionalFocusIntent(
        TraversalDirection.right,
      ),
    };

/// A widget that creates a menu that will open positioned relative
/// to the child.
///
/// SDGAMenu provides a flexible way to display a menu of items, typically
/// triggered by tapping on a child widget.
///
/// ```dart
/// SDGAMenu(
///   buildItems: (context, controller) {
///     return [
///       const SDGAMenuItem.groupTitle(Text('GROUP LABEL')),
///       SDGAMenuItem(
///         onTap: () {},
///         label: const Text('Item Label'),
///         leading: const Icon(SDGAIconsStroke.file01),
///       ),
///       const SDGAMenuItem.divider(),
///       const SDGAMenuItem.groupTitle(Text('GROUP LABEL')),
///       const SDGAMenuItem(
///         label: Text('Item Label'),
///         leading: Icon(SDGAIconsStroke.file01),
///       ),
///     ];
///   },
///   builder: (context, controller, child) {
///     return SDGAButton.icon(
///       icon: const Icon(SDGAIconsStroke.moreHorizontalCircle01),
///       // You can use toggle() to open/close the menu
///       onPressed: () => controller.toggle(),
///       // Or use open() to explicitly open it
///       // onPressed: () => controller.open(),
///     );
///   },
/// );
/// ```
class SDGAMenu extends StatefulWidget {
  /// Creates an SDGAMenu.
  const SDGAMenu({
    super.key,
    this.controller,
    this.childFocusNode,
    this.alignmentOffset,
    this.alignment,
    this.consumeOutsideTap = false,
    this.onOpen,
    this.onClose,
    this.constraints = const BoxConstraints(minWidth: 240),
    this.decoration,
    this.semanticLabel,
    required SDGAMenuBuildItems this.buildItems,
    this.builder,
    this.child,
  }) : itemBuilder = null,
       itemCount = null,
       itemExtent = null;

  /// Creates an SDGAMenu that supports linear array of widgets that are created on demand.
  ///
  /// This constructor is appropriate for menus with a large (or infinite)
  /// number of items because the builder is called only for those items
  /// that are actually visible.
  const SDGAMenu.builder({
    super.key,
    this.controller,
    this.childFocusNode,
    this.alignmentOffset,
    this.alignment,
    this.consumeOutsideTap = false,
    this.onOpen,
    this.onClose,
    this.constraints = const BoxConstraints(minWidth: 240),
    this.decoration,
    this.semanticLabel,
    required SDGAMenuIndexedWidgetBuilder this.itemBuilder,
    this.itemExtent,
    this.itemCount,
    this.builder,
    this.child,
  }) : buildItems = null;

  /// An optional controller that allows opening and closing of the menu from
  /// other widgets.
  final SDGAMenuController? controller;

  /// The [childFocusNode] attribute is the optional [FocusNode] also associated
  /// the [child] or [builder] widget that opens the menu.
  ///
  /// The focus node should be attached to the widget that should receive focus
  /// if keyboard focus traversal moves the focus off of the submenu with the
  /// arrow keys.
  ///
  /// If not supplied, then keyboard traversal from the menu back to the
  /// controlling button when the menu is open is disabled.
  final FocusNode? childFocusNode;

  /// The offset of the menu relative to the alignment origin determined by
  /// [alignment] attribute and the ambient [Directionality].
  ///
  /// Use this for adjustments of the menu placement.
  ///
  /// Increasing [Offset.dy] values of [alignmentOffset] move the menu position
  /// down.
  ///
  /// If the [alignment] is not an [AlignmentDirectional]
  /// (e.g. [Alignment]), then increasing [Offset.dx] values of
  /// [alignmentOffset] move the menu position to the right.
  ///
  /// If the [alignment] is an [AlignmentDirectional],
  /// then in a [TextDirection.ltr] [Directionality], increasing [Offset.dx]
  /// values of [alignmentOffset] move the menu position to the right. In a
  /// [TextDirection.rtl] directionality, increasing [Offset.dx] values of
  /// [alignmentOffset] move the menu position to the left.
  ///
  /// Defaults to [Offset.zero].
  final Offset? alignmentOffset;

  /// Determines the desired alignment of the submenu when opened relative to
  /// the button that opens it.
  ///
  /// If there isn't sufficient space to open the menu with the given alignment,
  /// and there's space on the other side of the button, then the alignment is
  /// swapped to it's opposite (1 becomes -1, etc.), and the menu will try to
  /// appear on the other side of the button. If there isn't enough space there
  /// either, then the menu will be pushed as far over as necessary to display
  /// as much of itself as possible, possibly overlapping the parent button.
  ///
  /// In a [TextDirection.rtl] [Directionality] the menu's top-right corner is
  /// placed at the alignment point, so the menu grows toward the start (left)
  /// side, like [MenuAnchor].
  ///
  /// Defaults to [AlignmentDirectional.bottomStart].
  final AlignmentGeometry? alignment;

  /// Whether or not a tap event that closes the menu will be permitted to
  /// continue on to the gesture arena.
  ///
  /// If false, then tapping outside of a menu when the menu is open will both
  /// close the menu, and allow the tap to participate in the gesture arena. If
  /// true, then it will only close the menu, and the tap event will be
  /// consumed.
  ///
  /// Defaults to false.
  final bool consumeOutsideTap;

  /// A callback that is invoked when the menu is opened.
  final VoidCallback? onOpen;

  /// A callback that is invoked when the menu is closed.
  final VoidCallback? onClose;

  /// The constraints to impose on the menu
  ///
  /// The menu created by the default constructor sizes itself to its widest
  /// item within these constraints. The items of a [SDGAMenu.builder] menu are
  /// built lazily and can't be measured up front, so unless these constraints
  /// have a tight width, that menu is 240 pixels wide, clamped to these
  /// constraints (for example, [BoxConstraints.minWidth] if it is larger).
  ///
  /// Defaults to `BoxConstraints(minWidth: 240)`
  final BoxConstraints constraints;

  /// The decoration of this menu
  final Decoration? decoration;

  /// The semantic label of the open menu, announced by screen readers as the
  /// name of the menu.
  ///
  /// Defaults to null.
  final String? semanticLabel;

  /// A callback that builds the list of menu items that are the contents
  /// of the menu surrounded by this [SDGAMenu].
  ///
  /// See also:
  ///
  ///  * [SDGAMenuItem], a widget that follow the menu item guidelines.
  final SDGAMenuBuildItems? buildItems;

  /// If non-null, forces the children to have the given extent in the scroll
  /// direction.
  ///
  /// Specifying an [itemExtent] is more efficient than letting the items
  /// determine their own extent because the scrolling machinery can make use of
  /// the foreknowledge of the items's extent to save work, for example when
  /// the scroll position changes drastically.
  final double? itemExtent;

  /// The total number of children this delegate can provide.
  ///
  /// If null, the number of children is determined by the least index for which
  /// [builder] returns null.
  ///
  /// May result in an infinite loop or run out of memory if [childCount] is null
  /// and the [builder] always provides a zero-size widget (such as `Container()`
  /// or `SizedBox.shrink()`). If possible, provide children with non-zero size,
  /// return null from [builder], or set a [childCount].
  final int? itemCount;

  /// Called to build children for the sliver.
  ///
  /// Will be called only for indices greater than or equal to zero and less
  /// than [itemCount] (if [itemCount] is non-null).
  ///
  /// Should return null if asked to build a widget with a greater index than
  /// exists.
  ///
  /// May result in an infinite loop or run out of memory if [itemCount] is null
  /// and the [itemBuilder] always provides a zero-size widget (such as `Container()`
  /// or `SizedBox.shrink()`). If possible, provide children with non-zero size,
  /// return null from [itemBuilder], or set a [itemCount].
  ///
  /// The delegate wraps the children returned by this builder in
  /// [RepaintBoundary] widgets.
  final SDGAMenuIndexedWidgetBuilder? itemBuilder;

  /// The widget that this [SDGAMenu] surrounds.
  ///
  /// Typically this is a button used to open the menu by calling
  /// [SDGAMenuController.open] on the `controller` passed to the builder.
  ///
  /// If not supplied, then the [SDGAMenu] will be the size that its parent
  /// allocates for it.
  final SDGAMenuBuilder? builder;

  /// The optional child to be passed to the [builder].
  ///
  /// Supply this child if there is a portion of the widget tree built in
  /// [builder] that doesn't depend on the `controller` or `context` supplied to
  /// the [builder]. It will be more efficient, since Flutter doesn't then need
  /// to rebuild this child when those change.
  final Widget? child;

  @override
  State<SDGAMenu> createState() => _SDGAMenuState();
}

class _SDGAMenuState extends State<SDGAMenu> with WidgetsBindingObserver {
  // This is the global key that is used later to determine the bounding rect
  // for the anchor's region that the CustomSingleChildLayout's delegate
  // uses to determine where to place the menu on the screen and to avoid the
  // view's edges.
  final OverlayPortalController _overlayController = OverlayPortalController();
  final GlobalKey<_SDGAMenuState> _anchorKey = GlobalKey<_SDGAMenuState>();
  final List<_SDGAMenuState> _anchorChildren = <_SDGAMenuState>[];
  late final FocusScopeNode _menuScopeNode;
  SDGAMenuController? _internalMenuController;
  ScrollPosition? _scrollPosition;
  Offset? _menuPosition;
  _SDGAMenuState? _parent;

  bool get _isOpen => _overlayController.isShowing;
  bool get _isRoot => _parent == null;
  bool get _isTopLevel => _parent?._isRoot ?? false;
  SDGAMenuController get _menuController =>
      widget.controller ?? _internalMenuController!;

  @override
  void didChangeMetrics() {
    if (_isOpen) {
      SchedulerBinding.instance.addPostFrameCallback((timeStamp) {
        if (mounted) {
          setState(() {});
        }
      });
    }
    super.didChangeMetrics();
  }

  @override
  void initState() {
    super.initState();
    _menuScopeNode = FocusScopeNode();
    if (widget.controller == null) {
      _internalMenuController = SDGAMenuController();
    }
    _menuController._attach(this);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_isOpen) {
      _close(inDispose: true);
    }

    _scrollPosition?.removeListener(_handleScroll);
    _scrollPosition = null;

    _parent?._removeChild(this);
    _parent = null;
    _anchorChildren.clear();
    _menuController._detach(this);
    _internalMenuController = null;
    _menuScopeNode.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final _SDGAMenuState? newParent = _SDGAMenuState._maybeOf(context);
    if (newParent != _parent) {
      _parent?._removeChild(this);
      _parent = newParent;
      _parent?._addChild(this);
    }
    _scrollPosition?.removeListener(_handleScroll);
    _scrollPosition = Scrollable.maybeOf(context)?.position;
    _scrollPosition?.addListener(_handleScroll);
  }

  @override
  void didUpdateWidget(SDGAMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._detach(this);
      if (widget.controller != null) {
        _internalMenuController?._detach(this);
        _internalMenuController = null;
        widget.controller?._attach(this);
      } else {
        assert(_internalMenuController == null);
        _internalMenuController = SDGAMenuController().._attach(this);
      }
    }
    assert(_menuController._anchor == this);
  }

  @override
  Widget build(BuildContext context) {
    Widget child = OverlayPortal.overlayChildLayoutBuilder(
      controller: _overlayController,
      overlayChildBuilder:
          (BuildContext context, OverlayChildLayoutInfo layoutInfo) {
            // Transform the anchor rectangle using the full transform matrix so
            // the menu follows the anchor when it moves.
            final Rect anchorRect = MatrixUtils.transformRect(
              layoutInfo.childPaintTransform,
              Offset.zero & layoutInfo.childSize,
            );
            // On web, the menu prefers to open above its anchor, but only when
            // nothing else determines its vertical position.
            final bool preferAbove =
                kIsWeb &&
                _menuPosition == null &&
                widget.alignment == null &&
                widget.alignmentOffset == null;
            if (widget.buildItems != null) {
              final List<Widget> children = widget.buildItems!(
                context,
                _menuController,
              );
              if (children.isEmpty) return const SizedBox();
              return _Submenu(
                anchor: this,
                anchorRect: anchorRect,
                overlaySize: layoutInfo.overlaySize,
                alignment: widget.alignment,
                alignmentOffset: widget.alignmentOffset ?? Offset.zero,
                menuPosition: _menuPosition,
                preferAbove: preferAbove,
                menuChildren: children,
                constraints: widget.constraints,
                decoration: widget.decoration,
                semanticLabel: widget.semanticLabel,
              );
            } else {
              if (widget.itemCount == 0) return const SizedBox();
              return _Submenu.builder(
                anchor: this,
                anchorRect: anchorRect,
                overlaySize: layoutInfo.overlaySize,
                alignment: widget.alignment,
                alignmentOffset: widget.alignmentOffset ?? Offset.zero,
                menuPosition: _menuPosition,
                preferAbove: preferAbove,
                itemExtent: widget.itemExtent,
                itemCount: widget.itemCount,
                itemBuilder: widget.itemBuilder!,
                constraints: widget.constraints,
                decoration: widget.decoration,
                semanticLabel: widget.semanticLabel,
              );
            }
          },
      child: _buildContents(context),
    );

    child = TapRegion(
      groupId: _root,
      consumeOutsideTaps: _root._isOpen && widget.consumeOutsideTap,
      onTapOutside: (PointerDownEvent event) {
        _closeChildren();
      },
      child: child,
    );

    return _SDGAMenuScope(
      anchorKey: _anchorKey,
      anchor: this,
      isOpen: _isOpen,
      child: child,
    );
  }

  Widget _buildContents(BuildContext context) {
    return Actions(
      actions: <Type, Action<Intent>>{
        DirectionalFocusIntent: _MenuDirectionalFocusAction(),
        PreviousFocusIntent: _MenuPreviousFocusAction(),
        NextFocusIntent: _MenuNextFocusAction(),
        DismissIntent: _MenuDismissAction(controller: _menuController),
      },
      child: Builder(
        key: _anchorKey,
        builder: (BuildContext context) {
          return widget.builder?.call(context, _menuController, widget.child) ??
              widget.child ??
              const SizedBox();
        },
      ),
    );
  }

  // Returns the first focusable item in the submenu, where "first" is
  // determined by the focus traversal policy.
  FocusNode? get _firstItemFocusNode {
    if (_menuScopeNode.context == null) {
      return null;
    }
    final FocusTraversalPolicy policy =
        FocusTraversalGroup.maybeOf(_menuScopeNode.context!) ??
        ReadingOrderTraversalPolicy();
    return policy.findFirstFocus(_menuScopeNode, ignoreCurrentFocus: true);
  }

  void _addChild(_SDGAMenuState child) {
    assert(_isRoot);
    assert(!_anchorChildren.contains(child));
    _anchorChildren.add(child);
  }

  void _removeChild(_SDGAMenuState child) {
    assert(_isRoot);
    assert(_anchorChildren.contains(child));
    _anchorChildren.remove(child);
  }

  List<_SDGAMenuState> _getFocusableChildren() {
    if (_parent == null) {
      return <_SDGAMenuState>[];
    }
    return _parent!._anchorChildren.where((_SDGAMenuState menu) {
      return menu.widget.childFocusNode?.canRequestFocus ?? false;
    }).toList();
  }

  _SDGAMenuState? get _nextFocusableSibling {
    final List<_SDGAMenuState> focusable = _getFocusableChildren();
    if (focusable.isEmpty) {
      return null;
    }
    return focusable[(focusable.indexOf(this) + 1) % focusable.length];
  }

  _SDGAMenuState? get _previousFocusableSibling {
    final List<_SDGAMenuState> focusable = _getFocusableChildren();
    if (focusable.isEmpty) {
      return null;
    }
    return focusable[(focusable.indexOf(this) - 1 + focusable.length) %
        focusable.length];
  }

  _SDGAMenuState get _root {
    _SDGAMenuState anchor = this;
    while (anchor._parent != null) {
      anchor = anchor._parent!;
    }
    return anchor;
  }

  _SDGAMenuState get _topLevel {
    _SDGAMenuState handle = this;
    while (handle._parent != null && !handle._parent!._isTopLevel) {
      handle = handle._parent!;
    }
    return handle;
  }

  void _childChangedOpenState() {
    _parent?._childChangedOpenState();
    assert(mounted);
    if (SchedulerBinding.instance.schedulerPhase !=
        SchedulerPhase.persistentCallbacks) {
      setState(() {
        // Mark dirty now, but only if not in a build.
      });
    } else {
      SchedulerBinding.instance.addPostFrameCallback((Duration _) {
        if (!mounted) {
          return;
        }
        setState(() {
          // Mark dirty after this frame, but only if in a build.
        });
      });
    }
  }

  void _focusButton() {
    if (widget.childFocusNode == null) {
      return;
    }
    widget.childFocusNode!.requestFocus();
  }

  void _handleScroll() {
    // If an ancestor scrolls, and we're a root anchor, then close the menus.
    // Don't just close it on *any* scroll, since we want to be able to scroll
    // menus themselves if they're too big for the view.
    if (_isRoot && _isOpen) {
      final RenderBox box = _root.context.findRenderObject()! as RenderBox;
      // Check if the menu is inside the scroll still or not, if not we close the menu
      final position = _getPosition(box);
      if (position == null) {
        _close();
      } else {
        double viewportStart = _scrollPosition!.pixels;
        double viewportEnd =
            _scrollPosition!.pixels + _scrollPosition!.viewportDimension;
        if ((position < viewportStart || position > viewportEnd) &&
            (position + box.size.height < viewportStart ||
                position + box.size.height > viewportEnd)) {
          _close();
        } else {
          setState(() {});
        }
      }
    }
  }

  double? _getPosition(RenderObject object) {
    assert(object.attached);
    final RenderAbstractViewport? viewport = RenderAbstractViewport.maybeOf(
      object,
    );

    // If no viewport is found, return.
    if (viewport == null) {
      return null;
    }
    var target = viewport
        .getOffsetToReveal(object, 0.0, axis: _scrollPosition!.axis)
        .offset;
    return target;
  }

  /// Open the menu, optionally at a position relative to the [SDGAMenu].
  ///
  /// Call this when the menu should be shown to the user.
  ///
  /// The optional `position` argument will specify the location of the menu in
  /// the local coordinates of the [SDGAMenu], ignoring any
  /// [MenuStyle.alignment] and/or [SDGAMenu.alignmentOffset] that were
  /// specified.
  void _open({Offset? position}) {
    assert(_menuController._anchor == this);
    if (_isOpen && position == null) {
      return;
    }
    if (_isOpen && position != null) {
      // The menu is already open, but we need to move to another location, so
      // close it first.
      _close();
    }
    _parent?._closeChildren(); // Close all siblings.
    assert(!_overlayController.isShowing);

    _parent?._childChangedOpenState();
    _menuPosition = position;
    _overlayController.show();
    _focusMenuIfAnchorUnfocused();

    widget.onOpen?.call();
    if (mounted &&
        SchedulerBinding.instance.schedulerPhase !=
            SchedulerPhase.persistentCallbacks) {
      setState(() {
        // Mark dirty to ensure UI updates
      });
    }
  }

  // When a root menu without a childFocusNode opens while focus is outside
  // its anchor (for example after a tap or click, which doesn't focus the
  // button), focus the menu's scope so Escape and the arrow keys reach the
  // menu. When the menu closes, its scope goes away and focus returns to
  // where it was.
  void _focusMenuIfAnchorUnfocused() {
    if (!_isRoot || widget.childFocusNode != null) {
      return;
    }
    final FocusScopeNode scope = FocusScope.of(context);
    final BuildContext? focusedContext = scope.focusedChild?.context;
    final bool isAnchorFocused =
        focusedContext != null &&
        focusedContext
                .getInheritedWidgetOfExactType<_SDGAMenuScope>()
                ?.anchor
                ._root ==
            this;
    if (isAnchorFocused) {
      return;
    }
    final FocusNode? initialFocus = FocusManager.instance.primaryFocus;
    SchedulerBinding.instance.addPostFrameCallback((Duration _) {
      if (mounted &&
          _isOpen &&
          FocusManager.instance.primaryFocus == initialFocus) {
        scope.setFirstFocus(_menuScopeNode);
      }
    });
  }

  /// Close the menu.
  ///
  /// Call this when the menu should be closed. Has no effect if the menu is
  /// already closed.
  void _close({bool inDispose = false}) {
    if (!_isOpen) {
      return;
    }
    _closeChildren(inDispose: inDispose);
    // Don't hide if we're in the middle of a build.
    if (SchedulerBinding.instance.schedulerPhase !=
        SchedulerPhase.persistentCallbacks) {
      _overlayController.hide();
    } else if (!inDispose) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        _overlayController.hide();
      }, debugLabel: 'SDGAMenu.hide');
    }
    if (!inDispose) {
      // Notify that _childIsOpen changed state, but only if not
      // currently disposing.
      _parent?._childChangedOpenState();
      widget.onClose?.call();
      if (mounted &&
          SchedulerBinding.instance.schedulerPhase !=
              SchedulerPhase.persistentCallbacks) {
        setState(() {
          // Mark dirty, but only if mounted and not in a build.
        });
      }
    }
  }

  void _closeChildren({bool inDispose = false}) {
    for (final _SDGAMenuState child in List<_SDGAMenuState>.from(
      _anchorChildren,
    )) {
      child._close(inDispose: inDispose);
    }
  }

  // Returns the active anchor in the given context, if any, and creates a
  // dependency relationship that will rebuild the context when the node
  // changes.
  static _SDGAMenuState? _maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_SDGAMenuScope>()?.anchor;
  }
}

/// A controller to manage a menu created by a [SDGAMenu].
///
/// A [SDGAMenuController] is used to control and interrogate a menu after it has
/// been created, with methods such as [open] and [close], and state accessors
/// like [isOpen].
class SDGAMenuController {
  /// The anchor that this controller controls.
  ///
  /// This is set automatically when a [SDGAMenuController] is given to the anchor
  /// it controls.
  _SDGAMenuState? _anchor;

  /// Whether or not the associated menu is currently open.
  bool get isOpen {
    return _anchor != null && _anchor!._isOpen;
  }

  /// Close the menu that this menu controller is associated with.
  ///
  /// Associating with a menu is done by passing a [SDGAMenuController] to a
  /// [SDGAMenu]. A [SDGAMenuController] is also be received by the
  /// [SDGAMenu.builder] when invoked.
  ///
  /// An open menu closes automatically only when its anchor is scrolled out
  /// of view by an ancestor [Scrollable]. Other scrolling, and changes to the
  /// view's size, reposition the open menu instead of closing it.
  void close() {
    _anchor?._close();
  }

  /// Opens the menu that this menu controller is associated with.
  ///
  /// If `position` is given, then the menu will open at the position given, in
  /// the coordinate space of the [SDGAMenu] this controller is attached to.
  ///
  /// If given, the `position` will override the [SDGAMenu.alignmentOffset]
  /// given to the [SDGAMenu].
  ///
  /// The open menu closes automatically only when its anchor is scrolled out
  /// of view by an ancestor [Scrollable]. Other scrolling, and changes to the
  /// view's size, reposition the open menu instead of closing it.
  void open({Offset? position}) {
    assert(_anchor != null);
    _anchor!._open(position: position);
  }

  /// Toggles the menu open or closed.
  ///
  /// If the menu is currently open, it will be closed. If it is closed,
  /// it will be opened.
  ///
  /// This is equivalent to:
  /// ```dart
  /// if (controller.isOpen) {
  ///   controller.close();
  /// } else {
  ///   controller.open();
  /// }
  /// ```
  ///
  /// If `position` is given and the menu is being opened, then the menu will
  /// open at the position given, in the coordinate space of the [SDGAMenu]
  /// this controller is attached to.
  void toggle({Offset? position}) {
    assert(_anchor != null);
    if (isOpen) {
      close();
    } else {
      open(position: position);
    }
  }

  // ignore: use_setters_to_change_properties
  void _attach(_SDGAMenuState anchor) {
    _anchor = anchor;
  }

  void _detach(_SDGAMenuState anchor) {
    if (_anchor == anchor) {
      _anchor = null;
    }
  }
}

class _SDGAMenuScope extends InheritedWidget {
  const _SDGAMenuScope({
    required super.child,
    required this.anchorKey,
    required this.anchor,
    required this.isOpen,
  });

  final GlobalKey anchorKey;
  final _SDGAMenuState anchor;
  final bool isOpen;

  @override
  bool updateShouldNotify(_SDGAMenuScope oldWidget) {
    return anchorKey != oldWidget.anchorKey ||
        anchor != oldWidget.anchor ||
        isOpen != oldWidget.isOpen;
  }
}

// A widget that defines the menu drawn in the overlay.
class _Submenu extends StatelessWidget {
  const _Submenu({
    required this.anchor,
    required this.anchorRect,
    required this.overlaySize,
    required this.alignment,
    required this.menuPosition,
    required this.preferAbove,
    required this.alignmentOffset,
    required List<Widget> this.menuChildren,
    required this.constraints,
    required this.decoration,
    required this.semanticLabel,
  }) : itemBuilder = null,
       itemCount = null,
       itemExtent = null;

  const _Submenu.builder({
    required this.anchor,
    required this.anchorRect,
    required this.overlaySize,
    required this.alignment,
    required this.menuPosition,
    required this.preferAbove,
    required this.alignmentOffset,
    required this.constraints,
    required this.decoration,
    required this.semanticLabel,
    required this.itemExtent,
    required this.itemCount,
    required SDGAMenuIndexedWidgetBuilder this.itemBuilder,
  }) : menuChildren = null;

  final _SDGAMenuState anchor;
  final Rect anchorRect;
  final Size overlaySize;
  final AlignmentGeometry? alignment;
  final Offset? menuPosition;
  final bool preferAbove;
  final Offset alignmentOffset;
  final List<Widget>? menuChildren;
  final BoxConstraints constraints;
  final Decoration? decoration;
  final String? semanticLabel;
  final double? itemExtent;
  final int? itemCount;
  final SDGAMenuIndexedWidgetBuilder? itemBuilder;

  @override
  Widget build(BuildContext context) {
    // Use the text direction of the context where the button is.
    final TextDirection textDirection = Directionality.of(context);

    // OverlayPortal gives the menu the Overlay's MediaQuery, not the
    // anchor's, so the keyboard inset is there even when the anchor is in a
    // Scaffold body (which removes it).
    final MediaQueryData mediaQuery = MediaQuery.of(context);
    final Widget child;
    if (menuChildren != null) {
      child = _MenuPanel(
        constraints: constraints,
        decoration: decoration,
        semanticLabel: semanticLabel,
        children: menuChildren!,
      );
    } else {
      child = _MenuPanel.builder(
        itemExtent: itemExtent,
        itemCount: itemCount,
        itemBuilder: itemBuilder!,
        constraints: constraints,
        decoration: decoration,
        semanticLabel: semanticLabel,
      );
    }
    return ConstrainedBox(
      constraints: BoxConstraints.loose(overlaySize),
      child: CustomSingleChildLayout(
        delegate: _MenuLayout(
          anchorRect: anchorRect,
          textDirection: textDirection,
          alignment: alignment ?? AlignmentDirectional.bottomStart,
          alignmentOffset: alignmentOffset,
          menuPosition: menuPosition,
          preferAbove: preferAbove,
          avoidBounds: DisplayFeatureSubScreen.avoidBounds(mediaQuery).toSet(),
          mediaQueryData: mediaQuery,
        ),
        child: TapRegion(
          groupId: anchor._root,
          consumeOutsideTaps:
              anchor._root._isOpen && anchor.widget.consumeOutsideTap,
          onTapOutside: (PointerDownEvent event) {
            anchor._close();
          },
          child: MouseRegion(
            cursor: MouseCursor.uncontrolled,
            hitTestBehavior: HitTestBehavior.deferToChild,
            // The Actions and Shortcuts sit above the menu's FocusScope so
            // they also handle keys while the scope itself has focus, as it
            // does right after a tap opens the menu (see _open).
            child: Actions(
              actions: <Type, Action<Intent>>{
                DirectionalFocusIntent: _MenuDirectionalFocusAction(),
                DismissIntent: _MenuDismissAction(
                  controller: anchor._menuController,
                ),
              },
              child: Shortcuts(
                shortcuts: _kMenuTraversalShortcuts,
                child: FocusScope(
                  node: anchor._menuScopeNode,
                  skipTraversal: true,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Positions the menu in the view while trying to keep as much as possible
// visible in the view.
class _MenuLayout extends SingleChildLayoutDelegate {
  const _MenuLayout({
    required this.anchorRect,
    required this.textDirection,
    required this.alignment,
    required this.alignmentOffset,
    required this.menuPosition,
    required this.preferAbove,
    required this.avoidBounds,
    required this.mediaQueryData,
  });

  // Rectangle of underlying button, relative to the overlay's dimensions.
  final Rect anchorRect;

  // Whether to prefer going to the left or to the right.
  final TextDirection textDirection;

  // The alignment to use when finding the ideal location for the menu.
  final AlignmentGeometry alignment;

  // The offset from the alignment position to find the ideal location for the menu.
  final Offset alignmentOffset;

  // The position passed to the open method, if any.
  final Offset? menuPosition;

  // Whether to try placing the menu above the anchor first (the web default
  // when no position, alignment or alignment offset is given).
  final bool preferAbove;

  // List of rectangles that we should avoid overlapping. Unusable screen area.
  final Set<Rect> avoidBounds;

  // Used to ensure the menu is positioned within the safe area and respects
  // view insets such as the software keyboard.
  final MediaQueryData mediaQueryData;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    // The menu can be at most the size of the overlay minus _kMenuViewPadding
    // pixels in each direction.
    return BoxConstraints.loose(constraints.biggest)
        .deflate(const EdgeInsets.all(_kMenuViewPadding));
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    // size: The size of the overlay.
    // childSize: The size of the menu, when fully open, as determined by
    // getConstraintsForChild.
    final Rect overlayRect = mediaQueryData.padding.deflateRect(
      mediaQueryData.viewInsets.deflateRect(Offset.zero & size),
    );
    double x;
    double y;

    if (menuPosition == null) {
      Offset desiredPosition = alignment
          .resolve(textDirection)
          .withinRect(anchorRect);
      final Offset directionalOffset;
      if (alignment is AlignmentDirectional) {
        switch (textDirection) {
          case TextDirection.rtl:
            directionalOffset = Offset(-alignmentOffset.dx, alignmentOffset.dy);
            break;
          case TextDirection.ltr:
            directionalOffset = alignmentOffset;
        }
      } else {
        directionalOffset = alignmentOffset;
      }
      desiredPosition += directionalOffset;
      x = desiredPosition.dx;
      y = desiredPosition.dy;
      switch (textDirection) {
        case TextDirection.rtl:
          x -= childSize.width;
          break;
        case TextDirection.ltr:
          break;
      }
    } else {
      final Offset adjustedPosition = menuPosition! + anchorRect.topLeft;
      x = adjustedPosition.dx + _kMenuViewPadding;
      y = adjustedPosition.dy;
    }

    final Iterable<Rect> subScreens =
        DisplayFeatureSubScreen.subScreensInBounds(overlayRect, avoidBounds);
    final Rect allowedRect = _closestScreen(subScreens, anchorRect.center);
    bool offLeftSide(double x) => x < allowedRect.left;
    bool offRightSide(double x) => x + childSize.width > allowedRect.right;
    bool offTop(double y) => y < allowedRect.top;
    bool offBottom(double y) => y + childSize.height > allowedRect.bottom;
    // Avoid going outside an area defined as the rectangle offset from the
    // edge of the screen by the button padding. If the menu is off of the screen,
    // move the menu to the other side of the button first, and then if it
    // doesn't fit there, then just move it over as much as needed to make it
    // fit.
    if (childSize.width >= allowedRect.width) {
      // It just doesn't fit, so put as much on the screen as possible.
      x = allowedRect.left;
    } else {
      if (offLeftSide(x)) {
        x = allowedRect.left + _kMenuViewPadding;
      } else if (offRightSide(x)) {
        x = allowedRect.right - childSize.width - _kMenuViewPadding;
      }
    }

    // Handle vertical positioning with web platform consideration
    if (preferAbove) {
      // For web, try to position above the anchor first
      final double aboveY =
          anchorRect.top - childSize.height - _kMenuViewPadding;
      if (!offTop(aboveY)) {
        // If it fits above, place it there
        y = aboveY;
      } else if (!offBottom(anchorRect.bottom)) {
        // If it doesn't fit above but fits below, place it below
        y = anchorRect.bottom;
      } else {
        // If neither works, place it as high as possible while keeping it visible
        y = allowedRect.top;
      }
    } else if (childSize.height >= allowedRect.height) {
      // Too tall to fit, fit as much on as possible.
      y = allowedRect.top;
    } else {
      if (offTop(y)) {
        final double newY = anchorRect.bottom;
        if (!offBottom(newY)) {
          y = newY;
        } else {
          y = allowedRect.top;
        }
      } else if (offBottom(y)) {
        final double newY =
            anchorRect.top - childSize.height - _kMenuViewPadding;
        if (!offTop(newY)) {
          y = newY;
        } else {
          y = allowedRect.bottom - childSize.height;
        }
      }
    }
    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_MenuLayout oldDelegate) {
    return anchorRect != oldDelegate.anchorRect ||
        textDirection != oldDelegate.textDirection ||
        alignment != oldDelegate.alignment ||
        alignmentOffset != oldDelegate.alignmentOffset ||
        menuPosition != oldDelegate.menuPosition ||
        preferAbove != oldDelegate.preferAbove ||
        mediaQueryData.padding != oldDelegate.mediaQueryData.padding ||
        mediaQueryData.viewInsets != oldDelegate.mediaQueryData.viewInsets ||
        !setEquals(avoidBounds, oldDelegate.avoidBounds);
  }

  Rect _closestScreen(Iterable<Rect> screens, Offset point) {
    Rect closest = screens.first;
    for (final Rect screen in screens) {
      if ((screen.center - point).distance <
          (closest.center - point).distance) {
        closest = screen;
      }
    }
    return closest;
  }
}

/// A widget that manages a list of menu buttons in a menu.
///
/// It sizes itself to the widest/tallest item it contains, and then sizes all
/// the other entries to match.
class _MenuPanel extends StatefulWidget {
  const _MenuPanel({
    required List<Widget> this.children,
    required this.constraints,
    required this.decoration,
    required this.semanticLabel,
  }) : itemBuilder = null,
       itemCount = null,
       itemExtent = null;

  const _MenuPanel.builder({
    required this.itemExtent,
    required this.itemCount,
    required SDGAMenuIndexedWidgetBuilder this.itemBuilder,
    required this.constraints,
    required this.decoration,
    required this.semanticLabel,
  }) : children = null;

  final List<Widget>? children;
  final BoxConstraints constraints;
  final Decoration? decoration;
  final String? semanticLabel;
  final double? itemExtent;
  final int? itemCount;
  final SDGAMenuIndexedWidgetBuilder? itemBuilder;

  @override
  State<_MenuPanel> createState() => _MenuPanelState();
}

class _MenuPanelState extends State<_MenuPanel> {
  ScrollController scrollController = ScrollController();

  // Sizes the menu horizontally. A list of children is measured with
  // [IntrinsicWidth] so the menu is as wide as its widest item. A lazily built
  // [ListView] can't report intrinsic dimensions, so a builder menu without a
  // tight width uses [_kBuilderMenuWidth], clamped to the constraints.
  Widget _sizeToWidth(Widget child) {
    if (widget.children != null) {
      return IntrinsicWidth(child: child);
    }
    if (widget.constraints.hasTightWidth) {
      return child;
    }
    return SizedBox(
      width: widget.constraints.constrainWidth(_kBuilderMenuWidth),
      child: child,
    );
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    // The menu is already positioned within the safe area, so it ignores the
    // view's top and bottom padding.
    final MediaQueryData ambientMediaQuery = MediaQuery.of(context)
        .removePadding(removeTop: true, removeBottom: true);
    // Scrollbar uses MediaQuery.padding as its painter padding, which would
    // inset the thumb from the menu's edge (for example next to a notch in
    // landscape). Remove all the padding for the Scrollbar only and restore
    // the ambient MediaQuery for the items.
    final MediaQueryData scrollbarMediaQuery = ambientMediaQuery.removePadding(
      removeLeft: true,
      removeRight: true,
    );

    Widget child;
    if (widget.children != null) {
      child = SingleChildScrollView(
        controller: scrollController,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: SDGANumbers.spacingMD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            textDirection: Directionality.of(context),
            mainAxisSize: MainAxisSize.min,
            children: widget.children!,
          ),
        ),
      );
    } else {
      child = ListView.builder(
        primary: false,
        itemExtent: widget.itemExtent,
        controller: scrollController,
        itemBuilder: widget.itemBuilder!,
        itemCount: widget.itemCount,
        padding: const EdgeInsets.symmetric(vertical: SDGANumbers.spacingMD),
      );
      if (widget.itemExtent != null &&
          widget.itemCount != null &&
          widget.itemCount! < 5) {
        child = SizedBox(
          height:
              widget.itemExtent! * widget.itemCount! +
              SDGANumbers.spacingMD * 2,
          child: child,
        );
      }
    }
    return ConstrainedBox(
      constraints: widget.constraints,
      child: MediaQuery(
        data: ambientMediaQuery,
        child: _sizeToWidth(
          DecoratedBox(
            decoration:
                widget.decoration ??
                BoxDecoration(
                  color: colors.backgrounds.white,
                  boxShadow: SDGAShadows.shadow2XL,
                  border: Border.all(color: colors.borders.backgroundNeutral),
                  borderRadius: const BorderRadius.all(
                    Radius.circular(SDGANumbers.radiusMedium),
                  ),
                ),
            // Like the panel of a popup menu: a menu node whose items are
            // menu items (see [SDGAMenuItem]).
            child: Semantics(
              role: SemanticsRole.menu,
              container: true,
              explicitChildNodes: true,
              label: widget.semanticLabel,
              child: _SDGAMenuPanelScope(
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context).copyWith(
                    scrollbars: false,
                    overscroll: false,
                    physics: const ClampingScrollPhysics(),
                  ),
                  child: PrimaryScrollController(
                    controller: scrollController,
                    child: MediaQuery(
                      data: scrollbarMediaQuery,
                      child: Scrollbar(
                        thumbVisibility: true,
                        child: MediaQuery(
                          data: ambientMediaQuery,
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Marks the contents of a menu panel, so that an [SDGAMenuItem] only takes
// the menu item semantics role inside a menu (the role requires a menu
// ancestor). SDGAMenuItem is also used outside SDGAMenu, for example in the
// text selection toolbar of SDGATextField.
class _SDGAMenuPanelScope extends InheritedWidget {
  const _SDGAMenuPanelScope({required super.child});

  static bool isIn(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_SDGAMenuPanelScope>() != null;

  @override
  bool updateShouldNotify(_SDGAMenuPanelScope oldWidget) => false;
}
