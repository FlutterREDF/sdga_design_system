import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// A widget that displays a notification toast with customizable appearance and behavior.
///
/// The SDGANotificationToast provides a way to show temporary notifications or alerts
/// that typically appear at the top or bottom of the screen. It supports various
/// alert types, custom icons, and optional actions.
///
/// The toast has two layouts, matching the DGA library:
///
///  * a desktop layout (the default on screens 600 pixels wide or wider), with
///    the featured icon, the text and the close button in one row, the
///    [actions] in a row below the text, and an 8 pixel coloured line along
///    the start edge;
///  * a compact (mobile) layout (the default on narrower screens), with the
///    featured icon and the close button in a row above the text, the
///    [actions] stacked at full width, and the coloured line along the top
///    edge.
///
/// Use [compact] to pick a layout regardless of the screen width.
///
/// {@tool sample}
/// ```dart
/// SDGANotificationToast(
///   type: SDGAAlertType.info,
///   title: const Text('Notification'),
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
class SDGANotificationToast extends StatelessWidget {
  /// Creates an SDGANotificationToast.
  const SDGANotificationToast({
    super.key,
    this.type = SDGAAlertType.neutral,
    required this.title,
    this.icon,
    this.helperText,
    this.onDismissPressed,
    this.actions,
    this.compact,
  });

  /// The type of the notification.
  ///
  /// This can be used to apply different visual styles to the notification, such
  /// as different colors or icons.
  final SDGAAlertType type;

  /// The title of this notification.
  ///
  /// {@macro sdga.text_style}
  final Widget title;

  /// The icon to be displayed before the notification's title: a plain
  /// `Icon(SDGAIconsStroke.x)`, which the toast draws inside a circle tinted
  /// by [type].
  ///
  /// When null, the toast shows [SDGAAlertType.defaultIcon] for its [type].
  /// Since 2.0.0; it was required before.
  ///
  /// {@macro sdga.icon_style}
  final Widget? icon;

  /// Additional information or context about the notification.
  ///
  /// This can be used to provide more details or explanations to the user.
  ///
  /// {@macro sdga.text_style}
  final Widget? helperText;

  /// The callback function to be called when the user taps the close button.
  ///
  /// If this parameter is `null`, the close button will be hidden.
  ///
  /// Screen readers also offer it as the toast's dismiss action.
  final VoidCallback? onDismissPressed;

  /// The list of widgets to be displayed as actions for the notification.
  ///
  /// In the desktop layout the actions sit in a row (wrapping onto more rows
  /// when they don't fit) below the text. The DGA library uses 32 pixel high
  /// subtle buttons there: [SDGAButton]s with [SDGAButton.style] set to
  /// [SDGAButtonStyle.subtle] and [SDGAButton.size] set to
  /// [SDGAWidgetSize.small].
  ///
  /// In the [compact] layout the actions are stacked and stretched to the
  /// toast's width. The DGA library uses 40 pixel high secondary buttons
  /// there ([SDGAButtonStyle.secondary] at [SDGAWidgetSize.medium]):
  ///
  /// ```dart
  /// final bool compact = MediaQuery.sizeOf(context).width < 600;
  /// SDGANotificationToast(
  ///   title: Text('Notification'),
  ///   icon: Icon(SDGAIconsStroke.informationCircle),
  ///   actions: [
  ///     SDGAButton(
  ///       style: compact ? SDGAButtonStyle.secondary : SDGAButtonStyle.subtle,
  ///       size: compact ? SDGAWidgetSize.medium : SDGAWidgetSize.small,
  ///       onPressed: () {},
  ///       child: Text('Confirm'),
  ///     ),
  ///   ],
  /// )
  /// ```
  final List<Widget>? actions;

  /// Whether to use the compact (mobile) layout.
  ///
  /// When `null` (the default), the compact layout is used when the screen
  /// (`MediaQuery.sizeOf(context).width`) is narrower than
  /// [compactBreakpoint].
  final bool? compact;

