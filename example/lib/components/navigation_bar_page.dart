import 'package:example/example.dart';
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

class NavigationBarPage extends BaseComponentsPage {
  const NavigationBarPage({super.key});

  @override
  State<NavigationBarPage> createState() => _NavigationBarPageState();
}

class _NavigationBarPageState
    extends BaseComponentsPageState<NavigationBarPage> {
  int _selectedIndex = 0;
  bool _showBadge = false;
  bool _onColor = false;
  bool _disabled = false;
  int _itemCount = 4;

  @override
  bool get wrapWithFill => false;

  @override
  bool get placeContentAtBottom => true;

  @override
  Widget buildContent() {
    return SDGANavigationBar(
      onColor: _onColor,
      items: List.generate(_itemCount, (index) {
        final isSelected = index == _selectedIndex;
        final isDisabled = _disabled && index == 2; // Disable third item
        return SDGANavigationBarItem(
          title: Text(_getItemTitle(index)),
          icon: SDGAIcon(_getItemIcon(index)),
          selected: isSelected,
          badge: _showBadge && index == 1
              ? const SDGABadge(
                  count: 3,
                  color: SDGATagColor.error,
                )
              : null,
          onPressed: isDisabled
              ? null
              : () {
                  setState(() => _selectedIndex = index);
                },
        );
      }),
    );
  }

  String _getItemTitle(int index) {
    switch (index) {
      case 0:
        return 'Home';
      case 1:
        return 'Messages';
      case 2:
        return 'Profile';
      case 3:
        return 'Settings';
      case 4:
        return 'More';
      default:
        return 'Item $index';
    }
  }

  SDGAIconData _getItemIcon(int index) {
    switch (index) {
      case 0:
        return SDGAIconsStroke.home01;
      case 1:
        return SDGAIconsStroke.message01;
      case 2:
        return SDGAIconsStroke.userCircle;
      case 3:
        return SDGAIconsStroke.settings01;
      case 4:
        return SDGAIconsStroke.menu01;
      default:
        return SDGAIconsStroke.circleArrowRight01;
    }
  }

  @override
  List<Widget> buildProperties() {
    return [
      _buildOnColorProperty(),
      _buildShowBadgeProperty(),
      _buildDisabledProperty(),
      _buildItemCountProperty(),
      _buildSelectedIndexProperty(),
    ];
  }

  Widget _buildOnColorProperty() {
    return SDGASwitchListTile(
      value: _onColor,
      title: const Text('On Color'),
      onChanged: (value) => setState(() => _onColor = value),
    );
  }

  Widget _buildShowBadgeProperty() {
    return SDGASwitchListTile(
      value: _showBadge,
      title: const Text('Show Badge'),
      onChanged: (value) => setState(() => _showBadge = value),
    );
  }

  Widget _buildDisabledProperty() {
    return SDGASwitchListTile(
      value: _disabled,
      title: const Text('Disable Profile Item'),
      onChanged: (value) => setState(() => _disabled = value),
    );
  }

  Widget _buildItemCountProperty() {
    return buildSelectionProperty(
      title: 'Item Count',
      value: _itemCount.toString(),
      values: [2, 3, 4, 5],
      getText: (item) => item.toString(),
      onSelected: (item) => setState(() {
        _itemCount = item;
        if (_selectedIndex >= item) {
          _selectedIndex = item - 1;
        }
      }),
    );
  }

  Widget _buildSelectedIndexProperty() {
    return buildSelectionProperty(
      title: 'Selected Index',
      value: _selectedIndex.toString(),
      values: List.generate(_itemCount, (index) => index),
      getText: (item) => '$item (${_getItemTitle(item)})',
      onSelected: (item) => setState(() => _selectedIndex = item),
    );
  }
}
