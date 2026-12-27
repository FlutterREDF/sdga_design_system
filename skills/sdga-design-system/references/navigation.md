# Navigation and menus: app bar, drawer, navigation bar, tabs, steppers, menu, tooltip

Covers `SDGAAppBar`, `SDGAAppBarAction`, `SDGADrawer`, `SDGADrawerHeader`, `SDGADrawerItem`, `SDGADrawerSubItem`, `SDGANavigationBar`, `SDGANavigationBarItem`, `SDGATabBar`, `SDGATab`, `SDGAStepper`, `SDGAStep`, `SDGAStepperStyle`, `SDGARadialStepper`, `SDGARadialStepperSize`, `SDGAStepCountFormatter`, `SDGAMenu`, `SDGAMenuItem`, `SDGAMenuController`, `SDGATooltip`, `SDGATooltipState` and `SDGATooltipPosition`, plus an app-shell recipe built on `SDGAScaffold`.
Everything is exported from `package:sdga_design_system/sdga_design_system.dart`. Icons (`SDGAIconsStroke`, `SDGAIconsSolid`, used with Flutter's `Icon`) come from `package:sdga_icons/sdga_icons.dart`.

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
12. [SDGARadialStepper, SDGARadialStepperSize, SDGAStepCountFormatter](#12-sdgaradialstepper)

## 1. Choosing a component

| Need | Use |
|---|---|
| Top bar of a screen | `SDGAAppBar` for secondary pages (centered small title, back or menu button); `SDGAAppBar.main` for landing pages (large title aligned to start, no leading) |
| Icon or text button inside the app bar | `SDGAAppBarAction.icon` / `SDGAAppBarAction` |
| Side navigation panel | `SDGADrawer` with an optional `SDGADrawerHeader`, and `SDGADrawerItem` entries |
| Bottom navigation with 2 to 5 destinations | `SDGANavigationBar` |
| Switching between sibling views, horizontal or vertical | `SDGATabBar` with a Flutter `TabController` |
| Progress through an ordered multi-step flow | `SDGAStepper` (all steps visible, linear); `SDGARadialStepper` (a compact "2 of 4" ring, §12) on small screens or with many steps |
| Popup list of actions anchored to a button | `SDGAMenu` (use `SDGAMenu.builder` for long lazy lists) |
| Explaining a control on long-press, tap or hover | `SDGATooltip` |

**DGA decision rules**
- **Tabs or content switcher:** both swap related views in place, without a new page. Use `SDGAContentSwitcher` (see actions-and-display.md) for 2 to 4 options; above 4, use `SDGATabBar`, which also handles overflow with its "more" button.
- **Tabs or navigation bar:** `SDGATabBar` switches views inside one screen or section; `SDGANavigationBar` moves between the app's top-level destinations. Don't use tabs as the app's main navigation.
- **Drawer or navigation bar:** on phones, put the 2 to 5 most-used top-level destinations in `SDGANavigationBar`. Use `SDGADrawer` when there are more destinations, when they need grouping (`SDGADrawerItem.expandable`), or on wide screens, where the drawer or a rail replaces the bottom bar ([design-guidelines.md §4.3](design-guidelines.md#43-breakpoints-and-grid)). The navigation must stay usable at every screen size and orientation (DGA checklist #5, #29).
- **Stepper or radial stepper:** `SDGAStepper` shows every step's title and state in a row or column, so use it when the steps are few and there is room, or when users jump between steps. `SDGARadialStepper` shows only the current step (a ring with "2 of 4", plus optional title, description and previous/next labels), so use it where a horizontal stepper doesn't fit: phones, narrow panels, or flows with many steps. It is not tappable.
- **Stepper or tabs:** use `SDGAStepper` only when the order matters (forms, wizards, request flows); use tabs when the user can visit the views in any order.
- **Menu or drawer:** `SDGAMenu` is a temporary list of actions or options anchored to a control; it is not a place for app-level navigation.
- **Grouping and labels (DGA checklist #49):** group related destinations under one expandable drawer item or one menu group title, keep each label short and specific (a noun for a destination, a verb for an action), and use the same label for a destination everywhere it appears (drawer, navigation bar, app bar title).
- **External destinations:** any drawer item, menu item, tab or app bar action that leaves the app (opens a browser or another app) must show the "Link Square" external-link icon, for example `Icon(SDGAIconsStroke.linkSquare01)` as `trailing` (DGA checklist #14, #29).

Selection is **controlled** throughout. The navigation bar, drawer, stepper and menu keep no "current item" state of their own: you hold it in your state and rebuild with `selected:` or index values. Only `SDGATabBar` takes its selection from a `TabController`.

## 2. SDGAAppBar

A `StatefulWidget` that implements `PreferredSizeWidget`; it goes in `SDGAScaffold.appBar`. Its height is 58 plus `bottom.preferredSize.height`, and the status-bar inset is added by the scaffold. The background is `colors.backgrounds.white` with a bottom border in `colors.borders.neutralSecondary`. **Neither constructor is `const`.**

```dart
SDGAAppBar({
  Key? key,
  Widget? leading,
  double? leadingWidth,                 // default 32 (SDGANumbers.spacing4XL)
  bool automaticallyImplyLeading = true,
  Widget? title,                        // textSmallSemiBold, centered
  Widget? subtitle,                     // textExtraSmallMedium, below the title
  List<Widget>? actions,                // Row with spacing 12
  Widget? flexibleSpace,
  PreferredSizeWidget? bottom,          // for example an SDGATabBar
  Color? backgroundColor,               // default colors.backgrounds.white
  bool primary = true,                  // SafeArea on top
  bool excludeHeaderSemantics = false,
  SystemUiOverlayStyle? systemOverlayStyle,
  bool automaticallyImplyActions = true, // false: no implied end-drawer button
  bool useDefaultSemanticsOrder = true,  // false: flexibleSpace children's sort keys decide
})

SDGAAppBar.main({
  Key? key, Widget? title,              // displayExtraSmallSemiBold, aligned to start
  List<Widget>? actions, Widget? flexibleSpace, PreferredSizeWidget? bottom,
  Color? backgroundColor, bool primary = true,
  bool excludeHeaderSemantics = false, SystemUiOverlayStyle? systemOverlayStyle,
  bool automaticallyImplyActions = true, bool useDefaultSemanticsOrder = true,
})   // no leading, leadingWidth or subtitle; automaticallyImplyLeading is false
```

**Implied leading** (default constructor, `leading == null`, `automaticallyImplyLeading: true`):
- If the scaffold has a `drawer`, you get a `menu01` icon that calls `Scaffold.of(context).openDrawer()`.
- Otherwise, if the route can pop, you get `arrowLeft01` (which sdga_icons mirrors to point right in RTL), or `cancel01` for a `fullscreenDialog`, which calls `Navigator.maybePop`.

If `actions` is null or empty and the scaffold has an `endDrawer`, a menu button that opens the end drawer is added (both constructors). Pass `automaticallyImplyActions: false` to keep the actions empty, e.g. when the end drawer opens from elsewhere.

By default the screen reader reads `flexibleSpace` after the toolbar. With `useDefaultSemanticsOrder: false` the app bar sets no `OrdinalSortKey`s, so you order its children yourself with `Semantics(sortKey: ...)`.

```dart
SDGAScaffold(
  appBar: SDGAAppBar(
    title: const Text('Settings'),
    subtitle: const Text('Account'),
    actions: [
      SDGAAppBarAction.icon(
        icon: const Icon(SDGAIconsStroke.search01),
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
- `bottom` must be a `PreferredSizeWidget`. `SDGATabBar` qualifies, with preferred heights 36, 44 and 52 for small, medium and large (taller at very large text sizes: `SDGAScaffold` makes room for that, §6).
- If `systemOverlayStyle` is null, `AppBarTheme.systemOverlayStyle` is used; otherwise the status-bar color and icon brightness are derived from the effective `backgroundColor`, so a dark bar gets light icons automatically.
- Title and subtitle text scaling is clamped to 1.34.
- There is no sliver app bar. Icon actions use `SDGAAppBarAction.icon(icon: ...)`.

#### DGA usage
The DGA's Navigation Header page is written for the web header (logo, navigation links, actions). On mobile it maps to `SDGAAppBar` for the title and actions, with the navigation links moved into `SDGADrawer` or `SDGANavigationBar`.
- Use the bar as shipped: don't override `backgroundColor`, height or border to restyle it (DGA checklist #29). Use `SDGAAppBar.main` on top-level screens and the default constructor on screens reached from them.
- Don't put a row of navigation links in the app bar. On small screens, move them into the drawer or navigation bar, and keep the bar usable at every width and orientation (DGA checklist #29); on wide screens a drawer is still the place for them.
- Give the screen a title that names where the user is. It is the mobile equivalent of the header's "selected" navigation item.
- An action that opens an external site must carry the external-link icon (DGA checklist #29).
- Keyboard and screen readers: every action needs a label (`tooltip:` on icon actions; text actions are self-labeling) and must be reachable by Tab with a visible focus ring, which `SDGAAppBarAction` already provides. Keep the title as header semantics (`excludeHeaderSemantics: false`, the default). A "skip to content" link is web-only; Flutter's focus traversal starts at the app bar and the body is reached directly by screen readers.
- Check contrast if you set a custom `backgroundColor` ([design-guidelines.md §2](design-guidelines.md#2-contrast-and-accessible-color-pairs)).

## 3. SDGAAppBarAction

```dart
const SDGAAppBarAction({Key? key, required Widget child, VoidCallback? onPressed, String? tooltip})
// renders SDGAButton(style: transparent, size: small, child: child)
const SDGAAppBarAction.icon({Key? key, required Widget icon, VoidCallback? onPressed, String? tooltip, SDGABadge? badge, String? badgeLabel})
// renders SDGAButton.icon(style: secondary, size: medium, icon: icon, badge: badge, badgeLabel: badgeLabel)
```
- `badge` / `badgeLabel` (since 2.0.0): an unread count or dot on the icon, e.g. the notifications bell. The tooltip, button and badge are one screen-reader node: "الإشعارات، 3 غير مقروءة". See [actions-and-display.md §2 Badge](actions-and-display.md#badge).

```dart
SDGAAppBarAction.icon(
  icon: const Icon(SDGAIconsStroke.notification01),
  tooltip: 'الإشعارات',
  badge: unread > 0 ? SDGABadge(count: unread) : null,
  onPressed: _openNotifications,
)
```
- `onPressed: null` shows the action disabled.
- The `tooltip` is the button's screen-reader name, with or without a badge (since 2.0.3): don't add a `Semantics` label or a `MergeSemantics` around the action.
- `tooltip` wraps the button in `SDGATooltip(inverted: true, semanticMessage: tooltip, body: Text(tooltip))`. The default trigger is a **long press**, and the tooltip also shows on mouse hover.
- Use it in `SDGAAppBar.leading` and `actions`, or anywhere you want the same look.

```dart
SDGAAppBarAction(child: const Text('Skip'), onPressed: () {})
```

#### DGA usage
- DGA "Icon Only" header action → `SDGAAppBarAction.icon`. Use it only for familiar actions (search, notifications, settings, menu) and always pass `tooltip:`, which is also the screen-reader label.
- DGA "Text only" → `SDGAAppBarAction(child: Text(...))`, for actions whose meaning is already clear from a short word (Skip, Done).
- The DGA "Inline" (icon and text side by side) and "Top" (icon above text) action variants are not exposed by the package.
- States: Default, Pressed, Focused and Disabled come from the underlying `SDGAButton`; Hovered appears with a mouse. Disable an action that can't run right now with `onPressed: null` instead of hiding it, so the layout doesn't jump.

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
Inside `Scaffold.drawer`/`endDrawer` the drawer is announced as a dialog. The drawer stretches to the full height, puts the items in a `SingleChildScrollView` with 16px padding, and uses a bottom padding of `max(80, keyboard inset)`. Pass it to `SDGAScaffold.drawer` or `endDrawer`.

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

### SDGADrawerItem (link, expandable, divider, title)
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
const SDGADrawerItem.title({Key? key, required String label})   // since 2.0.3: small heading above a few links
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
      leading: const Icon(SDGAIconsStroke.home01),
      selected: page == 0,
      onTap: () => onSelect(0),
    ),
    const SDGADrawerItem.divider(),
    SDGADrawerItem.expandable(
      label: 'Services',
      leading: const Icon(SDGAIconsStroke.listView),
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
- Toggling `onColor` at runtime restyles every item, including `const` ones such as `const SDGADrawerItem.divider()`.
- Without a header, the drawer adds the status-bar inset (`viewPadding.top`) above its items itself; with a header, `SDGADrawerHeader` does.
- Tapping an item does not close the drawer. Call `Scaffold.of(ctx).closeDrawer()` or `Navigator.pop(ctx)` with a context that is inside the scaffold.

#### DGA usage
- DGA "Link" item → `SDGADrawerItem` (goes straight to a page); DGA "Parent (link with dropdown)" → `SDGADrawerItem.expandable` with `SDGADrawerSubItem` children. A parent only groups its children and is not itself a destination, so don't give it its own page.
- Mark the current page with `selected: true` on exactly one item or sub-item (DGA checklist #44). Close the drawer after a selection, as described in the gotchas.
- Disable a destination that is temporarily unavailable (`onTap: null` on a link, `enabled: false` on an expandable) rather than removing it, so the menu keeps its shape.
- Group and label (DGA checklist #49): put related pages under one expandable parent, or list them under an `SDGADrawerItem.title(label: ...)` (since 2.0.3; announced as a heading) when they should always show; separate unrelated groups with `SDGADrawerItem.divider()` (before the next title), and keep labels short and specific; a `leading` icon helps users recognize the section. Keep nesting to one level, which is all the package supports.
- Use `trailing` for a status or count (for example `SDGATag.status`); for an item that opens an external site, use the external-link icon as `trailing` (DGA checklist #29).
- Focus: items are reachable with Tab and show a focus ring. The DGA also asks for arrow-key movement, moving focus into a sub-menu when it opens and an "expanded/collapsed" state announced to screen readers; these are not exposed by the package.
- Keep `onColor` and `overlay` backgrounds readable: don't put extra colored content inside the drawer that breaks text contrast ([design-guidelines.md §2](design-guidelines.md#2-contrast-and-accessible-color-pairs)).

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
        icon: Icon(d.icon),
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
- The bar has a fixed height, so item titles stay on one line: a plain `Text` gets `maxLines: 1` with an ellipsis and is **not** enlarged by the text scale (as in `BottomNavigationBar`). Keep titles to one short word; long Arabic titles get cut off.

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
              SDGATab(text: 'Open', icon: Icon(SDGAIconsStroke.home06)),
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
- **`controller.length` must equal `tabs.length`.** A mismatch is reported in debug right after build (the same check and message as Material's `TabBar`); in release it is unchecked. When tabs are added conditionally, create a new controller.
- A null `controller` uses the enclosing `DefaultTabController`; with neither, it throws "No TabController for SDGATabBar" in debug.
- A horizontal bar takes `constraints.biggest` as its width, so it needs a **bounded width**. Inside a `Row`, wrap it in `Expanded`; never put it in a horizontal scroll view.
- **Large text** (since 2.0.3): the labels aren't cut. The bar grows past its `preferredSize` when the text needs it, and `SDGAScaffold` gives the app bar the extra height. In a plain `Scaffold` or a `SliverAppBar`, reserve it yourself: `bottom: PreferredSize(preferredSize: Size.fromHeight(tabBar.preferredHeightFor(context)), child: tabBar)`; without it the bar keeps its height and the labels shrink to fit. Don't clamp the text scale around the bar.
- `preferredSize` is the same for vertical bars. Only use a horizontal bar as `SDGAAppBar.bottom`.

#### DGA usage
- Use tabs to switch between related categories of content on the same screen without navigating away. For 2 to 4 options a content switcher (`SDGAContentSwitcher`) is the lighter choice; for moving between app sections use `SDGANavigationBar` or `SDGADrawer` (§1).
- DGA "Horizontal tablist" → `direction: Axis.horizontal` (the default); "Vertical tablist" → `direction: Axis.vertical`, for wide layouts with a side column. Horizontal tabs must not scroll or wrap; let the bar move extra tabs into its "more" button, which is the DGA's overflow pattern.
- Keep tab titles short and parallel (all nouns); the icon is optional and only supports the title.
- States: Selected/Unselected follow the `TabController`; Disabled is `SDGATab(enabled: false)`; Hovered and Focused are drawn by the bar (DGA checklist #25). Keep a disabled tab visible rather than removing it, so the order of the others stays stable.
- Always pair the bar with exactly one panel per tab (`TabBarView` or an `IndexedStack` driven by the same controller); a tab that changes nothing is not a tab.
- Tabs are announced as selectable buttons with their selected state, and Tab moves focus between them. The DGA's arrow-key and Home/End navigation inside the tab list is not exposed by the package.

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
- There are no generics, no per-step state and no `SDGAStepperState`: just `SDGAStep(title:, description:)` and `currentStepIndex:`.
- `currentStepIndex` is clamped visually: a negative value shows every step as upcoming, and `steps.length` shows every step as completed. Keep it in `0..steps.length` yourself.
- The current or selected step scrolls itself into view inside the nearest `Scrollable`, both on first build and on change.
- Only the nearest scroll view along the stepper's `direction` scrolls. On first build it scrolls only when the step is out of view while the stepper's start is in view, so a stepper further down a page doesn't scroll the page when it opens (since 1.5.0; before, every enclosing scroll view scrolled, and a timeline lower on a page opened the page scrolled down).
- A vertical stepper wider than its steps keeps them at the start edge, right in RTL (since 1.5.0; before, they stayed at the left edge).
- A horizontal stepper in a width-constrained parent shows the debug overflow stripes. Wrap it in a horizontal `SingleChildScrollView`.
- In a vertical stepper, long titles and descriptions wrap onto more lines instead of overflowing.
- `SDGAStepperStyle.dot` draws the completed tick centered in the 16px dot (also in RTL).
- Adding or removing steps while mounted is safe.

#### DGA usage
- Use a stepper to show progress through an ordered, multi-step process (a form split over several screens, a request wizard). Don't use it for views that can be visited in any order; use `SDGATabBar` for those.
- DGA "Horizontal steps" → `direction: Axis.horizontal`, for few steps with short titles on wide screens; "Vertical steps" → `direction: Axis.vertical`, which suits phones and steps with descriptions. Horizontal steps run start to end and mirror automatically in RTL.
- DGA step states map to `currentStepIndex`: steps before it are Completed, the step at it is Current, steps after it are Upcoming (DGA checklist #47). Advance it only when the step is actually done (validated), never on mere navigation.
- Give each step a short `title` (a noun such as "Documents"); use `description` for an optional line of detail.
- Make steps tappable (`onStepSelected`) only when going back to them really works. By default completed steps can be revisited and upcoming ones can't; keep it that way unless the steps are independent. Non-tappable steps are not focusable, which is what the DGA asks for.
- Screen readers: the current step is read as "Step 2 of 3" (`SDGALocalizations.stepSemanticLabel`, "الخطوة 2 من 3" in Arabic) before its title and description, and it is a live region, like `SDGARadialStepper`: when `currentStepIndex` changes, the new step is announced (since 2.0.0). Nothing is announced while the step stays the same, so a read-only vertical stepper used as a request timeline is quiet. Don't add your own live region or "Step 2 of 3" text for the stepper, or it's announced twice. The state of the other steps (completed, upcoming) is not announced.

## 8. SDGAMenu

```dart
const SDGAMenu({
  Key? key,
  SDGAMenuController? controller,     // otherwise an internal one, passed to builder
  FocusNode? childFocusNode,          // the anchor's focus node, for keyboard traversal
  Offset? alignmentOffset,            // default Offset.zero
  AlignmentGeometry? alignment,       // default AlignmentDirectional.bottomStart; mirrored in RTL
  bool consumeOutsideTap = false,
  VoidCallback? onOpen, VoidCallback? onClose,
  BoxConstraints constraints = const BoxConstraints(minWidth: 240), // .builder: 240 wide unless width is tight
  Decoration? decoration,             // default: white, radiusMedium, shadow2XL, neutral border
  String? semanticLabel,              // screen-reader name of the open menu (since 2.0.0)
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
The anchor is `builder(context, controller, child)`, or `child` when no builder is given; it is rebuilt on open, so `controller.isOpen` is current inside `builder`. The menu is shown in an `OverlayPortal` and positioned under the anchor, flipping above it or clamping when it does not fit, and respecting keyboard and safe-area insets. A tap outside closes it, as does Escape when focus is in the menu. If the anchor moves or an ancestor scrolls, the menu repositions, and it closes when the anchor leaves the viewport. An empty `buildItems` result, or `itemCount == 0`, shows nothing.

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
      leading: const Icon(SDGAIconsStroke.edit02),
      label: const Text('Rename'),
      onTap: () { controller.close(); rename(); },
    ),
    const SDGAMenuItem.divider(),
    const SDGAMenuItem(label: Text('Delete')),          // no onTap, so disabled
  ],
  builder: (context, controller, child) => SDGAButton.icon(
    style: SDGAButtonStyle.subtle,
    icon: const Icon(SDGAIconsStroke.moreHorizontalCircle01),
    onPressed: controller.toggle,
  ),
)
```

**Gotchas**
- **Items do not close the menu.** Call `controller.close()` in `onTap`.
- An item with only `onLongPress` and no `onTap` is disabled.
- **Width:** the default constructor sizes to its widest item within `constraints`. `SDGAMenu.builder` can't measure lazy items, so it is 240px wide (clamped to `constraints`) unless `constraints` has a tight width, e.g. `const BoxConstraints.tightFor(width: 280)`. Cap long lists with `maxHeight`.
- **RTL:** like `MenuAnchor`, the menu is mirrored: in RTL its top-right corner sits on the alignment point and it grows toward the start side. The default `AlignmentDirectional.bottomStart` therefore opens under the anchor in both directions. Fine-tune with `alignmentOffset`.
- **Web:** `open(position:)`, `alignment` and `alignmentOffset` are honored. Only when none is given does the menu prefer to open above the anchor if it fits.
- A `GlobalKey<...>` cannot reach the menu state. Use `SDGAMenuController`. `open` and `toggle` assert that the menu is mounted; `close()` is a no-op when detached.

#### DGA usage
- Use a menu for a short list of actions or options shown on a temporary surface, opened from a button (overflow "more", a sort control, a row's actions). For app-level navigation use `SDGADrawer` or `SDGANavigationBar` instead.
- Group related items under `SDGAMenuItem.groupTitle` and separate groups with `SDGAMenuItem.divider()` (DGA checklist #49).
- DGA trailing-element variants all go in `trailing`: "Text" → a `Text` (for example a shortcut or value), "Tag" → `SDGATag`, "Switch" → `SDGASwitch`, "Icon" → an `Icon`, "Button" → an `SDGAButton`, "None" → no `trailing`. A `leading` icon is optional and should represent the item's function or category.
- When the trailing control does something different from the item's `onTap` (a switch or button), set `excludeTrailingFocus: false` so keyboard users can reach it.
- States: Default, Hovered, Pressed and Focused are drawn by the item, and Disabled is `onTap: null` (DGA checklist #16). Show an unavailable action as disabled rather than hiding it. The DGA "Selected" state has no visual in the package: `selected:` only sets semantics.
- Keep item labels short, start actions with a verb ("Rename", "Download PDF"), and add the external-link icon as `trailing` on items that leave the app.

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
  bool? showOnFocus,               // show while the child has keyboard focus; Escape hides it; null: TooltipThemeData.showOnFocus, then false (since 2.0.0)
  TooltipTriggerMode triggerMode = TooltipTriggerMode.longPress, // longPress | tap | manual
  bool enableFeedback = true,
  TooltipTriggeredCallback? onTriggered,
  BoxConstraints? constraints,     // bubble size (padding in, beak out); null = max 240 wide
  bool ignorePointer = false,      // true: taps pass through the bubble
  TooltipPositionDelegate? positionDelegate, // Flutter's type; null = preferredPosition + fallback
  required Widget body,            // textExtraSmallRegular
  required Widget child,
})
enum SDGATooltipPosition { left, right, top, bottom }   // physical sides, not mirrored in RTL

static bool SDGATooltip.dismissAllToolTips();
class SDGATooltipState { bool ensureTooltipVisible(); }  // reach it with GlobalKey<SDGATooltipState>
```
The tooltip is at most 240px wide, and its text wraps. If the preferred side does not fit, it falls back to the best side. Mouse hover always shows it, even in `manual` mode. It respects `TooltipVisibility`. **Escape** dismisses every open tooltip, and the key press is consumed, so it doesn't also reach the focused widget or close the enclosing dialog/route (WCAG 1.4.13).

```dart
final _tip = GlobalKey<SDGATooltipState>();
SDGATooltip(
  key: _tip,
  triggerMode: TooltipTriggerMode.tap,
  inverted: true,
  title: const Text('National ID'),
  body: const Text('10 digits, starting with 1 or 2.'),
  semanticMessage: 'National ID: 10 digits, starting with 1 or 2.',
  child: const Icon(SDGAIconsStroke.informationCircle),
)
// programmatically: _tip.currentState?.ensureTooltipVisible();
```

`positionDelegate` receives Flutter's `TooltipPositionContext` (`target` = center of the child, `targetSize`, `tooltipSize` = bubble without beak, `verticalOffset` = half the child height plus 6 when `showBeak`, `preferBelow` = false only for `top`, `overlaySize`) and returns the top-left of the **bubble**. The beak is drawn on the side facing the target. There is no automatic fallback with a delegate.

```dart
SDGATooltip(
  body: const Text('Saved to drafts'),
  constraints: const BoxConstraints(maxWidth: 320),
  ignorePointer: true,
  positionDelegate: (TooltipPositionContext c) => Offset(
    c.target.dx + c.targetSize.width / 2 + 6, // to the right of the child, room for the beak
    c.target.dy - c.tooltipSize.height / 2,
  ),
  child: const Icon(SDGAIconsStroke.informationCircle),
)
```

**Gotchas**
- `triggerMode` (default `longPress`) and `enableFeedback` (default `true`) do **not** read `TooltipThemeData`. Set them on each tooltip.
- Long press is the default, so a tooltip wrapping a button does not interfere with taps. Use `tap` mode only for non-interactive children.
- `ensureTooltipVisible` keeps the tooltip open until the user taps elsewhere, presses Escape, or `dismissAllToolTips()` is called.
- `left` and `right` are physical sides. In RTL, pick the side yourself (or compute it in a `positionDelegate`).
- With `ignorePointer: true`, hovering the bubble doesn't keep it open.

#### DGA usage
- Use a tooltip for short, supplementary help about a control or icon (what an icon button does, the format a field expects). Never put information the user needs to finish a task only in a tooltip; show it as helper text or an inline alert instead.
- DGA "Default" (light bubble) → `inverted: false`; "Inverted" (dark bubble) → `inverted: true`.
- DGA placement Top/Bottom/Left/Right → `preferredPosition: SDGATooltipPosition.top/.bottom/.left/.right`; the beak (`showBeak: true`) points at the trigger (DGA checklist #33). The DGA's start/center/end alignment along that side is not exposed as a parameter: the bubble is centered on the child, and other alignments need a `positionDelegate`. Because `left`/`right` are physical, choose them per text direction in RTL.
- Content: an optional `title` (a few words), then a `body` of one or two short sentences. Keep it within the 240px default width; long text means the content belongs on the screen, not in a tooltip.
- Place it where it doesn't hide the control it describes or other controls the user needs next.
- Interactive content (links, buttons) does not belong in a tooltip; use a dialog or modal instead.
- Accessibility: always set `semanticMessage` (the screen-reader text). The tooltip already dismisses on Escape and stays open while hovered. Showing on keyboard focus, which the DGA asks for, is not exposed by the package; for keyboard users, make sure the same help is available elsewhere (helper text or the control's own label). On touch, avoid relying on auto-hide for longer text: use `TooltipTriggerMode.tap` on non-interactive children, or a longer `showDuration`.
- Keep the bubble's text size as shipped and the contrast as shipped; don't override the background color ([design-guidelines.md §2](design-guidelines.md#2-contrast-and-accessible-color-pairs)).

## 10. Recipe: app shell

`SDGAScaffold` (lib/src/widgets/others/sdga_scaffold.dart) is a `StatelessWidget` that builds a Material `Scaffold` with `backgroundColor` defaulting to `colors.backgrounds.white` and `drawerScrimColor` fixed to `SDGAColors.blackAlpha.alpha30`. Its constructor mirrors `Scaffold`: `appBar`, `body`, `floatingActionButton`, `floatingActionButtonLocation`, `floatingActionButtonAnimator`, `persistentFooterButtons`, `persistentFooterAlignment = AlignmentDirectional.centerEnd`, `drawer`, `onDrawerChanged`, `endDrawer`, `onEndDrawerChanged`, `bottomNavigationBar`, `bottomSheet`, `backgroundColor`, `resizeToAvoidBottomInset`, `primary = true`, `drawerDragStartBehavior = DragStartBehavior.start`, `extendBody = false`, `extendBodyBehindAppBar = false`, `drawerEdgeDragWidth`, `drawerEnableOpenDragGesture = true`, `endDrawerEnableOpenDragGesture = true` and `restorationId`.

**Reaching the scaffold:** a `GlobalKey<ScaffoldState>` passed as `SDGAScaffold(key: ...)` is forwarded to the inner `Scaffold`, so `_scaffoldKey.currentState?.openDrawer()` works (any other key type stays on `SDGAScaffold`). Without a key, use `Scaffold.of(context)` from a context **below** it: inside the drawer's own `build`, through a `Builder`, or from `SDGADrawerHeader.onClosePressed(context)`.

```dart
import 'package:material_ui/material_ui.dart';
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
            icon: const Icon(SDGAIconsStroke.notification01),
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
              icon: Icon(_icons[i]),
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
  final List<IconData> icons;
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
            leading: Icon(icons[i]),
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
- **Landing-page title (`SDGAAppBar.main`) with a drawer:** `.main` has no leading, so put the menu button in `actions`. Either give the scaffold a `GlobalKey<ScaffoldState>` and call `_scaffoldKey.currentState?.openDrawer()`, or wrap the button in a `Builder`: `Builder(builder: (c) => SDGAAppBarAction.icon(icon: const Icon(SDGAIconsStroke.menu01), onPressed: () => Scaffold.of(c).openDrawer()))`.
- **Drawer without a header:** just omit `header`; the drawer keeps the first item out of the status bar itself.
- **Tabs under the title:** add `bottom: SDGATabBar(controller: ..., tabs: ...)` to the app bar, and keep the controller length equal to the number of tabs (§6).
- **RTL apps:** wrap the app in `Directionality(textDirection: TextDirection.rtl)`, or use an Arabic locale. The drawer slides in from the right. Indicators drawn with `BorderDirectional`, as on drawer items and tabs, mirror automatically, and so do menus with the default alignment (§8). Tooltip `left`/`right` sides do not (§9).

## 11. Cross-cutting gotchas

- **Constness:** `SDGAAppBar`, `SDGANavigationBar` and `SDGAStep` constructors are **not** `const`. `SDGATab`, `SDGANavigationBarItem`, `SDGADrawerItem`, `SDGAMenuItem`, `SDGATooltip`, `SDGAStepper`, `SDGARadialStepper` and `SDGATabBar` are.
- **Labels:** drawer items take a `String label`. Menu items, tabs (`child`) and navigation bar items (`title`) take widgets, while `SDGATab` also accepts `text`.
- **Disabled state** is implied by a null callback on `SDGADrawerItem`, `SDGADrawerSubItem`, `SDGAMenuItem`, `SDGANavigationBarItem` and `SDGAAppBarAction`. `SDGATab` and `SDGADrawerItem.expandable` use an explicit `enabled` flag.
- **Text and icon styles** are applied through `DefaultTextStyle` and `IconTheme`. Do not hard-code text styles in labels unless you need to override them.
- **Keep controllers in State** and dispose them (`TabController`), or create them once (`SDGAMenuController`); never create one inside `build`.

## 12. SDGARadialStepper

**Use for** showing progress through a known number of ordered steps in little space: a ring split into `stepCount` equal parts with the step count ("2 of 4") in the middle and, optionally, the current step's title, description and the previous and next steps beside it. This is DGA's "Radial Stepper". With no `title`, `description`, `previousStep` or `nextStep` it is the ring alone, DGA's compact "Circular Stepper". It is display-only (no taps, no focus); you drive it with `currentStepIndex`.

```dart
const SDGARadialStepper({
  Key? key,
  required int currentStepIndex,       // 0-based, like SDGAStepper; 0 <= index < stepCount (asserted)
  required int stepCount,              // > 0 (asserted)
  Widget? title,                       // the current step's name, usually a Text
  Widget? description,                 // a short line about the current step
  Widget? previousStep,                // e.g. Text('السابق: العنوان')
  Widget? nextStep,                    // e.g. Text('التالي: المراجعة')
  SDGARadialStepperSize size = SDGARadialStepperSize.medium,   // 64px ring
  SDGAWidgetStyle style = SDGAWidgetStyle.brand,
  bool showStepCount = true,           // the "2 of 4" text in the ring
  SDGAStepCountFormatter? stepCountFormatter,   // default: SDGARadialStepper.defaultStepCountFormatter
  String? semanticsLabel,              // default "Step 2 of 4" / "الخطوة 2 من 4"
})

typedef SDGAStepCountFormatter = String Function(BuildContext context, int step, int stepCount);  // step is 1-based

enum SDGARadialStepperSize {   // .diameter / .strokeWidth, logical px
  extraSmall,   // 40 / 2.5
  small,        // 48 / 3
  medium,       // 64 / 4  (default)
  large,        // 80 / 7
  extraLarge,   // 120 / 10
}
```

| Param | Notes |
|---|---|
| `currentStepIndex` | The finished steps and the current step are filled, so step 1 of 4 shows a quarter and the last step a full ring. Out-of-range values throw an assertion in debug; there is no clamping. |
| `title`, `description`, `previousStep`, `nextStep` | Any widget. They stack in a column beside the ring in the order previous, title, description, next (8px after the ring, 4px apart). The package styles them through `DefaultTextStyle`: title in the size's SemiBold style and `steppers.textPrimary`, description in `steppers.textSecondary`, previous/next in `steppers.textTertiary`. Pass `null` to leave a line out (for example no `previousStep` on step 1). |
| `style` | `brand` (primary arc, the default), `neutral` (black arc, `backgrounds.black`) or `onColor` (white arc and text on a colored surface such as `backgrounds.primary` or `saFlag`). |
| `size` | Sets the ring and all text styles together: the count is `textSmallBold` at `medium`, `textLargeBold` at `large`, `displayExtraSmallBold` at `extraLarge`, and scaled-down 8.75/10.5px bold at `extraSmall`/`small`. |
| `showStepCount` | `false` hides the "2 of 4" text but screen readers still hear the step. |
| `stepCountFormatter` | Builds the ring text from the 1-based `step` and `stepCount`. The text is one line and scales down to fit the ring, so keep it short. |
| `semanticsLabel` | Replaces the spoken step announcement (not the visible count). |

**Step count text.** `SDGARadialStepper.defaultStepCountFormatter` (a public static) returns `SDGALocalizations.of(context).stepCount(step, stepCount)`: `'$step of $stepCount'`, or `'$step من $stepCount'` when the locale's language is Arabic. It uses Western digits, like the rest of the package. The language comes from the `Localizations` locale, not from `Directionality`, so an RTL `Directionality` alone still gives English text. To change the text app-wide (another language, Arabic-Indic digits), override `stepCount` in an `SDGALocalizations` subclass ([foundations.md §2.3](foundations.md#23-rtl--arabic)); for one stepper, pass a formatter:

```dart
SDGARadialStepper(
  currentStepIndex: 1,
  stepCount: 4,
  stepCountFormatter: (context, step, count) => '$step/$count',
)
```

**Example** (full radial stepper, Arabic):
```dart
SDGARadialStepper(
  currentStepIndex: _current,                     // 0-based, kept in your State
  stepCount: 4,
  title: const Text('الدفع'),
  description: const Text('سداد رسوم الخدمة'),
  previousStep: const Text('السابق: العنوان'),
  nextStep: const Text('التالي: المراجعة'),
)

// Compact circular stepper: the ring and "2 من 4" only.
const SDGARadialStepper(currentStepIndex: 1, stepCount: 4, size: SDGARadialStepperSize.small)
```

**Gotchas**
- **Controlled:** it keeps no state. Change `currentStepIndex` (and the step texts) in `setState`; the Back/Next buttons are yours (for example two `SDGAButton`s below or beside it).
- **Direction:** the ring starts at 12 o'clock and fills counter-clockwise, toward the text, as in DGA. In RTL the whole widget mirrors: the ring sits on the right and fills clockwise.
- **Layout:** it is a `Row(mainAxisSize: min)` with the text in a `Flexible`, so long text wraps inside a bounded width; the text column keeps 16px of end padding (DGA's text frame). It works under `IntrinsicHeight` and in `SliverFillRemaining(hasScrollBody: false)`, and stays inside a phone width at 2x text scale.
- **Animation:** step changes animate over 300ms (`Curves.easeInOut`); with `MediaQuery.disableAnimations` the ring jumps. The first build shows the target value, not an animation from 0.
- **Semantics:** the whole stepper is one merged node. Its label is the step announcement ("Step 2 of 4", or `semanticsLabel`) followed by the text lines in order, for example "Step 2 of 4, Previous: Address, Payment, Pay the service fee, Next: Review". The ring and the visible count are excluded, and no progress `value` is exposed. The node is a live region, so screen readers announce the new step when `currentStepIndex` changes.
- **Colors:** the track and the on-color text come from `SDGAColorScheme.radialSteppers` (see foundations.md); the arc and the other text use `backgrounds`, `texts` and `steppers` tokens.
- It is built on the same internal ring as `SDGACircularProgressBar` (a `CircularProgressIndicator`), but exposes none of its parameters. For a percentage rather than a step count, use `SDGACircularProgressBar`.

#### DGA usage
- Use the radial stepper to show where the user is in an ordered multi-step process when a full `SDGAStepper` doesn't fit, typically on phones or with many steps. When there is room and seeing every step helps, prefer `SDGAStepper`. For percentage progress (uploads, loading), use `SDGACircularProgressBar` or `SDGAProgressBar`.
- DGA variants: "Primary" → `style: SDGAWidgetStyle.brand`; "Neutral" → `SDGAWidgetStyle.neutral`, when the stepper should blend in. On a brand or colored background use `SDGAWidgetStyle.onColor`.
- DGA anatomy maps to the parameters: the ring with the "1 of 4" current-step indicator, `title`, `description`, `nextStep`, and `previousStep` (shown from the second step onwards, so pass `null` on step 1). Leave all four out for the compact circular stepper.
- Keep the title a short noun for the step; use the description for what the user has to do in this step. Write the previous/next labels as "Previous: <step>" / "Next: <step>" ("السابق: …" / "التالي: …").
- Pick the size to fit the screen (DGA: adapt the indicator to the screen width): `small` or `medium` on phones, `large`/`extraLarge` only where the stepper is the page's main progress element.
- Advance `currentStepIndex` only when the step is actually complete (validated), as with `SDGAStepper`.
- Accessibility: DGA asks for a progress role with the current and total steps, and for the step title and next step to be read with it. The widget covers this with one merged label ("Step 2 of 4" plus the step texts); it does not expose a progress value. The step is always available as text, not only as the ring's fill.
- DGA asks that step changes be announced (`aria-live="polite"`). The stepper is a live region, so this happens automatically; don't announce it again yourself. The stepper is not focusable or interactive, which matches DGA's keyboard guidance for non-interactive steps; the Back/Next buttons provide the keyboard path.
