import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// The app's navigation, built from [catalog]: the home item, then one
/// expandable group per [CatalogGroup].
///
/// Used as the drawer on narrow windows and as a permanent side bar on wide
/// ones.
class AppNavigation extends StatelessWidget {
  const AppNavigation({
    super.key,
    required this.current,
    required this.onSelected,
  });

  /// The page shown, or null on the home page.
  final CatalogEntry? current;

  /// Called with the tapped entry, or null for the home item.
  final ValueChanged<CatalogEntry?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SDGADrawer(
      items: [
        SDGADrawerItem(
          label: l10n.navHome,
          leading: const Icon(SDGAIconsStroke.home01),
          selected: current == null,
          onTap: () => onSelected(null),
        ),
        for (final group in CatalogGroup.values) ...[
          const SDGADrawerItem.divider(),
          SDGADrawerItem.expandable(
            // All groups start open: the list is the app's table of
            // contents.
            initiallyExpanded: true,
            label: group.title(l10n),
            leading: Icon(group.icon),
            items: [
              for (final entry in catalog.where((e) => e.group == group))
                SDGADrawerSubItem(
                  label: entry.title(l10n),
                  selected: entry == current,
                  onTap: () => onSelected(entry),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
