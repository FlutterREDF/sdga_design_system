import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// A widget that provides a standardized layout for toggleable inputs with supporting content.
///
/// This widget manages the layout and presentation of a toggleable input (like a checkbox or switch)
/// along with associated content such as labels, helper text, and alert messages. It handles proper
/// spacing, alignment, and visual states of the toggleable and its related elements.
///
/// ```dart
/// SDGAToggleableLayout(
///   toggleable: SDGACheckbox(value: true),
///   labelText: 'Enable notifications',
///   helperText: 'You will receive updates about your account',
/// )
/// ```
class SDGAToggleableLayout extends StatelessWidget {
  /// Creates an SDGAToggleableLayout.
  const SDGAToggleableLayout({
    super.key,
    required this.toggleable,
    this.label,
    this.labelText,
    this.helperText,
    this.alertMessage,
    this.alertType = SDGAAlertType.error,
    this.toggleableWidth = 32,
    this.trailToggleable = false,
    required this.states,
  }) : assert(label != null || labelText != null,
            'You need to provide either label or labelText');

  /// The toggleable widget to be displayed (e.g., checkbox, switch).
  ///
  /// This is typically a widget that can be toggled between two states,
  /// such as [SDGACheckbox] or [SDGASwitch].
  final Widget toggleable;

  /// A custom widget to be used as the label.
  ///
  /// {@macro sdga.text_style}
  ///
  /// If both [label] and [labelText] are provided, [label] takes precedence.
  /// This allows for more complex label layouts when needed.
  final Widget? label;

  /// The text to be displayed as the label.
  ///
  /// This text provides context or describes the option being selected or deselected.
  /// Ignored if [label] is provided.
  final String? labelText;

  /// Additional information displayed below the label to help users understand
  /// the purpose or implications of the toggleable input.
  final String? helperText;

  /// A message displayed when certain conditions are met or actions are triggered.
  ///
  /// This is typically used to show error states or important information
  /// related to the current state of the toggleable.
  final String? alertMessage;

  /// Determines the visual style and color of the alert message.
  ///
  /// Defaults to [SDGAAlertType.info].
  final SDGAAlertType alertType;

  /// The width allocated for the toggleable widget.
  ///
  /// This value is used to calculate proper padding and alignment of all elements
  /// in the layout. Defaults to 40.0.
  final double toggleableWidth;

  /// Whether to position the toggleable widget after the label.
  ///
  /// When true, the toggleable appears at the end of the layout.
  /// When false, it appears at the start. Defaults to false.
  final bool trailToggleable;

  /// The current states of the toggleable layout.
  ///
  /// These states affect the visual presentation of the layout, such as
  /// focus indicators and label colors. Common states include pressed,
  /// focused, and disabled.
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);

    Widget child = Row(
      children: [
        if (!trailToggleable) ...[
          toggleable,
          const SizedBox(width: SDGANumbers.spacingMD),
        ],
        Expanded(
          child: DefaultTextStyle.merge(
            style: SDGATextStyles.textMediumMedium.copyWith(
                color: states.contains(WidgetState.disabled)
                    ? colors.globals.textDefaultDisabled
                    : colors.texts.display),
            child: label ?? Text(labelText!),
          ),
        ),
        if (trailToggleable) ...[
          const SizedBox(width: SDGANumbers.spacingMD),
          toggleable,
        ],
      ],
    );
    if (helperText != null || alertMessage != null) {
      child = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          child,
          if (helperText != null) ...[
            const SizedBox(height: SDGAConstants.spacing1),
            Padding(
              padding: trailToggleable
                  ? EdgeInsets.zero
                  : EdgeInsetsDirectional.only(
                      start: SDGANumbers.spacingXL + toggleableWidth),
              child: Text(
                helperText!,
                style: SDGATextStyles.textSmallRegular
                    .copyWith(color: colors.texts.secondaryParagraph),
              ),
            ),
          ],
          if (alertMessage != null) ...[
            const SizedBox(height: SDGAConstants.spacing1),
            Row(
              children: [
                Padding(
                  padding: trailToggleable
                      ? EdgeInsets.zero
                      : EdgeInsets.symmetric(
                          horizontal: (toggleableWidth - 24) / 2,
                          vertical: 4,
                        ),
                  child: _buildIcon(),
                ),
                const SizedBox(width: SDGANumbers.spacingXL),
                Text(
                  alertMessage!,
                  style: SDGATextStyles.textSmallMedium.copyWith(
                    color: alertType.color.getTextColor(colors),
                  ),
                ),
              ],
            )
          ],
        ],
      );
    }
    return DecoratedBox(
      decoration: states.contains(WidgetState.focused)
          ? BoxDecoration(
              border: Border.all(color: colors.borders.black, width: 2),
              borderRadius: const BorderRadius.all(
                  Radius.circular(SDGANumbers.radiusSmall)),
            )
          : const BoxDecoration(),
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: child,
      ),
    );
  }

  Widget _buildIcon() {
    SDGAFeedbackIconType iconType;
    switch (alertType) {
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
      color: alertType.color,
      outlineBorder: true,
      size: SDGAWidgetSize.large,
      useTriangle: alertType == SDGAAlertType.warning,
    );
  }
}
