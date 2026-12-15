// Derived from Flutter 3.50.3: `AppBar`
// (packages/flutter/lib/src/material/app_bar.dart).

import 'package:flutter/foundation.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

const double _kToolbarHeight = 58.0;
const double _kMaxTitleTextScaleFactor = 1.34;

class _PreferredAppBarSize extends Size {
  _PreferredAppBarSize(this.toolbarHeight, this.bottomHeight)
      : super.fromHeight(
            (toolbarHeight ?? kToolbarHeight) + (bottomHeight ?? 0));

  final double? toolbarHeight;
  final double? bottomHeight;
}

/// A customizable app bar widget that implements  SDGA Design specifications.
///
/// The [SDGAAppBar] provides two constructors for different use cases:
/// * The default constructor creates an app bar suitable for secondary pages with a smaller title
/// * The [SDGAAppBar.main] constructor creates an app bar for main/landing pages with a larger title
///
/// The SDGAAppBar automatically configures:
/// * White background color from [SDGAColorScheme.backgrounds.white]
/// * Bottom border using [SDGAColorScheme.borders.neutralSecondary]
/// * Icon colors using [SDGAColorScheme.icons.defaultColor]
/// * Title text styling based on constructor type
///
/// ```dart
/// // Example of default app bar for secondary pages
/// SDGAScaffold(
///   appBar: SDGAAppBar(
///     leading: SDGAAppBarAction.icon(
///       icon: SDGAIcon(SDGAIconsStroke.arrowLeft01),
///       onPressed: () => Navigator.pop(context),
///     ),
///     title: Text('Settings'),
///     actions: [
///       SDGAAppBarAction.icon(
///         icon: SDGAIcon(SDGAIconsStroke.search01),
///         onPressed: () {
///           // Handle search action
///         },
///       ),
///     ],
///   ),
/// )
///
/// // Example of main app bar for landing pages
/// SDGAScaffold(
///   appBar: SDGAAppBar.main(
///     title: Text('Dashboard'),
///     actions: [
///       SDGAAppBarAction.icon(
///         icon: SDGAIcon(SDGAIconsStroke.notification01),
///         onPressed: () {
///           // Handle notification action
///         },
///       ),
///       SDGAAppBarAction.icon(
///         icon: SDGAIcon(SDGAIconsStroke.userCircle),
///         onPressed: () {
///           // Handle profile action
///         },
///       ),
///     ],
///   ),
/// )
/// ```
class SDGAAppBar extends StatefulWidget implements PreferredSizeWidget {
  /// Creates an app bar suitable for secondary pages with a smaller title
  ///
  /// Typically used in the [SDGAScaffold.appBar] property.
  SDGAAppBar({
    super.key,
    this.leading,
    this.leadingWidth,
    this.automaticallyImplyLeading = true,
    this.title,
    this.subtitle,
    this.actions,
    this.flexibleSpace,
    this.bottom,
    this.backgroundColor,
    this.primary = true,
    this.excludeHeaderSemantics = false,
    this.systemOverlayStyle,
    this.automaticallyImplyActions = true,
    this.useDefaultSemanticsOrder = true,
  })  : _isMain = false,
        preferredSize =
            _PreferredAppBarSize(_kToolbarHeight, bottom?.preferredSize.height);

  /// Creates an app bar for main/landing pages with a larger title
  ///
  /// Typically used in the [SDGAScaffold.appBar] property.
  SDGAAppBar.main({
    super.key,
    this.title,
    this.actions,
    this.flexibleSpace,
    this.bottom,
    this.backgroundColor,
    this.primary = true,
    this.excludeHeaderSemantics = false,
    this.systemOverlayStyle,
    this.automaticallyImplyActions = true,
    this.useDefaultSemanticsOrder = true,
  })  : _isMain = true,
        leadingWidth = null,
        leading = null,
        subtitle = null,
        automaticallyImplyLeading = false,
        preferredSize =
            _PreferredAppBarSize(_kToolbarHeight, bottom?.preferredSize.height);

