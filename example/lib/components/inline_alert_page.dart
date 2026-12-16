import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import 'alert_examples.dart';

class InlineAlertPage extends BaseComponentsPage {
  const InlineAlertPage({super.key});

  @override
  State<InlineAlertPage> createState() => _InlineAlertPageState();
}

class _InlineAlertPageState extends BaseComponentsPageState<InlineAlertPage> {
  SDGAAlertType _type = SDGAAlertType.success;
  bool _dismissible = false;
  bool _dismissed = false;
  bool _showHelperText = true;
  bool _showActions = true;
  bool _coloredBackground = true;

  @override
  Widget buildContent() {
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: _dismissed
          ? DismissedAlert(
              onShowAgain: () => setState(() => _dismissed = false),
            )
          : SDGAInlineAlert(
              type: _type,
              coloredBackground: _coloredBackground,
              title: Text(_type.exampleTitle(l10n)),
              icon: Icon(_type.exampleIcon),
              onDismissPressed: _dismissible
                  ? () => setState(() => _dismissed = true)
                  : null,
              helperText: _showHelperText
                  ? Text(_type.exampleHelper(l10n))
                  : null,
              actions: _showActions
                  ? [
                      SDGAButton(
                        style: SDGAButtonStyle.subtle,
                        size: SDGAWidgetSize.small,
                        onPressed: () {},
                        child: Text(l10n.alertActionDetails),
                      ),
                      SDGAButton(
                        style: SDGAButtonStyle.subtle,
                        size: SDGAWidgetSize.small,
                        onPressed: () {},
                        child: Text(l10n.alertActionLater),
                      ),
                    ]
                  : null,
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
        title: l10n.alertPropColoredBackground,
        value: _coloredBackground,
        onChanged: (v) => setState(() => _coloredBackground = v),
      ),
      buildSwitchProperty(
        title: l10n.propHelperText,
        value: _showHelperText,
        onChanged: (v) => setState(() => _showHelperText = v),
      ),
      buildSwitchProperty(
        title: l10n.propActions,
        value: _showActions,
        onChanged: (v) => setState(() => _showActions = v),
      ),
      buildSwitchProperty(
        title: l10n.alertPropDismissible,
        value: _dismissible,
        onChanged: (v) => setState(() {
          _dismissible = v;
          _dismissed = false;
        }),
      ),
    ];
  }
}
