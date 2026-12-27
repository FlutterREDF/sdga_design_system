# SDGA foundations: theme, tokens and utilities

The reference for `package:sdga_design_system` foundations: theme setup, color tokens, typography, spacing, shadows, shared enums and the dialog/modal helpers. Every name below is taken from the source (`lib/src/theme`, `lib/src/shared`, `lib/src/utils`, `lib/sdga_design_system.dart`).

## Contents
1. [Import](#1-import)
2. [Theme setup](#2-theme-setup) (extension, `applySDGATheme`, dark mode, font, RTL/Arabic, Flutter web)
3. [Reading colors: `SDGAColorScheme`](#3-reading-colors-sdgacolorscheme)
4. [Static palettes: `SDGAColors`](#4-static-palettes-sdgacolors)
5. [Typography: `SDGATextStyles`](#5-typography-sdgatextstyles)
6. [Spacing and radius: `SDGANumbers` / `SDGAConstants`](#6-spacing-and-radius-sdganumbers--sdgaconstants)
7. [Shadows: `SDGAShadows`](#7-shadows-sdgashadows)
8. [Shared enums](#8-shared-enums)
9. [Custom borders and `SDGAUtils`](#9-custom-borders-and-sdgautils)
10. [`showSDGADialog` / `showSDGAModal`](#10-showsdgadialog--showsdgamodal)
11. [Hidden and internal symbols](#11-hidden-and-internal-symbols)
12. [Do / don't](#12-do--dont)
13. [Testing and share images](#13-testing-and-share-images) (`package:sdga_design_system/testing.dart`, off-screen capture)

---

## 1. Import

```dart
import 'package:sdga_design_system/sdga_design_system.dart';
```
This is the only supported import in app code (tests may also import `package:sdga_design_system/testing.dart`, see §13). Never import `package:sdga_design_system/src/...`, because that bypasses the `hide` list (see §11). Icons (`SDGAIconsStroke`, `SDGAIconsSolid`) are **not** re-exported. Add `sdga_icons: ^1.2.0` to the app pubspec and `import 'package:sdga_icons/sdga_icons.dart';`.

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

// Option C: Material colors seeded from the brand color, plus the SDGA tokens:
theme: ThemeData.from(
  colorScheme: ColorScheme.fromSeed(seedColor: SDGAColors.primary, brightness: Brightness.light),
).applySDGATheme(),
darkTheme: ThemeData.from(
  colorScheme: ColorScheme.fromSeed(seedColor: SDGAColors.primary, brightness: Brightness.dark),
).applySDGATheme(),
```
- `applySDGATheme()` keeps the existing extensions and appends `SDGATheme.light()` if `ThemeData.brightness == Brightness.light`, otherwise `SDGATheme.dark()`. So **brightness decides light/dark tokens**. A `ThemeData.light().applySDGATheme()` used as `darkTheme` gives light tokens.
- `copyWith(extensions: [...])` *replaces* the extension list. If you have other extensions, include them in the same list.
- The `SDGATheme` API is `const SDGATheme({required SDGAColorScheme colorScheme})`, `SDGATheme.light()`, `SDGATheme.dark()`, `SDGATheme.of(context)`, `SDGATheme.maybeOf(context)`, the field `colorScheme`, and `SDGATheme copyWith({SDGAColorScheme? colorScheme})` (returns `SDGATheme`; `lerp` also returns `SDGATheme`). To change single tokens (since 2.0.3), use `copyWith` on the scheme and on its groups, and pass the result to `applySDGATheme(colorScheme:)`: `theme.applySDGATheme(colorScheme: colors.copyWith(tags: colors.tags.copyWith(backgroundNeutralLight: SDGAColors.neutral.shade300)))`, with `colors` an `SDGAColorScheme.light()` or `.dark()` that matches the theme's brightness. Don't subclass a group or copy all 17 by hand. The sub-schemes are `@protected` (§3).
- `SDGATheme`, `SDGAColorScheme` and all 17 sub-schemes have value equality (`==`/`hashCode`), so `SDGATheme.light() == SDGATheme.light()`. An inline `ThemeData.light().applySDGATheme()` in a rebuilt `build` doesn't re-animate the theme, though building `ThemeData` once is still cheaper.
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
- Widgets lay out with `EdgeInsetsDirectional`/`AlignmentDirectional` and read `Directionality`. Provide the locale the normal Flutter way: add `...GlobalMaterialLocalizations.delegates` (from `material_ui`: Material, Cupertino and widgets), `supportedLocales: [Locale('ar'), Locale('en')]`, and `locale:`. `MaterialApp` then sets RTL for `ar`.
- The date pickers and accordion use `MaterialLocalizations.of(context)`, so a `MaterialApp` (or a `Localizations` with Material delegates) is required above them.
- **Package texts: `SDGALocalizations`.** The widgets' own default texts (number input "Increase"/"Decrease", radial stepper "2 of 4" and "Step 2 of 4", carousel slide/page/arrow labels, filter button, Apply/Clear and "Show 3 more", file input "Browse Files" and "Upload again", the anchored filter panel's "Filters", the date range picker's screen-reader label "start to end" via `dateRangeSemanticLabel(start, end)`) come from `SDGALocalizations`, in English and Arabic.
  - **No setup needed**: without the delegate, `SDGALocalizations.of(context)` picks Arabic when the locale's language is `ar` and English otherwise, and never fails. Adding `SDGALocalizations.delegate` to `localizationsDelegates` is optional; it accepts every locale (Arabic for `ar`, English for the rest).
  - **To change texts or add a language**, extend `SDGALocalizationsEn`, `SDGALocalizationsAr` or `SDGALocalizations`, and list your own `LocalizationsDelegate<SDGALocalizations>` **before** `SDGALocalizations.delegate`:
    ```dart
    class AppSDGATexts extends SDGALocalizationsAr {
      const AppSDGATexts();
      @override
      String get filterApplyButtonLabel => 'عرض النتائج';
    }
    // delegate: isSupported => locale.languageCode == 'ar',
    //           load => SynchronousFuture<SDGALocalizations>(const AppSDGATexts())
    ```
  - A widget's own parameter (`increaseButtonLabel`, `browseText`, `applyLabel`, ...) still wins. Texts with numbers use Western digits.
  - Texts Flutter already has (delete, cancel, previous/next page tooltips) come from `MaterialLocalizations` instead, so keep material_ui's `GlobalMaterialLocalizations.delegates` for Arabic.
- For Hijri dates, see the date-pickers reference (`HijriDateTime`, `HijriCalendarDelegate`, `DateTime.toHijri()`).

### 2.4 Scaffold background
The theme doesn't set `scaffoldBackgroundColor`. Use `SDGAScaffold`, which defaults to `colors.backgrounds.white`, or set `Scaffold(backgroundColor: SDGAColorScheme.of(context).backgrounds.body)`.

### 2.5 Flutter web
- SDGA widgets render on Flutter web as on mobile (RTL, IBM Plex Sans Arabic, the Riyal sign), also inside a host app's embedded browser.
- Fonts: nothing to declare. The package's fonts and the sdga_icons fonts are listed in the build's `FontManifest.json` and served with the build under `assets/packages/sdga_design_system/fonts/` and `assets/packages/sdga_icons/lib/fonts/`; a server or CDN in front of the app must serve those paths. Set `fontFamily` on `ThemeData` (§2.2) as on mobile.
- Imports: `package:material_ui` on web too, never `package:flutter/material.dart` (SKILL.md, Setup).
- Tests: `flutter test --platform chrome` draws all text with its own test font, so `loadSDGAFonts()` does nothing there and goldens show boxes (§13.1). Real-glyph goldens need the Dart VM.

## 3. Reading colors: `SDGAColorScheme`

```dart
final colors = SDGAColorScheme.of(context);      // same as SDGATheme.of(context).colorScheme
final maybe  = SDGAColorScheme.maybeOf(context); // null if the extension is missing
Container(color: colors.backgrounds.card,
  child: Text('Hi', style: SDGATextStyles.textMediumRegular.copyWith(color: colors.texts.defaultColor)));
if (colors.isDark) { /* dark-only tweaks */ }
```
The token *names* are the same in light and dark; the values switch. **Groups** (17 fields on `SDGAColorScheme`): `alphas`, `backgrounds`, `borders`, `buttons`, `chips`, `controls`, `forms`, `globals`, `icons`, `links`, `progressBars`, `radialSteppers`, `steppers`, `tables`, `tags`, `texts`, `tooltips`, plus `bool isDark`.
The group classes (`AlphaColorScheme`, `BackgroundColorScheme`, `BorderColorScheme`, `ButtonColorScheme`, `ChipColorScheme`, `ControlsColorScheme`, `FormColorScheme`, `GlobalColorScheme`, `IconColorScheme`, `LinkColorScheme`, `ProgressBarColorScheme`, `RadialStepperColorScheme`, `StepperColorScheme`, `TableColorScheme`, `TagColorScheme`, `TextColorScheme`, `TooltipColorScheme`) each have `.light()`, `.dark()`, a const constructor, `copyWith` and `lerp`. They are marked `@protected`: read them through `SDGAColorScheme`, and change them with `copyWith` instead of constructing them.
In the unnamed `SDGAColorScheme(...)` constructor, 14 groups plus `isDark` are `required`; `chips`, `progressBars` and `radialSteppers` are optional (`ChipColorScheme?`, `ProgressBarColorScheme?`, `RadialStepperColorScheme?`) and, when omitted, the getters return the matching `.light()`/`.dark()` scheme according to `isDark`. `SDGAColorScheme.light()`/`.dark()` set all 17.

Light → dark values are shown as palette shades (see §4). The tokens marked ★ are the ones the package widgets use most.

**`texts`** (18): `defaultColor`★ (black → white), `display`★ (neutral800 → neutral50), `primaryParagraph` (neutral700 → neutral100), `secondaryParagraph`★ (neutral500 → neutral200), `onColorPrimary`★ (white, both), `onColorSecondary`, `onColorTertiary`, `primary` (primary600 → primary400), `primaryLight`, `primarySaFlag`, `secondary`, `secondaryLight`, `tertiary`, `tertiaryLight`, `error`, `info`, `success`, `warning` (shade700 → shade400).

**`backgrounds`** (43): `white`★ (white → neutral950), `body` (neutral50 → neutral900), `card` (white → neutral800), `cardHovered` and `cardPressed` (since 2.0.3, for a tappable card: halfway neutral100–200 / 200–300 → 800–700 / 700–600, so neutral tags and tracks on the card still show), `menu` (white → neutral800), `black` (black → white), `navHeader` (primary800), `notificationWhite`, `surfaceOnColor` (white, both), `primary`★, `primary25/50/200/400`, `secondary`, `secondary25/50`, `tertiary`, `tertiary25/50`, `saFlag`, `saFlag25/50`, `neutral25/50/100/200/300/400/800` (`neutral100` is neutral700 in dark since 2.0.3, so it shows on a card), `error`, `info`, `success`, `warning` (each with `25`/`50` variants, e.g. `error25`, `success50`).

**`borders`** (25): `neutralPrimary`★ (neutral300 → neutral500), `neutralSecondary`, `neutralTertiary`, `black`★ (black → white; used for focus rings), `white`, `white40`, `disabled`, `backgroundNeutral`, `backgroundWhite`, `onColorTransparent30`, `transparent10`, `primary` (primary600 → primary300), `primaryLight`, `secondary`, `secondaryLight`, `tertiary`, `tertiaryLight`, `error`, `errorLight`, `info`, `infoLight`, `success`, `successLight`, `warning`, `warningLight`.

**`icons`** (27): `defaultColor`★, `default400`, `default500`, `onColor`, `neutral`, `neutralLight`, `primary`, `primary400`, `primaryLight`, `secondary`, `secondaryLight`, `tertiary`, `tertiaryLight`, `error`, `errorLight`, `info`, `infoLight`, `success`, `successLight`, `warning`, `warningLight`, `backgroundBrandLight`, `backgroundErrorLight`, `backgroundInfoLight`, `backgroundSuccessLight`, `backgroundWarningLight`, `unselectedTabIcon`.

**`globals`** (9, disabled states): `textDefaultDisabled`★ (neutral400), `textDefaultOnColorDisabled`, `iconDefaultDisabled`, `iconDefaultOnColorDisabled`, `borderDisabled`, `backgroundDisabled`, `backgroundDisabledPrimary` (primary200 → primary900; DGA has primary700 in dark, one step from the enabled primary600, so the package fades it toward the background to make disabled switches, sliders and selected dates read as disabled), `backgroundInverseDisabled`, `controlDisabled`.

**`buttons`** (45): the pattern is `background{Black|DangerPrimary|DangerSecondary|Neutral|OnColor|Primary|Transparent}{Default|Focused|Hovered|Pressed|Selected}`, for example `backgroundNeutralHovered`/`backgroundNeutralPressed` (neutral200/neutral300 → neutral700/neutral600; DGA's light neutral100 hover would match the default fill), plus `backgroundDisabledOnColor`, `buttonIconTransparentHoveredOnColor`, `iconTransparentPressedOnColor`, `iconTransparentSelectedOnColor`, `labelDangerPrimary{Default|Hovered|Pressed}OnColor`, `labelTransparent{Hovered|Pressed|Selected}OnColor`.

**`controls`** (18; checkbox/radio/switch): `border`, `boarderDisabled` (sic), `disabled`, `iconDisabled`, `iconHovered`, `iconPressed`, `pressed`, `rippleEffect`, `primary`, `primaryChecked`, `primaryFocused`, `primaryHovered`, `primaryPressed`, `primaryReadonly`, `neutralChecked`, `neutralFocused`, `neutralHovered`, `neutralPressed`.

**`forms`** (34): `fieldBackground{Default|Darker|Lighter|Pressed}`, `fieldBorder{Default|Error|Hovered|Pressed}`, `fieldText{Filled|Focused|Helper|Hovered|Label|Placeholder|Pressed|Readonly}`, `optionBackgroundHover`, `optionBackgroundPressed`, `textFormTitle`, `textFormParagraph`, `textareaScrollbarBar`, `datecellBackground{100|200|300|600|Default|Disabled|Focused|Hovered|Pressed}`, `datecellTodayBackground{Default|Focused|Hovered|Pressed}`.

**`links`** (49): `{primary|secondary|tertiary|neutral|danger|onColor}` plus `{''|Focused|Hovered|Pressed|Visited}` (e.g. `primaryHovered`, `neutralVisited`), `onColorDisabled`, `disabled`, `linkOnColorFocused`, and `icon{Primary|Neutral|Danger}{Focused|Hovered|Pressed|Visited}`, `iconOnColor{Disabled|Hovered|Pressed|Visited}`.

**`chips`** (10; `SDGAChip`): `backgroundNeutral{Default|Focused|Hovered|Selected}` (Default/Focused neutral100 → neutral800, Hovered neutral200 → neutral600, Selected neutral700 both), `backgroundOnColor{Default|Disabled|Focused|Hovered|Pressed|Selected}` (white → black; Disabled/Hovered/Pressed/Selected are white at 20/80/60/70% in light and black at the same alphas in dark). The primary style, pressed/disabled neutral states and the label use shared `backgrounds`, `texts` and `globals` tokens.

**`progressBars`** (1; `SDGAProgressBar`): `fillNeutral` (neutral700 → neutral400), the fill of the neutral style; DGA uses Neutral 700 in both modes, the color of the dark track (`backgrounds.neutral100`). In dark mode the brand fill of progress bars, spinners and sliders is `backgrounds.primary400`, and the success/error fills of `SDGAProgressBar` are `icons.success`/`icons.error`, at least 3:1 on that track. The track, the other fills and the text use shared `backgrounds` and `texts` tokens.

**`radialSteppers`** (4; `SDGARadialStepper`): `track` (neutral200 → neutral800), the track of the brand and neutral styles; DGA uses Neutral 600 in dark, where the brand arc has only 1.6:1 contrast, so the dark value is darker (3.1:1). `trackOnColor` (white 30%), `textOnColorSecondary` (white 80%) and `textOnColorTertiary` (white 70%) serve the on-color style and stay white in both modes (DGA's on-color text tokens turn into black alphas in dark). The arc, step count, title and the brand/neutral text use shared `backgrounds`, `texts` and `steppers` tokens.

**`tags`** (33): `background{Neutral|Error|Info|Success|Warning}` and `…Light`, `backgroundOnColor`, `border{Neutral|Error|Info|Success|Warning}` and `…Light`, `borderOnColor`, `text{Neutral|Error|Info|Success|Warning}`, `icon{Neutral|Error|Info|Success|Warning}`, `dot`.

**`steppers`** (15): `buttonBackground`, `buttonCompleted`, `buttonCompletedHovered`, `buttonCurrent`, `buttonCurrentHovered`, `buttonUpcomming`, `buttonUpcommingHovered` (sic), `lineCompleted`, `lineCompletedHovered`, `lineCurrent`, `lineUpcomming`, `lineUpcommingHovered`, `textPrimary`, `textSecondary`, `textTertiary`.

**`tables`** (13; no package widget uses them): `backgroundHeader`, `backgroundRow`, `backgroundRowAlt`, `backgroundRowHovered`, `backgroundRowSelect`, `backgroundRowSelectedHovered`, `backgroundHoverSelected`, `backgroundDisabled`, `boarderRowSelectedHovered` (sic), `cellBorder`, `cellBorderInverse`, `textBody`, `textHead`.

**`tooltips`** (6): `backgroundDark`, `backgroundLight`, `textHeadingDark`, `textHeadingLight`, `textParagraphDark`, `textParagraphLight`.

**`alphas`** (32): `black0`, `black10`…`black100` and `white0`…`white100` (in steps of 10), `alphaError10/20`, `alphaInfo10/20`, `alphaPrimary10/20`, `alphaSuccess10/20`, `alphaWarning10/20`. In dark, `black*` and `white*` swap (for example `alphas.black30` in dark is 30% white).

Common choices: page background `backgrounds.body`; surfaces `backgrounds.card` or `backgrounds.white`; body text `texts.defaultColor`, `texts.display` or `texts.primaryParagraph`; secondary text `texts.secondaryParagraph`; dividers `borders.neutralSecondary` or `borders.neutralPrimary`; brand `backgrounds.primary` or `texts.primary`; disabled text `globals.textDefaultDisabled`; status `texts.error`, `icons.success`, `backgrounds.warning50`.

## 4. Static palettes: `SDGAColors`

Use these only for brand constants that must not change with the theme. Otherwise use `SDGAColorScheme`.
- `SDGAColors.black` (`0xFF161616`), `SDGAColors.white` (`0xFFFFFFFF`).
- Swatches of type `SDGAColor extends ColorSwatch<int>`: `primary` (green, base `0xFF1B8354` = shade600), `secondaryGold` (base `0xFFDBA102` = 600), `tertiaryLavender` (base `0xFF80519F` = **500**), `neutral` (base `0xFF4D5761` = 600), `red` (error, `0xFFD92D20` = 600), `blue` (info, `0xFF1570EF` = 600), `green` (success, `0xFF079455` = 600), `yellow` (warning, `0xFFDC6803` = 600).
- The palette matches the DGA library exactly. Don't copy hex values from other sources.
- Shades are `25, 50, 100, 200, …, 900, 950`. Read them with getters `shade25`, `shade50`, `shade100` … `shade950`, or `SDGAColors.primary[700]!`. The swatch itself is usable as a `Color` (its base).
- Alpha helpers: `SDGAColors.blackAlpha`, `whiteAlpha`, `primaryAlpha` expose `alpha0, alpha10, alpha20, …, alpha100`. `SDGAColors.redAlpha`, `blueAlpha`, `greenAlpha`, `yellowAlpha` expose only `alpha10` and `alpha20`. Alpha values: `alpha10` `0x1A`, `alpha20` `0x33`, `alpha30` `0x4D`, `alpha40` `0x66`, `alpha50` `0x80`, `alpha60` `0x99`, `alpha70` `0xB2`, `alpha80` `0xCC`, `alpha90` `0xE5`, `alpha100` `0xFF`. Example: `SDGAColors.blackAlpha.alpha30`. The classes `AlphaColor`/`BasicAlphaColor` are hidden, so you can't write them as a type. Use `Color`.

## 5. Typography: `SDGATextStyles`

All entries are `static const TextStyle`, each an `SDGATextStyle` with the bundled font. The name pattern is **`{group}{Size}{Weight}`**:
- Weights: `Regular` (w400), `Medium` (w500), `SemiBold` (w600), `Bold` (w700). Every size has all 4.
- `display` sizes: `ExtraExtraLarge` 72/90, `ExtraLarge` 60/72, `Large` 48/60, `Medium` 36/44 (these four have `letterSpacing: -0.02 * fontSize`, i.e. -2%: -1.44 px at 72), `Small` 30/38, `ExtraSmall` 24/32.
- `text` sizes: `ExtraLarge` 20/30, `Large` 18/28, `Medium` 16/24, `Small` 14/20, `ExtraSmall` 12/18, `ExtraExtraSmall` 10/14.
  (Numbers are fontSize/lineHeight px; `height` = lineHeight/fontSize.)

Examples: `SDGATextStyles.displayMediumBold`, `SDGATextStyles.displayExtraSmallSemiBold`, `SDGATextStyles.textMediumMedium`, `SDGATextStyles.textSmallRegular`, `SDGATextStyles.textExtraExtraSmallBold`. There are no italic styles. Styles carry **no color**, so always add one: `SDGATextStyles.textSmallRegular.copyWith(color: colors.texts.secondaryParagraph)`. Custom style with the same font: `const SDGATextStyle(fontSize: 15, fontWeight: FontWeight.w500)`.

**Saudi Riyal sign.** Every `SDGATextStyle` has the bundled `SDGARiyal` font as its default `fontFamilyFallback`, so the Riyal sign (U+20C1, `SDGARiyal.symbol`) renders in any SDGA text, on the baseline, as tall as the digits and in the weight of the text (100–700). Passing your own `fontFamilyFallback` replaces it: keep `SDGARiyal.fontFamily` in the list (an `SDGATextStyle` resolves the names in the package). For other styles (a plain `ThemeData.fontFamily`, Material widgets), add `SDGARiyal.fontFamilyWithPackage` to their fallback, e.g. `ThemeData(fontFamilyFallback: [SDGARiyal.fontFamilyWithPackage])`. For amounts use `SDGAAmount` ([actions-and-display.md §28](actions-and-display.md#28-sdgaamount-and-the-riyal-sign)), which also keeps the sign on the left of the number in Arabic.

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

### Breakpoints and icon sizes (since 2.0.0)

`SDGABreakpoints` (`static const double`): `medium` 600, `large` 960, `extraLarge` 1280. `SDGABreakpoint` enum: `small` (0–599), `medium` (600–959), `large` (960–1279), `extraLarge` (≥ 1280), with `minWidth`, `isAtLeast(other)`, `SDGABreakpoint.of(context)` and `SDGABreakpoint.fromWidth(width)`.

`SDGAIconSizes` (`static const double`): `extraExtraSmall` 12, `extraSmall` 16, `small` 20, `medium` 24, `large` 28, `extraLarge` 32. For standalone `Icon`s only; SDGA widgets size their own icons. Details: [design-guidelines.md §4.3 and §5](design-guidelines.md#43-breakpoints-and-grid).

## 7. Shadows: `SDGAShadows`

`static const List<BoxShadow>`, color base `#101828` (not theme-aware). Values are `offset(x, y) blur spread alpha`:

| Shadow | Layers |
|---|---|
| `shadowXS` | (0, 1) 2 0 `0x0D` |
| `shadowSmall` | (0, 1) 3 0 `0x0D` + (0, 1) 2 0 `0x0D` (DGA shadow-sm) |
| `shadowMedium` | (0, 4) 8 -2 `0x1A` + (0, 2) 4 -2 `0x0F` |
| `shadowLarge` | (0, 12) 16 -4 `0x14` + (0, 4) 6 -2 `0x08` (DGA shadow-lg) |
| `shadowXL` | (0, 20) 24 -4 `0x14` + (0, 8) 8 -4 `0x08` |
| `shadow2XL` | (0, 24) 48 -12 `0x2E` |
| `shadow3XL` | (0, 32) 64 -12 `0x24` |
| `shadowDrawer` | (4, 18) 24 0 `0x1A` |

Usage: `BoxDecoration(boxShadow: SDGAShadows.shadowMedium)`. Cards, menus, dropdowns, tooltips, dialogs and the modal use them internally.

## 8. Shared enums

From `lib/src/shared/enums.dart`:
- `SDGAWidgetSize { small, medium, large }`: the `size:` parameter of buttons, inputs, alerts, tabs, pagination, accordion, cards and others. `SDGAButton` defaults to `large`.
- `SDGAWidgetStyle { neutral, brand, onColor }`: used by `SDGALink`, `SDGASpinner`, `SDGABanner`, `SDGAFileInput`, `SDGAChip`, `SDGAProgressBar` and `SDGARadialStepper`. Use `onColor` on brand or dark surfaces.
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
This wraps `showDialog` with `barrierColor: SDGAColors.blackAlpha.alpha30` (`#161616` at `0x4D`, 30%). Return an `SDGAAlertDialog`, `SDGAContentDialog`, `SDGADialog` or `SDGASimpleDialog`.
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
`SaltedKey`, `BasicAlphaColor`, `AlphaColor`, `SDGAToggleablePainter`, `SDGAToggleableStateMixin`, `SDGAInputAffixWrapper`, `SDGAInputDecoratorWrapper`, `RenderDropdownItem`, `SDGADatePickerStyles`, `sdgaDefaultSliderFormatter`, and, hidden in `widgets/inputs/inputs.dart`, `SDGANumberInputResync` and `SDGAFileInputReuploadScope`.
Also treat these as internal: the `@protected` sub-scheme classes (`AlphaColorScheme` … `TooltipColorScheme`, including `ChipColorScheme`, `ProgressBarColorScheme` and `RadialStepperColorScheme`; read them through `SDGAColorScheme`, don't construct them) and every `_`-prefixed type. `SDGAProgressRing` and `SDGAPausedIndeterminate` (in `widgets/indicators/`) are shared helpers of `SDGACircularProgressBar`, `SDGAProgressBar` and `SDGARadialStepper` that the indicators barrel does not export; use those widgets instead.
Barrels: `src.dart` → `hijri/`, `l10n/` (`SDGALocalizations`), `shared/` (constants, custom_borders, enums, numbers, utils), `theme/` (color_scheme, colors, shadows, text_styles, theme), `utils/` (dialog_utils, modal_utils, notification_toast_utils), `widgets/` (one barrel per folder; files such as `sdga_modal_draggable.dart` and `sdga_date_range_picker.dart` are `part`s and are exported through their library).

## 12. Do / don't

**Do**
- Install `SDGATheme` (via `applySDGATheme()` or `extensions:`) on both `theme` and `darkTheme`, with the correct `brightness`.
- Read colors with `SDGAColorScheme.of(context)` inside `build`, so they follow light/dark.
- Use `SDGATextStyles.*.copyWith(color: …)` for text, `SDGANumbers.*` for padding, gaps and radii, and `SDGAShadows.*` for elevation.
- Use `EdgeInsetsDirectional` / `AlignmentDirectional` so layouts mirror in Arabic.
- Use `showSDGADialog` / `showSDGAModal` rather than raw `showDialog` / `showModalBottomSheet`.
- Build `ThemeData` once (not on every rebuild).

**Don't**
- Hard-code colors (`Color(0xFF1B8354)`, `Colors.white`, `Colors.grey`). Use tokens. `SDGAColors.*` is static and ignores dark mode, so use it only for fixed brand art.
- Hard-code spacing numbers or font families (`'IBM Plex Sans Arabic'` is wrong; the family is `IBMPlexSansArabic` from package `sdga_design_system`).
- Construct the `@protected` sub-schemes, or import `src/` paths or hidden symbols.
- Use Material `ElevatedButton`/`TextField`/`Checkbox` where an `SDGA*` widget exists.
- Pass `String` where SDGA widgets expect `Widget` (`title:`, `content:`, `child:`).

## 13. Testing and share images

### 13.1 Widget and golden tests: `package:sdga_design_system/testing.dart`
`flutter test` draws every font it was not told about as boxes (Ahem), and SDGA widgets need the theme extension, localizations and a `Material` ancestor. The testing library does both. Import it **from `test/` only** (it is not part of the main import):
```dart
import 'package:sdga_design_system/testing.dart';

void main() {
  setUpAll(loadSDGAFonts); // IBM Plex Sans Arabic, the Riyal sign font + the sdga_icons fonts

  testWidgets('receipt, Arabic, dark', (tester) async {
    tester.view.physicalSize = const Size(390, 844); // logical px at DPR 1
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const SDGATestApp(
        locale: Locale('ar'),          // RTL + Arabic SDGA/Material texts
        brightness: Brightness.dark,   // SDGATheme.dark() tokens
        textScale: 1.3,                // system font size
        child: ReceiptCard(),
      ),
    );
    await expectLater(find.byType(ReceiptCard), matchesGoldenFile('goldens/receipt_ar_dark.png'));
  });
}
```
- `loadSDGAFonts()` reads `FontManifest.json`, so nothing is copied into the app. Call it once per file (`setUpAll`), or for the whole suite in `test/flutter_test_config.dart` (`Future<void> testExecutable(FutureOr<void> Function() testMain) async { TestWidgetsFlutterBinding.ensureInitialized(); await loadSDGAFonts(); await testMain(); }`: the binding call is needed there, because no `testWidgets` has run yet). Inside a `testWidgets` body use `await tester.runAsync(loadSDGAFonts)`. It loads IBM Plex Sans Arabic and `SDGARiyal` (the Riyal sign U+20C1 of `SDGAAmount` and the text styles' fallback), all weights, and the `sdga_icons` fonts. It loads only the SDGA fonts: the app's own font or Material `Icons` still need a `FontLoader`.
- `SDGATestApp({required child, locale, textDirection, brightness, theme, textScale, platform, scaffold = true, localizationsDelegates, builder})`, pumped with `tester.pumpWidget`, is a `MaterialApp` with the SDGA theme (`theme:` takes the app's own `ThemeData`; `applySDGATheme()` is added if missing), `SDGALocalizations.delegate` + the Global delegates (plus the app's `localizationsDelegates`), and a `Scaffold` around `child`. Pass `scaffold: false` for a whole screen that has its own `Scaffold`. Locale defaults to `en` (`ar` when `textDirection` is RTL). Follow with `tester.pumpAndSettle()` when the widget animates in.
- Screen size: set `tester.view.physicalSize` and `devicePixelRatio = 1`, and `addTearDown(tester.view.reset)`.
- Goldens differ across OSes (font hinting); generate and compare them on one platform, usually CI.
- **Web (`flutter test --platform chrome`)**: the web test environment draws every font family with its own test font and doesn't serve the asset bundle, so `loadSDGAFonts()` does nothing there (it prints a note) and text and icons are boxes whatever you load; a `FontLoader` of your own doesn't help either. Keep real-glyph goldens on the Dart VM (`flutter test`). An app whose code only compiles for the web (`dart:js_interop`, `package:web`) can move that code behind a conditional import with a VM stub so its widget tests run on the VM, or check real rendering with screenshots of a `flutter build web` build (for example Playwright).
- Finders skip widgets that are laid out but outside the visible area (offstage), such as rows below the fold of a list, a hidden step's content or a closed route under a dialog. Use `find.text('…', skipOffstage: false)` to assert they exist, and scroll before tapping them.
- `SDGAPageBody` is a `CustomScrollView`: after `await tester.ensureVisible(finder)` its content moves only when the next frame is laid out (a `SingleChildScrollView` moves at once), so `getRect` still gives the old position and a `tap` straight after misses. `await tester.pump()` between them.
- `tester.scrollUntilVisible(finder, delta)` fails with "Too many elements" when the screen has more than one `Scrollable`: a horizontal row in a `SingleChildScrollView` (chips, a wide stepper), `SDGACarousel`, a scrollable `SDGATabBar`. Pass the one to scroll: `scrollable: find.byType(Scrollable).first`, or `find.descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable))`.

- **Opening an `SDGACard.expandable` in a test.** On a card with a title and no actions, the header (image, icon, title, description) is the toggle and the chevron ignores pointers, so `tester.tap(find.byIcon(SDGAIconsStroke.arrowDown01))` fails with "would not hit test". Tap the title: `await tester.tap(find.text('Applicant')); await tester.pumpAndSettle();`. A tap on `child` or `expandedChild` doesn't toggle the card. On a card with actions or no title, tap the expand `SDGAButton` (`find.ancestor(of: find.byIcon(SDGAIconsStroke.arrowDown01), matching: find.byType(SDGAButton))`). For semantics, the header is its own button node: `tester.getSemantics(find.text('Applicant'))`, not `find.byType(SDGACard)`.

- **Mixed-direction text in semantics labels.** When Flutter joins texts of different directions into one label, it wraps the one that differs from the node's direction in embedding marks: an LTR value in an Arabic row ("رقم الطلب, REQ-2025-00123" in an `SDGADescriptionItem`, a phone number, an IBAN) is read from `"رقم الطلب\nU+202A REQ-2025-00123 U+202C"` (U+202A LEFT-TO-RIGHT EMBEDDING … U+202C POP DIRECTIONAL FORMATTING; an Arabic text in an LTR node gets U+202B … U+202C). So `find.bySemanticsLabel('رقم الطلب, REQ-2025-00123')` and `matchesSemantics(label: …)` with the plain string fail. Match a part (`find.bySemanticsLabel(RegExp('REQ-2025-00123'))`, `contains(...)` on `getSemanticsData().label`), or strip `[\u202A-\u202E]` before comparing.
- **Arrows that mirror themselves.** sdga_icons' directional icons have `matchTextDirection: true`, and Flutter's `Icon` adds its **own** `Transform` to flip them in RTL, so "no `Transform` above the icon" is the wrong check (it finds the icon's own) and a golden is the only visual proof. Check that the icon mirrors and that nothing of yours flips it again:
  ```dart
  final Finder arrow = find.descendant(of: find.byType(NextButton), matching: find.byIcon(SDGAIconsStroke.arrowRight01));
  expect(tester.widget<Icon>(arrow).icon!.matchTextDirection, isTrue); // sdga_icons flips it in RTL
  // Nothing between your widget and the Icon flips it a second time (the Icon's own Transform is below it).
  expect(find.descendant(of: find.byType(NextButton), matching: find.ancestor(of: arrow, matching: find.byType(Transform))), findsNothing);
  ```
  Widgets that animate with a `Transform` (a rotating expand icon) are the exception: check their angle instead.

### 13.2 Share images (receipt, ticket, calculator result) rendered off-screen
A widget rendered outside the app's tree (its own `BuildOwner`/`PipelineOwner`, then `RenderRepaintBoundary.toImage`) has **no** `Theme`, `Directionality`, `MediaQuery`, `Localizations` or `Material` above it, so SDGA widgets throw on `SDGAColorScheme.of` or lay out LTR. Copy them from a `BuildContext` of the app:
```dart
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';

Future<ui.Image> captureSDGAWidget(BuildContext context, Widget child,
    {required Size maxSize, double pixelRatio = 3}) async {
  final boundary = RenderRepaintBoundary();
  final renderView = RenderView(
    view: View.of(context),
    child: RenderPositionedBox(child: boundary), // image = child's own size
    configuration: ViewConfiguration(
      logicalConstraints: BoxConstraints.tight(maxSize),
      physicalConstraints: BoxConstraints.tight(maxSize * pixelRatio),
      devicePixelRatio: pixelRatio,
    ),
  );
  final pipelineOwner = PipelineOwner()..rootNode = renderView;
  renderView.prepareInitialFrame();
  final buildOwner = BuildOwner(focusManager: FocusManager());
  final root = RenderObjectToWidgetAdapter<RenderBox>(
    container: boundary,
    child: Localizations.override(
      context: context,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(size: maxSize),
        child: Directionality(
          textDirection: Directionality.of(context),
          child: Theme(
            data: Theme.of(context), // already has applySDGATheme()
            child: Material(color: SDGAColorScheme.of(context).backgrounds.white, child: child),
          ),
        ),
      ),
    ),
  ).attachToRenderTree(buildOwner);

  void frame() {
    buildOwner..buildScope(root)..finalizeTree();
    pipelineOwner..flushLayout()..flushCompositingBits()..flushPaint();
  }

  frame();
  // Images and SVGs resolve asynchronously and paint a frame late:
  // wait, then rebuild and repaint before taking the picture.
  await Future<void>.delayed(const Duration(milliseconds: 100));
  frame();
  return boundary.toImage(pixelRatio: pixelRatio);
}
```
- **Before capturing, precache what the widget shows**: `await precacheImage(const AssetImage('assets/logo.png'), context);` for raster images, and for `flutter_svg` `await const SvgAssetLoader('assets/logo.svg').loadBytes(context);` (fills `svg.cache`). Even cached, an SVG is decoded asynchronously, so a single build-then-`toImage` captures it **missing**; the wait-and-repaint above is what makes it appear. Check the image in a test; raise the delay if a heavy SVG still misses.
- Fonts declared in a pubspec (including IBM Plex Sans Arabic from this package) are ready at startup. Fonts loaded at runtime (`google_fonts`, `FontLoader`) must finish first (`await GoogleFonts.pendingFonts()` / `await loader.load()`).
- `pixelRatio: 3` gives a sharp image on phones; encode with `await image.toByteData(format: ui.ImageByteFormat.png)` and `image.dispose()` afterwards.
- Simpler alternative when the widget is already on screen: wrap it in a `RepaintBoundary` with a `GlobalKey` and call `(key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 3)` after `await WidgetsBinding.instance.endOfFrame`. The ambient theme then applies for free, but the image is limited to what fits on screen.
- `RenderRepaintBoundary.toImage`, `RenderView(view:, configuration:)`, `ViewConfiguration(logicalConstraints:, physicalConstraints:, devicePixelRatio:)`, `RenderObjectToWidgetAdapter` and `Localizations.override` all exist in Flutter 3.50.2.
