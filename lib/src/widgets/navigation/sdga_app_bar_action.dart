// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// A customizable action button widget typically used within [SDGAAppBar].
///
/// The [SDGAAppBarAction] is a stateless widget that renders an action button
/// with an icon ([SDGAAppBarAction.icon]) or a label, and an optional tooltip. It uses the SDGA design system's button
/// styling and can be disabled if no onPressed callback is provided.
///
/// ```dart
/// SDGAAppBar(
///   actions: [
///     SDGAAppBarAction.icon(
///       icon: Icon(Icons.settings),
///       tooltip: 'Settings',
///       onPressed: () {
///         // Handle action button tap
///       },
///     ),
///     SDGAAppBarAction(
///       child: Text('Notifications'),
///       onPressed: () {
///         // Handle action button tap
///       },
///     ),
///   ],
/// )
/// ```
class SDGAAppBarAction extends StatelessWidget {
  /// Creates a text action that is usually used with [SDGAAppBar].
  const SDGAAppBarAction({
    super.key,
    required Widget this.child,
    this.onPressed,
    this.tooltip,
  }) : icon = null;

  /// Creates an icon action that is usually used with [SDGAAppBar].
  const SDGAAppBarAction.icon({
    super.key,
    required Widget this.icon,
    this.onPressed,
    this.tooltip,
  }) : child = null;

  /// The icon to display inside the button.
  ///
  /// {@macro sdga.icon_style}
  ///
  /// See [Icon], [ImageIcon].
  final Widget? icon;

  /// Typically the button's label.
  ///
  /// {@macro sdga.text_style}
  /// The [TextStyle] of the text widgets is configured automatically using
  /// a [DefaultTextStyle] and therefore should not be explicitly given in the
  /// text widgets.
  ///
  /// {@macro flutter.widgets.ProxyWidget.child}
  final Widget? child;

  /// Called when the action is tapped or otherwise activated.
  ///
  /// If this callback is null, then the action will be disabled.
  final VoidCallback? onPressed;

  /// The tooltip to be shown when the user long press the action.
  ///
  /// This tooltip will be displayed using [SDGATooltip] when the user long-presses
  /// the action button. It provides both visual feedback and semantic information
  /// for accessibility.
  ///
  /// If this is null, no tooltip will be shown.
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    Widget button;
    if (icon != null) {
      button = SDGAButton.icon(
        style: SDGAButtonStyle.secondary,
        size: SDGAWidgetSize.medium,
        icon: icon!,
        onPressed: onPressed,
      );
    } else {
      button = SDGAButton(
        size: SDGAWidgetSize.small,
        style: SDGAButtonStyle.transparent,
        onPressed: onPressed,
        child: child,
      );
    }

    if (tooltip != null) {
      button = SDGATooltip(
        inverted: true,
        semanticMessage: tooltip,
        body: Text(tooltip!),
        child: button,
      );
    }
    return button;
  }
}
