import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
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
  bool _selected = true;
  bool _showLabel = true;
  bool _showHelperText = false;
  bool _showAlertMessage = false;
  bool _showGroup = false;
  int? _city = 0;

  @override
  bool get wrapWithFill => !_showGroup;

  @override
  Widget buildContent() {
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: _showGroup ? _buildGroup() : _buildSingle(),
    );
  }

  Widget _buildSingle() {
    return RadioGroup<bool>(
      groupValue: _selected,
      onChanged: (value) => setState(() => _selected = value ?? false),
      child: _showLabel
          ? SDGARadio<bool>.layout(
              value: true,
              style: _style,
              readonly: _readonly,
              enabled: !_disabled,
              focusNode: focusNode,
              labelText: l10n.radioLabel,
              helperText: _showHelperText ? l10n.radioHelper : null,
              alertMessage: _showAlertMessage ? l10n.radioAlert : null,
              alertType: _alertType,
            )
          : SDGARadio<bool>(
              value: true,
              style: _style,
              readonly: _readonly,
              enabled: !_disabled,
              focusNode: focusNode,
            ),
    );
  }

  /// A [RadioGroup] of several radios: arrow keys move the selection between
  /// them, and Tab moves focus into and out of the group as one stop.
  Widget _buildGroup() {
    final cities = [
      l10n.cityRiyadh,
      l10n.cityJeddah,
      l10n.cityDammam,
      l10n.cityAbha,
    ];
    final colors = SDGAColorScheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.radioGroupTitle,
          style: SDGATextStyles.textMediumSemiBold.copyWith(
            color: colors.texts.defaultColor,
          ),
        ),
        const SizedBox(height: SDGANumbers.spacingLG),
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
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildFocusProperty(),
      buildSwitchProperty(
        title: l10n.radioGroup,
        value: _showGroup,
        onChanged: (v) => setState(() => _showGroup = v),
      ),
      buildSelectionProperty(
        title: l10n.propStyle,
        value: _styleLabel(_style),
        values: SDGAToggleableStyle.values,
        getText: _styleLabel,
        onSelected: (item) => setState(() => _style = item),
      ),
      buildPropertySection(l10n.controlsStateSection),
      if (!_showGroup)
        buildSwitchProperty(
          title: l10n.propSelected,
          value: _selected,
          onChanged: (v) => setState(() => _selected = v),
        ),
      buildSwitchProperty(
        title: l10n.controlsReadOnly,
        value: _readonly,
        onChanged: (v) => setState(() => _readonly = v),
      ),
      buildSwitchProperty(
        title: l10n.propDisabled,
        value: _disabled,
        onChanged: (v) => setState(() => _disabled = v),
      ),
      if (!_showGroup) ...[
        buildPropertySection(l10n.controlsLabelSection),
        buildSwitchProperty(
          title: l10n.controlsWithLabel,
          value: _showLabel,
          onChanged: (v) => setState(() => _showLabel = v),
        ),
        if (_showLabel) ...[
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
      ],
    ];
  }

  String _styleLabel(SDGAToggleableStyle style) => switch (style) {
    SDGAToggleableStyle.neutral => l10n.optNeutral,
    SDGAToggleableStyle.brand => l10n.optBrand,
  };
}
