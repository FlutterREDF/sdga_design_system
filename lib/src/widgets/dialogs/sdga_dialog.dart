// Derived from Flutter 3.50.3: `Dialog`
// (packages/flutter/lib/src/material/dialog.dart).

import 'dart:ui' show SemanticsRole;

// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

const EdgeInsets _defaultInsetPadding = EdgeInsets.symmetric(
  horizontal: 40.0,
  vertical: 24.0,
);

/// A customized dialog widget for the SDGA design system.
///
/// This widget provides a standard dialog container that handles positioning,
/// animation, and keyboard adjustments. It's typically used to display modal
/// content above the main app interface.
///
/// ```dart
/// showSDGADialog(
///   context: context,
///   builder: (context) => SDGADialog(
///     child: YourDialogContent(),
///   ),
/// )
/// ```
class SDGADialog extends StatelessWidget {
  /// Creates a sdga dialog.
  ///
  /// Typically used in conjunction with [showSDGADialog].
  const SDGADialog({
    super.key,
    this.insetAnimationDuration = const Duration(milliseconds: 100),
    this.insetAnimationCurve = Curves.decelerate,
    this.insetPadding,
    this.padding,
    this.alignment,
    this.child,
    this.semanticsRole = SemanticsRole.dialog,
    this.constraints,
  });

  /// The duration of the animation to show when the system keyboard intrudes
  /// into the space that the dialog is placed in.
  ///
  /// Defaults to 100 milliseconds.
  final Duration insetAnimationDuration;

  /// The curve to use for the animation shown when the system keyboard intrudes
  /// into the space that the dialog is placed in.
  ///
  /// Defaults to [Curves.decelerate].
  final Curve insetAnimationCurve;

  /// {@template sdga.dialog.insetPadding}
  /// The amount of padding added to [MediaQueryData.viewInsets] on the outside
  /// of the dialog. This defines the minimum space between the screen's edges
  /// and the dialog.
  ///
  /// Defaults to `EdgeInsets.symmetric(horizontal: 40.0, vertical: 24.0)`.
  /// {@endtemplate}
  final EdgeInsets? insetPadding;

  /// The amount of padding added to the inside of the dialog.
  ///
  /// Defaults to `EdgeInsets.symmetric(vertical: SDGANumbers.spacingXL)`.
  final EdgeInsets? padding;

  /// {@template sdga.dialog.alignment}
  /// How to align the [SDGADialog].
  ///
  /// If null, then the default [Alignment.center] is used.
  /// {@endtemplate}
  final AlignmentGeometry? alignment;

  /// The widget below this widget in the tree.
  ///
  /// {@macro flutter.widgets.ProxyWidget.child}
  final Widget? child;

  /// The role this dialog represents in assistive technologies.
  ///
  /// Defaults to [SemanticsRole.dialog].
  final SemanticsRole semanticsRole;

  /// {@template sdga.dialog.constraints}
  /// Constrains the size of the dialog.
  /// {@endtemplate}
  ///
  /// If null, the default is `const BoxConstraints(minWidth: 280.0)`.
  final BoxConstraints? constraints;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final EdgeInsets effectivePadding =
        MediaQuery.viewInsetsOf(context) +
        (insetPadding ?? _defaultInsetPadding);

    final Widget dialogChild = Align(
      alignment: alignment ?? Alignment.center,
      child: ConstrainedBox(
        constraints: constraints ?? const BoxConstraints(minWidth: 280.0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.backgrounds.card,
            boxShadow: SDGAShadows.shadow3XL,
            borderRadius: const BorderRadius.all(
              Radius.circular(SDGANumbers.radiusLarge),
            ),
          ),
          child: Padding(
            padding:
                padding ??
                const EdgeInsets.symmetric(vertical: SDGANumbers.spacingXL),
            child: child,
          ),
        ),
      ),
    );

    return Semantics(
      role: semanticsRole,
      child: AnimatedPadding(
        padding: effectivePadding,
        duration: insetAnimationDuration,
        curve: insetAnimationCurve,
        child: MediaQuery.removeViewInsets(
          removeLeft: true,
          removeTop: true,
          removeRight: true,
          removeBottom: true,
          context: context,
          child: Material(type: MaterialType.transparency, child: dialogChild),
        ),
      ),
    );
  }
}
