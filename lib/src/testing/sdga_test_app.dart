// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../l10n/sdga_localizations.dart';
import '../theme/sdga_theme.dart';

/// A `MaterialApp` set up the way an SDGA app is, for tests: the SDGA theme,
/// the SDGA, Material, Cupertino and Widgets localizations, a locale and,
/// by default, a [Scaffold] around [child].
///
/// Pump it with `tester.pumpWidget`:
///
/// ```dart
/// await tester.pumpWidget(
///   const SDGATestApp(
///     locale: Locale('ar'),
///     brightness: Brightness.dark,
///     textScale: 2,
///     child: SDGATag(label: Text('جديد')),
///   ),
/// );
/// ```
///
/// To test at a phone's size, set the test view before pumping:
///
/// ```dart
/// tester.view.physicalSize = const Size(390, 844);
/// tester.view.devicePixelRatio = 1;
/// addTearDown(tester.view.reset);
/// ```
class SDGATestApp extends StatelessWidget {
  /// Creates an SDGA-themed test app around [child].
  const SDGATestApp({
    super.key,
    required this.child,
    this.locale,
    this.textDirection,
    this.brightness = Brightness.light,
    this.theme,
    this.textScale,
    this.platform,
    this.scaffold = true,
    this.localizationsDelegates = const [],
    this.builder,
  });

  /// The widget under test.
  final Widget child;

  /// The app's locale.
  ///
  /// Defaults to `ar` when [textDirection] is [TextDirection.rtl] and to `en`
  /// otherwise. `ar` gives right-to-left layout and the Arabic SDGA and
  /// Material texts.
  final Locale? locale;

  /// Forces a text direction, whatever [locale] is.
  ///
  /// Leave it null to take the direction from [locale].
  final TextDirection? textDirection;

  /// Picks the light or dark SDGA theme.
  ///
  /// Ignored when [theme] is given.
  final Brightness brightness;

  /// The app's own theme, for example the one the app passes to its
  /// `MaterialApp`.
  ///
  /// The SDGA theme extension is applied to it (with `applySDGATheme`) unless
  /// it already has one. Defaults to `ThemeData(brightness: brightness)` with
  /// the SDGA theme applied.
  final ThemeData? theme;

  /// Scales all text, like the system font size setting (for example `2.0`).
  ///
  /// Leave it null to keep the test's default (no scaling).
  final double? textScale;

  /// Overrides `ThemeData.platform`, for widgets that look different on iOS
  /// or macOS.
  final TargetPlatform? platform;

  /// Whether to put [child] in a [Scaffold]'s body (the default), which also
  /// gives it a [Material] ancestor. Pass false to make [child] the app's
  /// `home` as it is, for example a whole screen with its own [Scaffold].
  final bool scaffold;

  /// More localizations delegates, such as the app's own, listed before the
  /// SDGA and Global delegates.
  final List<LocalizationsDelegate<dynamic>> localizationsDelegates;

  /// Wraps the app's content, like `MaterialApp.builder`, inside the text
  /// scale and text direction set by this widget.
  final TransitionBuilder? builder;

  /// The locale [locale] defaults to for [textDirection].
  Locale get _effectiveLocale =>
      locale ??
      (textDirection == TextDirection.rtl
          ? const Locale('ar')
          : const Locale('en'));

  ThemeData get _effectiveTheme {
    var result = theme ?? ThemeData(brightness: brightness);
    if (result.extension<SDGATheme>() == null) {
      result = result.applySDGATheme();
    }
    if (platform != null) result = result.copyWith(platform: platform);
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final appLocale = _effectiveLocale;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _effectiveTheme,
      locale: appLocale,
      supportedLocales: {
        appLocale,
        ...SDGALocalizations.supportedLocales,
      }.toList(),
      localizationsDelegates: [
        ...localizationsDelegates,
        SDGALocalizations.delegate,
        // Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
        // ignore: deprecated_member_use
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        // ignore: deprecated_member_use
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, app) {
        Widget result = app!;
        if (builder != null) result = builder!(context, result);
        if (textScale != null) {
          result = MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale!)),
            child: result,
          );
        }
        if (textDirection != null) {
          result = Directionality(textDirection: textDirection!, child: result);
        }
        return result;
      },
      home: scaffold ? Scaffold(body: child) : child,
    );
  }
}
