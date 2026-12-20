import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// A widget that displays an inline alert with customizable appearance and behavior.
///
/// The SDGAInlineAlert provides a way to show important information or notifications
/// inline within the app's UI. It supports various alert types, custom icons,
/// and optional actions.
///
/// {@tool sample}
/// ```dart
/// SDGAInlineAlert(
///   type: SDGAAlertType.info,
///   title: const Text('Alert message title'),
///   icon: const Icon(SDGAIconsStroke.helpCircle),
///   onDismissPressed: () {},
///   helperText: const Text('Helper Text'),
///   actions: [
///     SDGAButton(
///       style: SDGAButtonStyle.subtle,
///       size: SDGAWidgetSize.small,
///       child: const Text('Button'),
///       onPressed: () {},
///     ),
///     SDGAButton(
///       style: SDGAButtonStyle.subtle,
///       size: SDGAWidgetSize.small,
///       child: const Text('Button'),
///       onPressed: () {},
///     ),
///   ],
/// );
/// ```
/// {@end-tool}
class SDGAInlineAlert extends StatelessWidget {
  /// Creates an SDGAInlineAlert.
  const SDGAInlineAlert({
    super.key,
    this.type = SDGAAlertType.neutral,
    this.coloredBackground = false,
    required this.title,
    this.icon,
    this.helperText,
    this.onDismissPressed,
    this.actions,
  }) : assert(
         icon is! SDGAFeedbackIcon && icon is! SDGAFeaturedIcon,
         'SDGAInlineAlert.icon is drawn inside a featured circle already; '
         'pass a plain Icon(SDGAIconsStroke.x); the alert draws the featured '
         'circle.',
       );

  /// The type of the alert.
  ///
  /// This can be used to apply different visual styles to the alert, such
  /// as different colors or icons.
  final SDGAAlertType type;

  /// Whether the background of the alert should be colored based on the
  /// alert [type].
  final bool coloredBackground;

  /// The title of this alert.
  ///
  /// {@macro sdga.text_style}
  final Widget title;

  /// The icon to be displayed before the alert's title.
  ///
  /// When null, the alert shows [SDGAAlertType.defaultIcon] for its [type]:
  /// a tick for success, "!" in a circle for error, "!" in a triangle for
  /// warning and an "i" for info and neutral. Since 2.0.0; it was required before.
  ///
  /// Otherwise pass a plain `Icon(SDGAIconsStroke.x)`: the alert draws it inside its
  /// own circular [SDGAFeaturedIcon], tinted by [type]. Passing an
  /// [SDGAFeaturedIcon] or [SDGAFeedbackIcon] would draw a circle inside the
  /// circle, and asserts in debug mode.
  ///
  /// {@macro sdga.icon_style}
  final Widget? icon;

  /// Additional information or context about the alert.
  ///
  /// This can be used to provide more details or explanations to the user.
  ///
  /// {@macro sdga.text_style}
  final Widget? helperText;

  /// The callback function to be called when the user taps the close button.
  ///
  /// If this parameter is `null`, the close button will be hidden.
  final VoidCallback? onDismissPressed;

