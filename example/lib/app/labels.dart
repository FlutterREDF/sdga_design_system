import 'package:example/l10n/app_localizations.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// Shorthand for the app's strings: `context.l10n.appTitle`.
extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

// Localized labels of the package enums several pages offer as options.
// Page-specific enums keep their labels in their own page.

extension SDGAWidgetSizeLabel on SDGAWidgetSize {
  String label(AppLocalizations l10n) => switch (this) {
    SDGAWidgetSize.small => l10n.optSmall,
    SDGAWidgetSize.medium => l10n.optMedium,
    SDGAWidgetSize.large => l10n.optLarge,
  };
}

extension SDGAWidgetStyleLabel on SDGAWidgetStyle {
  String label(AppLocalizations l10n) => switch (this) {
    SDGAWidgetStyle.neutral => l10n.optNeutral,
    SDGAWidgetStyle.brand => l10n.optBrand,
    SDGAWidgetStyle.onColor => l10n.optOnColor,
  };
}

extension SDGAWidgetColorLabel on SDGAWidgetColor {
  String label(AppLocalizations l10n) => switch (this) {
    SDGAWidgetColor.neutral => l10n.optNeutral,
    SDGAWidgetColor.info => l10n.optInfo,
    SDGAWidgetColor.success => l10n.optSuccess,
    SDGAWidgetColor.warning => l10n.optWarning,
    SDGAWidgetColor.error => l10n.optError,
  };
}

extension SDGAAlertTypeLabel on SDGAAlertType {
  String label(AppLocalizations l10n) => color.label(l10n);
}

extension SDGAInputSizeLabel on SDGAInputSize {
  String label(AppLocalizations l10n) => switch (this) {
    SDGAInputSize.medium => l10n.optMedium,
    SDGAInputSize.large => l10n.optLarge,
  };
}

extension AxisLabel on Axis {
  String label(AppLocalizations l10n) => switch (this) {
    Axis.horizontal => l10n.optHorizontal,
    Axis.vertical => l10n.optVertical,
  };
}
