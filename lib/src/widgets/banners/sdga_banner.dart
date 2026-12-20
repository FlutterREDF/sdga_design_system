import 'package:flutter/widgets.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// A page-level banner that displays an important message, the DGA
/// "Notification" component.
///
/// The banner spans the width it is given, is tinted by [type] and has a
/// coloured line along its bottom edge. Its content flows on one line when it
/// fits: the feedback icon, the bold lead text ([title]), the message
/// ([content]) and then the optional link and button. Longer messages wrap,
/// and the actions move to the next line when they no longer fit beside the
/// message. The optional dismiss button sits at the trailing top corner.
///
/// To show a banner over the top of the screen for a while instead of in the
/// layout, use [showSDGABanner].
///
/// ```dart
/// SDGABanner(
///   type: SDGAAlertType.error,
///   title: 'Important:',
///   content: 'This is a very important banner message that requires attention',
///   onDismissPressed: () {},
/// )
/// ```
class SDGABanner extends StatelessWidget {
  /// Creates an SDGABanner.
  const SDGABanner({
    super.key,
    this.type = SDGAAlertType.success,
    this.showIcon = true,
    this.title,
    this.titleWidget,
    this.content,
    this.contentWidget,
    this.onDismissPressed,
    this.onLinkPressed,
    this.onButtonPressed,
    this.linkChild,
    this.buttonChild,
    this.lineProgress,
  }) : assert(
         content != null || contentWidget != null,
         'You must provide a [content] or [contentWidget]',
       );

  /// The type of banner to display, which determines the color scheme.
  final SDGAAlertType type;

  /// Whether to show the banner icon. Defaults to true.
  final bool showIcon;

  /// The lead text, shown in bold before the [content] (e.g. "Important:").
  final String? title;

  /// A custom widget to use as the banner title instead of [title].
  final Widget? titleWidget;

  /// The content text to display in the banner.
  final String? content;

  /// A custom widget to use as the banner content instead of [content].
  final Widget? contentWidget;

  /// The child widget to display in the optional link.
  final Widget? linkChild;

  /// The child widget to display in the optional button.
  final Widget? buttonChild;

  /// Callback function when the dismiss button is pressed.
  ///
  /// If this is null, the dismiss button is hidden.
  final VoidCallback? onDismissPressed;

  /// Callback function when the link is pressed.
  final VoidCallback? onLinkPressed;

  /// Callback function when the button is pressed.
  final VoidCallback? onButtonPressed;

  /// How much of the bottom line to draw, from 0.0 (none) to 1.0 (the full
  /// width, the default when this is null).
  ///
  /// The line is drawn from the start edge, so as the value falls it shrinks
  /// towards the start. [showSDGABanner] uses it to count down to the moment
  /// the banner closes by itself.
  final Animation<double>? lineProgress;

  // Figma: notification-alert-v-padding.
  static const double _verticalPadding = SDGANumbers.spacingMD;

  // Figma: notification-h-padding plus the inner spacing-3xl inset of the
  // content row, which also leaves room for the dismiss button.
  static const double _horizontalPadding =
      SDGANumbers.spacing3XL + SDGANumbers.spacing3XL;

  // On narrow screens (Figma has no mobile variant) the inset is halved,
  // except on the dismiss button's side, which keeps room for it.
  static const double _compactHorizontalPadding = SDGANumbers.spacing3XL;
  static const double _compactBreakpoint = SDGABreakpoints.medium;

  // Figma: the content row's minimum height (a 56 px banner for one line).
  static const double _minContentHeight = 40.0;

  static const double _gap = SDGANumbers.spacingMD;

  static const double _lineHeight = 2.0;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final Color textColor = type.color.getTextColor(colors);
    final bool hasActions = linkChild != null || buttonChild != null;

    Widget message = _buildMessage(textColor);
    if (hasActions) {
      message = Wrap(
        spacing: _gap,
        runSpacing: _gap,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [message, _buildActions()],
      );
    }

