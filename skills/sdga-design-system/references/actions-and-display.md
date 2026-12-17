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

---

## 1. Shared setup and enums

```dart
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart'; // SDGAIconsStroke/SDGAIconsSolid are NOT re-exported
```

- Every widget reads colours with `SDGAColorScheme.of(context)`, so the app theme must be built with `ThemeData(...).applySDGATheme()`.
- Text style, icon size and icon colour come from `DefaultTextStyle`/`IconTheme` set by the widget. Pass a plain `Text('...')` / `Icon(SDGAIconsStroke.x)` and do not set `style`, `size` or `color` yourself.
- Directional icons from `sdga_icons` (horizontal and diagonal arrows and chevrons, undo/redo, reply, send, help, indent, lists, …) mirror in RTL on their own (`matchTextDirection: true`, since sdga_icons 1.1.0), as Material's do. Use one icon for one meaning (`arrowLeft01` for back, `arrowRight01` for forward) and **don't** flip it yourself (no `Transform.flip`, no picking left or right from `Directionality`): that mirrors it twice. Icons with a physical direction (`textAlignLeft`, `rotateLeft01`, gestures) and `logout01`/`login01` don't mirror.

| Enum | Values | Used by |
|---|---|---|
| `SDGAWidgetSize` | `small`, `medium`, `large` | buttons, feedback icon, accordion, pagination, chip, progress bar, skeleton rectangle, carousel arrows and dots |
| `SDGAWidgetStyle` | `neutral`, `brand`, `onColor` | link, spinner, chip, progress bar (no `onColor`) |
| `SDGAWidgetColor` | `neutral`, `info`, `success`, `warning`, `error` | featured icon, feedback icon |
| `SDGAAlertType` | `neutral`, `success`, `info`, `warning`, `error` (each has `.color` -> `SDGAWidgetColor`) | banner |

