// Derived from material_ui 1.14.0: `TabBar`
// (lib/src/tabs.dart).

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/scheduler.dart';
import 'package:sdga_design_system/src/src.dart';
import 'package:sdga_icons/sdga_icons.dart';

import 'sdga_tab_bar_room.dart';

part 'sdga_tab_wrapper.dart';

const double _kPadding = SDGANumbers.spacingSM;

/// This class represents a single tab item that can be displayed in [SDGATabBar].
class SDGATab {
  /// Creates a tab to be used with [SDGATabBar].
  ///
  /// Either [text] or [child] must be specified, but not both.
  const SDGATab({this.text, this.child, this.icon, this.enabled = true})
    : assert(
        (text != null && child == null) || (text == null && child != null),
        'Either text or child must be specified, but not both.',
      );

  /// The text label for this tab.
  ///
  /// If non-null, a [Text] widget will be created with this string.
  /// Either [text] or [child] must be specified.
  final String? text;

  /// The widget to display as the tab's label.
  ///
  /// Typically a [Text] widget.
  /// Either [text] or [child] must be specified.
  ///
  /// {@macro sdga.text_style}
  final Widget? child;

  /// The icon to be displayed before the title.
  ///
  /// Typically an [Icon] widget
  ///
  /// {@macro sdga.icon_style}
  final Widget? icon;

  /// Whether this tab is enabled or not.
  ///
  /// If false, the tab will be disabled and cannot be selected.
  final bool enabled;
}

/// A widget that displays a set of tabs for navigation or content organization.
///
/// The [SDGATabBar] provides a way to organize and navigate between different
/// sections or views in your application. It displays a list of tabs, represented
/// by [SDGATab], and allows the user to switch between them.
///
/// If all tabs cannot fit within the available width of the tab bar, the overflowing
/// tabs will be replaced with a "more" button. Clicking this button will open a
/// menu displaying the overflowing tabs.
///
/// {@tool sample}
/// ```dart
///  SDGATabBar(
///    controller: _tabController,
///    tabs: List.generate(5, (index) {
///      return SDGATab(
///        text: "Tab $index",
///        icon: const Icon(SDGAIconsStroke.home06),
///        enabled: index != 2, // Disable the third tab
///      );
///    }),
///  );
/// ```
/// {@end-tool}
class SDGATabBar extends StatefulWidget implements PreferredSizeWidget {
  /// Creates an [SDGATabBar] widget
  const SDGATabBar({
    super.key,
    this.controller,
    this.size = SDGAWidgetSize.large,
    required this.tabs,
    this.showBottomDivider = true,
    this.direction = Axis.horizontal,
  });

  /// The controller that manages the tab selection state.
  ///
  /// Its [TabController.length] must equal the number of [tabs].
  ///
  /// If null, the nearest [DefaultTabController] ancestor's controller is
  /// used. If there is neither a [controller] nor a [DefaultTabController],
  /// the tab bar throws a [FlutterError] in debug builds.
  final TabController? controller;

  /// Defines the size of this tab bar.
  final SDGAWidgetSize size;

  /// Typically a list of two or more [SDGATab] widgets.
  final List<SDGATab> tabs;

  /// Determines whether to show a divider at the bottom of the tab bar or not.
  final bool showBottomDivider;

  /// The orientation of the tab bar (horizontal or vertical).
  final Axis direction;

  @override
  State<SDGATabBar> createState() => _SDGATabBarState();

  double get _baseHeight => switch (size) {
    SDGAWidgetSize.small => 36.0,
    SDGAWidgetSize.medium => 44.0,
    SDGAWidgetSize.large => 52.0,
  };

  /// The height of the bar at the default text size: 36, 44 or 52 by [size].
  ///
  /// It can't follow the text size of the device. See [preferredHeightFor].
  @override
  Size get preferredSize => Size.fromHeight(_baseHeight);

