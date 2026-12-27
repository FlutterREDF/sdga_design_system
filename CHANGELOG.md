## 2.0.3
List groups for settings screens and pickers, clearer colors on cards, and accessibility fixes. Existing code compiles as it is, but some sizes and colors change: check your screens and golden files against "Visual changes".

#### New
* **`SDGAListGroup`**: list tiles in a card, edge to edge, with dividers and an optional `title`. Use it instead of tiles in an `SDGACard`, whose padding left an empty band around them.
  * `SDGAListGroup(children:)` is for settings and other short lists.
  * `SDGAListGroup.builder` is for long pickers: it scrolls inside its card and builds only the rows on screen. It is as tall as its rows, up to `maxHeight` or the height its parent gives it. In a dialog, pass `maxHeight`.
  * `SDGAListGroup.sliver` is for long lists that scroll with the page, in an `SDGAPageBody.slivers` or a `CustomScrollView`.
* **`SDGAPageBody.slivers`** takes `actions` and `actionsHeader`, like the default constructor. Use them instead of a `SliverFillRemaining` among the slivers, which put the actions on the home indicator.
* **`SDGADrawerItem.title`**: a small title above the links that belong together, announced as a heading.
* **`SDGALtrText.join`**: short facts on one line, "Sara Ahmed · 10:30 · ملغاة". Each part keeps its own direction, so a Latin name in an Arabic line doesn't pull the time to its other side.
* **`copyWith`** on `SDGAColorScheme` and each of its groups, to change single colors: `applySDGATheme(colorScheme: colors.copyWith(tags: colors.tags.copyWith(...)))`.
* **`SDGATabBar.preferredHeightFor(context)`**: the height the bar needs at the current text size (see "Fixes").
* New colors `backgrounds.cardHovered` and `cardPressed`, and `SDGALocalizations.tabBarMoreTabsLabel`, with an English default for subclasses.

#### Visual changes
The colors differ from DGA's Figma on purpose, for contrast.
* **List tiles** have 8 of space above and below the text. A tile with a subtitle is 60 high instead of 44; a one-line tile stays 44, unless its text wraps or its leading or trailing widget is taller than 32. The checkbox, radio and switch tiles follow.
* **Tappable cards**: hover and press can be seen. In dark mode a pressed card had the color of a resting one.
* **Neutral tags** can be seen on a card: Neutral 200 instead of 50 in light mode, and 700 instead of 800 in dark mode (`tags.backgroundNeutralLight`, `borderNeutralLight`).
* **Status tags in dark mode** are light text on a dark tint (shade 300 on 900) instead of the light mode tags, which glared. If you use `tags.text*` or `tags.icon*` on a light surface of your own, check it in dark mode.
* **Sliders, progress bars and spinners in dark mode**: the track can be seen on a card, and the fill is lighter to stand out from it.
  * The track, `backgrounds.neutral100`, is Neutral 700 instead of 800. The sweep skeleton and neutral feedback icons use it too.
  * The brand fill is Primary 400 instead of 600, the neutral fill (`progressBars.fillNeutral`) Neutral 400 instead of 500, and the success and error fills of `SDGAProgressBar` are shade 400.
* **`SDGALink`** has at least 4.5:1 in every state of the brand and neutral styles, on the page and on cards. The `iconPrimary*` and `iconNeutral*` colors match.
  * Brand, light mode: hovered is Primary 700 and pressed 900, darker instead of lighter.
  * Brand, dark mode: Primary 400, hovered 300, pressed and visited 200.
  * Neutral: hovered and pressed are Neutral 600 and 500 in light mode, 300 and 400 in dark mode.
* **`SDGADrawer`**: the selected row's label and icon are Primary 700 in light mode, 5.3:1 instead of 3.8:1.

#### Fixes
* **`SDGANavigationBar`** no longer draws a small green dot on some tabs that aren't selected.
* **`SDGATabBar`** at large text sizes no longer cuts its labels. The bar grows where there is room, and the labels shrink to fit where there isn't. `SDGAScaffold` makes the room when the bar is the `bottom` of its `SDGAAppBar`. In a plain `Scaffold` or a `SliverAppBar`, reserve it with a `PreferredSize` of `preferredHeightFor(context)` around the bar.
* **The "…" button of `SDGATabBar`** has a name and a tooltip, "More tabs" / "المزيد من التبويبات". It works as soon as a resize shows it, and screen readers no longer find it while every tab fits.
* **`SDGAAppBarAction`** with a `tooltip` is always read as one button with that name ("Search, button"), including the back, close and menu buttons of `SDGAAppBar`.
* **`SDGABadge`**: the circle around a single digit grows with the text instead of cutting it. On an icon button and in `SDGANavigationBar`, its text grows up to 1.34 times, so it doesn't hide the icon.

## 2.0.2
New options; nothing changes for existing code.

#### New
* **`clampOnBlur`** on `SDGANumberInput` and `SDGANumberFormField` (and their `.amount` constructors). By default `max` and `min` change a typed value when the field loses focus: 2,000 against `max: 1500` becomes 1,500 without a message. Set it to false when the limit is a rule the user should be told about (such as "not more than the amount owed"): the value stays as typed and the `validator` explains it. The buttons and arrow keys still stop at the bounds.
* **`SDGASaudiMobileFormatter.display`**: a mobile number as the field shows it, `+966 50 123 4567`, for review steps and profile rows. Text that isn't a valid mobile stays as it is. Show it in `SDGALtrText`.
* **`SDGADateFormat.long`**: a date with the month as a word, `17 December 2026` / `17 ديسمبر 2026`.
  * `withWeekday` gives `الخميس، 17 ديسمبر 2026`, and a `HijriDateTime` gives `11 رجب 1448 هـ`.
  * It uses Western digits unless `useArabicNumerals`, and needs no intl locale data.
* **`SDGAFilterSection.dateFromTo`**: a "from" and a "to" date field, either of which may be empty, for a date range with an open end. Each picker stops at the other date.
* **`SDGAFilterBar.resultRange`**: "Showing 1–20 of 120" / "عرض 1–20 من 120" for numbered pages, a live region like `resultCount`. New `SDGALocalizations.filterResultRangeLabel`, with an English default for subclasses.

#### Docs and example
* **Skill**: an example of `clampOnBlur`.
* **Example**: demos of all the new options, on the number input, filtration and description list pages.

## 2.0.1
Docs only: no API or behavior change.
* **Skill**:
  * `SDGAStepper` and `SDGARadialStepper` announce the step themselves, so the multi-step application pattern no longer adds a live region of its own, which made screen readers read each step twice. A visible "Step 2 of 3" line is still fine without one.
  * New rule: an alert or toast `icon` is a plain `Icon` or left out. An `SDGAFeedbackIcon` or `SDGAFeaturedIcon` asserts at run time.
  * `SDGAPageBody.actionsHeader` is in the signature, and the `decoration:` rule names the inputs it covers.
  * Dropdown menu rows are 36 tall (the DGA menu item), with `wrapMenuItems` for long labels.
  * Result screens in a mini-app close back to the host.
  * The modal and banner close buttons are documented as labeled "Close"/"إغلاق".
* **Migration scanner**: also flags a live "Step 2 of 3" line next to an `SDGAStepper`.
* **Dartdoc**: examples use `SDGAIconsStroke` instead of `Icons.*` and the 1.x `SDGAIcons`.
* **Example**: the application form no longer announces each step twice from 600 wide.

