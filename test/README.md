# sdga_design_system tests

## Running

```sh
flutter test                      # whole suite (~30s)
flutter test test/hijri           # one folder
flutter test test/widgets/gallery_test.dart --name "forms"   # one gallery area
flutter analyze test
```

The layout mirrors `lib/src/`: `theme/`, `shared/`, `hijri/`, `utils/` and
`widgets/<area>/`. Two files are suite-wide:

- `widgets/gallery_test.dart` is a smoke test. It builds every public widget,
  through each constructor and variant, in light/dark x LTR/RTL at phone size
  and once at desktop size, and asserts that nothing throws. It also runs cheap
  interactions such as taps, toggles, dialogs, the modal, the date pickers and
  the menu. Add any new widget or variant here.
- `hijri/hijri_round_trip_test.dart` converts every day of the Umm al-Qura
  table both ways, Gregorian to Hijri and back, and Hijri to Gregorian and back.

## Helpers (`test/helpers/helpers.dart`)

```dart
import '../../helpers/helpers.dart';

await pumpSDGA(tester, const SDGATag(label: Text('x')),
    brightness: Brightness.dark,        // picks SDGATheme.dark() via applySDGATheme
    textDirection: TextDirection.rtl,   // also sets locale ar (en for ltr)
    surfaceSize: const Size(390, 844)); // logical size, reset after the test

for (final c in SDGATestConfig.all) { /* light/dark x ltr/rtl */ }
scaffoldContext(tester);  // context for showSDGADialog / showSDGAModal / showSDGADatePicker
colorsOf(tester);         // SDGAColorScheme in scope
allSemanticsNodes(tester); collectFlutterErrors(() async { ... });
```

`pumpSDGA` wraps the child in a `MaterialApp` with the Material, Cupertino and
Widgets localizations for `en` and `ar`, plus a `Scaffold`. Pass
`scaffold: false` to pump the child as `home` directly. `platform:` and
`mediaQuery:` are also available.

## Regression tests and the skip convention

Bugs fixed in the 1.2.0 review have regression tests that assert the
**correct** behaviour. Their names start with a stable issue ID, for example
`Forms H2: ...` (area + severity + number), which also appears in the commit
that fixed it (`git log --grep "Forms H2"`).

A known bug that is not fixed yet gets a test that is skipped with its ID as
the reason, so the expected behaviour is written down before the fix:

```dart
reviewTestWidgets('Dates L8: DateUtils.dateOnly keeps the Gregorian date',
    (tester) async { ... }, skip: 'REVIEW Dates L8');
reviewTest('Dates L8: ...', () { ... }, skip: 'REVIEW Dates L8');
```

`testWidgets` only accepts a `bool` skip, which is why `reviewTestWidgets` and
`reviewTest` exist. **When you fix the bug, delete the `skip:` argument** and
check that the test passes. Only known, open bugs may be skipped; everything
else must pass.

To run the skipped tests anyway (each is expected to fail until fixed):

```sh
flutter test --dart-define=SDGA_RUN_OPEN_REVIEW=true
```

Date tests also cover daylight-saving bugs, so CI runs them again with
`TZ=America/New_York`; do the same locally when touching Hijri or date code.

## Web-only tests

`test/widgets/menu/sdga_menu_web_test.dart` covers web menu placement and is skipped on the VM. Run it with:

```bash
flutter test --platform chrome test/widgets/menu/sdga_menu_web_test.dart
```
