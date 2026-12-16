import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// Where the dropdown's items come from.
enum _Items { cities, long }

class DropdownPage extends BaseComponentsPage {
  const DropdownPage({super.key});

  @override
  State<DropdownPage> createState() => _DropdownPageState();
}

class _DropdownPageState extends BaseComponentsPageState<DropdownPage> {
  SDGAInputDecorationStyle _style = SDGAInputDecorationStyle.filledDefault;
  SDGAInputSize _size = SDGAInputSize.large;
  _Items _source = _Items.cities;
  List<int>? _selections;
  int? _selection;
  bool _multiselect = false;
  bool _hasError = false;
  bool _addClearButton = false;
  bool _readOnly = false;
  bool _disabled = false;
  bool _required = true;
  bool _showLabel = true;
  bool _largeLabel = true;
  bool _semiBoldLabel = true;
  bool _showHint = true;
  bool _showHelp = true;
  bool _searchable = true;

  @override
  bool get wrapWithFill => false;

  // Rebuilds the input with fresh selections when the items change.
  @override
  Key? get contentKey => ValueKey((_source, _multiselect));

  List<SDGADropdownItem<int>> _items() {
    switch (_source) {
      case _Items.cities:
        final List<String> cities = [
          l10n.cityRiyadh,
          l10n.cityJeddah,
          l10n.cityMakkah,
          l10n.cityMadinah,
          l10n.cityDammam,
          l10n.cityAbha,
          l10n.cityTabuk,
          l10n.cityAlUla,
        ];
        return [
          for (final (index, city) in cities.indexed)
            SDGADropdownItem(value: index, label: city),
        ];
      case _Items.long:
        // useBuilder keeps a list this long fast.
        return List.generate(
          10000,
          (index) => SDGADropdownItem(
            value: index,
            label: l10n.dropdownOption(index + 1),
          ),
        );
    }
  }

  @override
  Widget buildContent() {
    final List<SDGADropdownItem<int>> items = _items();
    final bool cities = _source == _Items.cities;
    final Widget? label = _showLabel
        ? SDGALabel(
            cities ? l10n.dropdownLabel : l10n.dropdownLongLabel,
            required: _required,
            semiBold: _semiBoldLabel,
            size: _largeLabel ? SDGALabelSize.large : SDGALabelSize.medium,
          )
        : null;
    final String? hintText = _showHint
        ? (cities ? l10n.dropdownHint : l10n.dropdownLongHint)
        : null;
    final String? helperText = _showHelp && cities ? l10n.dropdownHelper : null;
    final String? errorText = _hasError ? l10n.dropdownError : null;
    List<SDGADropdownItem<int>> filter(String query) => items
        .where((x) => x.label!.toLowerCase().contains(query.toLowerCase()))
        .toList();

    final Widget child = _multiselect
        ? SDGADropdownInput.multiselect(
            useBuilder: true,
            items: items,
            style: _style,
            size: _size,
            focusNode: focusNode,
            readOnly: _readOnly,
            addClearButton: _addClearButton,
            helperText: helperText,
            errorText: errorText,
            hintText: hintText,
            label: label,
            enabled: !_disabled,
            onMultiSelected: (value) => _selections = value,
            initialSelections: _selections,
            onFilter: _searchable ? filter : null,
          )
        : SDGADropdownInput(
            useBuilder: true,
            items: items,
            style: _style,
            size: _size,
            focusNode: focusNode,
            readOnly: _readOnly,
            addClearButton: _addClearButton,
            helperText: helperText,
            errorText: errorText,
            hintText: hintText,
            label: label,
            enabled: !_disabled,
            onSelected: (value) => _selection = value,
            initialSelection: _selection,
            onFilter: _searchable ? filter : null,
          );
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          child,
          const SizedBox(height: SDGANumbers.spacingXL),
          buildHintText(l10n.dropdownKeyboardHint),
        ],
      ),
    );
  }

  String _sourceLabel(_Items source) => switch (source) {
    _Items.cities => l10n.dropdownItemsCities,
    _Items.long => l10n.dropdownItemsLong,
  };

  @override
  List<Widget> buildProperties() {
    Widget toggle(String title, bool value, void Function(bool) update) =>
        buildSwitchProperty(
          title: title,
          value: value,
          onChanged: (v) => setState(() => update(v)),
        );
    return [
      buildFocusProperty(),
      buildSelectionProperty(
        title: l10n.dropdownItems,
        value: _sourceLabel(_source),
        values: _Items.values,
        getText: _sourceLabel,
        onSelected: (item) => setState(() {
          _source = item;
          _selection = null;
          _selections = null;
        }),
      ),
      buildSelectionProperty(
        title: l10n.propStyle,
        value: _style.label(l10n),
        values: SDGAInputDecorationStyle.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _style = item),
      ),
      buildSelectionProperty(
        title: l10n.propSize,
        value: _size.label(l10n),
        values: SDGAInputSize.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _size = item),
      ),
      toggle(l10n.dropdownMultiselect, _multiselect, (v) {
        _multiselect = v;
        _selection = null;
        _selections = null;
      }),
      toggle(l10n.dropdownSearch, _searchable, (v) => _searchable = v),
      toggle(
        l10n.dropdownClearButton,
        _addClearButton,
        (v) => _addClearButton = v,
      ),
      buildPropertySection(l10n.inputSectionState),
      toggle(l10n.inputReadOnly, _readOnly, (v) => _readOnly = v),
      toggle(l10n.propDisabled, _disabled, (v) => _disabled = v),
      toggle(l10n.inputShowError, _hasError, (v) => _hasError = v),
      buildPropertySection(l10n.inputSectionLabel),
      toggle(l10n.inputShowLabel, _showLabel, (v) => _showLabel = v),
      if (_showLabel) ...[
        toggle(l10n.inputLargeLabel, _largeLabel, (v) => _largeLabel = v),
        toggle(
          l10n.inputSemiBoldLabel,
          _semiBoldLabel,
          (v) => _semiBoldLabel = v,
        ),
        toggle(l10n.propRequired, _required, (v) => _required = v),
      ],
      buildPropertySection(l10n.inputSectionContent),
      toggle(l10n.inputShowPlaceholder, _showHint, (v) => _showHint = v),
      toggle(l10n.inputShowHelper, _showHelp, (v) => _showHelp = v),
    ];
  }
}
