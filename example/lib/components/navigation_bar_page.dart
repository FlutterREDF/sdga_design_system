import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// Demo of [SDGANavigationBar] at the bottom of its own screen.
class NavigationBarPage extends BaseComponentsPage {
  const NavigationBarPage({super.key});

  @override
  State<NavigationBarPage> createState() => _NavigationBarPageState();
}

class _NavigationBarPageState
    extends BaseComponentsPageState<NavigationBarPage> {
  int _selectedIndex = 0;
  bool _showBadge = true;
  bool _onColor = false;
  bool _disabled = false;
  int _itemCount = 4;

  /// The index of the item "Disable" turns off.
  static const int _disabledIndex = 2;

  static const List<IconData> _icons = [
    SDGAIconsStroke.home01,
    SDGAIconsStroke.message01,
    SDGAIconsStroke.creditCard,
    SDGAIconsStroke.userCircle,
    SDGAIconsStroke.menu01,
  ];

  @override
  bool get wrapWithFill => false;

  String _title(int index) => [
    l10n.demoHome,
    l10n.demoMessages,
    l10n.demoPayments,
    l10n.profile,
    l10n.demoMore,
  ][index];

  @override
  Widget buildContent() {
    final colors = SDGAColorScheme.of(context);
    return PreviewFrame(
      child: Scaffold(
        backgroundColor: colors.backgrounds.body,
        appBar: SDGAAppBar(title: Text(_title(_selectedIndex))),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(SDGANumbers.spacingXL),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _icons[_selectedIndex],
                  size: 40,
                  color: colors.icons.primary,
                ),
                const SizedBox(height: SDGANumbers.spacingMD),
                Text(
                  l10n.navBarSelected(_title(_selectedIndex)),
                  textAlign: TextAlign.center,
                  style: SDGATextStyles.textMediumMedium.copyWith(
                    color: colors.texts.defaultColor,
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: SDGANavigationBar(
          onColor: _onColor,
          items: [
            for (var index = 0; index < _itemCount; index++)
              SDGANavigationBarItem(
                title: Text(_title(index)),
                icon: Icon(_icons[index]),
                selected: index == _selectedIndex,
                badge: _showBadge && index == 1
                    ? const SDGABadge(count: 3, color: SDGATagColor.error)
                    : null,
                onPressed: _disabled && index == _disabledIndex
                    ? null
                    : () => setState(() => _selectedIndex = index),
              ),
          ],
        ),
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildSelectionProperty(
        title: l10n.navBarItemCount,
        value: '$_itemCount',
        values: const [2, 3, 4, 5],
        getText: (count) => '$count',
        onSelected: (count) => setState(() {
          _itemCount = count;
          if (_selectedIndex >= count) _selectedIndex = count - 1;
        }),
      ),
      buildSelectionProperty(
        title: l10n.propSelected,
        value: _title(_selectedIndex),
        values: List.generate(_itemCount, (index) => index),
        getText: _title,
        onSelected: (index) => setState(() => _selectedIndex = index),
      ),
      buildSwitchProperty(
        title: l10n.propOnColor,
        value: _onColor,
        onChanged: (v) => setState(() => _onColor = v),
      ),
      buildSwitchProperty(
        title: l10n.navBarBadge,
        value: _showBadge,
        onChanged: (v) => setState(() => _showBadge = v),
      ),
      if (_itemCount > _disabledIndex)
        buildSwitchProperty(
          title: l10n.navBarDisableItem,
          value: _disabled,
          onChanged: (v) => setState(() {
            _disabled = v;
            if (v && _selectedIndex == _disabledIndex) _selectedIndex = 0;
          }),
        ),
    ];
  }
}
