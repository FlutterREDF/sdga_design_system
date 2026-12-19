import 'package:example/example.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import 'app_tester.dart';

void main() {
  test('catalog ids are unique', () {
    final ids = catalog.map((e) => e.id).toList();
    expect(ids.toSet(), hasLength(ids.length));
  });

  group('home page search finds and opens', () {
    for (final arabic in [false, true]) {
      for (final entry in catalog) {
        testWidgets('${entry.id} (${arabic ? 'ar' : 'en'})', (tester) async {
          setViewport(tester, kViewports['phone']!);
          await pumpApp(tester, arabic: arabic);
          final l10n = l10nOf(tester);
          await tester.enterText(find.byType(SDGATextField), entry.title(l10n));
          await pumpFrames(tester, count: 2);
          final Finder card = find.ancestor(
            of: find.text(entry.title(l10n)),
            matching: find.byType(SDGACard),
          );
          await tester.scrollUntilVisible(
            card,
            200,
            scrollable: find
                .descendant(
                  of: find.byType(CatalogView),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          expect(card, findsOneWidget);
          await tester.ensureVisible(card);
          await tester.pump();
          await tester.tap(card);
          await pumpFrames(tester, count: 5);
          expectPageShown(tester, entry);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  testWidgets('catalog cards in a row are equally high', (tester) async {
    setViewport(tester, kViewports['desktop']!);
    await pumpApp(tester);
    final Map<double, Set<double>> heightsByRow = {};
    for (final Element card in find.byType(SDGACard).evaluate()) {
      final Rect rect = tester.getRect(find.byWidget(card.widget));
      heightsByRow.putIfAbsent(rect.top, () => {}).add(rect.height);
    }
    expect(heightsByRow.values.where((h) => h.length > 1), isEmpty);
    expect(heightsByRow.length, greaterThan(1));
  });

  testWidgets('search also matches English names in Arabic', (tester) async {
    setViewport(tester, kViewports['phone']!);
    await pumpApp(tester, arabic: true);
    await tester.enterText(find.byType(SDGATextField), 'slider');
    await pumpFrames(tester, count: 2);
    final l10n = l10nOf(tester);
    expect(find.text(catalogEntry('slider').title(l10n)), findsOneWidget);

    await tester.enterText(find.byType(SDGATextField), 'zzzz');
    await pumpFrames(tester, count: 2);
    expect(find.text(l10n.catalogNoResults('zzzz')), findsOneWidget);
  });

  testWidgets('only the new pages carry a New tag', (tester) async {
    setViewport(tester, kViewports['desktop']!);
    await pumpApp(tester);
    final l10n = l10nOf(tester);
    // Each card found through the search, so it's built and on screen.
    for (final entry in catalog) {
      await tester.enterText(find.byType(SDGATextField), entry.title(l10n));
      await pumpFrames(tester, count: 2);
      final Finder card = find.ancestor(
        of: find.descendant(
          of: find.byType(CatalogView),
          matching: find.text(entry.title(l10n)),
        ),
        matching: find.byType(SDGACard),
      );
      expect(
        find.descendant(of: card, matching: find.text(l10n.catalogNew)),
        entry.isNew ? findsOneWidget : findsNothing,
        reason: entry.id,
      );
    }
  });

  testWidgets('the date picker marks event days with its dayBuilder', (
    tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    setViewport(tester, kViewports['desktop']!);
    // At 2x text, where a dot stacked under the number would overflow.
    await pumpApp(tester, textScale: 2);
    await openFromNavigation(tester, catalogEntry('datePicker'));
    final l10n = l10nOf(tester);
    // The dot's label is merged into the day's own node.
    final Finder marked = find.bySemanticsLabel(
      RegExp(RegExp.escape(l10n.datePickerEventDay)),
    );
    expect(marked, findsNothing);

    await tester.tap(find.text(l10n.datePickerMarkEvents));
    await pumpFrames(tester, count: 2);
    // Days 5, 10, 15, 20 and 25 (and 30 in most months).
    expect(marked.evaluate().length, greaterThanOrEqualTo(5));
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('group filter shows only that group', (tester) async {
    setViewport(tester, kViewports['desktop']!);
    await pumpApp(tester);
    final l10n = l10nOf(tester);
    await tester.tap(
      find.widgetWithText(SDGAChip, CatalogGroup.loading.title(l10n)),
    );
    await pumpFrames(tester, count: 2);
    for (final entry in catalog) {
      expect(
        find.descendant(
          of: find.byType(CatalogView),
          matching: find.text(entry.title(l10n)),
        ),
        entry.group == CatalogGroup.loading ? findsOneWidget : findsNothing,
      );
    }
  });

  for (final viewport in kViewports.keys) {
    testWidgets('switching to Arabic flips the page to RTL ($viewport)', (
      tester,
    ) async {
      setViewport(tester, kViewports[viewport]!);
      await pumpApp(tester);
      final entry = catalogEntry('chips');
      await openFromNavigation(tester, entry);

      Finder chip() => find.byType(SDGAChip).first;
      BuildContext pageContext() => tester.element(chip());
      expect(Directionality.of(pageContext()), TextDirection.ltr);
      final Rect ltrChip = tester.getRect(chip());

      // The app bar's language button.
      await tester.tap(find.text(l10nOf(tester).settingsLanguageButton));
      await pumpFrames(tester);

      expect(Directionality.of(pageContext()), TextDirection.rtl);
      expectPageShown(tester, entry);
      expect(find.text('الشرائح'), findsWidgets);
      // The first chip moved from the left side to the right side.
      final Rect rtlChip = tester.getRect(chip());
      expect(rtlChip.center.dx, greaterThan(ltrChip.center.dx));

      if (viewport == 'desktop') {
        // The properties panel moved from the right to the left of the
        // preview.
        final double panel = tester
            .getCenter(find.text(l10nOf(tester).propertiesTitle))
            .dx;
        expect(panel, lessThan(rtlChip.center.dx));
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('theme and text size buttons apply app-wide', (tester) async {
    setViewport(tester, kViewports['desktop']!);
    await pumpApp(tester);
    final l10n = l10nOf(tester);

    await tester.tap(
      find.byWidgetPredicate(
        (w) =>
            w is SDGAAppBarAction && w.tooltip == l10n.settingsDarkModeTooltip,
      ),
    );
    await pumpFrames(tester);
    expect(Theme.of(homeContext(tester)).brightness, Brightness.dark);

    final Finder textSize = find.byWidgetPredicate(
      (w) =>
          w is SDGAAppBarAction &&
          w.tooltip == l10n.settingsTextSizeTooltip(100),
    );
    await tester.tap(textSize);
    await pumpFrames(tester);
    expect(MediaQuery.textScalerOf(homeContext(tester)).scale(10), 15);
    expect(tester.takeException(), isNull);
  });

  testWidgets('back goes from a page to the home page', (tester) async {
    setViewport(tester, kViewports['phone']!);
    await pumpApp(tester);
    await openFromNavigation(tester, catalogEntry('buttons'));
    final NavigatorState navigator = tester.state(find.byType(Navigator));
    await navigator.maybePop();
    await pumpFrames(tester);
    expect(find.byType(CatalogView), findsOneWidget);
  });

  for (final viewport in kViewports.keys) {
    for (final arabic in [false, true]) {
      testWidgets('the toast page shows and closes a toast '
          '($viewport, ${arabic ? 'ar' : 'en'})', (tester) async {
        setViewport(tester, kViewports[viewport]!);
        await pumpApp(tester, arabic: arabic);
        await openFromNavigation(tester, catalogEntry('notificationToast'));
        final l10n = l10nOf(tester);
        final Finder show = find.text(l10n.toastShow);
        await tester.ensureVisible(show);
        await pumpFrames(tester, count: 2);
        await tester.tap(show);
        await pumpFrames(tester);
        // The preview and the shown toast.
        expect(find.byType(SDGANotificationToast), findsNWidgets(2));

        // An action of the shown toast closes it.
        await tester.tap(find.text(l10n.alertActionLater).last);
        await pumpFrames(tester);
        expect(find.byType(SDGANotificationToast), findsOneWidget);

        // Shown again, it closes itself.
        await tester.tap(show);
        await pumpFrames(tester);
        expect(find.byType(SDGANotificationToast), findsNWidgets(2));
        await pumpFrames(tester, count: 110);
        expect(find.byType(SDGANotificationToast), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final viewport in kViewports.keys) {
    for (final arabic in [false, true]) {
      testWidgets('the banners page shows and closes a banner over the screen '
          '($viewport, ${arabic ? 'ar' : 'en'})', (tester) async {
        setViewport(tester, kViewports[viewport]!);
        await pumpApp(tester, arabic: arabic);
        await openFromNavigation(tester, catalogEntry('banners'));
        final l10n = l10nOf(tester);
        final Finder show = find.text(l10n.bannersShow);
        await tester.ensureVisible(show);
        await pumpFrames(tester, count: 2);
        await tester.tap(show);
        await pumpFrames(tester);
        // The preview and the shown banner.
        expect(find.byType(SDGABanner), findsNWidgets(2));

        // The button of the shown banner closes it.
        await tester.tap(find.text(l10n.bannersButton).last);
        await pumpFrames(tester);
        expect(find.byType(SDGABanner), findsOneWidget);

        // Shown again, it closes itself.
        await tester.tap(show);
        await pumpFrames(tester);
        expect(find.byType(SDGABanner), findsNWidgets(2));
        await pumpFrames(tester, count: 110);
        expect(find.byType(SDGABanner), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  group('the home page scrolls with', () {
    ScrollPosition homePosition(WidgetTester tester) => tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(CatalogView),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;

    testWidgets('the mouse wheel', (tester) async {
      setViewport(tester, kViewports['desktop']!);
      await pumpApp(tester);
      final Offset center = tester.getCenter(find.byType(CatalogView));
      final pointer = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(pointer.hover(center));
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, 300)));
      await pumpFrames(tester);
      expect(homePosition(tester).pixels, greaterThan(0));
    });

    // macOS trackpads and the Magic Mouse send pan-zoom gestures, which only
    // scroll when the scroll behaviour's drag devices include the trackpad.
    testWidgets('a trackpad', (tester) async {
      setViewport(tester, kViewports['desktop']!);
      await pumpApp(tester);
      final Offset center = tester.getCenter(find.byType(CatalogView));
      final pointer = TestPointer(2, PointerDeviceKind.trackpad);
      await tester.sendEventToBinding(pointer.panZoomStart(center));
      for (var i = 1; i <= 10; i++) {
        await tester.sendEventToBinding(
          pointer.panZoomUpdate(center, pan: Offset(0, -30.0 * i)),
        );
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.sendEventToBinding(pointer.panZoomEnd());
      await pumpFrames(tester);
      expect(homePosition(tester).pixels, greaterThan(0));
    });
  });
}
