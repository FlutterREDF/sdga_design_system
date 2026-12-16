---
name: sdga-design-system
description: Build Flutter UIs with the `sdga_design_system` package (Saudi Digital Government Authority / DGA design system, `SDGA*` widgets). Use this skill whenever the user is writing, reviewing or fixing Flutter code that imports `package:sdga_design_system`, mentions SDGA, DGA, the Saudi government design system or "منصة/تصميم هيئة الحكومة الرقمية", wants a screen, form, dialog, bottom sheet, date picker (Gregorian or Hijri), app shell, filters, chips, toasts, carousels, sliders, number inputs, loading skeletons/progress or another component built "the SDGA way", asks which SDGA widget to use, or asks a design question the DGA foundations answer (which colour/text style/spacing/shadow to use, accessible contrast, touch targets, breakpoints, icon sizes, when to use the Saudi Font), or wants a screen or app checked against the DGA assessment checklist / Platforms Code compliance ("will this pass DGA?", قائمة التحقق), even if they don't name the package explicitly but the project's pubspec depends on it.
---

# SDGA Design System (Flutter)

`sdga_design_system` is a Flutter widget library implementing the Saudi DGA design system: ~80 `SDGA*` widgets, a light/dark token theme, IBM Plex Sans Arabic typography, RTL support and a full Hijri calendar. This skill helps you write app code that uses it correctly: right widget, right constructor, theme tokens instead of hard-coded values.

The single import is:

```dart
import 'package:sdga_design_system/sdga_design_system.dart';
// Icons are a separate package (add `sdga_icons: ^1.0.0` to pubspec):
import 'package:sdga_icons/sdga_icons.dart';
```

## How to use this skill

1. **Make sure the theme is installed** (below). Almost every SDGA widget reads `SDGAColorScheme.of(context)`, so a missing extension is the #1 cause of "Null check operator" crashes.
2. **Pick the widget** from the component map below, then open the matching reference file and read the section for that widget *before* writing code. The references were extracted from source: constructor names, enum values and required params are exact. Don't guess APIs from Material naming; the SDGA APIs differ (e.g. most `title:`/`label:` params take a `Widget`, not a `String`, and button styles are enums like `SDGAButtonStyle.primaryBrand`).
3. **Style with tokens**: colours from `SDGAColorScheme.of(context)`, text from `SDGATextStyles`, spacing/radii from `SDGANumbers`, elevation from `SDGAShadows`. Hard-coded colours break dark mode, which the design system treats as first-class. To decide *which* token fits (and whether a pair passes contrast), read `references/design-guidelines.md`, which restates the DGA foundations in token terms.
4. **Lay out for RTL**: use `EdgeInsetsDirectional`/`AlignmentDirectional`; most users of this package ship Arabic-first apps.
5. **For DGA compliance reviews**, walk `references/dga-compliance.md` (all 56 checklist criteria mapped to SDGA widgets and tokens) and report pass/fail per criterion with `file:line` evidence.
6. If the project itself is the package (editing `lib/src/...`), the same references describe the public contract you must keep stable.

## Setup (once per app)

```dart
MaterialApp(
  theme: ThemeData.light().applySDGATheme(),
  darkTheme: ThemeData.dark().applySDGATheme(),
  // For Arabic/RTL + date pickers:
  localizationsDelegates: const [
    SDGALocalizations.delegate,          // optional: package texts (en/ar) work without it
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: const [Locale('ar'), Locale('en')],
  home: const HomePage(),
);
```

- `applySDGATheme()` picks light or dark tokens from `ThemeData.brightness`, so always call it on a ThemeData with the right brightness.
- Minimum SDK: Flutter 3.41.0 / Dart 3.11.0 (`flutter: ">=3.41.0"`, `sdk: ">=3.11.0 <4.0.0"`).
- `SDGATheme` and `SDGAColorScheme` have value equality, so an inline `applySDGATheme()` doesn't re-animate the theme on rebuild; building `ThemeData` once is still cheaper. `SDGATheme.copyWith({colorScheme})` returns a new `SDGATheme`.
- The widgets' own default texts (button labels such as "Apply", accessibility labels such as "Slide 2 of 5") come from `SDGALocalizations` in English or Arabic, following the locale, with or without the delegate. Override them per widget with its parameter, or app-wide by subclassing `SDGALocalizationsAr`/`SDGALocalizationsEn` (foundations.md §2.3). Don't hard-code English defaults in an Arabic app.
- The font is bundled; SDGA widgets use it automatically. To make plain `Text`/Material widgets match, set `fontFamily: 'packages/sdga_design_system/IBMPlexSansArabic'` on ThemeData.

Full details: `references/foundations.md`.

## Component map