On-colour variants (`onColor: true` or `SDGAWidgetStyle.onColor`) are for dark or brand backgrounds, for example `SDGAColorScheme.of(context).backgrounds.saFlag`.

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
  onPressed: isBusy ? null : _submit,
  child: const Text('Submit'),
)
```

### Gotchas
- `SDGAButton.destructive*` honours `onColor`: on-colour danger labels, disabled colours and focus rings; `primary` becomes a white fill with a red label.
- `removeBackground` only changes the resting background. Hover, pressed and focus backgrounds still apply.
- Icon-only variants (`.icon`, `.destructiveIcon`, `.close`, `.fab` without child) have no accessible label. Pass `tooltip:` (which is also the semantic message) or wrap the button in `Semantics(label: ...)`.
- `.fab` is a plain widget: pass it to `Scaffold.floatingActionButton` yourself. Its corners are fully rounded. `.close` is also fully rounded; everything else uses `radiusSmall`.
- No `selected` param. Drive a selected look through `statesController.update(WidgetState.selected, true)`.
- **Long labels wrap.** A `Text` label shrinks to the width the button gets and wraps onto more lines (centred), and the button grows taller; it never gets shorter than its size. `maxLines: 1` keeps one line with an ellipsis; use it only for short, known labels, because text cut off at large text sizes can't be read. A `Text` with its own `maxLines` wins. Any label gets the width left by the icons, as in Flutter's buttons, so give a `Row` label `mainAxisSize: MainAxisSize.min` or it stretches the button to the full width. Give a full-width button bounded width (e.g. `SizedBox(width: double.infinity, ...)`) rather than an unbounded `Row`.

#### DGA usage
- One primary action per screen. High emphasis → `SDGAButtonStyle.primaryBrand` (or `primaryNeutral`); medium → `secondary` / `secondaryOutline`; low → `subtle` / `transparent`. Every other action on the screen uses medium or low emphasis.
- Don't use a button to move to another page; use `SDGALink` or `SDGATabBar`. Buttons perform actions or open other components (menu, dialog).
- Irreversible actions (delete data, cancel an important process) → `SDGAButton.destructive*`, and confirm first with `showSDGADialog` + `SDGAAlertDialog`.
- `SDGAButton.menu` only opens a list of options (`SDGAMenu`). Don't bury critical actions in a menu. `SDGAButton.close` is for dismissing dialogs, banners and panels.
- Size: `large` for primary or emphasised actions, `medium` for standard ones, `small` only for tight spaces. Only `large` meets the 44 px target; see [design-guidelines.md §4.5](design-guidelines.md#45-touch-targets).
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
| `visited` | uses the visited colour when at rest |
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
- Links inside body text use `inline: true` (underline), so they don't rely on colour alone ([design-guidelines.md §2.3](design-guidelines.md#23-dont-rely-on-colour-alone)).
- Set `visited: true` for destinations the user has already opened (the app has to track this; the widget doesn't).
- States Default, Hovered, Pressed, Focused, Visited and Disabled are built in; don't restyle them (DGA checklist #14). Use `style: SDGAWidgetStyle.onColor` on brand or dark backgrounds.

---

## 4. SDGATag

**Use for** labelling or categorising (standard tag), compact icon tags, and item status (status tag). Tags are not interactive.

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
| `SDGATagStyle` | `inverted` (solid), `subtle` (light), `ghost` (no background, coloured dot) |

```dart
const SDGATag.status(
  status: SDGATagStatus.success,
  style: SDGATagStyle.subtle,
  label: Text('Approved'),
)
```

Gotchas: status tags (including `customStatus`) are always pill-shaped with no border. `customStatus` uses `backgroundColor` for both `inverted` and `subtle` (no light variant can be derived), and `ghost` drops the background. Pass `textColor` too; it is always respected. Use `SDGATagColor.onColor` only on dark or brand backgrounds.

#### DGA usage
- Status colours are for status only. Use `SDGATag.status()` (or `SDGATag` with `success`/`error`/`warning`/`info`) when the tag reports a state that needs attention: approved, rejected, pending, processing. For categories and general labels use `SDGATagColor.neutral` (DGA checklist #26). A brand/primary tag colour is not exposed by the package.
- Request statuses: use one mapping across the app, so a colour means the same thing on every list and detail page:

  | Status | `SDGATagStatus` |
  |---|---|
  | new, submitted, under review, in progress, scheduled | `info` |
  | action needed (missing documents, payment due, a correction) | `warning` |
  | approved, completed, paid, issued | `success` |
  | rejected, cancelled by the agency, expired, failed | `error` |
  | draft, cancelled by the user, closed, archived | `neutral` |

  The colour follows what the user has to do, not the agency's internal step: "waiting for you" is `warning` even when the agency calls it "pending", and everything the user just waits on is `info`. Keep the label text distinct too (DGA #6: colour is never the only cue).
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

| Callbacks | Kind | Behaviour |
|---|---|---|
| `onSelected` | filter chip | a tap calls `onSelected(!selected)`; the parent rebuilds with the new `selected`. Reports `selected` to screen readers. |
| `onPressed` | action chip | a tap calls `onPressed` |
| `onDeleted` (alone or with one of the above) | input / removable chip | adds a delete button in the trailing slot; with `onDeleted` alone only that button reacts |
| none | display only | not tappable or focusable, keeps its normal (not disabled) colours |

| Param | Notes |
|---|---|
| `onSelected` / `onPressed` | mutually exclusive (asserted) |
| `trailingIcon` | can't be combined with `onDeleted` (asserted); the delete button takes the trailing slot. Change its icon with `deleteIcon` (default `Icon(SDGAIconsStroke.cancel01)`). |
| `deleteButtonTooltipMessage` | the delete button's tooltip (an `SDGATooltip`, shown on long press or mouse hover while the chip is enabled) and its semantics label; the tooltip adds no second label. Defaults to `MaterialLocalizations.deleteButtonTooltip`. |
| `style` | `brand` (green, DGA "Primary"), `neutral` (grey), `onColor` (on brand/image backgrounds) |
| `size` | `large` 32px high (icon 18, `textMediumMedium`), `medium` 24 (icon 14, `textExtraSmallMedium`), `small` 20 (icon 10, `textExtraExtraSmallSemiBold`). Grows taller with the system text size. |
| `rounded` | `true` = pill (`radiusFull`), `false` = `radiusSmall` corners |
| `enabled` | `false` uses the disabled colours and ignores taps, including the delete button |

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
- Interactive chips use `SDGAAction` (no ripple, 100ms colour transitions; `onColor` chips change instantly). No `tooltip` param.

#### DGA usage
- Chip vs tag: a chip is interactive (select, filter, act, remove); `SDGATag` is a non-interactive label or status. Don't use a display-only chip where a tag fits, and don't make a tag tappable. To pick exactly one of a few views use `SDGAContentSwitcher`.
- Typical uses: filtering a result list (filter chips with `onSelected`, e.g. on a search results page, DGA checklist #10), showing values the user entered or picked that can be removed (`onDeleted`), and quick actions (`onPressed`).
- Style: `brand` (default) is the DGA Primary chip; `neutral` for lower emphasis; `onColor` only on brand, dark or image backgrounds (DGA checklist #2).
- States Default, Hovered, Pressed, Selected, Focused and Disabled are built in; don't restyle them. Disable with `enabled: false`, not by dropping the callbacks (that keeps the normal colours).
- Labels are short (one or two words). Use a leading icon to categorise the chip; the trailing slot is for the delete button or a secondary-action icon.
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
| 1-9 | 16x16 circle |
| 10-99 | 16px high pill |
| >= 100 | "99+" |

```dart
Stack(clipBehavior: Clip.none, children: [
  const Icon(SDGAIconsStroke.notification01),
  const PositionedDirectional(top: -4, end: -4, child: SDGABadge(count: 3)),
])
```

Gotchas: there is no positioning helper, so overlay it yourself. Text is always `texts.onColorPrimary`. Negative counts are not validated.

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

`SDGAAvatarGroup({required List<SDGAAvatar> avatars, size = SDGAAvatarSizes.tiny, stacked = true, square = false, alignment = Alignment.center})`. It shows as many avatars as fit the width; the last visible slot becomes "+N". (`type` is deprecated since 1.2.0 and has no effect; don't pass it.) Under unbounded width (e.g. in a `Row`) it sizes itself to fit all avatars.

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
- Only the three approved contents (DGA checklist #31): `SDGAAvatar.image` for the user's own or system photo, `SDGAAvatar.initials` from the user's name, `SDGAAvatar.icon` when the user hasn't set a photo or the system doesn't allow one. Don't customise the shape, border or colours.
- Size by context. DGA "small" 24/32 px → `SDGAAvatarSizes.tiny` / `extraSmall` (table cells, compact components); DGA "medium" 40/48 → `small` / `medium` (the default for profile panels, cards, list tiles); DGA "large" 64/80/120 → `large` / `extraLarge` / `huge`, used sparingly. The package names are one step smaller than the DGA's.
- Circle is the standard shape; `square: true` is the rectangular alternative. Pick one per screen.
- Groups: `stacked: true` overlaps the avatars, `stacked: false` spaces them.
- Give image avatars the user's name for screen readers: `Image.network(url, semanticLabel: name, fit: BoxFit.cover)`, or wrap the avatar in `Semantics(label: name, image: true)`.

---

## 8. SDGAFeaturedIcon

**Use for** a decorative icon in a coloured container (card headers, empty states).

`SDGAFeaturedIcon({size = SDGAFeaturedIconSizes.large, style = SDGAFeaturedIconStyle.dark, color = SDGAWidgetColor.success, circular = false, required Widget icon})`

| Enum | Values |
|---|---|
| `SDGAFeaturedIconStyle` | `dark` (solid colour background, on-colour icon), `light` (pale 50-shade background, coloured icon), `outline` (no background, coloured border and icon) |
| `SDGAFeaturedIconSizes` (box/icon) | `small` 32/16, `medium` 40/20, `large` 48/24, `extraLarge` 56/28 |

```dart
const SDGAFeaturedIcon(
  icon: Icon(SDGAIconsStroke.checkmarkCircle02),
  circular: true,
  style: SDGAFeaturedIconStyle.light,
  color: SDGAWidgetColor.success,
)
```

`dark` is the solid saturated background with an on-colour icon; `light` is the pale tint with a coloured icon.

#### DGA usage
- Any standalone icon larger than 24 px must be a featured icon, used at its own sizes and colours (DGA checklist #6). Don't scale a bare `Icon` up instead.
- `color` defaults to `SDGAWidgetColor.success`. Status colours are for status only, so for decorative or classifying use (card headers, empty states, categories) pass `color: SDGAWidgetColor.neutral` (DGA checklist #6). A brand/primary colour is not exposed by the package.
- Icon choice, sizes and labelling: see [design-guidelines.md §5](design-guidelines.md#5-iconography).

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

Gotchas: `addRing` has no effect when `outlineBorder` is true. Ring colours come from the theme (`backgrounds.neutral100` / `info50` / `success50` / `warning50` / `error50`), so they follow dark mode. Changing `iconFillColor` repaints. On web the glyph cut-out is filled with `backgrounds.white` unless you pass `iconFillColor`. `type` and `color` are independent, so set both.

#### DGA usage
- Use it only to signal a real status (success, error, warning, info, confirmation) and keep `color` matched to `type`; don't use it as a decorative icon (DGA checklist #6). For decoration use `SDGAFeaturedIcon` with `SDGAWidgetColor.neutral`.
- Pair it with text that states the status, since colour and shape alone aren't enough ([design-guidelines.md §2.3](design-guidelines.md#23-dont-rely-on-colour-alone), [§5](design-guidelines.md#5-iconography)).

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

The bar is a Material `LinearProgressIndicator` with DGA colours. `value`, `semanticsLabel` and `semanticsValue` mean what they do on `LinearProgressIndicator`; Material 3's `trackGap` and stop indicator are always turned off, whatever the app's `ProgressIndicatorTheme` says.

| Param | Notes |
|---|---|
| `value` | 0.0-1.0, clamped. `null` = indeterminate (animated). Changes animate over 300ms (`easeInOut`). |
| `labelText` / `label` | above the bar; only one (asserted). `labelText` renders an `SDGALabel` and is also the default `semanticsLabel`; a `label` widget is not. Whenever the bar has a semantics label (`labelText` or `semanticsLabel`), the visible label is hidden from screen readers, so `semanticsLabel` replaces it and nothing is read twice. |
| `helperText` / `helper` | below the bar, after an icon (help icon; check mark when `success`; "X" when `error`). Only one (asserted). |
| `showPercentage` | shows the percentage inside the fill, **only** on `size: large`, only with a non-null `value`, and only when the fill is wide enough for the text |
| `size` | bar thickness: `small` 4px (default), `medium` 8, `large` 16 (grows with the text size so the percentage fits). Also sets the label and helper text sizes. |
| `style` | `brand` (green, DGA Primary) or `neutral` (dark grey). `onColor` asserts. |
| `success` / `error` | the outcome: the whole bar fills in the success/error colour and the helper text takes that colour and icon. Not both (asserted). |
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

**Use for** the DGA "Circular Progress Bar": a ring that shows a task's progress, with the percentage (or other short content) and an optional caption in the centre. Good for dashboard metrics and prominent single-task progress.

`SDGACircularProgressBar({double? value, size = SDGACircularProgressBarSize.extraLarge, style = SDGACircularProgressBarStyle.primary, Widget? label, showLabel = true, Widget? caption, String? semanticsLabel, String? semanticsValue})`

The ring is a Material `CircularProgressIndicator` (`value`, `semanticsLabel` and `semanticsValue` behave as there; `trackGap` and `padding` are forced off). Differences: the arc starts at 9 o'clock and grows clockwise (mirrored in RTL), its round ends stay inside the arc, and a value of 0 draws no dot.

| Enum | Values |
|---|---|
| `SDGACircularProgressBarSize` (diameter/stroke) | `extraSmall` 64/4, `small` 80/7, `medium` 120/10, `large` 160/14, `extraLarge` 200/20 (default). `.diameter`, `.strokeWidth`, `.supportsCaption` (false for `extraSmall` and `small`). |
| `SDGACircularProgressBarStyle` | `primary` (green arc), `neutral` (dark grey arc), `success` (full green ring, check icon), `error` (full red ring, "X" icon) |

| Param | Notes |
|---|---|
| `value` | 0.0-1.0, clamped; `null` spins (indeterminate) and hides the default percentage. Changes animate over 300ms. |
| `label` | replaces the centre content (default: rounded percentage such as `50%`, or the check/"X" icon for `success`/`error`). Gets the size's bold style, one line. |
| `showLabel` | `false` hides the label (and the default percentage or icon) |
| `caption` | short text under the label, max 2 lines, coloured by style. Asserts on `extraSmall` and `small`. Merged into the accessible label. |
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
- The widget is a fixed square of `size.diameter`. The centre content scales down (never overflows) at large text sizes.
- `success` and `error` always draw a full ring; `value`, if given, is still announced. Without a `value` they announce no number, so give them a `semanticsLabel` or `caption` that states the outcome.
- The whole widget is one semantics node (`MergeSemantics`): progress value plus `semanticsLabel` and caption.
- Reduce motion (`MediaQuery.disableAnimationsOf`): value changes jump, and the indeterminate spin (`value: null`) pauses on a still, short arc, as `SDGAProgressBar` does.

#### DGA usage (progress bars)
- Use a progress bar when the task's progress can be measured: pass `value` and update it. Use `value: null` only while the amount isn't known yet (e.g. before the upload size arrives); for short, unmeasured waits use `SDGASpinner`.
- Linear vs circular: `SDGAProgressBar` for tasks inside a flow (file uploads, data processing, form submission); `SDGACircularProgressBar` for a single prominent figure (a completion rate, a dashboard metric). For progress through named steps use `SDGAStepper` (see [navigation.md](navigation.md)).
- Always label the task: `labelText:` on the linear bar (it becomes the accessible label), `semanticsLabel:`/`caption:` on the circular one. Use `helperText:` for detail such as size done or time left.
- Show the outcome with `success: true` / `error: true` (circular: `SDGACircularProgressBarStyle.success` / `error`) and say it in words in `helperText` / `caption`; the colour and icon alone aren't enough ([design-guidelines.md §2.3](design-guidelines.md#23-dont-rely-on-colour-alone)). For an error, tell the user what to do next.
- Style: `brand`/`primary` by default, `neutral` for lower emphasis. On-colour progress bars are not exposed by the package.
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
| `baseColor` / `highlightColor` | backAndForth: the two gradient ends (middle is halfway between). sweep: the colour outside / inside the band (defaults `backgrounds.neutral100` / `neutral25`). |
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
- Shapes work without an `SDGASkeleton` above them but are static (first frame of `backAndForth`, default colours).
- The animation stops (first frame) when `enabled: false`, when reduce motion is on (`MediaQuery.disableAnimationsOf`) and while a `TickerMode` above is off (e.g. a hidden route).
- With `backAndForth`, non-skeleton widgets inside `child` render as they are; with `sweep` they become silhouettes. Either way they're excluded from semantics.
- Both animations follow the reading direction (start to end edge, right to left in RTL) and follow dark mode through the theme colours.

#### DGA usage
- Use a skeleton when you know the layout of the content that's loading (lists, cards, feeds, dashboards, profiles); mirror that layout closely with the DGA shapes: circles for avatars and logos, squares for thumbnails and icons, rectangles for buttons, fields and banners, lines for text.
- Keep `SDGASkeletonAnimation.backAndForth` (the DGA "Animated Gradient"); `sweep` is a package extra.
- Replace the whole skeleton with the real content when it arrives (e.g. with an `AnimatedSwitcher`). Don't leave skeleton parts behind or mix them with loaded content in one block.
- Accessibility: pass `semanticLabel:` (e.g. 'جارٍ تحميل المحتوى، يرجى الانتظار') so screen readers know content is loading; the shapes themselves are already hidden and never take focus. When it's swapped for content the skeleton leaves the semantics tree with it.
- Motion: the built-in animation is subtle and stops for reduce motion; don't speed it up with a short `period`, and use `enabled: false` if the user should be able to pause it.
- Make the skeleton responsive like the content: use `Expanded`, `widthFactor` or `SDGASkeletonLine.text` rather than fixed widths that truncate on phones.
- Don't recolour the placeholders; the default neutral colours are the approved contrast (DGA checklist #46).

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
| `onDismissPressed` | non-null adds a medium close button (no background) at the top end, centred on the first line, and the screen-reader dismiss action |
| `lineProgress` | `Animation<double>?`, how much of the bottom line to draw from the start edge (0 to 1); null draws it full. `showSDGABanner` uses it for its countdown |

Layout (DGA "Notification"): icon, bold lead text, message, then link and button flow on one line when they fit. With plain `title`/`content` strings the lead and message are one paragraph, so a long message wraps under the lead text; with `titleWidget`/`contentWidget` they are two items in a `Wrap`. The link and button follow the message and move to the next line (and stack) when they don't fit. The content is inset 48px on each side (24px when the screen is narrower than 600px; the dismiss side keeps 48px for the close button) with 8px vertical padding, so a one-line banner is 56px high. It has 2px corners (`radiusExtraSmall`), a type-tinted background and a 2px coloured line along the bottom edge (drawn over the padding, so it doesn't add height).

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
- The close button has no tooltip or semantics label (not configurable from this widget), so screen readers hear an unlabelled button.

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

**Use for** grouping related content and actions. It comes in three flavours: normal, selectable (checkbox) and expandable. Selectable and expandable cards are **stateless**: the parent owns `isSelected`/`isExpanded`.

| Constructor | Specific params |
|---|---|
| `SDGACard()` | `onTap`, `primaryAction`, `secondaryAction`, `enabled = true`, `onFocusChange` (`ValueChanged<bool>?`), `focusNode`, `autofocus = false` |
| `SDGACard.selectable()` | **required** `isSelected`, **required** `onSelectionChanged` (`ValueChanged<bool>?`; null disables the card); `onFocusChange`, `focusNode`, `autofocus = false` |
| `SDGACard.expandable()` | **required** `isExpanded`, **required** `expandedChild`, **required** `onExpandedChanged` (null disables the card); `padExpandedChildHorizontally = true` |

Shared: `effect = SDGACardEffect.shadow`, `image`, `imageAspectRatio = 16/9`, `icon`, `title`, `description`, `child`, `semanticContainer = true`, `padChildHorizontally = true`.

`SDGACardEffect`: `shadow`, `noShadow`, `stroke`.

Layout order: image, icon, title + description, child, then (expanded child), then bottom actions (secondary before primary, in a horizontal scroll) or the expand chevron button. Title uses `textLargeBold`; description, child and expandedChild use `textMediumRegular`.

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
      color: SDGAWidgetColor.neutral), // decorative: neutral, not a status colour
  title: const Text('Card title'),
  description: const Text('Some description'),
  secondaryAction: SDGAButton(style: SDGAButtonStyle.secondaryOutline,
      onPressed: () {}, child: const Text('Cancel')),
  primaryAction: SDGAButton(onPressed: () {}, child: const Text('Continue')),
)
```

