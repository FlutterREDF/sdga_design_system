import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:material_ui/material_ui.dart';

import 'app_localizations.dart';

/// The example's localizations: the SDGA texts, the app's own strings, and
/// material_ui's Material, Cupertino and widgets texts.
///
/// With `material_ui` in `pubspec.yaml`, `flutter gen-l10n` (Flutter 3.50.2
/// and later) puts material_ui's delegates in
/// `AppLocalizations.localizationsDelegates`, so the list can be spread as is.
const appLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  SDGALocalizations.delegate,
  ...AppLocalizations.localizationsDelegates,
];
