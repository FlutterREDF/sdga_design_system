import 'dart:io';

import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import 'app_tester.dart';

/// Loads the package's IBM Plex Sans Arabic under the name Flutter gives it
/// in an app, so text is laid out at its real size (the test font's square
/// glyphs are much wider).
Future<void> _loadPlex() async {
  final loader = FontLoader('packages/sdga_design_system/IBMPlexSansArabic');
  for (final String weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final Uint8List bytes = File(
      '../fonts/IBMPlexSansArabic-$weight.ttf',
    ).readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

/// Short screens fit a 390×844 phone (less its safe areas) at text scale 1
/// in the real font, so their actions show without scrolling.
void main() {
  setUpAll(_loadPlex);

  for (final arabic in [false, true]) {
    testWidgets('result: the actions show without scrolling on a phone '
        '(${arabic ? 'ar' : 'en'})', (tester) async {
      final Size phone = kViewports['phone']!;
      setViewport(tester, phone);
      // An iPhone's status bar and home indicator.
      tester.view.padding = const FakeViewPadding(top: 47, bottom: 34);
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(arabic ? 'ar' : 'en'),
          localizationsDelegates: const [
            SDGALocalizations.delegate,
            ...AppLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData.light().applySDGATheme(),
          home: const ResultScreen(),
        ),
      );
      await pumpFrames(tester, count: 2);
      final l10n = AppLocalizations.of(
        tester.element(find.byType(ResultScreen)),
      )!;
      // The screen less its safe areas.
      final Rect screen = const EdgeInsets.only(
        top: 47,
        bottom: 34,
      ).deflateRect(Offset.zero & phone);
      for (final label in [l10n.patternBackToHome, l10n.patternViewRequest]) {
        final Finder text = find.text(label);
        expect(text, findsOneWidget, reason: '"$label" is not built');
        final Rect action = tester.getRect(
          find.ancestor(of: text, matching: find.byType(SDGAButton)),
        );
        expect(
          screen.top <= action.top && action.bottom <= screen.bottom,
          isTrue,
          reason: '"$label" is at $action, outside $screen',
        );
      }
    });
  }
}
