// Derived from material_ui 1.14.0: `AlertDialog`
// (lib/src/dialog.dart).

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// A SDGA Design alert dialog.
///
/// An alert dialog (also known as a basic dialog) informs the user about
/// situations that require acknowledgment. An alert dialog has an optional
/// title and an optional list of actions. The title is displayed above the
/// content and the actions are displayed below the content.
///
/// For dialogs that offer the user a choice between several options, consider
/// using a [SDGASimpleDialog].
///
/// Typically passed as the child widget to [showSDGADialog], which displays the
/// dialog.
///
/// ```dart
/// Future<bool?> _showMyDialog() async {
///   return showSDGADialog<bool>(
///     context: context,
///     barrierDismissible: false, // user must tap button!
///     builder: (BuildContext context) {
///       return SDGAAlertDialog(
///         title: const Text('AlertDialog Title'),
///         content: const SingleChildScrollView(
///           child: ListBody(
///             children: <Widget>[
///               Text('This is a demo alert dialog.'),
///               Text('Would you like to approve of this message?'),
///             ],
///           ),
///         ),
///         actions: <Widget>[
///           SDGAButton(
///             size: SDGAWidgetSize.medium,
///             style: SDGAButtonStyle.primaryNeutral,
///             child: const Text('Yes'),
///             onPressed: () => Navigator.pop(context, true),
///           ),
///           SDGAButton(
///             size: SDGAWidgetSize.medium,
///             style: SDGAButtonStyle.secondaryOutline,
///             child: const Text('No'),
///             onPressed: () => Navigator.pop(context, false),
///           ),
///         ],
///       );
///     },
///   );
/// }
/// ```
/// ## Alert dialogs and scrolling
///
/// By default, alert dialogs size themselves to contain their children.
///
/// If the content is too large to fit on the screen vertically, the dialog will
/// display the title and actions, and let the _[content]_ overflow. This is
/// rarely desired. Consider using a scrolling widget for [content], such as
/// [SingleChildScrollView], to avoid overflow.
///
/// Because the dialog attempts to size itself to the contents, the [content]
/// must support reporting its intrinsic dimensions. In particular, this means
/// that lazily-rendered widgets such as [ListView], [GridView], and
/// [CustomScrollView], will not work in an [SDGAAlertDialog] unless they are
/// wrapped in a widget that forces a particular size (e.g. a [SizedBox]).
///
/// For finer-grained control over the sizing of a dialog, consider using
/// [SDGADialog] directly.
///
/// See also:
///
///  * [SDGASimpleDialog], which handles the scrolling of the contents but has no [actions].
///  * [SDGADialog], on which [SDGAAlertDialog] and [SDGASimpleDialog] are based.
///  * [showSDGADialog], which actually displays the dialog and returns its result.
class SDGAAlertDialog extends StatelessWidget {
  /// Creates an alert dialog.
  ///
  /// Typically used in conjunction with [showSDGADialog].
  const SDGAAlertDialog({
    super.key,
    this.icon,
    this.title,
    this.content,
    this.actions,
    this.semanticLabel,
    this.insetPadding,
    this.alignment,
    this.scrollable = false,
    this.centerTitle = false,
    this.showCloseButton = true,
    this.constraints,
  });

  /// An optional icon to display at the top of the dialog.
  ///
  /// Typically, an [SDGAFeaturedIcon] widget.
  final Widget? icon;

  /// The (optional) title of the dialog is displayed in a large font at the top
  /// of the dialog, below the (optional) [icon].
  ///
  /// Typically a [Text] widget.
  ///
  /// {@macro sdga.text_style}
  final Widget? title;

  /// The (optional) content of the dialog is displayed in the center of the
  /// dialog in a lighter font.
  ///
  /// Typically this is a [SingleChildScrollView] that contains the dialog's
  /// message. As noted in the [SDGAAlertDialog] documentation, it's important
  /// to use a [SingleChildScrollView] if there's any risk that the content
  /// will not fit, as the contents will otherwise overflow the dialog.
  ///
  /// The [content] must support reporting its intrinsic dimensions. In
  /// particular, [ListView], [GridView], and [CustomScrollView] cannot be used
  /// here unless they are first wrapped in a widget that itself can report
  /// intrinsic dimensions, such as a [SizedBox].
  ///
  /// {@macro sdga.text_style}
  final Widget? content;

  /// The (optional) set of actions that are displayed at the bottom of the
  /// dialog within a [Column].
  ///
  /// Typically this is a list of [SDGAButton] widgets. It is recommended to
  /// set the primary button's style to [SDGAButtonStyle.primaryNeutral] and
  /// to set the other buttons' style to [SDGAButtonStyle.secondaryOutline]
  final List<Widget>? actions;

  /// The semantic label of the dialog used by accessibility frameworks to
  /// announce screen transitions when the dialog is opened and closed.
  ///
  /// In iOS, if this label is not provided, a semantic label will be inferred
  /// from the [title] if it is not null.
  ///
  /// In Android, if this label is not provided, the dialog will use the
  /// [MaterialLocalizations.alertDialogLabel] as its label.
  ///
  /// See also:
  ///
  ///  * [SemanticsConfiguration.namesRoute], for a description of how this
  ///    value is used.
  final String? semanticLabel;

