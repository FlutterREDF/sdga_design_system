import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import 'alert_examples.dart';

class BannersPage extends BaseComponentsPage {
  const BannersPage({super.key});

  @override
  State<BannersPage> createState() => _BannersPageState();
}

class _BannersPageState extends BaseComponentsPageState<BannersPage> {
  SDGAAlertType _type = SDGAAlertType.warning;
  bool _dismissible = true;
  bool _dismissed = false;
  bool _longMessage = false;
  bool _showIcon = true;
  bool _showTitle = true;
  bool _showLink = true;
  bool _showButton = true;
  bool _persistent = false;
  bool _showCountdown = true;

  @override
  Widget buildContent() {
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_dismissed)
            DismissedAlert(
              onShowAgain: () => setState(() => _dismissed = false),
            )
          else
            SDGABanner(
              type: _type,
              showIcon: _showIcon,
              title: _showTitle ? l10n.bannersLeadText : null,
              content: _longMessage
                  ? '${l10n.bannersMessage} ${l10n.bannersMessageMore}'
                  : l10n.bannersMessage,
              onDismissPressed: _dismissible
                  ? () => setState(() => _dismissed = true)
                  : null,
              buttonChild: _showButton ? Text(l10n.bannersButton) : null,
              onButtonPressed: () {},
              linkChild: _showLink ? Text(l10n.learnMore) : null,
              onLinkPressed: () {},
            ),
          const SizedBox(height: SDGANumbers.spacing3XL),
          SDGAButton(
            style: SDGAButtonStyle.secondary,
            onPressed: _showBanner,
            child: Text(l10n.bannersShow),
          ),
          const SizedBox(height: SDGANumbers.spacing3XL),
          buildHintText(l10n.bannersLayoutHint),
        ],
      ),
    );
  }

  /// Shows the configured banner over the top of the screen with
  /// `showSDGABanner`. Its link and button close it.
  void _showBanner() {
    late final SDGABannerController controller;
    controller = showSDGABanner(
      context: context,
      persistent: _persistent,
      showCountdown: _showCountdown,
      banner: SDGABanner(
        type: _type,
        showIcon: _showIcon,
        title: _showTitle ? l10n.bannersLeadText : null,
        content: _longMessage
            ? '${l10n.bannersMessage} ${l10n.bannersMessageMore}'
            : l10n.bannersMessage,
        buttonChild: _showButton ? Text(l10n.bannersButton) : null,
        onButtonPressed: () => controller.close(),
        linkChild: _showLink ? Text(l10n.learnMore) : null,
        onLinkPressed: () => controller.close(),
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildSelectionProperty(
        title: l10n.propType,
        value: _type.label(l10n),
        values: SDGAAlertType.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _type = item),
      ),
      buildSwitchProperty(
        title: l10n.propIcon,
        value: _showIcon,
        onChanged: (v) => setState(() => _showIcon = v),
      ),
      buildSwitchProperty(
        title: l10n.bannersPropLeadText,
        value: _showTitle,
        onChanged: (v) => setState(() => _showTitle = v),
      ),
      buildSwitchProperty(
        title: l10n.alertPropLongMessage,
        value: _longMessage,
        onChanged: (v) => setState(() => _longMessage = v),
      ),
      buildSwitchProperty(
        title: l10n.alertPropLink,
        value: _showLink,
        onChanged: (v) => setState(() => _showLink = v),
      ),
      buildSwitchProperty(
        title: l10n.alertPropButton,
        value: _showButton,
        onChanged: (v) => setState(() => _showButton = v),
      ),
      buildSwitchProperty(
        title: l10n.alertPropDismissible,
        value: _dismissible,
        onChanged: (v) => setState(() {
          _dismissible = v;
          _dismissed = false;
        }),
      ),
      buildSwitchProperty(
        title: l10n.toastPropPersistent,
        value: _persistent,
        onChanged: (v) => setState(() => _persistent = v),
      ),
      buildSwitchProperty(
        title: l10n.bannersPropCountdown,
        value: _showCountdown,
        onChanged: (v) => setState(() => _showCountdown = v),
      ),
    ];
  }
}
