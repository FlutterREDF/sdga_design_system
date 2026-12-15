// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// Shows a modal SDGA dialog.
///
/// A convenience function that wraps Flutter's [showDialog] with SDGA-specific
/// styling and default behavior.
///
/// The [builder] function is called to obtain the dialog widget. Typically,
/// you should return an [SDGADialog], [SDGAAlertDialog], or [SDGASimpleDialog]
/// widget from this builder.
///
/// ```dart
/// final bool? confirmed = await showSDGADialog<bool>(
///   context: context,
///   builder: (context) => SDGAAlertDialog(
///     title: const Text('Confirm Action'),
///     content: const Text('Are you sure?'),
///     actions: [
///       SDGAButton(
///         onPressed: () => Navigator.pop(context, false),
///         child: const Text('Cancel'),
///       ),
///       SDGAButton(
///         onPressed: () => Navigator.pop(context, true),
///         child: const Text('Confirm'),
///       ),
///     ],
///   ),
/// );
/// ```
///
/// {@macro flutter.material.dialog.requestFocus}
/// {@macro flutter.widgets.navigator.Route.requestFocus}
Future<T?> showSDGADialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool useRootNavigator = true,
  bool barrierDismissible = true,
  bool useSafeArea = true,
  String? barrierLabel,
  RouteSettings? routeSettings,
  Offset? anchorPoint,
  bool? requestFocus,
}) {
  return showDialog<T>(
    context: context,
    builder: builder,
    useRootNavigator: useRootNavigator,
    barrierDismissible: barrierDismissible,
    useSafeArea: useSafeArea,
    barrierColor: SDGAColors.blackAlpha.alpha30,
    barrierLabel: barrierLabel,
    routeSettings: routeSettings,
    anchorPoint: anchorPoint,
    requestFocus: requestFocus,
  );
}
