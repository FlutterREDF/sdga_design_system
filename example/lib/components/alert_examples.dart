import 'package:example/example.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// Sample messages for the alert demos (inline alert, notification toast):
/// one realistic case per [SDGAAlertType].
extension AlertTypeExamples on SDGAAlertType {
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
