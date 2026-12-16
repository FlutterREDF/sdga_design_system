import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// Demo of [SDGADrawer], shown in its own screen ([PreviewFrame] with a
/// [Scaffold]), independent of the app's navigation.
class DrawerPage extends BaseComponentsPage {
  const DrawerPage({super.key});

  @override
  State<DrawerPage> createState() => _DrawerPageState();
}

enum _Item { home, passports, licences, vehicles, payments, notifications }

class _DrawerPageState extends BaseComponentsPageState<DrawerPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _showHeader = true;
  bool _showIcons = true;
  bool _onColor = false;
  bool _overlay = false;
  _Item _selected = _Item.home;

  @override
  bool get wrapWithFill => false;

  void _openDrawer() => _scaffoldKey.currentState?.openDrawer();

  void _select(_Item item) {
    setState(() => _selected = item);
    _scaffoldKey.currentState?.closeDrawer();
  }

  String _label(_Item item) => switch (item) {
    _Item.home => l10n.demoHome,
    _Item.passports => l10n.drawerPassports,
    _Item.licences => l10n.drawerLicences,
    _Item.vehicles => l10n.drawerVehicles,
    _Item.payments => l10n.demoPayments,
    _Item.notifications => l10n.demoNotifications,
  };

  SDGADrawerItem _item(_Item item, IconData icon, {Widget? trailing}) {
    return SDGADrawerItem(
      label: _label(item),
      leading: _showIcons ? Icon(icon) : null,
      trailing: trailing,
      selected: _selected == item,
      onTap: () => _select(item),
    );
  }

  SDGADrawerSubItem _subItem(_Item item) {
    return SDGADrawerSubItem(
      label: _label(item),
      selected: _selected == item,
      onTap: () => _select(item),
    );
  }

  Widget _buildDrawer() {
    return SDGADrawer(
      width: 300,
      onColor: _onColor,
      overlay: _overlay,
      header: _showHeader
          ? SDGADrawerHeader(
              onColor: _onColor,
              title: Text(l10n.demoPersonName, maxLines: 1),
              description: Text(
                l10n.demoPersonEmail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              leading: SDGAAvatar.initials(
                initials: l10n.demoPersonInitials,
                size: SDGAAvatarSizes.small,
              ),
              trailing: SDGATag.status(
                label: Text(l10n.drawerVerified),
                size: SDGATagSize.extraSmall,
                status: SDGATagStatus.success,
                style: SDGATagStyle.subtle,
              ),
              onClosePressed: (context) => Scaffold.of(context).closeDrawer(),
            )
          : null,
      items: [
        _item(_Item.home, SDGAIconsStroke.home01),
        SDGADrawerItem.expandable(
          initiallyExpanded: true,
          label: l10n.demoServices,
          leading: _showIcons
              ? const Icon(SDGAIconsStroke.dashboardSquare02)
              : null,
          items: [
            _subItem(_Item.passports),
            _subItem(_Item.licences),
            _subItem(_Item.vehicles),
          ],
        ),
        _item(_Item.payments, SDGAIconsStroke.creditCard),
        _item(
          _Item.notifications,
          SDGAIconsStroke.notification01,
          trailing: const SDGATag(
            label: Text('+99'),
            size: SDGATagSize.extraSmall,
            color: SDGATagColor.neutral,
            rounded: true,
          ),
        ),
        const SDGADrawerItem.divider(),
        SDGADrawerItem(
          label: l10n.settings,
          leading: _showIcons ? const Icon(SDGAIconsStroke.settings01) : null,
          onTap: () => _scaffoldKey.currentState?.closeDrawer(),
        ),
        SDGADrawerItem(
          label: l10n.demoHelp,
          leading: _showIcons ? const Icon(SDGAIconsStroke.helpCircle) : null,
          onTap: () => _scaffoldKey.currentState?.closeDrawer(),
        ),
      ],
    );
  }

  @override
  Widget buildContent() {
    final colors = SDGAColorScheme.of(context);
    return PreviewFrame(
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: colors.backgrounds.body,
        drawerScrimColor: SDGAColors.blackAlpha.alpha30,
        drawer: _buildDrawer(),
        appBar: SDGAAppBar(
          leading: SDGAAppBarAction.icon(
            icon: const Icon(SDGAIconsStroke.menu01),
            tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
            onPressed: _openDrawer,
          ),
          title: Text(_label(_selected)),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(SDGANumbers.spacingXL),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                buildHintText(l10n.drawerBodyHint),
                const SizedBox(height: SDGANumbers.spacingXL),
                SDGAButton(
                  focusNode: focusNode,
                  style: SDGAButtonStyle.secondary,
                  leadingIcon: const Icon(SDGAIconsStroke.menu01),
                  onPressed: _openDrawer,
                  child: Text(l10n.drawerOpen),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildFocusProperty(),
      buildSwitchProperty(
        title: l10n.drawerShowHeader,
        value: _showHeader,
        onChanged: (v) => setState(() => _showHeader = v),
      ),
      buildSwitchProperty(
        title: l10n.drawerShowIcons,
        value: _showIcons,
        onChanged: (v) => setState(() => _showIcons = v),
      ),
      buildSwitchProperty(
        title: l10n.propOnColor,
        value: _onColor,
        onChanged: (v) => setState(() => _onColor = v),
      ),
      buildSwitchProperty(
        title: l10n.drawerOverlay,
        value: _overlay,
        onChanged: (v) => setState(() => _overlay = v),
      ),
    ];
  }
}