  /// Defines the width of [SDGAAppBar.leading] widget.
  ///
  /// By default, the value of [SDGAAppBar.leadingWidth] is 32.0.
  final double? leadingWidth;

  /// A widget to display before the toolbar's [title].
  ///
  /// Typically the [leading] widget is an [Icon] or an [SDGAButton].
  ///
  /// Becomes the leading component of the [NavigationToolbar] built
  /// by this widget.
  ///
  /// If this is null and [automaticallyImplyLeading] is set to true, the
  /// [SDGAAppBar] will imply an appropriate widget. For example, if the [SDGAAppBar] is
  /// in a [SDGAScaffold] that also has a [Drawer], the [SDGAAppBar] will fill this
  /// widget with an [IconButton] that opens the drawer (using [Icons.menu]). If
  /// there's no [Drawer] and the parent [Navigator] can go back, the [SDGAAppBar]
  /// will use a [BackButton] that calls [Navigator.maybePop].
  ///
  /// See also:
  ///
  ///  * [SDGAScaffold.appBar], in which an [AppBar] is usually placed.
  ///  * [SDGAScaffold.drawer], in which the [Drawer] is usually placed.
  final Widget? leading;

  /// Controls whether we should try to imply the leading widget if null.
  ///
  /// If true and [SDGAAppBar.leading] is null, automatically try to deduce what the
  /// leading widget should be. If false and [SDGAAppBar.leading] is null, leading
  /// space is given to [SDGAAppBar.title]. If leading widget is not null, this
  /// parameter has no effect.
  final bool automaticallyImplyLeading;

  /// The primary widget displayed in the app bar.
  ///
  /// Becomes the middle component of the [NavigationToolbar] built by this widget.
  ///
  /// Typically a [Text] widget that contains a description of the current
  /// contents of the app.
  ///
  /// The [title]'s width is constrained to fit within the remaining space
  /// between the toolbar's [leading] and [actions] widgets. Its height is
  /// _not_ constrained. The [title] is vertically centered and clipped to fit
  /// within the toolbar. Typically this
  /// isn't noticeable because a simple [Text] [title] will fit within the
  /// toolbar by default. On the other hand, it is noticeable when a
  /// widget with an intrinsic height that is greater than toolbar height
  /// is used as the [title]. For example, when the height of an Image used
  /// as the [title] exceeds toolbar height, it will be centered and
  /// clipped (top and bottom), which may be undesirable. In cases like this
  /// the height of the [title] widget can be constrained.
  final Widget? title;

  /// The secondary widget displayed in the app bar, below the [title].
  ///
  /// Typically used to provide additional context or information about the
  /// current page or app state. Commonly a [Text] widget, such as a brief
  /// description or subtitle.
  ///
  /// The [subtitle] is positioned below the [title] and is constrained to fit
  /// within the remaining horizontal space between the toolbar's [leading]
  /// and [actions] widgets. Its height is _not_ constrained but follows the
  /// vertical spacing provided by the app bar's layout.
  ///
  /// Just like the [title], the [subtitle] is clipped if its height exceeds the
  /// available space. For example, if a widget with intrinsic height greater
  /// than the available space is used as the [subtitle], the excess portions
  /// will be clipped (top and bottom). To avoid this, consider constraining the
  /// height of the [subtitle] widget when using custom widgets.
  ///
  /// If [subtitle] is null, no secondary text or widget is displayed.
  /// If [title] is null and [subtitle] is not, the [subtitle] will be used as a [title].
  final Widget? subtitle;

