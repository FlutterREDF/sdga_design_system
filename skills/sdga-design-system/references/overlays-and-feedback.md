# Overlays and feedback: dialogs, modals, inline alerts, toasts

Covers `showSDGADialog`, `SDGADialog`, `SDGAAlertDialog`, `SDGASimpleDialog` and `SDGASimpleDialogOption`, `SDGAContentDialog`, `showSDGAModal`, `SDGADraggableScrollable`, `SDGAModal`, `SDGAInlineAlert`, `SDGANotificationToast`, and `SDGAAlertType`.
Everything is exported from `package:sdga_design_system/sdga_design_system.dart`. Icons (`SDGAIconsStroke`, `SDGAIconsSolid`, used with Flutter's `Icon`) come from the separate `package:sdga_icons/sdga_icons.dart`.

## Contents
1. [Choosing a component](#1-choosing-a-component)
2. [showSDGADialog](#2-showsdgadialog)
3. [SDGADialog](#3-sdgadialog-base-container)
4. [SDGAAlertDialog](#4-sdgaalertdialog)
5. [SDGAContentDialog](#5-sdgacontentdialog)
6. [SDGASimpleDialog and SDGASimpleDialogOption](#6-sdgasimpledialog--sdgasimpledialogoption)
7. [showSDGAModal](#7-showsdgamodal)
8. [SDGADraggableScrollable](#8-sdgadraggablescrollable)
9. [SDGAModal](#9-sdgamodal)
10. [SDGAInlineAlert](#10-sdgainlinealert)
11. [SDGANotificationToast](#11-sdganotificationtoast)
12. [SDGAAlertType](#12-sdgaalerttype)
13. [Cross-cutting gotchas](#13-cross-cutting-gotchas)

---

## 1. Choosing a component

| Need | Use |
|---|---|
| Blocking decision or acknowledgement (confirm, delete, error that stops the flow), with an optional featured icon | `showSDGADialog` + `SDGAAlertDialog` |
| Blocking dialog with a free-form body and a custom actions layout (for example a `Row` of buttons), max width 560 | `showSDGADialog` + `SDGAContentDialog` |
| Pick one option from a short list | `showSDGADialog` + `SDGASimpleDialog` with `SDGASimpleDialogOption` children |
| Fully custom dialog content | `showSDGADialog` + `SDGADialog` |
| Bottom sheet with a title, header actions, body and stacked or side-by-side buttons; can be dragged and snapped | `showSDGAModal` + `SDGAModal` |
| Non-blocking status message that stays in the layout (form errors, page-level info) | `SDGAInlineAlert` |
| Transient notification card (success after save, and so on) | `SDGANotificationToast`, which you place and dismiss yourself (see §11) |

Dialogs and modals are routes, so they return a `Future<T?>`. Inline alerts and toasts are plain widgets: they have no route, no result, and no timer.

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
      SDGAButton(
        style: SDGAButtonStyle.primaryNeutral,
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
- **You must attach the provided `ScrollController`** to a scrollable that wraps the whole `SDGAModal`. Otherwise drag and drag-to-close don't work on mobile.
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
- It doesn't expose `routeSettings` or `padding`. For those, call `showModalBottomSheet` with the same flags and `SDGADraggableScrollable` directly, as the example `modals_page.dart` does.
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
})
```
- Layout from top to bottom: grab handle (36x4), a header row with leading action, centred title and trailing action or close button, the body, then the actions.
- `actionsDirection: Axis.vertical` (default) gives a stretched `Column` with 8 px gaps. `Axis.horizontal` gives a `Row` where each action is `Expanded`.
- The close button calls `Navigator.pop(context)`, which resolves to `null`. If you render `SDGAModal` inline instead of in a route, the close button pops the **page**, so pass `showCloseButton: false`.
- The bottom safe area (home indicator) is applied to the last block: the actions (`max(MediaQuery.paddingOf(context).bottom, 16)`) or, without `actions`, the body (`max(paddingOf.bottom, 8)`).
- `SDGAModal` paints no background (transparent `Material`). It relies on `SDGADraggableScrollable` for the card.
- The header follows `Directionality`: `headerLeadingAction` sits at the start and the close button (trailing) at the end, so in RTL the close button is on the left.
- On desktop and web, the grab handle can be dragged with the mouse (with `shouldCloseOnMinExtent: true` a fast fling or a release below 80% of the minimum closes the sheet; otherwise it snaps, and a release below the minimum settles at the minimum). On iOS and Android, drag works only through the scroll controller (§7). Replacing the `SDGAModal` with other content after a drag is safe.

---

## 10. SDGAInlineAlert

```dart
const SDGAInlineAlert({
  Key? key,
  SDGAAlertType type = SDGAAlertType.neutral,
  bool coloredBackground = false,     // tinted bg + tinted border by type
  required Widget title,              // textMediumSemiBold
  required Widget icon,               // shown inside a small circular light SDGAFeaturedIcon
  Widget? helperText,                 // textSmallRegular, secondaryParagraph
  VoidCallback? onDismissPressed,     // null hides the close X (small)
  List<Widget>? actions,              // horizontal ListView, height 32
})
```
```dart
if (_showError)
  SDGAInlineAlert(
    type: SDGAAlertType.error,
    coloredBackground: true,
    icon: const Icon(SDGAIconsStroke.helpCircle),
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
- It has an 8 px start border coloured by `type`, a radius of 8 and `shadow3XL`. It is wrapped in `Semantics(liveRegion: true)`, so screen readers announce it when it appears.
- `icon` is required and is not chosen for you by `type`.
- Actions sit in a fixed 32 px high horizontal `ListView`. Use small subtle buttons, and expect clipping at large text scales. Pass a bounded width: the widget uses `Expanded` internally, so it can't go in an unbounded-width `Row`.

---

## 11. SDGANotificationToast

```dart
const SDGANotificationToast({
  Key? key,
  SDGAAlertType type = SDGAAlertType.neutral,
  required Widget title,
  required Widget icon,
  Widget? helperText,
  VoidCallback? onDismissPressed,     // null hides the close X (medium)
  List<Widget>? actions,
})
```
- Same layout as `SDGAInlineAlert`, but always on `colors.backgrounds.card`, with a semi-transparent start border and no `coloredBackground` option.
- **There's no show function, overlay, queue or auto-dismiss timer.** You position it and remove it yourself. A typical approach uses an `OverlayEntry` and a `Timer` that you cancel:

```dart
OverlayEntry? _toast;
Timer? _toastTimer;

void showToast(String msg) {
  _hideToast();
  _toast = OverlayEntry(
    builder: (ctx) => PositionedDirectional(
      top: MediaQuery.paddingOf(ctx).top + 16, start: 16, end: 16,
      child: SDGANotificationToast(
        type: SDGAAlertType.success,
        icon: const Icon(SDGAIconsStroke.helpCircle),
        title: Text(msg),
        onDismissPressed: _hideToast,
      ),
    ),
  );
  Overlay.of(context).insert(_toast!);
  _toastTimer = Timer(const Duration(seconds: 4), _hideToast);
}

void _hideToast() {
  _toastTimer?.cancel(); _toastTimer = null;
  _toast?.remove(); _toast = null;
}

@override
void dispose() { _hideToast(); super.dispose(); }
```
- `Overlay` children have no `Material` ancestor. That's fine for the toast itself; wrap it in `Material(type: MaterialType.transparency)` if your actions need ink.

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
