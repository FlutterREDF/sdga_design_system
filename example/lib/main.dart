import 'dart:ui';

import 'package:example/example.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

void main() {
  runApp(const MainApp());
}

/// The showcase app of the SDGA design system.
class MainApp extends StatefulWidget {
  const MainApp({
    super.key,
    this.initialLocale = const Locale('en'),
    this.initialThemeMode = ThemeMode.light,
    this.initialTextScale = 1.0,
    this.initialPage,
  });

  final Locale initialLocale;
  final ThemeMode initialThemeMode;
  final double initialTextScale;

  /// The [CatalogEntry.id] of the page to open on start, e.g. while working
  /// on a widget. Null opens the home page.
  final String? initialPage;

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  late Locale _locale = widget.initialLocale;
  late ThemeMode _themeMode = widget.initialThemeMode;
  late double _textScale = widget.initialTextScale;

  static ThemeData _theme(Brightness brightness) {
    final ThemeData base = ThemeData.from(
      colorScheme: ColorScheme.fromSeed(
        seedColor: SDGAColors.primary,
        brightness: brightness,
      ),
    );
    // Plain Text and Material widgets in the DGA font too, with the Riyal
    // font for the currency sign.
    TextTheme withFont(TextTheme theme) => theme.apply(
      fontFamily: 'packages/sdga_design_system/IBMPlexSansArabic',
      fontFamilyFallback: const [SDGARiyal.fontFamilyWithPackage],
    );
    return base
        .copyWith(
          textTheme: withFont(base.textTheme),
          primaryTextTheme: withFont(base.primaryTextTheme),
        )
        .applySDGATheme();
  }

  @override
  Widget build(BuildContext context) {
    return AppSettings(
      themeMode: _themeMode,
      locale: _locale,
      textScale: _textScale,
      changeThemeMode: (mode) => setState(() => _themeMode = mode),
      changeLocale: (locale) => setState(() => _locale = locale),
      changeTextScale: (scale) => setState(() => _textScale = scale),
      child: MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
        locale: _locale,
        debugShowCheckedModeBanner: false,
        // Mouse drag scrolls too, for the showcase on desktop and web. Keep
        // the trackpad: macOS trackpads and the Magic Mouse scroll through
        // it, so leaving it out stops two-finger scrolling.
        scrollBehavior: const MaterialScrollBehavior().copyWith(
          dragDevices: {
            PointerDeviceKind.mouse,
            PointerDeviceKind.trackpad,
            PointerDeviceKind.touch,
            PointerDeviceKind.stylus,
            PointerDeviceKind.unknown,
          },
        ),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        themeMode: _themeMode,
        builder: (context, child) {
          if (_textScale == 1.0) return child!;
          return MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(_textScale)),
            child: child!,
          );
        },
        home: HomePage(initialPage: widget.initialPage),
      ),
    );
  }
}