  /// A list of Widgets to display in a row after the [title] widget.
  ///
  /// Typically these widgets are [SDGAButton]s representing common operations.
  /// For less common operations, consider using a [SDGAButton] along with
  /// [SDGAMenu] as the last action.
  ///
  /// The [actions] become the trailing component of the [NavigationToolbar] built
  /// by this widget. The height of each action is constrained to be no bigger
  /// than the toolbar height.
  ///
  /// If this is null or empty and [automaticallyImplyActions] is set to true,
  /// the [SDGAAppBar] will imply an appropriate widget. For example, if the
  /// [SDGAAppBar] is in a [SDGAScaffold] that also has an end drawer, it will
  /// fill this with an [SDGAAppBarAction] that opens the end drawer.
  ///
  /// To avoid having the last action covered by the debug banner, you may want
  /// to set the [MaterialApp.debugShowCheckedModeBanner] to false.
  ///
  /// ```dart
  /// SDGAScaffold(
  ///   appBar: SDGAAppBar(
  ///     title: const Text('Hello World'),
  ///     actions: <Widget>[
  ///       SDGAAppBarAction.icon(
  ///         icon: SDGAIcon(SDGAIconsStroke.shoppingBasket01),
  ///         onPressed: () {
  ///           // handle the press
  ///         },
  ///       ),
  ///     ],
  ///   ),
  ///   // ...rest of the page...
  /// )
  /// ```
  final List<Widget>? actions;

  /// Controls whether we should try to imply the actions widget if null.
  ///
  /// If true and [SDGAAppBar.actions] is null or empty, automatically try to
  /// deduce what the actions widget should be. If false and
  /// [SDGAAppBar.actions] is null or empty, the actions widget list is kept
  /// empty. If [SDGAAppBar.actions] is not empty, this parameter has no
  /// effect.
  ///
  /// Defaults to true.
  final bool automaticallyImplyActions;

  /// Whether to use the default semantic ordering for the app bar's children
  /// for accessibility traversal order.
  ///
  /// If this is set to true, the app bar will use the default semantic
  /// ordering, which places the [flexibleSpace] after the main content in the
  /// semantics tree. This affects how screen readers and other assistive
  /// technologies navigate the app bar's content.
  ///
  /// Set this to false if you want to customize semantics traversal order in
  /// the app bar. You can then assign [SemanticsSortKey]s to app bar's
  /// children to control the order.
  ///
  /// Defaults to true.
  ///
  /// See also:
  ///  * [SemanticsSortKey], which are keys used to define the accessibility
  ///    traversal order.
  final bool useDefaultSemanticsOrder;

  /// This widget is stacked behind the toolbar and the tab bar. Its height will
  /// be the same as the app bar's overall height.
  ///
  /// A flexible space isn't actually flexible unless the [SDGAAppBar]'s container
  /// changes the [SDGAAppBar]'s size.
  ///
  /// Typically a [FlexibleSpaceBar]. See [FlexibleSpaceBar] for details.
  final Widget? flexibleSpace;

  /// This widget appears across the bottom of the app bar.
  ///
  /// Typically a [SDGATabBar]. Only widgets that implement [PreferredSizeWidget] can
  /// be used at the bottom of an app bar.
  ///
  /// See also:
  ///
  ///  * [PreferredSize], which can be used to give an arbitrary widget a preferred size.
  final PreferredSizeWidget? bottom;

  /// The fill color to use for an app bar's [Material].
  ///
  /// If null, then the [BackgroundColorScheme.white] is used.
  final Color? backgroundColor;

  /// Whether this app bar is being displayed at the top of the screen.
  ///
  /// If true, the app bar's toolbar elements and [bottom] widget will be
  /// padded on top by the height of the system status bar. The layout
  /// of the [flexibleSpace] is not affected by the [primary] property.
  final bool primary;

  /// Whether the title should be excluded from header [Semantics].
  ///
  /// If false, the title is wrapped with header [Semantics].
  ///
  /// Defaults to false.
  final bool excludeHeaderSemantics;

  /// A size whose height is the sum of toolbar height and the [bottom] widget's
  /// preferred height.
  ///
  /// [Scaffold] uses this size to set its app bar's height.
  @override
  final Size preferredSize;

