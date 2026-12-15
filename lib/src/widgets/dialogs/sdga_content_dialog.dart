// Derived from Flutter 3.50.3: `SimpleDialog`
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

/// A widget that displays a content dialog following SDGA design guidelines.
///
/// This widget creates a flexible dialog with optional title, content, and
/// actions. It provides features like centered titles, close buttons, and
/// width constraints. Use this for general-purpose dialogs that display
/// content and require user actions.
///
/// For presenting a list of options, consider using [SDGASimpleDialog].
/// For alerts with icons, consider using [SDGAAlertDialog].
///
/// ```dart
/// final bool? result = await showSDGADialog<bool>(
///   context: context,
///   builder: (context) => SDGAContentDialog(
///     title: const Text('Confirmation'),
///     centerTitle: true,
///     showCloseButton: true,
///     child: const Text('Are you sure you want to proceed?'),
///     actions: Row(
///       mainAxisAlignment: MainAxisAlignment.end,
///       spacing: 8,
///       children: [
///         SDGAButton(
///           size: SDGAWidgetSize.medium,
///           style: SDGAButtonStyle.secondaryOutline,
///           onPressed: () => Navigator.pop(context, false),
///           child: const Text('Cancel'),
///         ),
///         SDGAButton(
///           size: SDGAWidgetSize.medium,
///           style: SDGAButtonStyle.primaryNeutral,
///           onPressed: () => Navigator.pop(context, true),
///           child: const Text('Confirm'),
///         ),
///       ],
///     ),
///   ),
/// );
/// ```
class SDGAContentDialog extends StatelessWidget {
  /// Creates a content dialog.
  ///
  /// Typically used in conjunction with [showSDGADialog].
  const SDGAContentDialog({
    super.key,
    this.title,
    this.child,
    this.actions,
    this.semanticLabel,
    this.insetPadding,
    this.alignment,
    this.centerTitle = false,
    this.showCloseButton = false,
    this.constrainWidth = true,
    this.constraints,
  });

  /// The (optional) title of the dialog is displayed in a large font at the top
  /// of the dialog.
  ///
  /// Typically a [Text] widget.
  final Widget? title;

  /// The (optional) content widget to display in the dialog's content area.
  ///
  /// This widget is displayed below the title and can be any widget. For
  /// scrollable content, wrap your content in a [SingleChildScrollView] or
  /// other scrolling widget.
  final Widget? child;

  /// The (optional) actions widget displayed at the bottom of the dialog.
  ///
  /// This provides maximum flexibility for action layouts. You can use a [Row]
  /// for horizontal actions, a [Column] for vertical actions, or any custom
  /// widget layout.
  ///
  /// Example with horizontal buttons:
  /// ```dart
  /// actions: Row(
  ///   mainAxisAlignment: MainAxisAlignment.end,
  ///   spacing: 8,
  ///   children: [
  ///     SDGAButton(...),
  ///     SDGAButton(...),
  ///   ],
  /// )
  /// ```
  final Widget? actions;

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

  /// Determines whether the [title] widget is centered or not.
  final bool centerTitle;

  /// Determines whether to add a close button to the far top side of the dialog.
  final bool showCloseButton;

  /// Determines whether to constrain the maximum width of the dialog.
  ///
  /// When true (the default), the dialog will have a maximum width constraint
  /// of 560 pixels to maintain readability and follow design best practices.
  /// When false, the dialog width will only be constrained by its content
  /// and the screen size.
  ///
  /// Ignored when [constraints] is non-null.
  final bool constrainWidth;

  /// {@macro sdga.dialog.constraints}
  ///
  /// If null, the dialog is at least 280 logical pixels wide and, when
  /// [constrainWidth] is true, at most 560 logical pixels wide.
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
          bottom: child == null ? 0 : SDGANumbers.spacingMD,
        ),
        child: DefaultTextStyle(
          style: defaultTextStyle,
          textAlign: centerTitle ? TextAlign.center : TextAlign.start,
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
      if (showCloseButton) {
        titleWidget = Padding(
          // Reserve room for the close button (32px, 12px from the end).
          padding: centerTitle
              ? const EdgeInsets.symmetric(horizontal: SDGANumbers.spacing4XL)
              : const EdgeInsetsDirectional.only(end: SDGANumbers.spacing4XL),
          child: titleWidget,
        );
      }
    }

    Widget? contentWidget;
    if (child != null) {
      contentWidget = Flexible(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: SDGANumbers.spacingXL * paddingScaleFactor,
            ),
            child: child,
          ),
        ),
      );
    }

    Widget? actionsWidget;
    if (actions != null) {
      actionsWidget = Padding(
        padding: EdgeInsets.symmetric(
          horizontal: SDGANumbers.spacingXL * paddingScaleFactor,
        ),
        child: actions,
      );
    }

    Widget dialogChild = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (title != null) titleWidget!,
        if (child != null) contentWidget!,
        if (actions != null) actionsWidget!,
      ],
    );
    // Custom constraints are applied by [SDGADialog]; otherwise keep the SDGA
    // default width range.
    if (constraints == null) {
      dialogChild = ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: 280.0,
          maxWidth: constrainWidth ? 560.0 : double.infinity,
        ),
        child: dialogChild,
      );
    }
    dialogChild = IntrinsicWidth(stepWidth: 56.0, child: dialogChild);

    if (showCloseButton) {
      dialogChild = Stack(
        alignment: AlignmentDirectional.center,
        children: [
          dialogChild,
          PositionedDirectional(
            end: 12,
            top: 0,
            child: SDGATooltip(
              body: Text(MaterialLocalizations.of(context).closeButtonTooltip),
              semanticMessage: MaterialLocalizations.of(
                context,
              ).closeButtonTooltip,
              child: SDGAButton.close(
                removeBackground: true,
                size: SDGACloseButtonSize.medium,
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
        ],
      );
    }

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
