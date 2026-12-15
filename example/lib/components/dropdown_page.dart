import 'package:example/example.dart';
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

class DropdownPage extends BaseComponentsPage {
  const DropdownPage({super.key});

  @override
  State<DropdownPage> createState() => _DropdownPageState();
}

class _DropdownPageState extends BaseComponentsPageState<DropdownPage> {
  SDGAInputDecorationStyle _style = SDGAInputDecorationStyle.filledDefault;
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

  final List<SDGADropdownItem<int>> _items = List.generate(
    10000,
    (index) => SDGADropdownItem(value: index, label: 'Option ${index + 1}'),
  );

  @override
  Widget buildContent() {
    final Widget? label = _showLabel
        ? SDGALabel(
            'Label',
            required: _required,
            semiBold: _semiBoldLabel,
            size: _largeLabel ? SDGALabelSize.large : SDGALabelSize.medium,
          )
        : null;
    Widget child;
    if (_multiselect) {
      child = SDGADropdownInput.multiselect(
        useBuilder: true,
        items: _items,
        style: _style,
        focusNode: focusNode,
        readOnly: _readOnly,
        addClearButton: _addClearButton,
        helperText: _showHelp ? 'Help Text' : null,
        errorText: _hasError ? 'Error Text' : null,
        hintText: _showHint ? "Select" : null,
        label: label,
        enabled: !_disabled,
        onMultiSelected: (value) => _selections = value,
        initialSelections: _selections,
        onFilter: _searchable
            ? (value) => _items
                  .where(
                    (x) => x.label!.toLowerCase().contains(value.toLowerCase()),
                  )
                  .toList()
            : null,
      );
    } else {
      child = SDGADropdownInput(
        useBuilder: true,
        items: _items,
        style: _style,
        focusNode: focusNode,
        readOnly: _readOnly,
        addClearButton: _addClearButton,
        helperText: _showHelp ? 'Help Text' : null,
        errorText: _hasError ? 'Error Text' : null,
        hintText: _showHint ? "Select" : null,
        label: label,
        enabled: !_disabled,
        onSelected: (value) => _selection = value,
        initialSelection: _selection,
        onFilter: _searchable
            ? (value) => _items
                  .where(
                    (x) => x.label!.toLowerCase().contains(value.toLowerCase()),
                  )
                  .toList()
            : null,
      );
    }
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          child,
          const SizedBox(height: SDGANumbers.spacingXL),
          buildHintText(AppLocalizations.of(context)!.dropdownKeyboardHint),
        ],
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      _buildStyleProperty(),
      _buildMultiselectProperty(),
      _buildClearButtonProperty(),
      _buildReadOnlyProperty(),
      _buildSearchableProperty(),
      _buildDisabledProperty(),
      _buildShowLabelProperty(),
      if (_showLabel) ...[
        _buildLargeLabelProperty(),
        _buildSemiBoldLabelProperty(),
        _buildRequiredProperty(),
      ],
      _buildShowHintProperty(),
      _buildShowHelpProperty(),
      _buildHasErrorProperty(),
    ];
  }

  Widget _buildStyleProperty() {
    return buildSelectionProperty(
      title: 'Style',
      value: _style.name,
      values: SDGAInputDecorationStyle.values,
      getText: (item) => item.name,
      onSelected: (item) => setState(() => _style = item),
    );
  }

  Widget _buildMultiselectProperty() {
    return SDGASwitchListTile(
      key: const ValueKey('_multiselect'),
      value: _multiselect,
      title: const Text('Multiselect'),
      onChanged: (value) => setState(() => _multiselect = value),
    );
  }

  Widget _buildClearButtonProperty() {
    return SDGASwitchListTile(
      key: const ValueKey('_addClearButton'),
      value: _addClearButton,
      title: const Text('Show clear button'),
      onChanged: (value) => setState(() => _addClearButton = value),
    );
  }

  Widget _buildHasErrorProperty() {
    return SDGASwitchListTile(
      key: const ValueKey('_hasError'),
      value: _hasError,
      title: const Text('Has Error'),
      onChanged: (value) => setState(() => _hasError = value),
    );
  }

  Widget _buildReadOnlyProperty() {
    return SDGASwitchListTile(
      key: const ValueKey('_readOnly'),
      value: _readOnly,
      title: const Text('Read Only'),
      onChanged: (value) => setState(() => _readOnly = value),
    );
  }

  Widget _buildSearchableProperty() {
    return SDGASwitchListTile(
      key: const ValueKey('_searchable'),
      value: _searchable,
      title: const Text('Allow Search'),
      onChanged: (value) => setState(() => _searchable = value),
    );
  }

  Widget _buildDisabledProperty() {
    return SDGASwitchListTile(
      key: const ValueKey('_disabled'),
      value: _disabled,
      title: const Text('Disabled'),
      onChanged: (value) => setState(() => _disabled = value),
    );
  }

  Widget _buildShowLabelProperty() {
    return SDGASwitchListTile(
      key: const ValueKey('_showLabel'),
      value: _showLabel,
      title: const Text('Show Label'),
      onChanged: (value) => setState(() => _showLabel = value),
    );
  }

  Widget _buildRequiredProperty() {
    return SDGASwitchListTile(
      key: const ValueKey('_required'),
      value: _required,
      title: const Text('    Required'),
      onChanged: (value) => setState(() => _required = value),
    );
  }

  Widget _buildLargeLabelProperty() {
    return SDGASwitchListTile(
      key: const ValueKey('_largeLabel'),
      value: _largeLabel,
      title: const Text('    Large Label'),
      onChanged: (value) => setState(() => _largeLabel = value),
    );
  }

  Widget _buildSemiBoldLabelProperty() {
    return SDGASwitchListTile(
      key: const ValueKey('_semiBoldLabel'),
      value: _semiBoldLabel,
      title: const Text('    Semi-Bold Label'),
      onChanged: (value) => setState(() => _semiBoldLabel = value),
    );
  }

  Widget _buildShowHintProperty() {
    return SDGASwitchListTile(
      key: const ValueKey('_showHint'),
      value: _showHint,
      title: const Text('Show Hint'),
      onChanged: (value) => setState(() => _showHint = value),
    );
  }

  Widget _buildShowHelpProperty() {
    return SDGASwitchListTile(
      key: const ValueKey('_showHelp'),
      value: _showHelp,
      title: const Text('Show Help'),
      onChanged: (value) => setState(() => _showHelp = value),
    );
  }
}

