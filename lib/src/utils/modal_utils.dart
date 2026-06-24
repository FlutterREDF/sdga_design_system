import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// Shows a modal SDGA bottom sheet.
Future<T?> showSDGAModal<T>({
  required BuildContext context,
  required ScrollableWidgetBuilder builder,
  bool useRootNavigator = false,
  bool isDismissible = true,
  bool shouldCloseOnMinExtent = true,
  bool snap = true,
  double? minExtent,
}) {
  return showModalBottomSheet<T>(
    isDismissible: isDismissible,
    useRootNavigator: useRootNavigator,
    isScrollControlled: true,
    enableDrag: false,
    barrierColor: SDGAColors.blackAlpha.alpha30,
    backgroundColor: Colors.transparent,
    context: context,
    builder: (context) => SDGADraggableScrollable(
      snap: snap,
      minExtent: minExtent,
      shouldCloseOnMinExtent: shouldCloseOnMinExtent,
      builder: builder,
    ),
  );
}
