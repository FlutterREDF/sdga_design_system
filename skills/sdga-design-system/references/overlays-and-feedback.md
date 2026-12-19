# Overlays and feedback: dialogs, modals, inline alerts, toasts

Covers `showSDGADialog`, `SDGADialog`, `SDGAAlertDialog`, `SDGASimpleDialog` and `SDGASimpleDialogOption`, `SDGAContentDialog`, `showSDGAModal`, `SDGADraggableScrollable`, `SDGAModal`, `SDGAInlineAlert`, `SDGANotificationToast` with `showSDGANotificationToast`, `showSDGABanner`, `SDGAAlertType`, and the ready-made rating sheet (`showSDGARatingSheet`, `SDGARatingSheet`, `SDGAServiceRating`).
Everything is exported from `package:sdga_design_system/sdga_design_system.dart`. Icons (`SDGAIconsStroke`, `SDGAIconsSolid`, used with Flutter's `Icon`) come from the separate `package:sdga_icons/sdga_icons.dart`.

## Contents
1. [Choosing a component](#1-choosing-a-component)
2. [showSDGADialog](#2-showsdgadialog)
3. [SDGADialog](#3-sdgadialog-base-container)
4. [SDGAAlertDialog](#4-sdgaalertdialog)
5. [SDGAContentDialog](#5-sdgacontentdialog)
6. [SDGASimpleDialog and SDGASimpleDialogOption](#6-sdgasimpledialog-and-sdgasimpledialogoption)
7. [showSDGAModal](#7-showsdgamodal)
8. [SDGADraggableScrollable](#8-sdgadraggablescrollable)
9. [SDGAModal](#9-sdgamodal)
10. [SDGAInlineAlert](#10-sdgainlinealert)
11. [SDGANotificationToast and showSDGANotificationToast](#11-sdganotificationtoast-and-showsdganotificationtoast) (and `showSDGABanner`)
12. [SDGAAlertType](#12-sdgaalerttype)
13. [Cross-cutting gotchas](#13-cross-cutting-gotchas)
14. [showSDGARatingSheet and SDGARatingSheet](#14-showsdgaratingsheet-and-sdgaratingsheet) ("rate this service")

---

## 1. Choosing a component

| Need | Use |
|---|---|
| Blocking decision or acknowledgement (confirm, delete, error that stops the flow), with an optional featured icon | `showSDGADialog` + `SDGAAlertDialog` |
| Blocking dialog with a free-form body and a custom actions layout (for example a `Row` of buttons), max width 560 | `showSDGADialog` + `SDGAContentDialog` |
| Pick one option from a short list | `showSDGADialog` + `SDGASimpleDialog` with `SDGASimpleDialogOption` children |
| Fully custom dialog content | `showSDGADialog` + `SDGADialog` |
| Bottom sheet with a title, header actions, body and stacked or side-by-side buttons; can be dragged and snapped | `showSDGAModal` + `SDGAModal` |
| Satisfaction rating after a completed transaction (stars + optional comment) | `showSDGARatingSheet` (see §14) |
| Non-blocking status message that stays in the layout (form errors, page-level info) | `SDGAInlineAlert` |
| Transient notification card (success after save, and so on) | `showSDGANotificationToast(context:, toast: SDGANotificationToast(...))`, which queues, places and times it (see §11) |
| Transient full-width notice over the top of the screen (DGA "Notification" banner) | `showSDGABanner(context:, banner: SDGABanner(...))` (see §11, "Banners over the screen") |
| High-priority, persistent message pinned to the top of the page (service outage, account action required) | `SDGABanner`, see [actions-and-display.md §14](actions-and-display.md#14-sdgabanner) |

Dialogs and modals are routes, so they return a `Future<T?>`. Inline alerts are plain widgets: no route, no result, no timer. Toasts go through `showSDGANotificationToast`, which returns a controller whose `closed` future says why the toast closed.

DGA decision rules:
- **Temporary message** (disappears on its own) → `SDGANotificationToast`. **Persistent message** (stays until the condition changes or the user dismisses it) → `SDGAInlineAlert`. **Persistent and high priority, at the top of the page** → `SDGABanner` (DGA checklist #18).
- **Dialogs and modals** are for confirmation, short feedback, and important alerts only. Don't put detailed or long data entry in a dialog or bottom sheet; push a full form screen instead (DGA checklist #19).
- **Irreversible actions** (delete, cancel an application, revoke) need a confirmation dialog before they run; see §4 DGA usage.
- **Match the type to the meaning**: `SDGAAlertType.success` only for a completed action, `error` for a failure the user must fix, `warning` for a problem that needs action, `info` for supplementary updates, `neutral` for general acknowledgements (DGA checklist #18).
- **Be consistent**: the same kind of event gets the same component, type, position, and timing on every screen (DGA checklist #56). Show every toast with `showSDGANotificationToast` (same default position and timing everywhere) rather than an `OverlayEntry` or `SnackBar` per screen.
- **Confirm submissions**: after the user sends feedback, a request, or a form, show a success confirmation (toast, or an inline alert on the result screen) that says it was received (DGA checklist #40).

---

## 2. showSDGADialog

```dart
Future<T?> showSDGADialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool useRootNavigator = true,
  bool barrierDismissible = true,
  bool useSafeArea = true,
  String? barrierLabel,
  RouteSettings? routeSettings,
  Offset? anchorPoint,
  bool? requestFocus,   // null = route default: the dialog takes focus
})
```
- A thin wrapper over Flutter's `showDialog` that fixes `barrierColor` to `SDGAColors.blackAlpha.alpha30`. The barrier colour can't be overridden.
- It resolves to the value passed to `Navigator.pop(context, value)`. It resolves to `null` when the user taps the barrier, presses back, or taps the built-in close button.
- `useRootNavigator` defaults to `true`, but `showSDGAModal` defaults to `false`. Pop with the `context` that the **builder** receives, not an outer context.
- `requestFocus: false` leaves keyboard focus on the page behind, for a non-blocking status dialog (mirrors `showDialog`).

```dart
showSDGADialog<void>(
  context: context,
  requestFocus: false, // keep focus on the page behind the dialog
  barrierDismissible: false,
  builder: (_) => const SDGAAlertDialog(title: Text('Uploading…'), showCloseButton: false),
);
```

```dart
final bool? confirmed = await showSDGADialog<bool>(
  context: context,
  barrierDismissible: false,
  builder: (dialogContext) => SDGAAlertDialog(
    icon: const SDGAFeaturedIcon(
      icon: Icon(SDGAIconsStroke.helpCircle),
      color: SDGAWidgetColor.error,
      size: SDGAFeaturedIconSizes.small,
    ),
    title: const Text('Delete file?'),
    content: const Text('This action cannot be undone.'),
    actions: [
      SDGAButton.destructive(
        size: SDGAWidgetSize.medium,
        onPressed: () => Navigator.pop(dialogContext, true),
        child: const Text('Delete'),
      ),
      SDGAButton(
        style: SDGAButtonStyle.secondaryOutline,
        size: SDGAWidgetSize.medium,
        onPressed: () => Navigator.pop(dialogContext, false),
        child: const Text('Cancel'),
      ),
    ],
  ),
);
if (confirmed == true) { /* delete */ }
```
Every dialog's `title` is a `Widget?`, so always wrap it: `Text('...')`.


---

## 3. SDGADialog (base container)

```dart
const SDGADialog({
  Key? key,
  Duration insetAnimationDuration = const Duration(milliseconds: 100),
  Curve insetAnimationCurve = Curves.decelerate,
  EdgeInsets? insetPadding,   // default EdgeInsets.symmetric(horizontal: 40, vertical: 24)
  EdgeInsets? padding,        // default EdgeInsets.symmetric(vertical: SDGANumbers.spacingXL) (16)
  AlignmentGeometry? alignment, // default Alignment.center
  Widget? child,
  SemanticsRole semanticsRole = SemanticsRole.dialog, // import 'dart:ui' show SemanticsRole;
  BoxConstraints? constraints, // null = BoxConstraints(minWidth: 280)
})
```
- Draws a card with `colors.backgrounds.card` (theme-aware), radius 16, `SDGAShadows.shadow3XL`, and `minWidth: 280`. There is **no max width** by default; pass `constraints` to set one (it replaces the 280 minimum).
- Handles the keyboard: the outer padding is `MediaQuery.viewInsets + insetPadding`, animated, and view insets are removed for descendants.
- It is wrapped in a transparent `Material`, so `InkWell` and `TextField` work inside it.
- Use it only when none of the specialised dialogs fit. It has no title, actions, close button or semantics label. It reports `semanticsRole` to assistive technologies; `SDGAAlertDialog` passes `SemanticsRole.alertDialog`, the others keep `dialog`.

---

## 4. SDGAAlertDialog

```dart
const SDGAAlertDialog({
  Key? key,
  Widget? icon,                 // typically SDGAFeaturedIcon; IconTheme size 24, colors.icons.defaultColor
  Widget? title,                // textLargeSemiBold, colors.texts.display
  Widget? content,              // textSmallRegular, colors.texts.primaryParagraph
  List<Widget>? actions,        // laid out in a Column, stretched, spacing 8
  String? semanticLabel,
  EdgeInsets? insetPadding,
  AlignmentGeometry? alignment,
  bool scrollable = false,      // wrap icon+title+content in SingleChildScrollView
  bool centerTitle = false,     // centres icon and title
  bool showCloseButton = true,  // close X at top-end; pops with null
  BoxConstraints? constraints,  // passed to SDGADialog; null = minWidth 280
})
```
- `constraints: const BoxConstraints(maxWidth: 400)` caps the width on tablets and web; without it there is only the 280 minimum.
- Inner padding is 24 (`spacing3XL`) on every side. Actions are **always stacked vertically** at full width, so put the primary action first.
- `IntrinsicWidth` is used, so `content` must report intrinsic sizes. `ListView`, `GridView` and `CustomScrollView` need a fixed-size `SizedBox` around them. For long text, set `scrollable: true` or use a `SingleChildScrollView`.
- `showCloseButton` defaults to **true**. The docs suggest showing it only when `icon != null`, so pass `showCloseButton: false` for text-only alerts if you want no X. The X pops with `null`, so treat `null` as "cancel".
- When `scrollable: true` and both `title` and `content` are null, the icon is not rendered.
- Its semantics role is `alertDialog`. On Android, Linux and Windows (decided by `defaultTargetPlatform`), the semantics label falls back to `MaterialLocalizations.alertDialogLabel`. You need a `MaterialApp` with localizations; the widget asserts this.

#### DGA usage
- Use it for a confirmation, a short piece of feedback, or a critical alert that must interrupt the flow (DGA checklist #19). For a non-blocking message use `SDGAInlineAlert` or `SDGANotificationToast` instead.
- Give it a short `title` that summarises the decision ("Delete this file?") and a `content` that says what happens next and whether it can be undone. Write the text in Arabic first.
- Set `icon` to an `SDGAFeaturedIcon` whose `color` matches the meaning (`SDGAWidgetColor.error` for destructive or failed, `warning`, `success`, and so on), so the type is not conveyed by text alone. See [design-guidelines.md §2.3](design-guidelines.md#23-dont-rely-on-colour-alone).
- **Destructive confirmations**: the confirming action is `SDGAButton.destructive` (default `SDGADestructiveButtonStyle.primary`), labelled with the verb ("Delete", not "OK"), followed by a `SDGAButtonStyle.secondaryOutline` cancel button. Pass `barrierDismissible: false` so a stray tap doesn't decide, and treat `null` as cancel.
- Keep the button order the same in every dialog of the app (primary first, since actions stack) (DGA checklist #56).
- Keep the close X (`showCloseButton: true`) when the dialog can be cancelled; it already has a localised tooltip and semantics label. Esc also closes it, but only while `barrierDismissible` is true; system back closes it either way unless you add a `PopScope`.
- Focus handling comes from the route: focus moves into the dialog, is trapped there while it is open, and returns to the opener on pop. Don't pass `requestFocus: false` for a dialog that asks for a decision.
- Make it work on phones and desktops: cap the width with `constraints` on wide screens and set `scrollable: true` when the content can grow at large text scales.

---

## 5. SDGAContentDialog

```dart
const SDGAContentDialog({
  Key? key,
  Widget? title,
  Widget? child,                // body, auto-wrapped in Flexible + SingleChildScrollView
  Widget? actions,              // a single widget (e.g. Row/Column), NOT a list
  String? semanticLabel,
  EdgeInsets? insetPadding,
  AlignmentGeometry? alignment,
  bool centerTitle = false,
  bool showCloseButton = false, // note: default differs from SDGAAlertDialog
  bool constrainWidth = true,   // max width 560 when true
  BoxConstraints? constraints,  // null = 280..560 (or no max if !constrainWidth); set = replaces that range
})
```
```dart
final bool? ok = await showSDGADialog<bool>(
  context: context,
  builder: (ctx) => SDGAContentDialog(
    title: const Text('Terms'),
    child: const Text('Long terms text...'),
    actions: Row(
      mainAxisAlignment: MainAxisAlignment.end,
      spacing: 8,
      children: [
        SDGAButton(
          style: SDGAButtonStyle.secondaryOutline,
          size: SDGAWidgetSize.medium,
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Decline'),
        ),
        SDGAButton(
          style: SDGAButtonStyle.primaryNeutral,
          size: SDGAWidgetSize.medium,
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Accept'),
        ),
      ],
    ),
  ),
);
```
Gotchas:
- `actions` is a single `Widget?`, not a `List`. Lay it out yourself.
- There is no vertical gap between the body and `actions`. Add one yourself, for example by wrapping actions in `Padding(padding: EdgeInsets.only(top: 16))`.
- With `showCloseButton: true`, the title reserves room for the close button at the end (both sides when `centerTitle`), so long titles wrap instead of running under it.
- When `constraints` is set, `constrainWidth` is ignored.
- Horizontal padding (16) shrinks to as little as 1/3 of that size as text scale rises from 1.0 to 2.0.

#### DGA usage
- Use it for focused content that still fits the DGA modal purpose: terms to accept, a short summary to confirm, one or two fields. If the body grows into a multi-field form, use a full screen instead (DGA checklist #19).
- Always give it a `title`; it is what the dialog is announced by. Pass `semanticLabel` when the title is not plain text.
- Set `showCloseButton: true` unless the user must choose one of the actions (the default here is `false`, unlike `SDGAAlertDialog`).
- For a destructive pair in the `actions` row, use `SDGAButton.destructive` for the confirming action and keep the same order as your other dialogs (DGA checklist #56).

---

## 6. SDGASimpleDialog and SDGASimpleDialogOption

```dart
const SDGASimpleDialog({
  Key? key,
  Widget? title,
  List<Widget>? children,       // in SingleChildScrollView + ListBody
  String? semanticLabel,
  EdgeInsets? insetPadding,
  AlignmentGeometry? alignment,
  BoxConstraints? constraints,  // passed to SDGADialog; null = minWidth 280
})

const SDGASimpleDialogOption({
  Key? key,
  VoidCallback? onPressed,
  EdgeInsets? padding,          // default EdgeInsets.symmetric(vertical: 8, horizontal: 24)
  Widget? child,
})
```
```dart
final String? lang = await showSDGADialog<String>(
  context: context,
  builder: (ctx) => SDGASimpleDialog(
    title: const Text('Language'),
    children: [
      SDGASimpleDialogOption(
        onPressed: () => Navigator.pop(ctx, 'ar'),
        child: const Text('العربية'),
      ),
      SDGASimpleDialogOption(
        onPressed: () => Navigator.pop(ctx, 'en'),
        child: const Text('English'),
      ),
    ],
  ),
);
```
- It has no actions and no close button. Dismissing it returns `null`.
- Prefer `SDGASimpleDialogOption`, which has SDGA hover, pressed and focus styling, over Material's `SimpleDialogOption`, even though the class doc example uses the latter.
- A disabled option (`onPressed: null`) renders with the disabled text colour and has no tap action.

#### DGA usage
- Use it only for a short, quick choice (a handful of options). Long or searchable lists belong on their own screen or in `showSDGAModal` with a list (DGA checklist #19).
- Give it a `title` that names the choice ("Language"), and keep option labels short and parallel.
- There is no close button, so keep `barrierDismissible: true` (the default) so the user can back out with a barrier tap, Esc, or back.

---

## 7. showSDGAModal

```dart
Future<T?> showSDGAModal<T>({
  required BuildContext context,
  required ScrollableWidgetBuilder builder, // (BuildContext, ScrollController) => Widget
  bool useRootNavigator = false,
  bool isDismissible = true,           // barrier tap only
  bool shouldCloseOnMinExtent = true,  // drag-to-close
  bool snap = true,
  double? minExtent,
})
```
- It wraps `showModalBottomSheet(isScrollControlled: true, useSafeArea: true, enableDrag: false, backgroundColor: transparent, barrierColor: SDGAColors.blackAlpha.alpha30)` and puts your builder inside `SDGADraggableScrollable`. The sheet background, top radius and shadow come from `SDGADraggableScrollable`.
- **You must attach the provided `ScrollController`** to a scrollable that wraps the whole `SDGAModal`. Otherwise drag and drag-to-close don't work on mobile. The exception is `SDGAModal(pinActions: true)` (§9): return it directly, without a scroll view, and it uses the sheet's controller itself.
- The future resolves to the value passed to `Navigator.pop(context, value)`. Drag-to-close, a barrier tap, back, and the header close button all resolve to `null`.

```dart
final String? choice = await showSDGAModal<String>(
  context: context,
  builder: (ctx, scrollController) => SingleChildScrollView(
    controller: scrollController,
    physics: const ClampingScrollPhysics(),
    child: SDGAModal(
      title: const Text('Share'),
      actions: [
        SDGAButton(
          style: SDGAButtonStyle.primaryNeutral,
          size: SDGAWidgetSize.medium,
          onPressed: () => Navigator.pop(ctx, 'copy'),
          child: const Text('Copy link'),
        ),
        SDGAButton(
          style: SDGAButtonStyle.secondaryOutline,
          size: SDGAWidgetSize.medium,
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
      ],
      child: const Text('Choose how to share this document.'),
    ),
  ),
);
```
Gotchas:
- `isDismissible: false` only blocks barrier taps. To make a modal truly non-dismissible, also pass `shouldCloseOnMinExtent: false`; that is honoured for touch drags and for the desktop/web grab-handle drag (it snaps back to the minimum).
- **Keyboard**: the sheet lifts itself above the on-screen keyboard (`SDGADraggableScrollable` pads by `viewInsets.bottom` and removes that inset for its content). Don't add your own `viewInsets` padding, or it is applied twice.
- **Safe area**: `useSafeArea: true` keeps the sheet clear of the status bar and cutouts, so a tall modal stops 56 px below the status bar.
- It doesn't expose `routeSettings` or `padding`. For those, call `showModalBottomSheet` with the same flags and `SDGADraggableScrollable` directly.
- With the defaults, dragging down to `minExtent` **closes** the sheet. The "min" snap point is a resting state only when `shouldCloseOnMinExtent: false`.

---

## 8. SDGADraggableScrollable

```dart
const SDGADraggableScrollable({
  Key? key,
  bool shouldCloseOnMinExtent = true,
  required ScrollableWidgetBuilder builder,
  bool snap = true,
  double? minExtent,             // 0.0..1.0 (asserted), fraction of available height
  EdgeInsetsGeometry? padding,   // default EdgeInsets.only(top: kToolbarHeight + MediaQuery.paddingOf(context).top)
})
```
- The sheet's height comes from its content. Max extent = content height divided by available height, clamped to 0.1..1.0. The top padding caps how tall the sheet can get. Horizontal padding insets the painted card. Bottom padding only reduces the measured max height; it doesn't add space.
- The minimum extent is `maxExtent - 0.1` (at least 0.1) when `minExtent` is null. Otherwise it is `minExtent.clamp(0.1, maxExtent)`.
- Background is `colors.backgrounds.menu` (theme-aware), with a top radius of 16 and `shadow3XL`.
- It dispatches `DraggableScrollableNotification`, which Flutter's `BottomSheet` uses for drag-to-close. Use it only inside a bottom-sheet route or another parent with bounded height.
- The default top gap is 56 px plus the status-bar height (`MediaQuery.paddingOf(context).top`).
- It lifts itself above the on-screen keyboard (`viewInsets.bottom`) and removes that inset for its content.
- The content is measured before the sheet sizes itself, so the sheet resizes when content grows or shrinks (for example an expanding section) and after rotation. Mobile drags follow the finger 1:1.
- Works under tight constraints (for example `SizedBox.expand`) without asserting.
- The resize/snap animation is driven by the `SDGAModal` grab handle. Without an `SDGAModal` inside, there is no handle and no animated re-snap.

---

## 9. SDGAModal

```dart
const SDGAModal({
  Key? key,
  required Widget child,               // body, textSmallRegular
  required Widget title,               // single line; textSmallMedium
  List<Widget>? actions,
  Widget? headerLeadingAction,         // e.g. SDGAButton(style: subtle, size: small)
  Widget? headerTrailingAction,        // replaces the close button when set
  Axis actionsDirection = Axis.vertical,
  bool showCloseButton = true,         // only if headerTrailingAction == null
  bool padChildHorizontally = true,    // false for edge-to-edge horizontal scrollers
  bool pinActions = false,             // keep actions below scrolling content
  ScrollController? scrollController,  // only with pinActions; default: the enclosing sheet's
})
```
- Layout from top to bottom: grab handle (36x4), a header row with leading action, centred title and trailing action or close button, the body, then the actions.
- `actionsDirection: Axis.vertical` (default) gives a stretched `Column` with 8 px gaps. `Axis.horizontal` gives a `Row` where each action is `Expanded`.
- **`pinActions`**: by default the whole modal sits in your scroll view, so with long content the actions scroll out of sight. With `pinActions: true` the modal scrolls its header and `child` itself, and the actions stay at the bottom below a divider, above the keyboard and the safe area. Don't wrap it in a scroll view then; the content uses the enclosing `SDGADraggableScrollable`'s controller (or `scrollController`), so dragging the content still drags the sheet. It needs a bounded height, which the sheet gives it. Use it for long content with a required decision, such as terms with an "Accept" button.

```dart
showSDGAModal<void>(
  context: context,
  builder: (context, scrollController) => SDGAModal(   // no SingleChildScrollView
    pinActions: true,
    title: const Text('الشروط والأحكام'),
    actions: [
      SDGAButton(onPressed: () => Navigator.pop(context), child: const Text('موافق')),
    ],
    child: Text(termsText),
  ),
);
```
- The close button calls `Navigator.pop(context)`, which resolves to `null`. If you render `SDGAModal` inline instead of in a route, the close button pops the **page**, so pass `showCloseButton: false`.
- The bottom safe area (home indicator) is applied to the last block: the actions (`max(MediaQuery.paddingOf(context).bottom, 16)`) or, without `actions`, the body (`max(paddingOf.bottom, 8)`).
- `SDGAModal` paints no background (transparent `Material`). It relies on `SDGADraggableScrollable` for the card.
- The header follows `Directionality`: `headerLeadingAction` sits at the start and the close button (trailing) at the end, so in RTL the close button is on the left.
- On desktop and web, the grab handle can be dragged with the mouse (with `shouldCloseOnMinExtent: true` a fast fling or a release below 80% of the minimum closes the sheet; otherwise it snaps, and a release below the minimum settles at the minimum). On iOS and Android, drag works only through the scroll controller (§7). Replacing the `SDGAModal` with other content after a drag is safe.

#### DGA usage
- Use a bottom sheet for the same jobs as a dialog (confirm, short feedback, a quick choice or a short action list), typically on phones. Don't build long data-entry forms in it; push a form screen (DGA checklist #19).
- Keep `title` to one concise line that summarises the sheet; put details in `child`.
- Keep a way out: leave `showCloseButton: true` (or a `headerTrailingAction` that closes) and `isDismissible: true` unless the user must decide. The built-in close button has no tooltip or semantics label, so screen readers hear an unlabelled button; if that matters, pass your own `headerTrailingAction` with `SDGAButton.close(tooltip: ...)`.
- For a destructive action in `actions`, use `SDGAButton.destructive` and pair it with a cancel button.
- On wide screens (tablet, desktop, web) prefer a centred `showSDGADialog` over a bottom sheet so the layout suits the device (DGA modal page, "consider all device sizes").

---

## 10. SDGAInlineAlert

```dart
const SDGAInlineAlert({
  Key? key,
  SDGAAlertType type = SDGAAlertType.neutral,
  bool coloredBackground = false,     // tinted bg + tinted border by type
  required Widget title,              // textMediumSemiBold
  Widget? icon,                       // a plain Icon, drawn inside a small circular light SDGAFeaturedIcon; null => type.defaultIcon (since 2.0.0)
  Widget? helperText,                 // textSmallRegular, secondaryParagraph
  VoidCallback? onDismissPressed,     // null hides the close X (small)
  List<Widget>? actions,              // a Wrap under the title, sized to the buttons
})
```

**Icons per type** (`SDGAAlertType.defaultIcon`, since 2.0.0): leave `icon` out and the alert or toast shows the DGA glyph for its `type`: success `checkmarkCircle02` (tick), error `alertCircle` ("!" in a circle), warning `alert02` ("!" in a triangle), info and neutral `informationCircle`. Pass `icon` only for a different glyph (a lock, a clock). Never pass an `SDGAFeedbackIcon` or `SDGAFeaturedIcon`: the alert draws the circle itself and asserts. Code from 1.x with `icon: SDGAFeedbackIcon(type: ...)` should drop the `icon:` line.
```dart
if (_showError)
  SDGAInlineAlert(
    type: SDGAAlertType.error,
    coloredBackground: true,
    // No icon: error shows its default alertCircle ("!" in a circle).
    title: const Text('Payment failed'),
    helperText: const Text('Check your card details and try again.'),
    onDismissPressed: () => setState(() => _showError = false),
    actions: [
      SDGAButton(
        style: SDGAButtonStyle.subtle,
        size: SDGAWidgetSize.small,
        onPressed: _retry,
        child: const Text('Retry'),
      ),
    ],
  ),
```
- Dismissal is your job. `onDismissPressed` only fires the callback, so remove the widget from the tree yourself.
- It has an 8 px start border coloured by `type`, a radius of 8 and no shadow: it sits flat in the page flow (only the floating `SDGANotificationToast` has a shadow). It is wrapped in `Semantics(liveRegion: true)`, so screen readers announce it when it appears.
- `icon` is optional (since 2.0.0): left out, it is `type.defaultIcon`. Pass a plain `Icon(SDGAIconsStroke.x)` only for a different glyph: the alert draws the featured circle itself, so an `SDGAFeaturedIcon` or `SDGAFeedbackIcon` would draw a circle inside the circle (it asserts in debug mode). Code migrated from 1.x often passes one; drop that `icon:` line.
- Actions sit in a `Wrap` under the title, 8 px apart, sized to the buttons: they grow with the text size (to 200 %, DGA/WCAG 1.4.4) and move onto another row when they don't fit side by side. Use small subtle buttons (the DGA size). Pass a bounded width: the widget uses `Expanded` internally, so it can't go in an unbounded-width `Row`.

#### DGA usage
- Use it for persistent messages that stay until the condition changes: form-level errors, the status of an ongoing task, a warning about the current page (DGA checklist #18). For a passing confirmation use `SDGANotificationToast`; for a high-priority page-wide notice use `SDGABanner`.
- Place it at the top of the main content area, or directly above the section it is about, not floating over content.
- Pick `type` by meaning: `info` for supplementary info or system updates, `success` for a completed action, `warning` for a problem that needs action, `error` for a failure that must be corrected, `neutral` for general acknowledgements. The icon follows the `type` (`type.defaultIcon`); pass `icon` only when a different glyph says more (a lock, a clock).
- `coloredBackground` false or true are both DGA styles ("without" and "with background colour"); pick one per app and use it consistently (DGA checklist #56).
- Write a short `title` that states what happened and a `helperText` that says what to do next. Clear, concise wording, Arabic first.
- Actions are for actionable alerts only: one or two `SDGAButtonStyle.subtle` or `SDGAButtonStyle.transparent` buttons at `SDGAWidgetSize.small` (DGA calls these ghost or tertiary).
- Make actionable alerts closeable: pass `onDismissPressed` and remove the alert in it (DGA checklist #18). Leave it out only for alerts that must stay until the problem is fixed.
- It is a `liveRegion`, so it is announced when it appears. The close X is announced as "Close" / "إغلاق".

---

## 11. SDGANotificationToast and showSDGANotificationToast

```dart
const SDGANotificationToast({
  Key? key,
  SDGAAlertType type = SDGAAlertType.neutral,
  required Widget title,
  Widget? icon,                       // null => type.defaultIcon (since 2.0.0)
  Widget? helperText,
  VoidCallback? onDismissPressed,     // standalone: null hides the close X (medium)
  List<Widget>? actions,
  bool? compact,                      // null: compact below SDGANotificationToast.compactBreakpoint (600)
})
```
- It follows DGA's notification toast: a 40px featured icon, on `backgrounds.notificationWhite` with `shadow3XL`, and no `coloredBackground` option. It has two layouts:
  - **Desktop** (screens 600px wide or more): icon, text and close button in one row, `actions` in a row below the text (wrapping onto more rows), and an 8px coloured line along the start edge. DGA uses small `SDGAButtonStyle.subtle` buttons here.
  - **Compact / mobile** (narrower screens): icon and close button in a row above the text, `actions` stacked at full width, and the coloured line along the top. DGA uses medium `SDGAButtonStyle.secondary` buttons here.
  - `compact: true`/`false` forces one layout. When you pass actions, pick their style from the same test: `final compact = MediaQuery.sizeOf(context).width < SDGANotificationToast.compactBreakpoint;`.

### Showing it

```dart
SDGANotificationToastController showSDGANotificationToast({
  required BuildContext context,
  required SDGANotificationToast toast,
  Duration? duration,                 // null: 5 s, or 10 s when the toast has actions
  bool persistent = false,            // true: no timer, stays until closed
  SDGAToastPosition? position,        // null: bottomCenter compact, bottomEnd otherwise
  EdgeInsetsGeometry? margin,         // null: 16 compact, 24 otherwise (from the safe area)
  DismissDirection? dismissDirection, // null: towards the nearest edge
})
```
```dart
late final SDGANotificationToastController controller;
controller = showSDGANotificationToast(
  context: context,
  toast: SDGANotificationToast(
    type: SDGAAlertType.success, // shows checkmarkCircle02 by default
    title: const Text('File deleted'),
    actions: [
      SDGAButton(
        style: SDGAButtonStyle.subtle,
        size: SDGAWidgetSize.small,
        onPressed: () {
          restoreFile();
          controller.close(); // actions don't close the toast by themselves
        },
        child: const Text('Undo'),
      ),
    ],
  ),
);
final SDGAToastClosedReason reason = await controller.closed;
```
- **Controller**: `close()` closes it (or drops it from the queue if it isn't showing yet); `closed` completes with an `SDGAToastClosedReason` (`dismiss`, `swipe`, `timeout`, `hide`) after the exit animation; `isShowing` is false while queued and after closing.
- **One at a time**: toasts are queued like `ScaffoldMessenger.showSnackBar`; newer ones wait until the current one closes. No need to hide the previous toast yourself.
- **Placement**: the root `Overlay`, so it survives route changes and sits above dialogs; taps outside it go through. `SDGAToastPosition` is `topStart`, `topCenter`, `topEnd`, `bottomStart`, `bottomCenter`, `bottomEnd` (start/end follow `Directionality`). In the compact layout the toast spans the width, so only top/bottom matters; otherwise it's at most 484 px wide. It stays above the keyboard; raise the bottom `margin` to clear a bottom navigation bar.
- **Timing**: the countdown pauses while the pointer hovers or keyboard focus is inside, and restarts from the full `duration` when it leaves. It never auto-closes while a screen reader is on (`MediaQueryData.accessibleNavigation`).
- **Dismissing**: the helper always shows the close button (whatever `onDismissPressed` is); pressing it calls your `onDismissPressed`, if any, then closes. It can also be swiped away and closed with the screen reader's dismiss action.
- **Context**: any context below the app's `Navigator` (a page or button under `MaterialApp`), or the `Navigator`'s own context (`navigatorKey.currentContext`); the toast takes that context's themes. A context above the `Navigator` (a widget in `MaterialApp.builder`, or the one that builds `MaterialApp`) has no `Overlay`, and the call throws a `FlutterError` that says so. For an app-wide host, see the recipe below.
- With `disableAnimations` it appears and disappears without sliding.
- Render `SDGANotificationToast` directly only for an inline preview; then dismissal is yours, and `onDismissPressed: null` hides the X.

#### DGA usage
- Use it for temporary, non-blocking messages that disappear on their own, such as "Saved" or "Request submitted" (DGA checklist #18). Anything the user must still see later belongs in an `SDGAInlineAlert`.
- Keep the default position and timing on every screen (DGA checklist #56). Pass `position` only if the whole app uses another one.
- The defaults (5 s, 10 s with actions, paused on hover and focus) follow DGA. Don't shorten them, and don't auto-dismiss critical errors: show those as an inline alert, or pass `persistent: true`.
- Pick `type` by meaning, as for `SDGAInlineAlert`. A success toast after a submission doubles as the confirmation the DGA asks for (DGA checklist #40).
- Don't fire toasts in quick succession; the queue shows them one by one, so a burst keeps the user waiting.
- Keep `title` to one short sentence; put any extra line in `helperText`. If you add actions, keep them to one or two buttons styled for the layout (small subtle on desktop, medium secondary on phones, see above), and close the toast from the action's callback when it's done.
- It is a `liveRegion`, so screen readers announce it once without moving focus. Its close X is announced "Close" (localized), and the toast's dismiss action is exposed to screen readers.

#### App-wide host: toasts from an event bus

A host in `MaterialApp.builder` that listens to the app's messages (an event bus, a stream, a cubit) sits **above** the `Navigator`, so its own `context` has no `Overlay`. Don't wrap `home:` instead (toasts are lost after a push) or put an `Overlay` of your own in `builder:`.

**`SDGAMessenger`** (since 2.0.0) is the package's host, the SDGA counterpart of `ScaffoldMessenger`. Put it in `MaterialApp.builder` around the `Navigator`; it adds a root `Overlay` above it. Show toasts and banners through a `GlobalKey<SDGAMessengerState>` (from anywhere, even code without a context), through `SDGAMessenger.of(context)`, or with the usual functions and any context below it (including a host widget in `builder:` under it):

```dart
class SDGAMessenger extends StatefulWidget {
  const SDGAMessenger({Key? key, required Widget child});
  static SDGAMessengerState of(BuildContext context);       // throws a FlutterError without one
  static SDGAMessengerState? maybeOf(BuildContext context);
}
// SDGAMessengerState:
SDGANotificationToastController showNotificationToast({required SDGANotificationToast toast,
    Duration? duration, bool persistent = false, SDGAToastPosition? position,
    EdgeInsetsGeometry? margin, DismissDirection? dismissDirection});
SDGABannerController showBanner({required SDGABanner banner, Duration? duration,
    bool persistent = false, bool showCountdown = true});
```

```dart
final messengerKey = GlobalKey<SDGAMessengerState>();

MaterialApp(
  theme: ThemeData.light().applySDGATheme(),
  builder: (context, child) => SDGAMessenger(key: messengerKey, child: child!),
  home: const HomePage(),
);

// Anywhere, e.g. in the event bus listener:
appMessages.stream.listen((AppMessage message) {
  messengerKey.currentState?.showNotificationToast(
    toast: SDGANotificationToast(
      type: message.type, // the icon follows the type
      title: Text(message.title),
    ),
  );
});
```

- Toasts and banners in it stay up across route changes and above dialogs and sheets opened after them. Pages' own calls (`showSDGANotificationToast(context: pageContext)`) go to the same overlay, so everything shares one queue (one toast and one banner on screen at a time).
- Its own methods use the themes and `Directionality` around it (the app's in `builder:`); page calls keep using the page's themes.

Without `SDGAMessenger`, give `MaterialApp` a `navigatorKey` and pass `navigatorKey.currentContext`. The toasts stay up across route pushes, and `showSDGABanner` works the same way:

```dart
final navigatorKey = GlobalKey<NavigatorState>();

MaterialApp(
  navigatorKey: navigatorKey,
  theme: ThemeData.light().applySDGATheme(),
  builder: (context, child) => ToastHost(
    navigatorKey: navigatorKey,
    messages: appMessages.stream, // Stream<AppMessage> from your event bus
    child: child!,
  ),
  home: const HomePage(),
);

class ToastHost extends StatefulWidget {
  const ToastHost({super.key, required this.navigatorKey, required this.messages, required this.child});

  final GlobalKey<NavigatorState> navigatorKey;
  final Stream<AppMessage> messages;
  final Widget child;

  @override
  State<ToastHost> createState() => _ToastHostState();
}

class _ToastHostState extends State<ToastHost> {
  late final StreamSubscription<AppMessage> _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = widget.messages.listen(_show);
  }

  void _show(AppMessage message) {
    // Not `context`: this widget is above the Navigator.
    final BuildContext? context = widget.navigatorKey.currentContext;
    if (context == null) return; // The Navigator isn't built yet.
    showSDGANotificationToast(
      context: context,
      toast: SDGANotificationToast(
        type: message.type,                 // SDGAAlertType; the icon follows it (type.defaultIcon)
        title: Text(message.title),
      ),
    );
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
```

### Banners over the screen: showSDGABanner

```dart
SDGABannerController showSDGABanner({
  required BuildContext context,
  required SDGABanner banner,
  Duration? duration,          // null: 5 s, or 10 s when the banner has a link or a button
  bool persistent = false,     // true: no timer, stays until closed
  bool showCountdown = true,   // false: the bottom line stays full
})
```
```dart
showSDGABanner(
  context: context,
  banner: const SDGABanner(
    type: SDGAAlertType.info,
    title: 'مهم:',
    content: 'ستتوقف الخدمة الليلة من 1 إلى 3 صباحًا.',
  ),
);
```
- The DGA "Notification" (banner) shown for a while instead of in the layout: full width, just below the status bar, sliding down over the app bar. It works like `showSDGANotificationToast`: the root `Overlay`, one at a time (a queue separate from toasts'), the same controller API (`close()`, `closed` with an `SDGABannerClosedReason`, `isShowing`), the same pauses (hover, keyboard focus, screen reader), and the context's themes and `Directionality`. From a host above the `Navigator`, pass `navigatorKey.currentContext!` as in the toast recipe above.
- The bottom line counts down: it shrinks towards the start edge and is gone when the banner closes. While paused it fills up again, and the full `duration` restarts on resume. It stays full when `persistent`, with a screen reader, with `disableAnimations`, or with `showCountdown: false`.
- The close button is always shown; pressing it calls the banner's `onDismissPressed`, if any, then closes. It can also be swiped up. The link and button don't close it: call `controller.close()` from their callbacks.
- Use it for short-lived, page-level notices. A message the user must keep seeing belongs in an `SDGABanner` in the page (or an `SDGAInlineAlert`); a result of the user's own action (saved, sent) is a toast.

---

## 12. SDGAAlertType

```dart
enum SDGAAlertType { neutral, success, info, warning, error }  // each has `.color` (SDGAWidgetColor)
```
Used by `SDGAInlineAlert.type` and `SDGANotificationToast.type`. It sets the featured-icon colour, the start-border colour, and the tinted background and border when `coloredBackground: true`. All colours come from `SDGAColorScheme.of(context)`, so they follow light and dark themes automatically.

Related enums: `SDGACloseButtonSize { xSmall(20), small(24), medium(32), large(40) }` is used internally for close buttons. `SDGAWidgetSize` and `SDGAButtonStyle` are for action buttons. `SDGAFeaturedIconSizes`, `SDGAFeaturedIconStyle` and `SDGAWidgetColor` are for dialog icons.

---

## 13. Cross-cutting gotchas

- **Results**: every route helper returns `Future<T?>`. Always handle `null`, which is what you get from the close X, the barrier, back, and drag-to-close. Give the type argument (`showSDGADialog<bool>`) so `Navigator.pop(ctx, value)` is type-checked at runtime.
- **Pop with the builder's context** (`ctx`). `showSDGADialog` uses the root navigator, while `showSDGAModal` uses the nearest one.
- After an `await`, check `if (!context.mounted) return;` before using `context` again.
- Dialogs need `MaterialLocalizations` (a `MaterialApp` with localizations delegates) and a `SDGATheme` or `SDGAColorScheme` in scope.
- Barrier colour is fixed (`blackAlpha.alpha30`) in both helpers.
- Don't nest `SDGAAlertDialog` actions in a `Row`, because they are already stacked. Use `SDGAContentDialog` for side-by-side buttons.
- Dark mode needs nothing from you. Every surface reads `SDGAColorScheme` (`backgrounds.card`, `backgrounds.menu`, `backgrounds.white`, and the `*25` tints). Avoid hard-coding `Colors.white` inside these containers.

---

## 14. showSDGARatingSheet and SDGARatingSheet

A ready-made "rate this service" bottom sheet: a question, a 1 to 5 star `SDGARatingBar`, an optional multi-line comment and a submit button. Use it for the satisfaction rating the DGA asks a service to collect after a transaction (DGA checklist #32 Rating, #40 feedback mechanism), instead of assembling the sheet yourself.

```dart
Future<SDGAServiceRating?> showSDGARatingSheet({
  required BuildContext context,
  Widget? title,               // default: SDGALocalizations.ratingSheetTitle, "قيّم الخدمة" / "Rate the service"
  Widget? description,         // default: "ما مدى رضاك عن هذه الخدمة؟" / "How satisfied are you with this service?"
  bool commentEnabled = true,  // the optional comment field
  int? maxCommentLength,       // counter + hard limit; null = no limit
  bool showSkipButton = true,  // "ليس الآن" / "Not now" under the submit button
  bool useRootNavigator = false,
  bool isDismissible = true,   // barrier tap and drag-to-close (also passed as shouldCloseOnMinExtent)
})

@immutable
class SDGAServiceRating {
  const SDGAServiceRating({required int stars, String? comment});
  final int stars;      // 1..5
  final String? comment; // trimmed; null when empty or the field is off
}
```
- Returns the rating on submit, and `null` when the user skips, taps the close button or the barrier, drags the sheet down, or goes back. With `isDismissible: false` neither the barrier nor dragging down closes it; the close button, "Not now" and back still do (and return `null`).
- The submit button ("إرسال التقييم" / "Submit rating") is disabled until a star is picked. Whole stars only (`allowFractions: false`).
- It is an `SDGAModal(pinActions: true)` in `showSDGAModal`: the buttons stay visible above the on-screen keyboard while the user writes, and the content scrolls under them at large text sizes. On wide screens it is the same bottom sheet as `showSDGAModal` (Material caps its width).
- Accessibility: the stars are announced as "التقييم" / "Rating" with a value such as "3 نجوم من 5" / "3 of 5 stars" ("بدون تقييم" / "Not rated" before a pick; the increase/decrease previews use the same wording, through `SDGARatingBar.semanticFormatterCallback`) and can be changed with the screen reader's increase/decrease actions; the title is a heading; the close button has the Material "Close" tooltip, which screen readers announce.
- Every default text comes from `SDGALocalizations` (`ratingSheetTitle`, `ratingSheetDescription`, `ratingSheetRatingLabel`, `ratingSheetRatingValue(stars)`, `ratingSheetCommentLabel`, `ratingSheetSubmitLabel`, `ratingSheetSkipLabel`), in Arabic and English. Override them in your `SDGALocalizations` subclass to change the wording app-wide, or pass `title`/`description` per call.

**Confirming is the app's job.** The sheet only collects the rating; it is received once your backend accepts it. So after the sheet returns, send the rating, then confirm with a success toast, or show an error toast if sending failed (DGA #40, and §1 "Confirm submissions"):

```dart
Future<void> _rate() async {
  final SDGAServiceRating? rating = await showSDGARatingSheet(
    context: context,
    maxCommentLength: 500,
  );
  if (rating == null || !context.mounted) return;
  final bool sent = await api.rateService(requestId, rating.stars, rating.comment);
  if (!context.mounted) return;
  showSDGANotificationToast(
    context: context,
    toast: SDGANotificationToast(
      type: sent ? SDGAAlertType.success : SDGAAlertType.error, // default icon per type
      title: Text(sent ? 'شكرًا لتقييمك' : 'تعذّر إرسال التقييم'),
    ),
  );
}
```

`SDGARatingSheet` is the sheet's content, for presenting it another way (your own `showModalBottomSheet` + `SDGADraggableScrollable`, a side panel):
```dart
const SDGARatingSheet({
  Key? key,
  Widget? title,
  Widget? description,
  bool commentEnabled = true,
  int? maxCommentLength,
  bool showSkipButton = true,
  bool showCloseButton = true,              // false when not in its own route: the button pops the route
  ValueChanged<SDGAServiceRating>? onSubmit, // default: Navigator.pop(context, rating)
  VoidCallback? onSkip,                      // default: Navigator.pop(context)
})
```
It is an `SDGAModal(pinActions: true)`, so return it directly from a sheet builder (no `SingleChildScrollView`); in an unbounded parent it takes its content height.

#### DGA usage
- Offer it once, after the transaction is complete (the result screen, or a finished request or appointment), not in the middle of a flow. A button such as "قيّم الخدمة" on the result screen is less intrusive than opening the sheet automatically ([screen-patterns.md §6](screen-patterns.md#6-result-success-or-failure)).
- Keep the skip button, so rating stays optional.
- Ask about the service, not the app: keep the default question or reword it for the transaction ("كيف كانت زيارتك لمركز الخدمة؟").
- For the service page's inline rating section (DGA #8), keep the inline `SDGARatingBar` form ([screen-patterns.md §4](screen-patterns.md#4-service-page-dga-template)); the sheet is for after a transaction.
