import 'package:example/example.dart';
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

class RadioPage extends BaseComponentsPage {
  const RadioPage({super.key});

  @override
  State<RadioPage> createState() => _RadioPageState();
}

class _RadioPageState extends BaseComponentsPageState<RadioPage> {
  SDGAToggleableStyle _style = SDGAToggleableStyle.brand;
  SDGAAlertType _alertType = SDGAAlertType.error;
  bool _disabled = false;
  bool _readonly = false;
  bool _selected = false;
  bool _showLabel = false;
  bool _showHelperText = false;
  bool _showAlertMessage = false;
  bool _showGroup = false;
  int? _city;

  @override
  Widget buildContent() {
    if (_showGroup) return _buildGroup();
    if (_showLabel) {
      return Padding(
        padding: const EdgeInsets.all(SDGAConstants.spacing2),
        child: RadioGroup<bool>(
          groupValue: _selected,
          onChanged: (_) {},
          child: SDGARadio<bool>.layout(
            value: true,
            style: _style,
            readonly: _readonly,
            enabled: !_disabled,
            focusNode: focusNode,
            labelText: "Radio Label",
            helperText: _showHelperText
                ? 'When a selection needs a further detailed explanation, it goes here.'
                : null,
            alertMessage: _showAlertMessage ? 'Error/Warning message' : null,
            alertType: _alertType,
          ),
        ),
      );
    } else {
      return RadioGroup<bool>(
        groupValue: _selected,
        onChanged: (_) {},
        child: SDGARadio<bool>(
          value: true,
          style: _style,
          readonly: _readonly,
          enabled: !_disabled,
          focusNode: focusNode,
        ),
      );
    }
  }

  /// A [RadioGroup] of several radios: arrow keys move the selection between
  /// them, and Tab moves focus into and out of the group as one stop.
  Widget _buildGroup() {
    final l10n = AppLocalizations.of(context)!;
    final cities = [l10n.cityRiyadh, l10n.cityJeddah, l10n.cityDammam];
    return Padding(
      padding: const EdgeInsets.all(SDGAConstants.spacing2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RadioGroup<int>(
            groupValue: _city,
            onChanged: (value) => setState(() => _city = value),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: SDGANumbers.spacingMD,
              children: [
                for (int i = 0; i < cities.length; i++)
                  SDGARadio<int>.layout(
                    value: i,
                    style: _style,
                    readonly: _readonly,
                    enabled: !_disabled,
                    focusNode: i == 0 ? focusNode : null,
                    labelText: cities[i],
                  ),
              ],
            ),
          ),
          const SizedBox(height: SDGANumbers.spacingXL),
          buildHintText(l10n.radioKeyboardHint),
        ],
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildFocusProperty(),
      _buildShowGroupProperty(),
      _buildStyleProperty(),
      if (!_showGroup) _buildSelectedProperty(),
      _buildReadOnlyProperty(),
      _buildDisabledProperty(),
      if (!_showGroup) _buildShowLabelProperty(),
      if (_showLabel && !_showGroup) ...[
        _buildAlertTypeProperty(),
        _buildShowHelperTextProperty(),
        _buildShowAlertMessageProperty(),
      ],
    ];
  }

  Widget _buildStyleProperty() {
    return buildSelectionProperty(
      title: 'Style',
      value: _style.name,
      values: SDGAToggleableStyle.values,
      getText: (item) => item.name,
      onSelected: (item) => setState(() => _style = item),
    );
  }

  Widget _buildAlertTypeProperty() {
    return buildSelectionProperty(
      title: 'Alert Type',
      value: _alertType.name,
      values: SDGAAlertType.values,
      getText: (item) => item.name,
      onSelected: (item) => setState(() => _alertType = item),
    );
  }

  Widget _buildDisabledProperty() {
    return SDGASwitchListTile(
      value: _disabled,
      title: const Text('Disabled'),
      onChanged: (value) => setState(() => _disabled = value),
    );
  }

  Widget _buildReadOnlyProperty() {
    return SDGASwitchListTile(
      value: _readonly,
      title: const Text('Readonly'),
      onChanged: (value) => setState(() => _readonly = value),
    );
  }

  Widget _buildSelectedProperty() {
    return SDGASwitchListTile(
      value: _selected,
      title: const Text('Selected'),
      onChanged: (value) => setState(() => _selected = value),
    );
  }

  Widget _buildShowGroupProperty() {
    return SDGASwitchListTile(
      value: _showGroup,
      title: const Text('Show Group (Keyboard Navigation)'),
      onChanged: (value) => setState(() => _showGroup = value),
    );
  }

  Widget _buildShowLabelProperty() {
    return SDGASwitchListTile(
      value: _showLabel,
      title: const Text('Show Label'),
      onChanged: (value) => setState(() => _showLabel = value),
    );
  }

  Widget _buildShowHelperTextProperty() {
    return SDGASwitchListTile(
      value: _showHelperText,
      title: const Text('Show Helper Text'),
      onChanged: (value) => setState(() => _showHelperText = value),
    );
  }

  Widget _buildShowAlertMessageProperty() {
    return SDGASwitchListTile(
      value: _showAlertMessage,
      title: const Text('Show Alert Message'),
      onChanged: (value) => setState(() => _showAlertMessage = value),
    );
  }
}
