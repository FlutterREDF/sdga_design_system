// Derived from Flutter 3.50.3: `SimpleDialog` and `SimpleDialogOption`
// (packages/flutter/lib/src/material/dialog.dart).

import 'dart:ui';

import 'package:flutter/foundation.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

double _scalePadding(double textScaleFactor) {
  final double clampedTextScaleFactor = clampDouble(textScaleFactor, 1.0, 2.0);
  // The final padding scale factor is clamped between 1/3 and 1. For example,
  // a non-scaled padding of 24 will produce a padding between 24 and 8.
  return lerpDouble(1.0, 1.0 / 3.0, clampedTextScaleFactor - 1.0)!;
}

/// A widget that displays a simple SDGA design dialog.
///
/// This widget creates a dialog with optional title and content areas, following
/// SDGA guidelines. It's typically used for presenting a list of options
/// or simple content to the user.
///
/// ```dart
/// final int? result = await showSDGADialog<int>(
///   context: context,
///   builder: (context) => SDGASimpleDialog(
///     title: const Text('Select option'),
///     children: [
///       SimpleDialogOption(
///         onPressed: () => Navigator.pop(context, 1),
///         child: const Text('Option 1'),
///       ),
///       SimpleDialogOption(
///         onPressed: () => Navigator.pop(context, 2),
///         child: const Text('Option 2'),
///       ),
///     ],
///   ),
/// );
/// ```
class SDGASimpleDialog extends StatelessWidget {
  /// Creates a simple dialog.
  ///
  /// Typically used in conjunction with [showSDGADialog].
  const SDGASimpleDialog({
    super.key,
    this.title,
    this.children,
    this.semanticLabel,
    this.insetPadding,
    this.alignment,
    this.constraints,
  });

  /// The (optional) title of the dialog is displayed in a large font at the top
  /// of the dialog.
  ///
  /// Typically a [Text] widget.
  final Widget? title;

  /// The list of widgets to display in the dialog's content area.
  ///
  /// These widgets are displayed in a scrollable container below the title.
  /// Typically consists of [SimpleDialogOption] widgets to present a list
  /// of choices to the user.
  final List<Widget>? children;

  /// The semantic label of the dialog used by accessibility frameworks to
  /// announce screen transitions when the dialog is opened and closed.
  ///
  /// If this label is not provided, a semantic label will be inferred from the
  /// [title] if it is not null. If there is no title, the label will be taken
  /// from [MaterialLocalizations.dialogLabel].
  ///
  /// See also:
  ///
  ///  * [SemanticsConfiguration.namesRoute], for a description of how this
  ///    value is used.
  final String? semanticLabel;

  /// {@macro sdga.dialog.insetPadding}
  final EdgeInsets? insetPadding;

  /// {@macro sdga.dialog.alignment}
  final AlignmentGeometry? alignment;

  /// {@macro sdga.dialog.constraints}
  ///
  /// If null, the default is `const BoxConstraints(minWidth: 280.0)`.
  final BoxConstraints? constraints;