  /// Specifies the style to use for the system overlays (e.g. the status bar on
  /// Android or iOS, the system navigation bar on Android).
  ///
  /// If this property is null, then [AppBarTheme.systemOverlayStyle] of
  /// [ThemeData.appBarTheme] is used. If that is also null, the status bar is
  /// painted with the app bar's background color (see [backgroundColor]) and
  /// its icons get a brightness that contrasts with it.
  ///
  /// The AppBar's descendants are built within a
  /// `AnnotatedRegion<SystemUiOverlayStyle>` widget, which causes
  /// [SystemChrome.setSystemUIOverlayStyle] to be called
  /// automatically. Apps should not enclose an AppBar with their
  /// own [AnnotatedRegion].
  ///
  /// See also:
  ///
  ///  * [AnnotatedRegion], for placing [SystemUiOverlayStyle] in the layer tree.
  ///  * [SystemChrome.setSystemUIOverlayStyle], the imperative API for setting
  ///    system overlays style.
  final SystemUiOverlayStyle? systemOverlayStyle;

  final bool _isMain;

  @override
  State<SDGAAppBar> createState() => _SDGAAppBarState();
}

class _SDGAAppBarState extends State<SDGAAppBar> {
  SystemUiOverlayStyle _systemOverlayStyleForBrightness(Brightness brightness,
      [Color? backgroundColor]) {
    final SystemUiOverlayStyle style = brightness == Brightness.dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;
    // For backward compatibility, create an overlay style without system navigation bar settings.
    return SystemUiOverlayStyle(
      statusBarColor: backgroundColor,
      statusBarBrightness: style.statusBarBrightness,
      statusBarIconBrightness: style.statusBarIconBrightness,
      systemStatusBarContrastEnforced: style.systemStatusBarContrastEnforced,
    );
  }

