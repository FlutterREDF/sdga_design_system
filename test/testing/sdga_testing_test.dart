import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_design_system/testing.dart';
import 'package:sdga_icons/sdga_icons.dart';

TextPainter _layout(String text, TextStyle style) => TextPainter(
  text: TextSpan(text: text, style: style),
  textDirection: TextDirection.ltr,
)..layout();

// flutter test --platform chrome draws all text with its test font, so
// loadSDGAFonts does nothing there and the glyph checks only run on the VM.
const String? _vmOnly = kIsWeb
    ? 'The web test environment draws every font with its test font'
    : null;

Future<void> _pump(WidgetTester tester, SDGATestApp app) async {
  await tester.pumpWidget(app);
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('loadSDGAFonts', () {
    // Runs first: the fonts stay loaded for the rest of the file.
    test('replaces the Ahem boxes with the SDGA fonts', () async {
      const textStyle = TextStyle(
        fontFamily: 'IBMPlexSansArabic',
        package: 'sdga_design_system',
        fontSize: 20,
      );
      final icon = SDGAIconsStroke.home01;
      final iconStyle = TextStyle(
        fontFamily: icon.fontFamily,
        package: icon.fontPackage,
        fontSize: 20,
      );
      final iconText = String.fromCharCode(icon.codePoint);

      // Ahem draws every glyph as a 1em square.
      final ahemText = _layout('iiii', textStyle);
      expect(ahemText.width, 80);
      final ahemIcon = _layout(iconText, iconStyle).computeLineMetrics().single;
      const riyalStyle = TextStyle(
        fontFamily: SDGARiyal.fontFamily,
        package: 'sdga_design_system',
        fontSize: 20,
      );
      expect(_layout(SDGARiyal.symbol, riyalStyle).width, 20);

      await loadSDGAFonts();

      // The Riyal sign is no longer a 1em Ahem square, in its own family and
      // as the fallback of the SDGA text styles.
      expect(_layout(SDGARiyal.symbol, riyalStyle).width, isNot(20));
      expect(
        _layout(
          SDGARiyal.symbol,
          riyalStyle.copyWith(fontWeight: FontWeight.w700),
        ).width,
        isNot(20),
      );
      final textStyleRiyal = _layout(
        SDGARiyal.symbol,
        SDGATextStyles.textLargeRegular,
      );
      expect(
        textStyleRiyal.width,
        isNot(SDGATextStyles.textLargeRegular.fontSize),
      );

      final plexText = _layout('iiii', textStyle);
      expect(plexText.width, lessThan(40));
      final arabic = _layout('مرحبا', textStyle);
      expect(arabic.width, isNot(100));
      final plexIcon = _layout(iconText, iconStyle).computeLineMetrics().single;
      expect(plexIcon.ascent, isNot(ahemIcon.ascent));
    }, skip: _vmOnly);

    test('the SDGA text styles use the loaded font', () {
      final style = SDGATextStyles.textLargeRegular;
      expect(_layout('iiii', style).width, lessThan(style.fontSize! * 2));
    }, skip: _vmOnly);

    test('can be called again', () async {
      await loadSDGAFonts();
      await loadSDGAFonts();
    });

    test('completes at once on the web', () async {
      await loadSDGAFonts().timeout(const Duration(seconds: 5));
    }, skip: !kIsWeb);
  });

  group('SDGATestApp', () {
    testWidgets('gives the light SDGA theme in English by default', (
      tester,
    ) async {
      await _pump(tester, const SDGATestApp(child: Text('x')));
      final context = tester.element(find.text('x'));
      expect(SDGAColorScheme.of(context).isDark, isFalse);
      expect(Directionality.of(context), TextDirection.ltr);
      expect(Localizations.localeOf(context), const Locale('en'));
      expect(SDGALocalizations.of(context), isA<SDGALocalizationsEn>());
      expect(find.byType(Scaffold), findsOneWidget);
      expect(Material.maybeOf(context), isNotNull);
    });

    testWidgets('ar lays out right to left with Arabic texts', (tester) async {
      await _pump(
        tester,
        const SDGATestApp(locale: Locale('ar'), child: Text('x')),
      );
      final context = tester.element(find.text('x'));
      expect(Directionality.of(context), TextDirection.rtl);
      expect(SDGALocalizations.of(context), isA<SDGALocalizationsAr>());
      expect(MaterialLocalizations.of(context).okButtonLabel, isNot('OK'));
    });

    testWidgets('dark gives the dark SDGA color scheme', (tester) async {
      await _pump(
        tester,
        const SDGATestApp(brightness: Brightness.dark, child: Text('x')),
      );
      final context = tester.element(find.text('x'));
      expect(SDGAColorScheme.of(context).isDark, isTrue);
      expect(Theme.of(context).brightness, Brightness.dark);
    });

    testWidgets('textScale sets the MediaQuery', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pump(tester, const SDGATestApp(textScale: 2, child: Text('x')));
      final context = tester.element(find.text('x'));
      expect(MediaQuery.textScalerOf(context).scale(10), 20);
      expect(MediaQuery.sizeOf(context), const Size(390, 844));
    });

    testWidgets('textDirection forces a direction and picks the locale', (
      tester,
    ) async {
      await _pump(
        tester,
        const SDGATestApp(textDirection: TextDirection.rtl, child: Text('x')),
      );
      final context = tester.element(find.text('x'));
      expect(Directionality.of(context), TextDirection.rtl);
      expect(Localizations.localeOf(context), const Locale('ar'));
    });

    testWidgets('applies the SDGA extension to the app theme', (tester) async {
      await _pump(
        tester,
        SDGATestApp(
          theme: ThemeData(primaryColor: const Color(0xFF123456)),
          child: const Text('x'),
        ),
      );
      final context = tester.element(find.text('x'));
      expect(Theme.of(context).primaryColor, const Color(0xFF123456));
      expect(SDGATheme.maybeOf(context), isNotNull);
    });

    testWidgets('scaffold: false pumps the widget as home', (tester) async {
      await _pump(
        tester,
        const SDGATestApp(
          scaffold: false,
          child: Scaffold(body: Text('screen')),
        ),
      );
      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('renders an SDGA widget with real glyphs', (tester) async {
      await _pump(
        tester,
        SDGATestApp(
          child: SDGAButton(onPressed: () {}, child: const Text('iiii')),
        ),
      );
      expect(tester.takeException(), isNull);
      final width = tester.getSize(find.text('iiii')).width;
      final fontSize = tester
          .widget<RichText>(
            find.descendant(
              of: find.text('iiii'),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style
          ?.fontSize;
      expect(width, lessThan(4 * (fontSize ?? 14)));
    }, skip: kIsWeb);
  });
}
