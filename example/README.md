# SDGA design system example

The showcase of `sdga_design_system`: every component and the theme
foundations (colors, typography, shadows, icons), with live options, in
English and Arabic, light and dark mode, and up to 200% text size.

```sh
flutter run            # the app
flutter test           # every page, at phone and desktop size, en/ar, light/dark, 2x text
```

## Layout

- `lib/main.dart`: `MainApp` (theme, locale, text scale, localization
  delegates). `MainApp(initialPage: 'chips')` opens a page directly, handy
  while working on a widget.
- `lib/app/`: the shell.
  - `catalog.dart`: **the list of pages** (`catalog`), grouped by
    `CatalogGroup`. The navigation, the home page and the tests are built
    from it.
  - `home_page.dart`: app bar with the language, text size and theme
    buttons; the navigation is a drawer below 1024px and a side bar above.
  - `catalog_view.dart`: the home page (search and group filters).
  - `labels.dart`: `context.l10n` and localized labels of shared enums.
- `lib/components/`: one page per component, on `BaseComponentsPage`
  (preview plus properties: a side panel from 720px, a bottom sheet below).
  `PreviewFrame` shows screen-level widgets (app bar, drawer, navigation
  bar) in their own phone-sized `Scaffold`.
- `lib/foundations/`: colors, typography, shadows and icons. The token
  lists (`color_tokens.dart`, `text_style_tokens.dart`) are generated from
  the theme files; regenerate them when tokens are added.
- `lib/l10n/`: `app_en.arb` and `app_ar.arb`.

## Adding a page

1. Create `lib/components/<name>_page.dart` with a `BaseComponentsPage`
   subclass: `buildContent()` is the preview, `buildProperties()` the
   controls (`buildSelectionProperty`, `buildSwitchProperty`,
   `buildSliderProperty`, `buildPropertySection`, `buildFocusProperty`).
   Override `wrapWithFill => false` when the content can be taller than the
   window.
2. Export it from `lib/components/components.dart`.
3. Add a `CatalogEntry` to `catalog` in `lib/app/catalog.dart`.
4. Add `page<Name>Title` and `page<Name>Description` to both ARB files.

The tests pick the page up automatically.

## Strings

Every visible string lives in `lib/l10n/app_en.arb` and `app_ar.arb`
(Arabic is written for Arabic readers, not translated word for word):

- `app*`, `nav*`, `catalog*`, `settings*`, `properties*`: the app shell.
- `group*`, `page<Name>Title`, `page<Name>Description`: the catalog.
- `prop*` and `opt*`: property names and option labels shared by pages
  (`labels.dart` maps the package's enums to them).
- `city*`, `demoPerson*`, `ok`, `cancel`, ...: shared demo content.
- `<page>*`, e.g. `chipsBehavior`: strings of one page.

`flutter run` and `flutter test` regenerate `lib/l10n/app_localizations*.dart`
(`generate: true`); run `flutter gen-l10n` to do it by hand.

Page content follows the app's direction. Where a demo is about direction on
purpose, it uses `buildDirectionalDemo`, which labels it.
