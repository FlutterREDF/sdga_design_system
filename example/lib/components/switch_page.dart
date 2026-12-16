import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

class SwitchPage extends BaseComponentsPage {
  const SwitchPage({super.key});

  @override
  State<SwitchPage> createState() => _SwitchPageState();
}

class _SwitchPageState extends BaseComponentsPageState<SwitchPage> {
  SDGAAlertType _alertType = SDGAAlertType.warning;
  bool _disabled = false;
  bool _selected = true;
  bool _showLabel = true;
  bool _showHelperText = true;
  bool _showAlertMessage = false;
  bool _trailSwitch = false;

  ValueChanged<bool>? get _onChanged =>
      _disabled ? null : (value) => setState(() => _selected = value);

  @override
  Widget buildContent() {
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_showLabel)
            SDGASwitch.layout(
              focusNode: focusNode,
              value: _selected,
              labelText: l10n.switchLabel,
              helperText: _showHelperText ? l10n.switchHelper : null,
              alertMessage: _showAlertMessage ? l10n.switchAlert : null,
              alertType: _alertType,
              trailSwitch: _trailSwitch,
              onChanged: _onChanged,
            )
          else
            SDGASwitch(
              focusNode: focusNode,
              value: _selected,
              onChanged: _onChanged,
            ),
          const SizedBox(height: SDGANumbers.spacingXL),
          buildHintText(_selected ? l10n.switchOn : l10n.switchOff),
        ],
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildFocusProperty(),
      buildPropertySection(l10n.controlsStateSection),
      buildSwitchProperty(
        title: l10n.propSelected,
        value: _selected,
        onChanged: (v) => setState(() => _selected = v),
      ),
      buildSwitchProperty(
        title: l10n.propDisabled,
        value: _disabled,
        onChanged: (v) => setState(() => _disabled = v),
      ),
      buildPropertySection(l10n.controlsLabelSection),
      buildSwitchProperty(
        title: l10n.controlsWithLabel,
        value: _showLabel,
        onChanged: (v) => setState(() => _showLabel = v),
      ),
      if (_showLabel) ...[
        buildSwitchProperty(
          title: l10n.switchTrailing,
          value: _trailSwitch,
          onChanged: (v) => setState(() => _trailSwitch = v),
        ),
        buildSwitchProperty(
          title: l10n.propHelperText,
          value: _showHelperText,
          onChanged: (v) => setState(() => _showHelperText = v),
        ),
        buildSwitchProperty(
          title: l10n.controlsAlertMessage,
          value: _showAlertMessage,
          onChanged: (v) => setState(() => _showAlertMessage = v),
        ),
        if (_showAlertMessage)
          buildSelectionProperty(
            title: l10n.controlsAlertType,
            value: _alertType.label(l10n),
            values: SDGAAlertType.values,
            getText: (item) => item.label(l10n),
            onSelected: (item) => setState(() => _alertType = item),
          ),
      ],
    ];
  }
}
