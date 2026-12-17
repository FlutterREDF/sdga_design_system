import 'package:example/example.dart';
import 'package:example/main.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// The window sizes the app is tested at.
const Map<String, Size> kViewports = {
  'phone': Size(390, 844),
  // Wide enough for the permanent side navigation and properties panel.
  'desktop': Size(1280, 800),
};

/// Sets the test window to [size] at a device pixel ratio of 1.
void setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Pumps a few frames of fixed length.
///
/// Some pages animate forever (spinners, skeletons, carousel auto-play), so
/// the tests never call `pumpAndSettle`.
Future<void> pumpFrames(WidgetTester tester, {int count = 6}) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Pumps [MainApp] on its home page.
Future<void> pumpApp(
  WidgetTester tester, {
  bool dark = false,
  bool arabic = false,
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    MainApp(
      initialThemeMode: dark ? ThemeMode.dark : ThemeMode.light,
      initialLocale: Locale(arabic ? 'ar' : 'en'),
      initialTextScale: textScale,
    ),
  );
  await pumpFrames(tester, count: 2);
}

/// The context of the app's home page, below the localizations.
BuildContext homeContext(WidgetTester tester) =>
    tester.element(find.byType(HomePage));

AppLocalizations l10nOf(WidgetTester tester) =>
    AppLocalizations.of(homeContext(tester))!;

/// The app's navigation (side bar or drawer).
Finder get navigationFinder => find.byType(AppNavigation);

/// Opens [entry] like a user: through the drawer on narrow windows (opened
/// from the app bar's menu button), or the side navigation on wide ones.
///
/// Fails if the entry can't be found in the navigation.
Future<void> openFromNavigation(WidgetTester tester, CatalogEntry entry) async {
  final l10n = l10nOf(tester);
  if (navigationFinder.evaluate().isEmpty) {
    final String tooltip = MaterialLocalizations.of(
      homeContext(tester),
    ).openAppDrawerTooltip;
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is SDGAAppBarAction && w.tooltip == tooltip,
      ),
    );
    await pumpFrames(tester, count: 5);
  }
  expect(navigationFinder, findsOneWidget);

  final String title = entry.title(l10n);
  final Finder item = find.descendant(
    of: navigationFinder,
    // A plain text finder: widgetWithText is slow on a tree this big.
    matching: find.text(title),
  );
  await tester.scrollUntilVisible(
    item,
    500,
    scrollable: find
        .descendant(of: navigationFinder, matching: find.byType(Scrollable))
        .first,
  );
  expect(item, findsOneWidget, reason: '"$title" is not in the navigation');
  await tester.tap(item);
  // Long enough for the drawer to close.
  await pumpFrames(tester, count: 5);
  expectPageShown(tester, entry);
}

/// Checks that the app bar shows [entry]'s title and its page is built.
void expectPageShown(WidgetTester tester, CatalogEntry entry) {
  final l10n = l10nOf(tester);
  // The shell's own app bar: a screen pattern's page shows another one, with
  // its own title, in its preview.
  final Scaffold shell = tester.widget(
    find
        .descendant(of: find.byType(HomePage), matching: find.byType(Scaffold))
        .first,
  );
  final title = (shell.appBar! as SDGAAppBar).title! as Text;
  expect(title.data, entry.title(l10n));
  expect(find.byType(CatalogEntryScope), findsOneWidget);
}

/// On narrow windows, opens the page's properties sheet (if it has one),
/// then closes it with its close button.
Future<void> openAndCloseProperties(WidgetTester tester) async {
  // The button's icon (an ancestor finder over the whole tree is slow).
  final Finder button = find.byIcon(SDGAIconsStroke.slidersHorizontal);
  if (button.evaluate().isEmpty) return;
  await tester.tap(button);
  await pumpFrames(tester, count: 4);
  // The sheet's SDGAModal (a page may preview modals of its own).
  final Finder modal = find.ancestor(
    of: find.text(l10nOf(tester).propertiesTitle),
    matching: find.byType(SDGAModal),
  );
  expect(modal, findsOneWidget);
  Navigator.of(tester.element(modal)).pop();
  await pumpFrames(tester, count: 4);
  expect(modal, findsNothing);
}
