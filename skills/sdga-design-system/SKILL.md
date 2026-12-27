---
name: sdga-design-system
description: Build Flutter UIs with the `sdga_design_system` package (Saudi Digital Government Authority / DGA design system, `SDGA*` widgets). Use it when writing, reviewing or fixing Flutter code that imports `package:sdga_design_system`, mentions SDGA, DGA, the Saudi government design system or "منصة/تصميم هيئة الحكومة الرقمية", wants a screen or flow (home, sign in, service page, multi-step application, request list/details, settings), form, dialog, bottom sheet, date picker (Gregorian or Hijri), app shell, filters, chips, toasts, carousels, sliders, number inputs, skeletons/progress, OTP/verification-code inputs, amounts with the Saudi Riyal sign, empty/error states, widget/golden tests or another component built "the SDGA way", asks which SDGA widget to use, asks a design question the DGA foundations answer (color, text style, spacing, contrast, touch targets, breakpoints, icon sizes, Saudi Font), or wants a DGA checklist / Platforms Code review ("will this pass DGA?", قائمة التحقق), or the pubspec depends on it.
metadata:
  version: "2.0.3"
---

# SDGA Design System (Flutter)

`sdga_design_system` is a Flutter widget library implementing the Saudi DGA design system: ~80 `SDGA*` widgets, a light/dark token theme, IBM Plex Sans Arabic typography, RTL support and a full Hijri calendar. This skill helps you write app code that uses it correctly: right widget, right constructor, theme tokens instead of hard-coded values.

This copy of the skill describes the package version in `metadata.version` above. If the app resolves a different version (see its `pubspec.lock`), the APIs may differ: prefer the skill shipped with that version, at `skills/sdga-design-system/` in the package's pub cache folder (`hosted/pub.dev/sdga_design_system-<version>/`).

The single import is:

```dart
import 'package:sdga_design_system/sdga_design_system.dart';
// Icons are a separate package (add `sdga_icons: ^1.2.0` to pubspec):
import 'package:sdga_icons/sdga_icons.dart';
```

## How to use this skill

1. **Make sure the theme is installed** (below). Almost every SDGA widget reads `SDGAColorScheme.of(context)`, so a missing extension is the #1 cause of "Null check operator" crashes.
2. **For a whole screen or flow** (app shell and home, sign in, the DGA service page, a multi-step application, a result screen, a list with search and filters, a detail page with a timeline, account settings), start with `references/screen-patterns.md`: which widget fills which region, the layout per breakpoint, the states to design and a code skeleton for each.
3. **Pick the widget** from the component map below, then open the matching reference file and read the section for that widget *before* writing code. The references were extracted from source: constructor names, enum values and required params are exact. Don't guess APIs from Material naming; the SDGA APIs differ (e.g. most `title:`/`label:` params take a `Widget`, not a `String`, and button styles are enums like `SDGAButtonStyle.primaryBrand`).
4. **Style with tokens**: colors from `SDGAColorScheme.of(context)`, text from `SDGATextStyles`, spacing/radii from `SDGANumbers`, elevation from `SDGAShadows`. Hard-coded colors break dark mode, which the design system treats as first-class. To decide *which* token fits (and whether a pair passes contrast), read `references/design-guidelines.md`, which restates the DGA foundations in token terms.
5. **Lay out for RTL**: use `EdgeInsetsDirectional`/`AlignmentDirectional`; most users of this package ship Arabic-first apps.
6. **For DGA compliance reviews**, walk `references/dga-compliance.md` (all 56 checklist criteria mapped to SDGA widgets and tokens) and report pass/fail per criterion with `file:line` evidence.
7. If the project itself is the package (editing `lib/src/...`), the same references describe the public contract you must keep stable.

## Setup (once per app)

