import 'package:flutter/widgets.dart';

/// Tells the [SDGATabBar] of an app bar that there is room for the height its
/// text needs, although the app bar reserved only its `preferredSize`.
///
/// Put around the app bar by [SDGAScaffold]. Not exported from the package.
class SDGATabBarRoom extends InheritedWidget {
  /// Creates the marker.
  const SDGATabBarRoom({super.key, required super.child});

  /// Whether [context] is inside an app bar with that room.
  static bool existsAt(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SDGATabBarRoom>() != null;

  @override
  bool updateShouldNotify(SDGATabBarRoom oldWidget) => false;
}
