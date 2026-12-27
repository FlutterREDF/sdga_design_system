# Actions and display widgets

Reference for `SDGAButton`, `SDGALink`, `SDGATag`, `SDGAChip`, `SDGABadge`, `SDGAAvatar`, `SDGAAvatarGroup`, `SDGAFeaturedIcon`, `SDGAFeedbackIcon`, `SDGASpinner`, `SDGAProgressBar`, `SDGACircularProgressBar`, `SDGASkeleton` (with `SDGASkeletonBox`, `SDGASkeletonCircle`, `SDGASkeletonLine`), `SDGABanner`, `SDGACard`, `SDGAAccordionList`, `SDGAContentSwitcher`, `SDGAPagination`, `SDGAAction`, `SDGADivider`, `SDGAVerticalDivider`, `SDGAPlaceholder`, `SDGAScaffold`, `SDGAExpandIcon`, `SDGAAnimatedWidget`, `SDGACarousel` (with `SDGACarouselIndicator`, `SDGACarouselArrow`), `SDGAEmptyState`, `SDGABottomActionBar`, `SDGAAmount` (with the Riyal sign, `SDGARiyal`) and `SDGADescriptionList` (with `SDGADescriptionItem`). All signatures and defaults below come from `lib/src/widgets/**`.

## Contents

