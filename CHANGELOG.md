## 1.4.0
* **New widgets**, built from the DGA Figma library:
  * `SDGAChip`: filter (`onSelected`), action (`onPressed`) and removable (`onDeleted`) chips in brand, neutral and on-color styles and three sizes. The delete button is focusable and shows a tooltip. A chip without callbacks is a static label; `enabled: false` shows it disabled.
  * `SDGAProgressBar`: a linear progress bar built on `LinearProgressIndicator`, with a label, helper text, a percentage (large size), success and error states, animated value changes and an indeterminate mode.
  * `SDGACircularProgressBar`: a progress ring built on `CircularProgressIndicator`, in five sizes and primary, neutral, success and error styles, with a percentage or feedback icon in the centre and an optional caption.
  * `SDGASkeleton`, `SDGASkeletonBox`, `SDGASkeletonCircle` and `SDGASkeletonLine`: loading placeholders in DGA's preset sizes. `animation` picks DGA's back-and-forth gradient (default) or a `sweep` shimmer that turns any child into a silhouette.
  * `SDGASlider` and `SDGARangeSlider`: Flutter's `Slider` and `RangeSlider` with DGA styling, a label, helper text and value text. `SDGARangeSlider` also supports the arrow keys. Each thumb of both sliders is announced with its title and value.
  * `SDGANumberInput` and `SDGANumberFormField`: a number field with - and + buttons (hold to repeat), arrow keys, `min`, `max`, `step` and decimals. Arabic and Persian digits can be typed, and thousands separators in pasted numbers are dropped. The number always reads left to right, so a minus sign stays in front in RTL.
  * Filtration: `SDGAFilterPanel` with typed `SDGAFilterSection`s (checkboxes with search, radio, single select, chips, range slider, min/max text, date, date range or custom content), `showSDGAFilterPanel` (a bottom sheet on phones, an anchored panel on wider screens that follows its button when the window is resized and closes when the button goes away or the window becomes phone-sized), `SDGAFilterButton` with an active-filter count, and `SDGAFilterBar` with removable chips for the applied filters. The button, apply, clear and "show more" labels have localized defaults, the min/max text fields accept Arabic and Persian digits, and the anchored panel is announced as "Filters".
  * `SDGACarousel`, built on `PageView`, with `SDGACarouselIndicator` and `SDGACarouselArrow`: dots, arrows or dots-only styles, optional auto-play (paused on interaction, off with reduced motion) and loop, keyboard navigation and RTL support.
  * `SDGARadialStepper`: DGA's radial stepper, a ring showing "2 of 4" with an optional step title, description and previous and next steps. Without them it's DGA's compact circular stepper.
