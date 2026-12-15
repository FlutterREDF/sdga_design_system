import 'package:flutter/widgets.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// A banner widget that displays some content with customizable styling.
///
/// This widget provides a standardized way to show important messages to users
/// with various visual styles and optional interactive elements like buttons and links.
///
/// ```dart
/// SDGABanner(
///   type: SDGAAlertType.info,
///   title: 'Information',
///   content: 'This is an informative message.',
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
  }) : assert(
         content != null || contentWidget != null,
         'You must provide a [content] or [contentWidget]',
       );

  /// The type of banner to display, which determines the color scheme.
  final SDGAAlertType type;

  /// Whether to show the banner icon. Defaults to true.
  final bool showIcon;

  /// The title text to display in the banner.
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
  final VoidCallback? onDismissPressed;

  /// Callback function when the link is pressed.
  final VoidCallback? onLinkPressed;

  /// Callback function when the button is pressed.
  final VoidCallback? onButtonPressed;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final bool hasContent = content != null || contentWidget != null;
    final bool hasActions = linkChild != null || buttonChild != null;
    final child = Container(
      decoration: BoxDecoration(
        color: type.color.getLightColor(colors),
        border: Border(
          bottom: BorderSide(color: _getBorderColor(colors), width: 2),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: SDGANumbersNotifications.alertHorizontalPadding,
        vertical: SDGANumbersNotifications.alertVerticalPadding,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 24.0),
            child: Row(
              children: [
                if (showIcon) ...[
                  _buildIcon(),
                  const SizedBox(width: SDGANumbersNotifications.gap),
                ],
                if (title != null || titleWidget != null)
                  DefaultTextStyle(
                    style: SDGATextStyles.textMediumBold.copyWith(
                      color: type.color.getTextColor(colors),
                    ),
                    child: Expanded(child: titleWidget ?? Text(title!)),
                  ),
                if (onDismissPressed != null)
                  const SizedBox(width: SDGANumbersNotifications.gap + 32),
              ],
            ),
          ),
          if (hasContent) ...[
            const SizedBox(height: SDGANumbersNotifications.gap),
            DefaultTextStyle(
              style: SDGATextStyles.textMediumRegular.copyWith(
                color: type.color.getTextColor(colors),
              ),
              child: contentWidget ?? Text(content!),
            ),
          ],
          // The action row is only reserved when there is an action to show.
          if (hasActions) ...[
            const SizedBox(height: SDGANumbersNotifications.gap),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (linkChild != null) ...[
                    SDGALink(
                      onPressed: onLinkPressed,
                      inline: true,
                      style: SDGAWidgetStyle.neutral,
                      child: linkChild,
                    ),
                    if (buttonChild != null)
                      const SizedBox(width: SDGAConstants.spacing2),
                  ],
                  if (buttonChild != null) ...[
                    SDGAButton(
                      size: SDGAWidgetSize.small,
                      style: SDGAButtonStyle.primaryNeutral,
                      onPressed: onButtonPressed,
                      child: buttonChild,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
    if (onDismissPressed != null) {
      return Stack(
        children: [
          child,
          Positioned.directional(
            textDirection: Directionality.of(context),
            end: SDGANumbersNotifications.alertHorizontalPadding / 2,
            top: SDGANumbersNotifications.alertVerticalPadding / 2,
            child: SDGAButton.close(
              size: SDGACloseButtonSize.medium,
              onPressed: onDismissPressed,
              removeBackground: true,
            ),
          ),
        ],
      );
    } else {
      return child;
    }
  }

  Color _getBorderColor(SDGAColorScheme colors) {
    switch (type) {
      case SDGAAlertType.neutral:
        return colors.backgrounds.black;
      case SDGAAlertType.info:
        return colors.backgrounds.info;
      case SDGAAlertType.success:
        return colors.backgrounds.success;
      case SDGAAlertType.warning:
        return colors.backgrounds.warning;
      case SDGAAlertType.error:
        return colors.backgrounds.error;
    }
  }

  Widget _buildIcon() {
    SDGAFeedbackIconType iconType;
    switch (type) {
      case SDGAAlertType.neutral:
        iconType = SDGAFeedbackIconType.info;
        break;
      case SDGAAlertType.info:
        iconType = SDGAFeedbackIconType.info;
        break;
      case SDGAAlertType.success:
        iconType = SDGAFeedbackIconType.success;
        break;
      case SDGAAlertType.warning:
        iconType = SDGAFeedbackIconType.warning;
        break;
      case SDGAAlertType.error:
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