1. [Shared setup and enums](#1-shared-setup-and-enums)
2. [SDGAButton](#2-sdgabutton)
3. [SDGALink](#3-sdgalink)
4. [SDGATag](#4-sdgatag)
5. [SDGAChip](#5-sdgachip)
6. [SDGABadge](#6-sdgabadge)
7. [SDGAAvatar and SDGAAvatarGroup](#7-sdgaavatar-and-sdgaavatargroup)
8. [SDGAFeaturedIcon](#8-sdgafeaturedicon)
9. [SDGAFeedbackIcon](#9-sdgafeedbackicon)
10. [SDGASpinner](#10-sdgaspinner)
11. [SDGAProgressBar](#11-sdgaprogressbar)
12. [SDGACircularProgressBar](#12-sdgacircularprogressbar)
13. [SDGASkeleton and skeleton shapes](#13-sdgaskeleton-and-skeleton-shapes)
14. [SDGABanner](#14-sdgabanner)
15. [SDGACard](#15-sdgacard)
16. [SDGAAccordionList and SDGAAccordion](#16-sdgaaccordionlist-and-sdgaaccordion)
17. [SDGAContentSwitcher](#17-sdgacontentswitcher)
18. [SDGAPagination](#18-sdgapagination)
19. [SDGAAction](#19-sdgaaction)
20. [SDGADivider and SDGAVerticalDivider](#20-sdgadivider-and-sdgaverticaldivider)
21. [SDGAPlaceholder](#21-sdgaplaceholder)
22. [SDGAScaffold](#22-sdgascaffold)
23. [SDGAExpandIcon](#23-sdgaexpandicon)
24. [SDGAAnimatedWidget](#24-sdgaanimatedwidget)
25. [SDGACarousel, SDGACarouselIndicator and SDGACarouselArrow](#25-sdgacarousel-sdgacarouselindicator-and-sdgacarouselarrow)
26. [SDGAEmptyState](#26-sdgaemptystate)
27. [SDGABottomActionBar](#27-sdgabottomactionbar)
28. [SDGAAmount and the Riyal sign](#28-sdgaamount-and-the-riyal-sign)
29. [SDGADescriptionList and SDGADescriptionItem](#29-sdgadescriptionlist-and-sdgadescriptionitem)
30. [SDGAPageBody and SDGAPageHeading](#30-sdgapagebody-and-sdgapageheading)
31. [SDGASectionHeading](#31-sdgasectionheading)
32. [SDGALtrText: LTR values in RTL text](#32-sdgaltrtext-ltr-values-in-rtl-text)

---

## 1. Shared setup and enums

```dart
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart'; // SDGAIconsStroke/SDGAIconsSolid are NOT re-exported
```

- Every widget reads colors with `SDGAColorScheme.of(context)`, so the app theme must be built with `ThemeData(...).applySDGATheme()`.
- Text style, icon size and icon color come from `DefaultTextStyle`/`IconTheme` set by the widget. Pass a plain `Text('...')` / `Icon(SDGAIconsStroke.x)` and do not set `style`, `size` or `color` yourself.
- Directional icons from `sdga_icons` (horizontal and diagonal arrows and chevrons, undo/redo, reply, send, help, indent, lists, …) mirror in RTL on their own (`matchTextDirection: true`, since sdga_icons 1.1.0), as Material's do. Use one icon for one meaning (`arrowLeft01` for back, `arrowRight01` for forward) and **don't** flip it yourself (no `Transform.flip`, no picking left or right from `Directionality`): that mirrors it twice. Since sdga_icons 1.2.0 `logout01`/`login01`, import/export and call/message icons mirror too. Icons with a physical direction (`textAlignLeft`, `rotateLeft01`, gestures) don't mirror.

| Enum | Values | Used by |
|---|---|---|
| `SDGAWidgetSize` | `small`, `medium`, `large` | buttons, feedback icon, accordion, pagination, chip, progress bar, skeleton rectangle, carousel arrows and dots |
| `SDGAWidgetStyle` | `neutral`, `brand`, `onColor` | link, spinner, chip, progress bar (no `onColor`) |
| `SDGAWidgetColor` | `neutral`, `info`, `success`, `warning`, `error` | featured icon, feedback icon |
| `SDGAAlertType` | `neutral`, `success`, `info`, `warning`, `error` (each has `.color` -> `SDGAWidgetColor`) | banner |

On-color variants (`onColor: true` or `SDGAWidgetStyle.onColor`) are for dark or brand backgrounds, for example `SDGAColorScheme.of(context).backgrounds.saFlag`.

---

## 2. SDGAButton

**Use for** any tappable action: text button, icon-only button, destructive action, menu trigger, close or dismiss, FAB. Disabled = `onPressed == null && onLongPress == null`.

### Constructors

| Constructor | Style param (type, default) | Size param (type, default) | Content params |
|---|---|---|---|
| `SDGAButton()` | `style: SDGAButtonStyle = primaryBrand` | `size: SDGAWidgetSize = large` | `child`, `leadingIcon`, `trailingIcon` |
| `SDGAButton.destructive()` | `style: SDGADestructiveButtonStyle = primary` | `size = large` | `child`, `leadingIcon`, `trailingIcon` |
| `SDGAButton.icon()` | `style: SDGAButtonStyle = primaryBrand` | `size = large` | **required** `icon` |
| `SDGAButton.destructiveIcon()` | `style: SDGADestructiveButtonStyle = primary` | `size = large` | **required** `icon` |
| `SDGAButton.fab()` | `style: SDGAFabButtonStyle = primaryBrand` | none (always large) | **required** `icon`, optional `child` (extended FAB) |
| `SDGAButton.menu()` | `style: SDGAButtonStyle = primaryBrand` | `size = large` | `child`, `leadingIcon`; trailing chevron is automatic (`arrowDown01`) |
| `SDGAButton.close()` | none | `size: SDGACloseButtonSize = large` | optional `icon` (default `Icon(SDGAIconsStroke.cancel01)`) |

Common params (all constructors): `onPressed`, `onLongPress`, `onHover(bool)`, `onFocusChange(bool)`, `canRequestFocus = true`, `focusNode`, `autofocus = false`, `statesController`, `isSemanticButton` (null is treated as true), `tooltip` (String, wraps in `SDGATooltip`).
`onColor = false` and `removeBackground = false` exist on every constructor except `.menu` (forced to false there).
`maxLines` (`int?`, default null) exists on the constructors with a label: the default, `.destructive`, `.fab` and `.menu`.
`loading = false` and `loadingLabel` (a `String?`, not a `Widget`, because it is read to screen readers only) exist on every constructor except `.menu` and `.close` (see [Loading](#loading)).
`badge` (`SDGABadge?`) and `badgeLabel` (`String?`) exist on `.icon` only (since 2.0.0, see [Badge](#badge)).

### Enums

| Enum | Values |
|---|---|
| `SDGAButtonStyle` | `primaryNeutral`, `primaryBrand`, `secondary`, `secondaryOutline`, `subtle`, `transparent` |
| `SDGADestructiveButtonStyle` | `primary`, `secondary`, `secondaryOutline`, `subtle`, `transparent` |
| `SDGAFabButtonStyle` | `primaryNeutral`, `primaryBrand`, `secondary` (`.normalStyle` maps to `SDGAButtonStyle`) |
| `SDGACloseButtonSize` | `xSmall` (20px), `small` (24), `medium` (32), `large` (40) |

Sizes: standard/destructive/fab min height 32/40/44 (small/medium/large). Icon buttons are fixed squares of 24/32/44. Menu is min 24/32/40 tall. Icon sizes are 16/20/24 (menu 12/16/20). Text is `textExtraSmallMedium` / `textSmallMedium` / `textMediumMedium`.

```dart
SDGAButton(
  style: SDGAButtonStyle.primaryBrand,
  size: SDGAWidgetSize.medium,
  leadingIcon: const Icon(SDGAIconsStroke.add01),
  loading: isSubmitting,
  onPressed: _submit,
  child: const Text('Submit'),
)
```

### Badge

Since 2.0.0. `SDGAButton.icon(badge: SDGABadge(count: n))` draws the badge over the button's top end corner (4 px outside it, mirrored in RTL); the button keeps its size and taps on the badge reach the button. Screen readers hear the `tooltip` and then `badgeLabel`, by default the localized "3 unread" / "3 غير مقروءة" (`SDGALocalizations.badgeCountLabel`), or "New" / "جديد" (`badgeDotLabel`) for a dot (`SDGABadge()`, count null or 0). The badge shows "99+" from 100; the label uses the real count. With `loading`, the value is "3 unread, Loading".

```dart
SDGAButton.icon(
  style: SDGAButtonStyle.secondary,
  icon: const Icon(SDGAIconsStroke.notification01),
  tooltip: 'الإشعارات',
  badge: unread > 0 ? SDGABadge(count: unread) : null,
  onPressed: _openNotifications,
)
```

In the app bar use `SDGAAppBarAction.icon(badge:)` ([navigation.md §3](navigation.md#3-sdgaappbaraction)). Pass `badge: null` when there is nothing unread rather than a zero count, which draws a dot.

### Loading

`loading: true` shows that the button's action is running (sending a form, saving). A spinner replaces the label and icons, centered and in the label's color (white on `primaryBrand`, red on destructive `secondary`, …): 16 px on `small` buttons, 20 px otherwise, with a 150 ms cross-fade. The button keeps its exact width and height, so nothing moves.

While loading, taps, long presses and Enter/Space are ignored (no double submit), but the button is **not** disabled: it keeps its colors (no pressed/hover change), stays focusable and keeps focus. Screen readers still hear the label and "button", then `loadingLabel` (default `SDGALocalizations.buttonLoadingLabel`, "Loading" / "جارٍ التحميل") as the value, with no tap action; it's announced once when loading starts.

```dart
// Cubit state → button. Keep onPressed set: the button ignores it while loading.
BlocBuilder<ApplicationCubit, ApplicationState>(
  builder: (context, state) => SDGAButton(
    loading: state.isSubmitting,
    loadingLabel: 'جارٍ الإرسال', // optional, overrides "جارٍ التحميل"
    onPressed: () => context.read<ApplicationCubit>().submit(),
    child: const Text('إرسال الطلب'),
  ),
)
```

- **Never swap the button for an `SDGASpinner`** (`isSubmitting ? SDGASpinner() : SDGAButton(...)`): the layout jumps and screen readers lose the button. Use `loading:`.
- Don't also pass `onPressed: isSubmitting ? null : submit`: a button without callbacks is disabled, so it grays out and drops focus (it still shows the spinner, in disabled colors).
- `.menu` and `.close` have no `loading`: a menu that loads its options shows that in the menu, and closing shouldn't wait.

### Gotchas
- `SDGAButton.destructive*` honors `onColor`: on-color danger labels, disabled colors and focus rings; `primary` becomes a white fill with a red label.
- `removeBackground` only changes the resting background. Hover, pressed and focus backgrounds still apply.
- Icon-only variants (`.icon`, `.destructiveIcon`, `.close`, `.fab` without child) have no accessible label. Pass `tooltip:` (which is also the semantic message) or wrap the button in `Semantics(label: ...)`.
- `.fab` is a plain widget: pass it to `Scaffold.floatingActionButton` yourself. Its corners are fully rounded. `.close` is also fully rounded; everything else uses `radiusSmall`.
- No `selected` param. Drive a selected look through `statesController.update(WidgetState.selected, true)`.
- **Long labels wrap.** A `Text` label shrinks to the width the button gets and wraps onto more lines (centered), and the button grows taller; it never gets shorter than its size. `maxLines: 1` keeps one line with an ellipsis; use it only for short, known labels, because text cut off at large text sizes can't be read. A `Text` with its own `maxLines` wins. Any label gets the width left by the icons, as in Flutter's buttons, so give a `Row` label `mainAxisSize: MainAxisSize.min` or it stretches the button to the full width. Give a full-width button bounded width (e.g. `SizedBox(width: double.infinity, ...)`) rather than an unbounded `Row`.

#### DGA usage
- One primary action per screen. High emphasis → `SDGAButtonStyle.primaryBrand` (or `primaryNeutral`); medium → `secondary` / `secondaryOutline`; low → `subtle` / `transparent`. Every other action on the screen uses medium or low emphasis.
- Don't use a button to move to another page; use `SDGALink` or `SDGATabBar`. Buttons perform actions or open other components (menu, dialog).
- Irreversible actions (delete data, cancel an important process) → `SDGAButton.destructive*`, and confirm first with `showSDGADialog` + `SDGAAlertDialog`.
- `SDGAButton.menu` only opens a list of options (`SDGAMenu`). Don't bury critical actions in a menu. `SDGAButton.close` is for dismissing dialogs, banners and panels.
- Size: `large` for primary or emphasized actions, `medium` for standard ones, `small` only for tight spaces. Only `large` meets the 44 px target; see [design-guidelines.md §4.5](design-guidelines.md#45-touch-targets).
- Label the button with the action it performs. Leading icon when the icon should draw attention first; trailing icon when it only supplements the label (e.g. a forward arrow). Icons must come from `sdga_icons` ([§5](design-guidelines.md#5-iconography)).
- Icon-only buttons (`.icon`, `.destructiveIcon`, `.close`) need an unambiguous icon and a `tooltip:` (it becomes the accessible label).
- Placement: group related actions together, put the primary action at the bottom of forms or in a prominent position, keep the same position across screens, and leave whitespace between buttons.
- The six states (Default, Hovered, Pressed, Selected, Focused, Disabled) are built in; don't restyle them (DGA checklist #12). Disable with `onPressed: null`; use Selected only for toggle buttons (there's no `selected:` flag; drive it through `statesController`, e.g. `controller.update(WidgetState.selected, isOn)`).
- On brand or dark backgrounds pass `onColor: true` (DGA checklist #2).
- FAB (`SDGAButton.fab`): reserve it for the single most important action on a screen. Give it a descriptive `tooltip:` (e.g. 'إنشاء طلب جديد', not 'FAB'), or pass `child` for an extended FAB when the icon alone isn't clear. Don't let it cover content: add bottom padding to the scroll view under it.

---

## 3. SDGALink

**Use for** navigation-style text actions, standalone or inline in text.

`SDGALink({style = SDGAWidgetStyle.brand, size = SDGALinkSize.medium, inline = false, visited = false, onPressed, onLongPress, onHover, onFocusChange, focusNode, autofocus = false, statesController, icon, child})`

| Param | Notes |
|---|---|
| `style` | `neutral`, `brand`, `onColor` |
| `size` | `SDGALinkSize.small` (textSmallRegular, icon 16), `SDGALinkSize.medium` (textMediumRegular, icon 20) |
| `inline` | adds an underline; with an `icon` and a `Text`/`Text.rich` label the icon flows after the last word |
| `visited` | uses the visited color when at rest |
| `icon` | rendered **after** `child`, with an 8px gap |

```dart
SDGALink(
  icon: const Icon(SDGAIconsStroke.link02),
  onPressed: () => launchUrl(uri),
  child: const Text('Learn more'),
)
```

Gotchas: it is disabled when both callbacks are null. Semantics are set to `link: true`. There is no padding; the focus ring is drawn outside the bounds (`strokeAlignOutside`). A long `Text` label wraps onto more lines inside bounded width. Where the icon goes: with `inline: true` and a `Text`/`Text.rich` label, the icon is a `WidgetSpan` after the last word, so it follows the label onto its last line (its size stays the `IconTheme`'s, not scaled with text); a non-inline link, or one with any other label widget, keeps the icon in a row beside the label's first line. Either way the link is its own widget, not part of a paragraph's text: it doesn't flow with surrounding text, so put it in a `Wrap` or after the paragraph rather than mid-sentence.

#### DGA usage
- Use for navigation: another screen, another site, a resource or a section of the same page. For actions use `SDGAButton`.
- A link to an external page must carry the external-link icon: `icon: const Icon(SDGAIconsStroke.linkSquare01)` (DGA checklist #14). Also say so to screen readers, e.g. `Text('بوابة الوزارة', semanticsLabel: 'بوابة الوزارة، يفتح خارج التطبيق')`.
- Link text must describe the destination. Avoid "click here" or "go to"; if the visible text is generic ("read more"), give the `Text` a fuller `semanticsLabel`.
- Links inside body text use `inline: true` (underline), so they don't rely on color alone ([design-guidelines.md §2.3](design-guidelines.md#23-dont-rely-on-color-alone)).
- Set `visited: true` for destinations the user has already opened (the app has to track this; the widget doesn't).
- States Default, Hovered, Pressed, Focused, Visited and Disabled are built in; don't restyle them (DGA checklist #14). Use `style: SDGAWidgetStyle.onColor` on brand or dark backgrounds.

---

## 4. SDGATag

**Use for** labeling or categorizing (standard tag), compact icon tags, and item status (status tag). Tags are not interactive.

| Constructor | Params (defaults) |
|---|---|
| `SDGATag()` | **required** `label`; `color = SDGATagColor.neutral`, `size = SDGATagSize.medium`, `outline = false`, `rounded = false`, `leadingIcon`, `trailingIcon` |
| `SDGATag.icon()` | **required** `icon`; `color`, `size`, `outline`, `rounded` (same defaults) |
| `SDGATag.status()` | **required** `label`; `status = SDGATagStatus.neutral`, `size = medium`, `style = SDGATagStyle.inverted`, `hideDot = false` |
| `SDGATag.customStatus()` | **required** `label`; `backgroundColor`, `textColor`, `dotColor` (null hides the dot), `size = medium`, `style = inverted` |

| Enum | Values |
|---|---|
| `SDGATagColor` | `neutral`, `success`, `error`, `warning`, `onColor`, `info` |
| `SDGATagSize` | `medium`, `small`, `extraSmall` (icons 18/14/10) |
| `SDGATagStatus` | `neutral`, `error`, `success`, `warning`, `info` |
| `SDGATagStyle` | `inverted` (solid), `subtle` (light), `ghost` (no background, colored dot) |

```dart
const SDGATag.status(
  status: SDGATagStatus.success,
  style: SDGATagStyle.subtle,
  label: Text('Approved'),
)
```

Gotchas: status tags (including `customStatus`) are always pill-shaped with no border. `customStatus` uses `backgroundColor` for both `inverted` and `subtle` (no light variant can be derived), and `ghost` drops the background. Pass `textColor` too; it is always respected. Use `SDGATagColor.onColor` only on dark or brand backgrounds.

#### DGA usage
- Status colors are for status only. Use `SDGATag.status()` (or `SDGATag` with `success`/`error`/`warning`/`info`) when the tag reports a state that needs attention: approved, rejected, pending, processing. For categories and general labels use `SDGATagColor.neutral` (DGA checklist #26). A brand/primary tag color is not exposed by the package.
- Request statuses: use one mapping across the app, so a color means the same thing on every list and detail page:

  | Status | `SDGATagStatus` |
  |---|---|
  | new, submitted, under review, in progress, scheduled | `info` |
  | action needed (missing documents, payment due, a correction) | `warning` |
  | approved, completed, paid, issued | `success` |
  | rejected, canceled by the agency, expired, failed | `error` |
  | draft, canceled by the user, closed, archived | `neutral` |

  The color follows what the user has to do, not the agency's internal step: "waiting for you" is `warning` even when the agency calls it "pending", and everything the user just waits on is `info`. Keep the label text distinct too (DGA #6: color is never the only cue).
- Status tag styles: `SDGATagStyle.inverted` for important or critical status, `subtle` for a gentle cue, `ghost` for secondary, low-prominence status. Standard tags: plain neutral, or `outline: true` for a lighter look.
- Labels are short words that name a state or category ('مكتمل', 'قيد المراجعة'). Don't let them truncate: no fixed width, no `maxLines` cut-offs. A label longer than the available width wraps onto more lines.
- Let tags hug their label. Don't stretch them (e.g. inside `Expanded` or a full-width `SizedBox`).
- Group related tags together (a `Wrap` with `spacingSM`/`spacingMD`), and don't mix unrelated statuses in one cluster.
- Place a tag next to the content it describes.
- `SDGATag` is display-only. Don't wrap it in a gesture detector to make it tappable or removable.

---

## 5. SDGAChip

**Use for** filters, multi-select values, suggestions and small actions: a compact label the user can select, press or remove. For a status or category that can't be tapped use `SDGATag` ([§4](#4-sdgatag)).

`SDGAChip({required Widget label, leadingIcon, trailingIcon, selected = false, ValueChanged<bool>? onSelected, VoidCallback? onPressed, VoidCallback? onDeleted, deleteIcon, String? deleteButtonTooltipMessage, style = SDGAWidgetStyle.brand, size = SDGAWidgetSize.large, rounded = true, enabled = true, focusNode, autofocus = false})`

What the chip does depends on which callbacks are set:

| Callbacks | Kind | Behavior |
|---|---|---|
| `onSelected` | filter chip | a tap calls `onSelected(!selected)`; the parent rebuilds with the new `selected`. Reports `selected` to screen readers. |
| `onPressed` | action chip | a tap calls `onPressed` |
| `onDeleted` (alone or with one of the above) | input / removable chip | adds a delete button in the trailing slot; with `onDeleted` alone only that button reacts |
| none | display only | not tappable or focusable, keeps its normal (not disabled) colors |

| Param | Notes |
|---|---|
| `onSelected` / `onPressed` | mutually exclusive (asserted) |
| `trailingIcon` | can't be combined with `onDeleted` (asserted); the delete button takes the trailing slot. Change its icon with `deleteIcon` (default `Icon(SDGAIconsStroke.cancel01)`). |
| `deleteButtonTooltipMessage` | the delete button's tooltip (an `SDGATooltip`, shown on long press or mouse hover while the chip is enabled) and its semantics label; the tooltip adds no second label. Defaults to `MaterialLocalizations.deleteButtonTooltip`. |
| `style` | `brand` (green, DGA "Primary"), `neutral` (gray), `onColor` (on brand/image backgrounds) |
| `size` | `large` 32px high (icon 18, `textMediumMedium`), `medium` 24 (icon 14, `textExtraSmallMedium`), `small` 20 (icon 10, `textExtraExtraSmallSemiBold`). Grows taller with the system text size. |
| `rounded` | `true` = pill (`radiusFull`), `false` = `radiusSmall` corners |
| `enabled` | `false` uses the disabled colors and ignores taps, including the delete button |

```dart
Wrap(
  spacing: SDGANumbers.spacingMD,
  runSpacing: SDGANumbers.spacingMD,
  children: [
    for (final city in cities)
      SDGAChip(
        label: Text(city),
        selected: selected.contains(city),
        onSelected: (v) => setState(() => v ? selected.add(city) : selected.remove(city)),
      ),
  ],
)

SDGAChip(
  style: SDGAWidgetStyle.neutral,
  leadingIcon: const Icon(SDGAIconsStroke.location01),
  label: const Text('الرياض'),
  onDeleted: () => removeCity('الرياض'),
)
```

Gotchas:
- Stateless in practice: `selected` is owned by the parent. Update it in `onSelected`.
- The label is forced to one line with an ellipsis. Under bounded width a long label truncates; in a `Wrap` or `Row` the chip hugs its label.
- With `onDeleted` and no `deleteButtonTooltipMessage`, the chip reads `MaterialLocalizations`, so it needs a `MaterialApp` (or `Localizations`) above it.
- The delete button is a separate focusable node (Tab moves from the chip to its delete button; Enter/Space activates either). Its tap area covers the gap before the icon, the chip's end padding and the chip's full height (the chip looks the same); that is still under the 44px target, so leave space around removable chips.
- The chip and its delete button draw a 3px focus ring 1px outside their edge (the delete button's ring is around the icon only). The chip's ring shows only when the chip itself has focus, not its delete button.
- Interactive chips use `SDGAAction` (no ripple, 100ms color transitions; `onColor` chips change instantly). No `tooltip` param.

#### DGA usage
- Chip vs tag: a chip is interactive (select, filter, act, remove); `SDGATag` is a non-interactive label or status. Don't use a display-only chip where a tag fits, and don't make a tag tappable. To pick exactly one of a few views use `SDGAContentSwitcher`.
- Typical uses: filtering a result list (filter chips with `onSelected`, e.g. on a search results page, DGA checklist #10), showing values the user entered or picked that can be removed (`onDeleted`), and quick actions (`onPressed`).
- Style: `brand` (default) is the DGA Primary chip; `neutral` for lower emphasis; `onColor` only on brand, dark or image backgrounds (DGA checklist #2).
- States Default, Hovered, Pressed, Selected, Focused and Disabled are built in; don't restyle them. Disable with `enabled: false`, not by dropping the callbacks (that keeps the normal colors).
- Labels are short (one or two words). Use a leading icon to categorize the chip; the trailing slot is for the delete button or a secondary-action icon.
- Accessibility: the label `Text` is the chip's accessible name, interactive chips are announced as buttons and filter chips as selected/unselected. For removable chips pass a specific `deleteButtonTooltipMessage` (e.g. 'إزالة الرياض') rather than the generic "Delete"; it is both the visible tooltip and the label screen readers hear.
- Size: `large` (32px) is the most comfortable; `medium` and `small` are for dense desktop layouts. None reaches 44 px, so leave spacing between chips ([design-guidelines.md §4.5](design-guidelines.md#45-touch-targets)). Avoid `small` for body content, as its text is very small.
- Use chips sparingly. A long row of chips adds clutter; group related ones in a `Wrap`.

---

## 6. SDGABadge

**Use for** notification counts or a dot on nav items and icons.

`SDGABadge({int? count, SDGATagColor color = SDGATagColor.error})`

| `count` | Render |
|---|---|
| `null` or `0` | 12x12 dot, no text |
| 1-9 | 16x16 circle (grows with the text size) |
| 10-99 | 16px high pill |
| >= 100 | "99+" |

```dart
Stack(clipBehavior: Clip.none, children: [
  const Icon(SDGAIconsStroke.notification01),
  const PositionedDirectional(top: -4, end: -4, child: SDGABadge(count: 3)),
])
```

Gotchas: on an icon button or app-bar action, use their `badge:` parameter (since 2.0.0, §2 [Badge](#badge)), which places it and adds "3 unread" to the button's screen-reader label; overlay it yourself only elsewhere. Text is always `texts.onColorPrimary`. Negative counts are not validated. The badge grows with the text size; on an icon button and in `SDGANavigationBar` up to 1.34 times, so it doesn't hide the icon. Where you overlay it yourself, do the same with `MediaQuery.withClampedTextScaling(maxScaleFactor: 1.34, child: badge)`.

---

## 7. SDGAAvatar and SDGAAvatarGroup

**Use for** representing a user with initials, an icon or an image.

| Constructor | Params |
|---|---|
| `SDGAAvatar()` | **required** `type: SDGAAvatarType`; `size = SDGAAvatarSizes.tiny`, `square = false`, `initials`, `initialsWidget`, `icon`, `image`. Asserts that the field matching `type` is provided. |
| `SDGAAvatar.initials()` | `size`, `square`, `initials` (String) or `initialsWidget` |
| `SDGAAvatar.icon()` | `size`, `square`, **required** `icon` |
| `SDGAAvatar.image()` | `size`, `square`, **required** `image` (Widget; use `BoxFit.cover`) |

`SDGAAvatarType`: `initials`, `icon`, `image`.
`SDGAAvatarSizes` (outer size / icon size): `tiny` 24/16, `extraSmall` 32/24, `small` 40/32, `medium` 48/32, `large` 64/40, `extraLarge` 80/56, `huge` 120/80. All sizes draw a white border of 2px, or 4px for `huge`.

`SDGAAvatarGroup({required List<SDGAAvatar> avatars, size = SDGAAvatarSizes.tiny, stacked = true, square = false, alignment = Alignment.center})`. It shows as many avatars as fit the width; the last visible slot becomes "+N". (`type` was removed in 2.0.0.) Under unbounded width (e.g. in a `Row`) it sizes itself to fit all avatars.

```dart
SDGAAvatarGroup(
  size: SDGAAvatarSizes.small,
  avatars: [
    for (final u in users)
      SDGAAvatar.image(size: SDGAAvatarSizes.small,
          image: Image.network(u.photo, fit: BoxFit.cover)),
  ],
)
```

Gotchas (group):
- The group's `size` and `square` override those of every child avatar (each is rebuilt at the group's size and shape).
- An empty `avatars` list builds (nothing shown). Bounded width is only needed if you want overflow into "+N".
- `alignment` works in RTL: `AlignmentDirectional.centerStart` is the right edge, while a physical `Alignment.centerRight` stays on the right.

#### DGA usage
- Only the three approved contents (DGA checklist #31): `SDGAAvatar.image` for the user's own or system photo, `SDGAAvatar.initials` from the user's name, `SDGAAvatar.icon` when the user hasn't set a photo or the system doesn't allow one. Don't customize the shape, border or colors.
- Size by context. DGA "small" 24/32 px → `SDGAAvatarSizes.tiny` / `extraSmall` (table cells, compact components); DGA "medium" 40/48 → `small` / `medium` (the default for profile panels, cards, list tiles); DGA "large" 64/80/120 → `large` / `extraLarge` / `huge`, used sparingly. The package names are one step smaller than the DGA's.
- Circle is the standard shape; `square: true` is the rectangular alternative. Pick one per screen.
- Groups: `stacked: true` overlaps the avatars, `stacked: false` spaces them.
- Give image avatars the user's name for screen readers: `Image.network(url, semanticLabel: name, fit: BoxFit.cover)`, or wrap the avatar in `Semantics(label: name, image: true)`.

---

## 8. SDGAFeaturedIcon

**Use for** a decorative icon in a colored container (card headers, empty states).

`SDGAFeaturedIcon({size = SDGAFeaturedIconSizes.large, style = SDGAFeaturedIconStyle.dark, color = SDGAWidgetColor.success, circular = false, required Widget icon})`

| Enum | Values |
|---|---|
| `SDGAFeaturedIconStyle` | `dark` (solid color background, on-color icon), `light` (pale 50-shade background, colored icon), `outline` (no background, colored border and icon) |
| `SDGAFeaturedIconSizes` (box/icon) | `small` 32/16, `medium` 40/20, `large` 48/24, `extraLarge` 56/28 |

```dart
const SDGAFeaturedIcon(
  icon: Icon(SDGAIconsStroke.checkmarkCircle02),
  circular: true,
  style: SDGAFeaturedIconStyle.light,
  color: SDGAWidgetColor.success,
)
```

`dark` is the solid saturated background with an on-color icon; `light` is the pale tint with a colored icon.

#### DGA usage
- Any standalone icon larger than 24 px must be a featured icon, used at its own sizes and colors (DGA checklist #6). Don't scale a bare `Icon` up instead.
- `color` defaults to `SDGAWidgetColor.success`. Status colors are for status only, so for decorative or classifying use (card headers, empty states, categories) pass `color: SDGAWidgetColor.neutral` (DGA checklist #6). A brand/primary color is not exposed by the package.
- Icon choice, sizes and labeling: see [design-guidelines.md §5](design-guidelines.md#5-iconography).

---

## 9. SDGAFeedbackIcon

**Use for** a status glyph (success, error, info, warning, confirmation) drawn with a painter. It is used inside banners and alerts.

| Constructor | Params (defaults) |
|---|---|
| `SDGAFeedbackIcon()` | `type = SDGAFeedbackIconType.success`, `color = SDGAWidgetColor.success`, `size = SDGAWidgetSize.large`, `addRing = false`, `outlineBorder = false`, `useTriangle = false`, `iconFillColor` |
| `SDGAFeedbackIcon.customColor()` | **required** `Color iconColor`; `type`, `size`, `useTriangle`. **Forces `outlineBorder = true`**, no ring, no fill. |
| `SDGAFeedbackIcon.customSize()` | **required** `double size`; `type`, `color`, `addRing`, `outlineBorder`, `useTriangle`, `iconFillColor` |

`SDGAFeedbackIconType`: `success`, `error`, `confirmation`, `info`, `warning`. Size: small 16, medium 20, large 24.

```dart
const SDGAFeedbackIcon(
  type: SDGAFeedbackIconType.warning,
  color: SDGAWidgetColor.warning,
  useTriangle: true,
)
```

Gotchas: `addRing` has no effect when `outlineBorder` is true. Ring colors come from the theme (`backgrounds.neutral100` / `info50` / `success50` / `warning50` / `error50`), so they follow dark mode. Changing `iconFillColor` repaints. On web the glyph cut-out is filled with `backgrounds.white` unless you pass `iconFillColor`. `type` and `color` are independent, so set both.

#### DGA usage
- Use it only to signal a real status (success, error, warning, info, confirmation) and keep `color` matched to `type`; don't use it as a decorative icon (DGA checklist #6). For decoration use `SDGAFeaturedIcon` with `SDGAWidgetColor.neutral`.
- Pair it with text that states the status, since color and shape alone aren't enough ([design-guidelines.md §2.3](design-guidelines.md#23-dont-rely-on-color-alone), [§5](design-guidelines.md#5-iconography)).

---

## 10. SDGASpinner

**Use for** indeterminate loading.

`SDGASpinner({style = SDGAWidgetStyle.brand, size = SDGASpinnerSizes.small, semanticsLabel, semanticsValue})`

`SDGASpinnerSizes` (diameter/stroke): `tiny` 20/2, `extraSmall` 24/2, `small` 28/2, `medium` 32/3, `large` 36/3, `extraLarge` 40/3, `huge` 44/4.

```dart
const SDGASpinner(size: SDGASpinnerSizes.medium, semanticsLabel: 'Loading')
```

Gotchas: it is indeterminate only, with no `value`. Use `style: onColor` on dark backgrounds. The stroke is drawn inside the box, so it isn't clipped in tight slots. Semantics use the `loadingSpinner` role.

#### DGA usage
- Size by prominence: DGA XX-Small/X-Small → `SDGASpinnerSizes.tiny` / `extraSmall` for tight spaces or a subtle cue; Small/Medium → `small` / `medium` for most inline loading; Large → `large` when loading is a significant part of the screen; X-Large/XX-Large → `extraLarge` / `huge` for the main focus area or long waits.
- Always pair it with text ('جارٍ تحميل البيانات…'), or at least pass `semanticsLabel:`. To have the message announced without moving focus, wrap the text in `Semantics(liveRegion: true, ...)`.
- Don't move focus to the spinner; it isn't focusable and shouldn't be.
- For long operations, say how long it may take or offer a cancel button (`SDGAButton`, `secondaryOutline`).
- Use the built-in component as is (DGA checklist #46). The spinner doesn't pause when the platform's reduce-motion setting (`MediaQuery.disableAnimationsOf`) is on.
- When progress can be measured use `SDGAProgressBar` / `SDGACircularProgressBar` instead; when the layout of the loading content is known use `SDGASkeleton` ([§11](#11-sdgaprogressbar)-[§13](#13-sdgaskeleton-and-skeleton-shapes)).

#### Spinner, progress bar or skeleton
- **Spinner** (`SDGASpinner`): indeterminate and short, when neither the amount of work nor the shape of the result is known (a button action, a dialog fetching data).
- **Progress bar** (`SDGAProgressBar`, `SDGACircularProgressBar`): determinate, when you can report how much is done (uploads, downloads, processing). Give it a `value`.
- **Skeleton** (`SDGASkeleton`): when content with a known layout is loading (a list, a card, a profile). It keeps the layout stable and reads as faster than a spinner.
- Use one indicator per loading region; don't stack a spinner on top of a skeleton.

---

## 11. SDGAProgressBar

**Use for** the DGA "Linear Progress Bar": a horizontal bar that shows how far a task has got (upload, download, processing, form submission), with an optional label above and helper text below.

`SDGAProgressBar({double? value, Widget? label, String? labelText, Widget? helper, String? helperText, showPercentage = true, size = SDGAWidgetSize.small, style = SDGAWidgetStyle.brand, success = false, error = false, String? semanticsLabel, String? semanticsValue})`

The bar is a Material `LinearProgressIndicator` with DGA colors. `value`, `semanticsLabel` and `semanticsValue` mean what they do on `LinearProgressIndicator`; Material 3's `trackGap` and stop indicator are always turned off, whatever the app's `ProgressIndicatorTheme` says.

| Param | Notes |
|---|---|
| `value` | 0.0-1.0, clamped. `null` = indeterminate (animated). Changes animate over 300ms (`easeInOut`). |
| `labelText` / `label` | above the bar; only one (asserted). `labelText` renders an `SDGALabel` and is also the default `semanticsLabel`; a `label` widget is not. Whenever the bar has a semantics label (`labelText` or `semanticsLabel`), the visible label is hidden from screen readers, so `semanticsLabel` replaces it and nothing is read twice. |
| `helperText` / `helper` | below the bar, after an icon (help icon; check mark when `success`; "X" when `error`). Only one (asserted). |
| `showPercentage` | shows the percentage inside the fill, **only** on `size: large`, only with a non-null `value`, and only when the fill is wide enough for the text |
| `size` | bar thickness: `small` 4px (default), `medium` 8, `large` 16 (grows with the text size so the percentage fits). Also sets the label and helper text sizes. |
| `style` | `brand` (green, DGA Primary) or `neutral` (dark gray). `onColor` asserts. |
| `success` / `error` | the outcome: the whole bar fills in the success/error color and the helper text takes that color and icon. Not both (asserted). |
| `semanticsValue` | defaults to `value` as a whole percentage ("50"). A custom value must be a number from 0 to 100; a trailing "%" is stripped. |

```dart
SDGAProgressBar(
  value: sent / total,
  size: SDGAWidgetSize.large,
  labelText: 'رفع الملف report.pdf',
  helperText: '2.4 MB من 4.8 MB',
)

// after a failure
const SDGAProgressBar(
  value: 0.3,
  error: true,
  labelText: 'رفع الملف report.pdf',
  helperText: 'انقطع الاتصال، حاول مرة أخرى',
)
```

Gotchas:
- It needs a bounded width (it stretches to fill). Inside a `Row` wrap it in `Expanded`. It works under intrinsic-size parents such as `IntrinsicHeight`.
- While `success` or `error` is true the bar is drawn full, but the percentage text and semantics still report the real `value`. An indeterminate bar that ends in success/error reports only its label (no value).
- Reduce motion (`MediaQuery.disableAnimationsOf`): the indeterminate animation is paused on a mid-track segment and value changes jump instead of animating.
- The fill starts at the start edge, so it runs right to left in RTL.
- The percentage label shows the target value straight away while the fill is still animating to it.

DGA usage for both progress bars is at the end of [§12](#12-sdgacircularprogressbar).

---

## 12. SDGACircularProgressBar

**Use for** the DGA "Circular Progress Bar": a ring that shows a task's progress, with the percentage (or other short content) and an optional caption in the center. Good for dashboard metrics and prominent single-task progress.

`SDGACircularProgressBar({double? value, size = SDGACircularProgressBarSize.extraLarge, style = SDGACircularProgressBarStyle.primary, Widget? label, showLabel = true, Widget? caption, String? semanticsLabel, String? semanticsValue})`

The ring is a Material `CircularProgressIndicator` (`value`, `semanticsLabel` and `semanticsValue` behave as there; `trackGap` and `padding` are forced off). Differences: the arc starts at 9 o'clock and grows clockwise (mirrored in RTL), its round ends stay inside the arc, and a value of 0 draws no dot.

| Enum | Values |
|---|---|
| `SDGACircularProgressBarSize` (diameter/stroke) | `extraSmall` 64/4, `small` 80/7, `medium` 120/10, `large` 160/14, `extraLarge` 200/20 (default). `.diameter`, `.strokeWidth`, `.supportsCaption` (false for `extraSmall` and `small`). |
| `SDGACircularProgressBarStyle` | `primary` (green arc), `neutral` (dark gray arc), `success` (full green ring, check icon), `error` (full red ring, "X" icon) |

| Param | Notes |
|---|---|
| `value` | 0.0-1.0, clamped; `null` spins (indeterminate) and hides the default percentage. Changes animate over 300ms. |
| `label` | replaces the center content (default: rounded percentage such as `50%`, or the check/"X" icon for `success`/`error`). Gets the size's bold style, one line. |
| `showLabel` | `false` hides the label (and the default percentage or icon) |
| `caption` | short text under the label, max 2 lines, colored by style. Asserts on `extraSmall` and `small`. Merged into the accessible label. |
| `semanticsValue` | defaults to the rounded percentage; a custom value must be a number from 0 to 100 (trailing "%" stripped) |

```dart
const SDGACircularProgressBar(
  value: 0.72,
  size: SDGACircularProgressBarSize.medium,
  caption: Text('المستخدمون النشطون'),
)

const SDGACircularProgressBar(
  style: SDGACircularProgressBarStyle.success,
  size: SDGACircularProgressBarSize.small,
  semanticsLabel: 'اكتمل الرفع',
)
```

Gotchas:
- The widget is a fixed square of `size.diameter`. The center content scales down (never overflows) at large text sizes.
- `success` and `error` always draw a full ring; `value`, if given, is still announced. Without a `value` they announce no number, so give them a `semanticsLabel` or `caption` that states the outcome.
- The whole widget is one semantics node (`MergeSemantics`): progress value plus `semanticsLabel` and caption.
- Reduce motion (`MediaQuery.disableAnimationsOf`): value changes jump, and the indeterminate spin (`value: null`) pauses on a still, short arc, as `SDGAProgressBar` does.

#### DGA usage (progress bars)
- Use a progress bar when the task's progress can be measured: pass `value` and update it. Use `value: null` only while the amount isn't known yet (e.g. before the upload size arrives); for short, unmeasured waits use `SDGASpinner`.
- Linear vs circular: `SDGAProgressBar` for tasks inside a flow (file uploads, data processing, form submission); `SDGACircularProgressBar` for a single prominent figure (a completion rate, a dashboard metric). For progress through named steps use `SDGAStepper` (see [navigation.md](navigation.md)).
- Always label the task: `labelText:` on the linear bar (it becomes the accessible label), `semanticsLabel:`/`caption:` on the circular one. Use `helperText:` for detail such as size done or time left.
- Show the outcome with `success: true` / `error: true` (circular: `SDGACircularProgressBarStyle.success` / `error`) and say it in words in `helperText` / `caption`; the color and icon alone aren't enough ([design-guidelines.md §2.3](design-guidelines.md#23-dont-rely-on-color-alone)). For an error, tell the user what to do next.
- Style: `brand`/`primary` by default, `neutral` for lower emphasis. On-color progress bars are not exposed by the package.
- Size the linear bar by prominence: `small` (4px) inline, `medium` for standard emphasis, `large` when the percentage should show inside the bar.
- Screen readers get the progress-bar role, range 0-100 and the current value from the Material indicator. Value updates aren't announced automatically; for the outcome, wrap the status text in `Semantics(liveRegion: true, ...)` so it's announced without moving focus. Progress bars are not focusable; don't move focus to them.
- Use the built-in components as they are (DGA checklist #46).

---

## 13. SDGASkeleton and skeleton shapes

**Use for** placeholders that outline content while it loads (lists, cards, profiles, images), so the screen isn't blank and the layout doesn't jump when the content arrives.

Build a rough outline from `SDGASkeletonBox`, `SDGASkeletonCircle` and `SDGASkeletonLine`, and wrap it in one `SDGASkeleton`, which drives a single shared animation for every placeholder below it.

`SDGASkeleton({required Widget child, animation = SDGASkeletonAnimation.backAndForth, enabled = true, Color? baseColor, Color? highlightColor, Duration? period, String? semanticLabel})`

| Param | Notes |
|---|---|
| `animation` | `SDGASkeletonAnimation.backAndForth` (default, the DGA design): each placeholder has a gradient of `backgrounds.neutral200/300/400` at 20% opacity whose ends swap and back. `sweep`: a shimmer band moves across the whole skeleton; **every** opaque widget in `child` (text, icons, images) is painted as a silhouette. |
| `enabled` | `false` stops the animation on its first frame. The placeholders stay visible; replace the `SDGASkeleton` to show content. |
| `baseColor` / `highlightColor` | backAndForth: the two gradient ends (middle is halfway between). sweep: the color outside / inside the band (defaults `backgrounds.neutral100` / `neutral25`). |
| `period` | one cycle; defaults to 2s (backAndForth) or 1.5s (sweep) |
| `semanticLabel` | everything below is hidden from screen readers; set this (e.g. 'جارٍ التحميل') to announce the skeleton as one node |

Shapes:

| Constructor | Params (defaults) |
|---|---|
| `SDGASkeletonBox()` | `width`, `height`, `borderRadius` (default 8px). A null `width`/`height` fills the parent in that direction (needs bounds). |
| `SDGASkeletonBox.square()` | **required** `double size` (DGA sizes 24, 48, 64, 80, 120, 170, 240); `borderRadius`. Default radius 2px below 64, 4px below 120, 8px below 240, 16px from 240. |
| `SDGASkeletonBox.rectangle()` | `size = SDGAWidgetSize.large` (height 40/32/24 for large/medium/small), `short = false`, `width`, `borderRadius`. Long = 320px wide, 4px corners; short = 90/75/59px wide, 8px corners. `width` overrides. |
| `SDGASkeletonCircle()` | **required** `double size` (DGA sizes 24-240) |
| `SDGASkeletonLine()` | `size = SDGASkeletonLineSize.large`, `width`, `widthFactor`, `lines = 1`, `lastLineWidthFactor`, `spacing = SDGANumbers.spacingLG` (12px between lines) |
| `SDGASkeletonLine.text()` | `style`, `text`, `width`, `widthFactor`, `lines = 1`, `lastLineWidthFactor`. Sized from `style` (merged with `DefaultTextStyle`, text scale applied) so N placeholder lines take the height of N lines of text; with `text`, as wide as that sample text. |

Presets (since 2.0.0), with the same `animation`, `enabled`, `baseColor`, `highlightColor`, `period` and `semanticLabel` params:

| Constructor | Draws |
|---|---|
| `SDGASkeleton.form({int fields = 4, bool heading = false, ...})` | with `heading`, first an `SDGAPageHeading` (title line in `displayExtraSmallSemiBold`, a description line, 24 below); then per field, a label line sized like an `SDGALabel` (`textSmallRegular`, scales with text), 8 above a 40 px input box with 4 px corners; fields 16 apart; full width |
| `SDGASkeleton.card({int lines = 3, SDGACardEffect effect = SDGACardEffect.shadow, ...})` | a real `SDGACard(effect:)` with a half-width title line and a `lines`-line paragraph (last line 60%) in the card's title/description text sizes; `lines: 0` = title only |

```dart
SDGAPageBody(
  children: [SDGASkeleton.form(fields: 5, semanticLabel: 'جارٍ التحميل')],
)

Column(
  spacing: SDGANumbers.spacingLG,
  children: [for (var i = 0; i < 4; i++) SDGASkeleton.card(lines: 2)],
)
```

| Enum | Values |
|---|---|
| `SDGASkeletonAnimation` | `backAndForth`, `sweep` |
| `SDGASkeletonLineSize` | `large` (22px), `small` (14px); `.height` |

```dart
SDGASkeleton(
  semanticLabel: 'جارٍ تحميل الطلبات',
  child: Row(
    children: [
      const SDGASkeletonCircle(size: 48),
      const SizedBox(width: SDGANumbers.spacingLG),
      const Expanded(
        child: SDGASkeletonLine(size: SDGASkeletonLineSize.small, lines: 2, lastLineWidthFactor: 0.6),
      ),
    ],
  ),
)
```

Gotchas:
- `SDGASkeletonLine` and size-less `SDGASkeletonBox` take the full width (or height) their parent allows; inside a `Row` wrap them in `Expanded`, or set `width` / `widthFactor`. `width` and `widthFactor` can't both be set; `lines > 0` and the factors must be in (0, 1] (asserted).
- `lastLineWidthFactor` also applies when `lines == 1`.
- Shapes work without an `SDGASkeleton` above them but are static (first frame of `backAndForth`, default colors).
- The animation stops (first frame) when `enabled: false`, when reduce motion is on (`MediaQuery.disableAnimationsOf`) and while a `TickerMode` above is off (e.g. a hidden route).
- With `backAndForth`, non-skeleton widgets inside `child` render as they are; with `sweep` they become silhouettes. Either way they're excluded from semantics.
- Both animations follow the reading direction (start to end edge, right to left in RTL) and follow dark mode through the theme colors.

#### DGA usage
- Use a skeleton when you know the layout of the content that's loading (lists, cards, feeds, dashboards, profiles); mirror that layout closely with the DGA shapes: circles for avatars and logos, squares for thumbnails and icons, rectangles for buttons, fields and banners, lines for text.
- Keep `SDGASkeletonAnimation.backAndForth` (the DGA "Animated Gradient"); `sweep` is a package extra.
- Replace the whole skeleton with the real content when it arrives (e.g. with an `AnimatedSwitcher`). Don't leave skeleton parts behind or mix them with loaded content in one block.
- Accessibility: pass `semanticLabel:` (e.g. 'جارٍ تحميل المحتوى، يرجى الانتظار') so screen readers know content is loading; the shapes themselves are already hidden and never take focus. When it's swapped for content the skeleton leaves the semantics tree with it.
- Motion: the built-in animation is subtle and stops for reduce motion; don't speed it up with a short `period`, and use `enabled: false` if the user should be able to pause it.
- Make the skeleton responsive like the content: use `Expanded`, `widthFactor` or `SDGASkeletonLine.text` rather than fixed widths that truncate on phones.
- Don't recolor the placeholders; the default neutral colors are the approved contrast (DGA checklist #46).

---

## 14. SDGABanner

**Use for** a full-width page-level message with an optional link, button and dismiss. For inline or field-level messages use the alerts module instead.

`SDGABanner({type = SDGAAlertType.success, showIcon = true, title, titleWidget, content, contentWidget, onDismissPressed, onLinkPressed, onButtonPressed, linkChild, buttonChild, lineProgress})`. It asserts `content != null || contentWidget != null`.

| Param | Notes |
|---|---|
| `title` / `titleWidget` | the bold **lead text** shown inline before the message on the same line (DGA "Important:"), not a separate title row. The widget wins over the string. |
| `content` / `contentWidget` | the message (one of them is required) |
| `linkChild` + `onLinkPressed` | neutral underlined (`inline: true`) `SDGALink`, placed after the message |
| `buttonChild` + `onButtonPressed` | small `primaryNeutral` `SDGAButton`, after the link |
| `onDismissPressed` | non-null adds a medium close button (no background) at the top end, centered on the first line, and the screen-reader dismiss action |
| `lineProgress` | `Animation<double>?`, how much of the bottom line to draw from the start edge (0 to 1); null draws it full. `showSDGABanner` uses it for its countdown |

Layout (DGA "Notification"): icon, bold lead text, message, then link and button flow on one line when they fit. With plain `title`/`content` strings the lead and message are one paragraph, so a long message wraps under the lead text; with `titleWidget`/`contentWidget` they are two items in a `Wrap`. The link and button follow the message and move to the next line (and stack) when they don't fit. The content is inset 48px on each side (24px when the screen is narrower than 600px; the dismiss side keeps 48px for the close button) with 8px vertical padding, so a one-line banner is 56px high. It has 2px corners (`radiusExtraSmall`), a type-tinted background and a 2px colored line along the bottom edge (drawn over the padding, so it doesn't add height).

```dart
SDGABanner(
  type: SDGAAlertType.warning,
  title: 'تنبيه:',
  content: 'ستتوقف الخدمات للصيانة الليلة من 12 إلى 2 صباحًا.',
  linkChild: const Text('التفاصيل'),
  onLinkPressed: _openDetails,
  onDismissPressed: () => setState(() => _show = false),
)
```

Gotchas:
- Write `title` as a short lead ending in punctuation ("تنبيه:", "Important:"); with the string `title` the space after it is added for you. It is not a heading.
- The link and button only appear when their `*Child` is set. A null callback renders them disabled.
- Icons: neutral and info show the info glyph, success a check, error a warning (exclamation) circle, warning a triangle. `showIcon: false` hides it.
- The 600px breakpoint reads `MediaQuery.sizeOf(context).width` (the screen), not the banner's own width.
- It is wrapped in `Semantics(container: true, liveRegion: true)`, so screen readers announce it when it appears. Don't add another live region around it.
- To show a banner for a while over the top of the screen instead of in the layout, use `showSDGABanner` (see [overlays-and-feedback.md](overlays-and-feedback.md) §11). Don't build an `OverlayEntry`/`Timer` or use `MaterialBanner`.
- The close button is read as "Close" ("إغلاق"), from `MaterialLocalizations.closeButtonTooltip`.

#### DGA usage
`SDGABanner` is the DGA "Notification" (also called Banner): a prominent message at the top of the page.
- Use it for high-priority, persistent messages at the top of the page (DGA checklist #18). Temporary feedback → `SDGANotificationToast`; persistent messages inside a task flow or section → `SDGAInlineAlert` (see [overlays-and-feedback.md](overlays-and-feedback.md)).
- Pick `type` by meaning: `success` for a completed action, `error` for failures that need correcting, `warning` for a problem that needs action, `info` for supplementary information or system updates, `neutral` for general notices with no urgency. Note that the default is `success`.
- Place it above the page content, full width, not in the middle of a form.
- `title` is a short bold lead ("مهم:"); `content` gives the message and what to do next. Keep the whole banner to a sentence or two of clear, short language.
- Make it closeable with `onDismissPressed` unless the user must not ignore it (DGA checklist #18). Don't auto-hide a banner in the page; for a short-lived top-of-screen notice use `showSDGABanner`, which times it out with a visible countdown.
- Use the link for "go to the relevant page" and the button for an action. Don't show several banners at once.
- It is already a live region, so it's announced when it appears after the page has loaded; don't wrap it in another `Semantics(liveRegion: true)` (it would be announced twice) and don't move focus to it.

---

## 15. SDGACard

**Use for** grouping related content and actions. It comes in three flavours: normal, selectable (checkbox or radio) and expandable. Selectable and expandable cards are **stateless**: the parent owns `isSelected`/`isExpanded`.

| Constructor | Specific params |
|---|---|
| `SDGACard()` | `onTap`, `primaryAction`, `secondaryAction`, `enabled = true`, `onFocusChange` (`ValueChanged<bool>?`), `focusNode`, `autofocus = false` |
| `SDGACard.selectable()` | **required** `isSelected`, **required** `onSelectionChanged` (`ValueChanged<bool>?`; null disables the card); `indicator = SDGASelectableIndicator.checkbox` (`.radio` for a single choice); `onFocusChange`, `focusNode`, `autofocus = false`, `Widget? headerAction` (since 2.0.0; needs a `title` or `description`) |
| `SDGACard.expandable()` | **required** `isExpanded`, **required** `expandedChild`, **required** `onExpandedChanged` (null disables the toggle); `padExpandedChildHorizontally = true`, `primaryAction`, `secondaryAction`, `Widget? headerAction` (since 2.0.0; needs a `title`) |

Shared: `effect = SDGACardEffect.shadow`, `image`, `imageAspectRatio = 16/9`, `icon`, `title`, `description`, `child`, `semanticContainer = true`, `padChildHorizontally = true`.

`SDGACardEffect`: `shadow`, `noShadow`, `stroke`.

Layout order: image, icon, title + description, child, then (expanded child), then bottom actions (secondary before primary, in a horizontal scroll) and, for an expandable card that has actions or no title, the expand icon button. Title uses `textLargeBold`; description, child and expandedChild use `textMediumRegular`.

Expandable card layouts:
- **Title, no actions** (the usual one): the card's header (image, icon, title and description, from the card's top edge) is the toggle. A 16px chevron sits at the end of the title row, centered on the title's first line (the title wraps before it); it points down when collapsed and up when expanded, like `SDGAAccordionList`. A tap on the header, or Enter/Space when it has the focus, calls `onExpandedChanged`; the whole card shows the hover, pressed and focus feedback (the focus border is the card's). The `expandedChild` opens downwards below the header and `child`. A collapsed one-line card is 60px high. Screen readers hear the header as one button named by the title and description, with the expanded state. `child` and `expandedChild` are outside the toggle, so they can hold buttons (an Edit button in the expanded content): these keep their own taps, focus and button nodes, and tapping them doesn't toggle the card.
- **`headerAction`** (since 2.0.0): a widget in the title row, after the title and before the chevron, such as an Edit button or a status tag: "Section title · Edit · ⌄" on one row, also while collapsed (no extra bottom row). It is **not** part of the toggle: tapping it doesn't expand or collapse the card, it keeps its own focus (Tab: header, then the action) and its own button node after the header button. The rest of the header (title, description, chevron, image, icon, padding) still toggles. It is centered on the title's first line; the title and description wrap before it. An action wider than half the row (a long label, or a large text scale) goes below the title and description instead, at the start edge. With an image or icon, these are no longer part of the header button's label (they stay separate nodes). With `primaryAction`/`secondaryAction` it still sits at the end of the title row (no chevron there).
- **With `primaryAction`/`secondaryAction`, or without a `title`**: an icon button with the chevron (down when collapsed) at the end of the bottom row, under the actions; only it toggles the card. It's announced "Expand"/"Collapse" (`MaterialLocalizations.collapsedIconTapHint`/`expandedIconTapHint`) with the expanded state.

Card vs accordion: use `SDGAAccordionList` for FAQs, service conditions and required documents, independent sections the user picks from with one open at a time. Use `SDGACard.expandable` for one object with optional extra details (a request whose history can be shown). A review before submitting shows every step as an open card, or as expandable cards the user can open together, never a one-at-a-time accordion ([screen-patterns.md §5](screen-patterns.md#5-multi-step-application)), because the user must be able to check all of it.

```dart
SDGACard.selectable(
  title: const Text('Basic plan'),
  description: const Text('Up to 5 users'),
  isSelected: _selected,
  onSelectionChanged: (v) => setState(() => _selected = v),
)

SDGACard(
  icon: const SDGAFeaturedIcon(icon: Icon(SDGAIconsStroke.file01),
      circular: true, style: SDGAFeaturedIconStyle.light,
      color: SDGAWidgetColor.neutral), // decorative: neutral, not a status color
  title: const Text('Card title'),
  description: const Text('Some description'),
  secondaryAction: SDGAButton(style: SDGAButtonStyle.secondaryOutline,
      onPressed: () {}, child: const Text('Cancel')),
  primaryAction: SDGAButton(onPressed: () {}, child: const Text('Continue')),
)
```

Review step with Edit in the title row (several sections open together):

```dart
SDGACard.expandable(
  effect: SDGACardEffect.stroke,
  title: const Text('بيانات مقدم الطلب'),
  headerAction: SDGAButton(
    style: SDGAButtonStyle.subtle,
    size: SDGAWidgetSize.small,
    onPressed: () => _goToStep(0),
    child: const Text('تعديل'),
  ),
  isExpanded: _open.contains(0),
  expandedChild: const ApplicantSummary(),
  onExpandedChanged: (v) => setState(() => v ? _open.add(0) : _open.remove(0)),
)
```

Single choice (one card of a group, such as picking a license): `indicator: SDGASelectableIndicator.radio`; the parent keeps the selected value. In a form, prefer `SDGARadioGroupFormField.cards` (forms.md §12), which adds validation, the error, arrow keys and the radio group.

```dart
Column(spacing: SDGANumbers.spacingMD, children: [
  for (final l in License.values)
    SDGACard.selectable(
      indicator: SDGASelectableIndicator.radio,
      effect: SDGACardEffect.stroke,
      title: Text(l.label),
      isSelected: _licence == l,
      onSelectionChanged: (_) => setState(() => _licence = l),
    ),
])
```

Gotchas:
- Selectable indicator: `checkbox` (default) for picking several cards, `radio` for exactly one. A radio card only calls `onSelectionChanged(true)`, when it is not selected yet; tapping the selected card does nothing. The card is announced as a checkbox or as a radio button in a group (checked = `isSelected`). To validate the choice in a form, see `SDGARadioGroupFormField` in forms.md §12.
- Selectable layout: when the title comes first (no `image`/`icon`), the indicator sits at the end of the title row, centered on the title's first line, and the title wraps before it (description and `child` keep the full width). Without a `title`, the `description` comes first and takes the title's place (the indicator is centered on its first line), and screen readers name the card by it. With an `image` or `icon` first, it sits in the top-end corner. It is at the end in RTL too (left in Arabic).
- Selectable `headerAction` (since 2.0.0), such as a "View details" `SDGALink` or a small subtle `SDGAButton` (never in `child`, which is part of the card's checkbox/radio node): it sits at the end of the title row, centered on the first line, **before** the indicator ("Title · View details · ◉"), so the indicator stays at the end edge in line with the other cards'. With an `image`/`icon` the indicator stays in the corner and the action ends the title row. Like the expandable one, an action wider than half the row goes below the title and description, at the start edge: an `SDGALink` or small subtle button stays beside the title on a phone, while a medium outline button often drops below on a narrow screen or at a large text size, so pick the size on purpose. It is **not** part of the selection: tapping it doesn't select the card and doesn't show the card hovered or pressed; it keeps its own focus (Tab: the card, then the action; in a radio group an unselected card is skipped but its action isn't) and its own button/link node after the card's checkbox or radio node. The rest of the card (title, description, image, icon, `child`, padding) still selects it. With an action, the checkbox/radio node is named by the title and description only; `image`, `icon` and `child` are read as nodes of their own.
- Long option names (a long Arabic package or plan name on a radio card) read heavy as a several-line `textLargeBold` title. Give the card a short `title` and put the full name in `description`. A lighter title style (`title: Text(name, style: SDGATextStyles.textMediumBold)`) also works, but the indicator is centered on a first line in the card's default title style (`textLargeBold`), so next to a smaller title it sits a little off; prefer `description` for long names.
- Don't put list tiles in a card: use `SDGAListGroup` ([forms.md §15](forms.md#15-list-tiles)), which has no padding around them and adds the dividers.
- Set `padChildHorizontally: false` when `child` contains a horizontal list, then pad the inner widgets with `SDGANumbers.spacingXL`.
- `enabled: false` grays the card but does **not** disable `primaryAction`/`secondaryAction`. Null their `onPressed` too.
- Expandable: a null `onExpandedChanged` disables only the toggle (the chevron or its button is grayed, the header or button isn't focusable or tappable and is announced as disabled; buttons in `child`/`expandedChild` still work); the card keeps its normal look (`enabled` stays true). The collapsed `expandedChild` is hidden from screen readers and keyboard focus, and the expanded content sits 20px below the content above it.
- A normal card with `onTap` is keyboard-focusable (Tab, then Enter/Space), shows the focus border, and is announced as tappable. Without `onTap` it is not focusable, has no tap semantics and no hover/pressed feedback.
- The `title` is announced as a heading (its own node; on a card with `onTap`, the whole tappable card is the heading, so the title stays in its label) on a normal card and on an expandable card with actions or no title. It is not a heading on a selectable card or a title-row expandable card, where it is the control's label; don't wrap it in `Semantics(header: true)` yourself.

#### DGA usage
- Use a card to group information and actions about one object or concept. Variants: default `SDGACard()`, `SDGACard.selectable()` for picking items (checkbox for several, `indicator: SDGASelectableIndicator.radio` for one), `SDGACard.expandable()` to toggle extra content.
- Actionable cards must show a clear CTA: pass `primaryAction` (and optionally `secondaryAction`) instead of relying on `onTap` alone. CTAs are optional on informational cards (DGA checklist #28).
- Use the predefined looks only: `effect` `shadow` / `noShadow` / `stroke`, with or without `image`, `icon`, `title`, `description` (DGA checklist #28).
- The only permitted adjustments are the alignment of inner elements and the inner spacing when showing several cards together. Don't change radius, colors or borders (DGA checklist #28).
- `icon` is a `SDGAFeaturedIcon` that shows the card's type. Use `SDGAWidgetColor.neutral` unless it reports a status ([§7](#8-sdgafeaturedicon)).
- Extra content in `child` follows the DGA anatomy: an `SDGAAvatar`, `SDGATag`s, a `SDGARatingBar`.
- The DGA anatomy shows ghost/tertiary card actions. In a list or grid of cards give the actions an explicit lower-emphasis `style` (`secondaryOutline`, `subtle`, `transparent`); `SDGAButton`'s default `primaryBrand` on every card breaks the one-primary-per-screen rule ([§2](#2-sdgabutton)).
- States Default, Hovered, Focused and Disabled are built in. Disable with `enabled: false` (normal) or a null `onSelectionChanged` / `onExpandedChanged`, and null the actions' callbacks too.

---

## 16. SDGAAccordionList and SDGAAccordion

**Use for** progressive disclosure: one section open at a time by default, or several with `allowMultipleOpen: true`.

`SDGAAccordion<T>({required Widget title, required Widget body, required T value, bool disabled = false})` is a plain data class, not a widget.

`SDGAAccordionList<T>({size = SDGAWidgetSize.large, iconAffinity = SDGAAccordionIconAffinity.trailing, T? initialOpenAccordionValue, children = const [], SDGAAccordionCallback? expansionCallback, animationDuration = kThemeAnimationDuration, flushPadding = false, flushEndPadding = false, bool allowMultipleOpen = false, Set<T> initialOpenAccordionValues = const {}})`

- `allowMultipleOpen` (since 2.0.0): when true, each accordion opens and closes on its own and `expansionCallback` is called only for the pressed one. `initialOpenAccordionValues` (since 2.0.0) are the ones that start open (combined with `initialOpenAccordionValue`; at most one value without `allowMultipleOpen`, asserted). Turning `allowMultipleOpen` off keeps only the first open one.

- `SDGAAccordionIconAffinity`: `leading`, `trailing`.
- Header min height: small 40, medium 48, large 56.
- `SDGAAccordionCallback = void Function(int accordionIndex, bool isExpanded)`. One at a time, when opening one, it is called first with `(oldIndex, false)`, then `(index, true)`.

```dart
// Several open together: a long FAQ or a review the user compares.
SDGAAccordionList<String>(
  allowMultipleOpen: true,
  initialOpenAccordionValues: const {'eligibility', 'fees'},
  children: const [ /* SDGAAccordion(value: 'eligibility', ...), ... */ ],
)

SDGAAccordionList<int>(
  initialOpenAccordionValue: 1,
  children: const [
    SDGAAccordion(value: 1, title: Text('Eligibility'), body: Text('...')),
    SDGAAccordion(value: 2, title: Text('Documents'), body: Text('...')),
    SDGAAccordion(value: 3, title: Text('Fees'), body: Text('...'), disabled: true),
  ],
)
```

Gotchas: it requires a `Material` ancestor and `MaterialLocalizations` (it asserts both). `value`s must be unique (asserted). Open state is internal; `initialOpenAccordionValue` and `initialOpenAccordionValues` are read only in `initState` (give the list a new `Key` to reset it). Let titles wrap (no `maxLines`), so they stay readable at 200 % text. `flushEndPadding: true` makes the body's end padding match its start padding (16px, or 0 together with `flushPadding: true`).

#### DGA usage
- Use it to fit a lot of content into a small space through progressive disclosure (FAQs, service conditions, required documents). Keep content that every user needs visible instead of collapsed.
- Each title must say clearly what its panel contains, since screen readers announce the header and its expand/collapse state.
- Interactive states (Default, Hovered, Pressed, Focused, Disabled) and Expanded/Collapsed are built in; don't restyle them (DGA checklist #15). Use `disabled: true` on an `SDGAAccordion` for a section that can't be opened.
- One panel at a time suits independent sections the user picks from (FAQs, conditions). For content the user checks or compares section by section (a long FAQ page, a review screen), set `allowMultipleOpen: true`. Use `SDGACard.expandable` cards instead when each section is an object with its own actions, such as a review step with an Edit button in the title row (`headerAction`, [§15](#15-sdgacard)).
- Pick `size` to match the surrounding density (large by default; medium or small in compact layouts).

---

## 17. SDGAContentSwitcher

**Use for** a segmented control that switches between views of the same content.

`SDGAContentSwitcher<T>({required List<T> items, required T? selectedItem, required ValueChanged<T>? onChanged, required String Function(T) getText, scrollable = true, onColor = false, ScrollPhysics? physics, EdgeInsetsGeometry? padding})`. It asserts that `items` is non-empty.

```dart
SDGAContentSwitcher<String>(
  items: const ['day', 'week', 'month'],
  selectedItem: _range,
  getText: (r) => r.toUpperCase(),
  scrollable: false, // equal-width segments
  onChanged: (r) => setState(() => _range = r),
)
```

Gotchas: it is stateless, so update `selectedItem` in `onChanged`. A null `onChanged` disables it. Segments are at least 32 high and grow with the text size; with `scrollable: false` the segments share the width equally while each label's longest word fits, a longer label wraps between words onto a second line (all segments grow to the same height), a segment whose longest word doesn't fit an equal share is widened to fit it, and when the words don't fit side by side (large text) the switcher scrolls with one-line labels; a word is never broken. With `scrollable: true` labels stay on one line and the segments widen. `padding` applies only when `scrollable: true`; `physics` applies to both (a filling switcher scrolls only when its words don't fit). Items are keyed by `ValueKey(item)`, so items must be unique. In an unbounded width `scrollable: false` scrolls.

#### DGA usage
- Use it to switch between related views of the same content, showing one at a time (e.g. list / map, monthly / yearly).
- Use 2 to 4 items. One item is pointless; for more than four, or for separate sections rather than views, use `SDGATabBar`.
- Keep item labels short (one or two words) so the segments fit, especially with `scrollable: false`.
- Always pass a non-null `selectedItem` so one view is visibly selected. States Normal, Hovered, Focused and Selected are built in; don't restyle them (DGA checklist #17).
- Use `onColor: true` on brand or dark backgrounds.

---

## 18. SDGAPagination

**Use for** paging through results (1-based pages).

`SDGAPagination({required void Function(int page)? onPageChange, currentPage = 1, totalPageCount = 1, size = SDGAWidgetSize.medium})`. It asserts `totalPageCount >= 1` and `1 <= currentPage <= totalPageCount`.

Button size: small 24, medium 32, large 40. It shows up to 7 page slots with "..." gaps depending on the available width; under unbounded width (in a `Row` or horizontal scroll view) it shows the full 7.

```dart
SDGAPagination(
  currentPage: _page,
  totalPageCount: 99,
  size: SDGAWidgetSize.large, // 40 px; the default medium is 32 px
  onPageChange: (p) => setState(() => _page = p),
)
```

Gotchas: it is stateless. A null `onPageChange` disables everything. Every control is a labeled button for screen readers; the arrows use the localized `MaterialLocalizations` previous/next page labels, so a `MaterialApp` is needed.

#### DGA usage
- Use it to split a large result set (search results, request lists) into pages the user moves through in order.
- It already has the DGA anatomy (previous, page items, current page, next) and states (Default, Hovered, Current page, Focused). Use it as is (DGA checklist #45).
- The default `size` is `medium` (32 px), below the 44 px touch target: on phones and tablets pass `size: SDGAWidgetSize.large` (40 px, the closest size). `medium` suits a desktop page and `small` (24) dense desktop tables ([design-guidelines.md §4.5](design-guidelines.md#45-touch-targets)).

---

## 19. SDGAAction

**Use for** building custom interactive surfaces with SDGA state handling (hover, pressed, focused, disabled, selected). This is the primitive behind buttons, links, cards and tabs. Prefer the higher-level widgets.

`SDGAAction({child, onTap, onTapDown, onTapUp, onTapCancel, onDoubleTap, onLongPress, onSecondaryTap, onSecondaryTapUp, onSecondaryTapDown, onSecondaryTapCancel, onTertiaryTapDown, onTertiaryTapUp, onTertiaryTapCancel /* middle mouse button, since 2.0.0 */, onHighlightChanged, onHover, borderRadius, boxShadow, WidgetStateProperty<BoxBorder?>? border, WidgetStateProperty<Color?>? backgroundColor, WidgetStateProperty<Gradient?>? gradient, WidgetStateProperty<Color?>? textColor, WidgetStateProperty<TextStyle?>? textStyle, enableFeedback = true, excludeFromSemantics = false, focusNode, canRequestFocus = true, onFocusChange, autofocus = false, bool? selected, mouseCursor, statesController, animationDuration = Duration(milliseconds: 100)})`

```dart
SDGAAction(
  onTap: _open,
  borderRadius: const BorderRadius.all(Radius.circular(SDGANumbers.radiusMedium)),
  backgroundColor: WidgetStateProperty.resolveWith((s) => SDGAUtils.resolveWidgetState(
    s,
    fallback: colors.backgrounds.card,
    hovered: colors.buttons.backgroundNeutralHovered,
    pressed: colors.buttons.backgroundNeutralPressed,
  )),
  child: const Padding(padding: EdgeInsets.all(16), child: Text('Custom')),
)
```

Notes:
- It is enabled if any primary or secondary tap or long-press callback is non-null.
- `textColor` also sets the `IconTheme` color. Gradient wins over `backgroundColor`.
- `SDGAUtils.resolveWidgetState` priority: pressed > disabled > hovered > focused > error > scrolledUnder > dragged > selected > fallback.
- Keyboard Enter/Space runs `onTap` only.
- There is no ripple; style changes are animated (`animationDuration`).
- It sets no button role or label. Wrap it in `Semantics(button: true, label: ...)` yourself.

---

## 20. SDGADivider and SDGAVerticalDivider

`SDGADivider({double? thickness, double? indent, double? endIndent})` and `SDGAVerticalDivider({double? thickness, double? indent, double? endIndent})`. The defaults are thickness 1 and indents 0, and negative values assert. The color is always `borders.neutralPrimary`. Static helper: `SDGADivider.createBorderSide({required Color color, double? width})`.

```dart
const SDGADivider(indent: 16, endIndent: 16)
```

Gotcha: `SDGAVerticalDivider` needs bounded height, for example inside an `IntrinsicHeight` or a fixed-height `Row`.

#### DGA usage
- `SDGADivider` separates sections stacked vertically; `SDGAVerticalDivider` separates columns or items side by side.
- Use dividers consistently across the app for the same kind of break, and don't overuse them; spacing alone often separates content well enough.
- On phones, drop dividers that only add clutter.
- Don't change the color; the fixed `borders.neutralPrimary` is the approved contrast. Dividers are decorative and never take focus.

---

## 21. SDGAPlaceholder

`SDGAPlaceholder({message = 'CONTENT', fallbackWidth = 280.0, fallbackHeight = 280.0, dense = false})`. This is DGA's swap placeholder: a light primary box with a dashed primary border and 4px corners, for prototyping layouts. `dense: true` uses the small (10px regular) message text of DGA's `Size=Small`.

```dart
const SDGAPlaceholder(message: 'MAP')
```

It behaves like Flutter's `Placeholder`: it fills bounded constraints and uses `fallbackWidth`/`fallbackHeight` only where they are unbounded. Colors come from the theme (`borders.primary`, `backgrounds.primary50`, `texts.primary`). Do not ship it.

---

## 22. SDGAScaffold

**Use for** every page. It is a thin wrapper over `Scaffold` that sets `backgroundColor` to `backgrounds.white` and `drawerScrimColor` to `SDGAColors.blackAlpha.alpha30`.

Params mirror `Scaffold`: `appBar`, `body`, `floatingActionButton`, `floatingActionButtonLocation`, `floatingActionButtonAnimator`, `persistentFooterButtons`, `persistentFooterAlignment = AlignmentDirectional.centerEnd`, `drawer`, `onDrawerChanged`, `endDrawer`, `onEndDrawerChanged`, `bottomNavigationBar`, `bottomSheet`, `backgroundColor`, `resizeToAvoidBottomInset`, `primary = true`, `drawerDragStartBehavior = DragStartBehavior.start`, `extendBody = false`, `extendBodyBehindAppBar = false`, `drawerEdgeDragWidth`, `drawerEnableOpenDragGesture = true`, `endDrawerEnableOpenDragGesture = true`, `restorationId`.

```dart
SDGAScaffold(
  appBar: SDGAAppBar(title: const Text('Home')),
  body: const SafeArea(child: HomeBody()),
  floatingActionButton: SDGAButton.fab(
      icon: const Icon(SDGAIconsStroke.add01), onPressed: _create),
)
```

Gotchas: `drawerScrimColor` cannot be overridden. `Scaffold.of(context)` and `ScaffoldMessenger` work as usual, because the widget builds a real `Scaffold`. A `GlobalKey<ScaffoldState>` passed as `key` is forwarded to that inner `Scaffold`, so `key.currentState?.openDrawer()` works. Not every `Scaffold` param is forwarded, for example `drawerBarrierDismissible` and `bottomSheetScrimBuilder`.

---

## 23. SDGAExpandIcon

`SDGAExpandIcon({bool isExpanded = false, double iconSize = 16.0})`. It shows an `arrowDown01` chevron that rotates 180 degrees in 200ms when `isExpanded` changes. `iconSize` must be greater than 0. The color comes from `IconTheme`. It is display-only, so wrap it in a button or `SDGAAction` to make it tappable.

```dart
SDGAExpandIcon(isExpanded: _open)
```

---

## 24. SDGAAnimatedWidget

`SDGAAnimatedWidget<T>({required Duration duration, required T value, required T Function(T? a, T? b, double t) lerp, required Widget Function(BuildContext, T, Widget?) builder, Widget? child})`. This is an implicit animation for any type with a custom lerp. The constructor does not forward `curve`, so it is always linear.

```dart
SDGAAnimatedWidget<Color>(
  duration: const Duration(milliseconds: 200),
  value: _active ? colors.backgrounds.primary : colors.backgrounds.neutral100,
  lerp: (a, b, t) => Color.lerp(a, b, t)!,
  builder: (context, c, child) => ColoredBox(color: c, child: child),
  child: const SizedBox.square(dimension: 24),
)
```

Gotcha: `lerp` is captured when the tween is created. Changing the function later has no effect on a tween that is already running.

---

## 25. SDGACarousel, SDGACarouselIndicator and SDGACarouselArrow

**Use for** the DGA "Carousel": a horizontally swipeable set of slides (images, featured services, news highlights) shown one at a time, with a page indicator (dots) or previous/next arrows.

```dart
SDGACarousel({required List<Widget> children, double? height, SDGACarouselStyle style = SDGACarouselStyle.dots, PageController? controller, ValueChanged<int>? onPageChanged, ScrollPhysics? physics, bool loop = false, bool autoPlay = false, Duration autoPlayInterval = const Duration(seconds: 5), Duration animationDuration = const Duration(milliseconds: 300), Curve animationCurve = Curves.easeInOut, EdgeInsetsGeometry? padding, SDGACarouselArrowStyle arrowStyle = SDGACarouselArrowStyle.primary, SDGAWidgetSize arrowSize = SDGAWidgetSize.large, SDGAWidgetSize indicatorSize = SDGAWidgetSize.medium, SDGACarouselLabelBuilder? semanticLabelBuilder, String? previousSemanticLabel, String? nextSemanticLabel, FocusNode? focusNode, bool autofocus = false, Clip clipBehavior = Clip.hardEdge})

SDGACarousel.builder({required int itemCount, required IndexedWidgetBuilder itemBuilder, /* every other param as above */})  // asserts itemCount >= 0
```

The slides are a `PageView.builder`. `controller`, `onPageChanged`, `physics` and `clipBehavior` mean what they do on `PageView`, and like `PageView` the default constructor takes `children` while `.builder` builds slides on demand. Deliberate differences: horizontal only (no `scrollDirection`, `reverse`, `pageSnapping` or `padEnds` params), and `loop` doesn't scroll endlessly (see below).

| Enum / typedef | Values |
|---|---|
| `SDGACarouselStyle` | `dots` (default; slides with the indicator below, 32px vertical / 24px horizontal padding), `arrows` (slides between a previous and a next arrow, 44px away, same padding, no indicator), `dotsOnly` (compact indicator, no outer padding, for a carousel inside a card) |
| `SDGACarouselArrowStyle` | `primary` (filled brand-green circle, white arrow; same tokens as `SDGAButtonStyle.primaryBrand`), `subtle` (transparent circle, dark arrow, neutral hover/press fill; as `SDGAButtonStyle.subtle`) |
| `SDGACarouselArrowDirection` | `previous`, `next` (logical: `previous` points to the start side, left in English and right in Arabic) |
| `SDGACarouselLabelBuilder` | `String Function(int index, int count)`; `index` is zero-based |

| Param | Notes |
|---|---|
| `height` | height of the slide area only (indicator and padding are added). Null = fill the height left by a **bounded** parent (e.g. `Expanded`, `SizedBox`). |
| `controller` | read the page (`controller.page`), move (`animateToPage`, `jumpToPage`), start elsewhere (`PageController(initialPage: 2)`) or let neighbors peek in (`viewportFraction: 0.9`). The dots follow controller moves. Null = an internal controller at slide 0. |
| `loop` | the arrows and arrow keys wrap from the last slide to the first and back. The wrap animates back across the slides; swiping still stops at either end. Without `loop` the arrows are disabled at the ends. |
| `autoPlay` | moves to the next slide every `autoPlayInterval` (default 5s), and from the last back to the first **even when `loop` is false**. See below for when it pauses. |
| `animationDuration` / `animationCurve` | page change animation for arrows, dots, keys and auto-play (300ms, `easeInOut`). Swipes use the `PageView` physics. |
| `padding` | overrides the style's default padding (32/24px for `dots` and `arrows`, zero for `dotsOnly`) |
| `arrowStyle` / `arrowSize` | arrows of the `arrows` style only. Sizes: `large` 48px circle with 24px icon (default), `medium` 40/16, `small` 32/16 |
| `indicatorSize` | dot diameter: `large` 16, `medium` 12 (default), `small` 8; 8px apart |
| `semanticLabelBuilder` | label of the slide area and of each dot. Default `SDGALocalizations.carouselSlideLabel`: "Slide 2 of 5", or "الشريحة 2 من 5" in Arabic |
| `previousSemanticLabel` / `nextSemanticLabel` | arrow labels. Default `SDGALocalizations.carouselPreviousButtonLabel` / `carouselNextButtonLabel`: "Previous page" / "Next page", or "الصفحة السابقة" / "الصفحة التالية" in Arabic |
| `focusNode` / `autofocus` | the carousel's own focus stop, which handles the arrow keys |

The parts, for building a custom layout around your own `PageView`:

| Constructor | Params (defaults) |
|---|---|
| `SDGACarouselIndicator()` | **required** `int count`, **required** `int currentIndex` (out of range selects no dot); `ValueChanged<int>? onDotPressed` (null = display only, the dots aren't buttons), `size = SDGAWidgetSize.medium`, `padding = EdgeInsets.all(SDGANumbers.spacingLG)`, `semanticLabelBuilder` (default "Page 2 of 4" / "الصفحة 2 من 4"). Static `dotSize(size)`. |
| `SDGACarouselArrow()` | **required** `SDGACarouselArrowDirection direction`, **required** `VoidCallback? onPressed` (null = disabled); `style = SDGACarouselArrowStyle.primary`, `size = SDGAWidgetSize.large`, `String? semanticLabel`, `focusNode`, `autofocus = false`. Static `diameter(size)`, `iconSize(size)`. |

```dart
SDGACarousel.builder(
  height: 200,
  itemCount: services.length,
  itemBuilder: (context, index) => ServiceSlide(services[index]),
  onPageChanged: (index) => setState(() => _current = index),
)

SDGACarousel(
  height: 180,
  style: SDGACarouselStyle.arrows,
  arrowStyle: SDGACarouselArrowStyle.subtle,
  loop: true,
  previousSemanticLabel: 'الشريحة السابقة',
  nextSemanticLabel: 'الشريحة التالية',
  children: [for (final news in highlights) NewsSlide(news)],
)
```

Gotchas:
- Height: give it `height`, or leave it null under a bounded parent; under an unbounded height (a `Column` in a scroll view) without `height` it fails layout. It does work under `IntrinsicHeight`/`IntrinsicWidth` and in `SliverFillRemaining(hasScrollBody: false)` (it answers intrinsic queries with `height`, or 0).
- Page state: the current index is internal; follow it with `onPageChanged` or a `controller`. When slides are removed the index is clamped. An empty carousel builds (no label, no dots).
- Navigation: swipe; the arrows (`arrows` style); tapping a dot (`dots`/`dotsOnly`); the left/right arrow keys while the carousel or anything inside it has focus. The carousel itself is a Tab stop and draws a 2px black ring (4px radius) around the slide area when it has focus; the arrows are separate Tab stops (Enter/Space); the dots are not focus stops.
- RTL: swiping right goes to the next slide, the next arrow is on the left and points left, and the **left** arrow key goes to the next slide. All of this follows `Directionality`, not the locale.
- Auto-play pauses while a pointer is down on the slides, while the user drags, while a mouse is over the carousel and while focus is inside it, and the interval restarts after every page change. It's off when `MediaQuery.disableAnimationsOf(context)` is true and with fewer than two slides.
- Reduced motion also makes arrow, dot, key and auto-play page changes jump instead of animating, and the selected dot changes color at once (normally a 200ms fade).
- Semantics: the slide area is one container labeled with the current position and is a live region, so manual page changes are announced. While auto-play is active it is **not** a live region, so it doesn't interrupt every few seconds. Arrows are buttons ("Previous page" / "Next page", disabled at the ends without `loop`); dots are buttons with the same label as the slide area, the current one marked selected.
- Arabic defaults: the slide, dot and arrow labels all come from `SDGALocalizations` and switch to Arabic from the locale alone (arrows: `carouselPreviousButtonLabel` / `carouselNextButtonLabel`, "الصفحة السابقة" / "الصفحة التالية"); other locales get English. They don't read `MaterialLocalizations`, so they don't require a `MaterialApp`. To change them app-wide, subclass `SDGALocalizationsAr`/`SDGALocalizationsEn` ([foundations.md §2.3](foundations.md#23-rtl--arabic)); per carousel, pass `previousSemanticLabel` / `nextSemanticLabel`.
- Dot hit areas include the padding and half the gap on each side (about 20x36 for medium dots in the `dots` style), still under 44px; swiping and the arrow keys are the main ways to move.
- The `arrows` style takes 184px of width for two large arrows and their 44px gaps (152px at `small`), so on a phone prefer `dots`.
- Colors: selected dot `steppers.buttonCompleted`, others `backgrounds.neutral200`; arrows use the `buttons.*` primary or neutral tokens and `globals.backgroundDisabled` / `textDefaultDisabled` when disabled. They follow dark mode.

#### DGA usage
- Use a carousel to browse a set of related, equally weighted items where seeing one at a time is fine: promotional banners, featured services, photo galleries, news highlights.
- Don't hide key content in later slides: many users never move past the first. Required information, the main call to action or anything the user must compare belongs on the page itself, e.g. a list or grid of `SDGACard`s ([§15](#15-sdgacard)). Keep the set short so the dots fit on one row. For progress through steps use `SDGAStepper`; to switch views of the same content use `SDGAContentSwitcher` or `SDGATabBar`.
- Variant: DGA "Carousel Controls" (dots) → `SDGACarouselStyle.dots`, or `dotsOnly` inside a card or other container; DGA "Carousel Arrows" → `SDGACarouselStyle.arrows`, better on wide screens with a mouse. `arrowStyle: primary` stands out on plain or image backgrounds; `subtle` is quieter. Showing arrows and dots together is not exposed by the package.
- Auto-play: leave `autoPlay` off unless the slides are decorative. Moving content is hard to read and follow; the widget already pauses on touch, hover and focus and turns auto-play off with reduced motion. A visible pause/play control is not exposed by the package.
- Accessibility: give each slide its own meaningful content for screen readers (`Image(semanticLabel: ...)`, real `Text`), and use `semanticLabelBuilder` when the position alone isn't enough (e.g. `'الشريحة ${i + 1} من $n: ${titles[i]}'`). The arrow labels are already localized (see above); override them only to change the wording.
- Keyboard: the carousel, its arrows (Tab, Enter/Space) and the arrow keys are built in, and focus never gets trapped; don't add your own key handling. Interactive content inside a slide stays reachable with Tab.
- States Default, Hovered, Pressed, Focused and Disabled of the arrows and the dot colors are built in; don't restyle them, so the controls keep their contrast.
- Responsive: choose `height` per screen size (see [design-guidelines.md §4.3](design-guidelines.md#43-breakpoints-and-grid)) and prefer `dots` on phones, where swiping is natural and arrows take too much width.

---

## 26. SDGAEmptyState

**Use for** a screen, list or section with nothing to show: empty ("nothing here yet"), no results (a search or filters matched nothing) and a load error with nothing to show (with a retry).

`SDGAEmptyState({required Widget icon, required Widget title, Widget? description, List<Widget> actions = const [], bool liveRegion = false, EdgeInsetsGeometry padding = const EdgeInsets.symmetric(vertical: SDGANumbers.spacing4XL)})`

Since 2.0.0:

```dart
SDGAEmptyState.error({VoidCallback? onRetry, Widget icon = const Icon(SDGAIconsStroke.alertCircle), Widget title /* localized "We couldn't load this content" */, Widget description /* localized "Check your internet connection and try again." */, Widget? retryLabel /* localized "Try again" */, List<Widget> actions = const [], bool liveRegion = true, EdgeInsetsGeometry padding = ...spacing4XL})
SDGAEmptyState.compact({required Widget icon, required Widget title, List<Widget> actions = const [], bool liveRegion = false, EdgeInsetsGeometry padding = const EdgeInsets.symmetric(vertical: SDGANumbers.spacingLG)})
```

- `.error`: the load-error state with localized defaults (`SDGALocalizations.emptyStateErrorTitle`, `emptyStateErrorDescription`, `emptyStateRetryLabel`: "تعذّر تحميل المحتوى", "تحقق من اتصالك بالإنترنت وحاول مرة أخرى.", "حاول مرة أخرى"). With `onRetry` a secondary `SDGAButton` with a `refresh` icon comes first, then `actions`; without it there is no button. `liveRegion` defaults to **true** (it usually replaces a skeleton). Name what failed when you can: `title: const Text('تعذّر تحميل طلباتك')`.
- `.compact`: a one-sentence state for an empty **section** among loaded content (no documents in one card, no recent activity under an `SDGASectionHeading`): a start-aligned row with `icon` in a small (32) neutral circular featured icon, `title` in `textMediumRegular` / `texts.secondaryParagraph` (not a heading: the section's heading names it), and `actions` (usually one `SDGALink`) under the sentence. No description.

```dart
SDGAEmptyState.error(onRetry: _reload)

SDGAEmptyState.compact(
  icon: const Icon(SDGAIconsStroke.file01),
  title: const Text('لم تُرفق أي مستندات بعد.'),
  actions: [SDGALink(onPressed: _attach, child: const Text('إرفاق مستند'))],
)
```

It is a centered column, at most 480 wide (`SDGAEmptyState.maxContentWidth`): `icon` in a neutral, circular, light, extra-large `SDGAFeaturedIcon` (hidden from screen readers), `title` in `textLargeSemiBold` / `texts.display` marked as a heading, `description` in `textMediumRegular` / `texts.secondaryParagraph`, then `actions` centered in a `Wrap` (they wrap onto more lines when there is no room). It is as tall as its content plus `padding`; wrap it in `Center` to center it in a screen.

```dart
// Empty
SDGAEmptyState(
  icon: const Icon(SDGAIconsStroke.folderOpen),
  title: const Text('لا توجد لديك طلبات بعد'),
  description: const Text('تظهر هنا الطلبات التي تقدمها مع حالتها.'),
  actions: [
    SDGAButton(style: SDGAButtonStyle.secondary, onPressed: _browse, child: const Text('تصفح الخدمات')),
  ],
)

// No results (after a search or filter change, so announce it)
SDGAEmptyState(
  liveRegion: true,
  icon: const Icon(SDGAIconsStroke.fileSearch),
  title: const Text('لا توجد طلبات مطابقة'),
  description: const Text('جرّب كلمات أخرى أو امسح الفلاتر.'),
  actions: [
    SDGAButton(style: SDGAButtonStyle.secondary, onPressed: _clearAll, child: const Text('مسح البحث والفلاتر')),
  ],
)

// Error: nothing could load (it replaces the loading skeleton, so announce it)
SDGAEmptyState(
  liveRegion: true,
  icon: const Icon(SDGAIconsStroke.wifiDisconnected01),
  title: const Text('تعذّر تحميل طلباتك'),
  description: const Text('تحقق من اتصالك بالإنترنت وحاول مرة أخرى.'),
  actions: [
    SDGAButton(
      style: SDGAButtonStyle.secondary,
      leadingIcon: const Icon(SDGAIconsStroke.refresh),
      onPressed: _retry,
      child: const Text('إعادة المحاولة'),
    ),
  ],
)
```

Gotchas:
- The featured icon is always neutral; there is no color parameter. The words say what happened (DGA #6: status colors for status). For a status the user must notice, use an `SDGAInlineAlert`.
- An empty section among loaded content is `SDGAEmptyState.compact`; an **error** next to content that did load is an `SDGAInlineAlert` with a retry in `actions:` ([overlays-and-feedback.md §10](overlays-and-feedback.md#10-sdgainlinealert)), not a small empty state.
- When it appears in place of content without the user moving to it (an error that replaces a loading skeleton, "no results" after a search or filter change), set `liveRegion: true`: the title and description become a live region (`Semantics(liveRegion: true)`) and screen readers announce them. Leave it off for a state that is there when the screen opens (an empty list). If the screen already announces a result count in a live region ([screen-patterns.md §7](screen-patterns.md#7-list-with-search-filters-and-states)), don't announce twice: keep one of them.

#### DGA usage
- Every empty, no-results or error state says what to do next and offers it; none is a dead end. "Nothing here yet" and "no results" are different states with different actions (start something / clear the filters).
- One action is usual (`secondary`, or the default primary when it is the only thing to do on the screen); two at most, e.g. "إعادة المحاولة" and "تواصل معنا".

---

## 27. SDGABottomActionBar

**Use for** a screen's main actions: fixed to the bottom of a long screen, or at the end of a short single-task screen's content.

```dart
SDGABottomActionBar({required List<Widget> children, Widget? header, double? headerMaxHeight, double maxWidth = 720, EdgeInsetsGeometry? padding})
SDGABottomActionBar.inline({required List<Widget> children, Widget? header, double? headerMaxHeight, double maxWidth = 480, EdgeInsetsGeometry? padding})
```

Pass the actions (usually `SDGAButton`s) in reading order with **the primary one last**. They share a row in equal widths, the primary at the end (on the left in Arabic). When any action doesn't fit its share at its natural width (a narrow window, a long label, large text), they stack at full width with the primary **on top**, 8 apart (12 apart in a row). The actions are centered at most `maxWidth` wide.

| Style | Looks | Default `padding` | Put it in |
|---|---|---|---|
| `SDGABottomActionBar()` | `backgrounds.white`, a `borders.neutralSecondary` top border, clears the home indicator (`SafeArea(top: false)`) | 16 (below 600 wide) / 32 (from 600) at the sides, 12 above and below | `SDGAScaffold.bottomNavigationBar` |
| `SDGABottomActionBar.inline()` | no background or border; adds the bottom safe-area inset below its padding | 16 / 32 at the sides, 24 above, 16 below | `SDGAPageBody(actions: [...])` (§30), which builds it for you; or a `SliverFillRemaining(hasScrollBody: false)` after the content |

`.inline` given more height than it needs (as in `SliverFillRemaining`) aligns the actions at the bottom on a phone (window below 600 wide, `SDGABottomActionBar.compactBreakpoint`) and at the top from 600, so on a tablet or desktop they sit right under the content. Under an unbounded height (a `Column`, a scroll view) it is just as tall as the actions.

```dart
// Long screen: the action stays in reach while the content scrolls.
SDGAScaffold(
  appBar: SDGAAppBar(title: Text(service.title)),
  body: ServiceDetails(service),
  bottomNavigationBar: SDGABottomActionBar(
    children: [
      SDGAButton(
        trailingIcon: const Icon(SDGAIconsStroke.arrowRight02),
        onPressed: _start,
        child: const Text('ابدأ الخدمة'),
      ),
    ],
  ),
)

// Short screen: the actions end the content (SDGAPageBody, §30).
SDGAScaffold(
  appBar: SDGAAppBar(title: const Text('تسجيل الدخول')),
  body: SDGAPageBody(
    maxWidth: SDGAPageBody.compactWidth,
    actions: [
      SDGAButton(style: SDGAButtonStyle.secondaryOutline, onPressed: _register, child: const Text('إنشاء حساب')),
      SDGAButton(onPressed: _signIn, child: const Text('تسجيل الدخول')),
    ],
    children: [/* heading, fields */],
  ),
)

// The same by hand, in a CustomScrollView of your own. With your own slivers in an
// SDGAPageBody, use SDGAPageBody.slivers(actions: [...]) instead (since 2.0.3).
SDGAScaffold(
  appBar: SDGAAppBar(title: const Text('تسجيل الدخول')),
  body: CustomScrollView(
    slivers: [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
        sliver: SliverToBoxAdapter(child: SignInFields()),
      ),
      SliverFillRemaining(
        hasScrollBody: false,
        child: SDGABottomActionBar.inline(
          children: [
            SDGAButton(style: SDGAButtonStyle.secondaryOutline, onPressed: _register, child: const Text('إنشاء حساب')),
            SDGAButton(onPressed: _signIn, child: const Text('تسجيل الدخول')),
          ],
        ),
      ),
    ],
  ),
)
```

**Content above the actions (`header`)**: an agreement that goes with the actions ("I reviewed the offer" above Reject / Accept) goes in `header`, not in a hand-built footer. It is laid out inside the same padding and `maxWidth` as the actions, from the start edge (right in Arabic), 16 (`spacingXL`) above them, before them in reading and focus order; the fixed bar's background, top border and home-indicator clearance wrap both. Prefer an `SDGACheckboxFormField` with a validator and the bar under the screen's `Form` over disabling Accept until it is checked: a disabled button doesn't say why, the validator's error shows under the checkbox, right above the button. The `Form` must wrap the `SDGAScaffold` (the bar is outside `body`).

```dart
Form(
  key: _formKey,
  child: SDGAScaffold(
    appBar: SDGAAppBar(title: const Text('تفاصيل العرض')),
    body: SDGAPageBody(children: [/* offer details */]),
    bottomNavigationBar: SDGABottomActionBar(
      header: SDGACheckboxFormField(
        labelText: 'اطلعت على تفاصيل العرض',
        validator: (v) => v == true ? null : 'الرجاء تأكيد الاطلاع على العرض',
      ),
      children: [
        SDGAButton(style: SDGAButtonStyle.secondaryOutline, onPressed: _reject, child: const Text('رفض')),
        SDGAButton(
          onPressed: () { if (_formKey.currentState!.validate()) _accept(); },
          child: const Text('قبول'),
        ),
      ],
    ),
  ),
)
```

Keep the header short (a checkbox, one line of text): the fixed bar's height comes out of the scrolling content. `headerMaxHeight` (since 2.0.0) caps it: a taller header (a three-line consent with a policy link, or large text) scrolls on its own with a scrollbar, so the actions stay on the screen. It defaults to a quarter of the screen height (`SDGABottomActionBar.defaultHeaderMaxHeightFraction`) in the fixed bar and to no limit in `.inline` (which scrolls with the content); pass `double.infinity` for no limit. Better still, leave the policy text and link in the content and keep only the checkbox in the bar. In `.inline` under `SliverFillRemaining` it must answer intrinsic sizes like the actions (`SDGACheckboxFormField` does).

Gotchas:
- `SDGAPageBody(actions:)` gets the details below right; they matter when you build the slivers yourself.
- Only the actions go in `SliverFillRemaining(hasScrollBody: false)`: it measures its child's intrinsic height, which the bar answers but widgets with a `LayoutBuilder` don't. Keep the content in a `SliverToBoxAdapter` before it.
- Don't wrap the `SliverFillRemaining` in a `SliverPadding`: the padding is placed after the remaining space, below the screen. Use the bar's `padding:`.
- The breakpoint comes from `MediaQuery.sizeOf(context)`, the window. In a preview frame narrower than the window, give the frame its own `MediaQuery` size.
- `.inline` in content that is already padded: pass `padding: EdgeInsets.zero` (or just the top gap).
- Children get a tight width; a widget that can't fill a given width (a fixed-size icon button) doesn't belong here.

#### DGA usage
- One primary action per screen; the others `secondaryOutline` (or `secondary`). One or two actions, three at most.
- Fixed bar for long screens whose action must stay visible (service page, multi-step form); actions at the end of the content for short single-task screens (sign in, verification code, result), where they sit in thumb reach and above the keyboard. See [screen-patterns.md §1](screen-patterns.md#1-rules-every-screen-follows).
- Destructive actions don't go in it: put them last in the content with a confirmation dialog.

## 28. SDGAAmount and the Riyal sign

**Use for** any amount of money in Saudi riyals: prices, fees, balances, installments, refunds. It shows the new Saudi Riyal sign (U+20C1, `SDGARiyal.symbol`) and the formatted number: "⃁ 3,000". Don't write "SAR", "ر.س" or a hand-made sign next to a number.

`SDGAAmount(num amount, {TextStyle? style, int? decimalDigits, TextAlign? textAlign, int? maxLines, TextOverflow? overflow, bool? softWrap, TextScaler? textScaler, String? semanticsLabel})`

| Member | What it gives |
|---|---|
| `SDGAAmount(3000)` | The widget: sign + no-break space + number |
| `SDGAAmount.span(context, 3000, {style, decimalDigits, semanticsLabel, recognizer})` | An `InlineSpan` for a `Text.rich` sentence. Inside a link, pass the link's `TapGestureRecognizer` as `recognizer` so the sign and the number are tappable too (since 2.0.0) |
| `const SDGAAmount.rich(String template, {required Map<String, num> amounts, TextStyle? style, TextStyle? amountStyle, int? decimalDigits, TextAlign? textAlign, int? maxLines, TextOverflow? overflow, bool? softWrap, TextScaler? textScaler, String? semanticsLabel})` (since 2.0.0) | A translated sentence with amounts in it: each `{name}` of `template` found in `amounts` becomes an amount span. The translation decides where the amount goes |
| `SDGAAmount.formatWithSymbol(3000, {decimalDigits})` | A `String`, `'\u2066⃁\u00A03,000\u2069'`, for translated messages (renders in `SDGATextStyles` styles) |
| `SDGAAmount.formatRangeWithSymbol(100, 500, {decimalDigits})` | One `String` for a range, `'\u2066⃁\u00A0100–500\u2069'` (filter chips, slider summaries); joining two `formatWithSymbol` strings puts the maximum first in RTL |
| `SDGAAmount.semanticsLabelOf(context, 3000, {decimalDigits})` | What screen readers should hear, `'3,000 Saudi riyals'` / `'3,000 ريال سعودي'`: pass it wherever you show `formatWithSymbol` text (a slider's `semanticFormatterCallback`, `Semantics(label:)`). Not the `semanticsLabel` parameter, which overrides one amount's label |
| `SDGAAmount.format(3000, {decimalDigits})` | The number only: `'3,000'` |
| `SDGARiyal.symbol` / `.codePoint` | `'\u20C1'` / `0x20C1` |
| `SDGARiyal.symbolSpan({style})` | The sign alone, in the bundled font |
| `SDGARiyal.fontStyle`, `.fontFamily`, `.fontPackage`, `.fontFamilyWithPackage` | The bundled `SDGARiyal` font (`packages/sdga_design_system/SDGARiyal`) |

```dart
// A value in a card or list row: pass a token color.
SDGAAmount(
  contract.remaining,
  style: SDGATextStyles.textLargeBold.copyWith(color: colors.texts.display),
)

// Inside a sentence.
Text.rich(
  TextSpan(children: [
    TextSpan(text: l10n.supportUpTo), // "Monthly support of up to " / "دعم شهري يصل إلى "
    SDGAAmount.span(context, 3000),
  ]),
  style: SDGATextStyles.textMediumRegular.copyWith(color: colors.texts.primaryParagraph),
)

// In an l10n placeholder ("The fee is {amount}." / "الرسوم {amount}.").
Text(l10n.fee(SDGAAmount.formatWithSymbol(150)), style: SDGATextStyles.textMediumRegular)

// A translated sentence whose amount reads "1,500 Saudi riyals" to screen
// readers (since 2.0.0). "You will pay {amount} by {date}." /
// "ستدفع {amount} قبل {date}.": pass the placeholder itself to keep it.
SDGAAmount.rich(
  l10n.payBy('{amount}', SDGADateFormat.compact(dueDate)),
  amounts: {'amount': 1500},
  style: SDGATextStyles.textMediumRegular.copyWith(color: colors.texts.primaryParagraph),
  amountStyle: const TextStyle(fontWeight: FontWeight.w600),
)
```

`SDGAAmount.rich` (since 2.0.0): placeholders are `{name}` (letters, digits, `_`); ones missing from `amounts`, and other braces, stay as text, and a name can appear more than once. `style` is merged with the inherited `DefaultTextStyle` for the whole sentence, `amountStyle` is applied on top of it to each amount, and `decimalDigits` applies to every amount. Each amount is an `SDGAAmount.span`, so the sign stays left of its number inside Arabic text and screen readers hear the sentence with the amounts in words ("You will pay 1,500 Saudi riyals by 31/12/2026."); `semanticsLabel` replaces the whole sentence. Prefer it to `formatWithSymbol` in a translated message, which screen readers read with the bare sign. Its runtime type is a private subclass of `SDGAAmount`: in tests find it with `find.byWidgetPredicate((w) => w is SDGAAmount)`, not `find.byType(SDGAAmount)`.

Rules (SAMA's Saudi Riyal Symbol Guidelines), all built in:
- **The sign is always on the left of the number, in Arabic and English alike**, with a space: "⃁ 3,000". A negative amount keeps the sign left of the minus: "⃁ -250". Don't swap the order per locale and don't build "3,000 ⃁" for Arabic.
- The sign and the number are one left-to-right run (the widget lays them out LTR; the span and the string wrap them in a left-to-right isolate, U+2066 … U+2069) joined by a no-break space, so RTL text never reorders them and a line never breaks between them. U+20C1 is a currency sign (bidi class ET): without the isolate, an Arabic sentence would move it to the right of the number.
- The sign is as tall as the digits: the bundled font draws it at the IBM Plex Sans Arabic digit height, on the baseline, and it uses the number's size, weight and color. It comes in Plex's seven weights (100–700, from Fasila Sans, SIL OFL), so a bold amount gets a bold sign; heavier signs are wider. Don't use an `Icon` or a `WidgetSpan` for it, or size it separately.

Gotchas:
- Formatting: Western digits and comma grouping in both languages, like the rest of the package. `decimalDigits: null` (the default) shows two decimals only when there is a fraction (`3,000`, `3,000.50`, `1,234.57`); pass `2` for invoices and statements where every amount should show halalas, `0` to round to whole riyals.
- Style: inherited from `DefaultTextStyle` and merged with `style`, so it takes the look of where it's placed. Outside an SDGA widget, pass an `SDGATextStyles` style with a color token; there's no default color.
- Alignment: `textAlign` `start`/`end` (and the inherited default) follow the ambient `Directionality`, so in Arabic the amount sits on the right of its box even though it reads left to right. In a `Row` after an `Expanded` label it sits at the end on its own.
- Semantics: screen readers hear "3,000 Saudi riyals" / "3,000 ريال سعودي" (`SDGALocalizations.amountSemanticLabel(formattedAmount, amount)`: singular "1 Saudi riyal" in English; Arabic plural forms by value: "ريال سعودي واحد", "ريالان سعوديان", "5 ريالات سعودية", "25 ريالًا سعوديًا", "100 ريال سعودي", and "1,250.50 ريال سعودي" for fractions), not the sign. `SDGAAmount.span` reads the same inside the sentence. Override per use with `semanticsLabel`. `formatWithSymbol` is plain text, so screen readers get whatever the platform makes of U+20C1: prefer the widget or the span, or give the text `SDGAAmount.semanticsLabelOf(context, amount)` as its label.
- The sign in any SDGA text: every `SDGATextStyle` has the Riyal font as its `fontFamilyFallback` ([foundations.md §5](foundations.md#5-typography-sdgatextstyles)), so `'${SDGARiyal.symbol} 100'` renders. `SDGAAmount` and `SDGAAmount.span` set the font on the sign themselves, so they render in non-SDGA text too.
- Migrating from an app-made Riyal font (an icon font at a private-use code point such as U+E802, a `||riyal||` placeholder replaced with a glyph or `WidgetSpan`, an `Icon(riyal)` suffix): use `SDGAAmount` for amounts, `SDGAAmount.rich` for translated sentences (put `{amount}` in the message instead of the placeholder, and drop the per-language order: the sign's side no longer depends on the language), `SDGAAmount.span`/`formatWithSymbol` inside text you build, and remove the app's font. The bundled font maps only U+20C1, so replace the old private-use character (or icon) everywhere with `SDGARiyal.symbol` or the helpers above.
- Display only, not an input. For a field that takes an amount, use `SDGANumberInput.amount` / `SDGANumberFormField.amount` (since 2.0.0: the sign on the left, thousands grouped, a number back), or put `const SDGARiyalAffix()` as the `prefix` of another field: it moves itself to the left in Arabic and screen readers hear "ريال سعودي" ([forms.md §6](forms.md#6-affixes), [§19](forms.md#19-sdganumberinput-and-sdganumberformfield)).

### Numbers and percentages: SDGANumberFormat (since 2.0.0)

For numbers that aren't money (a profit rate, a share, a count), `SDGANumberFormat` gives the convention `SDGAAmount` uses: Western digits, `.` decimal point, `,` thousands, under every locale (a `NumberFormat` of the locale gives `٦٫٩٥٪` under `ar_EG`, and apps that hand-fix it end up with "6,95%" on one screen and "3.5%" on another).

```dart
abstract final class SDGANumberFormat {
  static String decimal(num value, {int? decimalDigits, bool grouping = true, bool useArabicNumerals = false});
  static String percent(num value, {int? decimalDigits, bool grouping = true, bool useArabicNumerals = false});
  static num? tryParse(String text);
}

SDGANumberFormat.percent(6.95);                    // '6.95%'  (the value is already in percent)
SDGANumberFormat.percent(15, decimalDigits: 1);    // '15.0%'
SDGANumberFormat.decimal(1234567.5);               // '1,234,567.5'
SDGANumberFormat.decimal(3.14159);                 // '3.14'
SDGANumberFormat.decimal(1234, grouping: false);   // '1234'
SDGANumberFormat.percent(6.95, useArabicNumerals: true); // '٦٫٩٥٪'
SDGANumberFormat.tryParse('1,234.50');             // 1234.5 (double)
SDGANumberFormat.tryParse('١٬٥٠٠');                // 1500 (int)
SDGANumberFormat.tryParse('\u20C1 3,000');         // 3000: the Riyal sign, spaces and bidi marks are ignored
```

- Without `decimalDigits`, up to two decimals and no trailing zeros (`3`, `3.5`, `3.14`); with it, exactly that many.
- `percent` takes 6.95 for 6.95 %, not 0.0695 (unlike `NumberFormat.percentPattern`). The sign follows the number in Arabic too.
- The text has no bidi marks. A negative number's minus moves to the other end in Arabic text: show it with `SDGALtrText` (§32).
- `tryParse` reads text from a server, a deep link or the clipboard: Eastern Arabic digits, `٫`, `,`/`٬` grouping, a leading `-` or `−`. A `,` or `٬` must separate groups of three digits (`'1,5'` and `',5'` give null, not 15 or 5); null for anything else (`'1.2.3'`, `'SAR 10'`). An `int` without a decimal point, a `double` with one.
- Dates as text: `SDGADateFormat.compact` ([dates.md §12](dates.md#12-western-vs-eastern-arabic-digits)).

## 29. SDGADescriptionList and SDGADescriptionItem

**Use for** labels and their values: request details, a profile, a receipt, a review step ("رقم الطلب — REQ-2025-00123"). Not for tappable rows (use `SDGAListTile`) or for comparing many records in columns (a table).

| Constructor | Params |
|---|---|
| `SDGADescriptionItem()` | **required** `label` (`Widget`, usually `Text`), **required** `value` (any `Widget`: `Text`, `SDGATag`, `SDGALink`, an amount), `icon` (`Widget?`), `layout` (`SDGADescriptionLayout?`) |
| `SDGADescriptionItem.text()` | **required** `label` (`String`), **required** `value` (`String?`; null or blank shows the empty text, since 2.0.0), `valueTextDirection` (`TextDirection?`, detected when null), `emptyText` (`String?`, since 2.0.0), `icon`, `layout` |
| `SDGADescriptionList()` | **required** `children` (`List<Widget>`), `dividers = true`, `layout = SDGADescriptionLayout.auto`, `dense = false` (since 2.0.0), `emptyText` (`String?`, since 2.0.0) |

`SDGADescriptionLayout`: `auto` (side by side when the row is at least `SDGADescriptionItem.stackBelowWidth` = 240 wide, scaled by the text scale; stacked otherwise), `horizontal` (label at the start edge, value at the **end** edge), `vertical` (label above value, both at the start edge). An item's `layout` wins; when null it takes the list's.

```dart
SDGACard(
  effect: SDGACardEffect.stroke,
  title: const Text('تفاصيل الطلب'),
  child: Padding(
    padding: const EdgeInsets.only(top: SDGANumbers.spacingMD),
    child: SDGADescriptionList(
      children: [
        SDGADescriptionItem.text(label: 'رقم الطلب', value: 'REQ-2025-00123'),
        SDGADescriptionItem.text(label: 'رقم الجوال', value: '+966 55 123 4567'),
        SDGADescriptionItem.text(label: 'رقم الآيبان', value: 'SA03 8000 0000 6080 1016 7519'),
        SDGADescriptionItem(
          label: const Text('الحالة'),
          value: SDGATag.status(
            status: SDGATagStatus.success,
            style: SDGATagStyle.subtle,
            label: const Text('مكتمل'),
          ),
        ),
        SDGADescriptionItem(
          label: const Text('الإيصال'),
          value: SDGALink(onPressed: _openReceipt, child: const Text('عرض الإيصال')),
        ),
      ],
    ),
  ),
)
```

- **Mixed directions are handled.** The value's edge comes from the row's `Directionality`, not from the value's text, so an LTR value (IBAN, e-mail, phone, numbers) in an Arabic row sits at the left (the row's end) side by side, and at the right (the row's start) stacked. Don't wrap values in `Align`/`Text(textAlign: TextAlign.end)` yourself: `end` resolves against the *value's* direction and lands on the wrong edge. An `Align` (or `Center`) around a value also fills the whole value slot, so the row can't place the value any more and the `Align` decides in both layouts: `Align(alignment: AlignmentDirectional.centerEnd)` looks right side by side but keeps a **stacked** value at the end instead of the start, and the default `Alignment.center` centers it. Pass the value unwrapped.
- Outside a description list (a card description, a sentence, a list tile), show such values with `SDGALtrText` (§32).
- `.text` sets the value `Text`'s `textDirection`: RTL when its first letter is Arabic (or, with no letters, it has Arabic-Indic digits), LTR otherwise, so "+966 5…" keeps its order without `\u2066…\u2069` marks. Override with `valueTextDirection`. The same check is public as `SDGADescriptionItem.detectTextDirection(text)`. With the default constructor, give a `Text` value in another script its own `textDirection`.
- Text values hug their longest line (`TextWidthBasis.longestLine`), so a value that wraps stays against its edge. Side by side, when label and value don't both fit on one line, the label gets at most 40% of the width (or what the value leaves) and both wrap.
- First lines are aligned by baseline, so a tag or link value lines up with the label text.
- Styles: label `textMediumRegular` in `texts.secondaryParagraph`, value `textMediumMedium` in `texts.defaultColor` (applied as a default text style, so `SDGATag`/`SDGALink` keep their own); `icon` is 20 px in `icons.neutral`, before the label, centered on the label's first line (also when a taller value such as a tag moves the label down), and hidden from screen readers.
- Spacing: 16 px between label and value side by side, 4 px stacked. In a list with `dividers` (an `SDGADivider` between rows, none at the ends) each row has 12 px above and below; without dividers rows are 16 px apart. `dense: true` (since 2.0.0) makes both 8 (for a list inside a small card, one card per record); text and the label–value gap don't change.
- **Empty values** (since 2.0.0): `SDGADescriptionItem.text(value: request.iban)` with a null, empty or blank value shows the item's `emptyText`, else the list's `emptyText`, else the localized "Not available" / "غير متوفر" (`SDGALocalizations.descriptionEmptyValue`), in the value style. An empty text with no letters or digits ("—", "-") is read by screen readers as the localized text. Don't map nulls to "-" yourself: `SDGADescriptionList(emptyText: '—', children: [...])`.
- An item **on its own** (not in an `SDGADescriptionList`, e.g. rows in a plain `Column` with `SDGADivider`s between them) has the same 12 px above and below by default, so it looks like a row of a list. Pass `padding:` to change it (`EdgeInsets.zero` when you space the rows yourself); inside a list `padding` defaults to none, because the list spaces its rows.
- Semantics: each item is one node read as "label, value". With an interactive value (`SDGALink`, a button) that node *is* the link or button, announced with the label, and activating it activates the value; so use at most one interactive widget per value (two would merge into one node with one action).
- Supports intrinsic sizing, dry layout and dry baselines, so it works inside `SDGAAlertDialog`, `IntrinsicHeight`, `IntrinsicWidth` and a baseline-aligned `Row`.

#### DGA usage
- DGA has no description-list component; the closest is the Structured List (Figma: row divider on by default, cell text Text Medium, divider `table-cell-border`). Use `SDGADescriptionList` for read-only label/value pairs, inside a `SDGACard(effect: stroke)` with a `title` on detail and summary pages ([screen-patterns.md §8](screen-patterns.md#8-detail-page-with-status-and-timeline)).
- Keep labels short nouns ("رقم الطلب", not "رقم الطلب الخاص بك هو"); put the unit in the value, not the label. For money the value is an `SDGAAmount` (§28): `value: SDGAAmount(1250, decimalDigits: 2)` shows "⃁ 1,250.00"; never write "ر.س" or "SAR".
- Leave `layout` on `auto` so rows stack on narrow screens and with large text (WCAG 1.4.4: text resized to 200% without loss of content). Force `vertical` only for long values such as addresses or notes.
- Status values use `SDGATag.status(style: SDGATagStyle.subtle)`; actions on a value (copy, view) use an `SDGALink` or a transparent `SDGAButton` inside the value, not a tappable row.

## 30. SDGAPageBody and SDGAPageHeading

**Use for** the body of a screen and its main heading: the DGA side padding, the content centered at a maximum width, a pinned header (search, filters, a form's progress), a short screen's actions at the end of the content, pull to refresh, content centered in the height of a welcome screen, and lazy lists (`SDGAPageBody.builder`, `SDGAPageBody.slivers`). `SDGAPageWidth` gives the same width and side padding to content outside a body.

```dart
SDGAPageBody({required List<Widget> children, List<Widget> actions = const [], double maxWidth = SDGAPageBody.formWidth, CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.stretch, MainAxisAlignment mainAxisAlignment = MainAxisAlignment.start, Widget? actionsHeader, Widget? header, EdgeInsetsGeometry? headerPadding, EdgeInsetsGeometry? padding, RefreshCallback? onRefresh, ScrollController? controller, ScrollPhysics? physics, ScrollViewKeyboardDismissBehavior? keyboardDismissBehavior, String? restorationId})
SDGAPageBody.builder({required NullableIndexedWidgetBuilder itemBuilder, int? itemCount /* null: endless, itemBuilder returns null after the last row */, ChildIndexGetter? findItemIndexCallback, IndexedWidgetBuilder? separatorBuilder, double maxWidth = SDGAPageBody.formWidth, Widget? header, EdgeInsetsGeometry? headerPadding, EdgeInsetsGeometry? padding, RefreshCallback? onRefresh, ScrollController? controller, ScrollPhysics? physics, ScrollViewKeyboardDismissBehavior? keyboardDismissBehavior, String? restorationId})
SDGAPageBody.slivers({required List<Widget> slivers, List<Widget> actions = const [], Widget? actionsHeader, double maxWidth = SDGAPageBody.formWidth, Widget? header, EdgeInsetsGeometry? headerPadding, EdgeInsetsGeometry? padding, RefreshCallback? onRefresh, ScrollController? controller, ScrollPhysics? physics, ScrollViewKeyboardDismissBehavior? keyboardDismissBehavior, String? restorationId})
SDGAPageWidth({double maxWidth = SDGAPageBody.formWidth, EdgeInsetsGeometry? padding /* default: horizontalPadding at the sides */, required Widget child})
SDGAPageHeading({required Widget title, Widget? description, Widget? leading, TextAlign textAlign = TextAlign.start, bool liveRegion = false})
```

`SDGAPageBody` is a `CustomScrollView`: `children` in a column centered at most `maxWidth` wide, 16 at the sides below 600 wide and 32 from 600, 24 above, and 24 below when there are no `actions`. With `actions`, they follow the content in an `SDGABottomActionBar.inline(maxWidth: maxWidth)` in a `SliverFillRemaining(hasScrollBody: false)` (§27): at the bottom of a phone screen, above the keyboard, scrolling with the content when there is no room; right under the content from 600 wide. It adds the status-bar and home-indicator insets when nothing else clears them, like a `ListView`.

- `actionsHeader` (default constructor and `slivers`, with `actions`): a widget right above the actions, in their bar's `header` (§27), such as a consent checkbox, so on a phone it stays with the actions at the bottom of the screen. Like `actions`, it can't hold a `LayoutBuilder`.
- `header`: stays above the scroll view (doesn't scroll), 24 below the top, same side padding and `maxWidth` as the content, on the scaffold background (no divider or fill of its own). The content scrolls up to its bottom edge and is clipped there. `padding.top` is then the gap between the header and the content. Keep it short (a search field, a filter row, a stepper): it takes room from the content on a small screen, more so with the keyboard open.
- **States under a header** (loading, empty, error, results): return one `SDGAPageBody` with the same `header` widget in every state and switch only the content; each state may use a different constructor (the default one for a skeleton or an `SDGAEmptyState`, `.builder` for the results). The header keeps its state: a focused search field keeps the focus and its text while results load. Don't wrap the body in a different parent per state (a `RefreshIndicator` in one state, a `Padding` in another), and don't give it a different key per state: the header is then rebuilt and loses the focus.
- `headerPadding`: the space around the header, inside a box as wide as the content plus its side padding (`maxWidth + padding`'s sides), centered. Defaults to the `padding`'s sides and 24 above. For a horizontal chip row that scrolls to the screen edges: `headerPadding: const EdgeInsets.only(top: SDGANumbers.spacing3XL)` and the row's `ListView(scrollDirection: Axis.horizontal, padding: EdgeInsets.symmetric(horizontal: SDGAPageBody.horizontalPadding(context)))`, so its first chip lines up with the content. On a phone or tablet it reaches the screen edges; on a window wider than `maxWidth` plus the padding it stops where the content's padding does. A search field above the chips in the same header gets `Padding(padding: EdgeInsets.symmetric(horizontal: SDGAPageBody.horizontalPadding(context)))`.
- `onRefresh`: pull to refresh (Flutter's `RefreshCallback`). Only the scroll view is in the `RefreshIndicator`, so the spinner comes from under the header, which stays put; the physics become `AlwaysScrollableScrollPhysics(parent: physics)` so a short or empty state can be pulled too; the spinner has the `SDGASpinner` colors (`backgrounds.primary` on `backgrounds.white`). Never wrap `SDGAPageBody` in a `RefreshIndicator` yourself: the spinner would start above the header.
- `keyboardDismissBehavior`: passed to the scroll view; `ScrollViewKeyboardDismissBehavior.onDrag` hides the keyboard of a header search field when the results are dragged. Null follows the app's `ScrollBehavior`.
- `mainAxisAlignment` (default constructor only): `MainAxisAlignment.center` centers the `children` in the height the screen has left, for a welcome or landing screen: above the `actions` on a phone (the actions stay at the bottom), together with the actions from 600 wide. Content that doesn't fit scrolls as with `start`. The children are measured by their intrinsic height (a `SliverFillRemaining(hasScrollBody: false)`), so a `LayoutBuilder` among them doesn't work; keep `start` then.
- `padding`: the space around the scrolling content; defaults to `SDGAPageBody.defaultPadding(context)` (`horizontalPadding` at the sides, 24 above and below). Change only the top or bottom and keep the DGA sides with `padding: SDGAPageBody.defaultPadding(context).copyWith(top: 0)`. Safe-area insets are still added. With `actions`, the bottom isn't used (the actions keep 24 above, 16 below) but they follow the padding's sides.
- `SDGAPageBody.builder`: rows built lazily as a `ListView.builder` / `ListView.separated` does, stretched to the content width, centered at `maxWidth`, with `semanticChildCount: itemCount` for screen readers. Content that scrolls with the list (a heading, a result count) needs `SDGAPageBody.slivers`.
- `SDGAPageBody.slivers`: your slivers in a `SliverMainAxisGroup`, padded and centered the same way (a `LayoutBuilder` around the `CustomScrollView` adds the room beyond `maxWidth` to both sides). For a heading plus a lazy list: `[SliverToBoxAdapter(child: SDGAPageHeading(...)), SliverToBoxAdapter(child: SizedBox(height: 24)), SliverList.separated(...)]`. It takes `actions`/`actionsHeader` like the default constructor (a short screen built from slivers, such as a heading and a short `SliverList` with Submit at the end); never end `slivers` with a `SliverFillRemaining` of your own for them: the bottom padding and the home-indicator inset go below the screen, so the buttons sit on the home indicator and the screen scrolls by the lost space.
- `builder` has no `actions`: put a list's action in a fixed `SDGABottomActionBar` in `SDGAScaffold.bottomNavigationBar`.

| Member | Value | Use for |
|---|---|---|
| `SDGAPageBody.compactWidth` | 480 | a single task: sign in, verification code, result |
| `SDGAPageBody.formWidth` (default) | 720 | forms, a service page, a request's details (the DGA paragraph width) |
| `SDGAPageBody.wideWidth` | 1280 | lists, grids, the home (the DGA container width) |
| `SDGAPageBody.horizontalPadding(context)` | 16 / 32 | the same side padding for content outside an `SDGAPageBody` |
| `SDGAPageBody.defaultPadding(context)` | 16 / 32 sides, 24 top and bottom | the default `padding`, to `copyWith` one side |

`SDGAPageWidth` lays a child out like the content of an `SDGAPageBody` (at most `maxWidth` wide, centered, the DGA side padding outside it) for content that isn't in a scrolling body. Its height is loose: in an `Expanded` it sits at the top and a map or a `Column` fills it. A screen that mustn't scroll, such as a full-bleed map under a search field, is a plain `Column`, no `SDGAPageBody`:

```dart
SDGAScaffold(
  appBar: SDGAAppBar(title: const Text('الفروع')),
  body: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SDGAPageWidth(
        maxWidth: SDGAPageBody.wideWidth,
        padding: SDGAPageBody.defaultPadding(context).copyWith(bottom: SDGANumbers.spacingXL), // DGA sides, 24 above
        child: BranchSearchField(controller: _search),
      ),
      const Expanded(child: BranchMap()), // full bleed: no SDGAPageWidth
    ],
  ),
)
```

`SDGAPageHeading` is the page's main heading (not the app bar title): `title` in `displayExtraSmallSemiBold` / `texts.display`, a heading node of its own for screen readers; `description` 8 below in `textMediumRegular` / `texts.secondaryParagraph`; `leading` (an `SDGAFeaturedIcon`) 24 above, aligned like the text. `liveRegion: true` announces the title and description when the heading appears. It has no outer margin: put `SizedBox(height: SDGANumbers.spacing3XL)` between it and the content.

```dart
// Short single-task screen: actions at the end of the content.
SDGAScaffold(
  appBar: SDGAAppBar(automaticallyImplyLeading: false, title: const Text('تم الإرسال')),
  body: SDGAPageBody(
    maxWidth: SDGAPageBody.compactWidth,
    actions: [
      SDGAButton(style: SDGAButtonStyle.secondaryOutline, onPressed: _viewRequest, child: const Text('عرض الطلب')),
      SDGAButton(onPressed: _home, child: const Text('العودة إلى الرئيسية')),
    ],
    children: [
      SDGAPageHeading(
        leading: const SDGAFeaturedIcon(
          icon: Icon(SDGAIconsStroke.checkmarkCircle02),
          circular: true,
          size: SDGAFeaturedIconSizes.extraLarge,
          style: SDGAFeaturedIconStyle.light,
          color: SDGAWidgetColor.success,
        ),
        title: const Text('تم إرسال الطلب بنجاح'),
        description: const Text('سنراجع طلبك خلال 5 أيام عمل ونبلغك بالقرار.'),
        textAlign: TextAlign.center,
        liveRegion: true,
      ),
      const SizedBox(height: SDGANumbers.spacing4XL),
      const RequestSummaryCard(),
    ],
  ),
)

// Long screen: no actions in the body; a fixed bar instead.
SDGAScaffold(
  appBar: SDGAAppBar(title: Text(service.title)),
  body: SDGAPageBody(
    children: [
      SDGAPageHeading(title: Text(service.title), description: Text(service.summary)),
      const SizedBox(height: SDGANumbers.spacing3XL),
      ServiceDetails(service),
    ],
  ),
  bottomNavigationBar: SDGABottomActionBar(
    children: [SDGAButton(onPressed: _start, child: const Text('ابدأ الخدمة'))],
  ),
)

// Long list: a pinned search, rows built as they scroll in.
SDGAScaffold(
  appBar: SDGAAppBar.main(title: const Text('طلباتي')),
  body: SDGAPageBody.builder(
    maxWidth: SDGAPageBody.wideWidth,
    header: RequestSearchField(controller: _search),
    itemCount: requests.length,
    itemBuilder: (context, index) => RequestCard(requests[index]),
    separatorBuilder: (context, index) => const SizedBox(height: SDGANumbers.spacingLG),
  ),
)

// States under a pinned search: one body, the same header, only the content changes.
final Widget search = RequestSearchField(controller: _search);
return switch (state) {
  ViewState.loading => SDGAPageBody(maxWidth: SDGAPageBody.wideWidth, header: search, children: const [RequestListSkeleton()]),
  ViewState.empty => SDGAPageBody(maxWidth: SDGAPageBody.wideWidth, header: search, onRefresh: _reload, children: [SDGAEmptyState(...)]),
  ViewState.data => SDGAPageBody.builder(
    maxWidth: SDGAPageBody.wideWidth,
    header: search,
    onRefresh: _reload, // spinner under the search, not above it
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    itemCount: requests.length,
    itemBuilder: (context, index) => RequestCard(requests[index]),
  ),
};

// Welcome screen: content centered in the screen, actions at the bottom on a phone.
SDGAPageBody(
  maxWidth: SDGAPageBody.compactWidth,
  mainAxisAlignment: MainAxisAlignment.center,
  actions: [SDGAButton(onPressed: _start, child: const Text('ابدأ'))],
  children: [SDGAPageHeading(leading: ..., title: const Text('مرحبًا بك'), textAlign: TextAlign.center)],
)

// Loading: the same body, its shape in skeletons, so nothing moves when the content arrives.
SDGAPageBody(
  children: [
    SDGASkeleton(
      semanticLabel: 'جارٍ التحميل',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SDGASkeletonLine.text(style: SDGATextStyles.displayExtraSmallSemiBold, widthFactor: 0.6), // the heading
          const SizedBox(height: SDGANumbers.spacing3XL),
          for (var i = 0; i < 4; i++) ...[
            const SDGASkeletonLine(size: SDGASkeletonLineSize.small, widthFactor: 0.3), // a field's label
            const SizedBox(height: SDGANumbers.spacingMD),
            const SDGASkeletonBox(height: 40), // the field
            const SizedBox(height: SDGANumbers.spacingXL),
          ],
        ],
      ),
    ),
  ],
)
```

Gotchas:
- The default constructor builds its children at once, like a `SingleChildScrollView`'s. For a long or endless list use `SDGAPageBody.builder` or `SDGAPageBody.slivers`, not a hand-padded `ListView.builder`.
- There is no loading constructor: the skeleton of a screen is that screen's shape, so build it from `SDGASkeleton` shapes (§13) in the same `SDGAPageBody` with the same `maxWidth` and `header` (above). A list's skeleton can be a few skeleton rows in `SDGAPageBody.builder(itemCount: 5, ...)`.
- It is a `CustomScrollView`: in widget tests, `pump()` after `tester.ensureVisible` before tapping (foundations.md §13).
- Don't nest it in another scroll view, and don't give it `actions` on a long screen: the fixed `SDGABottomActionBar` in `SDGAScaffold.bottomNavigationBar` keeps the action in reach. The bar's default `maxWidth` (720) matches `formWidth`; give it the body's `maxWidth` when that differs, so their edges line up.
- Children are stretched to the content width (`crossAxisAlignment`); wrap one in `Align` or `Center` to keep its own width.
- A `Form` goes around the `SDGAPageBody`, so the actions' `validate()` reaches the fields.
- `SDGAPageHeading` takes the full width it is given; in a `Row` give it `Expanded`.

#### DGA usage
- One `SDGAPageHeading` per screen; section headings below it are `SDGASectionHeading` (§31).
- Center the heading (`textAlign: TextAlign.center`) only on a screen with a single focal point (result, verification); start-align it elsewhere ([design-guidelines.md §4.4](design-guidelines.md#44-alignment)).
- Width by screen: compact for single tasks, form for reading and forms (lines of a comfortable length), wide for lists and grids. See [screen-patterns.md §1](screen-patterns.md#1-rules-every-screen-follows).

---

## 31. SDGASectionHeading

Since 2.0.0. **Use for** the title of a group of cards, fields or rows inside a screen ("طلباتي", "المعلومات الشخصية"), with an optional line of help and a trailing action such as "عرض الكل".

```dart
SDGASectionHeading({required Widget title, Widget? icon, Widget? description, Widget? action, EdgeInsetsGeometry padding = const EdgeInsets.only(bottom: SDGANumbers.spacingLG)})
// icon: decorative, 24, title color, centered on the title's first line; the description lines up with the title
SDGASectionHeading.stackBelowWidth // 320
```

```dart
SDGAPageBody(
  maxWidth: SDGAPageBody.wideWidth,
  children: [
    SDGASectionHeading(
      title: const Text('طلباتي'),
      action: SDGALink(onPressed: _openRequests, child: const Text('عرض الكل')),
    ),
    const RequestCard(),
    const SizedBox(height: SDGANumbers.spacing3XL),
    const SDGASectionHeading(
      title: Text('الخدمات'),
      description: Text('الخدمات الأكثر استخدامًا'),
    ),
    const ServicesGrid(),
  ],
)
```

- Title `textLargeSemiBold` / `texts.display`, a heading for screen readers (its own node, so the action and description aren't read as part of it). Description `textMediumRegular` / `texts.secondaryParagraph`, 4 below the title.
- `action` sits at the end edge of the title's line, centered on it, 16 after the title; the title wraps in the rest. Below `stackBelowWidth` × the text scale (a narrow column, large text) the action moves under the text, at the start edge.
- Spacing: 12 below by default (`padding`), so the section's content follows directly; leave 24 (`SDGANumbers.spacing3XL`, the `SDGAPageBody` top and bottom padding) between the end of one section and the next heading. Pass `padding: EdgeInsets.zero` when you space it yourself.
- It needs a bounded width (it is in a column of an `SDGAPageBody`). It uses a `LayoutBuilder` when it has an `action`, so it doesn't support intrinsic sizing then (don't put it in an `IntrinsicHeight`).
- A count ("طلباتي (3)") goes in the title text; there is no count parameter.
- For an empty section use `SDGAEmptyState.compact` (§26) under the heading.

---

## 32. SDGALtrText: LTR values in RTL text

Since 2.0.0. **Use for** a phone number, an e-mail, an IBAN, a national ID, a request number or a negative number shown in Arabic text, outside an `SDGADescriptionItem.text` (which handles them itself) and an `SDGAAmount`. Laid out right to left, "+966 50 123 4567" shows as "4567 123 50 966+" and "user@example.com." loses its full stop to the wrong end.

```dart
const SDGALtrText(String data, {Key? key, TextStyle? style, TextAlign? textAlign, int? maxLines,
  TextOverflow? overflow, bool? softWrap, TextScaler? textScaler, String? semanticsLabel})

static String SDGALtrText.isolate(String text)          // '\u2066$text\u2069'
static InlineSpan SDGALtrText.span(String text, {TextStyle? style, String? semanticsLabel})
```

```dart
// On its own line: a Text laid out left to right.
SDGALtrText('+966 50 123 4567', style: SDGATextStyles.textMediumMedium.copyWith(color: colors.texts.defaultColor))

// Inside a sentence you build.
Text.rich(TextSpan(children: [
  const TextSpan(text: 'أرسلنا رمز التحقق إلى '),
  SDGALtrText.span('+966 50 123 4567'),
]))

// Inside a translated message ("We sent the code to {phone}.").
Text(l10n.codeSentTo(SDGALtrText.isolate(phone)))
```

- The widget lays its text out left to right (`textDirection: TextDirection.ltr`), and `textAlign` `start`/`end` (and the inherited default) follow the ambient `Directionality`, so in Arabic the value lines up on the right with the text around it, as `SDGAAmount` does. Don't wrap a plain `Text(textDirection: ltr)` in `Align` yourself.
- `span` and `isolate` wrap the text in a left-to-right isolate (U+2066 … U+2069): the value keeps its order and doesn't reorder the words around it. The isolate characters are invisible; `span`'s screen-reader text leaves them out (`semanticsLabel` defaults to the text), `isolate`'s string keeps them, so give its `Text` a `semanticsLabel` if a test or a reader trips on them.
- Screen readers get the widget's text with a left-to-right direction. Pass `semanticsLabel` to read it differently (a phone number in groups, "050 123 4567").
- Inputs: an LTR field is `SDGATextField(textDirection: TextDirection.ltr, ...)` ([forms.md §6](forms.md#6-affixes)); amounts use `SDGAAmount`; dates written by `SDGADateFormat.compact` are already one left-to-right run.
