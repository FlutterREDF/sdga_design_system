# sdga_design_system

This package provides a comprehensive set of UI components and design principles that adhere to the Saudi Digital Government Authority (SDGA) design guidelines. By leveraging this design system, developers can create consistent, user-friendly, and visually appealing interfaces with full support for both Gregorian and Hijri calendars.

## Screenshots

![Screenshot Catalog](/screens/screenshot_home.png)
![Screenshot Cards](/screens/screenshot_cards.png)
![Screenshot Text Input](/screens/screenshot_text_input.png)

## Installation

Requires Flutter 3.50.2 or newer (Dart 3.14). The package is built on [`material_ui`](https://pub.dev/packages/material_ui) and [`cupertino_ui`](https://pub.dev/packages/cupertino_ui); version 1.x supports Flutter 3.41 with `package:flutter/material.dart`.

In the `dependencies:` section of your `pubspec.yaml`, add:

```yaml
dependencies:
  sdga_design_system: ^2.0.0
  material_ui: ^1.14.0
  sdga_icons: ^1.2.0
```

Then, in your main app code, you need to apply the  `SDGATheme` as an extension to the `ThemeData` using the `ThemeData.copyWith` method

```dart
return MaterialApp(
  theme: ThemeData.light().copyWith(extensions: [SDGATheme.light()]),
  darkTheme: ThemeData.dark().copyWith(extensions: [SDGATheme.dark()]),
  Other MaterialApp properties...
);
```

Or using the extension method `applySDGATheme()`
```dart
return MaterialApp(
  theme: ThemeData.light().applySDGATheme(),
  darkTheme: ThemeData.dark().applySDGATheme(),
  Other MaterialApp properties...
);
```

#### `material_ui`, not `material.dart`

Flutter 3.50 moved Material into the separate `material_ui` package and Cupertino into `cupertino_ui`, and deprecated `package:flutter/material.dart` and `package:flutter/cupertino.dart`. This package is built on `material_ui`, whose `MaterialApp`, `Theme`, `ThemeData`, `Material` and `MaterialLocalizations` are different classes from `material.dart`'s, so **your app must use `material_ui` too**:

```yaml
dependencies:
  material_ui: ^1.14.0
  cupertino_ui: ^1.1.8 # if you use Cupertino widgets or localizations
```

```dart
import 'package:material_ui/material_ui.dart'; // not package:flutter/material.dart
```

`dart fix --apply` rewrites the old imports for you once you remove the `deprecated_member_use` ignores that 1.x asked for (an ignored warning isn't fixed). If an app mixes the two, `applySDGATheme()` won't compile on a `material.dart` `ThemeData`, SDGA widgets throw a theme error under a `material.dart` `MaterialApp`, and `material.dart` widgets ignore the app's theme.

Take the localizations from `material_ui` too: `...GlobalMaterialLocalizations.delegates` (material_ui's) has the Material, Cupertino and widgets delegates in one list, so you no longer need to import `flutter_localizations`. Its own `GlobalMaterialLocalizations` and `GlobalCupertinoLocalizations` are deprecated and feed `material.dart` only, so SDGA widgets don't see them, and after `dart fix` an import of `flutter_localizations` makes those names ambiguous with material_ui's: remove the import. With `material_ui` in `pubspec.yaml`, `flutter gen-l10n` (Flutter 3.50.2 and later, which this package requires) writes material_ui's delegates into `AppLocalizations.localizationsDelegates`, so spread that list and remove `flutter_localizations` from `pubspec.yaml`. Run `flutter gen-l10n` again after adding `material_ui`, and check that the generated file imports `package:material_ui/material_ui.dart`.

`material_ui` exports no `GlobalWidgetsLocalizations` or `GlobalCupertinoLocalizations`: replace all three usual delegates (`GlobalMaterialLocalizations.delegate`, `GlobalWidgetsLocalizations.delegate`, `GlobalCupertinoLocalizations.delegate`) with the one spread, which also gives right-to-left layout for Arabic.

Add `cupertino_ui: ^1.1.8` and import `package:cupertino_ui/cupertino_ui.dart` when the app uses Cupertino widgets, or sets `mode:` on `SDGACupertinoDatePicker` / `SDGACupertinoTimerPicker` (their `CupertinoDatePickerMode` and `CupertinoTimerPickerMode` come from `cupertino_ui`).

In widget tests, `flutter_test`'s `isInCard` / `isNotInCard` still look for `material.dart`'s `Card`, so they never match `material_ui` or SDGA cards; `find.byTooltip` works.

### Icons
The DGA icons live in the separate [sdga_icons](https://pub.dev/packages/sdga_icons) package, which this package uses for its own default icons. To use them in your app, add `sdga_icons: ^1.2.0` to your dependencies. The constants are plain `IconData`, so use them with Flutter's `Icon` widget:

```dart
import 'package:sdga_icons/sdga_icons.dart';

SDGAButton.icon(
  icon: Icon(SDGAIconsStroke.add01),
  onPressed: () {},
)
```

Only the `SDGAIconsStroke` and `SDGAIconsSolid` styles exist. Directional icons (arrows, chevrons, undo/redo, send, …) mirror in right-to-left text on their own since sdga_icons 1.1.0, so use `arrowLeft01` for back in both languages and don't flip it yourself. `SDGAIcon` was removed in sdga_icons 1.0.0; see its [migration guide](https://pub.dev/packages/sdga_icons#migrating-from-0x).


## Key Features

### Widgets
The design system provides a vast range of widgets, prefixed with SDGA. These include:

-  **Actions**: `SDGAButton`, `SDGALink`, `SDGAChip`, `SDGAAction`.
-  **Content Display**: `SDGAAccordionList`, `SDGACard`, `SDGACarousel`, `SDGACarouselIndicator`, `SDGACarouselArrow`, `SDGAListTile`, `SDGACheckboxListTile`, `SDGARadioListTile`, `SDGASwitchListTile`.
-  **Data Display**: `SDGAAvatar`, `SDGAAvatarGroup`, `SDGAContentSwitcher`, `SDGADivider`, `SDGAVerticalDivider`, `SDGADescriptionList`, `SDGADescriptionItem`, `SDGAAmount` (with the Saudi Riyal sign), `SDGALtrText`.
-  **Date Pickers**: `SDGACalendarDatePicker`, `SDGAYearPicker`, `SDGACupertinoDatePicker`, `SDGACupertinoTimerPicker`, `SDGADatePickerFormField`, `SDGAInputDatePickerFormField`.
-  **Dialogs**: `SDGADialog`, `SDGAAlertDialog`, `SDGASimpleDialog`, `SDGAContentDialog`.
-  **Feedback**: `SDGAModal`, `SDGANotificationToast`, `SDGARatingBar`, `SDGATooltip`, `SDGAInlineAlert`, `SDGAEmptyState`, `SDGARatingSheet` (with `showSDGARatingSheet()`), `SDGAMessenger` (an app-wide host for toasts and banners).
-  **Forms**: `SDGACheckbox`, `SDGARadio`, `SDGASwitch`, `SDGAFileInput`, `SDGATextField`, `SDGATextFormField`, `SDGANumberInput`, `SDGANumberFormField`, `SDGAOtpInput`, `SDGAOtpFormField`, `SDGAOtpResend`, `SDGASaudiMobileFormField`, `SDGASaudiIbanFormField`, `SDGARiyalAffix`, `SDGADropdownInput`, `SDGADropdownFormField`, `SDGAMultiselectDropdownFormField`, `SDGACheckboxFormField`, `SDGACheckboxGroupFormField`, `SDGARadioGroupFormField`, `SDGAFileInputFormField`, `SDGAWesternDigitsFormatter`, `SDGAAutocomplete`, `SDGASlider`, `SDGARangeSlider`, `SDGAFilterPanel`, `SDGAFilterSection`, `SDGAFilterBar`, `SDGAFilterButton`.
-  **Navigation**: `SDGADrawer`, `SDGAMenu`, `SDGAPagination`, `SDGATabBar`, `SDGAAppBar`, `SDGANavigationBar`, `SDGAStepper`, `SDGARadialStepper`.
-  **Loading Indicators**: `SDGASpinner`, `SDGAProgressBar`, `SDGACircularProgressBar`, `SDGASkeleton`, `SDGASkeletonBox`, `SDGASkeletonCircle`, `SDGASkeletonLine`.
-  **Layout**: `SDGAScaffold`, `SDGAPageBody`, `SDGAPageWidth`, `SDGAPageHeading`, `SDGASectionHeading`, `SDGAListGroup`, `SDGABottomActionBar`, `SDGAPlaceholder`.
-  **Other Elements**: `SDGATag`, `SDGABadge`, `SDGABanner` (the DGA "Notification").

### Utilities
Helper functions for showing dialogs, modals, and pickers:

-  `showSDGADialog()` - Display SDGA-styled dialogs
-  `showSDGAModal()` - Display SDGA-styled bottom sheet modals
-  `showSDGANotificationToast()` - Show an `SDGANotificationToast` over the app: queued one at a time, placed by screen width (at the bottom below 600px, in the bottom-end corner on wider screens), auto-closing with pause on hover/focus and screen-reader support
-  `showSDGABanner()` - Show an `SDGABanner` over the top of the screen, below the status bar: queued one at a time, auto-closing with a bottom line that counts down, pausing on hover/focus, and screen-reader support
-  `showSDGADatePicker()` - Display date picker dialog (supports Gregorian and Hijri)
-  `showSDGADateRangePicker()` - Display date range picker dialog (supports Gregorian and Hijri)

### Colors
The design system provides a light and dark palette of colors that adhere to the SDGA brand guidelines. These colors are designed to be accessible and visually appealing, ensuring a consistent look and feel across all applications.

You can access these colors using `SDGAColors` or using `SDGAColorScheme.of(context)` for the light/dark version

### Styles
The design system defines a set of styles that govern typography, spacing, and layout. These styles ensure consistency and readability across different screen sizes and devices.

 * Typography: Access font families, sizes, and line heights via  `SDGATextStyles` for headings, body text, etc.
 * Spacing: Managed through `SDGANumbers` to ensure consistency in layouts across different devices and screen sizes.


### Shadows
Predefined shadow styles can be used for UI elements like cards and menus, accessible via `SDGAShadows`.

### Hijri Calendar Support
The design system includes comprehensive Hijri (Islamic) calendar support.

- **`HijriDateTime`**: A complete implementation of the Hijri calendar system with seamless conversion to and from Gregorian dates.
- **`HijriCalendarDelegate`**: A calendar delegate that enables Hijri calendar mode in date picker components.
- **`HijriDateFormat`**: Formatting utilities for displaying Hijri dates in various formats and locales.
- **`toHijri()` extension**: Convert any `DateTime` to `HijriDateTime` easily using the extension method.

All date picker widgets (`SDGACalendarDatePicker`, `SDGAYearPicker`, `showSDGADatePicker`, `showSDGADateRangePicker`) support both Gregorian and Hijri calendars. To enable Hijri mode, pass `HijriDateTime` instances instead of `DateTime` and include a `HijriCalendarDelegate`.


### Localizations
The widgets' default texts (for example the number input's "Increase" / "Decrease" labels, the filter panel's "Apply" / "Clear" buttons and the carousel's "Slide 2 of 5" label) come from `SDGALocalizations`, which ships English and Arabic. It needs no setup: without the delegate, Arabic texts are used when the app's locale is Arabic and English texts otherwise. Texts that Flutter's `MaterialLocalizations` already has (such as the "Delete" tooltip or the pagination's "Next page" label) come from there.

To load the texts through Flutter's localizations like the Material ones, add the delegate:

```dart
import 'package:material_ui/material_ui.dart';

MaterialApp(
  localizationsDelegates: const [
    SDGALocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates, // Material, Cupertino and widgets
  ],
  supportedLocales: const [Locale('en'), Locale('ar')],
)
```

With gen-l10n, list `SDGALocalizations.delegate` and `...AppLocalizations.localizationsDelegates` instead: the generated list already holds your strings and material_ui's delegates.

To change some texts or add a language, extend `SDGALocalizationsEn`, `SDGALocalizationsAr` or `SDGALocalizations` and list your own `LocalizationsDelegate<SDGALocalizations>` before `SDGALocalizations.delegate`. A widget's own parameter (such as `increaseButtonLabel`) still takes precedence.

## Usage
After installing and configuring the SDGATheme, you can start using the SDGA UI components in your Flutter app. Below are a few examples demonstrating the usage of different widgets:

**Example 1: Using SDGA Button**
```dart
// Regular button
SDGAButton(
  style: SDGAButtonStyle.primaryBrand,
  onPressed: () {
    // Handle button press
  },
  child: Text('Click me'),
)
// Destructive button
SDGAButton.destructive(
  style: SDGADestructiveButtonStyle.primary,
  onPressed: () {
    // Handle destructive action
  },
  child: Text('Delete'),
)
// Icon button
SDGAButton.icon(
  icon: Icon(SDGAIconsStroke.add01),
  onPressed: () {
    // Handle icon button press
  },
)
// Floating action button
SDGAButton.fab(
  style: SDGAFabButtonStyle.primaryBrand,
  icon: Icon(SDGAIconsStroke.camera01),
  onPressed: () {
    // Handle FAB press
  },
)
// Close button
SDGAButton.close(
  onPressed: () {
    // Handle close button press
  },
)
```

**Example 2: Using SDGA Card**
  ```dart
  SDGACard(
    title: Text('Card Title'),
    padChildHorizontally: false,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 24,
          child: ListView.separated(
            padding: const EdgeInsetsDirectional.only(
              start: SDGANumbers.spacingXL,
            ),
            scrollDirection: Axis.horizontal,
            itemCount: 3,
            itemBuilder: (context, index) => SDGATag(
              size: SDGATagSize.small,
              label: Text('Label $index'),
            ),
            separatorBuilder: (context, index) =>
                const SizedBox(width: SDGANumbers.spacingMD),
          ),
        ),
        const SizedBox(height: SDGANumbers.spacing3XL),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SDGANumbers.spacingXL,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SDGARatingBar(
                size: SDGAWidgetSize.small,
                useBrandColors: false,
                value: 3.5,
              ),
              const SizedBox(height: SDGANumbers.spacingXS),
              Text(
                '12 reviews',
                style: SDGATextStyles.textExtraSmallRegular.copyWith(
                  color: SDGAColorScheme.of(context)
                      .links
                      .iconNeutralVisited,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
  ```

**Example 3: Using SDGA Drawer**
```dart
SDGADrawer(
  header: const SDGADrawerHeader(
    title: Text('Username', maxLines: 1),
    description: Text(
      'user@example.com',
      overflow: TextOverflow.ellipsis,
      maxLines: 1,
    ),
  ),
  items: [
    SDGADrawerItem(
      label: 'Home',
      leading: Icon(SDGAIconsStroke.home01),
      onTap: () {
        // Handle drawer item tap
      },
    ),
    SDGADrawerItem(
      label: 'Settings',
      leading: Icon(SDGAIconsStroke.settings01),
      onTap: () {
        // Handle drawer item tap
      },
    ),
  ],
);
```


**Example 4: Using SDGA Text Field**
```dart
const SDGATextField(
  decoration: SDGAInputDecoration(
    helperText: 'Help Text',
    hintText: 'Search...',
    prefixText: 'Prefix',
    prefixIcon: Icon(SDGAIconsStroke.search01),
  ),
);
```

**Example 5: Using SDGA Date Picker (Hijri)**
```dart
// Date picker dialog with Hijri calendar support.
// HijriDateTime(...) takes Gregorian components; use HijriDateTime.fromHijri
// to build a date from a Hijri year/month/day.
final selectedDate = await showSDGADatePicker(
  context: context,
  firstDate: HijriDateTime.fromHijri(1440, 1, 1),
  lastDate: HijriDateTime.fromHijri(1450, 12, 29),
  initialDate: HijriDateTime.now(),
  calendarDelegate: const HijriCalendarDelegate(),
);
```

The date picker widgets support both Gregorian and Hijri calendars. The `HijriDateTime` class (located in `lib/src/hijri/`) provides full Hijri calendar functionality, including conversions between Gregorian and Hijri dates. Use `HijriCalendarDelegate` to enable Hijri calendar mode in any date picker component. Hijri years 1343–1500 (1924–2077) use the official Umm al-Qura table; dates outside that range use the arithmetic Islamic calendar.


By incorporating these widgets, your app will adhere to the SDGA design principles, ensuring a consistent and standardized user interface.

## Testing

`package:sdga_design_system/testing.dart` helps you test screens built with this package. Import it in test files only:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/testing.dart';

void main() {
  // Real IBM Plex Sans Arabic text and sdga_icons glyphs in goldens, not boxes.
  setUpAll(loadSDGAFonts);

  testWidgets('request card', (tester) async {
    // A phone-sized screen, reset after the test.
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // An SDGA-themed, localized app around the widget.
    await tester.pumpWidget(
      const SDGATestApp(
        locale: Locale('ar'),
        brightness: Brightness.dark,
        child: RequestCard(),
      ),
    );
    await expectLater(find.byType(RequestCard), matchesGoldenFile('goldens/request_card.png'));
  });
}
```

`testing.dart` doesn't depend on `flutter_test`. `SDGATestApp` takes its Arabic Material texts from `material_ui`.

## Migrating from Material
All widgets in this library begin with `SDGA`, facilitating a smooth transition from the Material Design system. Most components share similar properties to their Material Design counterparts, with exceptions for properties that are inapplicable or would impact the unique SDGA style.

**For example:**
-   `TextField` becomes `SDGATextField`
-   `Button` becomes `SDGAButton`

## AI coding assistant skill

This repo ships an [Agent Skill](https://docs.claude.com/en/docs/agents-and-tools/agent-skills) in [`skills/sdga-design-system/`](skills/sdga-design-system/). It teaches Claude, and other assistants that support skills, how to use this package: theme setup, the right widget and constructor for each job, how to compose whole screens (the same patterns as the example app), tokens instead of hard-coded values, RTL, Hijri dates and the known pitfalls. Its reference files were written from the source, so they won't invent APIs.

Install it in Claude Code:

```bash
# for one project
mkdir -p .claude/skills && cp -r path/to/sdga_design_system/skills/sdga-design-system .claude/skills/
# or for every project
mkdir -p ~/.claude/skills && cp -r path/to/sdga_design_system/skills/sdga-design-system ~/.claude/skills/
```

After `flutter pub get`, the package source (including `skills/`) is in your pub cache under `hosted/pub.dev/sdga_design_system-<version>/`. The skill's `metadata.version` (in `SKILL.md`) is the package version it was written for. If it differs from the version in your `pubspec.lock`, copy the skill again from the pub cache. On claude.ai, upload the zipped `sdga-design-system` folder in **Settings → Capabilities → Skills**.

### Migration scanner agent

[`agents/sdga-migration-scanner.md`](agents/sdga-migration-scanner.md) is a read-only Claude Code subagent that audits an existing Flutter app and reports what can move to this package:

- setup gaps
- Material/Cupertino widgets with SDGA equivalents
- hard-coded colors, text styles and spacing that should use tokens
- `Icons.*` to replace with `sdga_icons`
- RTL and Hijri risks

The report includes effort estimates and a suggested migration order.

To install it, copy the file into `.claude/agents/` in your project, or into `~/.claude/agents/` to use it in every project:

```bash
mkdir -p .claude/agents && cp path/to/sdga_design_system/agents/sdga-migration-scanner.md .claude/agents/
```

Use it when you are moving an existing app to this package step by step. For a rewrite or a new app, you don't need it: install the skill and build on SDGA widgets from the start.

Then ask Claude Code to *"use the sdga-migration-scanner agent to scan this project"*. It never edits files. Install the skill above as well, so that it suggests the exact replacement APIs.

## Example App
Explore the full range of widgets and their variations in our interactive example app. This serves as a live storybook where you can edit properties and instantly see the results.

Its **Screen patterns** group shows whole screens built from the widgets, for a fictional services app: the app shell and home, sign in with a verification code, a service page following the DGA template, a multi-step application, the result screen, a request list with search, filters and its loading, empty and error states, request details with a timeline, and account settings. Each runs in a phone frame next to its options and opens full screen, and their source in [`example/lib/patterns/`](example/lib/patterns/) is meant to be copied from.

**To get started:**
1. **Clone the repository:**
    ```bash
    git clone https://github.com/FlutterREDF/sdga_design_system
    ```
2. **Navigate to the example project:**
    ```bash
    cd sdga_design_system/example
    ```
3. **Run the example app:**
    ```bash
    flutter pub get
    flutter run
    ```
