// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// The text sizes the app bar's text size button cycles through.
const List<double> kTextScales = [1.0, 1.5, 2.0];

/// The app-wide display settings: theme, language and text size.
///
/// [MainApp](../main.dart) owns the values; the app bar's buttons change them
/// through the callbacks.
class AppSettings extends InheritedWidget {
  const AppSettings({
    super.key,
    required super.child,
    required this.themeMode,
    required this.locale,
    required this.textScale,
    required this.changeThemeMode,
    required this.changeLocale,
    required this.changeTextScale,
  });

  final ThemeMode themeMode;
  final Locale locale;

  /// The text scale factor applied to the whole app, on top of nothing (the
  /// system setting is used as is when this is 1).
  final double textScale;

  final ValueChanged<ThemeMode> changeThemeMode;
  final ValueChanged<Locale> changeLocale;
  final ValueChanged<double> changeTextScale;

  bool get isDark => themeMode == ThemeMode.dark;
  bool get isArabic => locale.languageCode == 'ar';

  void toggleTheme() =>
      changeThemeMode(isDark ? ThemeMode.light : ThemeMode.dark);

  void toggleLocale() => changeLocale(Locale(isArabic ? 'en' : 'ar'));

  /// Moves to the next of [kTextScales], wrapping around.
  void cycleTextScale() {
    final index = kTextScales.indexOf(textScale);
    changeTextScale(kTextScales[(index + 1) % kTextScales.length]);
  }

  @override
  bool updateShouldNotify(AppSettings oldWidget) =>
      themeMode != oldWidget.themeMode ||
      locale != oldWidget.locale ||
      textScale != oldWidget.textScale;

  static AppSettings of(BuildContext context) => maybeOf(context)!;

  static AppSettings? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppSettings>();
}