  /// The height of a horizontal bar at the text size of [context].
  ///
  /// Larger text first takes the space around it, then makes the bar taller
  /// than its [preferredSize]. An [SDGAScaffold] makes room for that when the
  /// bar is the [SDGAAppBar.bottom] of its app bar. In a [Scaffold] or a
  /// [SliverAppBar], reserve the height yourself:
  ///
  /// ```dart
  /// SliverAppBar(
  ///   bottom: PreferredSize(
  ///     preferredSize: Size.fromHeight(tabBar.preferredHeightFor(context)),
  ///     child: tabBar,
  ///   ),
  /// )
  /// ```
  ///
  /// Without that room the bar keeps its [preferredSize] and the labels shrink
  /// to fit.
  double preferredHeightFor(BuildContext context) {
    final TextStyle style = SDGATextStyles.textSmallMedium;
    final double text =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    // Clear of the 3 px indicator.
    return math.max(_baseHeight, text + 2 * SDGANumbers.spacingXS);
  }
}

class _SDGATabBarState extends State<SDGATabBar> {
  Set<int> _invisibleTabs = {};
  TabController? _controller;
  int? _currentIndex;

  bool _debugHasScheduledValidTabsCountCheck = false;

  bool get _controllerIsValid => _controller?.animation != null;