```dart
import 'package:material_ui/material_ui.dart'; // never package:flutter/material.dart

MaterialApp(
  theme: ThemeData.light().applySDGATheme(),
  darkTheme: ThemeData.dark().applySDGATheme(),
  // For Arabic/RTL + date pickers:
  localizationsDelegates: const [
    SDGALocalizations.delegate,          // optional: package texts (en/ar) work without it
    ...GlobalMaterialLocalizations.delegates, // material_ui's: Material, Cupertino, widgets
  ],
  supportedLocales: const [Locale('ar'), Locale('en')],
  home: const HomePage(),
);
```

- `applySDGATheme()` picks light or dark tokens from `ThemeData.brightness`, so always call it on a ThemeData with the right brightness.
- Minimum SDK: Flutter 3.50.2 / Dart 3.14 (`flutter: ">=3.50.2"`, `sdk: ^3.14.0`); 3.50.2 is the first whose `flutter gen-l10n` writes material_ui's delegates. Apps on older Flutter stay on sdga_design_system 1.x.
- **`material_ui`, never `material.dart`:** SDGA 2.x is built on `package:material_ui` and `package:cupertino_ui` (add `material_ui: ^1.14.0`, and `cupertino_ui: ^1.1.8` when the app uses Cupertino widgets or delegates, to `pubspec.yaml`). Import `package:material_ui/material_ui.dart` and `package:cupertino_ui/cupertino_ui.dart`, not the deprecated `package:flutter/material.dart` or `package:flutter/cupertino.dart`; `dart fix --apply` rewrites old imports, after you remove the 1.x `deprecated_member_use` ignores (`dart fix` skips ignored warnings). The two Materials are *different classes*: `applySDGATheme()` won't compile on a `material.dart` `ThemeData`, SDGA widgets throw a theme error under a `material.dart` `MaterialApp`, and `material.dart` widgets beside SDGA ones ignore the app theme. Don't mix them. Localizations follow the same rule: use material_ui's `...GlobalMaterialLocalizations.delegates` (Material, Cupertino and widgets in one list) and don't import `flutter_localizations`. Its Material and Cupertino delegates are deprecated and only feed `material.dart`: with them SDGA widgets find no Arabic Material texts and `MaterialLocalizations.of` throws; after `dart fix` its import also makes the names ambiguous ("defined in the libraries …"). With `material_ui` in `pubspec.yaml`, `flutter gen-l10n` writes material_ui's delegates, so gen-l10n apps spread `...AppLocalizations.localizationsDelegates` and drop `flutter_localizations` from `pubspec.yaml` (rerun gen-l10n; the generated file must import `material_ui`). After `dart fix`, remove the `cupertino_ui: any`/`flutter_localizations: any` lines it may add and any duplicate `material_ui` import. `material_ui` has no `GlobalWidgetsLocalizations`/`GlobalCupertinoLocalizations`: the one spread replaces all three delegates. With easy_localization, put material_ui's delegates first: `[...GlobalMaterialLocalizations.delegates, ...context.localizationDelegates]`. Widgets from packages still on `material.dart` get Flutter's default theme under a `material_ui` app, and those that need a `material.dart` `Material` ancestor (`InkWell`, `IconButton`) assert. `cupertino_ui` is needed for `mode:` on `SDGACupertinoDatePicker`/`SDGACupertinoTimerPicker`. Upgrading from 1.x: remove the `// ignore: deprecated_member_use` lines added above `material.dart` imports and any app-wide `deprecated_member_use: ignore`. 2.0 also removes `SDGARadio`/`SDGARadioListTile` `groupValue`/`onChanged` (use a `RadioGroup<T>`) and `SDGAAvatarGroup(type:)`.
- `SDGATheme` and `SDGAColorScheme` have value equality, so an inline `applySDGATheme()` doesn't re-animate the theme on rebuild; building `ThemeData` once is still cheaper. `SDGATheme.copyWith({colorScheme})` returns a new `SDGATheme`.
- The widgets' own default texts (button labels such as "Apply", accessibility labels such as "Slide 2 of 5") come from `SDGALocalizations` in English or Arabic, following the locale, with or without the delegate. Override them per widget with its parameter, or app-wide by subclassing `SDGALocalizationsAr`/`SDGALocalizationsEn` (foundations.md §2.3). Don't hard-code English defaults in an Arabic app.
- The font is bundled; SDGA widgets use it automatically. To make plain `Text`/Material widgets match, set `fontFamily: 'packages/sdga_design_system/IBMPlexSansArabic'` on ThemeData.

