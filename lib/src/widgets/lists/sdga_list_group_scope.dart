import 'package:flutter/widgets.dart';

/// Tells the list tiles in one row of an `SDGAListGroup` to lay themselves
/// out for the group: 16 at the sides instead of 8, and the corners of the
/// group instead of their own.
///
/// Internal: not exported.
class SDGAListGroupScope extends InheritedWidget {
  /// Creates the scope of one row of a group.
  const SDGAListGroupScope({
    super.key,
    required this.borderRadius,
    required super.child,
  });

  /// The corners of the row: rounded where it touches a corner of the group,
  /// square elsewhere.
  final BorderRadius borderRadius;

  /// The scope around [context], or null outside a group.
  static SDGAListGroupScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SDGAListGroupScope>();

  @override
  bool updateShouldNotify(SDGAListGroupScope oldWidget) =>
      borderRadius != oldWidget.borderRadius;
}
