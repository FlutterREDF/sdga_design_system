import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// The locales every test app supports.
const kTestLocales = [Locale('en'), Locale('ar')];

/// Material, Cupertino and Widgets localizations for [kTestLocales].
const kTestLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

/// Builds a `ThemeData` with the SDGA extension for [brightness].
ThemeData sdgaTheme([Brightness brightness = Brightness.light]) =>
    ThemeData(brightness: brightness).applySDGATheme();

/// A light/dark x LTR/RTL test configuration.
class SDGATestConfig {
  const SDGATestConfig(this.brightness, this.textDirection);

  final Brightness brightness;
  final TextDirection textDirection;

  Locale get locale => textDirection == TextDirection.rtl
      ? const Locale('ar')
      : const Locale('en');

  @override
  String toString() =>
      '${brightness.name}/${textDirection == TextDirection.rtl ? 'rtl' : 'ltr'}';

  /// The four combinations: light/dark x LTR/RTL.
  static const all = [
    SDGATestConfig(Brightness.light, TextDirection.ltr),
    SDGATestConfig(Brightness.dark, TextDirection.ltr),
    SDGATestConfig(Brightness.light, TextDirection.rtl),
    SDGATestConfig(Brightness.dark, TextDirection.rtl),
  ];
}

/// Wraps [child] in an SDGA-themed `MaterialApp` (+ `Scaffold`) without
/// pumping it. See [pumpSDGA].
Widget sdgaApp(
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection? textDirection,
  Locale? locale,
  bool scaffold = true,
  TargetPlatform? platform,
  MediaQueryData Function(MediaQueryData)? mediaQuery,
}) {
  final effectiveLocale =
      locale ??
      (textDirection == TextDirection.rtl
          ? const Locale('ar')
          : const Locale('en'));
  var theme = sdgaTheme(brightness);
  if (platform != null) theme = theme.copyWith(platform: platform);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme,
    locale: effectiveLocale,
    supportedLocales: kTestLocales,
    localizationsDelegates: kTestLocalizationsDelegates,
    builder: (context, app) {
      Widget result = app!;
      if (mediaQuery != null) {
        result = MediaQuery(
          data: mediaQuery(MediaQuery.of(context)),
          child: result,
        );
      }
      if (textDirection != null) {
        result = Directionality(textDirection: textDirection, child: result);
      }
      return result;
    },
    home: scaffold ? Scaffold(body: child) : child,
  );
}

/// Pumps [child] inside an SDGA-themed `MaterialApp` and a `Scaffold`.
///
/// - [brightness] picks `SDGATheme.light()` or `.dark()` via `applySDGATheme`.
/// - [textDirection] forces a `Directionality`; when [locale] is null it also
///   picks `ar` for RTL and `en` for LTR.
/// - [surfaceSize] sets the logical test-surface size (DPR 1) and resets it
///   in a tear-down.
/// - [scaffold] false pumps [child] as the `home` directly.
/// - [settle] runs `pumpAndSettle` instead of a single `pump`.
Future<void> pumpSDGA(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection? textDirection,
  Locale? locale,
  Size? surfaceSize,
  bool scaffold = true,
  bool settle = false,
  TargetPlatform? platform,
  MediaQueryData Function(MediaQueryData)? mediaQuery,
}) async {
  if (surfaceSize != null) setSurfaceSize(tester, surfaceSize);
  await tester.pumpWidget(
    sdgaApp(
      child,
      brightness: brightness,
      textDirection: textDirection,
      locale: locale,
      scaffold: scaffold,
      platform: platform,
      mediaQuery: mediaQuery,
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

/// Sets the logical surface size (DPR 1) and resets it after the test.
void setSurfaceSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// A context below the `Scaffold` of the app pumped by [pumpSDGA], for
/// calling `showSDGADialog` and friends.
BuildContext scaffoldContext(WidgetTester tester) =>
    tester.element(find.byType(Scaffold).first);

/// The `SDGAColorScheme` in scope of [finder] (defaults to the scaffold).
SDGAColorScheme colorsOf(WidgetTester tester, [Finder? finder]) =>
    SDGAColorScheme.of(tester.element(finder ?? find.byType(Scaffold).first));
