// Derived from material_ui 1.14.0: `Drawer`
// (lib/src/drawer.dart).

import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/src/src.dart';

part 'sdga_drawer_item.dart';

const double _kWidth = 320.0;

/// A customizable drawer widget for displaying a list of items with an optional header.
///
/// The [SDGADrawer] is a stateless widget that renders a drawer with a header (optional)
/// and a list of [SDGADrawerItem] widgets. It provides various options to customize the
/// appearance and behavior of the drawer.
///
/// ```dart
/// SDGADrawer(
///   header: const SDGADrawerHeader(
///     title: Text('Username', maxLines: 1),
///     description: Text(
///       'user@example.com',
///       overflow: TextOverflow.ellipsis,
///       maxLines: 1,
///     ),
///   ),
///   items: [
///     SDGADrawerItem(
///       label: 'Home',
///       leading: Icon(SDGAIconsStroke.home01),
///       onTap: () {
///         // Handle drawer item tap
///       },
///     ),
///     SDGADrawerItem(
///       label: 'Settings',
///       leading: Icon(SDGAIconsStroke.settings01),
///       onTap: () {
///         // Handle drawer item tap
///       },
///     ),
///   ],
/// )
/// ```
class SDGADrawer extends StatelessWidget {
  /// Creates an [SDGADrawer] widget.
  const SDGADrawer({
    super.key,
    this.header,
    required this.items,
    this.onColor = false,
    this.overlay = false,
    this.width,
    this.semanticLabel,
  });

  /// The header widget of this drawer that is placed above the items.
  ///
  /// Typically a [SDGADrawerHeader] widget.
  final Widget? header;

  /// The list of drawer items to be displayed in the drawer.
  final List<SDGADrawerItem> items;

  /// Indicates whether the drawer is on a darker background.
  final bool onColor;

  /// Determines whether the drawer should be displayed as an overlay on top
  /// of the main content with a blur applied.
  final bool overlay;

  /// The width of the drawer.
  ///
  /// If this is null, then it falls back to the default (320.0).
  final double? width;

  /// The semantic label of the drawer used by accessibility frameworks to
  /// announce screen transitions when the drawer is opened and closed.
  ///
  /// If this label is not provided, it will default to
  /// [MaterialLocalizations.drawerLabel].
  ///
  /// See also:
  ///
  ///  * [SemanticsConfiguration.namesRoute], for a description of how this
  ///    value is used.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    assert(debugCheckHasMaterialLocalizations(context));
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    // On the web the label is also the drawer's accessible name, which a
    // modal drawer exposed as a dialog needs, so apply it whatever the OS.
    final String? label = kIsWeb
        ? semanticLabel ?? MaterialLocalizations.of(context).drawerLabel
        : switch (defaultTargetPlatform) {
            TargetPlatform.iOS || TargetPlatform.macOS => semanticLabel,
            TargetPlatform.android ||
            TargetPlatform.fuchsia ||
            TargetPlatform.linux ||
            TargetPlatform.windows =>
              semanticLabel ?? MaterialLocalizations.of(context).drawerLabel,
          };

    Widget child = SingleChildScrollView(
      padding: EdgeInsets.only(
        // Without a header, nothing else keeps the items clear of the status
        // bar or notch (SDGADrawerHeader adds this inset itself).
        top:
            SDGANumbers.spacingXL +
            (header == null ? MediaQuery.viewPaddingOf(context).top : 0),
        left: SDGANumbers.spacingXL,
        right: SDGANumbers.spacingXL,
        bottom: max(
          SDGANumbers.spacing8XL,
          MediaQuery.viewInsetsOf(context).bottom,
        ),
      ),
      child: _SDGADrawerOptions(
        onColor: onColor,
        child: Column(children: items),
      ),
    );
    if (header != null) {
      child = Column(
        children: [
          header!,
          Expanded(child: child),
        ],
      );
    }
    child = DecoratedBox(
      decoration: BoxDecoration(
        boxShadow: overlay
            ? onColor
                  ? SDGAShadows.shadow2XL
                  : SDGAShadows.shadowDrawer
            : null,
        color: onColor
            ? SDGAColors.primary.shade800
            : overlay
            ? colors.alphas.white80
            : colors.backgrounds.menu,
      ),
      child: child,
    );
    if (overlay && !onColor) {
      child = ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 1.2, sigmaY: 1.2),
          child: child,
        ),
      );
    }

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      // A drawer shown by a DrawerController (Scaffold.drawer) is modal, so
      // expose it as a dialog rather than a plain named route.
      role: DrawerController.maybeOf(context) != null
          ? SemanticsRole.dialog
          : null,
      label: label,
      child: ConstrainedBox(
        constraints: BoxConstraints.expand(width: width ?? _kWidth),
        child: child,
      ),
    );
  }
}

class _SDGADrawerOptions extends InheritedWidget {
  const _SDGADrawerOptions({required super.child, required this.onColor});

  final bool onColor;

  @override
  bool updateShouldNotify(covariant _SDGADrawerOptions oldWidget) {
    return onColor != oldWidget.onColor;
  }

  static _SDGADrawerOptions? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SDGADrawerOptions>();
}
