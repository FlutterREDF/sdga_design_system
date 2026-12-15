---
name: sdga-design-system
description: Build Flutter UIs with the `sdga_design_system` package (Saudi Digital Government Authority / DGA design system, `SDGA*` widgets). Use this skill whenever the user is writing, reviewing or fixing Flutter code that imports `package:sdga_design_system`, mentions SDGA, DGA, the Saudi government design system or "منصة/تصميم هيئة الحكومة الرقمية", wants a screen, form, dialog, bottom sheet, date picker (Gregorian or Hijri), app shell or component built "the SDGA way", or asks which SDGA widget to use, even if they don't name the package explicitly but the project's pubspec depends on it.
---

# SDGA Design System (Flutter)

`sdga_design_system` is a Flutter widget library implementing the Saudi DGA design system: ~60 `SDGA*` widgets, a light/dark token theme, IBM Plex Sans Arabic typography, RTL support and a full Hijri calendar. This skill helps you write app code that uses it correctly: right widget, right constructor, theme tokens instead of hard-coded values.

The single import is:

```dart
import 'package:sdga_design_system/sdga_design_system.dart';
// Icons are a separate package (add `sdga_icons` to pubspec):
import 'package:sdga_icons/sdga_icons.dart';
```

## How to use this skill

1. **Make sure the theme is installed** (below). Almost every SDGA widget reads `SDGAColorScheme.of(context)`, so a missing extension is the #1 cause of "Null check operator" crashes.
2. **Pick the widget** from the component map below, then open the matching reference file and read the section for that widget *before* writing code. The references were extracted from source: constructor names, enum values and required params are exact. Don't guess APIs from Material naming; the SDGA APIs differ (e.g. most `title:`/`label:` params take a `Widget`, not a `String`, and button styles are enums like `SDGAButtonStyle.primaryBrand`).
3. **Style with tokens**: colours from `SDGAColorScheme.of(context)`, text from `SDGATextStyles`, spacing/radii from `SDGANumbers`, elevation from `SDGAShadows`. Hard-coded colours break dark mode, which the design system treats as first-class.
4. **Lay out for RTL**: use `EdgeInsetsDirectional`/`AlignmentDirectional`; most users of this package ship Arabic-first apps.
5. If the project itself is the package (editing `lib/src/...`), the same references describe the public contract you must keep stable.

## Setup (once per app)

```dart
MaterialApp(
  theme: ThemeData.light().applySDGATheme(),
  darkTheme: ThemeData.dark().applySDGATheme(),
  // For Arabic/RTL + date pickers:
  localizationsDelegates: const [
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: const [Locale('ar'), Locale('en')],
  home: const HomePage(),
);
```

- `applySDGATheme()` picks light or dark tokens from `ThemeData.brightness`, so always call it on a ThemeData with the right brightness.
- Build `ThemeData` once (field / `static final`), not inline in a frequently-rebuilt `build` — the theme extension has no `==`, so rebuilding it triggers a theme animation each time.
- `SDGATheme.copyWith()` throws `UnimplementedError`; never call it.
- The font is bundled; SDGA widgets use it automatically. To make plain `Text`/Material widgets match, set `fontFamily: 'packages/sdga_design_system/IBMPlexSansArabic'` on ThemeData.

Full details: `references/foundations.md`.

## Component map

| Need | Widget(s) | Reference |
|---|---|---|
| Theme, colours, text styles, spacing, shadows, shared enums | `SDGATheme`, `SDGAColorScheme`, `SDGAColors`, `SDGATextStyles`, `SDGANumbers`, `SDGAShadows`, `SDGAWidgetSize/Style/Color`, `SDGAAlertType` | `foundations.md` |
| Buttons, links, generic tappable | `SDGAButton` (+ `.destructive`, `.icon`, `.fab`, `.close` …), `SDGALink`, `SDGAAction` | `actions-and-display.md` |
| Tags, badges, avatars, icons, spinner | `SDGATag`, `SDGABadge`, `SDGAAvatar`, `SDGAAvatarGroup`, `SDGAFeaturedIcon`, `SDGAFeedbackIcon`, `SDGASpinner` | `actions-and-display.md` |
| Content containers | `SDGACard`, `SDGAAccordionList`, `SDGABanner`, `SDGAContentSwitcher`, `SDGAPagination`, `SDGADivider`, `SDGAScaffold` | `actions-and-display.md` |
| Text / form inputs | `SDGATextField`, `SDGATextFormField`, `SDGADropdownInput`, `SDGAAutocomplete`, `SDGAFileInput`, `SDGARatingBar` | `forms.md` |
| Checkbox / radio / switch and list tiles | `SDGACheckbox`, `SDGARadio`, `SDGASwitch`, `SDGAListTile`, `SDGACheckboxListTile`, `SDGARadioListTile`, `SDGASwitchListTile` | `forms.md` |
| App shell & navigation | `SDGAAppBar`, `SDGADrawer`, `SDGANavigationBar`, `SDGATabBar`, `SDGAStepper` | `navigation.md` |
| Menus & tooltips | `SDGAMenu`, `SDGATooltip` | `navigation.md` |
| Dialogs, bottom-sheet modals, alerts, toasts | `showSDGADialog` + `SDGAAlertDialog`/`SDGAContentDialog`/`SDGASimpleDialog`, `showSDGAModal` + `SDGAModal`, `SDGAInlineAlert`, `SDGANotificationToast` | `overlays-and-feedback.md` |
| Dates (Gregorian & Hijri) | `showSDGADatePicker`, `showSDGADateRangePicker`, `SDGACalendarDatePicker`, `SDGAYearPicker`, `SDGACupertinoDatePicker`, `SDGACupertinoTimerPicker`, `SDGAInputDatePickerFormField`, `HijriDateTime`, `HijriCalendarDelegate`, `HijriDateFormat` | `dates.md` |