* **Localizations**: new `SDGALocalizations` holds the package's own texts in English and Arabic (slide, page and step labels, the number input's buttons, the filter and file input buttons). It works without setup, following the app's locale. Add `SDGALocalizations.delegate` to override texts or add a language; see the README. The English and Arabic texts the widgets used before are unchanged. The date range picker's screen-reader label is now localized too ("start to end", or "من … إلى …" in Arabic), in both calendar and input modes.
* **Inputs**:
  * New `SDGAInputSize` (`large`, the default and today's 40px, and `medium`, 32px), set with `SDGAInputDecoration.size`, or `size` on `SDGADropdownInput` and `SDGAInputDatePickerFormField`. It also sizes the affixes and `SDGANumberInput`'s buttons.
  * `SDGAFileInput`: optional `uploadProgress` on `SDGAFile` and `SDGAFileState` shows a progress bar under the file name. The remove, cancel and upload-again buttons have tooltips and accessibility labels, and the browse button's default text is localized. New optional `onCancelUpload` is called by a file's X while it uploads (it falls back to `onRemoveFile`); an uploading file shows that X even when it has an error from an earlier attempt. `browseText` is now nullable (`String?`, defaulting to the localized text), so code that reads `fileInput.browseText` as a `String` needs a null check.
* **Buttons and links**: long `SDGAButton` and `SDGALink` labels wrap onto more lines instead of overflowing (the button grows taller). An inline `SDGALink` with an icon and a `Text` label flows like a link in a paragraph, with the icon after the last word. New `SDGAButton.maxLines` (`1` keeps one line with an ellipsis). Long `SDGATag` and vertical `SDGAStepper` title and description labels also wrap instead of overflowing.
* **SDGAModal**: new `pinActions` keeps the actions below scrolling content, above the keyboard and the safe area, also in a draggable bottom sheet.
* **SDGAStepper** reports its real size to parents that measure it first (`IntrinsicHeight`, `IntrinsicWidth`, `SliverFillRemaining(hasScrollBody: false)`), so a vertical stepper no longer overflows there.
* **SDGANavigationBar**: item titles stay on one line with an ellipsis and no longer grow with the text scale, so long or Arabic titles no longer overflow the bar.
* **Theme**:
  * New `SDGAColorScheme.chips`, `progressBars` and `radialSteppers`. The `SDGAColorScheme` constructor takes them as optional parameters, so custom schemes keep compiling.
  * The palette now matches the DGA library exactly. 14 shades were one step off in a channel, for example green 600 is now `#079455`, blue 600 `#1570EF` and red 600 `#D92D20`. The 10%, 30% and 50% alpha helpers are now `0x1A`, `0x4D` and `0x80` (were `0x19`, `0x4C` and `0x7F`).
  * `borders.primary` (dark) is primary 300.
  * `globals.backgroundDisabledPrimary` (dark) is primary 900 (was 700), so disabled switches, sliders and selected dates no longer look enabled.
  * The dark `buttons.backgroundBlack*` colors (used by `SDGAButtonStyle.primaryNeutral`) are now a grey ramp (neutral 500 to 800) instead of the light values, so dark-mode neutral buttons are visible on dark surfaces, for example in banners, dialogs, date pickers and file inputs. `SDGAContentSwitcher`'s selected segment states follow.
  * `SDGAShadows.shadowSmall` and `shadowLarge` match DGA's shadow-sm and shadow-lg.
* **SDGABanner** now follows DGA's "Notification" component. The title is a bold lead before the message on the same line, the link and button follow the message and wrap when needed, the content is inset 48px (24px on screens narrower than 600px), a one-line banner is 56px high, and the corners and bottom line match the design. Screen readers announce the banner when it appears, and a dismissible banner offers the screen-reader dismiss action. New `lineProgress` draws part of the bottom line.
* **Helper text**: every input's helper and error text (`SDGAInputHelper`) uses DGA's "?" help icon instead of the info icon.
* **showSDGANotificationToast** shows a toast above the app and returns a `SDGANotificationToastController` (`close()`, and a `closed` future with the `SDGAToastClosedReason`). Toasts show one at a time, at the bottom on phones and in a corner on wider screens (`SDGAToastPosition`), and close after 5 seconds (10 with actions). The timer pauses on hover or keyboard focus and doesn't run while a screen reader is on; `persistent: true` keeps a toast until it's closed. A toast can be swiped away, and its close button is also its screen-reader dismiss action.
* **showSDGABanner** shows an `SDGABanner` over the top of the screen, just below the status bar, and returns a `SDGABannerController` (`close()`, and a `closed` future with the `SDGABannerClosedReason`). Banners show one at a time and close after 5 seconds (10 with a link or a button); the bottom line shrinks as the time runs out. The countdown pauses on hover or keyboard focus and doesn't run while a screen reader is on; `persistent: true` keeps a banner until it's closed, and `showCountdown: false` keeps the line full. A banner can be swiped up or closed with its close button.
* **SDGANotificationToast** matches DGA's design: a 40px icon, Figma's spacing and colors, and actions that wrap onto more rows. Below 600px wide it uses DGA's mobile layout (icon and close button on one row, text below, full-width stacked actions, the colored line along the top); pass `compact: false` to keep the desktop layout.
* **SDGAPlaceholder** matches DGA's swap placeholder: a light primary fill with a dashed primary border and 4px corners. New `dense` gives the small text.
* **Visual changes**: the palette, the dark neutral button colors, the dark disabled color, two shadows, the banner and toast layouts, the placeholder, the helper icon, wrapping button and link labels, and the input affixes change how existing screens look. In dark mode, solid input affixes now use the field's neutral 800 (was 700), and text affixes have 16px of padding (was 12). Check your screens and update golden files.
* **Example app**: rebuilt as a searchable catalog with Foundations pages (colors, typography, shadows, icons), a live preview and options for every component, and switches for theme, language and text size. It's fully translated into Arabic and right-to-left. Its tests open every page in English and Arabic, light and dark, at phone and desktop size, and run in CI.
* **AI assistant skill**: the bundled skill covers every 1.4.0 widget, `SDGALocalizations`, input sizes, `SDGAModal.pinActions` and the other changes above. It now also teaches DGA's design guidance: the foundations (color, contrast, typography, layout and spacing, touch targets, icons, elevation) mapped to the package's tokens, when to use each component, and a review of an app against DGA's 56-point compliance checklist (قائمة التحقق). The migration scanner maps chips, sliders, progress bars, skeletons, carousels, number fields and filter sheets to the new widgets.

## 1.3.0
* **Requirements**: Requires `sdga_icons: ^1.0.0` (was `^0.1.0`). sdga_icons 1.0.0 moves to DGA's new icon library; its icon constants are plain `IconData`, and `SDGAIcon`, `SDGAIconData` and the Bulk, Duotone, Twotone and Sharp styles are removed.
* **Icons**: Every built-in default icon (close button, dropdown arrows, date picker, pagination, stepper tick, rating star, ...) now uses Flutter's `Icon` with `SDGAIconsStroke`/`SDGAIconsSolid`. The rating bar star moves from the removed `SDGAIconsSharpSolid.star` to `SDGAIconsSolid.star`.
* **Visual change**: Default icons look different because DGA redesigned most icons in the new library. Check your screens and update golden files.
* **Migration**: If your app uses `SDGAIcon`, `SDGAIconData` or `.data`, migrate it as described in sdga_icons' ["Migrating from 0.x"](https://pub.dev/packages/sdga_icons#migrating-from-0x) guide: replace `SDGAIcon(...)` with `Icon(...)` and `SDGAIconData` with `IconData`.
* **Docs**: README and the bundled AI skill show `Icon(SDGAIconsStroke.x)`.
* **AI migration scanner**: New read-only Claude Code subagent, `agents/sdga-migration-scanner.md`. It scans a Flutter app and reports what can move to `sdga_design_system`: setup gaps, widgets with SDGA equivalents, hard-coded colours, text styles and spacing, icons, and RTL and Hijri risks. The report includes effort estimates and a suggested migration order.

## 1.2.0
* **Web**: pub.dev now lists Web as a supported platform. An unused `dart:io` import was blocking it.
* **Requirements**: The package now declares a real, tested minimum: **Flutter 3.41.0 / Dart 3.11.0**. Version 1.1.0 declared `>=3.10.0` but actually needed Flutter 3.44. This release removes that 3.44-only API, so it supports older Flutter than 1.1.0 did. The test suite passes on both Flutter 3.41 and 3.50 (CI runs both), and imports still use `package:flutter/material.dart`.
* **Upstream Flutter sync**: widgets derived from Flutter framework widgets were reviewed against upstream changes through Flutter 3.50.3, and 29 bug fixes were ported. Each derived file now starts with a `// Derived from Flutter 3.50.3: ...` header.
  * Text fields: no double long-press haptic or force-press toolbar, no selection handles for mouse input, `Form.reset()` works with a `controller`, prefix and suffix icons have their own semantics, and error text is announced.
  * Tooltip: Escape dismisses open tooltips, and the "RenderBox was not laid out" crash during route transitions is fixed.
  * Menus: the scroll listener no longer leaks, menus follow a moving anchor and avoid the keyboard and safe area, and `close()` no longer asserts when detached.
  * Modals: no collapse after an overscroll bounce, and snapping sheets close reliably.
  * Date range dialog: no longer crashes in input-only mode without `currentDate`.
  * Accessibility: dialogs, tappable list tiles, the spinner and disabled Cupertino picker items now report the right semantics.
* **New features** (these mirror the matching Flutter APIs, so Material users will find familiar names):
  * **Radio groups**: `SDGARadio` and `SDGARadioListTile` work inside Flutter's `RadioGroup<T>`.
    * Arrow keys move the selection, wrapping around and skipping disabled and read-only radios.
    * Space selects, and Tab enters the group on the selected radio.
    * The group has radio-group semantics.
    * New `enabled` (both widgets) and `groupRegistry` (`SDGARadio`) parameters.
  * **Dropdown keyboard navigation**: `SDGADropdownInput`.
    * Up and Down move a highlight, skipping group titles, dividers and disabled items.
    * Enter selects (or toggles in multiselect), and Escape closes.
    * In the searchable variant, typing highlights the first match.
  * **Dropdown affix keyboard navigation**: `SDGAInputDropdownAffix` (e.g. a country-code prefix) gets the same Up, Down, Enter and Escape handling, and the text field keeps focus.
  * **Menu semantics**: menus and their items are announced as menus and menu items, with enabled, selected and checked state.
  * **Text fields**: `hintLocales` (opens the keyboard in a given language), `selectAllOnFocus`, `onTapUpOutside` and `stylusHandwritingEnabled` on `SDGATextField` and `SDGATextFormField`. Also `maintainHintSize` and `maintainLabelSize` on `SDGAInputDecoration`, and `SDGATextFormField.errorBuilder` for a custom error widget. The field keeps its error styling, and the error is still announced.
  * **Tooltip**: `SDGATooltip.positionDelegate`, `constraints` and `ignorePointer`.
  * **Dialogs**: `showSDGADialog(requestFocus:)`, and `constraints` on `SDGADialog`, `SDGAAlertDialog`, `SDGASimpleDialog` and `SDGAContentDialog`.
  * **App bar**: `SDGAAppBar.automaticallyImplyActions`, which adds the end-drawer button automatically, and `useDefaultSemanticsOrder`.
  * **List tiles**: `SDGAListTile.statesController`, also on `SDGACheckboxListTile` and `SDGASwitchListTile`.
* **Deprecations**: `SDGARadio.groupValue` and `onChanged`, and `SDGARadioListTile.groupValue`, `onChanged` and `checked`. Wrap the radios in a `RadioGroup` instead. The old parameters still work, as in Flutter. `SDGAAvatarGroup.type` is also deprecated, because it never had an effect.
* **New APIs**:
  * `SDGATheme.copyWith({colorScheme})`. It used to throw. `SDGATheme`, `SDGAColorScheme` and every sub-scheme now have value equality, so rebuilding `MaterialApp` no longer re-animates the theme.
  * `SDGACard()` accepts `focusNode`, `autofocus` and `onFocusChange`. Cards with `onTap` can be focused with the keyboard.
  * `SDGADialog.semanticsRole` (defaults to `SemanticsRole.dialog`; `SDGAAlertDialog` uses `alertDialog`).
  * `SDGAListTile.internalAddSemanticForOnTap`.
  * `HijriDateTime.copyWith`, and an `isUtc` option on `HijriDateTime.fromMillisecondsSinceEpoch` and `fromMicrosecondsSinceEpoch`.
  * `SDGACalendarDatePicker.hijri(locale:)`. When omitted, it uses the app locale.
* **Behaviour changes**:
  * Checkbox, radio and switch layouts use an 8px gap between the control and the label, helper and alert text, all aligned.
  * Read-only checkboxes and radios keep the normal label colour, and screen readers announce them as read-only, not disabled.
  * `SDGAMenu` defaults to `AlignmentDirectional.bottomStart` and mirrors in RTL. On web it honours `position`, `alignment` and `alignmentOffset`, so dropdowns open below the field.
  * `SDGAMenu.builder` without a tight width is 240px wide. It used to throw.
  * A controlled `SDGADropdownInput` can be cleared by setting `value` back to `null`.
  * `showSDGAModal` keeps clear of the status bar (the default top gap is the toolbar height plus the status bar), rises above the keyboard, and mirrors its header in RTL. Drag tracks the finger 1:1 on all platforms.
  * `SDGAAppBar` derives the status-bar style from `AppBarTheme.systemOverlayStyle` or `backgroundColor`, and shows a close button on `fullscreenDialog` routes.
  * `SDGAAvatarGroup` applies its `size` and `square` to the avatars it shows. `type` is documented as having no effect.
  * Destructive buttons honour `onColor`.
  * Display text styles use -2% (em) letter spacing, so large headings render slightly tighter, as in the design spec.
  * Compact Hijri dates are zero-padded (`05/08/1446`). `HijriDateTime.toString()` and `toIso8601String()` return the Gregorian ISO string, and `HijriDateFormat('G')` prints AH / هـ.
* **Dark mode**: corrected token values that were copy-paste errors: `tags.borderWarning` (was red), `tags.backgroundNeutral` (was brand green), `links.disabled` (was white), `globals.iconDefaultOnColorDisabled`, the `tables.*` row backgrounds, `alphas.black0` / `white0`, `steppers.buttonCompleted` / `buttonCurrent`, `borders.primaryLight` and `tables.boarderRowSelectedHovered`.
* **Hijri calendar**:
  * Fixed months showing a day short in time zones with daylight saving (e.g. the US and Europe).
  * Fixed 12 Umm al-Qura table entries (1343–1364 AH) that produced 28- or 31-day months.
  * Dates outside 1343–1500 AH now use the arithmetic Islamic calendar instead of producing invalid days.
  * UTC is preserved through conversions and arithmetic.
  * Input mode accepts Eastern Arabic and Persian digits, and rejects impossible dates.
  * Hijri ranges can be passed back to the range picker.
  * Hijri selections survive state restoration.
* **Bug fixes**:
  * `SDGAAutocomplete` no longer drops the keyboard when its parent rebuilds.
  * `SDGATabBar` works under a `DefaultTabController`, and checks that the controller length matches the tabs.
  * No crash in `SDGAPagination` and `SDGAAvatarGroup` under unbounded width or with an empty list.
  * Fixed a negative-padding crash in small checkboxes with an alert.
  * `SDGARatingBar` no longer changes the rating at the end of a scroll.
  * `SDGADrawer` without a header no longer sits under the status bar.
  * The dot-style stepper tick is centred.
  * The `SDGAContentDialog` close button no longer overlaps the title.
  * Disabled simple-dialog options, input icons and placeholders render correctly.
  * `SDGADashedBorder` no longer hangs on zero-length intervals.
  * A `GlobalKey<ScaffoldState>` on `SDGAScaffold` now reaches the inner `Scaffold`, so `openDrawer()` works through the key.
  * `SDGATextField` focus styling keeps working when `focusNode` changes.
  * `SDGASwitch` animations use the normal curve again after the thumb has been dragged.
  * Many doc examples that didn't compile are fixed.
* **Tests**: added a test suite of more than 2,700 tests. It covers every widget in light and dark and LTR and RTL, Hijri conversion across the whole table, and a regression test for each fixed issue.
* **AI assistant skill**: added an Agent Skill (`skills/sdga-design-system/`) that teaches AI coding assistants to use this package correctly. See the README.

## 1.1.0
* **Dependencies**: Upgraded `sdga_icons` dependency to `^0.1.0` to accommodate the icon package's new architecture refactor.
* **Dropdowns (`SDGADropdownInput`)**:
  * Added `value` and `values` properties to fully support controlled component states.
  * Added `wrapMenuItems`, `overflow`, and `maxLines` properties to give developers control over text wrapping and truncation constraints within the menu list and field wrapper.
* **Dialogs**:
  * Added `SDGASimpleDialogOption` widget built on `SDGAAction` to provide standard SDGA styling and interaction properties for simple dialog choices.
  * Adjusted trailing padding in `SDGAAlertDialog` title when `showCloseButton` is enabled to improve multi-line title layouts.
* **Hijri Calendar Support**:
  * Fixed an issue in `HijriDateTime` where parsing dates using the `DD-MM-YYYY` format failed; added a multi-pattern regex fallback to safely handle both ISO and alternate localized text inputs.
  * Enhanced calendar astronomical math with an optimized fallback calculation if days fall outside the predefined array spectrum.
* **Menus**:
  * Removed viewport auto-closure behavior inside `SDGAMenu` triggered by view resize listeners to prevent unwanted menu dismissals on layout recalculations.
* **Modals**:
  * Exposed a `minExtent` property option inside the `showSDGAModal` utility layer.

## 1.0.0
* **Major Release**: First stable release of SDGA Design System
* Added comprehensive **Date Picker** widgets with full Gregorian and Hijri calendar support:
  * `SDGACalendarDatePicker` - Material-style calendar date picker
  * `SDGAYearPicker` - Year selection picker
  * `SDGACupertinoDatePicker` - iOS-style date picker with customizable mode (date, time, dateAndTime)
  * `SDGACupertinoTimerPicker` - iOS-style timer/countdown picker
  * `SDGAInputDatePickerFormField` - Form field with integrated date picker
* Added **Hijri Calendar System** with complete Islamic calendar support:
  * `HijriDateTime` - Full Hijri calendar implementation with Gregorian conversion
  * `HijriCalendarDelegate` - Calendar delegate for Hijri mode in date pickers
  * `HijriDateFormat` - Formatting utilities for Hijri dates with locale support
  * `toHijri()` extension method for converting `DateTime` to `HijriDateTime`
* Added utility functions:
  * `showSDGADatePicker()` - Display date picker dialog (supports both Gregorian and Hijri)
  * `showSDGADateRangePicker()` - Display date range picker dialog (supports both Gregorian and Hijri)
* Added comprehensive example page demonstrating all date picker variants

## 0.0.9
* Added `SDGABadge` widget for compact notification indicators and status badges
* Added `SDGAContentDialog` widget for flexible dialog layouts with optional title, content, and custom action widgets
* Added `SDGATag.customStatus` constructor for custom color status tags with user-defined `backgroundColor`, `textColor`, and optional `dotColor`
* Added `hideDot` property to status tags for hiding the status dot indicator
* Enhanced `SDGATabBar` with TabController support and improved API: replaced `title` with `text`/`child` properties, replaced `selected`/`onPressed` with `enabled` property
* Enhanced `SDGATooltip` with `SDGATooltipPosition` enum for preferred positioning (left, right, top, bottom) with automatic fallback
* Enhanced `SDGACard` with `onTap` callback for normal cards (non-selectable/non-expandable)
* Enhanced `SDGAButton` with improved internal structure and layout
* Enhanced `SDGAContentSwitcher` with better state management
* Enhanced `SDGAMenu` with improved positioning and scroll behavior
* Added `showSDGADialog()` utility function for displaying SDGA-styled dialogs
* Updated minimum SDK requirements to Dart >=3.0.0 and Flutter >=3.10.0

## 0.0.8
* Added `customSuffixIcon` property in `SDGADropdownInput`
* Some style enhancements

## 0.0.7
* Added core widgets: `SDGAAlertDialog` (modal alerts), `SDGATextFormField` (form input), `SDGADivider` and `SDGAVerticalDivider` (separators)
* Enhanced `SDGATextField` with `onFocusChanged` callback and `initialValue` property
* Added `SDGAFile.advanced` constructor for dynamic file state management with provider support
* Added file handling properties to `SDGAFileInput`: `fileWrapperBuilder`, `onFilePressed`, `onReuploadFile`
* Added file control options `canDelete` and `showReuploadButton` to `SDGAFile`
* Fixed `SDGAStepper` scroll behavior when currentIndex changes with non-null selectedIndex
* Fixed positioning issues in `SDGAMenu`

## 0.0.6
> Note: This release has breaking changes.


* **Breaking**: Changed label type from String to Widget in `SDGAToggleableLayout`, `SDGACheckbox`, `SDGARadio`, `SDGASwitch`. Added `labelText` for simple text labels
* Added comprehensive code documentation

## 0.0.5
* Added dialog widgets: `SDGADialog`, `SDGASimpleDialog`, and `showSDGAModal` utility
* Added navigation widgets: `SDGAAppBar`, `SDGANavigationBar`, `SDGAScaffold`
* Added RTL (Right-to-Left) support for `SDGAStepper`

## 0.0.4
* Added builder constructor for efficient long list handling in `SDGADropdownInput`
* Added filtering capability to `SDGADropdownInput`
* Improved menu widget scroll and web compatibility

## 0.0.3
* Added `SDGADropdownInput` and `SDGAInputDropdownAffix` widgets
* Renamed `SDGAInputAffix.custom` to `SDGAInputAffix`
* Renamed `SDGAInputAffix.text` to `SDGAInputTextAffix`
* Added automatic highlighting of selected item in `SDGADrawer` when opened

## 0.0.2
* Improved pub.dev score optimizations.

## 0.0.1
* Initial release of the `sdga_design_system` package.
