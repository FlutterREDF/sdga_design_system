import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// This class represents a single tab item that can be displayed in [SDGANavigationBar].
class SDGANavigationBarItem {
  /// Creates an item to be used with [SDGANavigationBar].
  const SDGANavigationBarItem({
    required this.title,
    required this.icon,
    this.badge,
    this.onPressed,
    this.selected = false,
  });

  /// The title of this bar item.
  ///
  /// Typically a [Text] widget.
  ///
  /// The bar has a fixed height, so the title is kept on one line: it defaults
  /// to [Text.maxLines] 1 with an ellipsis, and it is not scaled up by the
  /// text scaler (like [BottomNavigationBar]'s labels).
  ///
  /// {@macro sdga.text_style}
  final Widget title;

  /// The icon to be displayed above the title.
  ///
  /// Typically an [Icon] widget
  ///
  /// {@macro sdga.icon_style}
  final Widget icon;

  /// The badge widget to be displayed on top right of the icon.
  ///
  /// Typically a [SDGABadge] widget for notification counts and indicators.
  final Widget? badge;

  /// Called when the tab is tapped.
  ///
  /// If this callback is null, then the tab will be disabled.
  final VoidCallback? onPressed;

  /// Whether this tab is selected or not.
  final bool selected;
}

/// A widget that implements a navigation bar with selectable items.
///
/// This widget provides a standard bottom navigation bar that displays a list of
/// [SDGANavigationBarItem]s. Each item can show a title, icon, and optional badge.
///
/// ```dart
/// SDGANavigationBar(
///   items: [
///     SDGANavigationBarItem(
///       title: Text('Home'),
///       icon: Icon(SDGAIconsStroke.home01),
///     ),
///     SDGANavigationBarItem(
///       title: Text('Profile'),
///       icon: Icon(SDGAIconsStroke.user),
///     ),
///   ],
/// )
/// ```
class SDGANavigationBar extends StatelessWidget {
  /// Creates a navigation bar.
  ///
  /// The [items] argument must not be empty and cannot have more than one
  /// selected item at a time.
  SDGANavigationBar({super.key, required this.items, this.onColor = false})
    : assert(items.isNotEmpty, "You need to have at least 1 item"),
      assert(
        items.where((i) => i.selected).length <= 1,
        "Only 1 item can be selected at a time",
      );

  /// The list of items to display in the navigation bar.
  ///
  /// Must contain at least one item. Typically contains two or more items.
  final List<SDGANavigationBarItem> items;

  /// Whether the navigation bar should use a darker background color.
  ///
  /// If true, the navigation bar will use a darker background color suitable
  /// for displaying on colored backgrounds. Defaults to false.
  final bool onColor;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: onColor ? colors.backgrounds.primary : colors.backgrounds.white,
        border: Border(
          top: BorderSide(
            color: onColor
                ? colors.backgrounds.primary
                : colors.borders.neutralSecondary,
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: SDGANumbers.spacingSM,
          right: SDGANumbers.spacingSM,
          bottom: max(
            MediaQuery.viewPaddingOf(context).bottom,
            SDGANumbers.spacingXL,
          ),
        ),
        child: SizedBox(
          height: 70,
          width: double.infinity,
          child: Row(
            children: items
                .map((item) => Expanded(child: _buildItem(context, item)))
                .toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildItem(BuildContext context, SDGANavigationBarItem item) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final BorderSide side = BorderSide(
      color: onColor ? colors.borders.backgroundWhite : colors.borders.primary,
      strokeAlign: 0,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        return SDGAAction(
          onTap: item.onPressed,
          selected: item.selected,
          textStyle: const WidgetStatePropertyAll(
            SDGATextStyles.textExtraSmallMedium,
          ),
          textColor: WidgetStateColor.resolveWith(
            (states) => SDGAUtils.resolveWidgetState(
              states,
              fallback: onColor
                  ? colors.alphas.white70
                  : colors.links.iconNeutralVisited,
              hovered: onColor
                  ? colors.links.iconOnColorHovered
                  // The resting color is the visited one, which hovered links
                  // share, so a hovered item is a step further.
                  : colors.links.iconNeutralPressed,
              disabled: onColor
                  ? colors.links.iconOnColorDisabled
                  : colors.isDark
                  ? SDGAColors.neutral.shade500
                  : SDGAColors.neutral.shade400,
              selected: onColor ? colors.icons.onColor : colors.icons.primary,
              pressed: onColor
                  ? colors.links.iconOnColorPressed
                  : colors.icons.primary,
            ),
          ),
          border: WidgetStateProperty.resolveWith(
            (states) => SDGAUtils.resolveWidgetState(
              states,
              fallback: SDGAIndicatorBorder(
                padding: constraints.maxWidth / 2,
                border: BorderDirectional(top: side),
              ),
              selected: SDGAIndicatorBorder(
                border: BorderDirectional(top: side),
              ),
              pressed: SDGAIndicatorBorder(
                padding: constraints.maxWidth / 4,
                border: BorderDirectional(top: side),
              ),
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: SDGANumbers.spacingLG,
                    horizontal: SDGANumbers.spacingMD,
                  ),
                  child: Column(
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints.tightFor(
                          width: 24,
                          height: 24,
                        ),
                        child: item.icon,
                      ),
                      const SizedBox(height: SDGANumbers.spacingXS),
                      // The bar has a fixed height, so a label that wraps or
                      // scales up overflows it. Like BottomNavigationBar, keep
                      // it on one line and don't scale it.
                      MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.0,
                        child: DefaultTextStyle.merge(
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          child: item.title,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (item.badge != null)
                PositionedDirectional(
                  top: SDGANumbers.spacingMD,
                  start: SDGANumbers.spacingXS + constraints.maxWidth / 2,
                  // The icon doesn't grow with the text, so a badge that did
                  // would hide it.
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.34,
                    child: item.badge!,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