## 2.0.0
#### Upgrading from 1.1–1.5
Jumping several versions? These are the changes that need code or golden updates; the version entries below have the details.
* **Icons**: sdga_icons `^1.0.0` (1.3.0) removes `SDGAIcon`, `SDGAIconData` and the Bulk/Duotone/Twotone/Sharp styles and renames many icons: use `Icon(SDGAIconsStroke.x)`. sdga_icons `^1.1.0` (1.5.0) mirrors arrows and chevrons in right-to-left text itself: remove your own `Transform.flip`, `matchTextDirection` and `isRtl ? … : …` icon swaps, or they show backwards in Arabic. sdga_icons `^1.2.0` (2.0.0) also mirrors the enter/exit (`login*`, `logout01`-`03`), import/export, call/message, list-menu and `deletePutBack` icons: remove manual flips around these too.
* **Removed** (2.0.0, deprecated since 1.2.0): `SDGARadio`/`SDGARadioListTile` `groupValue` and `onChanged`, `SDGARadioListTile.checked` and `SDGAAvatarGroup(type:)`. Wrap the radios in a `RadioGroup<T>` (a radio with no group is unselected and disabled); drop `type:`, which had no effect.
* **Dates** (2.0.0): Gregorian numeric dates are day first (`dd/MM/yyyy`) in every language, and SDGA date widgets write Western digits under Arabic. Hijri dates outside 1343–1500 AH use the arithmetic calendar (1.2.0), and Hijri month names are spelled the same everywhere: three Arabic names change in the pickers and `formatHijri`, and `HijriDateFormat`'s Arabic and English names follow the pickers (2.0.0).
* **Hijri parsing** (2.0.0): `HijriDateTime.parse`/`tryParse` reject a day the month doesn't have (such as the 30th of a 29-day month) instead of rolling it into the next month, and a year outside `minYear`..`maxYear` (1 to 1600 by default), so a Gregorian date such as `2024-01-01` gives null instead of the Hijri year 2024.
* **Visual changes for golden tests**: the "?" help icon (`SDGAIconsStroke.helpCircle`) replaces the "i" on every input's helper **and error** row, and the palette, banner, toast and placeholder changed (1.4.0); `SDGATextStyle`s have a font fallback, so they no longer `==` hand-built styles (1.5.0); the expandable card's chevron direction and title-row layout (tests tap the card's title), no shadow on `SDGAInlineAlert`, the selectable card's checkbox position, and Hijri month spelling (2.0.0).
* **Replacing your own Saudi checks** (2.0.0): `SDGAValidators.nationalId` checks the ID's check digit, so mistyped IDs that a "10 digits, starts with 1 or 2" regex accepted now fail on the device; `isSaudiIban` accepts letters in the account number, as the IBAN registry does (`digitsOnly: true` refuses them).
* **Only seen at run time** (2.0.0): `flutter analyze` doesn't catch these, so search for them:
  * `SDGAInlineAlert(icon: SDGAFeedbackIcon(...))` or `SDGAFeaturedIcon(...)`, common in 1.1 code, asserts when the alert is drawn. Remove the `icon:` line: the alert now shows the DGA icon for its `type` (`SDGAAlertType.defaultIcon`), or pass a plain `Icon(SDGAIconsStroke.x)`.
  * `SDGAStepper` announces step changes itself, so a `Semantics(liveRegion: true)` you put around it for 1.x makes screen readers read each step twice. Remove it.
* **Flutter 3.50.2 and `material_ui`** (2.0.0): move your app to `package:material_ui` and `package:cupertino_ui`, including the Material and Cupertino localizations delegates (below).

#### Flutter 3.50.2 and `material_ui`
**Breaking**: the package moves from `package:flutter/material.dart` and `package:flutter/cupertino.dart`, which Flutter 3.50 deprecates, to the separate [`material_ui`](https://pub.dev/packages/material_ui) and [`cupertino_ui`](https://pub.dev/packages/cupertino_ui) packages. It now needs **Flutter 3.50.2 and Dart 3.14** (was 3.41 and 3.11); 3.50.2 is the first release whose `flutter gen-l10n` writes `material_ui`'s delegates. `material_ui`'s `MaterialApp`, `Theme`, `ThemeData`, `Material` and `MaterialLocalizations` are different classes from `material.dart`'s, so the app has to move too:
1. Add `material_ui: ^1.14.0` to `pubspec.yaml`, and `cupertino_ui: ^1.1.8` if you use Cupertino widgets.
2. Remove the deprecation ignores you added for 1.x first: `// ignore: deprecated_member_use` above the imports, `// ignore_for_file: deprecated_member_use` (often in one file that re-exports Material) and an app-wide `deprecated_member_use: ignore`. `dart fix` only fixes what the analyzer reports, so it skips an import whose warning is ignored. Then run `dart fix --apply` to rewrite the `material.dart` and `cupertino.dart` imports. Check what `dart fix` changed: when a file still imports `flutter_localizations` or uses `GlobalCupertinoLocalizations`, it adds `cupertino_ui: any` and `flutter_localizations: any` to `pubspec.yaml` (remove them, or pin `cupertino_ui: ^1.1.8` if you need it) and can leave a second `material_ui` import (remove it). It also rewrites constructors to Dart 3.14 private named parameters (`this._message`), which is fine to keep.
3. Replace the localizations delegates with `...GlobalMaterialLocalizations.delegates` from `material_ui`, which holds the Material, Cupertino and widgets delegates, and remove the `flutter_localizations` import (after `dart fix` it makes these names ambiguous: "The name 'GlobalMaterialLocalizations' is defined in the libraries …"). `flutter_localizations`' own Material and Cupertino delegates only feed `material.dart`, so with them SDGA widgets find no Material texts in Arabic. With `material_ui` in `pubspec.yaml`, `flutter gen-l10n` writes material_ui's delegates into `AppLocalizations.localizationsDelegates`: run it again, spread that list, and remove `flutter_localizations` from `pubspec.yaml`. `material_ui` exports no `GlobalWidgetsLocalizations` or `GlobalCupertinoLocalizations`: the one spread replaces all three usual delegates. With easy_localization, put material_ui's first: `[...GlobalMaterialLocalizations.delegates, ...context.localizationDelegates]`. Add `cupertino_ui` when you set `mode:` on `SDGACupertinoDatePicker` or `SDGACupertinoTimerPicker`. `flutter_test`'s `isInCard`/`isNotInCard` look for `material.dart`'s `Card`, so they don't match SDGA cards. This package no longer depends on `flutter_localizations`.

If an app mixes the two, `applySDGATheme()` doesn't compile on a `material.dart` `ThemeData`, and SDGA widgets throw a theme error under a `material.dart` `MaterialApp` (the error now says to use `material_ui`). Packages that still use `material.dart` keep working under a `material_ui` `MaterialApp` for widgets that need no Material ancestor (a `CircularProgressIndicator`), but they get Flutter's default theme, not the SDGA one, and their widgets that need a `material.dart` `Material` ancestor (`InkWell`, `IconButton`, `ListTile`) assert. Check a dependency with `grep -rl "flutter/material.dart"` in its folder under `~/.pub-cache/hosted/pub.dev/`. Apps that can't move to Flutter 3.50 yet stay on 1.x.

#### Changes
* **Forms**:
  * `FormState.validateAndReveal()`: validates like `validate()`, then scrolls to the first invalid field and focuses it.
  * Saudi values: `SDGAInputFormatters.digits(maxLength:)`; `SDGAValidators.nationalId`, `.saudiMobile` and `.saudiIban` (check digit and IBAN checksum, Arabic and English messages) with `isNationalId`/`isSaudiMobile`/`isSaudiIban`; `SDGASaudiMobileFormField` (`+966`, `5X XXX XXXX`) and `SDGASaudiIbanFormField` (groups of 4), with `SDGASaudiMobileFormatter.canonical` and `SDGASaudiIbanFormatter.canonical`.
  * `SDGAValidators.nationalId(type: SDGASaudiIdType.citizen)` or `.resident` for services that accept only a national ID (starts with 1) or only an Iqama (starts with 2), with their own messages. `SDGAValidators.email`/`isEmail`. `isSaudiMobile` accepts the `0` kept after the country code (`+966 050 123 4567`). `SDGASaudiMobileFormatter.local` gives `05XXXXXXXX`; `SDGASaudiIbanFormatter.bankCode` gives the bank code of a partly typed IBAN, to show the bank under the field. `digitsOnly: true` on `saudiIban`, `isSaudiIban` and `SDGASaudiIbanFormField` refuses letters in the account number.
  * `SDGAOtpResend` and `SDGAOtpResendController`: "Resend code in 0:45", then a "Resend code" link, announced to screen readers when it becomes available.
  * `SDGARadioGroupFormField.cards` with `SDGARadioCardOption`: single-choice radio cards with validation, arrow keys and radio-group semantics. Each option takes a `title` and/or `description` (named by the description when there is no title), `icon`, `child`, a `headerAction` such as "View details", a `key` for widget tests, and a `semanticLabel` that names its radio in place of its text, for options built from data with no text.
  * The assert on equal option values in `SDGARadioGroupFormField` now says the values are compared with `==` (a data class whose `==` compares a nullable id makes two options equal).
  * Amounts: `SDGANumberInput.amount`/`SDGANumberFormField.amount` (Riyal sign, thousands grouped), `groupDigits` on the number inputs, and `SDGARiyalAffix` (stays on the left, read as "Saudi riyal").
  * `SDGAFilterSection.textRange(groupThousands: true)` shows 1,500,000 while typing.
  * `value` held by a parent (a cubit) on `SDGARadioGroupFormField` (both constructors), `SDGACheckboxFormField`, `SDGACheckboxGroupFormField`, `SDGAFileInputFormField` (`.single` and `.multiple`) and `SDGANumberFormField` (which shows the new number in place of the typed text, rounded to `decimalPlaces`), as on the date and dropdown fields in 1.5.0: the field follows `value` when it changes, without calling `onChanged` or counting as user interaction, and `reset()` returns to it. Not to be combined with `initialValue`.
  * `direction: Axis.horizontal` on `SDGARadioGroupFormField.options` and `SDGACheckboxGroupFormField` puts the options side by side for a short question (yes/no), from the start edge, wrapping onto more lines when there's no room. The group error still lines up with the first label.
  * `SDGAFile.reupload` / `SDGAFileState.reupload` (`SDGAFileReupload.retry` / `.pick`) choose per file what "Upload again" does in `SDGAFileInputFormField`: `retry` calls `onReuploadFile` (a network error), `pick` opens the field's picker even when `onReuploadFile` is set (a wrong type, a file too large). Null keeps the 1.5.0 behavior.
  * `SDGADatePickerFormField` (and `.hijri`): opt-in `validateRange`, a new `SDGADateRangeCheck` (`none`, `first`, `last`, `both`). A date outside the checked end of `firstDate`–`lastDate`, or refused by `selectableDayPredicate`, fails validation before `validator` runs, with the message of the new `errorInvalidText` parameter or a localized one: "Choose a date between 01/01/2020 and 31/12/2026." (`both`), "Choose a date on or after 01/01/2020." (`first`), "Choose a date on or before 31/12/2026." (`last`, e.g. a birth date that must not be after today when `firstDate` is only the calendar's limit), or "This date can't be chosen. Choose another date." (refused by `selectableDayPredicate`), in English and Arabic, the dates formatted like the field's text (Hijri, Arabic numerals, `formatDate`). `none` by default.
  * `SDGAWesternDigitsFormatter.convert(text)` turns the digits in any string (a server response, a deep link, a paste) into 0-9 with the formatter's mapping: Eastern Arabic, Persian and fullwidth digits become 0-9 and `٫` becomes `.`; everything else, including the thousands separator `٬`, is kept.
* **Text and numbers**:
  * `SDGALtrText` (+ `.span`, `.isolate`) shows phone numbers, e-mails, IBANs and IDs correctly inside Arabic text.
  * `SDGAAmount.rich(template, amounts:)` puts amounts in a translated sentence; `SDGAAmount.span(recognizer:)` keeps an amount tappable inside a link.
  * `SDGADateFormat.compact` (`dd/MM/yyyy`, Gregorian or Hijri, like the date fields) and `SDGADateFormat.compactDateTime` (`17/12/2026 – 02:45 م`, 12- or 24-hour) and `SDGANumberFormat.decimal`/`.percent`, with Western digits. `SDGANumberFormat.tryParse` reads numbers that arrive as text ("1,234.50", "١٬٢٣٤٫٥", "⃁ 3,000").
  * `HijriDateFormat.parse`, `parseStrict`, `parseUtc`, `tryParse` and `tryParseStrict`. `HijriDateTime.parse`/`tryParse` accept `/` and `.` separators, one-digit days and months and Eastern Arabic digits, and take `minYear`/`maxYear` (1 to 1600 by default) so Gregorian text isn't read as Hijri.
* **Display**:
  * `icon` on `SDGAInlineAlert` and `SDGANotificationToast` is optional: without it they show the DGA icon for their `type` (`SDGAAlertType.defaultIcon`: a tick, "!" in a circle for errors, "!" in a triangle for warnings, "i").
  * `SDGASectionHeading`: the title of a group of cards or fields, with an optional icon, description and action.
  * `badge` on `SDGAButton.icon` and `SDGAAppBarAction.icon`, read as "Notifications, 3 unread".
  * `SDGAEmptyState.error(onRetry:)` with a localized "Try again" («إعادة المحاولة»), and `SDGAEmptyState.compact` for one empty section.
  * `SDGASkeleton.form(fields:, heading:)` (with `heading: true` it starts with a page heading) and `SDGASkeleton.card(lines:)`.
  * `SDGADescriptionList(dense:, emptyText:)`; `SDGADescriptionItem.text` takes a null value and shows "Not available" / "غير متوفر".
  * Tokens: `SDGABreakpoints`, `SDGABreakpoint.of(context)` and `SDGAIconSizes`.
* **Buttons**: `loading` and `loadingLabel` on `SDGAButton` (default, `.destructive`, `.icon`, `.destructiveIcon` and `.fab`; not `.menu` or `.close`) for an action that is running, such as sending a form: a spinner in the label's color (16px on small buttons, 20px otherwise) replaces the label and icons with a short cross-fade, and the button keeps its exact size, so nothing moves. While loading, taps, long presses and keyboard activation are ignored (no double submit), but the button keeps its colors, stays focusable and keeps its focus; screen readers still hear its label and "button", followed by "Loading" ("جارٍ التحميل", or `loadingLabel`) as its value, without a tap action, and hear it announced when loading starts. Use it instead of swapping the button for an `SDGASpinner`. DGA has no loading button; this design is the package's own.
* **Cards, lists and layout**:
  * `SDGACard.selectable(indicator: SDGASelectableIndicator.radio)` for a single choice between cards (choosing a license): the card shows a radio button, is announced as a radio button in a group, and tapping the selected card does nothing. The new `SDGASelectableIndicator` enum (`checkbox`, the default, and `radio`). A radio card under a disabled `SDGARadioGroupFormField` is disabled too; the form field's docs show how to validate a choice of cards.
  * `SDGACard.expandable` with a `title` and no actions is toggled by a tap on its header (image, icon, title and description), or Enter/Space when focused, with the chevron at the end of the title row, centered on the title's first line, instead of an icon button on its own row; the expanded content opens downwards below the header. Screen readers announce the header as a button with its expanded state (disabled when `onExpandedChanged` is null). `SDGACard.expandable` gains `primaryAction` and `secondaryAction`; with actions, or without a title, the expand icon button stays in the bottom row, now announced "Expand"/"Collapse" (localized) with the expanded state. Only the header toggles it, so `child` and `expandedChild` can hold buttons with their own taps, focus and screen-reader nodes; the whole card still shows hover, pressed and focus feedback. The docs and skill say when to use an `SDGAAccordionList` instead (steps, FAQs, lists of collapsible sections).
  * `SDGACard.expandable(headerAction:)`: an action such as Edit in the title row, with its own tap and focus.
  * `SDGACard.selectable(headerAction:)`: an action such as "View details" at the end of the title row, before the indicator. Tapping it doesn't select the card; it has its own focus and screen-reader node. On both cards, an action too wide for half the title row goes below the title and description. A selectable card without a title puts the indicator beside the description.
  * `SDGAAccordionList(allowMultipleOpen:, initialOpenAccordionValues:)`.
  * `SDGAFilterBar(resultCount:)` shows "1,250 results"; `SDGAFilterPanel(resultCount:)` labels Apply "Show results (12)". Pass the server total for paged lists.
* **Bottom action bar**:
  * `header` on `SDGABottomActionBar` and `.inline`: content above the actions, such as an "I reviewed the offer" checkbox over Reject / Accept, inside the same padding and `maxWidth`, from the start edge, 16 above the actions and before them in focus order. The fixed bar's background, top border and safe area wrap both. An `SDGACheckboxFormField` there, with the `Form` around the scaffold, shows its error inside the bar right above the buttons. Without a header the layout is unchanged.
  * `SDGABottomActionBar(headerMaxHeight:)`: a long header scrolls on its own, by default within a quarter of the screen in the fixed bar.
* **Page layout** (`SDGAPageBody`):
  * `header`: content pinned above the scrolling body (a search field, a filter row, a form's progress), with the same side padding and width as the content.
  * `padding` and `SDGAPageBody.defaultPadding(context)`: change the space above or below the content and keep the DGA side padding, e.g. `defaultPadding(context).copyWith(top: 0)`.
  * `actionsHeader`: a consent checkbox (or a line of text) right above the `actions` of a short screen, as `SDGABottomActionBar.header` does for the fixed bar. On a phone it stays at the bottom of the screen with the actions.
  * `SDGAPageBody.builder`: a long list whose rows are built as they scroll into view (`itemBuilder`, `itemCount` (null for an endless list), `findItemIndexCallback`, `separatorBuilder`, as in `ListView.builder`/`ListView.separated`), padded and centered like the default body.
  * `SDGAPageBody.slivers`: your own slivers (for example a heading above a `SliverList`), padded and centered at `maxWidth`.
  * `onRefresh` (pull to refresh) on every constructor: only the scroll view is in the `RefreshIndicator`, so the spinner comes from under the `header`, short or empty content can be pulled too (`AlwaysScrollableScrollPhysics`), and the spinner has the `SDGASpinner` colors.
  * `keyboardDismissBehavior` on every constructor, passed to the scroll view (`onDrag` hides the keyboard of a search field in the header).
  * `headerPadding`: the space around the `header`, which is now laid out in a box as wide as the content plus its side padding, so a header without side padding (a horizontal row of chips) reaches the edges of a phone screen and its first chip can line up with the content. The default layout is unchanged.
  * `mainAxisAlignment` on the default constructor: `MainAxisAlignment.center` centers the children in the height of a welcome or landing screen, with the `actions` at the bottom on a phone; content that doesn't fit still scrolls.
  * The `header` keeps its state (a focused search field, its text) when a screen switches between constructors for its loading, empty and results states, as long as the same `header` is given; the docs and skill show the recipe.
  * New `SDGAPageWidth`: a child centered at most `maxWidth` wide with the DGA side padding, like the content of an `SDGAPageBody`, for content outside a scrolling body (a search field above a full-bleed map).
* **`SDGAMessenger`**: an app-wide host for toasts and banners in `MaterialApp.builder`; show them through a `GlobalKey<SDGAMessengerState>`, `SDGAMessenger.of`, or any context below it. With it, toasts share one queue and stay above dialogs opened later.
* **Localizations**: new `SDGALocalizations` texts for all of the above (validator errors, OTP resend, badges, empty states, "Not available", result counts, the Riyal affix, the date range errors `dateOutOfRangeErrorText`, `dateBeforeFirstErrorText`, `dateAfterLastErrorText` and `dateNotSelectableErrorText`, and `buttonLoadingLabel`), in English and Arabic. They have English defaults, so subclasses that extend `SDGALocalizations` keep compiling (a class that implements it must add the new members).
* **From material_ui 1.14.0**: the widgets copied from Flutter's Material code now follow material_ui 1.14.0 (cupertino_ui 1.1.8 for the Cupertino pickers), with its fixes and the new options that help apps; color and styling options were left out.
  * **Inputs**:
    * `SDGAInputDecoration.supportingTextPadding` sets the space around the helper, error and counter row.
    * `SDGAInputDecoration.labelTextDirection` sets the direction of `labelText`, for example an English label on an Arabic screen.
    * `SDGATextField` and `SDGATextFormField` take `enableInlinePrediction` and `scrollPadding`; `SDGANumberInput`, `SDGANumberFormField` (`.amount` too) and the Saudi mobile and IBAN fields take `scrollPadding`. The default is enough above a fixed `SDGABottomActionBar` in `bottomNavigationBar`; raise its bottom only when a widget is drawn over the scroll view (`extendBody`, a bar in a `Stack`).
    * `SDGAInputDatePickerFormField` and the date range picker's typed fields apply the calendar delegate's `keyboardInputFormatters`.
    * Fixed: a field with a label or helper is no longer squashed inside `IntrinsicHeight`.
    * Fixed: resetting an `SDGAOtpFormField` that has a controller goes back to its starting code.
    * `SDGARangeSlider` uses `material_ui`'s own arrow-key handling: under `NavigationMode.directional` (TV, D-pad) the arrows move focus until Enter starts editing, and a continuous slider steps 5% (10% on iOS). A keyboard or screen-reader change still calls `onChangeStart` and `onChangeEnd` around `onChanged`, like a drag.
  * **Date pickers**:
    * `dayBuilder` and `weekdayBuilder` on `SDGACalendarDatePicker`, `showSDGADatePicker`, `SDGADatePickerDialog` and `SDGADatePickerFormField`, with the new `SDGACalendarDatePickerDayDetails` and `SDGACalendarDatePickerWeekdayDetails`. Use them to add, for example, event dots to days.
    * Screen readers no longer repeat a day's number, and the "Select year" button says whether the year list is open.
    * Fixed: closing an `SDGACupertinoPicker` while a tapped item is still scrolling into place no longer throws.
  * **Dialogs**:
    * Fixed: an `SDGAAlertDialog` with only actions no longer has extra space above them.
    * Fixed: a scrollable alert dialog with only an icon now shows the icon.
    * `showSDGADialog`, `showSDGADatePicker`, `showSDGADateRangePicker`, `showSDGAModal`, `showSDGAFilterPanel` and `showSDGARatingSheet` are marked `@awaitNotRequired`, so the linter doesn't ask you to await them.
  * **Menu**:
    * Escape closes a menu opened by a tap or click, and focus returns to where it was.
    * `semanticLabel` names the open menu for screen readers; `SDGADropdownInput` names its list after the field's label.
    * The menu's scrollbar no longer shifts because of safe-area padding.
  * **Tooltip**: `SDGATooltip.showOnFocus` shows the tooltip while its child has keyboard focus; when null it follows `TooltipThemeData.showOnFocus`, so one theme setting covers the tooltips of SDGA icon buttons, app bar actions and chips.
  * **Lists**: `SDGARadioListTile` takes a `statesController`, like the checkbox and switch tiles.
  * **Drawer**: inside `Scaffold.drawer` it is announced as a dialog, and on the web it always has an accessible name.
  * **`SDGAAction`**: `onTertiaryTapDown`, `onTertiaryTapUp` and `onTertiaryTapCancel` handle the middle mouse button.
* **Progress bars**: a percentage `semanticsValue` such as `"40%"` is passed to screen readers as it is; 1.x dropped the "%" because older Flutter versions rejected it.
* **Fixes**:
  * Western digits in Gregorian date fields and pickers under Arabic: the Material localizations give every Arabic locale (`ar`, `ar_SA`, `ar_EG`, ...) Eastern Arabic digits for dates, so under `Locale('ar')` a Gregorian `SDGADatePickerFormField` showed `١٨‏/١٢‏/٢٠٢٦` next to a Hijri field showing `09/07/1448`, and a Gregorian picker mixed ٠-٩ (header, year list) with 0-9 (day grid). The new `SDGAGregorianCalendarDelegate` (Flutter's Gregorian calendar with Western digits by default, `useArabicNumerals: true` for Eastern, like `HijriCalendarDelegate`; it adds `formatDay` for the day numbers of the calendar grid, like `HijriCalendarDelegate.formatDay`, and the static `resolve`, the swap of Flutter's delegate described below, mainly used by the SDGA widgets themselves) is now the default `calendarDelegate` of `showSDGADatePicker`, `showSDGADateRangePicker`, `SDGADatePickerDialog`, `SDGADateRangePickerDialog`, `SDGACalendarDatePicker`, `SDGAYearPicker`, `SDGADatePickerFormField` and `SDGAInputDatePickerFormField`, and replaces Flutter's `const GregorianCalendarDelegate()` when one is passed (a subclass is kept). `SDGACupertinoDatePicker` and `SDGACupertinoTimerPicker` gain `useArabicNumerals` (default false), and the `SDGAFilterSection.date`/`.dateRange` fields use Western digits. Typed Gregorian dates (input mode, `SDGAInputDatePickerFormField`) are now read with Western, Eastern Arabic or Persian digits and with or without bidi marks, with `/`, `.` or `-` as separators (nothing else); before, an Arabic locale accepted only Eastern digits with the exact marks it writes. The delegate's numeric date (`formatCompactDate`: the field text, the input text, the `SDGAFilterSection` date text and the dates in the `validateRange` errors) is zero-padded `dd/MM/yyyy` in every locale, like the Hijri `dd/mm/yyyy`, because Saudi government services write dates day first in Arabic and English: `18/12/2026` under `en` (was `12/18/2026`) and `ar` (was `١٨‏/١٢‏/٢٠٢٦`), with no bidi marks, so under right-to-left it draws in the same order as the Hijri field. `parseCompactDate` reads day first in every locale (`14/05/1990`, `14-5-1990`, `14.05.1990`) and rejects month-first text such as `5/14/1990`, and `dateHelpText` (the hint of `SDGAInputDatePickerFormField`, of the date picker's and range picker's input mode, and of the `SDGAFilterSection` date fields) is `dd/mm/yyyy` in every locale, like `HijriCalendarDelegate.dateHelpText`. `SDGAInputDatePickerFormField` now takes its default hint from the delegate it uses, so Flutter's `GregorianCalendarDelegate` passed to it gets the SDGA hint too. The other formats (header, month and year, full date) still follow the locale. An app-supplied `formatDate` is used as it is, and the app's own `DateFormat`/`MaterialLocalizations` calls are unchanged. `references/dates.md` §12 had claimed that `Locale('ar')` already gave Western digits; it now describes the real behavior.
  * Close buttons are announced by screen readers: `SDGAButton.close` with the default "X" icon and no `tooltip` has the localized `MaterialLocalizations.closeButtonTooltip` label ("Close", "إغلاق"), so the close buttons of `SDGAModal`, `SDGAInlineAlert`, `SDGANotificationToast`, `SDGABanner`, `SDGADrawerHeader` and the full-screen date range picker are no longer unlabeled. A `tooltip` replaces the label. The `SDGAAlertDialog` and `SDGAContentDialog` close buttons keep their "Close" tooltip, now given through `SDGAButton.tooltip`, so the button isn't named twice. The `SDGADropdownInput` clear button has the "Clear text" tooltip.
  * Dark mode: outline `SDGATag`s (and `SDGATag.icon`) with the success, error, warning and info colors use the dark-mode text colors (`texts.success`, …) instead of the dark tag text colors made for the light tag backgrounds, which had about 2.2:1 contrast on the page; now 6.7:1 or more. The dot of a ghost `SDGATag.status`, and of a neutral subtle one, uses the dark-mode icon colors too, so it stands out from the page (3:1 or more). Light mode is unchanged.
  * Card titles are headings for screen readers: the `title` of an `SDGACard`, and of an `SDGACard.expandable` toggled by its icon button (with actions or no title), is announced as a heading in a node of its own, so screen-reader users can move between cards by heading and the description isn't read as part of it. A card with `onTap` stays one tappable node labeled by its title and description, and that node is the heading. Selectable cards and expandable cards toggled by their header are unchanged: their title is the label of the checkbox, radio button or button.
  * `prefixText` and `suffixText` follow the field's `textDirection`: `SDGATextField(textDirection: TextDirection.ltr, decoration: SDGAInputDecoration(prefixText: '+966'))` under Arabic showed "966+" on the right of the field; the affix text now reads in the field's direction ("+966") and sits at its start, on the left of the number, without bidi marks. A `prefix`/`suffix` widget next to a text affix changes sides with it; `prefix`/`suffix` widgets on their own, fields without a `textDirection` and `SDGANumberInput` are unchanged. New `SDGAInputDecorator.textDirection`, which `SDGATextField` sets.
  * Text size (DGA asks for text to resize to 200 %, WCAG 1.4.4): `SDGAInlineAlert` put its `actions` in a fixed 32px row, so even small buttons had their labels cut from 1.5x and a large (44px) button was cut at 1x. The actions now sit in a `Wrap` sized to the buttons, starting under the title as before, 8px apart, and move onto another row when they don't fit side by side. `SDGAContentSwitcher` segments were fixed at 32px with one-line labels, so from 1.5x labels were cut at the top and bottom and ellipsized; 32 is now the minimum height and the segments grow with the text, all to the same height. With `scrollable: false` the segments still share the width equally while every label's longest word fits its share, and a longer label wraps onto a second line, centered, between words. When a word doesn't fit an equal share (an English "Appointments" in a 3-segment switcher on a phone, ellipsized at 1x before), each segment gets the width of its longest word and the rest is shared equally; when even that doesn't fit (large text), the switcher scrolls with one-line labels. A word is never broken or cut. Scrollable segments keep one-line labels and widen. At 1x with small alert actions and labels that fit, both look exactly as before.
  * `SDGAInlineAlert` asserts in debug mode when `icon` is an `SDGAFeaturedIcon` or `SDGAFeedbackIcon`: the alert draws its own featured circle around `icon`, so these drew a circle inside the circle (common in code migrated from 1.1). Pass a plain `Icon(SDGAIconsStroke.x)`.
  * `SDGAStepper` (horizontal and vertical) announces step changes, like `SDGARadialStepper`: the current step is a live region read as "Step 2 of 4" ("الخطوة 2 من 4") before its title and description, so screen readers announce the new step when `currentStepIndex` changes. With `selectedStepIndex`, the selected step is the one announced, so going back to an earlier step is announced too. Nothing is announced while the step stays the same, so a read-only stepper used as a timeline stays quiet.
  * `showSDGANotificationToast` and `showSDGABanner` called with a context above the `Navigator` (an app-wide host in `MaterialApp.builder`) failed with Flutter's generic "No Overlay widget found". They now throw a `FlutterError` that names the function, the cause and the fix, and they accept the `Navigator`'s own context (`navigatorKey.currentContext`, or `navigatorKey.currentState!.overlay!.context`), which a host above the `Navigator` can reach. The error points to `SDGAMessenger` first; the docs and the skill show an app-wide host built on it.
  * `loadSDGAFonts()` hung under `flutter test --platform chrome`, where the asset bundle isn't served. It now returns at once on the web (with a note): the web test environment draws all text with its own test font, so real glyphs need the Dart VM. The docs and the skill's testing notes say so.
  * `SDGAContentSwitcher(scrollable: false)` applies its `padding` (it was ignored) and follows a change of width without being rebuilt, such as a rotation or a resized window.
  * `SDGAButton` keeps its focus and hover state when its `badge` appears or goes away. `SDGARadioGroupFormField.cards` keeps each card's focus with its option when `options` are reordered.
  * `SDGANumberInput` with decimals shows "0.00" rather than "-0.00" after "-0" is typed. `HijriDateTime.parse` ignores a bidi mark before the surrounding spaces.
  * `SDGAAppBarAction.icon` asserts that an icon action with a `badge` has a `tooltip`, so screen readers hear what it is before the count.
* **Docs and skill**: a loading-skeleton recipe for `SDGAPageBody`, and a testing note that `SDGAPageBody` content moves on the frame after `tester.ensureVisible` (call `pump()` before tapping).
* **Example**:
  * The catalog marks the pages of new widgets and options with a "New" tag.
  * The app uses `material_ui`, with its localizations delegates from `flutter gen-l10n`.
  * Patterns: sign in checks the national ID and resends the code with `SDGAOtpResend`; the application form uses `SDGASaudiMobileFormField`, `validateAndReveal`, section headings, a progress that stays on screen while the content scrolls and the consent above Submit in the bottom bar; the request list keeps its search on screen and refreshes when pulled; the services home and request details use `SDGASectionHeading`.
  * Demos for the new options: button `loading` and `badge`, the bottom bar `header` and `SDGAPageBody(actionsHeader:)`, number `groupDigits` and amounts, `SDGARiyalAffix`, `SDGAWesternDigitsFormatter`, `SDGAOtpResend`, the date picker's `dayBuilder`, `validateAndReveal`, `groupThousands`, `allowMultipleOpen`, card `headerAction` and a choice of license cards, `dense` description lists, the error and compact empty states, and the form and card skeletons.

#### Visual changes
* Gregorian numeric dates are now day first, `dd/MM/yyyy` and zero-padded, in every language: the text of `SDGADatePickerFormField`, `SDGAInputDatePickerFormField`, the input mode of `showSDGADatePicker`/`showSDGADateRangePicker` and the `SDGAFilterSection.date`/`.dateRange` fields, and the dates in the `validateRange` errors, show `05/01/2025` where English showed `1/5/2025` (5 January) and Arabic showed `٥‏/١‏/٢٠٢٥`. Their input hints are `dd/mm/yyyy` where they were the locale's (`mm/dd/yyyy` in English), and typed dates are read day first, so `1/5/2025` typed in English is now 1 May. Apps that want the locale's format pass `formatDate` to `SDGADatePickerFormField` (e.g. `(d) => SDGAWesternDigitsFormatter.convert(MaterialLocalizations.of(context).formatCompactDate(d))`), a `fieldHintText`, or their own `calendarDelegate` that overrides `formatCompactDate`, `parseCompactDate` and `dateHelpText`. Tests that expect month-first or unpadded Gregorian text need updating.
* Gregorian dates under an Arabic locale: the SDGA date pickers, date fields, Cupertino date and timer pickers and filter date fields now show Western digits (`18/12/2026`, `ديسمبر 2026`) where they showed Eastern Arabic ones (`١٨‏/١٢‏/٢٠٢٦`, `ديسمبر ٢٠٢٦`); under `ar_EG` and other regional locales the Gregorian day grid changes too. Pass `SDGAGregorianCalendarDelegate(useArabicNumerals: true)` as `calendarDelegate`, or `useArabicNumerals: true` on the Cupertino pickers, to keep Eastern digits. Tests and goldens that expect Eastern digits in these widgets need updating.
* `SDGACard.selectable`: when the title comes first (no `image` or `icon`), the checkbox is now at the end of the title row, vertically centered on the title's first line, and the title wraps before it instead of running under it. A card with only a one-line title is 16px shorter (the 44px minimum content height is kept only when the checkbox is in the corner). With an image or icon first, or no title, the checkbox stays in the top-end corner. Screenshot and golden tests of selectable cards may need updating.
* Hijri month names: `HijriDateTime.formatHijri` (and so the Hijri pickers) and `HijriDateFormat` now share one table, so they spell every month the same. Arabic months 3, 5 and 6 change in the pickers and `formatHijri`: ربيع الاول → ربيع الأول, جمادى الأول → جمادى الأولى, جمادى الثاني → جمادى الثانية. `HijriDateFormat` changes جمادى الاول → جمادى الأولى and, in English, takes the pickers' spelling: "Rabi' al-awwal" → "Rabi' Al-Awwal", "Rabi' al-thani" → "Rabi' Al-Thani", "Jumada al-awwal" → "Jumada Al-Awwal", "Jumada al-thani" → "Jumada Al-Thani", "Dhu al-Qi'dah" → "Dhu Al-Qi'dah", "Dhu al-Hijjah" → "Dhu Al-Hijjah". Tests and goldens that show these months may need updating.
* `SDGACard.expandable`: the chevron now points down when the card is collapsed and up when it is expanded (it was the other way round), like `SDGAAccordionList`. An expandable card with a title and no actions is shorter: the toggle is a 16px chevron at the end of the title row instead of a 44px icon button on a row of its own, so a collapsed card with a one-line title is 60px high instead of 120px (92 instead of 152 with a one-line description). Screenshot and golden tests of expandable cards may need updating, and tests that tap the expand `SDGAButton` of a card without actions should tap the card (its title) instead.
* `SDGAInlineAlert` no longer casts a shadow. It used `SDGAShadows.shadow3XL`, the largest shadow (heavier than a card's), on every inline alert in the page flow; it now sits flat with its border, as an inline element. `SDGANotificationToast`, which floats, keeps its shadow. Screenshot and golden tests of inline alerts need updating.
* `SDGAContentSwitcher(scrollable: false)`: a label too long for its segment now wraps onto a second line between words (and the switcher grows taller) instead of being ellipsized on one line; a segment whose longest word doesn't fit an equal share is widened to fit it, and when the words don't fit side by side the switcher scrolls. `SDGAInlineAlert` actions larger than 32px (medium or large buttons) are no longer clipped, so the alert grows to fit them. Short labels and small alert actions look the same as before.
* Screen readers now announce a selectable card as checked or not checked (and as disabled when it is); before, only its label and tap action were announced. The checkbox inside the card no longer handles taps itself: a tap on it selects through the card as anywhere else on the card.

## 1.5.0
* **Requirements**: requires `sdga_icons: ^1.1.0`, whose directional icons (arrows, chevrons, undo/redo, send, …) mirror in right-to-left text on their own. **Breaking for apps that flip these icons themselves**: they now show backwards in Arabic. This also affects apps still on 1.4.0, because `^1.0.0` resolves to 1.1. Search for `Transform.flip`, `matchTextDirection` and RTL ternaries around arrow and chevron icons (for example `isRtl ? arrowLeft : arrowRight`) and remove them. `flutter_localizations` (from the Flutter SDK) is now a regular dependency, for `SDGATestApp` in the new `testing.dart` library; the main library doesn't import it.
* **New widgets**:
  * `SDGADescriptionList` and `SDGADescriptionItem`: label/value rows for request details, profiles and receipts. The value sits at the end edge of the row's direction even when its own text runs left to right (IBANs, e-mails, "+966 5…"); `SDGADescriptionItem.text` detects the value's direction. Values can be any widget (tags, links, amounts). Rows stack on narrow screens and with large text, and each row is read as "label, value". A row on its own (in a plain `Column`) keeps the list's row padding; `padding` changes it.
  * `SDGAAmount`: an amount in Saudi riyals with the new Riyal sign (U+20C1). The sign is always on the left of the number, in Arabic and English, as SAMA's guidelines ask. `SDGAAmount.span` and `SDGAAmount.formatWithSymbol` put an amount inside other text, `SDGAAmount.formatRangeWithSymbol` writes a range ("⃁ 100–500") as one left-to-right run, and screen readers hear "3,000 Saudi riyals" / "3,000 ريال سعودي" (`SDGAAmount.semanticsLabelOf` gives the same text for your own semantics, with Arabic plural forms by value). The package bundles the `SDGARiyal` font, the sign from Fasila Sans (SIL Open Font License) in the seven weights of IBM Plex Sans Arabic (about 2 KB each), as tall as the digits and as heavy as their strokes, so a bold amount gets a bold sign. Every `SDGATextStyle` uses it as its default `fontFamilyFallback`, so `SDGARiyal.symbol` renders in any SDGA text.
  * `SDGAOtpInput` and `SDGAOtpFormField`: a verification code or PIN input with one cell per digit over a single text field, so SMS autofill, paste, backspace and screen readers work as for one field. The digits always run left to right, Eastern Arabic digits are turned into 0-9, `onCompleted` fires on the last digit, and `obscureText` hides a PIN. The menu paste inserts like Cmd/Ctrl+V, and a pasted whole code replaces the digits. The field fills its width, so an error never moves the cells, and `textAlign: TextAlign.center` centers the label, cells and helper or error together (`SDGAInputHelper` gains `textAlign` for this). It works inside `AlertDialog` and other intrinsic-size parents, and `SDGAOtpFormField` restores its code with `restorationId`.
  * `SDGAEmptyState`: a centered empty, no-results or error message with a neutral featured icon, a title, a description and actions. `liveRegion: true` announces it when it replaces content, for errors and no results.
  * `SDGABottomActionBar`: a screen's main actions, in a row with the primary at the end, stacking with the primary on top when they don't fit. The default is a bar fixed to the bottom for long screens (`SDGAScaffold.bottomNavigationBar`); `.inline` ends a short screen's content inside `SliverFillRemaining(hasScrollBody: false)`, at the bottom on phones and above the keyboard, and right under the content from 600 wide.
  * `SDGAPageBody` and `SDGAPageHeading`: a screen's scrolling body and main heading. `SDGAPageBody` adds the DGA side padding (16 below 600 wide, 32 from 600) and centers the content at `compactWidth` (480: sign in, verification, result), `formWidth` (720, the default: forms, details) or `wideWidth` (1280: lists, home); its `actions` end a short screen's content in an `SDGABottomActionBar.inline`, so the `SliverFillRemaining` recipe isn't written by hand. `SDGAPageHeading` is the Display-style title, read as a heading, with an optional description and a leading featured icon, centered and announced (`liveRegion`) on result screens.
  * `SDGADatePickerFormField`: a tap-to-pick date field for a `Form` that opens `showSDGADatePicker`, for Gregorian and Hijri. It is generic over the calendar's date type, so with `HijriCalendarDelegate` (or `SDGADatePickerFormField.hijri`) every date and the `validator`, `onSaved` and `onChanged` values are typed `HijriDateTime`. It's one screen-reader button and opens from the keyboard.
  * `showSDGARatingSheet` and `SDGARatingSheet`: a ready-made "rate this service" bottom sheet (1–5 stars and an optional comment) for the satisfaction rating DGA asks for after a transaction. It returns an `SDGAServiceRating`, or null when skipped or closed; the app sends it and thanks the user.
* **Form fields**: new `SDGARadioGroupFormField`, `SDGACheckboxFormField`, `SDGADropdownFormField` and `SDGAFileInputFormField`, so radios, checkboxes, dropdowns and file uploads join `Form` validation, saving and reset, each showing its error in its own DGA style. `SDGAMultiselectDropdownFormField` does the same for a multiselect dropdown, and `SDGACheckboxGroupFormField` with `SDGACheckboxGroupOption` for a "select all that apply" question: labeled checkboxes with one error under the group and a group name for screen readers. Both group fields take the group's `label` (or `labelText`), a `helperText` for the whole group (read as its hint) and a `semanticLabel`. `SDGAFileInput` gains `errorText` and `error` for an error with the whole input.
  * `SDGARadioGroupFormField.options` builds the radios from `SDGARadioGroupOption`s (value, label, helper text, enabled), like the checkbox group.
  * `SDGADatePickerFormField`, `SDGADropdownFormField` and `SDGAMultiselectDropdownFormField` take a `value` held by a parent (a cubit): the field follows it when it changes, without calling `onChanged` or counting as user interaction, and `reset()` returns to it. No more `didChange` after the frame. (Unlike Material's deprecated `DropdownButtonFormField.value`, which only set the initial value.)
  * `SDGADatePickerFormField` shows and validates a date outside `firstDate`–`lastDate` (an old record); the picker opens on the nearest date it accepts. It gains `readOnly`.
  * "Upload again" on a failed file in `SDGAFileInputFormField` opens the field's `pickFile`/`pickFiles` and puts the new file in the failed one's place, unless you handle it with `onReuploadFile`.
  * A validator that returns an empty string marks any SDGA form field invalid without a message and without the space for one, for a message shown elsewhere (a file row's own error, a summary).
* **Inputs**: new `SDGAWesternDigitsFormatter` turns Eastern Arabic, Persian and fullwidth digits into 0-9 as they're typed, so `FilteringTextInputFormatter.digitsOnly` fields (national ID, mobile) accept what an Arabic number pad types. `SDGARatingBar` gains `semanticFormatterCallback`, so screen readers hear "3 of 5 stars" instead of "3.0". `SDGARadioGroupFormField(enabled: false)` disables the radios inside it.
* **Filtration**: `SDGAFilterSection.textRange` gains `prefixText`, so the Riyal sign can stay on the left of the number in English as well as Arabic.
* **Testing**: new `package:sdga_design_system/testing.dart`. `loadSDGAFonts()` loads IBM Plex Sans Arabic, the Riyal sign font and the sdga_icons fonts, so golden tests show real text and icons instead of boxes, and `SDGATestApp` wraps a widget in an SDGA-themed, localized app for `tester.pumpWidget` (light or dark, `en` or `ar`, text scale).
* **Fixes**:
  * `SDGAStepper`: a vertical stepper keeps its steps at the start edge (right in RTL), and on first build it no longer scrolls enclosing scroll views to the current step, so a timeline further down a page opens at the top.
  * `SDGARatingBar(allowFractions: false)` with no rating offers screen readers an increase to one star, not half a star, and no decrease.
  * Radio and checkbox helper text and alerts start under the label instead of being centered.
  * The day numbers in the calendar grid of Hijri date pickers (calendar and range) follow `HijriCalendarDelegate.useArabicNumerals`, like the header, instead of the app locale. New `HijriCalendarDelegate.formatDay`.
  * `SDGAFilterSection`'s title is a heading node of its own, so screen readers no longer read the content around it as part of the heading.
  * `SDGACarouselArrow` relies on sdga_icons 1.1.0 to mirror its arrows in RTL.
  * The error from `SDGATheme.of` and `SDGAColorScheme.of` explains that `package:material_ui`'s `MaterialApp`, `Theme` and `ThemeData` (Flutter 3.50+) are different classes the package can't see; use `package:flutter/material.dart`.
* **Localizations**: new `SDGALocalizations` texts for the amount and OTP screen-reader labels and the rating sheet, in English and Arabic. They have English defaults, so subclasses written for 1.4.0 keep compiling.
* **Visual changes**: `SDGAFileInput.multiple` has a red dashed border when it has an error. Every `SDGATextStyle` now has a font fallback (`SDGARiyal.fontFamily`), so a style is no longer `==` to the same style from 1.4.0 or to one you built by hand: **tests that compare whole `TextStyle`s and code that uses styles as map keys or in `switch`es will see differences**. Compare the fields you mean (`fontSize`, `fontWeight`, `color`) instead.
* **Example app**: pages for every new widget and a "Form validation" page. The screen patterns use the new widgets, and sign in, the verification code and the result screen put their actions at the end of the content. Amounts use the Riyal sign instead of "SAR" and "ر.س". Two-finger scrolling on macOS trackpads and the Magic Mouse works.
* **AI assistant skill**: covers every new widget and form field. `SKILL.md` names the package version it was written for (`metadata.version`), so a copied skill can be checked against `pubspec.lock`. New `references/icons.md` lists every sdga_icons name by category with keywords and RTL marks, so agents grep it instead of guessing names (regenerate it with `dart run tool/generate_icon_index.dart`). New guidance on `material_ui` (Flutter 3.50+), Western and Eastern Arabic digits in dates, testing and share images rendered off-screen, and when to use a fixed action bar or actions at the end. Ten new evals: a details screen with mixed-direction values, an OTP step, list states, a share-image receipt, Arabic dates, a service page, a multi-step application, a rating after a transaction, golden tests, and the new form fields in a `Form`. The migration scanner flags icon flips that sdga_icons 1.1.0 makes wrong, and says it is for existing apps, not rewrites.

## 1.4.0
* **New widgets**, built from the DGA Figma library:
  * `SDGAChip`: filter (`onSelected`), action (`onPressed`) and removable (`onDeleted`) chips in brand, neutral and on-color styles and three sizes. The delete button is focusable and shows a tooltip. A chip without callbacks is a static label; `enabled: false` shows it disabled.
  * `SDGAProgressBar`: a linear progress bar built on `LinearProgressIndicator`, with a label, helper text, a percentage (large size), success and error states, animated value changes and an indeterminate mode.
  * `SDGACircularProgressBar`: a progress ring built on `CircularProgressIndicator`, in five sizes and primary, neutral, success and error styles, with a percentage or feedback icon in the center and an optional caption.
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
  * The dark `buttons.backgroundBlack*` colors (used by `SDGAButtonStyle.primaryNeutral`) are now a gray ramp (neutral 500 to 800) instead of the light values, so dark-mode neutral buttons are visible on dark surfaces, for example in banners, dialogs, date pickers and file inputs. `SDGAContentSwitcher`'s selected segment states follow.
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
* **AI migration scanner**: New read-only Claude Code subagent, `agents/sdga-migration-scanner.md`. It scans a Flutter app and reports what can move to `sdga_design_system`: setup gaps, widgets with SDGA equivalents, hard-coded colors, text styles and spacing, icons, and RTL and Hijri risks. The report includes effort estimates and a suggested migration order.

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
* **Behavior changes**:
  * Checkbox, radio and switch layouts use an 8px gap between the control and the label, helper and alert text, all aligned.
  * Read-only checkboxes and radios keep the normal label color, and screen readers announce them as read-only, not disabled.
  * `SDGAMenu` defaults to `AlignmentDirectional.bottomStart` and mirrors in RTL. On web it honors `position`, `alignment` and `alignmentOffset`, so dropdowns open below the field.
  * `SDGAMenu.builder` without a tight width is 240px wide. It used to throw.
  * A controlled `SDGADropdownInput` can be cleared by setting `value` back to `null`.
  * `showSDGAModal` keeps clear of the status bar (the default top gap is the toolbar height plus the status bar), rises above the keyboard, and mirrors its header in RTL. Drag tracks the finger 1:1 on all platforms.
  * `SDGAAppBar` derives the status-bar style from `AppBarTheme.systemOverlayStyle` or `backgroundColor`, and shows a close button on `fullscreenDialog` routes.
  * `SDGAAvatarGroup` applies its `size` and `square` to the avatars it shows. `type` is documented as having no effect.
  * Destructive buttons honor `onColor`.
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
  * The dot-style stepper tick is centered.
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
