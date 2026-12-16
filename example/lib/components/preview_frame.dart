// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// A phone-sized frame for demos of screen-level widgets (app bar, drawer,
/// navigation bar): put a [Scaffold] in it and the demo gets its own app
/// bar, drawers and body, independent of the app's.
class PreviewFrame extends StatelessWidget {
  const PreviewFrame({
    super.key,
    required this.child,
    this.width = 360,
    this.height = 560,
  });

  final Widget child;

  /// The frame's maximum width; it shrinks to fit narrower panes.
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = SDGAColorScheme.of(context);
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width),
        child: SizedBox(
          height: height,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(SDGANumbers.radiusLarge),
              border: Border.all(color: colors.borders.neutralPrimary),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(SDGANumbers.radiusLarge),
              // The frame is not the screen: no status bar or notch inside.
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                removeBottom: true,
                removeLeft: true,
                removeRight: true,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
