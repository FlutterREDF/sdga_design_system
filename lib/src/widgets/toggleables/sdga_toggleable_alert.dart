// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// The alert message row of [SDGAToggleableLayout]: a feedback icon and the
/// message, coloured by [alertType].
///
/// Shared with the toggleable form fields, which show the validator's error
/// with it, so a group error looks like the alert of a single toggleable.
///
/// Not exported: it is an implementation detail of the toggleables.
class SDGAToggleableAlert extends StatelessWidget {
  /// Creates the alert row of a toggleable layout.
  const SDGAToggleableAlert({
    super.key,
    required this.message,
    this.alertType = SDGAAlertType.error,
    this.toggleableWidth = 32,
    this.trailToggleable = false,
  });

  /// The message to show.
  final String message;

  /// The colour and icon of the alert.
  final SDGAAlertType alertType;

  /// The width of the toggleable the message lines up with: the icon is
  /// centred in a box this wide, so the message starts where the label does.
  final double toggleableWidth;

  /// Whether the toggleable is after the label, in which case the icon is
  /// not boxed.
  final bool trailToggleable;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    return Row(
      children: [
        if (trailToggleable)
          _buildIcon()
        else
          // Centre the 24px icon in a box as wide as the toggleable, so the
          // message starts where the label does. On toggleables narrower
          // than the icon (small and extra-small checkboxes) the icon
          // overhangs the box slightly instead of getting negative padding.
          SizedBox(
            width: toggleableWidth,
            height: 32,
            child: OverflowBox(
              minWidth: 0,
              maxWidth: 24,
              minHeight: 0,
              maxHeight: 24,
              child: _buildIcon(),
            ),
          ),
        const SizedBox(width: SDGANumbers.spacingMD),
        Flexible(
          child: Text(
            message,
            style: SDGATextStyles.textSmallMedium.copyWith(
              color: alertType.color.getTextColor(colors),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIcon() {
    final SDGAFeedbackIconType iconType = switch (alertType) {
      SDGAAlertType.neutral || SDGAAlertType.info => SDGAFeedbackIconType.info,
      SDGAAlertType.success => SDGAFeedbackIconType.success,
      SDGAAlertType.warning ||
      SDGAAlertType.error => SDGAFeedbackIconType.warning,
    };
    return SDGAFeedbackIcon(
      type: iconType,
      color: alertType.color,
      outlineBorder: true,
      size: SDGAWidgetSize.large,
      useTriangle: alertType == SDGAAlertType.warning,
    );
  }
}