    final bool compact = MediaQuery.sizeOf(context).width < _compactBreakpoint;
    final double inset = compact
        ? _compactHorizontalPadding
        : _horizontalPadding;
    final Widget body = Padding(
      padding: EdgeInsetsDirectional.only(
        start: inset,
        end: onDismissPressed != null ? _horizontalPadding : inset,
        top: _verticalPadding,
        bottom: _verticalPadding,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _minContentHeight),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          heightFactor: 1.0,
          child: Row(
            children: [
              if (showIcon) ...[_buildIcon(), const SizedBox(width: _gap)],
              Expanded(child: message),
            ],
          ),
        ),
      ),
    );

    return Semantics(
      container: true,
      liveRegion: true,
      onDismiss: onDismissPressed,
      child: ClipRRect(
        borderRadius: const BorderRadius.all(
          Radius.circular(SDGANumbers.radiusExtraSmall),
        ),
        child: ColoredBox(
          color: type.color.getLightColor(colors),
          child: Stack(
            children: [
              body,
              // Figma draws the line over the bottom padding, so it doesn't
              // add to the height.
              PositionedDirectional(
                start: 0,
                end: 0,
                bottom: 0,
                height: _lineHeight,
                child: _buildLine(colors),
              ),
              if (onDismissPressed != null)
                PositionedDirectional(
                  // Centred on the first line, 16 px from the trailing edge.
                  end: SDGANumbers.spacing3XL - SDGANumbers.spacingMD,
                  top: _verticalPadding + (_minContentHeight - 32) / 2,
                  child: SDGAButton.close(
                    size: SDGACloseButtonSize.medium,
                    onPressed: onDismissPressed,
                    removeBackground: true,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessage(Color textColor) {
    final TextStyle regular = SDGATextStyles.textMediumRegular.copyWith(
      color: textColor,
    );
    final TextStyle bold = SDGATextStyles.textMediumBold.copyWith(
      color: textColor,
    );
    if (titleWidget == null && contentWidget == null) {
      // One paragraph, so that a long message wraps under the lead text.
      return Text.rich(
        TextSpan(
          style: regular,
          children: [
            // The en space is the 8 px gap of the Figma at 16 px.
            if (title != null) TextSpan(text: '${title!} ', style: bold),
            TextSpan(text: content),
          ],
        ),
      );
    }
    final bool hasTitle = title != null || titleWidget != null;
    return DefaultTextStyle(
      style: regular,
      child: Wrap(
        spacing: _gap,
        runSpacing: _gap,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (hasTitle)
            DefaultTextStyle(style: bold, child: titleWidget ?? Text(title!)),
          contentWidget ?? Text(content!),
        ],
      ),
    );
  }

  Widget _buildActions() {
    // A Wrap, so that the link and the button stack on a narrow screen with
    // large text instead of overflowing.
    return Wrap(
      spacing: _gap,
      runSpacing: _gap,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (linkChild != null)
          SDGALink(
            onPressed: onLinkPressed,
            inline: true,
            style: SDGAWidgetStyle.neutral,
            child: linkChild,
          ),
        if (buttonChild != null)
          SDGAButton(
            size: SDGAWidgetSize.small,
            style: SDGAButtonStyle.primaryNeutral,
            onPressed: onButtonPressed,
            child: buttonChild,
          ),
      ],
    );
  }

  Widget _buildLine(SDGAColorScheme colors) {
    final Widget line = ColoredBox(color: _getLineColor(colors));
    final Animation<double>? progress = lineProgress;
    if (progress == null) return line;
    return AnimatedBuilder(
      animation: progress,
      builder: (context, child) => FractionallySizedBox(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: progress.value.clamp(0.0, 1.0),
        child: child,
      ),
      child: line,
    );
  }

  Color _getLineColor(SDGAColorScheme colors) {
    switch (type) {
      case SDGAAlertType.neutral:
        return colors.backgrounds.black.withValues(alpha: 0.6);
      case SDGAAlertType.info:
        return colors.backgrounds.info.withValues(alpha: 0.6);
      case SDGAAlertType.success:
        return colors.backgrounds.success.withValues(alpha: 0.6);
      case SDGAAlertType.warning:
        return colors.backgrounds.warning.withValues(alpha: 0.6);
      case SDGAAlertType.error:
        return colors.backgrounds.error.withValues(alpha: 0.7);
    }
  }

  Widget _buildIcon() {
    SDGAFeedbackIconType iconType;
    switch (type) {
      case SDGAAlertType.neutral:
      case SDGAAlertType.info:
        iconType = SDGAFeedbackIconType.info;
        break;
      case SDGAAlertType.success:
        iconType = SDGAFeedbackIconType.success;
        break;
      case SDGAAlertType.warning:
      case SDGAAlertType.error:
        // Figma: "Error-!" (circle) and "Warning-!-triangle".
        iconType = SDGAFeedbackIconType.warning;
        break;
    }
    return SDGAFeedbackIcon(
      type: iconType,
      color: type.color,
      size: SDGAWidgetSize.large,
      useTriangle: type == SDGAAlertType.warning,
    );
  }
}
