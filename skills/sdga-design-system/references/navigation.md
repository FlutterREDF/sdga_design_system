# Navigation and menus: app bar, drawer, navigation bar, tabs, stepper, menu, tooltip

Covers `SDGAAppBar`, `SDGAAppBarAction`, `SDGADrawer`, `SDGADrawerHeader`, `SDGADrawerItem`, `SDGADrawerSubItem`, `SDGANavigationBar`, `SDGANavigationBarItem`, `SDGATabBar`, `SDGATab`, `SDGAStepper`, `SDGAStep`, `SDGAStepperStyle`, `SDGAMenu`, `SDGAMenuItem`, `SDGAMenuController`, `SDGATooltip`, `SDGATooltipState` and `SDGATooltipPosition`, plus an app-shell recipe built on `SDGAScaffold`.
Everything is exported from `package:sdga_design_system/sdga_design_system.dart`. Icons (`SDGAIcon`, `SDGAIconsStroke`, `SDGAIconsSolid`) come from `package:sdga_icons/sdga_icons.dart`.

## Contents
1. [Choosing a component](#1-choosing-a-component)
2. [SDGAAppBar](#2-sdgaappbar)
3. [SDGAAppBarAction](#3-sdgaappbaraction)
4. [SDGADrawer, SDGADrawerHeader, SDGADrawerItem, SDGADrawerSubItem](#4-sdgadrawer-family)
5. [SDGANavigationBar and SDGANavigationBarItem](#5-sdganavigationbar)
6. [SDGATabBar and SDGATab](#6-sdgatabbar)
7. [SDGAStepper and SDGAStep](#7-sdgastepper)
8. [SDGAMenu, SDGAMenuItem, SDGAMenuController](#8-sdgamenu)
9. [SDGATooltip](#9-sdgatooltip)
10. [Recipe: app shell (SDGAScaffold, app bar, drawer, navigation bar)](#10-recipe-app-shell)
11. [Cross-cutting gotchas](#11-cross-cutting-gotchas)

## 1. Choosing a component

| Need | Use |
|---|---|
| Top bar of a screen | `SDGAAppBar` for secondary pages (centred small title, back or menu button); `SDGAAppBar.main` for landing pages (large title aligned to start, no leading) |
| Icon or text button inside the app bar | `SDGAAppBarAction.icon` / `SDGAAppBarAction` |
| Side navigation panel | `SDGADrawer` with an optional `SDGADrawerHeader`, and `SDGADrawerItem` entries |
| Bottom navigation with 2 to 5 destinations | `SDGANavigationBar` |
| Switching between sibling views, horizontal or vertical | `SDGATabBar` with a Flutter `TabController` |
| Progress through an ordered multi-step flow | `SDGAStepper` |
| Popup list of actions anchored to a button | `SDGAMenu` (use `SDGAMenu.builder` for long lazy lists; see the gotcha in §8) |
| Explaining a control on long-press, tap or hover | `SDGATooltip` |

Selection is **controlled** throughout. The navigation bar, drawer, stepper and menu keep no "current item" state of their own: you hold it in your state and rebuild with `selected:` or index values. Only `SDGATabBar` takes its selection from a `TabController`.

## 2. SDGAAppBar

A `StatefulWidget` that implements `PreferredSizeWidget`; it goes in `SDGAScaffold.appBar`. Its height is 58 plus `bottom.preferredSize.height`, and the status-bar inset is added by the scaffold. The background is `colors.backgrounds.white` with a bottom border in `colors.borders.neutralSecondary`. **Neither constructor is `const`.**

```dart
SDGAAppBar({
  Key? key,
  Widget? leading,
  double? leadingWidth,                 // default 32 (SDGANumbers.spacing4XL)
  bool automaticallyImplyLeading = true,
  Widget? title,                        // textSmallSemiBold, centred
  Widget? subtitle,                     // textExtraSmallMedium, below the title
  List<Widget>? actions,                // Row with spacing 12
  Widget? flexibleSpace,
  PreferredSizeWidget? bottom,          // for example an SDGATabBar
  Color? backgroundColor,               // default colors.backgrounds.white
  bool primary = true,                  // SafeArea on top
  bool excludeHeaderSemantics = false,
  SystemUiOverlayStyle? systemOverlayStyle,
})

SDGAAppBar.main({
  Key? key, Widget? title,              // displayExtraSmallSemiBold, aligned to start
  List<Widget>? actions, Widget? flexibleSpace, PreferredSizeWidget? bottom,
  Color? backgroundColor, bool primary = true,
  bool excludeHeaderSemantics = false, SystemUiOverlayStyle? systemOverlayStyle,
})   // no leading, leadingWidth or subtitle; automaticallyImplyLeading is false
```

**Implied leading** (default constructor, `leading == null`, `automaticallyImplyLeading: true`):
- If the scaffold has a `drawer`, you get a `menu01` icon that calls `Scaffold.of(context).openDrawer()`.
- Otherwise, if the route can pop, you get `arrowLeft01`, or `cancel01` for a `fullscreenDialog`, which calls `Navigator.maybePop`.

If `actions` is null or empty and the scaffold has an `endDrawer`, a menu button that opens the end drawer is added.

```dart
SDGAScaffold(
  appBar: SDGAAppBar(
    title: const Text('Settings'),
    subtitle: const Text('Account'),
    actions: [
      SDGAAppBarAction.icon(
        icon: const SDGAIcon(SDGAIconsStroke.search01),
        tooltip: 'Search',
        onPressed: () {},
      ),
    ],
  ),
  body: const SizedBox(),
)
```

**Gotchas**
- `SDGAAppBar.main` never shows a drawer or back button. On a root page that has a drawer, either use the default constructor or pass your own button, as shown in §10.
- If `title` is null and `subtitle` is set, the subtitle is promoted to the title and styled as one.
- `bottom` must be a `PreferredSizeWidget`. `SDGATabBar` qualifies, with preferred heights 36, 44 and 52 for small, medium and large.
- If `systemOverlayStyle` is null, the status-bar style is always computed for a **white** bar, even when `backgroundColor` is set, and `AppBarTheme` is ignored. With a dark `backgroundColor`, pass `systemOverlayStyle: SystemUiOverlayStyle.light` explicitly.
- Title and subtitle text scaling is clamped to 1.34.
- The doc comments in the source use `SDGAAppBarAction(icon: ...)` and `SDGASliverAppBar`. Neither exists: use `SDGAAppBarAction.icon(icon: ...)`. There is no sliver app bar.

## 3. SDGAAppBarAction

```dart
const SDGAAppBarAction({Key? key, required Widget child, VoidCallback? onPressed, String? tooltip})
// renders SDGAButton(style: transparent, size: small, child: child)
const SDGAAppBarAction.icon({Key? key, required Widget icon, VoidCallback? onPressed, String? tooltip})
// renders SDGAButton.icon(style: secondary, size: medium, icon: icon)
```
- `onPressed: null` shows the action disabled.
- `tooltip` wraps the button in `SDGATooltip(inverted: true, semanticMessage: tooltip, body: Text(tooltip))`. The default trigger is a **long press**, and the tooltip also shows on mouse hover.
- Use it in `SDGAAppBar.leading` and `actions`, or anywhere you want the same look.

```dart
SDGAAppBarAction(child: const Text('Skip'), onPressed: () {})
```

## 4. SDGADrawer family

### SDGADrawer
```dart
const SDGADrawer({
  Key? key,
  Widget? header,                    // usually SDGADrawerHeader
  required List<SDGADrawerItem> items,
  bool onColor = false,              // dark primary.shade800 background
  bool overlay = false,              // translucent white80 + blur + shadow
  double? width,                     // default 320
  String? semanticLabel,             // default MaterialLocalizations.drawerLabel (non-Apple platforms)
})
```
The drawer stretches to the full height, puts the items in a `SingleChildScrollView` with 16px padding, and uses a bottom padding of `max(80, keyboard inset)`. Pass it to `SDGAScaffold.drawer` or `endDrawer`.

### SDGADrawerHeader
```dart
const SDGADrawerHeader({
  Key? key,
  bool onColor = false,                            // set it to match SDGADrawer.onColor yourself
  Widget? leading,                                 // usually an SDGAAvatar
  Widget? title,                                   // textSmallSemiBold
  Widget? description,                             // textExtraSmallRegular
  Widget? trailing,                                // usually SDGATag.status
  void Function(BuildContext context)? onClosePressed,   // null hides the close button
})
```
The header adds the status-bar inset (`viewPadding.top`) to its own top padding.

### SDGADrawerItem (link, expandable, divider)
```dart
const SDGADrawerItem({
  Key? key, Widget? leading, required String label, Widget? trailing,
  GestureTapCallback? onTap,            // null means disabled (enabled = onTap != null)
  bool excludeTrailingFocus = true, bool excludeLeadingFocus = true,
  bool selected = false,
})
const SDGADrawerItem.expandable({
  Key? key, bool initiallyExpanded = false, Widget? leading, required String label,
  bool enabled = true, required List<SDGADrawerSubItem> items,
})
const SDGADrawerItem.divider({Key? key})
```

### SDGADrawerSubItem
```dart
const SDGADrawerSubItem({
  Key? key, required String label, Widget? trailing, bool selected = false,
  GestureTapCallback? onTap, bool excludeTrailingFocus = true,
})
```
Sub-items can only be used inside `SDGADrawerItem.expandable(items: ...)`.

```dart
SDGADrawer(
  header: SDGADrawerHeader(
    title: const Text('Username', maxLines: 1),
    description: const Text('user@example.com', maxLines: 1, overflow: TextOverflow.ellipsis),
    leading: const SDGAAvatar.initials(initials: 'OG', size: SDGAAvatarSizes.small),
    onClosePressed: (context) => Scaffold.of(context).closeDrawer(),
  ),
  items: [
    SDGADrawerItem(
      label: 'Home',
      leading: const SDGAIcon(SDGAIconsStroke.home01),
      selected: page == 0,
      onTap: () => onSelect(0),
    ),
    const SDGADrawerItem.divider(),
    SDGADrawerItem.expandable(
      label: 'Services',
      leading: const SDGAIcon(SDGAIconsStroke.listView),
      items: [
        SDGADrawerSubItem(label: 'Requests', selected: page == 1, onTap: () => onSelect(1)),
        SDGADrawerSubItem(label: 'Payments', selected: page == 2, onTap: () => onSelect(2)),
      ],
    ),
  ],
)
```

**Gotchas**
- `label` is a `String`, not a widget.
- A link item with no `onTap` renders **disabled**. There is no separate `enabled` flag on the link constructor.
- An expandable item **auto-expands** whenever one of its sub-items has `selected: true`, and the selected item scrolls into view on first build. The expandable parent itself never shows a selected style.
- `onColor` is **not** inherited by the header. Pass the same value to `SDGADrawerHeader(onColor:)`.
- If you toggle `onColor` at runtime, `const` items such as `const SDGADrawerItem.divider()` keep their old colours, because the drawer's inherited options never notify dependents. Build the items non-const, or give the drawer a new `key`, when `onColor` changes.
- **Without a header, the first item sits under the status bar or notch**, because the drawer adds no top inset itself. Either always pass a header, or wrap the drawer: `SafeArea(bottom: false, child: SDGADrawer(...))` (see §10).
- Tapping an item does not close the drawer. Call `Scaffold.of(ctx).closeDrawer()` or `Navigator.pop(ctx)` with a context that is inside the scaffold.

## 5. SDGANavigationBar

```dart
SDGANavigationBar({Key? key, required List<SDGANavigationBarItem> items, bool onColor = false})
// Not const. Asserts items.isNotEmpty and at most one selected item.

const SDGANavigationBarItem({
  required Widget title,        // textExtraSmallMedium
  required Widget icon,         // laid out in a 24x24 box
  Widget? badge,                // usually SDGABadge, placed top-end of the icon
  VoidCallback? onPressed,      // null means disabled
  bool selected = false,
})
```
Each item gets an equal share of the width (`Expanded`). The bar is 70px tall, plus a bottom padding of `max(viewPadding.bottom, 16)`, so it handles the home indicator itself. With `onColor: true` the background is primary and the text is white.

```dart
SDGANavigationBar(
  items: [
    for (final (i, d) in destinations.indexed)
      SDGANavigationBarItem(
        title: Text(d.label),
        icon: SDGAIcon(d.icon),
        selected: i == index,
        badge: i == 1 ? const SDGABadge(count: 3) : null,
        onPressed: () => setState(() => index = i),
      ),
  ],
)
```

**Gotchas**
- There is no `currentIndex` or `onTap` on the bar. Each item carries its own `selected` and `onPressed`.
- `SDGANavigationBarItem` is a plain data class, not a widget.
- Do not make the bar `const`; the constructor runs asserts.

## 6. SDGATabBar

```dart
const SDGATabBar({
  Key? key,
  TabController? controller,           // null means DefaultTabController.maybeOf(context)
  SDGAWidgetSize size = SDGAWidgetSize.large,   // heights: small 36, medium 44, large 52
  required List<SDGATab> tabs,
  bool showBottomDivider = true,       // 3px neutral line (a start-side line when vertical)
  Axis direction = Axis.horizontal,
})

const SDGATab({String? text, Widget? child, Widget? icon, bool enabled = true})
// exactly one of text or child (asserted)
```
- **Horizontal:** tabs that do not fit are hidden and moved into a "more" button (`moreHorizontalCircle01`) at the end. The button opens an `SDGAMenu` that lists the hidden tabs. The selected tab is always kept visible.
- **Vertical:** a stretched `Column` of tabs with a start-side indicator, and no overflow handling.
- `SDGAWidgetSize` values are `small`, `medium` and `large`.

```dart
class _S extends State<W> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 3, vsync: this);
  @override
  void dispose() { _tabs.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => SDGAScaffold(
        appBar: SDGAAppBar(
          title: const Text('Requests'),
          bottom: SDGATabBar(
            controller: _tabs,
            tabs: const [
              SDGATab(text: 'Open', icon: SDGAIcon(SDGAIconsStroke.home06)),
              SDGATab(text: 'Closed'),
              SDGATab(text: 'Drafts', enabled: false),
            ],
          ),
        ),
        body: TabBarView(controller: _tabs, children: const [Text('1'), Text('2'), Text('3')]),
      );
}
```

**Gotchas**
- **`controller.length` must equal `tabs.length`.** Nothing checks this. Tapping a tab past the controller's length fails the `TabController` index assertion, and in release breaks `TabBarView`. When tabs are added conditionally, create a new controller.
- A null `controller` with no `DefaultTabController` above throws "No TabController for SDGATabBar" in debug. The doc comment saying it "will not respond" is wrong.
- A horizontal bar takes `constraints.biggest` as its width, so it needs a **bounded width**. Inside a `Row`, wrap it in `Expanded`; never put it in a horizontal scroll view.
- `preferredSize` is the same for vertical bars. Only use a horizontal bar as `SDGAAppBar.bottom`.

## 7. SDGAStepper

```dart
const SDGAStepper({
  Key? key,
  Axis direction = Axis.horizontal,
  required List<SDGAStep> steps,
  SDGAStepperStyle style = SDGAStepperStyle.circle,   // circle shows the 1-based number, or a tick when completed
  bool canPressCompletedSteps = true,
  bool canPressUpcomingSteps = false,
  ValueChanged<int>? onStepSelected,                  // null means no step is tappable
  required int currentStepIndex,                      // steps before it are completed, steps after it upcoming
  int? selectedStepIndex,                             // the step being viewed, which may differ from the current step
  double scrollAlignment = 0.5,                       // Scrollable.ensureVisible alignment
  BoxConstraints? constraints,                        // per-step box; default: every step the size of the largest
  double padding = SDGANumbers.spacingXL,             // 16; gap between steps
  bool enableAnimations = true,
})

SDGAStep({String? title, String? description})   // NOT const; plain strings
enum SDGAStepperStyle { circle, dot }
```
A step can be tapped only when `onStepSelected != null`, it is not already the `selectedStepIndex`, and one of these holds:
- it is before the current step and `canPressCompletedSteps` is true;
- it is after the current step and `canPressUpcomingSteps` is true;
- it is the current step and `selectedStepIndex != null`.

Tapping only calls `onStepSelected(index)`. You update `selectedStepIndex` and/or `currentStepIndex` yourself.

```dart
SingleChildScrollView(           // horizontal steppers overflow; let them scroll
  scrollDirection: Axis.horizontal,
  child: SDGAStepper(
    currentStepIndex: _current,           // 0-based
    selectedStepIndex: _selected,
    onStepSelected: (i) => setState(() => _selected = i),
    steps: [
      SDGAStep(title: 'Details', description: 'Basic info'),
      SDGAStep(title: 'Documents'),
      SDGAStep(title: 'Review'),
    ],
  ),
)
```

**Gotchas**
- The class doc example (`SDGAStepper<int>`, `SDGAStep(value:, state:)`, `currentStep:`) is **wrong**. There are no generics, no per-step state and no `SDGAStepperState`.
- `currentStepIndex` is clamped visually: a negative value shows every step as upcoming, and `steps.length` shows every step as completed. Keep it in `0..steps.length` yourself.
- The current or selected step scrolls itself into view inside the nearest `Scrollable`, both on first build and on change.
- A horizontal stepper in a width-constrained parent shows the debug overflow stripes. Wrap it in a horizontal `SingleChildScrollView`, as the example does.
- `SDGAStepperStyle.dot` currently draws the completed tick slightly off the 16px dot. This is a known rendering bug; prefer `circle` if that matters.
- Changing `steps.length` while the stepper is mounted can briefly animate the wrong step. Prefer a new `key` when the number of steps changes.

## 8. SDGAMenu

```dart
const SDGAMenu({
  Key? key,
  SDGAMenuController? controller,     // otherwise an internal one, passed to builder
  FocusNode? childFocusNode,          // the anchor's focus node, for keyboard traversal
  Offset? alignmentOffset,            // default Offset.zero
  AlignmentGeometry? alignment,       // default Alignment.bottomLeft (NOT directional)
  bool consumeOutsideTap = false,
  VoidCallback? onOpen, VoidCallback? onClose,
  BoxConstraints constraints = const BoxConstraints(minWidth: 240),
  Decoration? decoration,             // default: white, radiusMedium, shadow2XL, neutral border
  required SDGAMenuBuildItems buildItems,
  SDGAMenuBuilder? builder,
  Widget? child,
})
const SDGAMenu.builder({ ...same..., required SDGAMenuIndexedWidgetBuilder itemBuilder,
  double? itemExtent, int? itemCount, SDGAMenuBuilder? builder, Widget? child })

typedef SDGAMenuBuilder = Widget Function(BuildContext, SDGAMenuController, Widget? child);
typedef SDGAMenuBuildItems = List<Widget> Function(BuildContext, SDGAMenuController);
typedef SDGAMenuIndexedWidgetBuilder = Widget? Function(BuildContext, int index);

class SDGAMenuController {           // default constructor
  bool get isOpen; void open({Offset? position}); void close(); void toggle({Offset? position});
}
```
The anchor is `builder(context, controller, child)`, or `child` when no builder is given. The menu is shown in an `OverlayPortal` and positioned under the anchor, flipping above it or clamping when it does not fit. A tap outside closes it, as does Escape when focus is in the menu. If an ancestor scrolls, the menu repositions, and closes when the anchor leaves the viewport. An empty `buildItems` result, or `itemCount == 0`, shows nothing.

### SDGAMenuItem
```dart
const SDGAMenuItem({
  Key? key, Widget? leading, required Widget label, Widget? trailing,
  GestureTapCallback? onTap,          // null means disabled (enabled = onTap != null)
  GestureLongPressCallback? onLongPress,
  bool excludeTrailingFocus = true, bool excludeLeadingFocus = true,
  bool? selected,                     // semantics only, no visual change
  ValueChanged<bool>? onFocusChange, FocusNode? focusNode,
  bool autofocus = false, bool? enableFeedback,
})
const SDGAMenuItem.groupTitle(Widget label, {Key? key})   // small bold section header
const SDGAMenuItem.divider({Key? key})
```

```dart
SDGAMenu(
  buildItems: (context, controller) => [
    const SDGAMenuItem.groupTitle(Text('FILE')),
    SDGAMenuItem(
      leading: const SDGAIcon(SDGAIconsStroke.edit02),
      label: const Text('Rename'),
      onTap: () { controller.close(); rename(); },
    ),
    const SDGAMenuItem.divider(),
    const SDGAMenuItem(label: Text('Delete')),          // no onTap, so disabled
  ],
  builder: (context, controller, child) => SDGAButton.icon(
    style: SDGAButtonStyle.subtle,
    icon: const SDGAIcon(SDGAIconsStroke.moreHorizontalCircle01),
    onPressed: controller.toggle,
  ),
)
```

**Gotchas**
- **Items do not close the menu.** Call `controller.close()` in `onTap`.
- An item with only `onLongPress` and no `onTap` is disabled.
- **`SDGAMenu.builder` throws in debug** ("RenderViewport does not support returning intrinsic dimensions") unless `constraints` has a **tight width**. The panel is wrapped in `IntrinsicWidth`. Always pass, for example, `constraints: const BoxConstraints.tightFor(width: 280).copyWith(maxHeight: 320)`.
- **RTL:** the menu's top-left corner is always placed at the alignment point, so the menu grows rightward. `AlignmentDirectional.bottomStart` in RTL therefore resolves to the anchor's bottom-**right** corner, and the menu appears beside the button instead of under it. For apps that run in both directions, keep the default non-directional `Alignment.bottomLeft`: the menu then starts under the anchor's left edge and is clamped to the screen if it would overflow. Fine-tune with `alignmentOffset`.
- **Web:** vertical placement ignores `alignment`, `alignmentOffset` and `open(position:)`. The menu goes above the anchor when it fits, otherwise below.
- A `GlobalKey<...>` cannot reach the menu state. Use `SDGAMenuController` and call `open`, `close` or `toggle` only while the menu is mounted; each asserts that it is attached.
- Each `SDGAMenu` inside a scrollable leaks a scroll listener when it is disposed. Avoid creating thousands of menus in long lazy lists; one shared menu, opened with `open(position:)`, works around this.

## 9. SDGATooltip

```dart
const SDGATooltip({
  Key? key,
  Widget? title,                   // textExtraSmallSemiBold
  Widget? icon,                    // before the title, for example SDGAFeedbackIcon
  String? semanticMessage,         // announced by screen readers; not shown
  bool showBeak = true,
  bool inverted = false,           // dark background
  SDGATooltipPosition preferredPosition = SDGATooltipPosition.bottom,
  Duration waitDuration = Duration.zero,                         // hover delay
  Duration showDuration = const Duration(milliseconds: 1500),    // after touch release
  Duration exitDuration = const Duration(milliseconds: 100),     // after hover exit
  bool enableTapToDismiss = true,
  TooltipTriggerMode triggerMode = TooltipTriggerMode.longPress, // longPress | tap | manual
  bool enableFeedback = true,
  TooltipTriggeredCallback? onTriggered,
  required Widget body,            // textExtraSmallRegular
  required Widget child,
})
enum SDGATooltipPosition { left, right, top, bottom }   // physical sides, not mirrored in RTL

static bool SDGATooltip.dismissAllToolTips();
class SDGATooltipState { bool ensureTooltipVisible(); }  // reach it with GlobalKey<SDGATooltipState>
```
The tooltip is at most 240px wide, and its text wraps. If the preferred side does not fit, it falls back to the best side. Mouse hover always shows it, even in `manual` mode. It respects `TooltipVisibility`.

```dart
final _tip = GlobalKey<SDGATooltipState>();
SDGATooltip(
  key: _tip,
  triggerMode: TooltipTriggerMode.tap,
  inverted: true,
  title: const Text('National ID'),
  body: const Text('10 digits, starting with 1 or 2.'),
  semanticMessage: 'National ID: 10 digits, starting with 1 or 2.',
  child: const SDGAIcon(SDGAIconsStroke.informationCircle),
)
// programmatically: _tip.currentState?.ensureTooltipVisible();
```

**Gotchas**
- `triggerMode` and `enableFeedback` do **not** read `TooltipThemeData`. Set them on each tooltip.
- Long press is the default, so a tooltip wrapping a button does not interfere with taps. Use `tap` mode only for non-interactive children.
- `ensureTooltipVisible` keeps the tooltip open until the user taps elsewhere or `dismissAllToolTips()` is called.
- `left` and `right` are physical sides. In RTL, pick the side yourself.

## 10. Recipe: app shell

`SDGAScaffold` (lib/src/widgets/others/sdga_scaffold.dart) is a `StatelessWidget` that builds a Material `Scaffold` with `backgroundColor` defaulting to `colors.backgrounds.white` and `drawerScrimColor` fixed to `SDGAColors.blackAlpha.alpha30`. Its constructor mirrors `Scaffold`: `appBar`, `body`, `floatingActionButton`, `floatingActionButtonLocation`, `floatingActionButtonAnimator`, `persistentFooterButtons`, `persistentFooterAlignment = AlignmentDirectional.centerEnd`, `drawer`, `onDrawerChanged`, `endDrawer`, `onEndDrawerChanged`, `bottomNavigationBar`, `bottomSheet`, `backgroundColor`, `resizeToAvoidBottomInset`, `primary = true`, `drawerDragStartBehavior = DragStartBehavior.start`, `extendBody = false`, `extendBodyBehindAppBar = false`, `drawerEdgeDragWidth`, `drawerEnableOpenDragGesture = true`, `endDrawerEnableOpenDragGesture = true` and `restorationId`.

**Key fact:** `SDGAScaffold`'s `key` is **not** forwarded to the inner `Scaffold`, so a `GlobalKey<ScaffoldState>` on it gives `currentState == null`. Reach the scaffold with `Scaffold.of(context)` from a context **below** it: inside the drawer's own `build`, through a `Builder`, or from `SDGADrawerHeader.onClosePressed(context)`.

```dart
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const _titles = ['Home', 'Services', 'Profile'];
  static const _icons = [SDGAIconsStroke.home01, SDGAIconsStroke.listView, SDGAIconsStroke.userCircle];
  int _index = 0;

  void _select(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    return SDGAScaffold(
      // The default constructor implies the drawer (menu01) button because `drawer` is set.
      appBar: SDGAAppBar(
        title: Text(_titles[_index]),
        actions: [
          SDGAAppBarAction.icon(
            icon: const SDGAIcon(SDGAIconsStroke.notification01),
            tooltip: 'Notifications',
            onPressed: () {},
          ),
        ],
      ),
      drawer: _ShellDrawer(index: _index, titles: _titles, icons: _icons, onSelect: _select),
      body: IndexedStack(
        index: _index,
        children: [for (final t in _titles) Center(child: Text(t))],
      ),
      bottomNavigationBar: SDGANavigationBar(
        items: [
          for (var i = 0; i < _titles.length; i++)
            SDGANavigationBarItem(
              title: Text(_titles[i]),
              icon: SDGAIcon(_icons[i]),
              selected: i == _index,
              onPressed: () => _select(i),
            ),
        ],
      ),
    );
  }
}

// A separate widget, so its build context is below the Scaffold.
class _ShellDrawer extends StatelessWidget {
  const _ShellDrawer({required this.index, required this.titles, required this.icons, required this.onSelect});
  final int index;
  final List<String> titles;
  final List<SDGAIconData> icons;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return SDGADrawer(
      header: SDGADrawerHeader(              // the header supplies the status-bar inset
        title: const Text('Username', maxLines: 1),
        description: const Text('user@example.com', maxLines: 1, overflow: TextOverflow.ellipsis),
        leading: const SDGAAvatar.initials(initials: 'OG', size: SDGAAvatarSizes.small),
        onClosePressed: (ctx) => Scaffold.of(ctx).closeDrawer(),
      ),
      items: [
        for (var i = 0; i < titles.length; i++)
          SDGADrawerItem(
            label: titles[i],
            leading: SDGAIcon(icons[i]),
            selected: i == index,
            onTap: () {
              Scaffold.of(context).closeDrawer();
              onSelect(i);
            },
          ),
      ],
    );
  }
}
```
Variations:
- **Landing-page title (`SDGAAppBar.main`) with a drawer:** `.main` has no leading, so put the menu button in `actions`, wrapped in a `Builder`: `Builder(builder: (c) => SDGAAppBarAction.icon(icon: const SDGAIcon(SDGAIconsStroke.menu01), onPressed: () => Scaffold.of(c).openDrawer()))`.
- **Drawer without a header:** wrap it as `drawer: SafeArea(bottom: false, child: SDGADrawer(items: ...))`, which keeps the first item out of the status bar.
- **Tabs under the title:** add `bottom: SDGATabBar(controller: ..., tabs: ...)` to the app bar, and keep the controller length equal to the number of tabs (§6).
- **RTL apps:** wrap the app in `Directionality(textDirection: TextDirection.rtl)`, or use an Arabic locale. The drawer slides in from the right. Indicators drawn with `BorderDirectional`, as on drawer items and tabs, mirror automatically. Menus and tooltip sides do not (§8, §9).

## 11. Cross-cutting gotchas

- **Constness:** `SDGAAppBar`, `SDGANavigationBar` and `SDGAStep` constructors are **not** `const`. `SDGATab`, `SDGANavigationBarItem`, `SDGADrawerItem`, `SDGAMenuItem`, `SDGATooltip`, `SDGAStepper` and `SDGATabBar` are.
- **Labels:** drawer items take a `String label`. Menu items, tabs (`child`) and navigation bar items (`title`) take widgets, while `SDGATab` also accepts `text`.
- **Disabled state** is implied by a null callback on `SDGADrawerItem`, `SDGADrawerSubItem`, `SDGAMenuItem`, `SDGANavigationBarItem` and `SDGAAppBarAction`. `SDGATab` and `SDGADrawerItem.expandable` use an explicit `enabled` flag.
- **Text and icon styles** are applied through `DefaultTextStyle` and `IconTheme`. Do not hard-code text styles in labels unless you need to override them.
- **Keep controllers in State** and dispose them (`TabController`), or create them once (`SDGAMenuController`); never create one inside `build`.