- **Tests:** `import 'package:sdga_design_system/testing.dart';` in test files only, `setUpAll(loadSDGAFonts)` so goldens show real text and icons, and `tester.pumpWidget(SDGATestApp(locale:, brightness:, textScale:, child: widget))`. Real glyphs need the Dart VM: under `flutter test --platform chrome` all text is drawn with the web test font and `loadSDGAFonts` does nothing. Flutter web apps: `foundations.md` §2.5. Rendering SDGA widgets off-screen for share images (receipts, tickets): `foundations.md` §13.

Full details: `references/foundations.md`.

## Component map

| Need | Widget(s) | Reference |
|---|---|---|
| Theme, colors, text styles, spacing, shadows, shared enums | `SDGATheme`, `SDGAColorScheme`, `SDGAColors`, `SDGATextStyles`, `SDGANumbers`, `SDGAShadows`, `SDGAWidgetSize/Style/Color`, `SDGAAlertType` | `foundations.md` |
| Whole screens and flows: app shell/home, sign in, DGA service page, multi-step application, result, list with search/filters/states, detail with timeline, account settings | Compositions of the widgets below | `screen-patterns.md` |
| Design decisions: color roles, contrast pairs, type hierarchy, spacing/containers/breakpoints, icon sizes, elevation, accessibility checklist | DGA foundations mapped to the tokens above; `SDGABreakpoints`/`SDGABreakpoint.of(context)` and `SDGAIconSizes` tokens | `design-guidelines.md` |
| DGA assessment checklist (56 criteria), review procedure, scoring | Compliance mapping | `dga-compliance.md` |
| Buttons, links, generic tappable | `SDGAButton` (+ `.destructive`, `.icon`, `.fab`, `.close` …), `SDGALink`, `SDGAAction` | `actions-and-display.md` |
| Tags, chips, badges, avatars, icons | `SDGATag`, `SDGAChip`, `SDGABadge`, `SDGAAvatar`, `SDGAAvatarGroup`, `SDGAFeaturedIcon`, `SDGAFeedbackIcon` | `actions-and-display.md` |
| Details (label/value rows: request details, profile, receipt) | `SDGADescriptionList`, `SDGADescriptionItem` (LTR values like IBAN, e-mail, "+966 5…" align correctly in RTL; `dense`, `emptyText`); `SDGALtrText` for such values elsewhere | `actions-and-display.md` §29, §32 |
| Amounts in Saudi riyals | `SDGAAmount` (+ `.span`, `.rich` for a sentence, `.formatWithSymbol`), `SDGARiyal.symbol` (U+20C1, always left of the number), `SDGANumberInput.amount`/`SDGANumberFormField.amount` and `SDGARiyalAffix` for input; `SDGANumberFormat` for plain numbers and percentages | `actions-and-display.md` §28, `forms.md` §6, §19 |
| Empty, no-results and error states | `SDGAEmptyState` (+ `.error(onRetry:)`, `.compact` for one section; inline errors: `SDGAInlineAlert`) | `actions-and-display.md` §26, `screen-patterns.md` §7 |
| Screen body and main heading | `SDGAPageBody` (side padding, content centered at `compactWidth`/`formWidth`/`wideWidth`, a short screen's `actions` at the end, a pinned `header`, `onRefresh`, centered welcome content, lazy `.builder` / `.slivers`), `SDGAPageWidth` (the same width and padding outside a body), `SDGAPageHeading`, `SDGASectionHeading` (a group's title, with an action) | `actions-and-display.md` §30, §31, `screen-patterns.md` §1 |
| A screen's main actions | `SDGABottomActionBar` (fixed, long screens; `header:` for an agreement checkbox above them), `SDGAPageBody(actions: [...])` / `SDGABottomActionBar.inline` (end of a short screen's content) | `actions-and-display.md` §27, `screen-patterns.md` §1 |
| Satisfaction rating after a transaction ("rate this service") | `showSDGARatingSheet` → `SDGAServiceRating?` (`SDGARatingSheet` for custom presentation); the app confirms with a toast | `overlays-and-feedback.md` §14 |
| Loading and progress | `SDGASpinner`, `SDGAProgressBar`, `SDGACircularProgressBar`, `SDGASkeleton` (+ `.form`, `.card`, `SDGASkeletonBox`/`Circle`/`Line`) | `actions-and-display.md` |
| Content containers | `SDGACard` (`.expandable(headerAction:)`), `SDGAAccordionList` (`allowMultipleOpen`), `SDGABanner`, `SDGAContentSwitcher`, `SDGAPagination`, `SDGACarousel`, `SDGADivider`, `SDGAScaffold` | `actions-and-display.md` |
| Text / form inputs | `SDGATextField`, `SDGATextFormField`, `SDGADropdownInput`, `SDGADropdownFormField`, `SDGAMultiselectDropdownFormField`, `SDGAAutocomplete`, `SDGAFileInput`, `SDGAFileInputFormField`, `SDGARatingBar`, `SDGASlider`, `SDGARangeSlider`, `SDGANumberInput`, `SDGANumberFormField`, `SDGAWesternDigitsFormatter` (put it before `digitsOnly` so Arabic-keypad ٠-٩ are converted, not dropped; or `SDGAInputFormatters.digits(maxLength:)`), Saudi values: `SDGAValidators.nationalId` (`type:` citizen or resident only)/`.saudiMobile`/`.saudiIban`/`.email`, `SDGASaudiMobileFormField`, `SDGASaudiIbanFormField`; submit with `formKey.currentState!.validateAndReveal()` | `forms.md` (§17, §21) |
| Verification code / OTP / PIN | `SDGAOtpInput`, `SDGAOtpFormField`, `SDGAOtpResend` (resend countdown) | `forms.md` §20 |
| Filters for lists and search results | `showSDGAFilterPanel`, `SDGAFilterPanel`, `SDGAFilterSection`, `SDGAFilterButton`, `SDGAFilterBar` (`resultCount:` for a server total) | `filtration.md` |
| Checkbox / radio / switch and list tiles | `SDGACheckbox`, `SDGACheckboxFormField`, `SDGACheckboxGroupFormField<T>` (select all that apply, in a `Form`), `SDGARadio` (inside Flutter's `RadioGroup<T>`, or `SDGARadioGroupFormField<T>` in a `Form`; `.cards` for radio cards), `SDGASwitch`, `SDGAListTile`, `SDGACheckboxListTile`, `SDGARadioListTile`, `SDGASwitchListTile`, `SDGAListGroup` (tiles in a card: settings, attachments) | `forms.md` (tiles: §15) |
| App shell & navigation | `SDGAAppBar`, `SDGADrawer`, `SDGANavigationBar`, `SDGATabBar`, `SDGAStepper`, `SDGARadialStepper` | `navigation.md` |
| Menus & tooltips | `SDGAMenu`, `SDGATooltip` | `navigation.md` |
| Dialogs, bottom-sheet modals, alerts, toasts | `showSDGADialog` + `SDGAAlertDialog`/`SDGAContentDialog`/`SDGASimpleDialog`, `showSDGAModal` + `SDGAModal`, `SDGAInlineAlert`, `showSDGANotificationToast` + `SDGANotificationToast`, `showSDGABanner`, `SDGAMessenger` (app-wide host in `MaterialApp.builder`, for toasts from anywhere) | `overlays-and-feedback.md` |
| Dates (Gregorian & Hijri) | `showSDGADatePicker`, `showSDGADateRangePicker`, `SDGACalendarDatePicker`, `SDGAYearPicker`, `SDGACupertinoDatePicker`, `SDGACupertinoTimerPicker`, `SDGADatePickerFormField` (tap to pick, typed Hijri), `SDGAInputDatePickerFormField`, `SDGAGregorianCalendarDelegate`, `HijriDateTime`, `HijriCalendarDelegate`, `HijriDateFormat` | `dates.md` |
| Icons (`sdga_icons`): every name, by category, with keywords | `SDGAIconsStroke.*`, `SDGAIconsSolid.*` | `icons.md` (grep it; don't read it whole) |

All reference files live in `references/` next to this file. Each has a table of contents; read only the sections you need.

Many widget sections end with a **DGA usage** block: when to use the widget, variant choice, wording and accessibility, taken from the DGA website guidelines and assessment checklist. Those sources describe the DGA **desktop/web** Figma kit, while the package's widgets were designed from the **mobile** kit. When a DGA rule conflicts with how an SDGA widget renders or what it exposes (sizes, hover, a desktop-only variant), the widget is the reference: don't restyle it to match the website. "Not exposed by the package" means don't invent that API, not that the widget is wrong.

## Rules that prevent most mistakes

- **Prefer an SDGA widget over its Material equivalent** whenever one exists (`SDGAButton` not `ElevatedButton`, `SDGATextFormField` not `TextFormField`, `showSDGADialog` not `showDialog`, `showSDGANotificationToast` not `showSnackBar`, `SDGAChip` not `FilterChip`, `SDGASlider` not `Slider`, `SDGAProgressBar` not `LinearProgressIndicator`). Mixing them gives an inconsistent look and loses the design system's states (focus rings, disabled colors, dark mode).
- **Alert and toast icons are plain `Icon`s, or left out.** `SDGAInlineAlert`, `SDGANotificationToast` and `showSDGANotificationToast` show the DGA icon for their `type` when `icon` is null; pass `Icon(SDGAIconsStroke.x)` only for a different glyph. An `SDGAFeedbackIcon` or `SDGAFeaturedIcon` as `icon:` asserts at run time (the alert draws its own circle), and the analyzer can't catch it.
- **Widgets, not strings.** `title: const Text('…')`, `child: const Text('…')`. Check the reference when unsure; a few params (e.g. `labelText`, `helperText` on toggleable `.layout` constructors) do take strings.
- **Text inputs are configured through `decoration: SDGAInputDecoration(...)`** (label via `SDGALabel('…', required: true)`, `hintText`, `helperText`, `errorText`), not top-level params. This covers text, number, OTP and date fields; the dropdown, file input and radio and checkbox groups take top-level `label:`, `helperText:` and the like instead (check the reference). Inside a `Form`, use the form-field versions: `SDGATextFormField`, `SDGANumberFormField`, `SDGADropdownFormField`, `SDGAMultiselectDropdownFormField`, `SDGARadioGroupFormField`, `SDGACheckboxFormField`, `SDGACheckboxGroupFormField`, `SDGAFileInputFormField`, `SDGAOtpFormField` and, for dates, `SDGADatePickerFormField` (table in `forms.md` §17). Don't build a read-only text field that opens `showSDGADatePicker`.
- **Text fields and toggleables need a `Material` ancestor** (any `Scaffold`/`SDGAScaffold` is enough).
- **Disabled = null callback.** Like Material, passing `onPressed: null` / `onChanged: null` renders the disabled state. Radios are the exception: disable one with `enabled: false`.
- **Radios go in a `RadioGroup<T>`.** Wrap `SDGARadio`/`SDGARadioListTile` in Flutter's `RadioGroup<T>(groupValue:, onChanged:, child:)`; it gives arrow-key navigation and radio-group semantics. `groupValue`/`onChanged` on the radio widgets were removed in 2.0 (deprecated since 1.2.0) (`forms.md` §12).
- **Tiles in a card: `SDGAListGroup(title:, children: [tiles])`.** Never put list tiles in an `SDGACard` (its padding leaves an empty band around them) and don't add `SDGADivider`s or `Padding` between tiles: the group draws the card and the dividers. A long list is `SDGAListGroup.builder(maxHeight:, itemCount:, itemBuilder:)` when it scrolls inside its card (a picker in a sheet), `SDGAListGroup.sliver` when it scrolls with the page (in `SDGAPageBody.slivers`) (`forms.md` §15).
- **Stateless controls are controlled.** `SDGAContentSwitcher`, `SDGAPagination`, toggleables etc. don't hold selection; update your state in the callback and pass the new value back.
- **Bounded width.** A horizontal `SDGATabBar`, `SDGAInlineAlert`, an inline `SDGANotificationToast`, `SDGAContentSwitcher(scrollable: false)`, `SDGAProgressBar`, `SDGASlider`/`SDGARangeSlider` and `SDGANumberInput` need bounded width (wrap in `Expanded` inside a `Row`). `SDGACarousel` needs a bounded height or `height:`. `SDGAPagination` and `SDGAAvatarGroup` cope with unbounded width.
- **Screen bodies: `SDGAPageBody`.** Don't hand-roll the scroll view, side padding, centering, max width or a `SliverFillRemaining` for the actions: `SDGAPageBody(maxWidth: SDGAPageBody.compactWidth /* sign in, OTP, result */, actions: [...], children: [SDGAPageHeading(...), ...])`. Forms and details keep the default `formWidth`, lists and the home `wideWidth`. A long screen leaves `actions` empty and puts an `SDGABottomActionBar` in `SDGAScaffold.bottomNavigationBar`. A pinned search/filter row/progress goes in `header`; a long list is `SDGAPageBody.builder(...)` or `SDGAPageBody.slivers(...)` (which takes `actions` too: never a `SliverFillRemaining` among its slivers, it loses the home-indicator inset), not a hand-padded `ListView`; change the top/bottom with `padding: SDGAPageBody.defaultPadding(context).copyWith(top: 0)`. Loading/empty/results under a header: one `SDGAPageBody` with the same `header` in every state, only the content switched (the search keeps its focus); pull to refresh is `onRefresh:`, never a `RefreshIndicator` around the body. Details: `screen-patterns.md` §1.
- **Forms and the fixed bar.** With an `SDGABottomActionBar` in `SDGAScaffold.bottomNavigationBar`, the `Form` wraps the whole `SDGAScaffold`, not the `body` (the bar is outside the body, so its consent checkbox isn't validated otherwise). In a multi-step form, fields kept in the tree while hidden (`AnimatedSwitcher`/cross-fade between steps, `IndexedStack`, `Offstage`, `PageView` pages) still run their validators: build only the current step, or make the hidden steps' validators return null. Short screens (sign in, OTP, one field) put the actions in `SDGAPageBody(actions:)` so they rise with the keyboard; a fixed bar with `resizeToAvoidBottomInset: false` stays behind it. `forms.md` §17, `screen-patterns.md` §1, §5.
- **Toasts: `showSDGANotificationToast(context:, toast: SDGANotificationToast(...))`.** It queues, places, times and dismisses the toast; don't build an `OverlayEntry`/`Timer` or use `SnackBar`. Actions don't close it: call the returned controller's `close()`. From an app-wide host in `MaterialApp.builder` (above the `Navigator`), pass `navigatorKey.currentContext!`, not the host's `context` (`overlays-and-feedback.md` §11).
- **Modals need the scroll controller.** `showSDGAModal`'s builder receives a `ScrollController`; attach it to a scrollable that wraps the `SDGAModal`, or dragging won't work (exception: `SDGAModal(pinActions: true)` scrolls itself and keeps its actions visible). The sheet handles the keyboard and safe areas itself; don't add `viewInsets` padding.
- **Colors from tokens.** `SDGAColorScheme.of(context).texts.display`, `.backgrounds.card`, `.borders.neutralPrimary`, etc. `SDGAColors.*` is static and ignores dark mode — use only for fixed brand art.
- **Neutral first, color with purpose.** Build screens on neutral surfaces; reserve `primary` for brand/primary actions and semantic colors (`error`/`warning`/`info`/`success`) strictly for their meaning, never decoration. Success green ≠ brand green.
- **Contrast traps.** White small text fails AA on `backgrounds.success` (3.9:1), `backgrounds.warning` (3.5:1) and `backgrounds.secondary` (gold, 2.3:1); `texts.secondaryParagraph` fails on `neutral100` or darker. Details and safe pairs: `design-guidelines.md` §2.
- **Display styles are for headings only**; body, labels and controls use `text*` styles (16 px `textMediumRegular` for reading). The Saudi Font is for national-occasion headings only and isn't bundled.
- **Touch targets ≥ 44 px.** Only `SDGAWidgetSize.large` buttons (the default) reach it; keep `large` for primary actions on touch screens. Likewise keep inputs at `SDGAInputSize.large` (the default 40 px) on phones; `medium` (32 px) is for dense desktop layouts.
- **Let labels wrap.** `Text` labels of buttons and links, and tag and vertical-stepper labels, wrap and grow taller with long or scaled text; don't force `maxLines: 1` or fixed heights on them. Navigation-bar titles are the exception (one line, unscaled), so keep them to one word.
- **Don't restyle SDGA components.** The DGA checklist fails any change to a component's shape, radius, color or spacing; use only the parameters it exposes. On brand or dark surfaces use the widget's on-color variant.
- **Text styles carry no color.** Always `SDGATextStyles.textMediumRegular.copyWith(color: colors.texts.defaultColor)`.
- **Icons: `Icon(SDGAIconsStroke.x)`.** The `sdga_icons` constants are plain `IconData`; use Flutter's `Icon`. Only the `SDGAIconsStroke` and `SDGAIconsSolid` styles exist, with the same names. **Never guess an icon name:** grep `references/icons.md` for the concept (`grep -i "trash" references/icons.md`) and use a name it lists. Icons marked `[RTL]` mirror themselves in Arabic (sdga_icons 1.2+: arrows, chevrons, login/logout, import/export, calls and messages), so don't flip them: no `Transform.flip`, `matchTextDirection` or RTL ternaries.
- **Never import `package:sdga_design_system/src/...`** or use hidden internals (`SDGADatePickerStyles`, `SDGAToggleableStateMixin`, …).
- **Western digits by default.** Every SDGA date picker, date field and Cupertino picker writes 0-9 under any locale, Arabic included, for Gregorian and Hijri alike; opt into ٠-٩ with `useArabicNumerals: true` (`SDGAGregorianCalendarDelegate(useArabicNumerals: true)` as `calendarDelegate`, `HijriCalendarDelegate(useArabicNumerals: true)`, or the flag on `SDGACupertinoDatePicker`/`SDGACupertinoTimerPicker`). Your own `DateFormat` calls and `MaterialLocalizations` date formatters (`formatCompactDate`, `formatMediumDate`, ...) write ٠-٩ under every Arabic locale (flutter_localizations' date symbols); `NumberFormat` and `formatDecimal` write ٠-٩ only under regional locales such as `ar_EG`. **Read-only dates:** a date the user picked, or one shown for a date field (a form's review step, a summary of entered data), is `SDGADateFormat.compact(date)` (Gregorian or Hijri, `dd/MM/yyyy`), so it matches the field; a display-only date (a news item, "updated on") may use the month-name form `const SDGAGregorianCalendarDelegate().formatMediumDate(date, MaterialLocalizations.of(context))` (Western digits); a date with its time is `SDGADateFormat.compactDateTime`. Numbers and percentages: `SDGANumberFormat.decimal`/`.percent`. Details: `dates.md` §12. For typed numbers (national ID, mobile), use `SDGAInputFormatters.digits(maxLength: 10)`, or put `SDGAWesternDigitsFormatter` before `FilteringTextInputFormatter.digitsOnly`. To convert a string, use `SDGAWesternDigitsFormatter.convert(text)`.
- **Names agents get wrong** (these don't exist): `texts.paragraph` (use `texts.primaryParagraph` / `secondaryParagraph`), `SDGAWidgetSize` on `SDGASpinner` (it takes `SDGASpinnerSizes`), `SDGAIcon(...)` (use Flutter's `Icon`), `SDGAAmount.semanticLabel` (it's `semanticsLabelOf`), `tester.pumpSDGA` (pump `SDGATestApp` with `tester.pumpWidget`). Check a name in the component's reference section before using it.
- **Busy buttons: `loading:`.** Don't swap an `SDGAButton` for an `SDGASpinner` while its action runs (the layout jumps and screen readers lose the button); pass `loading: state.isSubmitting` and keep `onPressed` set. It ignores taps, keeps its size, colors and focus, and says "Loading" (`actions-and-display.md` §2).
- **Hijri** (high-risk; read `dates.md` §2 first): pass `calendarDelegate: const HijriCalendarDelegate()` **and** make every date argument a `HijriDateTime`, built with `HijriDateTime.fromHijri(1446, 9, 1)` or `dateTime.toHijri()`. The plain `HijriDateTime(y, m, d)` constructor takes **Gregorian** components, so it's a trap. Results come back typed as `DateTime` but are `HijriDateTime` at runtime; cast them, and call `.toDateTime()` before storing. Dialog month names come from `HijriCalendarDelegate(locale: 'ar')` (default `'en'`), not the app locale.
- **Date pickers need `MaterialLocalizations`** (any `MaterialApp`). For Arabic strings add the global delegates. Hijri formatters treat `'ar'`, `'ar_SA'` and `'ar-EG'` as Arabic.

## Known limitations

Mention the relevant one if a user's bug report matches:

- `DateUtils.dateOnly(h)` and the `DateTime.copyWith` extension, called on a `HijriDateTime` whose static type is `DateTime`, rebuild from the **Hijri** y/m/d (a date in ~1446 CE). Call `.toDateTime()` first, or cast and use `HijriDateTime.copyWith` (Hijri-aware).
- A controlled `SDGADropdownInput` that starts at `value: null` behaves as uncontrolled until it first receives a non-null `value`; after that, `null` clears it.
- Hijri dates outside 1343–1500 AH (1924–2077) use the arithmetic calendar and can differ from official Umm al-Qura dates by a day or two.

## Example: a small form screen

```dart
class ContactPage extends StatefulWidget {
  const ContactPage({super.key});
  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final _formKey = GlobalKey<FormState>();
  bool _agree = false;

  @override
  Widget build(BuildContext context) {
    final colors = SDGAColorScheme.of(context);
    return SDGAScaffold(
      appBar: SDGAAppBar(title: const Text('تواصل معنا')),
      body: Form(
        key: _formKey,
        child: SDGAPageBody(
          actions: [
            SDGAButton(
              onPressed: () => _formKey.currentState!.validate(),
              child: const Text('إرسال'),
            ),
          ],
          children: [
            SDGAPageHeading(
              title: const Text('تواصل معنا'),
              description: const Text('نرد على رسالتك خلال يومي عمل.'),
            ),
            const SizedBox(height: SDGANumbers.spacing3XL),
            Semantics(
              header: true,
              child: Text('بياناتك',
                  style: SDGATextStyles.textLargeSemiBold
                      .copyWith(color: colors.texts.display)),
            ),
            const SizedBox(height: SDGANumbers.spacingLG),
            SDGATextFormField(
              decoration: const SDGAInputDecoration(
                label: SDGALabel('الاسم', required: true),
                hintText: 'كما في الهوية',
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
            ),
            const SizedBox(height: SDGANumbers.spacingXL),
            SDGACheckbox.layout(
              value: _agree,
              labelText: 'أوافق على الشروط',
              onChanged: (v) => setState(() => _agree = v ?? false),
            ),
          ],
        ),
      ),
    );
  }
}
```

Before relying on any constructor in this sketch, confirm the exact parameter names in the reference — this example is a shape, the reference is the source of truth.
