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

## Skip convention: open REVIEW.md bugs

Every testable finding in `REVIEW.md` has a regression test that asserts the
**correct** behaviour. Its name starts with the finding's ID, for example
`Forms H2: ...`. While the bug is open, the test is skipped with the ID as the
reason:

```dart
reviewTestWidgets('Forms H2: controlled dropdown clears when value becomes null',
    (tester) async { ... }, skip: 'REVIEW Forms H2');
reviewTest('Dates M5: ...', () { ... }, skip: 'REVIEW Dates M5');
```

`testWidgets` only accepts a `bool` skip, which is why `reviewTestWidgets` and
`reviewTest` exist.

**When you fix REVIEW X, delete the `skip:` argument on its tests.** Find them
with `grep -rn "REVIEW Forms H2" test`, then check that they pass. Only open
REVIEW bugs may be skipped. Everything else must pass.

Every skipped test fails today. To see that, run them all:

```sh
flutter test --dart-define=SDGA_RUN_OPEN_REVIEW=true
```

`Dates H1` and `Dates L4` are DST bugs and only fail in a timezone with
daylight saving, so run them with `TZ=America/New_York flutter test ...`.
`Navigation M7` was found by the gallery test and has since been added to
REVIEW.md.

## Web-only tests

`test/widgets/menu/sdga_menu_web_test.dart` covers web menu placement and is skipped on the VM. Run it with:

```bash
flutter test --platform chrome test/widgets/menu/sdga_menu_web_test.dart
```