  /// The screen width below which the toast uses its compact layout when
  /// [compact] is `null`.
  static const double compactBreakpoint = SDGABreakpoints.medium;

  // Figma: notification-toast-v-padding.
  static const double _verticalPadding = SDGANumbers.spacingXL;

  // Figma: notification-toast-desktop-h-padding.
  static const double _desktopHorizontalPadding = SDGANumbers.spacing3XL;

  // Figma: notification-toast-mobile-h-padding.
  static const double _compactHorizontalPadding = SDGANumbers.spacingXL;

  // Figma: notification-gap, between the body and the actions.
  static const double _sectionGap = SDGANumbers.spacingXL;

  // Figma: spacing-lg, between the featured icon and the text.
  static const double _iconGap = SDGANumbers.spacingLG;

  // Figma: spacing-xs, between the title and the helper text.
  static const double _textGap = SDGANumbers.spacingXS;

  // Figma: spacing-5xl, the actions row's inset on both sides.
  static const double _actionsInset = SDGANumbers.spacing5XL;

  // Figma: button-menu-gap.
  static const double _actionsGap = SDGANumbers.spacingMD;

  // Figma: the coloured line along the start (top on mobile) edge.
  static const double _lineWidth = 8.0;
  static const double _lineOpacity = 0.7;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final bool isCompact =
        compact ?? MediaQuery.sizeOf(context).width < compactBreakpoint;
    final bool hasActions = actions != null && actions!.isNotEmpty;

    final Widget featuredIcon = SDGAFeaturedIcon(
      circular: true,
      icon: icon ?? Icon(type.defaultIcon),
      color: type.color,
      size: SDGAFeaturedIconSizes.medium,
      style: SDGAFeaturedIconStyle.light,
    );
    final Widget? closeButton = onDismissPressed == null
        ? null
        : SDGAButton.close(
            size: SDGACloseButtonSize.medium,
            onPressed: onDismissPressed,
          );
    final Widget text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DefaultTextStyle(
          style: SDGATextStyles.textMediumSemiBold.copyWith(
            color: colors.texts.display,
          ),
          child: title,
        ),
        if (helperText != null) ...[
          const SizedBox(height: _textGap),
          DefaultTextStyle(
            style: SDGATextStyles.textSmallRegular.copyWith(
              color: colors.texts.primaryParagraph,
            ),
            child: helperText!,
          ),
        ],
      ],
    );

    final List<Widget> children;
    if (isCompact) {
      children = [
        Row(children: [featuredIcon, const Spacer(), ?closeButton]),
        const SizedBox(height: _sectionGap),
        text,
        if (hasActions) ...[
          const SizedBox(height: _sectionGap),
          for (int i = 0; i < actions!.length; i++) ...[
            if (i > 0) const SizedBox(height: _actionsGap),
            actions![i],
          ],
        ],
      ];
    } else {
      children = [
        Row(
          crossAxisAlignment: helperText != null
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: [
            featuredIcon,
            const SizedBox(width: _iconGap),
            Expanded(child: text),
            if (closeButton != null) ...[
              const SizedBox(width: _iconGap),
              closeButton,
            ],
          ],
        ),
        if (hasActions) ...[
          const SizedBox(height: _sectionGap),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: _actionsInset),
            child: Wrap(
              spacing: _actionsGap,
              runSpacing: _actionsGap,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: actions!,
            ),
          ),
        ],
      ];
    }

    final BorderSide line = BorderSide(
      width: _lineWidth,
      color: _getColor(colors).withValues(alpha: _lineOpacity),
    );
    return Semantics(
      container: true,
      liveRegion: true,
      onDismiss: onDismissPressed,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.backgrounds.notificationWhite,
          boxShadow: SDGAShadows.shadow3XL,
          borderRadius: const BorderRadius.all(
            Radius.circular(SDGANumbers.radiusMedium),
          ),
          border: isCompact
              ? Border(top: line)
              : BorderDirectional(start: line),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: _verticalPadding,
            horizontal: isCompact
                ? _compactHorizontalPadding
                : _desktopHorizontalPadding,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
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
}
