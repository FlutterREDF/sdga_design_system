import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

class MenuPage extends BaseComponentsPage {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends BaseComponentsPageState<MenuPage> {
  bool _email = true;
  bool _sms = false;
  bool _app = true;
  bool _labelledTrigger = false;
  bool _leadingIcons = true;
  SDGATagColor _status = SDGATagColor.info;

  Icon? _icon(IconData icon) => _leadingIcons ? Icon(icon) : null;

  String _statusLabel(SDGATagColor color) => switch (color) {
    SDGATagColor.info => l10n.menuStatusReview,
    SDGATagColor.success => l10n.menuStatusApproved,
    SDGATagColor.warning => l10n.menuStatusAction,
    SDGATagColor.error => l10n.menuStatusRejected,
    // Neutral (and on-color, unused here).
    _ => l10n.menuStatusDraft,
  };

  static const List<SDGATagColor> _statuses = [
    SDGATagColor.neutral,
    SDGATagColor.info,
    SDGATagColor.success,
    SDGATagColor.warning,
    SDGATagColor.error,
  ];

  SDGAMenuItem _switchItem(
    String label,
    IconData icon,
    bool value,
    void Function(bool) update,
  ) {
    return SDGAMenuItem(
      onTap: () => setState(() => update(!value)),
      label: Text(label),
      leading: _icon(icon),
      trailing: SDGASwitch(
        value: value,
        onChanged: (v) => setState(() => update(v)),
      ),
    );
  }

  @override
  Widget buildContent() {
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SDGAMenu(
            childFocusNode: focusNode,
            buildItems: (context, controller) => [
              SDGAMenuItem.groupTitle(Text(l10n.menuGroupFile)),
              SDGAMenuItem(
                onTap: controller.close,
                label: Text(l10n.menuEdit),
                leading: _icon(SDGAIconsStroke.edit02),
              ),
              SDGAMenuItem(
                onTap: controller.close,
                label: Text(l10n.menuDownload),
                leading: _icon(SDGAIconsStroke.download04),
              ),
              SDGAMenuItem(
                label: Text(l10n.menuArchived),
                leading: _icon(SDGAIconsStroke.archive),
              ),
              const SDGAMenuItem.divider(),
              SDGAMenuItem.groupTitle(Text(l10n.menuGroupNotify)),
              _switchItem(
                l10n.menuEmail,
                SDGAIconsStroke.mail01,
                _email,
                (v) => _email = v,
              ),
              _switchItem(
                l10n.menuSms,
                SDGAIconsStroke.message01,
                _sms,
                (v) => _sms = v,
              ),
              _switchItem(
                l10n.menuApp,
                SDGAIconsStroke.notification01,
                _app,
                (v) => _app = v,
              ),
              const SDGAMenuItem.divider(),
              SDGAMenuItem.groupTitle(Text(l10n.menuGroupStatus)),
              for (final status in _statuses)
                SDGAMenuItem(
                  selected: status == _status,
                  onTap: () {
                    setState(() => _status = status);
                    controller.close();
                  },
                  label: Text(_statusLabel(status)),
                  leading: _icon(SDGAIconsStroke.file01),
                  trailing: SDGATag(
                    label: Text(l10n.menuStatusLabel),
                    size: SDGATagSize.small,
                    color: status,
                  ),
                ),
            ],
            builder: (context, controller, child) {
              void toggle() =>
                  controller.isOpen ? controller.close() : controller.open();
              final style = Theme.of(context).brightness == Brightness.light
                  ? SDGAButtonStyle.primaryNeutral
                  : SDGAButtonStyle.secondary;
              return _labelledTrigger
                  ? SDGAButton(
                      focusNode: focusNode,
                      style: style,
                      trailingIcon: const Icon(SDGAIconsStroke.arrowDown01),
                      onPressed: toggle,
                      child: Text(l10n.menuOpen),
                    )
                  : SDGAButton.icon(
                      focusNode: focusNode,
                      style: style,
                      tooltip: l10n.menuOpen,
                      icon: const Icon(SDGAIconsStroke.moreHorizontalCircle01),
                      onPressed: toggle,
                    );
            },
          ),
          const SizedBox(height: SDGANumbers.spacingXL),
          buildHintText('${l10n.menuStatusLabel}: ${_statusLabel(_status)}'),
          const SizedBox(height: SDGANumbers.spacingMD),
          buildHintText(l10n.menuHint),
        ],
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildFocusProperty(),
      buildSelectionProperty(
        title: l10n.menuTrigger,
        value: _labelledTrigger ? l10n.menuTriggerButton : l10n.menuTriggerIcon,
        values: const [false, true],
        getText: (labelled) =>
            labelled ? l10n.menuTriggerButton : l10n.menuTriggerIcon,
        onSelected: (labelled) => setState(() => _labelledTrigger = labelled),
      ),
      buildSwitchProperty(
        title: l10n.menuLeadingIcons,
        value: _leadingIcons,
        onChanged: (v) => setState(() => _leadingIcons = v),
      ),
    ];
  }
}