  /// {@macro material_ui.dialog.insetPadding}
  final EdgeInsets? insetPadding;

  /// {@macro material_ui.dialog.alignment}
  final AlignmentGeometry? alignment;

  /// Determines whether the [title] and [content] widgets are wrapped in a
  /// scrollable.
  ///
  /// This configuration is used when the [title] and [content] are expected
  /// to overflow. Both [title] and [content] are wrapped in a scroll view,
  /// allowing all overflowed content to be visible while still showing the
  /// button bar.
  final bool scrollable;

  /// Determines whether the [title] and [icon] widgets are centered or not.
  final bool centerTitle;

  /// Determines whether to add a close button to the far top side of the dialog.
  ///
  /// It's preferred to only show the close button when the [icon] is not null, to avoid
  /// obscuring the [title].
  final bool showCloseButton;

  /// {@macro sdga.dialog.constraints}
  ///
  /// If null, the default is `const BoxConstraints(minWidth: 280.0)`.
  final BoxConstraints? constraints;

  @override
  Widget build(BuildContext context) {
    assert(debugCheckHasMaterialLocalizations(context));
    final SDGAColorScheme colors = SDGAColorScheme.of(context);

    String? label = semanticLabel;
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        break;
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
        label ??= MaterialLocalizations.of(context).alertDialogLabel;
    }

    Widget? iconWidget;
    Widget? titleWidget;
    Widget? contentWidget;
    Widget? actionsWidget;

    if (icon != null) {
      iconWidget = Align(
        alignment: centerTitle
            ? Alignment.center
            : AlignmentDirectional.centerStart,
        child: IconTheme(
          data: IconThemeData(
            color: colors.icons.defaultColor,
            size: SDGAIconSizes.medium,
          ),
          child: icon!,
        ),
      );
    }

    if (title != null) {
      titleWidget = DefaultTextStyle(
        style: SDGATextStyles.textLargeSemiBold.copyWith(
          color: colors.texts.display,
        ),
        textAlign: centerTitle ? TextAlign.center : TextAlign.start,
        child: Semantics(
          // For iOS platform, the focus always lands on the title.
          // Set nameRoute to false to avoid title being announce twice.
          namesRoute:
              label == null && defaultTargetPlatform != TargetPlatform.iOS,
          container: true,
          child: title,
        ),
      );
      if (showCloseButton) {
        titleWidget = Padding(
          padding: const EdgeInsetsDirectional.only(
            end: SDGANumbers.spacing4XL,
          ),
          child: titleWidget,
        );
      }
    }

    if (content != null) {
      contentWidget = DefaultTextStyle(
        style: SDGATextStyles.textSmallRegular.copyWith(
          color: colors.texts.primaryParagraph,
        ),
        child: Semantics(
          container: true,
          explicitChildNodes: true,
          child: content,
        ),
      );
    }

    if (actions != null) {
      actionsWidget = Column(
        // alignment: MainAxisAlignment.end,
        spacing: SDGANumbers.spacingMD,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        // overflowAlignment: OverflowBarAlignment.end,
        // overflowDirection: actionsOverflowDirection ?? VerticalDirection.down,
        // overflowSpacing: SDGANumbers.spacingMD,
        children: actions!,
      );
    }

    // The gap above the actions only separates them from the body; a dialog
    // with only actions keeps the dialog's own padding above them.
    final bool hasBody = icon != null || title != null || content != null;
    final bool showActionsGap = actions != null && hasBody;

    List<Widget> columnChildren;
    if (scrollable) {
      columnChildren = <Widget>[
        if (hasBody)
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: SDGANumbers.spacingMD,
                children: <Widget>[
                  if (icon != null) iconWidget!,
                  if (title != null) titleWidget!,
                  if (content != null) contentWidget!,
                ],
              ),
            ),
          ),
        if (showActionsGap) const SizedBox(height: SDGANumbers.spacingMD),
        if (actions != null) actionsWidget!,
      ];
    } else {
      columnChildren = <Widget>[
        if (icon != null) iconWidget!,
        if (title != null) titleWidget!,
        if (content != null) Flexible(child: contentWidget!),
        if (showActionsGap) const SizedBox(height: SDGANumbers.spacingMD),
        if (actions != null) actionsWidget!,
      ];
    }

    Widget dialogChild = Stack(
      alignment: AlignmentDirectional.center,
      children: [
        Padding(
          padding: const EdgeInsets.all(SDGANumbers.spacing3XL),
          child: IntrinsicWidth(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: SDGANumbers.spacingMD,
              children: columnChildren,
            ),
          ),
        ),
        if (showCloseButton)
          PositionedDirectional(
            end: 18,
            top: 18,
            child: SDGAButton.close(
              removeBackground: true,
              size: SDGACloseButtonSize.medium,
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: () => Navigator.pop(context),
            ),
          ),
      ],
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
      padding: EdgeInsets.zero,
      insetPadding: insetPadding,
      alignment: alignment,
      semanticsRole: SemanticsRole.alertDialog,
      constraints: constraints,
      child: dialogChild,
    );
  }
}
