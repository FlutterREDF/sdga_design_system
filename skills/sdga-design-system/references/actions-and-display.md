# Actions and display widgets

Reference for `SDGAButton`, `SDGALink`, `SDGATag`, `SDGABadge`, `SDGAAvatar`, `SDGAAvatarGroup`, `SDGAFeaturedIcon`, `SDGAFeedbackIcon`, `SDGASpinner`, `SDGABanner`, `SDGACard`, `SDGAAccordionList`, `SDGAContentSwitcher`, `SDGAPagination`, `SDGAAction`, `SDGADivider`, `SDGAVerticalDivider`, `SDGAPlaceholder`, `SDGAScaffold`, `SDGAExpandIcon` and `SDGAAnimatedWidget`. All signatures and defaults below come from `lib/src/widgets/**`.

## Contents

1. [Shared setup and enums](#1-shared-setup-and-enums)
2. [SDGAButton](#2-sdgabutton)
3. [SDGALink](#3-sdgalink)
4. [SDGATag](#4-sdgatag)
5. [SDGABadge](#5-sdgabadge)
6. [SDGAAvatar and SDGAAvatarGroup](#6-sdgaavatar-and-sdgaavatargroup)
7. [SDGAFeaturedIcon](#7-sdgafeaturedicon)
8. [SDGAFeedbackIcon](#8-sdgafeedbackicon)
9. [SDGASpinner](#9-sdgaspinner)
10. [SDGABanner](#10-sdgabanner)
11. [SDGACard](#11-sdgacard)
12. [SDGAAccordionList and SDGAAccordion](#12-sdgaaccordionlist-and-sdgaaccordion)
13. [SDGAContentSwitcher](#13-sdgacontentswitcher)
14. [SDGAPagination](#14-sdgapagination)
15. [SDGAAction](#15-sdgaaction)
16. [SDGADivider and SDGAVerticalDivider](#16-sdgadivider-and-sdgaverticaldivider)
17. [SDGAPlaceholder](#17-sdgaplaceholder)
18. [SDGAScaffold](#18-sdgascaffold)
19. [SDGAExpandIcon](#19-sdgaexpandicon)
20. [SDGAAnimatedWidget](#20-sdgaanimatedwidget)

---

## 1. Shared setup and enums

```dart
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart'; // SDGAIcon + SDGAIconsStroke are NOT re-exported
```

- Every widget reads colours with `SDGAColorScheme.of(context)`, so the app theme must be built with `.applySDGATheme()` (see the example `main.dart`: `ThemeData(...).applySDGATheme()`).
- Text style, icon size and icon colour come from `DefaultTextStyle`/`IconTheme` set by the widget. Pass a plain `Text('...')` / `Icon(...)` / `SDGAIcon(...)` and do not set `style`, `size` or `color` yourself.
- Arrow icons from `sdga_icons` (`arrowLeft01`, `arrowRight01`) have `matchTextDirection: true` and mirror in RTL.

| Enum | Values | Used by |
|---|---|---|
| `SDGAWidgetSize` | `small`, `medium`, `large` | buttons, feedback icon, accordion, pagination |
| `SDGAWidgetStyle` | `neutral`, `brand`, `onColor` | link, spinner |
| `SDGAWidgetColor` | `neutral`, `info`, `success`, `warning`, `error` | featured icon, feedback icon |
| `SDGAAlertType` | `neutral`, `success`, `info`, `warning`, `error` (each has `.color` -> `SDGAWidgetColor`) | banner |

On-colour variants (`onColor: true` or `SDGAWidgetStyle.onColor`) are for dark or brand backgrounds. The example app uses `SDGAColorScheme.of(context).backgrounds.saFlag` as that background.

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
| `SDGAButton.close()` | none | `size: SDGACloseButtonSize = large` | optional `icon` (default `SDGAIcon(SDGAIconsStroke.cancel01)`) |

Common params (all constructors): `onPressed`, `onLongPress`, `onHover(bool)`, `onFocusChange(bool)`, `canRequestFocus = true`, `focusNode`, `autofocus = false`, `statesController`, `isSemanticButton` (null is treated as true), `tooltip` (String, wraps in `SDGATooltip`).
`onColor = false` and `removeBackground = false` exist on every constructor except `.menu` (forced to false there).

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
  leadingIcon: const SDGAIcon(SDGAIconsStroke.add01),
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

---

## 3. SDGALink

**Use for** navigation-style text actions, standalone or inline in text.

`SDGALink({style = SDGAWidgetStyle.brand, size = SDGALinkSize.medium, inline = false, visited = false, onPressed, onLongPress, onHover, onFocusChange, focusNode, autofocus = false, statesController, icon, child})`

| Param | Notes |
|---|---|
| `style` | `neutral`, `brand`, `onColor` |
| `size` | `SDGALinkSize.small` (textSmallRegular, icon 16), `SDGALinkSize.medium` (textMediumRegular, icon 20) |
| `inline` | adds an underline |
| `visited` | uses the visited colour when at rest |
| `icon` | rendered **after** `child`, with an 8px gap |

```dart
SDGALink(
  icon: const SDGAIcon(SDGAIconsStroke.link02),
  onPressed: () => launchUrl(uri),
  child: const Text('Learn more'),
)
```

Gotchas: it is disabled when both callbacks are null. Semantics are set to `link: true`. There is no padding; the focus ring is drawn outside the bounds (`strokeAlignOutside`).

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

---

## 5. SDGABadge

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
  const SDGAIcon(SDGAIconsStroke.notification01),
  const PositionedDirectional(top: -4, end: -4, child: SDGABadge(count: 3)),
])
```

Gotchas: there is no positioning helper, so overlay it yourself. Text is always `texts.onColorPrimary`. Negative counts are not validated.

---

## 6. SDGAAvatar and SDGAAvatarGroup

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
- The group's `size` and `square` override those of every child avatar (each is rebuilt at the group's size and shape). `type` is required but unused.
- An empty `avatars` list builds (nothing shown). Bounded width is only needed if you want overflow into "+N".
- `alignment` works in RTL: `AlignmentDirectional.centerStart` is the right edge, while a physical `Alignment.centerRight` stays on the right.

---

## 7. SDGAFeaturedIcon

**Use for** a decorative icon in a coloured container (card headers, empty states).

`SDGAFeaturedIcon({size = SDGAFeaturedIconSizes.large, style = SDGAFeaturedIconStyle.dark, color = SDGAWidgetColor.success, circular = false, required Widget icon})`

| Enum | Values |
|---|---|
| `SDGAFeaturedIconStyle` | `dark` (solid colour background, on-colour icon), `light` (pale 50-shade background, coloured icon), `outline` (no background, coloured border and icon) |
| `SDGAFeaturedIconSizes` (box/icon) | `small` 32/16, `medium` 40/20, `large` 48/24, `extraLarge` 56/28 |

```dart
const SDGAFeaturedIcon(
  icon: SDGAIcon(SDGAIconsStroke.checkmarkCircle02),
  circular: true,
  style: SDGAFeaturedIconStyle.light,
  color: SDGAWidgetColor.success,
)
```

`dark` is the solid saturated background with an on-colour icon; `light` is the pale tint with a coloured icon.

---

## 8. SDGAFeedbackIcon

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

---

## 9. SDGASpinner

**Use for** indeterminate loading.

`SDGASpinner({style = SDGAWidgetStyle.brand, size = SDGASpinnerSizes.small, semanticsLabel, semanticsValue})`

`SDGASpinnerSizes` (diameter/stroke): `tiny` 20/2, `extraSmall` 24/2, `small` 28/2, `medium` 32/3, `large` 36/3, `extraLarge` 40/3, `huge` 44/4.

```dart
const SDGASpinner(size: SDGASpinnerSizes.medium, semanticsLabel: 'Loading')
```

Gotchas: it is indeterminate only, with no `value`. Use `style: onColor` on dark backgrounds. The stroke is drawn inside the box, so it isn't clipped in tight slots. Semantics use the `loadingSpinner` role.

---

## 10. SDGABanner

**Use for** a full-width page-level message with an optional link, button and dismiss. For inline or field-level messages use the alerts module instead.

`SDGABanner({type = SDGAAlertType.success, showIcon = true, title, titleWidget, content, contentWidget, onDismissPressed, onLinkPressed, onButtonPressed, linkChild, buttonChild})`. It asserts `content != null || contentWidget != null`.

| Param | Notes |
|---|---|
| `title` / `titleWidget` | bold title row; the widget wins over the string |
| `content` / `contentWidget` | body (one of them is required) |
| `linkChild` + `onLinkPressed` | neutral inline `SDGALink`, aligned to the end |
| `buttonChild` + `onButtonPressed` | small `primaryNeutral` `SDGAButton` |
| `onDismissPressed` | non-null adds a medium close button at the top end |

```dart
SDGABanner(
  type: SDGAAlertType.warning,
  title: 'Maintenance',
  content: 'Services will be unavailable tonight.',
  linkChild: const Text('Details'),
  onLinkPressed: _openDetails,
  onDismissPressed: () => setState(() => _show = false),
)
```

Gotchas: the link and button only appear when their `*Child` is set. A null callback renders them disabled. Icons: neutral and info show the info glyph, error shows a warning (exclamation) circle, warning shows a triangle. With no actions (or no content) no empty row or gap is reserved.

---

## 11. SDGACard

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
  icon: const SDGAFeaturedIcon(icon: SDGAIcon(SDGAIconsStroke.checkmarkCircle02),
      circular: true, style: SDGAFeaturedIconStyle.light),
  title: const Text('Card title'),
  description: const Text('Some description'),
  secondaryAction: SDGAButton(style: SDGAButtonStyle.secondaryOutline,
      onPressed: () {}, child: const Text('Cancel')),
  primaryAction: SDGAButton(onPressed: () {}, child: const Text('Continue')),
)
```

Gotchas:
- Set `padChildHorizontally: false` when `child` contains a horizontal list, then pad the inner widgets with `SDGANumbers.spacingXL` (this is what the example does).
- `enabled: false` greys the card but does **not** disable `primaryAction`/`secondaryAction`. Null their `onPressed` too.
- Expandable: a null `onExpandedChanged` disables only the chevron button; the card keeps its normal look (`enabled` stays true). The collapsed `expandedChild` is hidden from screen readers and keyboard focus, and the expanded content sits 20px below the content above it.
- A normal card with `onTap` is keyboard-focusable (Tab, then Enter/Space), shows the focus border, and is announced as tappable. Without `onTap` it is not focusable, has no tap semantics and no hover/pressed feedback.

---

## 12. SDGAAccordionList and SDGAAccordion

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

---

## 13. SDGAContentSwitcher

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

---

## 14. SDGAPagination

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

---

## 15. SDGAAction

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

## 16. SDGADivider and SDGAVerticalDivider

`SDGADivider({double? thickness, double? indent, double? endIndent})` and `SDGAVerticalDivider({double? thickness, double? indent, double? endIndent})`. The defaults are thickness 1 and indents 0, and negative values assert. The colour is always `borders.neutralPrimary`. Static helper: `SDGADivider.createBorderSide({required Color color, double? width})`.

```dart
const SDGADivider(indent: 16, endIndent: 16)
```

Gotcha: `SDGAVerticalDivider` needs bounded height, for example inside an `IntrinsicHeight` or a fixed-height `Row`.

---

## 17. SDGAPlaceholder

`SDGAPlaceholder({message = 'CONTENT', fallbackWidth = 280.0, fallbackHeight = 280.0})`. This is a dashed green box for prototyping layouts.

```dart
const SDGAPlaceholder(message: 'MAP')
```

It behaves like Flutter's `Placeholder`: it fills bounded constraints and uses `fallbackWidth`/`fallbackHeight` only where they are unbounded. Colours come from the theme (`borders.success`, `backgrounds.success50`). Do not ship it.

---

## 18. SDGAScaffold

**Use for** every page. It is a thin wrapper over `Scaffold` that sets `backgroundColor` to `backgrounds.white` and `drawerScrimColor` to `SDGAColors.blackAlpha.alpha30`.

Params mirror `Scaffold`: `appBar`, `body`, `floatingActionButton`, `floatingActionButtonLocation`, `floatingActionButtonAnimator`, `persistentFooterButtons`, `persistentFooterAlignment = AlignmentDirectional.centerEnd`, `drawer`, `onDrawerChanged`, `endDrawer`, `onEndDrawerChanged`, `bottomNavigationBar`, `bottomSheet`, `backgroundColor`, `resizeToAvoidBottomInset`, `primary = true`, `drawerDragStartBehavior = DragStartBehavior.start`, `extendBody = false`, `extendBodyBehindAppBar = false`, `drawerEdgeDragWidth`, `drawerEnableOpenDragGesture = true`, `endDrawerEnableOpenDragGesture = true`, `restorationId`.

```dart
SDGAScaffold(
  appBar: SDGAAppBar(title: const Text('Home')),
  body: const SafeArea(child: HomeBody()),
  floatingActionButton: SDGAButton.fab(
      icon: const SDGAIcon(SDGAIconsStroke.add01), onPressed: _create),
)
```

Gotchas: `drawerScrimColor` cannot be overridden. `Scaffold.of(context)` and `ScaffoldMessenger` work as usual, because the widget builds a real `Scaffold`. A `GlobalKey<ScaffoldState>` passed as `key` is forwarded to that inner `Scaffold`, so `key.currentState?.openDrawer()` works. Not every `Scaffold` param is forwarded, for example `drawerBarrierDismissible` and `bottomSheetScrimBuilder`.

---

## 19. SDGAExpandIcon

`SDGAExpandIcon({bool isExpanded = false, double iconSize = 16.0})`. It shows an `arrowDown01` chevron that rotates 180 degrees in 200ms when `isExpanded` changes. `iconSize` must be greater than 0. The colour comes from `IconTheme`. It is display-only, so wrap it in a button or `SDGAAction` to make it tappable.

```dart
SDGAExpandIcon(isExpanded: _open)
```

---

## 20. SDGAAnimatedWidget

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