All reference files live in `references/` next to this file. Each has a table of contents; read only the sections you need.

## Rules that prevent most mistakes

- **Prefer an SDGA widget over its Material equivalent** whenever one exists (`SDGAButton` not `ElevatedButton`, `SDGATextFormField` not `TextFormField`, `showSDGADialog` not `showDialog`). Mixing them gives an inconsistent look and loses the design system's states (focus rings, disabled colours, dark mode).
- **Widgets, not strings.** `title: const Text('…')`, `child: const Text('…')`. Check the reference when unsure; a few params (e.g. `labelText`, `helperText` on toggleable `.layout` constructors) do take strings.
- **Text inputs are configured through `decoration: SDGAInputDecoration(...)`** (label via `SDGALabel('…', required: true)`, `hintText`, `helperText`, `errorText`), not top-level params. Only `SDGATextFormField` is a `FormField`; to validate a dropdown or checkbox, wrap it in `FormField<T>` (recipe in `forms.md` §17).
- **Text fields and toggleables need a `Material` ancestor** (any `Scaffold`/`SDGAScaffold` is enough).
- **Disabled = null callback.** Like Material, passing `onPressed: null` / `onChanged: null` renders the disabled state.
- **Stateless controls are controlled.** `SDGAContentSwitcher`, `SDGAPagination`, toggleables etc. don't hold selection; update your state in the callback and pass the new value back.
- **Bounded width.** `SDGAPagination` and `SDGAAvatarGroup` need bounded width (wrap in `Expanded`/`SizedBox` inside a `Row`); `SDGAAvatarGroup` throws on an empty list.
- **Modals need the scroll controller.** `showSDGAModal`'s builder receives a `ScrollController`; attach it to a scrollable that wraps the `SDGAModal`, or dragging won't work.
- **Colours from tokens.** `SDGAColorScheme.of(context).texts.display`, `.backgrounds.card`, `.borders.neutralPrimary`, etc. `SDGAColors.*` is static and ignores dark mode — use only for fixed brand art.
- **Text styles carry no colour.** Always `SDGATextStyles.textMediumRegular.copyWith(color: colors.texts.defaultColor)`.
- **Never import `package:sdga_design_system/src/...`** or use hidden internals (`SDGADatePickerStyles`, `SDGAToggleableStateMixin`, …).
- **Hijri** (high-risk; read `dates.md` §2 first): pass `calendarDelegate: const HijriCalendarDelegate()` **and** make every date argument a `HijriDateTime`, built with `HijriDateTime.fromHijri(1446, 9, 1)` or `dateTime.toHijri()`. The plain `HijriDateTime(y, m, d)` constructor takes **Gregorian** components, so it's a trap. Typed ranges need `DateTimeRange<HijriDateTime>(...)`. Results come back typed as `DateTime` but are `HijriDateTime` at runtime; cast them, and call `.toDateTime()` before storing.
- **Date pickers need `MaterialLocalizations`** (any `MaterialApp`). For Arabic strings add the global delegates; `HijriDateFormat` treats only exactly `'ar'` as Arabic (`'ar_SA'` falls back to English).

## Known issues in v1.1.0 (work around them)

These are confirmed library bugs. Code you write should avoid triggering them, and you should mention the relevant one if a user's bug report matches:

- `SDGADropdownInput`: setting `value` back to `null` does not clear the shown selection. To reset it, give the field a new `Key`.
- `SDGAMenu.builder` throws with its default constraints. Pass a tight width, e.g. `constraints: BoxConstraints.tightFor(width: 240)`, or use the default `SDGAMenu` constructor.
- `SDGATabBar` doesn't check `TabController.length` against `tabs.length`. Keep them equal yourself.
- `SDGACheckbox.layout` with `size: small/extraSmall` **and** `alertMessage` asserts. Use the medium size when you need an alert row.
- A Hijri range returned by `showSDGADateRangePicker` can't be passed back as `initialDateRange`. Rebuild it as `DateTimeRange<HijriDateTime>(start: r.start as HijriDateTime, end: r.end as HijriDateTime)`.
- With `HijriCalendarDelegate(useArabicNumerals: true)`, the picker's text-input mode can't parse its own output. Use `initialEntryMode: DatePickerEntryMode.calendarOnly` with Arabic numerals.
- `showSDGAModal` doesn't move above the keyboard. If the modal has text inputs, wrap the content in `Padding(padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom))`.
- A `GlobalKey<ScaffoldState>` on `SDGAScaffold` returns null. Use `Scaffold.of(context)` from a descendant `Builder`.
- The README's Hijri example and several dartdoc examples don't compile, or use the Gregorian `HijriDateTime(y, m, d)` constructor. Trust the reference files over the dartdoc.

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
