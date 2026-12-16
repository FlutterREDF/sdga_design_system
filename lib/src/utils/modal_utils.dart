// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// Shows a modal SDGA bottom sheet.
///
/// The sheet avoids the status bar and display cutouts (it uses
/// `useSafeArea: true`) and stays above the on-screen keyboard.
///
/// [builder] gets the sheet's scroll controller. Usually it returns a
/// [SingleChildScrollView] with that controller around an [SDGAModal], so the
/// whole modal scrolls. To keep the modal's actions visible below long
/// content, return an [SDGAModal] with [SDGAModal.pinActions] set instead: it
/// scrolls its content with the sheet's controller itself.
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
    useSafeArea: true,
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