Gotchas:
- Set `padChildHorizontally: false` when `child` contains a horizontal list, then pad the inner widgets with `SDGANumbers.spacingXL`.
- `enabled: false` greys the card but does **not** disable `primaryAction`/`secondaryAction`. Null their `onPressed` too.
- Expandable: a null `onExpandedChanged` disables only the chevron button; the card keeps its normal look (`enabled` stays true). The collapsed `expandedChild` is hidden from screen readers and keyboard focus, and the expanded content sits 20px below the content above it.
- A normal card with `onTap` is keyboard-focusable (Tab, then Enter/Space), shows the focus border, and is announced as tappable. Without `onTap` it is not focusable, has no tap semantics and no hover/pressed feedback.

#### DGA usage
- Use a card to group information and actions about one object or concept. Variants: default `SDGACard()`, `SDGACard.selectable()` for picking one or more items, `SDGACard.expandable()` to toggle extra content.
- Actionable cards must show a clear CTA: pass `primaryAction` (and optionally `secondaryAction`) instead of relying on `onTap` alone. CTAs are optional on informational cards (DGA checklist #28).
- Use the predefined looks only: `effect` `shadow` / `noShadow` / `stroke`, with or without `image`, `icon`, `title`, `description` (DGA checklist #28).
- The only permitted adjustments are the alignment of inner elements and the inner spacing when showing several cards together. Don't change radius, colours or borders (DGA checklist #28).
- `icon` is a `SDGAFeaturedIcon` that shows the card's type. Use `SDGAWidgetColor.neutral` unless it reports a status ([§7](#8-sdgafeaturedicon)).
- Extra content in `child` follows the DGA anatomy: an `SDGAAvatar`, `SDGATag`s, a `SDGARatingBar`.
- The DGA anatomy shows ghost/tertiary card actions. In a list or grid of cards give the actions an explicit lower-emphasis `style` (`secondaryOutline`, `subtle`, `transparent`); `SDGAButton`'s default `primaryBrand` on every card breaks the one-primary-per-screen rule ([§2](#2-sdgabutton)).
- States Default, Hovered, Focused and Disabled are built in. Disable with `enabled: false` (normal) or a null `onSelectionChanged` / `onExpandedChanged`, and null the actions' callbacks too.

---

## 16. SDGAAccordionList and SDGAAccordion

**Use for** progressive disclosure where at most one section is open at a time.

`SDGAAccordion<T>({required Widget title, required Widget body, required T value, bool disabled = false})` is a plain data class, not a widget.

`SDGAAccordionList<T>({size = SDGAWidgetSize.large, iconAffinity = SDGAAccordionIconAffinity.trailing, T? initialOpenAccordionValue, children = const [], SDGAAccordionCallback? expansionCallback, animationDuration = kThemeAnimationDuration, flushPadding = false, flushEndPadding = false})`

- `SDGAAccordionIconAffinity`: `leading`, `trailing`.
- Header min height: small 40, medium 48, large 56.
- `SDGAAccordionCallback = void Function(int accordionIndex, bool isExpanded)`. When opening one, it is called first with `(oldIndex, false)`, then `(index, true)`.

```dart
SDGAAccordionList<int>(
  initialOpenAccordionValue: 1,
  children: const [
    SDGAAccordion(value: 1, title: Text('Eligibility', maxLines: 1), body: Text('...')),
    SDGAAccordion(value: 2, title: Text('Documents', maxLines: 1), body: Text('...')),
    SDGAAccordion(value: 3, title: Text('Fees', maxLines: 1), body: Text('...'), disabled: true),
  ],
)
```

Gotchas: it requires a `Material` ancestor and `MaterialLocalizations` (it asserts both). `value`s must be unique (asserted). Open state is internal; `initialOpenAccordionValue` is read only in `initState`. Use `maxLines: 1` titles. `flushEndPadding: true` makes the body's end padding match its start padding (16px, or 0 together with `flushPadding: true`).

#### DGA usage
- Use it to fit a lot of content into a small space through progressive disclosure (FAQs, service conditions, required documents). Keep content that every user needs visible instead of collapsed.
- Each title must say clearly what its panel contains, since screen readers announce the header and its expand/collapse state.
- Interactive states (Default, Hovered, Pressed, Focused, Disabled) and Expanded/Collapsed are built in; don't restyle them (DGA checklist #15). Use `disabled: true` on an `SDGAAccordion` for a section that can't be opened.
- Only one panel can be open at a time. Several panels open together is not exposed by the package.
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

Gotchas: it is stateless, so update `selectedItem` in `onChanged`. A null `onChanged` disables it. Height is fixed at 32. `padding`/`physics` apply only when `scrollable: true`. Items are keyed by `ValueKey(item)`, so items must be unique. `scrollable: false` needs bounded width.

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
  size: SDGAWidgetSize.small,
  onPageChange: (p) => setState(() => _page = p),
)
```

Gotchas: it is stateless. A null `onPageChange` disables everything. Every control is a labelled button for screen readers; the arrows use the localized `MaterialLocalizations` previous/next page labels, so a `MaterialApp` is needed.

#### DGA usage
- Use it to split a large result set (search results, request lists) into pages the user moves through in order.
- It already has the DGA anatomy (previous, page items, current page, next) and states (Default, Hovered, Current page, Focused). Use it as is (DGA checklist #45).
- On touch screens prefer `SDGAWidgetSize.large` (40 px); `small` (24) is for dense desktop tables ([design-guidelines.md §4.5](design-guidelines.md#45-touch-targets)).

---

## 19. SDGAAction

**Use for** building custom interactive surfaces with SDGA state handling (hover, pressed, focused, disabled, selected). This is the primitive behind buttons, links, cards and tabs. Prefer the higher-level widgets.

`SDGAAction({child, onTap, onTapDown, onTapUp, onTapCancel, onDoubleTap, onLongPress, onSecondaryTap, onSecondaryTapUp, onSecondaryTapDown, onSecondaryTapCancel, onHighlightChanged, onHover, borderRadius, boxShadow, WidgetStateProperty<BoxBorder?>? border, WidgetStateProperty<Color?>? backgroundColor, WidgetStateProperty<Gradient?>? gradient, WidgetStateProperty<Color?>? textColor, WidgetStateProperty<TextStyle?>? textStyle, enableFeedback = true, excludeFromSemantics = false, focusNode, canRequestFocus = true, onFocusChange, autofocus = false, bool? selected, mouseCursor, statesController, animationDuration = Duration(milliseconds: 100)})`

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
- `textColor` also sets the `IconTheme` colour. Gradient wins over `backgroundColor`.
- `SDGAUtils.resolveWidgetState` priority: pressed > disabled > hovered > focused > error > scrolledUnder > dragged > selected > fallback.
- Keyboard Enter/Space runs `onTap` only.
- There is no ripple; style changes are animated (`animationDuration`).
- It sets no button role or label. Wrap it in `Semantics(button: true, label: ...)` yourself.

---

## 20. SDGADivider and SDGAVerticalDivider

`SDGADivider({double? thickness, double? indent, double? endIndent})` and `SDGAVerticalDivider({double? thickness, double? indent, double? endIndent})`. The defaults are thickness 1 and indents 0, and negative values assert. The colour is always `borders.neutralPrimary`. Static helper: `SDGADivider.createBorderSide({required Color color, double? width})`.

```dart
const SDGADivider(indent: 16, endIndent: 16)
```

Gotcha: `SDGAVerticalDivider` needs bounded height, for example inside an `IntrinsicHeight` or a fixed-height `Row`.

#### DGA usage
- `SDGADivider` separates sections stacked vertically; `SDGAVerticalDivider` separates columns or items side by side.
- Use dividers consistently across the app for the same kind of break, and don't overuse them; spacing alone often separates content well enough.
- On phones, drop dividers that only add clutter.
- Don't change the colour; the fixed `borders.neutralPrimary` is the approved contrast. Dividers are decorative and never take focus.

---

## 21. SDGAPlaceholder

`SDGAPlaceholder({message = 'CONTENT', fallbackWidth = 280.0, fallbackHeight = 280.0, dense = false})`. This is DGA's swap placeholder: a light primary box with a dashed primary border and 4px corners, for prototyping layouts. `dense: true` uses the small (10px regular) message text of DGA's `Size=Small`.

```dart
const SDGAPlaceholder(message: 'MAP')
```

It behaves like Flutter's `Placeholder`: it fills bounded constraints and uses `fallbackWidth`/`fallbackHeight` only where they are unbounded. Colours come from the theme (`borders.primary`, `backgrounds.primary50`, `texts.primary`). Do not ship it.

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

`SDGAExpandIcon({bool isExpanded = false, double iconSize = 16.0})`. It shows an `arrowDown01` chevron that rotates 180 degrees in 200ms when `isExpanded` changes. `iconSize` must be greater than 0. The colour comes from `IconTheme`. It is display-only, so wrap it in a button or `SDGAAction` to make it tappable.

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
| `controller` | read the page (`controller.page`), move (`animateToPage`, `jumpToPage`), start elsewhere (`PageController(initialPage: 2)`) or let neighbours peek in (`viewportFraction: 0.9`). The dots follow controller moves. Null = an internal controller at slide 0. |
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
- Reduced motion also makes arrow, dot, key and auto-play page changes jump instead of animating, and the selected dot changes colour at once (normally a 200ms fade).
- Semantics: the slide area is one container labelled with the current position and is a live region, so manual page changes are announced. While auto-play is active it is **not** a live region, so it doesn't interrupt every few seconds. Arrows are buttons ("Previous page" / "Next page", disabled at the ends without `loop`); dots are buttons with the same label as the slide area, the current one marked selected.
- Arabic defaults: the slide, dot and arrow labels all come from `SDGALocalizations` and switch to Arabic from the locale alone (arrows: `carouselPreviousButtonLabel` / `carouselNextButtonLabel`, "الصفحة السابقة" / "الصفحة التالية"); other locales get English. They don't read `MaterialLocalizations`, so they don't require a `MaterialApp`. To change them app-wide, subclass `SDGALocalizationsAr`/`SDGALocalizationsEn` ([foundations.md §2.3](foundations.md#23-rtl--arabic)); per carousel, pass `previousSemanticLabel` / `nextSemanticLabel`.
- Dot hit areas include the padding and half the gap on each side (about 20x36 for medium dots in the `dots` style), still under 44px; swiping and the arrow keys are the main ways to move.
- The `arrows` style takes 184px of width for two large arrows and their 44px gaps (152px at `small`), so on a phone prefer `dots`.
- Colours: selected dot `steppers.buttonCompleted`, others `backgrounds.neutral200`; arrows use the `buttons.*` primary or neutral tokens and `globals.backgroundDisabled` / `textDefaultDisabled` when disabled. They follow dark mode.

#### DGA usage
- Use a carousel to browse a set of related, equally weighted items where seeing one at a time is fine: promotional banners, featured services, photo galleries, news highlights.
- Don't hide key content in later slides: many users never move past the first. Required information, the main call to action or anything the user must compare belongs on the page itself, e.g. a list or grid of `SDGACard`s ([§15](#15-sdgacard)). Keep the set short so the dots fit on one row. For progress through steps use `SDGAStepper`; to switch views of the same content use `SDGAContentSwitcher` or `SDGATabBar`.
- Variant: DGA "Carousel Controls" (dots) → `SDGACarouselStyle.dots`, or `dotsOnly` inside a card or other container; DGA "Carousel Arrows" → `SDGACarouselStyle.arrows`, better on wide screens with a mouse. `arrowStyle: primary` stands out on plain or image backgrounds; `subtle` is quieter. Showing arrows and dots together is not exposed by the package.
- Auto-play: leave `autoPlay` off unless the slides are decorative. Moving content is hard to read and follow; the widget already pauses on touch, hover and focus and turns auto-play off with reduced motion. A visible pause/play control is not exposed by the package.
- Accessibility: give each slide its own meaningful content for screen readers (`Image(semanticLabel: ...)`, real `Text`), and use `semanticLabelBuilder` when the position alone isn't enough (e.g. `'الشريحة ${i + 1} من $n: ${titles[i]}'`). The arrow labels are already localized (see above); override them only to change the wording.
- Keyboard: the carousel, its arrows (Tab, Enter/Space) and the arrow keys are built in, and focus never gets trapped; don't add your own key handling. Interactive content inside a slide stays reachable with Tab.
- States Default, Hovered, Pressed, Focused and Disabled of the arrows and the dot colours are built in; don't restyle them, so the controls keep their contrast.
- Responsive: choose `height` per screen size (see [design-guidelines.md §4.3](design-guidelines.md#43-breakpoints-and-grid)) and prefer `dots` on phones, where swiping is natural and arrows take too much width.

---

## 26. SDGAEmptyState

**Use for** a screen, list or section with nothing to show: empty ("nothing here yet"), no results (a search or filters matched nothing) and a load error with nothing to show (with a retry).

`SDGAEmptyState({required Widget icon, required Widget title, Widget? description, List<Widget> actions = const [], bool liveRegion = false, EdgeInsetsGeometry padding = const EdgeInsets.symmetric(vertical: SDGANumbers.spacing4XL)})`

It is a centred column, at most 480 wide (`SDGAEmptyState.maxContentWidth`): `icon` in a neutral, circular, light, extra-large `SDGAFeaturedIcon` (hidden from screen readers), `title` in `textLargeSemiBold` / `texts.display` marked as a heading, `description` in `textMediumRegular` / `texts.secondaryParagraph`, then `actions` centred in a `Wrap` (they wrap onto more lines when there is no room). It is as tall as its content plus `padding`; wrap it in `Center` to centre it in a screen.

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
      child: const Text('حاول مرة أخرى'),
    ),
  ],
)
```

Gotchas:
- The featured icon is always neutral; there is no colour parameter. The words say what happened (DGA #6: status colours for status). For a status the user must notice, use an `SDGAInlineAlert`.
- No compact variant: an error next to content that did load is an `SDGAInlineAlert` with a retry in `actions:` ([overlays-and-feedback.md §10](overlays-and-feedback.md#10-sdgainlinealert)), not a small empty state. In a small section, pass a smaller `padding` (e.g. `EdgeInsets.zero`).
- When it appears in place of content without the user moving to it (an error that replaces a loading skeleton, "no results" after a search or filter change), set `liveRegion: true`: the title and description become a live region (`Semantics(liveRegion: true)`) and screen readers announce them. Leave it off for a state that is there when the screen opens (an empty list). If the screen already announces a result count in a live region ([screen-patterns.md §7](screen-patterns.md#7-list-with-search-filters-and-states)), don't announce twice: keep one of them.

#### DGA usage
- Every empty, no-results or error state says what to do next and offers it; none is a dead end. "Nothing here yet" and "no results" are different states with different actions (start something / clear the filters).
- One action is usual (`secondary`, or the default primary when it is the only thing to do on the screen); two at most, e.g. "حاول مرة أخرى" and "تواصل معنا".

---

## 27. SDGABottomActionBar

**Use for** a screen's main actions: fixed to the bottom of a long screen, or at the end of a short single-task screen's content.

```dart
SDGABottomActionBar({required List<Widget> children, double maxWidth = 720, EdgeInsetsGeometry? padding})
SDGABottomActionBar.inline({required List<Widget> children, double maxWidth = 480, EdgeInsetsGeometry? padding})
```

Pass the actions (usually `SDGAButton`s) in reading order with **the primary one last**. They share a row in equal widths, the primary at the end (on the left in Arabic). When any action doesn't fit its share at its natural width (a narrow window, a long label, large text), they stack at full width with the primary **on top**, 8 apart (12 apart in a row). The actions are centred at most `maxWidth` wide.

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

// The same by hand, when you need your own slivers.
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
| `SDGAAmount.span(context, 3000, {style, decimalDigits, semanticsLabel})` | An `InlineSpan` for a `Text.rich` sentence |
| `SDGAAmount.formatWithSymbol(3000, {decimalDigits})` | A `String`, `'\u2066⃁\u00A03,000\u2069'`, for translated messages (renders in `SDGATextStyles` styles) |
| `SDGAAmount.formatRangeWithSymbol(100, 500, {decimalDigits})` | One `String` for a range, `'\u2066⃁\u00A0100–500\u2069'` (filter chips, slider summaries); joining two `formatWithSymbol` strings puts the maximum first in RTL |
| `SDGAAmount.semanticsLabelOf(context, 3000, {decimalDigits})` | What screen readers should hear, `'3,000 Saudi riyals'` / `'3,000 ريال سعودي'`: pass it wherever you show `formatWithSymbol` text (a slider's `semanticFormatterCallback`, `Semantics(label:)`). Not the `semanticsLabel` parameter, which overrides one amount's label |
| `SDGAAmount.format(3000, {decimalDigits})` | The number only: `'3,000'` |
| `SDGARiyal.symbol` / `.codePoint` | `'\u20C1'` / `0x20C1` |
| `SDGARiyal.symbolSpan({style})` | The sign alone, in the bundled font |
| `SDGARiyal.fontStyle`, `.fontFamily`, `.fontPackage`, `.fontFamilyWithPackage` | The bundled `SDGARiyal` font (`packages/sdga_design_system/SDGARiyal`) |

```dart
// A value in a card or list row: pass a token colour.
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
```

Rules (SAMA's Saudi Riyal Symbol Guidelines), all built in:
- **The sign is always on the left of the number, in Arabic and English alike**, with a space: "⃁ 3,000". A negative amount keeps the sign left of the minus: "⃁ -250". Don't swap the order per locale and don't build "3,000 ⃁" for Arabic.
- The sign and the number are one left-to-right run (the widget lays them out LTR; the span and the string wrap them in a left-to-right isolate, U+2066 … U+2069) joined by a no-break space, so RTL text never reorders them and a line never breaks between them. U+20C1 is a currency sign (bidi class ET): without the isolate, an Arabic sentence would move it to the right of the number.
- The sign is as tall as the digits: the bundled font draws it at the IBM Plex Sans Arabic digit height, on the baseline, and it uses the number's size, weight and colour. It comes in Plex's seven weights (100–700, from Fasila Sans, SIL OFL), so a bold amount gets a bold sign; heavier signs are wider. Don't use an `Icon` or a `WidgetSpan` for it, or size it separately.

Gotchas:
- Formatting: Western digits and comma grouping in both languages, like the rest of the package. `decimalDigits: null` (the default) shows two decimals only when there is a fraction (`3,000`, `3,000.50`, `1,234.57`); pass `2` for invoices and statements where every amount should show halalas, `0` to round to whole riyals.
- Style: inherited from `DefaultTextStyle` and merged with `style`, so it takes the look of where it's placed. Outside an SDGA widget, pass an `SDGATextStyles` style with a colour token; there's no default colour.
- Alignment: `textAlign` `start`/`end` (and the inherited default) follow the ambient `Directionality`, so in Arabic the amount sits on the right of its box even though it reads left to right. In a `Row` after an `Expanded` label it sits at the end on its own.
- Semantics: screen readers hear "3,000 Saudi riyals" / "3,000 ريال سعودي" (`SDGALocalizations.amountSemanticLabel(formattedAmount, amount)`: singular "1 Saudi riyal" in English; Arabic plural forms by value: "ريال سعودي واحد", "ريالان سعوديان", "5 ريالات سعودية", "25 ريالًا سعوديًا", "100 ريال سعودي", and "1,250.50 ريال سعودي" for fractions), not the sign. `SDGAAmount.span` reads the same inside the sentence. Override per use with `semanticsLabel`. `formatWithSymbol` is plain text, so screen readers get whatever the platform makes of U+20C1: prefer the widget or the span, or give the text `SDGAAmount.semanticsLabelOf(context, amount)` as its label.
- The sign in any SDGA text: every `SDGATextStyle` has the Riyal font as its `fontFamilyFallback` ([foundations.md §5](foundations.md#5-typography-sdgatextstyles)), so `'${SDGARiyal.symbol} 100'` renders. `SDGAAmount` and `SDGAAmount.span` set the font on the sign themselves, so they render in non-SDGA text too.
- Migrating from an app-made Riyal font (an icon font at a private-use code point such as U+E802, a `||riyal||` placeholder replaced with a glyph or `WidgetSpan`, an `Icon(riyal)` suffix): use `SDGAAmount` for amounts, `SDGAAmount.span`/`formatWithSymbol` inside text (put `{amount}` in the message instead of the placeholder, and drop the per-language order: the sign's side no longer depends on the language), and remove the app's font. The bundled font maps only U+20C1, so replace the old private-use character (or icon) everywhere with `SDGARiyal.symbol` or the helpers above.
- Display only, not an input. For a field that takes an amount, show the sign as an affix: `SDGAInputAffix(child: Text(SDGARiyal.symbol))` (the affix text is an SDGA style, so the fallback renders it). To keep it on the left of the number, that's the `suffix` in Arabic and the `prefix` in English.

## 29. SDGADescriptionList and SDGADescriptionItem

**Use for** labels and their values: request details, a profile, a receipt, a review step ("رقم الطلب — REQ-2025-00123"). Not for tappable rows (use `SDGAListTile`) or for comparing many records in columns (a table).

| Constructor | Params |
|---|---|
| `SDGADescriptionItem()` | **required** `label` (`Widget`, usually `Text`), **required** `value` (any `Widget`: `Text`, `SDGATag`, `SDGALink`, an amount), `icon` (`Widget?`), `layout` (`SDGADescriptionLayout?`) |
| `SDGADescriptionItem.text()` | **required** `label` (`String`), **required** `value` (`String`), `valueTextDirection` (`TextDirection?`, detected when null), `icon`, `layout` |
| `SDGADescriptionList()` | **required** `children` (`List<Widget>`), `dividers = true`, `layout = SDGADescriptionLayout.auto` |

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

- **Mixed directions are handled.** The value's edge comes from the row's `Directionality`, not from the value's text, so an LTR value (IBAN, e-mail, phone, numbers) in an Arabic row sits at the left (the row's end) side by side, and at the right (the row's start) stacked. Don't wrap values in `Align`/`Text(textAlign: TextAlign.end)` yourself: `end` resolves against the *value's* direction and lands on the wrong edge. An `Align` (or `Center`) around a value also fills the whole value slot, so the row can't place the value any more and the `Align` decides in both layouts: `Align(alignment: AlignmentDirectional.centerEnd)` looks right side by side but keeps a **stacked** value at the end instead of the start, and the default `Alignment.center` centres it. Pass the value unwrapped.
- `.text` sets the value `Text`'s `textDirection`: RTL when its first letter is Arabic (or, with no letters, it has Arabic-Indic digits), LTR otherwise, so "+966 5…" keeps its order without `\u2066…\u2069` marks. Override with `valueTextDirection`. The same check is public as `SDGADescriptionItem.detectTextDirection(text)`. With the default constructor, give a `Text` value in another script its own `textDirection`.
- Text values hug their longest line (`TextWidthBasis.longestLine`), so a value that wraps stays against its edge. Side by side, when label and value don't both fit on one line, the label gets at most 40% of the width (or what the value leaves) and both wrap.
- First lines are aligned by baseline, so a tag or link value lines up with the label text.
- Styles: label `textMediumRegular` in `texts.secondaryParagraph`, value `textMediumMedium` in `texts.defaultColor` (applied as a default text style, so `SDGATag`/`SDGALink` keep their own); `icon` is 20 px in `icons.neutral`, before the label, centred on the label's first line (also when a taller value such as a tag moves the label down), and hidden from screen readers.
- Spacing: 16 px between label and value side by side, 4 px stacked. In a list with `dividers` (an `SDGADivider` between rows, none at the ends) each row has 12 px above and below; without dividers rows are 16 px apart.
- An item **on its own** (not in an `SDGADescriptionList`, e.g. rows in a plain `Column` with `SDGADivider`s between them) has the same 12 px above and below by default, so it looks like a row of a list. Pass `padding:` to change it (`EdgeInsets.zero` when you space the rows yourself); inside a list `padding` defaults to none, because the list spaces its rows.
- Semantics: each item is one node read as "label, value". With an interactive value (`SDGALink`, a button) that node *is* the link or button, announced with the label, and activating it activates the value; so use at most one interactive widget per value (two would merge into one node with one action).
- Supports intrinsic sizing, dry layout and dry baselines, so it works inside `SDGAAlertDialog`, `IntrinsicHeight`, `IntrinsicWidth` and a baseline-aligned `Row`.

#### DGA usage
- DGA has no description-list component; the closest is the Structured List (Figma: row divider on by default, cell text Text Medium, divider `table-cell-border`). Use `SDGADescriptionList` for read-only label/value pairs, inside a `SDGACard(effect: stroke)` with a `title` on detail and summary pages ([screen-patterns.md §8](screen-patterns.md#8-detail-page-with-status-and-timeline)).
- Keep labels short nouns ("رقم الطلب", not "رقم الطلب الخاص بك هو"); put the unit in the value, not the label. For money the value is an `SDGAAmount` (§28): `value: SDGAAmount(1250, decimalDigits: 2)` shows "⃁ 1,250.00"; never write "ر.س" or "SAR".
- Leave `layout` on `auto` so rows stack on narrow screens and with large text (WCAG 1.4.4: text resized to 200% without loss of content). Force `vertical` only for long values such as addresses or notes.
- Status values use `SDGATag.status(style: SDGATagStyle.subtle)`; actions on a value (copy, view) use an `SDGALink` or a transparent `SDGAButton` inside the value, not a tappable row.

## 30. SDGAPageBody and SDGAPageHeading

**Use for** the body of a screen and its main heading: the DGA side padding, the content centred at a maximum width, and a short screen's actions at the end of the content. Not for a long or endless list (below).

```dart
SDGAPageBody({required List<Widget> children, List<Widget> actions = const [], double maxWidth = SDGAPageBody.formWidth, CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.stretch, ScrollController? controller, ScrollPhysics? physics, String? restorationId})
SDGAPageHeading({required Widget title, Widget? description, Widget? leading, TextAlign textAlign = TextAlign.start, bool liveRegion = false})
```

`SDGAPageBody` is a `CustomScrollView`: `children` in a column centred at most `maxWidth` wide, 16 at the sides below 600 wide and 32 from 600, 24 above, and 24 below when there are no `actions`. With `actions`, they follow the content in an `SDGABottomActionBar.inline(maxWidth: maxWidth)` in a `SliverFillRemaining(hasScrollBody: false)` (§27): at the bottom of a phone screen, above the keyboard, scrolling with the content when there is no room; right under the content from 600 wide. It adds the status-bar and home-indicator insets when nothing else clears them, like a `ListView`.

| Member | Value | Use for |
|---|---|---|
| `SDGAPageBody.compactWidth` | 480 | a single task: sign in, verification code, result |
| `SDGAPageBody.formWidth` (default) | 720 | forms, a service page, a request's details (the DGA paragraph width) |
| `SDGAPageBody.wideWidth` | 1280 | lists, grids, the home (the DGA container width) |
| `SDGAPageBody.horizontalPadding(context)` | 16 / 32 | the same side padding for content outside an `SDGAPageBody` (a `ListView.builder`) |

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
```

Gotchas:
- The children are built at once, like a `SingleChildScrollView`'s. For a long or endless list, build a `ListView.builder` with `padding: EdgeInsets.symmetric(horizontal: SDGAPageBody.horizontalPadding(context))` and centre the rows at `wideWidth` yourself.
- Don't nest it in another scroll view, and don't give it `actions` on a long screen: the fixed `SDGABottomActionBar` in `SDGAScaffold.bottomNavigationBar` keeps the action in reach. The bar's default `maxWidth` (720) matches `formWidth`; give it the body's `maxWidth` when that differs, so their edges line up.
- Children are stretched to the content width (`crossAxisAlignment`); wrap one in `Align` or `Center` to keep its own width.
- A `Form` goes around the `SDGAPageBody`, so the actions' `validate()` reaches the fields.
- `SDGAPageHeading` takes the full width it is given; in a `Row` give it `Expanded`.

#### DGA usage
- One `SDGAPageHeading` per screen; section headings below it are `textLargeSemiBold` with `Semantics(header: true)`.
- Centre the heading (`textAlign: TextAlign.center`) only on a screen with a single focal point (result, verification); start-align it elsewhere ([design-guidelines.md §4.4](design-guidelines.md#44-alignment)).
- Width by screen: compact for single tasks, form for reading and forms (lines of a comfortable length), wide for lists and grids. See [screen-patterns.md §1](screen-patterns.md#1-rules-every-screen-follows).