// DropdownMenuEntry labels and values for the first dropdown menu.
enum ColorLabel {
  blue('Blue', Colors.blue),
  pink('Pink', Colors.pink),
  green('Green', Colors.green),
  yellow('Orange', Colors.orange),
  grey('Grey', Colors.grey);

  const ColorLabel(this.label, this.color);
  final String label;
  final Color color;
}

// DropdownMenuEntry labels and values for the second dropdown menu.
enum IconLabel {
  smile('Smile', Icons.sentiment_satisfied_outlined),
  cloud('Cloud', Icons.cloud_outlined),
  brush('Brush', Icons.brush_outlined),
  heart('Heart', Icons.favorite);

  const IconLabel(this.label, this.icon);
  final String label;
  final IconData icon;
}

class DropdownMenuExample extends StatefulWidget {
  const DropdownMenuExample({super.key});

  @override
  State<DropdownMenuExample> createState() => _DropdownMenuExampleState();
}

class _DropdownMenuExampleState extends State<DropdownMenuExample> {
  final TextEditingController colorController = TextEditingController();
  final TextEditingController iconController = TextEditingController();
  ColorLabel? selectedColor;
  IconLabel? selectedIcon;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.green),
      home: Scaffold(
        body: SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    DropdownMenu<ColorLabel>(
                      initialSelection: ColorLabel.green,
                      controller: colorController,
                      // requestFocusOnTap is enabled/disabled by platforms when it is null.
                      // On mobile platforms, this is false by default. Setting this to true will
                      // trigger focus request on the text field and virtual keyboard will appear
                      // afterward. On desktop platforms however, this defaults to true.
                      requestFocusOnTap: true,
                      label: const Text('Color'),
                      onSelected: (ColorLabel? color) {
                        setState(() {
                          selectedColor = color;
                        });
                      },
                      dropdownMenuEntries: ColorLabel.values
                          .map<DropdownMenuEntry<ColorLabel>>((
                            ColorLabel color,
                          ) {
                            return DropdownMenuEntry<ColorLabel>(
                              value: color,
                              label: color.label,
                              enabled: color.label != 'Grey',
                              style: MenuItemButton.styleFrom(
                                foregroundColor: color.color,
                              ),
                            );
                          })
                          .toList(),
                    ),
                    const SizedBox(width: 24),
                    DropdownMenu<IconLabel>(
                      controller: iconController,
                      enableFilter: true,
                      requestFocusOnTap: true,
                      leadingIcon: const Icon(Icons.search),
                      label: const Text('Icon'),
                      inputDecorationTheme: const InputDecorationTheme(
                        filled: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 5.0),
                      ),
                      onSelected: (IconLabel? icon) {
                        setState(() {
                          selectedIcon = icon;
                        });
                      },
                      dropdownMenuEntries: IconLabel.values
                          .map<DropdownMenuEntry<IconLabel>>((IconLabel icon) {
                            return DropdownMenuEntry<IconLabel>(
                              value: icon,
                              label: icon.label,
                              leadingIcon: Icon(icon.icon),
                            );
                          })
                          .toList(),
                    ),
                  ],
                ),
              ),
              if (selectedColor != null && selectedIcon != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      'You selected a ${selectedColor?.label} ${selectedIcon?.label}',
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Icon(
                        selectedIcon?.icon,
                        color: selectedColor?.color,
                      ),
                    ),
                  ],
                )
              else
                const Text('Please select a color and an icon.'),
            ],
          ),
        ),
      ),
    );
  }
}