  /// The list of widgets to be displayed as actions for the alert.
  ///
  /// These are typically [SDGAButton] with [SDGAButton.style] set
  /// to [SDGAButtonStyle.subtle] and [SDGAButton.size] set to
  /// [SDGAWidgetSize.small] (the DGA size for alert actions). The row is
  /// sized to the actions: it grows with the text size and wraps onto more
  /// rows when they do not fit side by side, so larger buttons also show in
  /// full. For example:
  ///
  /// ```dart
  /// SDGAInlineAlert(
  ///   title: Text('Alert'),
  ///   icon: Icon(Icons.info),
  ///   actions: [
  ///     SDGAButton(
  ///       style: SDGAButtonStyle.subtle,
  ///       size: SDGAWidgetSize.small,
  ///       onPressed: () {},
  ///       child: Text('Confirm'),
  ///     ),
  ///   ],
  /// )
  /// ```
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    Widget child = Padding(
      padding: const EdgeInsets.symmetric(
        vertical: SDGANumbers.spacingXL,
        horizontal: SDGANumbers.spacing3XL,
      ),
      child: Row(
        crossAxisAlignment: helperText != null
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          SDGAFeaturedIcon(
            circular: true,
            icon: icon ?? Icon(type.defaultIcon),
            color: type.color,
            size: SDGAFeaturedIconSizes.small,
            style: SDGAFeaturedIconStyle.light,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DefaultTextStyle(
                  style: SDGATextStyles.textMediumSemiBold.copyWith(
                    color: colors.texts.defaultColor,
                  ),
                  child: title,
                ),
                if (helperText != null) ...[
                  const SizedBox(height: 8),
                  DefaultTextStyle(
                    style: SDGATextStyles.textSmallRegular.copyWith(
                      color: colors.texts.secondaryParagraph,
                    ),
                    child: helperText!,
                  ),
                ],
              ],
            ),
          ),
          if (onDismissPressed != null) ...[
            const SizedBox(width: 8),
            SDGAButton.close(
              size: SDGACloseButtonSize.small,
              onPressed: onDismissPressed,
            ),
          ],
        ],
      ),
    );
    if (actions != null && actions!.isNotEmpty) {
      child = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          child,
          const SizedBox(height: SDGANumbers.spacingXL),
          // Sized to the actions, not to a fixed 32px row, so their labels
          // can grow with the text size (WCAG 1.4.4) and wrap onto more rows
          // instead of clipping. Starts under the title (after the featured
          // icon and its gap).
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 8 + SDGANumbers.spacing3XL + 32,
              end: SDGANumbers.spacing3XL,
            ),
            child: Wrap(
              spacing: SDGANumbers.spacingMD,
              runSpacing: SDGANumbers.spacingMD,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: actions!,
            ),
          ),
          const SizedBox(height: SDGANumbers.spacingXL),
        ],
      );
    }
    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          // No shadow: an inline alert sits in the page flow, like the
          // fields around it. (Only the floating SDGANotificationToast has
          // one.)
          color: _getBackgroundColor(colors),
          borderRadius: const BorderRadius.all(
            Radius.circular(SDGANumbers.radiusMedium),
          ),
          border: SDGADoubleBorder(
            firstBorder: BorderDirectional(
              start: BorderSide(width: 8, color: _getColor(colors)),
            ),
            secondBorder: Border.all(width: 1, color: _getBorderColor(colors)),
          ),
        ),
        child: child,
      ),
    );
  }

  Color _getColor(SDGAColorScheme colors) {
    switch (type) {
      case SDGAAlertType.neutral:
        return colors.backgrounds.neutral200;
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

  Color _getBorderColor(SDGAColorScheme colors) {
    if (!coloredBackground) return colors.borders.neutralPrimary;
    switch (type) {
      case SDGAAlertType.neutral:
        return colors.borders.neutralPrimary;
      case SDGAAlertType.info:
        return colors.borders.infoLight;
      case SDGAAlertType.success:
        return colors.borders.successLight;
      case SDGAAlertType.warning:
        return colors.borders.warningLight;
      case SDGAAlertType.error:
        return colors.borders.errorLight;
    }
  }

  Color _getBackgroundColor(SDGAColorScheme colors) {
    if (!coloredBackground) return colors.backgrounds.white;
    switch (type) {
      case SDGAAlertType.neutral:
        return colors.backgrounds.neutral25;
      case SDGAAlertType.info:
        return colors.backgrounds.info25;
      case SDGAAlertType.success:
        return colors.backgrounds.success25;
      case SDGAAlertType.warning:
        return colors.backgrounds.warning25;
      case SDGAAlertType.error:
        return colors.backgrounds.error25;
    }
  }
}
