import 'package:example/example.dart';
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

enum _AffixType {
  none('None'),
  textOnly('Text Solid'),
  dropdown('Dropdown Solid'),
  textOnlySubtle('Text Subtle'),
  dropdownSubtle('Dropdown Subtle');

  final String text;

  const _AffixType(this.text);
}

enum _TextInputExample {
  playground('Playground'),
  keyboardAndSelection('Keyboard Language & Select All'),
  customError('Custom Error (errorBuilder)');

  final String text;

  const _TextInputExample(this.text);
}

class TextInputPage extends BaseComponentsPage {
  const TextInputPage({super.key});

  @override
  State<TextInputPage> createState() => _TextInputPageState();
}

class _TextInputPageState extends BaseComponentsPageState<TextInputPage> {
  final List<SDGADropdownItem<int>> _items = List.generate(
    20,
    (index) => SDGADropdownItem(value: index, label: 'Option ${index + 1}'),
  );
  SDGAInputDecorationStyle _style = SDGAInputDecorationStyle.filledDefault;
  _AffixType _prefixType = _AffixType.none;
  _AffixType _suffixType = _AffixType.none;
  bool _hasError = false;
  bool _readOnly = false;
  bool _disabled = false;
  bool _required = true;
  bool _multiline = false;
  bool _showLabel = true;
  bool _largeLabel = true;
  bool _semiBoldLabel = true;
  bool _showHint = true;
  bool _showHelp = true;
  bool _showPrefixIcon = false;
  bool _showSuffixIcon = false;
  int? _selectedPrefix;
  int? _selectedSuffix;
  _TextInputExample _example = _TextInputExample.playground;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController(
    text: '1500.00',
  );

  @override
  Key? get contentKey => ValueKey(_example);

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget buildContent() {
    switch (_example) {
      case _TextInputExample.playground:
        return _buildPlayground();
      case _TextInputExample.keyboardAndSelection:
        return _buildKeyboardAndSelection();
      case _TextInputExample.customError:
        return _buildCustomError();
    }
  }