| Need | Widget(s) | Reference |
|---|---|---|
| Theme, colours, text styles, spacing, shadows, shared enums | `SDGATheme`, `SDGAColorScheme`, `SDGAColors`, `SDGATextStyles`, `SDGANumbers`, `SDGAShadows`, `SDGAWidgetSize/Style/Color`, `SDGAAlertType` | `foundations.md` |
| Design decisions: colour roles, contrast pairs, type hierarchy, spacing/containers/breakpoints, icon sizes, elevation, accessibility checklist | DGA foundations mapped to the tokens above | `design-guidelines.md` |
| DGA assessment checklist (56 criteria), review procedure, scoring | Compliance mapping | `dga-compliance.md` |
| Buttons, links, generic tappable | `SDGAButton` (+ `.destructive`, `.icon`, `.fab`, `.close` …), `SDGALink`, `SDGAAction` | `actions-and-display.md` |
| Tags, chips, badges, avatars, icons | `SDGATag`, `SDGAChip`, `SDGABadge`, `SDGAAvatar`, `SDGAAvatarGroup`, `SDGAFeaturedIcon`, `SDGAFeedbackIcon` | `actions-and-display.md` |
| Loading and progress | `SDGASpinner`, `SDGAProgressBar`, `SDGACircularProgressBar`, `SDGASkeleton` (+ `SDGASkeletonBox`/`Circle`/`Line`) | `actions-and-display.md` |
| Content containers | `SDGACard`, `SDGAAccordionList`, `SDGABanner`, `SDGAContentSwitcher`, `SDGAPagination`, `SDGACarousel`, `SDGADivider`, `SDGAScaffold` | `actions-and-display.md` |
| Text / form inputs | `SDGATextField`, `SDGATextFormField`, `SDGADropdownInput`, `SDGAAutocomplete`, `SDGAFileInput`, `SDGARatingBar`, `SDGASlider`, `SDGARangeSlider`, `SDGANumberInput`, `SDGANumberFormField` | `forms.md` |
| Filters for lists and search results | `showSDGAFilterPanel`, `SDGAFilterPanel`, `SDGAFilterSection`, `SDGAFilterButton`, `SDGAFilterBar` | `filtration.md` |
| Checkbox / radio / switch and list tiles | `SDGACheckbox`, `SDGARadio` (inside Flutter's `RadioGroup<T>`), `SDGASwitch`, `SDGAListTile`, `SDGACheckboxListTile`, `SDGARadioListTile`, `SDGASwitchListTile` | `forms.md` |
| App shell & navigation | `SDGAAppBar`, `SDGADrawer`, `SDGANavigationBar`, `SDGATabBar`, `SDGAStepper`, `SDGARadialStepper` | `navigation.md` |
| Menus & tooltips | `SDGAMenu`, `SDGATooltip` | `navigation.md` |
| Dialogs, bottom-sheet modals, alerts, toasts | `showSDGADialog` + `SDGAAlertDialog`/`SDGAContentDialog`/`SDGASimpleDialog`, `showSDGAModal` + `SDGAModal`, `SDGAInlineAlert`, `showSDGANotificationToast` + `SDGANotificationToast`, `showSDGABanner` | `overlays-and-feedback.md` |
| Dates (Gregorian & Hijri) | `showSDGADatePicker`, `showSDGADateRangePicker`, `SDGACalendarDatePicker`, `SDGAYearPicker`, `SDGACupertinoDatePicker`, `SDGACupertinoTimerPicker`, `SDGAInputDatePickerFormField`, `HijriDateTime`, `HijriCalendarDelegate`, `HijriDateFormat` | `dates.md` |

All reference files live in `references/` next to this file. Each has a table of contents; read only the sections you need.

Many widget sections end with a **DGA usage** block: when to use the widget, variant choice, wording and accessibility, taken from the DGA website guidelines and assessment checklist. Those sources describe the DGA **desktop/web** Figma kit, while the package's widgets were designed from the **mobile** kit. When a DGA rule conflicts with how an SDGA widget renders or what it exposes (sizes, hover, a desktop-only variant), the widget is the reference: don't restyle it to match the website. "Not exposed by the package" means don't invent that API, not that the widget is wrong.

## Rules that prevent most mistakes

- **Prefer an SDGA widget over its Material equivalent** whenever one exists (`SDGAButton` not `ElevatedButton`, `SDGATextFormField` not `TextFormField`, `showSDGADialog` not `showDialog`, `showSDGANotificationToast` not `showSnackBar`, `SDGAChip` not `FilterChip`, `SDGASlider` not `Slider`, `SDGAProgressBar` not `LinearProgressIndicator`). Mixing them gives an inconsistent look and loses the design system's states (focus rings, disabled colours, dark mode).
- **Widgets, not strings.** `title: const Text('…')`, `child: const Text('…')`. Check the reference when unsure; a few params (e.g. `labelText`, `helperText` on toggleable `.layout` constructors) do take strings.
- **Text inputs are configured through `decoration: SDGAInputDecoration(...)`** (label via `SDGALabel('…', required: true)`, `hintText`, `helperText`, `errorText`), not top-level params. Only `SDGATextFormField` is a `FormField`; to validate a dropdown or checkbox, wrap it in `FormField<T>` (recipe in `forms.md` §17).
- **Text fields and toggleables need a `Material` ancestor** (any `Scaffold`/`SDGAScaffold` is enough).
- **Disabled = null callback.** Like Material, passing `onPressed: null` / `onChanged: null` renders the disabled state. Radios are the exception: disable one with `enabled: false`.
- **Radios go in a `RadioGroup<T>`.** Wrap `SDGARadio`/`SDGARadioListTile` in Flutter's `RadioGroup<T>(groupValue:, onChanged:, child:)`; it gives arrow-key navigation and radio-group semantics. `groupValue`/`onChanged` on the radio widgets are deprecated since 1.2.0, so never write them in new code (`forms.md` §12).
- **Stateless controls are controlled.** `SDGAContentSwitcher`, `SDGAPagination`, toggleables etc. don't hold selection; update your state in the callback and pass the new value back.
- **Bounded width.** A horizontal `SDGATabBar`, `SDGAInlineAlert`, an inline `SDGANotificationToast`, `SDGAContentSwitcher(scrollable: false)`, `SDGAProgressBar`, `SDGASlider`/`SDGARangeSlider` and `SDGANumberInput` need bounded width (wrap in `Expanded` inside a `Row`). `SDGACarousel` needs a bounded height or `height:`. `SDGAPagination` and `SDGAAvatarGroup` cope with unbounded width.
- **Toasts: `showSDGANotificationToast(context:, toast: SDGANotificationToast(...))`.** It queues, places, times and dismisses the toast; don't build an `OverlayEntry`/`Timer` or use `SnackBar`. Actions don't close it: call the returned controller's `close()`.
- **Modals need the scroll controller.** `showSDGAModal`'s builder receives a `ScrollController`; attach it to a scrollable that wraps the `SDGAModal`, or dragging won't work (exception: `SDGAModal(pinActions: true)` scrolls itself and keeps its actions visible). The sheet handles the keyboard and safe areas itself; don't add `viewInsets` padding.
- **Colours from tokens.** `SDGAColorScheme.of(context).texts.display`, `.backgrounds.card`, `.borders.neutralPrimary`, etc. `SDGAColors.*` is static and ignores dark mode — use only for fixed brand art.
- **Neutral first, colour with purpose.** Build screens on neutral surfaces; reserve `primary` for brand/primary actions and semantic colours (`error`/`warning`/`info`/`success`) strictly for their meaning, never decoration. Success green ≠ brand green.
- **Contrast traps.** White small text fails AA on `backgrounds.success` (3.9:1), `backgrounds.warning` (3.5:1) and `backgrounds.secondary` (gold, 2.3:1); `texts.secondaryParagraph` fails on `neutral100` or darker. Details and safe pairs: `design-guidelines.md` §2.
- **Display styles are for headings only**; body, labels and controls use `text*` styles (16 px `textMediumRegular` for reading). The Saudi Font is for national-occasion headings only and isn't bundled.
- **Touch targets ≥ 44 px.** Only `SDGAWidgetSize.large` buttons (the default) reach it; keep `large` for primary actions on touch screens. Likewise keep inputs at `SDGAInputSize.large` (the default 40 px) on phones; `medium` (32 px) is for dense desktop layouts.
- **Let labels wrap.** `Text` labels of buttons and links, and tag and vertical-stepper labels, wrap and grow taller with long or scaled text; don't force `maxLines: 1` or fixed heights on them. Navigation-bar titles are the exception (one line, unscaled), so keep them to one word.
- **Don't restyle SDGA components.** The DGA checklist fails any change to a component's shape, radius, colour or spacing; use only the parameters it exposes. On brand or dark surfaces use the widget's on-colour variant.
- **Text styles carry no colour.** Always `SDGATextStyles.textMediumRegular.copyWith(color: colors.texts.defaultColor)`.
- **Icons: `Icon(SDGAIconsStroke.x)`.** With `sdga_icons` ^1.0.0 the constants are plain `IconData`; use Flutter's `Icon`. Only the `SDGAIconsStroke` and `SDGAIconsSolid` styles exist.
- **Never import `package:sdga_design_system/src/...`** or use hidden internals (`SDGADatePickerStyles`, `SDGAToggleableStateMixin`, …).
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
        child: ListView(
          padding: const EdgeInsetsDirectional.all(SDGANumbers.spacingXL),
          children: [
            Text('بياناتك',
                style: SDGATextStyles.textLargeSemiBold
                    .copyWith(color: colors.texts.display)),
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
            const SizedBox(height: SDGANumbers.spacing3XL),
            SDGAButton(
              onPressed: () => _formKey.currentState!.validate(),
              child: const Text('إرسال'),
            ),
          ],
        ),
      ),
    );
  }
}
```

Before relying on any constructor in this sketch, confirm the exact parameter names in the reference — this example is a shape, the reference is the source of truth.
