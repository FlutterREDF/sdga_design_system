# SDGA foundations: theme, tokens and utilities

The reference for `package:sdga_design_system` foundations: theme setup, colour tokens, typography, spacing, shadows, shared enums and the dialog/modal helpers. Every name below is taken from the source (`lib/src/theme`, `lib/src/shared`, `lib/src/utils`, `lib/sdga_design_system.dart`).

## Contents
1. [Import](#1-import)
2. [Theme setup](#2-theme-setup) (extension, `applySDGATheme`, dark mode, font, RTL/Arabic)
3. [Reading colours: `SDGAColorScheme`](#3-reading-colours-sdgacolorscheme)
4. [Static palettes: `SDGAColors`](#4-static-palettes-sdgacolors)
5. [Typography: `SDGATextStyles`](#5-typography-sdgatextstyles)
6. [Spacing and radius: `SDGANumbers` / `SDGAConstants`](#6-spacing-and-radius-sdganumbers--sdgaconstants)
7. [Shadows: `SDGAShadows`](#7-shadows-sdgashadows)
8. [Shared enums](#8-shared-enums)
9. [Custom borders and `SDGAUtils`](#9-custom-borders-and-sdgautils)
10. [`showSDGADialog` / `showSDGAModal`](#10-showsdgadialog--showsdgamodal)
11. [Hidden and internal symbols](#11-hidden-and-internal-symbols)
12. [Do / don't](#12-do--dont)

---

## 1. Import

```dart
import 'package:sdga_design_system/sdga_design_system.dart';
```
This is the only supported import. Never import `package:sdga_design_system/src/...`, because that bypasses the `hide` list (see §11). Icons (`SDGAIconsStroke`, `SDGAIconsSolid`) are **not** re-exported. Add `sdga_icons: ^1.0.0` to the app pubspec and `import 'package:sdga_icons/sdga_icons.dart';` (the example app does this).

## 2. Theme setup

Every SDGA widget calls `SDGAColorScheme.of(context)`. That call **asserts (debug) or null-check crashes (release)** if the `SDGATheme` extension is missing from the ambient `Theme`. You must install it.

### 2.1 Install the extension
```dart
// Option A: explicit
MaterialApp(
  theme: ThemeData.light().copyWith(extensions: [SDGATheme.light()]),
  darkTheme: ThemeData.dark().copyWith(extensions: [SDGATheme.dark()]),
  themeMode: ThemeMode.system,
);

// Option B: extension method on ThemeData (extension `ThemeDataEx`)
MaterialApp(
  theme: ThemeData.light().applySDGATheme(),
  darkTheme: ThemeData.dark().applySDGATheme(),
);

// What the example app does (Material seed from the brand colour):
theme: ThemeData.from(
  colorScheme: ColorScheme.fromSeed(seedColor: SDGAColors.primary, brightness: Brightness.light),
).applySDGATheme(),
darkTheme: ThemeData.from(
  colorScheme: ColorScheme.fromSeed(seedColor: SDGAColors.primary, brightness: Brightness.dark),
).applySDGATheme(),
```
- `applySDGATheme()` keeps the existing extensions and appends `SDGATheme.light()` if `ThemeData.brightness == Brightness.light`, otherwise `SDGATheme.dark()`. So **brightness decides light/dark tokens**. A `ThemeData.light().applySDGATheme()` used as `darkTheme` gives light tokens.
- `copyWith(extensions: [...])` *replaces* the extension list. If you have other extensions, include them in the same list.
- The `SDGATheme` API is `const SDGATheme({required SDGAColorScheme colorScheme})`, `SDGATheme.light()`, `SDGATheme.dark()`, `SDGATheme.of(context)`, `SDGATheme.maybeOf(context)`, the field `colorScheme`, and `SDGATheme copyWith({SDGAColorScheme? colorScheme})` (returns `SDGATheme`; `lerp` also returns `SDGATheme`). There is no public way to tweak a single token: a custom scheme means `SDGAColorScheme(...)` with all 14 sub-schemes plus `isDark`, and the sub-schemes are `@protected` (§3).
- `SDGATheme`, `SDGAColorScheme` and all 14 sub-schemes have value equality (`==`/`hashCode`), so `SDGATheme.light() == SDGATheme.light()`. An inline `ThemeData.light().applySDGATheme()` in a rebuilt `build` no longer re-animates the theme, though building `ThemeData` once is still cheaper.
- Light/dark switching animates through `SDGATheme.lerp` → `SDGAColorScheme.lerp`. `isDark` flips at t = 0.5.

### 2.2 Font: IBM Plex Sans Arabic
The package bundles `IBMPlexSansArabic` (weights 100, 200, 300, 400, 500, 600, 700) in its own pubspec. **You don't need to declare it in the app pubspec.** Every `SDGATextStyles.*` style is an `SDGATextStyle`, which forces `fontFamily: 'IBMPlexSansArabic', package: 'sdga_design_system'`, so SDGA widgets render in it automatically.
`applySDGATheme()` does **not** change `ThemeData.fontFamily`. Plain `Text`, Material widgets and `AppBar` titles keep the default font unless you set it:
```dart
ThemeData(
  fontFamily: 'packages/sdga_design_system/IBMPlexSansArabic',
  brightness: Brightness.light,
).applySDGATheme();
```
For your own text, prefer `SDGATextStyles.x.copyWith(color: ...)`.

### 2.3 RTL / Arabic
- Widgets lay out with `EdgeInsetsDirectional`/`AlignmentDirectional` and read `Directionality`. Provide the locale the normal Flutter way: add `flutter_localizations`, `GlobalMaterialLocalizations.delegate`, `GlobalWidgetsLocalizations.delegate`, `GlobalCupertinoLocalizations.delegate`, `supportedLocales: [Locale('ar'), Locale('en')]`, and `locale:`. `MaterialApp` then sets RTL for `ar`.
- The date pickers and accordion use `MaterialLocalizations.of(context)`, so a `MaterialApp` (or a `Localizations` with Material delegates) is required above them.
- For Hijri dates, see the date-pickers reference (`HijriDateTime`, `HijriCalendarDelegate`, `DateTime.toHijri()`).

### 2.4 Scaffold background
The theme doesn't set `scaffoldBackgroundColor`. Use `SDGAScaffold`, which defaults to `colors.backgrounds.white`, or set `Scaffold(backgroundColor: SDGAColorScheme.of(context).backgrounds.body)`.

## 3. Reading colours: `SDGAColorScheme`

```dart
final colors = SDGAColorScheme.of(context);      // same as SDGATheme.of(context).colorScheme
final maybe  = SDGAColorScheme.maybeOf(context); // null if the extension is missing
Container(color: colors.backgrounds.card,
  child: Text('Hi', style: SDGATextStyles.textMediumRegular.copyWith(color: colors.texts.defaultColor)));
if (colors.isDark) { /* dark-only tweaks */ }
```
The token *names* are the same in light and dark; the values switch. **Groups** (fields on `SDGAColorScheme`): `alphas`, `backgrounds`, `borders`, `buttons`, `controls`, `forms`, `globals`, `icons`, `links`, `steppers`, `tables`, `tags`, `texts`, `tooltips`, plus `bool isDark`.
The group classes (`AlphaColorScheme`, `BackgroundColorScheme`, `BorderColorScheme`, `ButtonColorScheme`, `ControlsColorScheme`, `FormColorScheme`, `GlobalColorScheme`, `IconColorScheme`, `LinkColorScheme`, `StepperColorScheme`, `TableColorScheme`, `TagColorScheme`, `TextColorScheme`, `TooltipColorScheme`) each have `.light()`, `.dark()`, a const all-required constructor and `lerp`. They are marked `@protected`: read them through `SDGAColorScheme`, don't construct them.

Light → dark values are shown as palette shades (see §4). The tokens marked ★ are the ones the package widgets use most.

**`texts`** (18): `defaultColor`★ (black → white), `display`★ (neutral800 → neutral50), `primaryParagraph` (neutral700 → neutral100), `secondaryParagraph`★ (neutral500 → neutral200), `onColorPrimary`★ (white, both), `onColorSecondary`, `onColorTertiary`, `primary` (primary600 → primary400), `primaryLight`, `primarySaFlag`, `secondary`, `secondaryLight`, `tertiary`, `tertiaryLight`, `error`, `info`, `success`, `warning` (shade700 → shade400).

**`backgrounds`** (41): `white`★ (white → neutral950), `body` (neutral50 → neutral900), `card` (white → neutral800), `menu` (white → neutral800), `black` (black → white), `navHeader` (primary800), `notificationWhite`, `surfaceOnColor` (white, both), `primary`★, `primary25/50/200/400`, `secondary`, `secondary25/50`, `tertiary`, `tertiary25/50`, `saFlag`, `saFlag25/50`, `neutral25/50/100/200/300/400/800`, `error`, `info`, `success`, `warning` (each with `25`/`50` variants, e.g. `error25`, `success50`).

**`borders`** (25): `neutralPrimary`★ (neutral300 → neutral500), `neutralSecondary`, `neutralTertiary`, `black`★ (black → white; used for focus rings), `white`, `white40`, `disabled`, `backgroundNeutral`, `backgroundWhite`, `onColorTransparent30`, `transparent10`, `primary`, `primaryLight`, `secondary`, `secondaryLight`, `tertiary`, `tertiaryLight`, `error`, `errorLight`, `info`, `infoLight`, `success`, `successLight`, `warning`, `warningLight`.

**`icons`** (27): `defaultColor`★, `default400`, `default500`, `onColor`, `neutral`, `neutralLight`, `primary`, `primary400`, `primaryLight`, `secondary`, `secondaryLight`, `tertiary`, `tertiaryLight`, `error`, `errorLight`, `info`, `infoLight`, `success`, `successLight`, `warning`, `warningLight`, `backgroundBrandLight`, `backgroundErrorLight`, `backgroundInfoLight`, `backgroundSuccessLight`, `backgroundWarningLight`, `unselectedTabIcon`.

**`globals`** (9, disabled states): `textDefaultDisabled`★ (neutral400), `textDefaultOnColorDisabled`, `iconDefaultDisabled`, `iconDefaultOnColorDisabled`, `borderDisabled`, `backgroundDisabled`, `backgroundDisabledPrimary`, `backgroundInverseDisabled`, `controlDisabled`.

**`buttons`** (45): the pattern is `background{Black|DangerPrimary|DangerSecondary|Neutral|OnColor|Primary|Transparent}{Default|Focused|Hovered|Pressed|Selected}`, plus `backgroundDisabledOnColor`, `buttonIconTransparentHoveredOnColor`, `iconTransparentPressedOnColor`, `iconTransparentSelectedOnColor`, `labelDangerPrimary{Default|Hovered|Pressed}OnColor`, `labelTransparent{Hovered|Pressed|Selected}OnColor`.

**`controls`** (18; checkbox/radio/switch): `border`, `boarderDisabled` (sic), `disabled`, `iconDisabled`, `iconHovered`, `iconPressed`, `pressed`, `rippleEffect`, `primary`, `primaryChecked`, `primaryFocused`, `primaryHovered`, `primaryPressed`, `primaryReadonly`, `neutralChecked`, `neutralFocused`, `neutralHovered`, `neutralPressed`.

**`forms`** (34): `fieldBackground{Default|Darker|Lighter|Pressed}`, `fieldBorder{Default|Error|Hovered|Pressed}`, `fieldText{Filled|Focused|Helper|Hovered|Label|Placeholder|Pressed|Readonly}`, `optionBackgroundHover`, `optionBackgroundPressed`, `textFormTitle`, `textFormParagraph`, `textareaScrollbarBar`, `datecellBackground{100|200|300|600|Default|Disabled|Focused|Hovered|Pressed}`, `datecellTodayBackground{Default|Focused|Hovered|Pressed}`.

**`links`** (49): `{primary|secondary|tertiary|neutral|danger|onColor}` plus `{''|Focused|Hovered|Pressed|Visited}` (e.g. `primaryHovered`, `neutralVisited`), `onColorDisabled`, `disabled`, `linkOnColorFocused`, and `icon{Primary|Neutral|Danger}{Focused|Hovered|Pressed|Visited}`, `iconOnColor{Disabled|Hovered|Pressed|Visited}`.

**`tags`** (33): `background{Neutral|Error|Info|Success|Warning}` and `…Light`, `backgroundOnColor`, `border{Neutral|Error|Info|Success|Warning}` and `…Light`, `borderOnColor`, `text{Neutral|Error|Info|Success|Warning}`, `icon{Neutral|Error|Info|Success|Warning}`, `dot`.

**`steppers`** (15): `buttonBackground`, `buttonCompleted`, `buttonCompletedHovered`, `buttonCurrent`, `buttonCurrentHovered`, `buttonUpcomming`, `buttonUpcommingHovered` (sic), `lineCompleted`, `lineCompletedHovered`, `lineCurrent`, `lineUpcomming`, `lineUpcommingHovered`, `textPrimary`, `textSecondary`, `textTertiary`.

**`tables`** (13; no package widget uses them): `backgroundHeader`, `backgroundRow`, `backgroundRowAlt`, `backgroundRowHovered`, `backgroundRowSelect`, `backgroundRowSelectedHovered`, `backgroundHoverSelected`, `backgroundDisabled`, `boarderRowSelectedHovered` (sic), `cellBorder`, `cellBorderInverse`, `textBody`, `textHead`.

**`tooltips`** (6): `backgroundDark`, `backgroundLight`, `textHeadingDark`, `textHeadingLight`, `textParagraphDark`, `textParagraphLight`.

**`alphas`** (32): `black0`, `black10`…`black100` and `white0`…`white100` (in steps of 10), `alphaError10/20`, `alphaInfo10/20`, `alphaPrimary10/20`, `alphaSuccess10/20`, `alphaWarning10/20`. In dark, `black*` and `white*` swap (for example `alphas.black30` in dark is 30% white).

Common choices: page background `backgrounds.body`; surfaces `backgrounds.card` or `backgrounds.white`; body text `texts.defaultColor`, `texts.display` or `texts.primaryParagraph`; secondary text `texts.secondaryParagraph`; dividers `borders.neutralSecondary` or `borders.neutralPrimary`; brand `backgrounds.primary` or `texts.primary`; disabled text `globals.textDefaultDisabled`; status `texts.error`, `icons.success`, `backgrounds.warning50`.

## 4. Static palettes: `SDGAColors`

Use these only for brand constants that must not change with the theme. Otherwise use `SDGAColorScheme`.
- `SDGAColors.black` (`0xFF161616`), `SDGAColors.white` (`0xFFFFFFFF`).
- Swatches of type `SDGAColor extends ColorSwatch<int>`: `primary` (green, base `0xFF1B8354` = shade600), `secondaryGold` (base `0xFFDBA102` = 600), `tertiaryLavender` (base `0xFF80519F` = **500**), `neutral` (base `0xFF4D5761` = 600), `red` (error, `0xFFD92C20` = 600), `blue` (info, `0xFF156FEE` = 600), `green` (success, `0xFF069454` = 600), `yellow` (warning, `0xFFDC6803` = 600).
- Shades are `25, 50, 100, 200, …, 900, 950`. Read them with getters `shade25`, `shade50`, `shade100` … `shade950`, or `SDGAColors.primary[700]!`. The swatch itself is usable as a `Color` (its base).
- Alpha helpers: `SDGAColors.blackAlpha`, `whiteAlpha`, `primaryAlpha` expose `alpha0, alpha10, alpha20, …, alpha100`. `SDGAColors.redAlpha`, `blueAlpha`, `greenAlpha`, `yellowAlpha` expose only `alpha10` and `alpha20`. Example: `SDGAColors.blackAlpha.alpha30`. The classes `AlphaColor`/`BasicAlphaColor` are hidden, so you can't write them as a type. Use `Color`.

## 5. Typography: `SDGATextStyles`

All entries are `static const TextStyle`, each an `SDGATextStyle` with the bundled font. The name pattern is **`{group}{Size}{Weight}`**:
- Weights: `Regular` (w400), `Medium` (w500), `SemiBold` (w600), `Bold` (w700). Every size has all 4.
- `display` sizes: `ExtraExtraLarge` 72/90, `ExtraLarge` 60/72, `Large` 48/60, `Medium` 36/44 (these four have `letterSpacing: -0.02 * fontSize`, i.e. -2%: -1.44 px at 72), `Small` 30/38, `ExtraSmall` 24/32.
- `text` sizes: `ExtraLarge` 20/30, `Large` 18/28, `Medium` 16/24, `Small` 14/20, `ExtraSmall` 12/18, `ExtraExtraSmall` 10/14.
  (Numbers are fontSize/lineHeight px; `height` = lineHeight/fontSize.)

Examples: `SDGATextStyles.displayMediumBold`, `SDGATextStyles.displayExtraSmallSemiBold`, `SDGATextStyles.textMediumMedium`, `SDGATextStyles.textSmallRegular`, `SDGATextStyles.textExtraExtraSmallBold`. There are no italic styles. Styles carry **no colour**, so always add one: `SDGATextStyles.textSmallRegular.copyWith(color: colors.texts.secondaryParagraph)`. Custom style with the same font: `const SDGATextStyle(fontSize: 15, fontWeight: FontWeight.w500)`.

## 6. Spacing and radius: `SDGANumbers` / `SDGAConstants`

`SDGANumbers` (semantic, preferred), all `static const double`:

| Spacing | px | Spacing | px | Radius | px |
|---|---|---|---|---|---|
| `spacingNone` | 0 | `spacing3XL` | 24 | `radiusNone` | 0 |
| `spacingXXS` | 2 | `spacing4XL` | 32 | `radiusExtraSmall` | 2 |
| `spacingXS` | 4 | `spacing5XL` | 40 | `radiusSmall` | 4 |
| `spacingSM` | 6 | `spacing6XL` | 48 | `radiusMedium` | 8 |
| `spacingMD` | 8 | `spacing7XL` | 64 | `radiusLarge` | 16 |
| `spacingLG` | 12 | `spacing8XL` | 80 | `radiusExtraLarge` | 24 |
| `spacingXL` | 16 | `spacing9XL` | 96 | `radiusFull` | 9999 |
| `spacing2XL` | 20 | `spacing10XL` | 128 | `cardRadius` | 16 |
| | | `spacing11XL` | 160 | | |

`SDGANumbersNotifications`: `gap` 8, `verticalPadding` 12, `horizontalPadding` 16, `toastVerticalPadding` 12, `toastHorizontalPadding` 16, `alertVerticalPadding` 8, `alertHorizontalPadding` 16.

`SDGAConstants` (raw scale): `radius0/2/4/8/16/24/9999`; `spacing0`=0, `spacingHalf`=2, `spacing1`=4, `spacingOneHalf`=6, and `spacingN` = N×4 for N in 2,3,4,5,6,8,10,12,16,20,24,32,40,48,56,64,80,96,120,140,160,180,192,256,320,360,400,480 (for example `spacing4`=16, `spacing480`=1920). Note: `SDGAConstants.spacing4` (16) ≠ `SDGANumbers.spacing4XL` (32).

```dart
Padding(padding: const EdgeInsetsDirectional.symmetric(horizontal: SDGANumbers.spacingXL, vertical: SDGANumbers.spacingMD), child: child);
BorderRadius.circular(SDGANumbers.radiusMedium);
```

## 7. Shadows: `SDGAShadows`

`static const List<BoxShadow>`, colour base `#101828` (not theme-aware): `shadowXS`, `shadowSmall`, `shadowMedium`, `shadowLarge`, `shadowXL`, `shadow2XL`, `shadow3XL`, `shadowDrawer`. Usage: `BoxDecoration(boxShadow: SDGAShadows.shadowMedium)`. Cards, menus, dropdowns, tooltips, dialogs and the modal use them internally.

## 8. Shared enums

From `lib/src/shared/enums.dart`:
- `SDGAWidgetSize { small, medium, large }`: the `size:` parameter of buttons, inputs, alerts, tabs, pagination, accordion, cards and others. `SDGAButton` defaults to `large`.
- `SDGAWidgetStyle { neutral, brand, onColor }`: used by `SDGALink`, `SDGASpinner`, `SDGABanner`, `SDGAFileInput`. Use `onColor` on brand or dark surfaces.
- `SDGAWidgetColor { neutral, info, success, warning, error }`, with helpers `getIconColor(colors)`, `getColor(colors)` (`backgrounds.*`), `getTextColor(colors)`, `getLightColor(colors)` (`backgrounds.*50`), `getBorderColor(colors)`. Used by `SDGACard`, `SDGAFeaturedIcon`, `SDGAFeedbackIcon` and `SDGAFileInput`.
- `SDGAAlertType { neutral, success, info, warning, error }`, each with a `.color` (`SDGAWidgetColor`). Used by `SDGAInlineAlert`, `SDGANotificationToast`, `SDGABanner` and toggleable alert messages.

Component-specific enums (`SDGAButtonStyle`, `SDGATagColor`, `SDGATagStatus`, …) live with their widgets.

## 9. Custom borders and `SDGAUtils`

Public but low-level:
- `SDGAUtils.resolveWidgetState<T>(Set<WidgetState> states, {required T fallback, T? pressed, disabled, hovered, focused, error, scrolledUnder, dragged, selected})`. The first non-null match wins, in that order (`pressed` > `disabled` > `hovered` > `focused` > `error` > `scrolledUnder` > `dragged` > `selected`).
- Borders (`BoxBorder` subclasses, base `SDGACustomBorder` with `static lerp`):
  - `SDGAIndicatorBorder({required BorderDirectional border, double padding})`
  - `SDGADoubleBorder({required BoxBorder firstBorder, required BoxBorder secondBorder})`
  - `SDGADashedBorder({required BorderSide border, List<double> circularInterval = const [10.0, 5.0]})`. Negative lengths count as zero; an empty or all-zero list paints a solid line. `==` compares `circularInterval` by value.
  - `SDGAPickerSelectionBorder` (a `ShapeBorder` for the cupertino picker).

## 10. `showSDGADialog` / `showSDGAModal`

```dart
Future<T?> showSDGADialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool useRootNavigator = true,
  bool barrierDismissible = true,
  bool useSafeArea = true,
  String? barrierLabel,
  RouteSettings? routeSettings,
  Offset? anchorPoint,
  bool? requestFocus,   // null = route default (takes focus); false keeps focus on the page
});
```
This wraps `showDialog` with `barrierColor: SDGAColors.blackAlpha.alpha30`. Return an `SDGAAlertDialog`, `SDGAContentDialog`, `SDGADialog` or `SDGASimpleDialog`.
```dart
final ok = await showSDGADialog<bool>(
  context: context,
  builder: (context) => SDGAAlertDialog(
    title: const Text('Delete file?'),          // Widget, not String
    content: const Text('This cannot be undone.'),
    actions: [
      SDGAButton(style: SDGAButtonStyle.secondaryOutline,
          onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
      SDGAButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
    ],
  ),
);
```

```dart
Future<T?> showSDGAModal<T>({
  required BuildContext context,
  required ScrollableWidgetBuilder builder,   // (BuildContext context, ScrollController controller)
  bool useRootNavigator = false,
  bool isDismissible = true,
  bool shouldCloseOnMinExtent = true,
  bool snap = true,
  double? minExtent,                          // 0..1 fraction of available height
});
```
This wraps `showModalBottomSheet` (`isScrollControlled: true`, `useSafeArea: true`, `enableDrag: false`, transparent background, `barrierColor: blackAlpha.alpha30`) around `SDGADraggableScrollable`. That widget sizes the sheet to its content (re-measured when the content or screen size changes), lifts itself above the on-screen keyboard, stops `kToolbarHeight` below the status bar, paints the rounded `backgrounds.menu` surface with `shadow3XL`, and handles drag and snap through the `SDGAModal` header. **Attach the provided controller to a scrollable that wraps the `SDGAModal`**:
```dart
showSDGAModal<void>(
  context: context,
  builder: (context, scrollController) => SingleChildScrollView(
    controller: scrollController,
    physics: const ClampingScrollPhysics(),
    child: SDGAModal(
      title: const Text('Filters'),
      actions: [SDGAButton(onPressed: () => Navigator.pop(context), child: const Text('Apply'))],
      child: const Text('Modal content'),
    ),
  ),
);
```
`SDGAModal({required Widget child, required Widget title, List<Widget>? actions, Widget? headerLeadingAction, Widget? headerTrailingAction, Axis actionsDirection = Axis.vertical, bool showCloseButton = true, bool padChildHorizontally = true})`. Its column is `MainAxisSize.min`, so don't put an unbounded `ListView` directly in `child`. Fixed-height content (for example a 216 px `SDGACupertinoDatePicker`) can be returned from the builder directly.

## 11. Hidden and internal symbols

`lib/sdga_design_system.dart` is `export 'src/src.dart' hide …`. These are **not part of the public API**, so never reference them (and never reach them through `package:sdga_design_system/src/...`):
`SaltedKey`, `BasicAlphaColor`, `AlphaColor`, `SDGAToggleablePainter`, `SDGAToggleableStateMixin`, `SDGAInputAffixWrapper`, `SDGAInputDecoratorWrapper`, `RenderDropdownItem`, `SDGADatePickerStyles`.
Also treat these as internal: the `@protected` sub-scheme classes (`AlphaColorScheme` … `TooltipColorScheme`; read them through `SDGAColorScheme`, don't construct them) and every `_`-prefixed type.
Barrels: `src.dart` → `hijri/`, `shared/` (constants, custom_borders, enums, numbers, utils), `theme/` (color_scheme, colors, shadows, text_styles, theme), `utils/` (dialog_utils, modal_utils), `widgets/` (one barrel per folder; files such as `sdga_modal_draggable.dart` and `sdga_date_range_picker.dart` are `part`s and are exported through their library).

## 12. Do / don't

**Do**
- Install `SDGATheme` (via `applySDGATheme()` or `extensions:`) on both `theme` and `darkTheme`, with the correct `brightness`.
- Read colours with `SDGAColorScheme.of(context)` inside `build`, so they follow light/dark.
- Use `SDGATextStyles.*.copyWith(color: …)` for text, `SDGANumbers.*` for padding, gaps and radii, and `SDGAShadows.*` for elevation.
- Use `EdgeInsetsDirectional` / `AlignmentDirectional` so layouts mirror in Arabic.
- Use `showSDGADialog` / `showSDGAModal` rather than raw `showDialog` / `showModalBottomSheet`.
- Build `ThemeData` once (not on every rebuild).

**Don't**
- Hard-code colours (`Color(0xFF1B8354)`, `Colors.white`, `Colors.grey`). Use tokens. `SDGAColors.*` is static and ignores dark mode, so use it only for fixed brand art.
- Hard-code spacing numbers or font families (`'IBM Plex Sans Arabic'` is wrong; the family is `IBMPlexSansArabic` from package `sdga_design_system`).
- Construct the `@protected` sub-schemes, or import `src/` paths or hidden symbols.
- Use Material `ElevatedButton`/`TextField`/`Checkbox` where an `SDGA*` widget exists.
- Pass `String` where SDGA widgets expect `Widget` (`title:`, `content:`, `child:`).
