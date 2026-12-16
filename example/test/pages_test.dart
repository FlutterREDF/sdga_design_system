import 'package:example/example.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_tester.dart';

/// Opens every page of [catalog] the way a user does (drawer or side
/// navigation, then the page's item), opens its properties sheet on phones,
/// and checks nothing throws: on a phone and a desktop window, in light and
/// dark, in English and Arabic, and at 2x text size.
///
/// The pages come from [catalog], so a new page is covered without touching
/// this file, and a page missing from the navigation fails.
void main() {
  final variants = <({String viewport, bool dark, bool arabic, double scale})>[
    for (final viewport in kViewports.keys)
      for (final dark in [false, true])
        for (final arabic in [false, true])
          (viewport: viewport, dark: dark, arabic: arabic, scale: 1.0),
    // Large text, light theme only: the theme doesn't change the layout.
    for (final viewport in kViewports.keys)
      for (final arabic in [false, true])
        (viewport: viewport, dark: false, arabic: arabic, scale: 2.0),
  ];

  for (final v in variants) {
    final String name =
        '${v.viewport}, ${v.dark ? 'dark' : 'light'}, '
        '${v.arabic ? 'ar' : 'en'}${v.scale == 1 ? '' : ', ${v.scale}x text'}';
    group(name, () {
      testWidgets('home', (tester) async {
        setViewport(tester, kViewports[v.viewport]!);
        await pumpApp(
          tester,
          dark: v.dark,
          arabic: v.arabic,
          textScale: v.scale,
        );
        await pumpFrames(tester);
        expect(find.byType(CatalogView), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      for (final entry in catalog) {
        testWidgets(entry.id, (tester) async {
          setViewport(tester, kViewports[v.viewport]!);
          await pumpApp(
            tester,
            dark: v.dark,
            arabic: v.arabic,
            textScale: v.scale,
          );
          await openFromNavigation(tester, entry);
          // Let entrance animations, timers and post-frame work run.
          await pumpFrames(tester);
          await openAndCloseProperties(tester);
          expect(tester.takeException(), isNull);
        });
      }
    });
  }
}
