import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

class CheckboxesPage extends BaseComponentsPage {
  const CheckboxesPage({super.key});

  @override
  State<CheckboxesPage> createState() => _CheckboxesPageState();
}

class _CheckboxesPageState extends BaseComponentsPageState<CheckboxesPage> {
  SDGAToggleableStyle _style = SDGAToggleableStyle.brand;
  SDGACheckBoxSize _size = SDGACheckBoxSize.medium;
  SDGAAlertType _alertType = SDGAAlertType.error;
  bool _disabled = false;
  bool _readonly = false;
  bool? _selected = false;
  bool _tristate = false;
  bool _showLabel = true;
  bool _showHelperText = false;
  bool _showAlertMessage = false;
  bool _group = false;
  final List<bool> _cities = [true, false, false];

  ValueChanged<bool?>? get _onChanged => _disabled
      ? null
      : (value) => setState(() {
          _tristate = value == null;
          _selected = value;
        });

  @override
  bool get wrapWithFill => !_group;

  @override
  Widget buildContent() {
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: _group
          ? _buildGroup()
          : _showLabel
          ? SDGACheckbox.layout(
              value: _selected,
              style: _style,
              size: _size,
              readonly: _readonly,
              tristate: _tristate,
              focusNode: focusNode,
              labelText: l10n.checkboxesLabel,
              helperText: _showHelperText ? l10n.checkboxesHelper : null,
              alertMessage: _showAlertMessage ? l10n.checkboxesAlert : null,
              alertType: _alertType,
              onChanged: _onChanged,
            )
          : SDGACheckbox(
              value: _selected,
              style: _style,
              size: _size,
              readonly: _readonly,
              tristate: _tristate,
              focusNode: focusNode,
              onChanged: _onChanged,
            ),
    );
  }

  /// A "select all" checkbox whose indeterminate state reflects its
  /// children.
  Widget _buildGroup() {
    final names = [l10n.cityRiyadh, l10n.cityJeddah, l10n.cityMakkah];
    final int count = _cities.where((c) => c).length;
    final bool? all = count == 0
        ? false
        : count == _cities.length
        ? true
        : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: SDGANumbers.spacingLG,
      children: [
        SDGACheckbox.layout(
          value: all,
          tristate: true,
          style: _style,
          size: _size,
          readonly: _readonly,
          focusNode: focusNode,
          labelText: l10n.checkboxesSelectAll,
          onChanged: _disabled
              ? null
              : (_) => setState(() => _cities.fillRange(0, 3, all != true)),
        ),
        for (int i = 0; i < names.length; i++)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: SDGANumbers.spacing3XL,
            ),
            child: SDGACheckbox.layout(
              value: _cities[i],
              style: _style,
              size: _size,
              readonly: _readonly,
              labelText: names[i],
              onChanged: _disabled
                  ? null
                  : (value) => setState(() => _cities[i] = value ?? false),
            ),
          ),
      ],
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildFocusProperty(),
      buildSwitchProperty(
        title: l10n.checkboxesGroup,
        value: _group,
        onChanged: (v) => setState(() => _group = v),
      ),
      buildSelectionProperty(
        title: l10n.propStyle,
        value: _styleLabel(_style),
        values: SDGAToggleableStyle.values,
        getText: _styleLabel,
        onSelected: (item) => setState(() => _style = item),
      ),
      buildSelectionProperty(
        title: l10n.propSize,
        value: _sizeLabel(_size),
        values: SDGACheckBoxSize.values,
        getText: _sizeLabel,
        onSelected: (item) => setState(() => _size = item),
      ),
      buildPropertySection(l10n.controlsStateSection),
      if (!_group) ...[
        buildSwitchProperty(
          title: l10n.propSelected,
          value: _selected ?? false,
          onChanged: (v) => setState(() {
            _selected = v;
            _tristate = false;
          }),
        ),
        buildSwitchProperty(
          title: l10n.checkboxesIndeterminate,
          value: _tristate,
          onChanged: (v) => setState(() {
            _tristate = v;
            _selected = v ? null : false;
          }),
        ),
      ],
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
      if (!_group) ...[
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

  String _sizeLabel(SDGACheckBoxSize size) => switch (size) {
    SDGACheckBoxSize.medium => l10n.optMedium,
    SDGACheckBoxSize.small => l10n.optSmall,
    SDGACheckBoxSize.extraSmall => l10n.optExtraSmall,
  };
}
