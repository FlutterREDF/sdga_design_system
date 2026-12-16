import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// Sample messages for the alert demos (inline alert, notification toast):
/// one realistic case per [SDGAAlertType].
extension AlertTypeExamples on SDGAAlertType {
  /// The icon the DGA library uses for each type.
  IconData get exampleIcon => switch (this) {
    SDGAAlertType.neutral ||
    SDGAAlertType.info => SDGAIconsStroke.informationCircle,
    SDGAAlertType.success => SDGAIconsStroke.checkmarkCircle02,
    SDGAAlertType.warning => SDGAIconsStroke.alertCircle,
    SDGAAlertType.error => SDGAIconsStroke.alert02,
  };

  String exampleTitle(AppLocalizations l10n) => switch (this) {
    SDGAAlertType.neutral => l10n.alertNeutralTitle,
    SDGAAlertType.info => l10n.alertInfoTitle,
    SDGAAlertType.success => l10n.alertSuccessTitle,
    SDGAAlertType.warning => l10n.alertWarningTitle,
    SDGAAlertType.error => l10n.alertErrorTitle,
  };

  String exampleHelper(AppLocalizations l10n) => switch (this) {
    SDGAAlertType.neutral => l10n.alertNeutralHelper,
    SDGAAlertType.info => l10n.alertInfoHelper,
    SDGAAlertType.success => l10n.alertSuccessHelper,
    SDGAAlertType.warning => l10n.alertWarningHelper,
    SDGAAlertType.error => l10n.alertErrorHelper,
  };
}

/// Shown in place of a dismissed alert, with a button that brings it back.
class DismissedAlert extends StatelessWidget {
  const DismissedAlert({super.key, required this.onShowAgain});

  final VoidCallback onShowAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.alertDismissed,
          textAlign: TextAlign.center,
          style: SDGATextStyles.textSmallRegular.copyWith(
            color: SDGAColorScheme.of(context).texts.secondaryParagraph,
          ),
        ),
        const SizedBox(height: SDGANumbers.spacingMD),
        SDGAButton(
          style: SDGAButtonStyle.secondary,
          size: SDGAWidgetSize.small,
          onPressed: onShowAgain,
          child: Text(l10n.alertShowAgain),
        ),
      ],
    );
  }
}