  // The controller is resolved in didChangeDependencies, which runs right
  // after initState: looking up the DefaultTabController in initState is not
  // allowed.

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateTabController();
  }

  @override
  void didUpdateWidget(SDGATabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      _updateTabController();
    }
  }

  @override
  void dispose() {
    if (_controllerIsValid) {
      _controller!.animation!.removeListener(_handleTabControllerAnimationTick);
      _controller!.removeListener(_handleTabControllerTick);
    }
    _controller = null;
    super.dispose();
  }

  void _updateTabController() {
    final TabController? newController =
        widget.controller ?? DefaultTabController.maybeOf(context);
    assert(() {
      if (newController == null) {
        throw FlutterError(
          'No TabController for ${widget.runtimeType}.\n'
          'When creating a ${widget.runtimeType}, you must either provide an explicit '
          'TabController using the "controller" property, or you must ensure that there '
          'is a DefaultTabController above the ${widget.runtimeType}.\n'
          'In this case, there was neither an explicit controller nor a default controller.',
        );
      }
      return true;
    }());

    if (newController == _controller) {
      return;
    }

    if (_controllerIsValid) {
      _controller!.animation!.removeListener(_handleTabControllerAnimationTick);
      _controller!.removeListener(_handleTabControllerTick);
    }
    _controller = newController;
    if (_controller != null) {
      _controller!.animation!.addListener(_handleTabControllerAnimationTick);
      _controller!.addListener(_handleTabControllerTick);
      _currentIndex = _controller!.index;
    }
  }

  // Mirrors Material's TabBar: the controller's length must match the number
  // of tabs. Checked after the frame so a controller and its tabs can be
  // updated in the same frame.
  bool _debugScheduleCheckHasValidTabsCount() {
    if (_debugHasScheduledValidTabsCountCheck) {
      return true;
    }
    WidgetsBinding.instance.addPostFrameCallback((Duration duration) {
      _debugHasScheduledValidTabsCountCheck = false;
      if (!mounted) {
        return;
      }
      assert(() {
        if (_controller != null && _controller!.length != widget.tabs.length) {
          throw FlutterError(
            "Controller's length property (${_controller!.length}) does not match the "
            "number of tabs (${widget.tabs.length}) present in SDGATabBar's tabs property.",
          );
        }
        return true;
      }());
    }, debugLabel: 'SDGATabBar.tabsCountCheck');
    _debugHasScheduledValidTabsCountCheck = true;
    return true;
  }

  void _handleTabControllerAnimationTick() {
    // Animation tick handler - can be used for custom animation effects
    if (!mounted) {
      return;
    }
    // Currently not used, but available for future enhancements
  }

  void _handleTabControllerTick() {
    if (_controller!.index != _currentIndex) {
      _currentIndex = _controller!.index;
    }
    setState(() {
      // Rebuild the tabs after a (potentially animated) index change
      // has completed.
    });
  }

  /// The height of a horizontal bar: what its text needs, or what the app bar
  /// around it has reserved for it.
  double _heightIn(BuildContext context) {
    final double needed = widget.preferredHeightFor(context);
    if (SDGATabBarRoom.existsAt(context)) return needed;
    final PreferredSizeWidget? bottom = context
        .findAncestorWidgetOfExactType<AppBar>()
        ?.bottom;
    if (bottom == null) return needed;
    return math.min(
      needed,
      math.max(widget._baseHeight, bottom.preferredSize.height),
    );
  }

  @override
  Widget build(BuildContext context) {
    assert(_debugScheduleCheckHasValidTabsCount());
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    Widget child;
    switch (widget.direction) {
      case Axis.horizontal:
        child = SizedBox(
          height: _heightIn(context),
          child: LayoutBuilder(
            builder: (context, _) {
              return _TabBarWrapper(
                selectedIndex: _controller?.index ?? -1,
                onVisibleIndicesChanged: (visibleIndices) {
                  Set<int> invisible = {};
                  for (var i = 0; i < widget.tabs.length; i++) {
                    if (!visibleIndices.contains(i)) invisible.add(i);
                  }
                  if (setEquals(invisible, _invisibleTabs)) return;
                  _invisibleTabs = invisible;
                  // The tabs and the "more" button were built with what was
                  // hidden before this layout: build them again, or a button
                  // that just appeared is disabled, and one that is gone can
                  // still be focused and read.
                  SchedulerBinding.instance.addPostFrameCallback((_) {
                    if (mounted) setState(() {});
                  });
                },
                children: List.generate(
                  widget.tabs.length + 1,
                  (index) => index < widget.tabs.length
                      ? _buildTab(context, index)
                      : _buildMoreButton(context),
                ),
              );
            },
          ),
        );
        break;
      case Axis.vertical:
        child = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: List.generate(
            widget.tabs.length,
            (index) => _buildTab(context, index),
          ),
        );
        break;
    }

    if (widget.showBottomDivider) {
      final BorderSide border = BorderSide(
        width: 3,
        color: colors.borders.neutralPrimary,
        strokeAlign: -1,
      );
      return DecoratedBox(
        decoration: BoxDecoration(
          border: SDGAIndicatorBorder(
            padding: 0,
            border: BorderDirectional(
              bottom: widget.direction == Axis.horizontal
                  ? border
                  : BorderSide.none,
              start: widget.direction == Axis.vertical
                  ? border
                  : BorderSide.none,
            ),
          ),
        ),
        child: child,
      );
    } else {
      return child;
    }
  }

  BoxBorder _getBorder(Color color) => SDGAIndicatorBorder(
    padding: widget.direction == Axis.horizontal
        ? _padding.horizontal / 2
        : _padding.vertical / 2,
    border: BorderDirectional(
      bottom: widget.direction == Axis.horizontal
          ? BorderSide(width: 3, color: color)
          : BorderSide.none,
      start: widget.direction == Axis.vertical
          ? BorderSide(width: 3, color: color)
          : BorderSide.none,
    ),
  );

  Widget _buildTab(BuildContext context, int index) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final SDGATab tab = widget.tabs[index];
    final bool isSelected = _controller?.index == index;
    final BoxBorder selectedBorder = _getBorder(colors.backgrounds.primary);
    final bool horizontal = widget.direction == Axis.horizontal;
    final Widget label = tab.child ?? Text(tab.text!);

    Widget builder(bool visible) {
      return MergeSemantics(
        key: SaltedKey(context, index),
        child: Semantics(
          excludeSemantics: !visible,
          button: visible ? true : null,
          enabled: visible ? tab.enabled : null,
          child: SDGAAction(
            canRequestFocus: visible,
            selected: isSelected,
            onTap: tab.enabled && _controller != null
                ? () => _controller!.animateTo(index)
                : null,
            borderRadius: const BorderRadius.all(
              Radius.circular(SDGANumbers.radiusExtraSmall),
            ),
            backgroundColor: WidgetStateProperty.resolveWith(
              (states) => SDGAUtils.resolveWidgetState(
                states,
                fallback: null,
                pressed: colors.buttons.backgroundNeutralPressed,
                hovered: colors.buttons.backgroundNeutralHovered,
              ),
            ),
            textColor: WidgetStateProperty.resolveWith(
              (states) => SDGAUtils.resolveWidgetState(
                states,
                fallback: colors.texts.defaultColor,
                disabled: colors.globals.textDefaultDisabled,
              ),
            ),
            border: WidgetStateProperty.resolveWith(
              (states) => SDGAUtils.resolveWidgetState(
                states,
                fallback: null,
                focused: isSelected
                    ? SDGADoubleBorder(
                        firstBorder: Border.all(
                          color: colors.borders.black,
                          width: 2,
                        ),
                        secondBorder: selectedBorder,
                      )
                    : Border.all(color: colors.borders.black, width: 2),
                pressed: _getBorder(colors.backgrounds.neutral800),
                selected: selectedBorder,
              ),
            ),
            textStyle: WidgetStateProperty.resolveWith(
              (states) => SDGAUtils.resolveWidgetState(
                states,
                fallback: SDGATextStyles.textSmallMedium,
                selected: widget.size == SDGAWidgetSize.large
                    ? SDGATextStyles.textSmallSemiBold
                    : SDGATextStyles.textSmallBold,
              ),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: horizontal ? _heightIn(context) : 0,
              ),
              child: Padding(
                // The height of a horizontal bar includes the space above
                // and below the label, which larger text can take.
                padding: horizontal
                    ? EdgeInsets.symmetric(horizontal: _padding.horizontal / 2)
                    : _padding,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (tab.icon != null) ...[
                      IconTheme.merge(
                        data: const IconThemeData(
                          size: SDGAIconSizes.extraSmall,
                        ),
                        child: tab.icon!,
                      ),
                      const SizedBox(width: SDGANumbers.spacingXS),
                    ],
                    // A text wider than the whole bar, or taller than the room
                    // it has, shrinks to fit: tabs don't wrap. In a vertical
                    // bar it wraps. Other labels lay themselves out.
                    Flexible(
                      child: horizontal && label is Text
                          ? Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: SDGANumbers.spacingXS,
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: label,
                              ),
                            )
                          : label,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (widget.direction == Axis.horizontal) {
      return _buildVisibleAwareWidget(builder);
    } else {
      return builder(true);
    }
  }

  Widget _buildMoreButton(BuildContext context) {
    return _buildVisibleAwareWidget(
      (visible) => SDGAMenu(
        buildItems: (context, controller) {
          return List.generate(_invisibleTabs.length, (index) {
            final int tabIndex = _invisibleTabs.elementAt(index);
            final SDGATab tab = widget.tabs[tabIndex];
            return SDGAMenuItem(
              label: tab.child ?? Text(tab.text!),
              leading: tab.icon,
              onTap: tab.enabled && _controller != null
                  ? () {
                      _controller!.animateTo(tabIndex);
                      controller.close();
                    }
                  : null,
            );
          });
        },
        builder: (context, controller, child) {
          return SDGAButton.icon(
            key: SaltedKey(context, widget.tabs.length),
            isSemanticButton: visible ? true : null,
            canRequestFocus: visible,
            style: SDGAButtonStyle.subtle,
            size: SDGAWidgetSize.medium,
            onPressed: visible ? controller.open : null,
            tooltip: SDGALocalizations.of(context).tabBarMoreTabsLabel,
            icon: const Icon(SDGAIconsStroke.moreHorizontalCircle01),
          );
        },
      ),
    );
  }

  /// A workaround function to check if the widget is currently visible or not
  ///
  /// This is used to disable focus and accessibility in widgets that are hidden
  Widget _buildVisibleAwareWidget(Widget Function(bool visible) builder) {
    return StatefulBuilder(
      builder: (context, setState) {
        final _TabBarParentData? parentData =
            context.findRenderObject()?.parentData as _TabBarParentData?;
        final bool visible = parentData?.hidden != true;
        // If parentData is null, the widget is not laid out in the tree yet
        if (parentData == null) {
          SchedulerBinding.instance.addPostFrameCallback(
            (timeStamp) => context.mounted ? setState(() {}) : null,
          );
        }
        return builder(visible);
      },
    );
  }

  EdgeInsetsGeometry get _padding {
    bool isVertical = widget.direction == Axis.vertical;
    double vertical;
    switch (widget.size) {
      case SDGAWidgetSize.small:
        vertical = isVertical ? SDGANumbers.spacingXXS : SDGANumbers.spacingMD;
        break;
      case SDGAWidgetSize.medium:
        vertical = isVertical ? SDGANumbers.spacingSM : SDGANumbers.spacingLG;
        break;
      case SDGAWidgetSize.large:
        vertical = isVertical ? SDGANumbers.spacingMD : SDGANumbers.spacingXL;
        break;
    }
    return EdgeInsets.symmetric(
      vertical: vertical,
      horizontal: SDGANumbers.spacingLG,
    );
  }
}