  /// [SDGATextField.hintLocales] asks the keyboard to open in a given
  /// language, and [SDGATextField.selectAllOnFocus] selects the whole value
  /// when the field gains focus.
  Widget _buildKeyboardAndSelection() {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: SDGANumbers.spacingXL,
        children: [
          SDGATextField(
            focusNode: focusNode,
            hintLocales: const [Locale('ar')],
            textDirection: TextDirection.rtl,
            onTapOutside: (event) =>
                FocusManager.instance.primaryFocus?.unfocus(),
            decoration: SDGAInputDecoration(
              style: _style,
              label: SDGALabel(l10n.arabicNameLabel),
              helperText: l10n.arabicNameHelper,
            ),
          ),
          SDGATextField(
            hintLocales: const [Locale('en')],
            keyboardType: TextInputType.emailAddress,
            textDirection: TextDirection.ltr,
            onTapOutside: (event) =>
                FocusManager.instance.primaryFocus?.unfocus(),
            decoration: SDGAInputDecoration(
              style: _style,
              label: SDGALabel(l10n.emailLabel),
              hintText: 'name@example.com',
              helperText: l10n.emailHelper,
            ),
          ),
          SDGATextField(
            controller: _amountController,
            selectAllOnFocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onTapOutside: (event) =>
                FocusManager.instance.primaryFocus?.unfocus(),
            decoration: SDGAInputDecoration(
              style: _style,
              label: SDGALabel(l10n.amountLabel),
              helperText: l10n.amountHelper,
            ),
          ),
        ],
      ),
    );
  }

  /// [SDGATextFormField.errorBuilder] replaces the validator's error widget.
  /// The field keeps its error styling and the error is still announced.
  Widget _buildCustomError() {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: SDGANumbers.spacingXL,
          children: [
            SDGATextFormField(
              focusNode: focusNode,
              keyboardType: TextInputType.number,
              maxLength: 10,
              onTapOutside: (event) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              decoration: SDGAInputDecoration(
                style: _style,
                label: SDGALabel(l10n.nationalIdLabel, required: true),
                hintText: l10n.nationalIdHint,
                counterText: '',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return l10n.nationalIdRequired;
                }
                if (!RegExp(r'^[12]\d{9}$').hasMatch(value)) {
                  return l10n.nationalIdInvalid;
                }
                return null;
              },
              errorBuilder: (context, errorText) => Row(
                spacing: SDGANumbers.spacingMD,
                children: [
                  // Turns red on its own: the field is in its error state.
                  Expanded(child: SDGAInputHelper(errorText)),
                  SDGALink(
                    size: SDGALinkSize.small,
                    inline: true,
                    onPressed: _showNationalIdFormat,
                    child: Text(l10n.learnMore),
                  ),
                ],
              ),
            ),
            SDGAButton(
              style: SDGAButtonStyle.primaryNeutral,
              size: SDGAWidgetSize.medium,
              onPressed: () => _formKey.currentState?.validate(),
              child: Text(l10n.validate),
            ),
          ],
        ),
      ),
    );
  }

  void _showNationalIdFormat() {
    final l10n = AppLocalizations.of(context)!;
    showSDGADialog<void>(
      context: context,
      builder: (context) => SDGAAlertDialog(
        title: Text(l10n.nationalIdFormatTitle),
        content: Text(l10n.nationalIdFormatBody),
        actions: [
          SDGAButton(
            size: SDGAWidgetSize.medium,
            style: SDGAButtonStyle.primaryNeutral,
            child: Text(l10n.ok),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayground() {
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: SDGATextField(
        focusNode: focusNode,
        maxLines: _multiline ? 4 : 1,
        enabled: !_disabled,
        readOnly: _readOnly,
        onTapOutside: (event) => FocusManager.instance.primaryFocus?.unfocus(),
        decoration: SDGAInputDecoration(
          style: _style,
          helperText: _showHelp ? 'Help Text' : null,
          errorText: _hasError ? 'Error Text' : null,
          hintText: _showHint ? "Enter Text" : null,
          prefix: _getPrefix(),
          suffix: _getSuffix(),
          prefixIcon: _showPrefixIcon && !_multiline
              ? const SDGAIcon(SDGAIconsStroke.search01)
              : null,
          suffixIcon: _showSuffixIcon && !_multiline
              ? const SDGAFeedbackIcon(
                  addRing: true,
                  size: SDGAWidgetSize.medium,
                )
              : null,
          label: _showLabel
              ? SDGALabel(
                  'Label',
                  required: _required,
                  semiBold: _semiBoldLabel,
                  size: _largeLabel
                      ? SDGALabelSize.large
                      : SDGALabelSize.medium,
                )
              : null,
        ),
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    if (_example != _TextInputExample.playground) {
      return [_buildExampleProperty(), _buildStyleProperty()];
    }
    return [
      _buildExampleProperty(),
      _buildStyleProperty(),
      _buildMultilineProperty(),
      _buildReadOnlyProperty(),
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
      if (!_multiline) ...[
        _buildPrefixTypeProperty(),
        _buildSuffixTypeProperty(),
        _buildShowPrefixIconProperty(),
        _buildShowSuffixIconProperty(),
      ],
    ];
  }

  Widget? _getPrefix() {
    if (_multiline) return null;
    switch (_prefixType) {
      case _AffixType.none:
        return null;
      case _AffixType.textOnly:
        return const SDGAInputTextAffix('Prefix');
      case _AffixType.dropdown:
        return SDGAInputDropdownAffix(
          hint: 'Select',
          items: _items,
          selectedItem: _selectedPrefix,
          onSelected: (value) => setState(() => _selectedPrefix = value),
        );
      case _AffixType.textOnlySubtle:
        return const SDGAInputTextAffix(
          'Prefix',
          style: SDGAInputAffixStyle.subtle,
        );
      case _AffixType.dropdownSubtle:
        return SDGAInputDropdownAffix(
          hint: 'Select',
          items: _items,
          selectedItem: _selectedPrefix,
          onSelected: (value) => setState(() => _selectedPrefix = value),
          style: SDGAInputAffixStyle.subtle,
        );
    }
  }

  Widget? _getSuffix() {
    if (_multiline) return null;
    switch (_suffixType) {
      case _AffixType.none:
        return null;
      case _AffixType.textOnly:
        return const SDGAInputTextAffix('Suffix');
      case _AffixType.dropdown:
        return SDGAInputDropdownAffix(
          hint: 'Select',
          items: _items,
          selectedItem: _selectedSuffix,
          onSelected: (value) => setState(() => _selectedSuffix = value),
        );
      case _AffixType.textOnlySubtle:
        return const SDGAInputTextAffix(
          'Suffix',
          style: SDGAInputAffixStyle.subtle,
        );
      case _AffixType.dropdownSubtle:
        return SDGAInputDropdownAffix(
          hint: 'Select',
          items: _items,
          selectedItem: _selectedSuffix,
          onSelected: (value) => setState(() => _selectedSuffix = value),
          style: SDGAInputAffixStyle.subtle,
        );
    }
  }

  Widget _buildExampleProperty() {
    return buildSelectionProperty(
      title: 'Example',
      value: _example.text,
      values: _TextInputExample.values,
      getText: (item) => item.text,
      onSelected: (item) => setState(() => _example = item),
    );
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

  Widget _buildDisabledProperty() {
    return SDGASwitchListTile(
      key: const ValueKey('_disabled'),
      value: _disabled,
      title: const Text('Disabled'),
      onChanged: (value) => setState(() => _disabled = value),
    );
  }

  Widget _buildMultilineProperty() {
    return SDGASwitchListTile(
      key: const ValueKey('_multiline'),
      value: _multiline,
      title: const Text('Multiline'),
      onChanged: (value) => setState(() => _multiline = value),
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

  Widget _buildShowPrefixIconProperty() {
    return SDGASwitchListTile(
      key: const ValueKey('_showPrefixIcon'),
      value: _showPrefixIcon,
      title: const Text('Show Prefix Icon'),
      onChanged: (value) => setState(() => _showPrefixIcon = value),
    );
  }

  Widget _buildShowSuffixIconProperty() {
    return SDGASwitchListTile(
      key: const ValueKey('_showSuffixIcon'),
      value: _showSuffixIcon,
      title: const Text('Show Suffix Icon'),
      onChanged: (value) => setState(() => _showSuffixIcon = value),
    );
  }

  Widget _buildPrefixTypeProperty() {
    return buildSelectionProperty(
      title: 'Prefix Type',
      value: _prefixType.text,
      values: _AffixType.values,
      getText: (item) => item.text,
      onSelected: (item) => setState(() => _prefixType = item),
    );
  }

  Widget _buildSuffixTypeProperty() {
    return buildSelectionProperty(
      title: 'Suffix Type',
      value: _suffixType.text,
      values: _AffixType.values,
      getText: (item) => item.text,
      onSelected: (item) => setState(() => _suffixType = item),
    );
  }
}