  @override
  Widget build(BuildContext context) {
    assert(!widget.primary || debugCheckHasMediaQuery(context));
    assert(debugCheckHasMaterialLocalizations(context));
    final SDGAColorScheme colors = SDGAColorScheme.of(context);

    final ScaffoldState? scaffold = Scaffold.maybeOf(context);
    final ModalRoute<dynamic>? parentRoute = ModalRoute.of(context);

    final bool hasDrawer = scaffold?.hasDrawer ?? false;
    final bool hasEndDrawer = scaffold?.hasEndDrawer ?? false;
    final bool useCloseButton = parentRoute?.fullscreenDialog ?? false;

    const double toolbarHeight = _kToolbarHeight;

    final TextStyle toolbarTextStyle =
        SDGATextStyles.textExtraSmallMedium.copyWith(
      color: colors.texts.secondaryParagraph,
    );

    Widget? leading = widget.leading;
    if (leading == null && widget.automaticallyImplyLeading) {
      if (hasDrawer) {
        leading = SDGAAppBarAction.icon(
          tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
          icon: const SDGAIcon(SDGAIconsStroke.menu01),
          onPressed: Scaffold.of(context).openDrawer,
        );
      } else if (parentRoute?.impliesAppBarDismissal ?? false) {
        leading = SDGAAppBarAction.icon(
          tooltip: useCloseButton
              ? MaterialLocalizations.of(context).closeButtonTooltip
              : MaterialLocalizations.of(context).backButtonTooltip,
          icon: SDGAIcon(
            useCloseButton
                ? SDGAIconsStroke.cancel01
                : SDGAIconsStroke.arrowLeft01,
          ),
          onPressed: () => Navigator.maybePop(context),
        );
      }
    }
    if (leading != null) {
      leading = ConstrainedBox(
        constraints: BoxConstraints.tightFor(
          width: widget.leadingWidth ?? SDGANumbers.spacing4XL,
        ),
        child: Center(widthFactor: 1, heightFactor: 1, child: leading),
      );
    }

    Widget? title = widget.title ?? widget.subtitle;
    if (title != null) {
      title = _AppBarTitleBox(child: title);
      if (!widget.excludeHeaderSemantics) {
        title = Semantics(
          namesRoute: defaultTargetPlatform == TargetPlatform.iOS ||
                  defaultTargetPlatform == TargetPlatform.macOS
              ? null
              : true,
          header: true,
          child: title,
        );
      }

      title = DefaultTextStyle(
        style: widget._isMain
            ? SDGATextStyles.displayExtraSmallSemiBold
                .copyWith(color: colors.texts.defaultColor)
            : SDGATextStyles.textSmallSemiBold
                .copyWith(color: colors.texts.defaultColor),
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        child: title,
      );

      // Set maximum text scale factor to [_kMaxTitleTextScaleFactor] for the
      // title to keep the visual hierarchy the same even with larger font
      // sizes. To opt out, wrap the [title] widget in a [MediaQuery] widget
      // with a different `TextScaler`.
      title = MediaQuery.withClampedTextScaling(
        maxScaleFactor: _kMaxTitleTextScaleFactor,
        child: title,
      );
    }
    Widget? subtitle = widget.subtitle;
    if (widget.title == null && widget.subtitle != null) subtitle = null;
    if (subtitle != null && title != null) {
      subtitle = _AppBarTitleBox(child: subtitle);

      subtitle = DefaultTextStyle(
        style: SDGATextStyles.textExtraSmallMedium
            .copyWith(color: colors.texts.secondaryParagraph),
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        child: subtitle,
      );

      // Set maximum text scale factor to [_kMaxTitleTextScaleFactor] for the
      // title to keep the visual hierarchy the same even with larger font
      // sizes. To opt out, wrap the [title] widget in a [MediaQuery] widget
      // with a different `TextScaler`.
      subtitle = MediaQuery.withClampedTextScaling(
        maxScaleFactor: _kMaxTitleTextScaleFactor,
        child: subtitle,
      );
      subtitle = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          title,
          const SizedBox(height: SDGANumbers.spacingXS),
          subtitle,
        ],
      );
      if (!widget.excludeHeaderSemantics) {
        title = MergeSemantics(
          child: Semantics(
            namesRoute: defaultTargetPlatform == TargetPlatform.iOS ||
                    defaultTargetPlatform == TargetPlatform.macOS
                ? null
                : true,
            header: true,
            child: subtitle,
          ),
        );
      } else {
        title = subtitle;
      }
    }

    Widget? actions;
    if (widget.actions != null && widget.actions!.isNotEmpty) {
      actions = Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: SDGANumbers.spacingLG,
        children: widget.actions!,
      );
    } else if (hasEndDrawer && widget.automaticallyImplyActions) {
      actions = SDGAAppBarAction.icon(
        tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
        icon: const SDGAIcon(SDGAIconsStroke.menu01),
        onPressed: Scaffold.of(context).openEndDrawer,
      );
    }

    final Widget toolbar = Padding(
      padding: EdgeInsetsDirectional.only(
        start: widget._isMain ? 0 : SDGANumbers.spacingLG,
        end: SDGANumbers.spacingLG,
      ),
      child: NavigationToolbar(
        leading: leading,
        middle: title,
        trailing: actions,
        centerMiddle: !widget._isMain,
        middleSpacing: SDGANumbers.spacingLG,
      ),
    );

    // If the toolbar is allocated less than toolbarHeight make it
    // appear to scroll upwards within its shrinking container.
    Widget appBar = ClipRect(
      clipBehavior: Clip.hardEdge,
      child: CustomSingleChildLayout(
        delegate: _ToolbarContainerLayout(
          toolbarHeight,
          leading != null,
          actions != null,
        ),
        child: IconTheme.merge(
          data: IconThemeData(
            color: colors.icons.defaultColor,
            size: 20,
          ),
          child: DefaultTextStyle(
            style: toolbarTextStyle,
            child: toolbar,
          ),
        ),
      ),
    );
    if (widget.bottom != null) {
      appBar = Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: toolbarHeight),
              child: appBar,
            ),
          ),
          widget.bottom!
        ],
      );
    }

    // The padding applies to the toolbar and tabbar, not the flexible space.
    if (widget.primary) {
      appBar = SafeArea(
        bottom: false,
        child: appBar,
      );
    }

    appBar = Align(
      alignment: Alignment.topCenter,
      child: appBar,
    );

    if (widget.flexibleSpace != null) {
      appBar = Stack(
        fit: StackFit.passthrough,
        children: <Widget>[
          Semantics(
            sortKey: widget.useDefaultSemanticsOrder
                ? const OrdinalSortKey(1.0)
                : null,
            explicitChildNodes: true,
            child: widget.flexibleSpace,
          ),
          Semantics(
            sortKey: widget.useDefaultSemanticsOrder
                ? const OrdinalSortKey(0.0)
                : null,
            explicitChildNodes: true,
            // Creates a material widget to prevent the flexibleSpace from
            // obscuring the ink splashes produced by appBar children.
            child: Material(
              type: MaterialType.transparency,
              child: appBar,
            ),
          ),
        ],
      );
    }

    final Color backgroundColor =
        widget.backgroundColor ?? colors.backgrounds.white;
    final SystemUiOverlayStyle overlayStyle = widget.systemOverlayStyle ??
        AppBarTheme.of(context).systemOverlayStyle ??
        _systemOverlayStyleForBrightness(
          ThemeData.estimateBrightnessForColor(backgroundColor),
          backgroundColor,
        );

    return Semantics(
      container: true,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: overlayStyle,
        child: Semantics(
          explicitChildNodes: true,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: backgroundColor,
              border: Border(
                bottom: BorderSide(color: colors.borders.neutralSecondary),
              ),
            ),
            child: appBar,
          ),
        ),
      ),
    );
  }
}