  @override
  Widget build(BuildContext context) {
    assert(debugCheckHasMaterialLocalizations(context));

    String? label = semanticLabel;
    switch (defaultTargetPlatform) {
      case TargetPlatform.macOS:
      case TargetPlatform.iOS:
        break;
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
        label ??= MaterialLocalizations.of(context).dialogLabel;
    }
    final SDGAColorScheme colors = SDGAColorScheme.of(context);

    // The paddingScaleFactor is used to adjust the padding of Dialog
    // children.
    final TextStyle defaultTextStyle = SDGATextStyles.textLargeSemiBold
        .copyWith(color: colors.texts.display);
    final double fontSize = defaultTextStyle.fontSize ?? kDefaultFontSize;
    final double fontSizeToScale = fontSize == 0.0
        ? kDefaultFontSize
        : fontSize;
    final double effectiveTextScale =
        MediaQuery.textScalerOf(context).scale(fontSizeToScale) /
        fontSizeToScale;
    final double paddingScaleFactor = _scalePadding(effectiveTextScale);

    Widget? titleWidget;
    if (title != null) {
      titleWidget = Padding(
        padding: EdgeInsets.only(
          left: SDGANumbers.spacingXL * paddingScaleFactor,
          right: SDGANumbers.spacingXL * paddingScaleFactor,
          bottom: children == null ? 0 : SDGANumbers.spacingMD,
        ),
        child: DefaultTextStyle(
          style: defaultTextStyle,
          child: Semantics(
            // For iOS platform, the focus always lands on the title.
            // Set nameRoute to false to avoid title being announce twice.
            namesRoute:
                label == null && defaultTargetPlatform != TargetPlatform.iOS,
            container: true,
            child: title,
          ),
        ),
      );
    }

    Widget? contentWidget;
    if (children != null) {
      contentWidget = Flexible(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: SDGANumbers.spacingXL * paddingScaleFactor,
          ),
          child: ListBody(children: children!),
        ),
      );
    }

    // The minimum width comes from [SDGADialog.constraints].
    Widget dialogChild = IntrinsicWidth(
      stepWidth: 56.0,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (title != null) titleWidget!,
          if (children != null) contentWidget!,
        ],
      ),
    );

    if (label != null) {
      dialogChild = Semantics(
        scopesRoute: true,
        explicitChildNodes: true,
        namesRoute: true,
        label: label,
        child: dialogChild,
      );
    }
    return SDGADialog(
      insetPadding: insetPadding,
      alignment: alignment,
      constraints: constraints,
      child: dialogChild,
    );
  }
}

/// An option used in a [SDGASimpleDialog] styled with SDGA components.
///
/// This widget replaces the standard [InkWell] with [SDGAAction] to provide
/// consistent SDGA interaction states and styling.
class SDGASimpleDialogOption extends StatelessWidget {
  /// Creates an option for a [SimpleDialog].
  const SDGASimpleDialogOption({
    super.key,
    this.onPressed,
    this.padding,
    this.child,
  });

  /// The callback that is called when this option is selected.
  final VoidCallback? onPressed;

  /// The widget below this widget in the tree.
  final Widget? child;

  /// The amount of space to surround the [child] with.
  ///
  /// Defaults to EdgeInsets.symmetric(vertical: 8.0, horizontal: 24.0).
  final EdgeInsets? padding;
  @override
  Widget build(BuildContext context) {
    final colors = SDGAColorScheme.of(context);
    final Color transparent = colors.backgrounds.white.withAlpha(0);

    return SDGAAction(
      onTap: onPressed,
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => SDGAUtils.resolveWidgetState(
          states,
          fallback: transparent,
          disabled: transparent,
          pressed: colors.buttons.backgroundNeutralPressed,
          selected: colors.buttons.backgroundNeutralSelected,
          hovered: colors.buttons.backgroundNeutralHovered,
          focused: transparent,
        ),
      ),
      border: WidgetStateProperty.resolveWith(
        (states) => SDGAUtils.resolveWidgetState(
          states,
          fallback: null,
          focused: Border.all(color: colors.borders.black, width: 2),
        ),
      ),
      textColor: WidgetStateProperty.resolveWith(
        (states) => SDGAUtils.resolveWidgetState(
          states,
          fallback: colors.texts.defaultColor,
          disabled: colors.globals.textDefaultDisabled,
        ),
      ),
      borderRadius: const BorderRadius.all(
        Radius.circular(SDGANumbers.radiusSmall),
      ),
      child: Padding(
        padding:
            padding ??
            const EdgeInsets.symmetric(vertical: 8.0, horizontal: 24.0),
        // Merge so the state colour from [SDGAAction.textColor] (for example
        // the disabled colour) is kept.
        child: DefaultTextStyle.merge(
          style: SDGATextStyles.textSmallMedium,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}