// Layout the AppBar's title with unconstrained height, vertically
// center it within its (NavigationToolbar) parent, and allow the
// parent to constrain the title's actual height.
class _AppBarTitleBox extends SingleChildRenderObjectWidget {
  const _AppBarTitleBox({required Widget super.child});

  @override
  _RenderAppBarTitleBox createRenderObject(BuildContext context) {
    return _RenderAppBarTitleBox(
      textDirection: Directionality.of(context),
    );
  }

  @override
  void updateRenderObject(
      BuildContext context, _RenderAppBarTitleBox renderObject) {
    renderObject.textDirection = Directionality.of(context);
  }
}

class _RenderAppBarTitleBox extends RenderAligningShiftedBox {
  _RenderAppBarTitleBox({
    super.textDirection,
  }) : super(alignment: Alignment.center);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final BoxConstraints innerConstraints =
        constraints.copyWith(maxHeight: double.infinity);
    final Size childSize = child!.getDryLayout(innerConstraints);
    return constraints.constrain(childSize);
  }

  @override
  double? computeDryBaseline(
      covariant BoxConstraints constraints, TextBaseline baseline) {
    final BoxConstraints innerConstraints =
        constraints.copyWith(maxHeight: double.infinity);
    final RenderBox? child = this.child;
    if (child == null) {
      return null;
    }
    final double? result = child.getDryBaseline(innerConstraints, baseline);
    if (result == null) {
      return null;
    }
    final Size childSize = child.getDryLayout(innerConstraints);
    return result +
        resolvedAlignment
            .alongOffset(getDryLayout(constraints) - childSize as Offset)
            .dy;
  }

  @override
  void performLayout() {
    final BoxConstraints innerConstraints =
        constraints.copyWith(maxHeight: double.infinity);
    child!.layout(innerConstraints, parentUsesSize: true);
    size = constraints.constrain(child!.size);
    alignChild();
  }
}

// Bottom justify the toolbarHeight child which may overflow the top.
class _ToolbarContainerLayout extends SingleChildLayoutDelegate {
  const _ToolbarContainerLayout(
    this.toolbarHeight,
    this.hasLeading,
    this.hasTrailing,
  );

  final double toolbarHeight;
  final bool hasLeading;
  final bool hasTrailing;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return constraints.tighten(
      width: constraints.maxWidth,
      height: toolbarHeight,
    );
  }

  @override
  Size getSize(BoxConstraints constraints) {
    return Size(constraints.maxWidth, toolbarHeight);
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    return Offset(0, size.height - childSize.height);
  }

  @override
  bool shouldRelayout(_ToolbarContainerLayout oldDelegate) =>
      toolbarHeight != oldDelegate.toolbarHeight;
}
