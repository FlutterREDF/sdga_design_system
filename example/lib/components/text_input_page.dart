import 'package:example/example.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// The labels of the input decoration styles, shared by the input pages.
extension SDGAInputDecorationStyleLabel on SDGAInputDecorationStyle {
  String label(AppLocalizations l10n) => switch (this) {
    SDGAInputDecorationStyle.filledDefault => l10n.inputStyleDefault,
    SDGAInputDecorationStyle.filledLighter => l10n.inputStyleLighter,
    SDGAInputDecorationStyle.filledDarker => l10n.inputStyleDarker,
  };
}

enum _AffixType { none, text, dropdown, textSubtle, dropdownSubtle }

enum _Example { playground, keyboardAndSelection, validation }

enum _Title { mr, mrs, dr, eng }

enum _Relation { self, parent, child, spouse }

class TextInputPage extends BaseComponentsPage {
  const TextInputPage({super.key});

  @override
  State<TextInputPage> createState() => _TextInputPageState();
}

class _TextInputPageState extends BaseComponentsPageState<TextInputPage> {
  SDGAInputDecorationStyle _style = SDGAInputDecorationStyle.filledDefault;
  SDGAInputSize _size = SDGAInputSize.large;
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
  _Title? _selectedTitle;
  _Relation? _selectedRelation;
  _Example _example = _Example.playground;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController(
    text: '1500.00',
  );

  @override
  Key? get contentKey => ValueKey(_example);

  @override
  bool get wrapWithFill => false;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  String _exampleLabel(_Example example) => switch (example) {
    _Example.playground => l10n.textInputExamplePlayground,
    _Example.keyboardAndSelection => l10n.textInputExampleKeyboard,
    _Example.validation => l10n.textInputExampleValidation,
  };

  String _affixLabel(_AffixType type) => switch (type) {
    _AffixType.none => l10n.optNone,
    _AffixType.text => l10n.textInputAffixText,
    _AffixType.dropdown => l10n.textInputAffixDropdown,
    _AffixType.textSubtle => l10n.textInputAffixTextSubtle,
    _AffixType.dropdownSubtle => l10n.textInputAffixDropdownSubtle,
  };

  String _titleLabel(_Title title) => switch (title) {
    _Title.mr => l10n.textInputTitleMr,
    _Title.mrs => l10n.textInputTitleMrs,
    _Title.dr => l10n.textInputTitleDr,
    _Title.eng => l10n.textInputTitleEng,
  };

  String _relationLabel(_Relation relation) => switch (relation) {
    _Relation.self => l10n.textInputRelationSelf,
    _Relation.parent => l10n.textInputRelationParent,
    _Relation.child => l10n.textInputRelationChild,
    _Relation.spouse => l10n.textInputRelationSpouse,
  };

  @override
  Widget buildContent() {
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: switch (_example) {
        _Example.playground => _buildPlayground(),
        _Example.keyboardAndSelection => _buildKeyboardAndSelection(),
        _Example.validation => _buildValidation(),
      },
    );
  }

  Widget _buildPlayground() {
    return SDGATextField(
      focusNode: focusNode,
      maxLines: _multiline ? 4 : 1,
      enabled: !_disabled,
      readOnly: _readOnly,
      onTapOutside: (event) => FocusManager.instance.primaryFocus?.unfocus(),
      decoration: SDGAInputDecoration(
        style: _style,
        size: _size,
        helperText: _showHelp ? l10n.textInputHelper : null,
        errorText: _hasError ? l10n.textInputError : null,
        hintText: _showHint ? l10n.textInputHint : null,
        prefix: _multiline ? null : _buildPrefix(),
        suffix: _multiline ? null : _buildSuffix(),
        prefixIcon: _showPrefixIcon && !_multiline
            ? const Icon(SDGAIconsStroke.user)
            : null,
        suffixIcon: _showSuffixIcon && !_multiline
            ? const SDGAFeedbackIcon(addRing: true, size: SDGAWidgetSize.medium)
            : null,
        label: _showLabel
            ? SDGALabel(
                l10n.textInputLabel,
                required: _required,
                semiBold: _semiBoldLabel,
                size: _largeLabel ? SDGALabelSize.large : SDGALabelSize.medium,
              )
            : null,
      ),
    );
  }

  Widget? _buildPrefix() {
    final List<SDGADropdownItem<_Title>> items = [
      for (final title in _Title.values)
        SDGADropdownItem(value: title, label: _titleLabel(title)),
    ];
    return switch (_prefixType) {
      _AffixType.none => null,
      _AffixType.text => SDGAInputTextAffix(l10n.textInputPrefixText),
      _AffixType.textSubtle => SDGAInputTextAffix(
        l10n.textInputPrefixText,
        style: SDGAInputAffixStyle.subtle,
      ),
      _AffixType.dropdown ||
      _AffixType.dropdownSubtle => SDGAInputDropdownAffix(
        hint: l10n.textInputTitleChoose,
        items: items,
        selectedItem: _selectedTitle,
        onSelected: (value) => setState(() => _selectedTitle = value),
        style: _prefixType == _AffixType.dropdownSubtle
            ? SDGAInputAffixStyle.subtle
            : SDGAInputAffixStyle.solid,
      ),
    };
  }

  Widget? _buildSuffix() {
    final List<SDGADropdownItem<_Relation>> items = [
      for (final relation in _Relation.values)
        SDGADropdownItem(value: relation, label: _relationLabel(relation)),
    ];
    return switch (_suffixType) {
      _AffixType.none => null,
      _AffixType.text => SDGAInputTextAffix(l10n.textInputSuffixText),
      _AffixType.textSubtle => SDGAInputTextAffix(
        l10n.textInputSuffixText,
        style: SDGAInputAffixStyle.subtle,
      ),
      _AffixType.dropdown ||
      _AffixType.dropdownSubtle => SDGAInputDropdownAffix(
        hint: l10n.textInputRelation,
        items: items,
        selectedItem: _selectedRelation,
        onSelected: (value) => setState(() => _selectedRelation = value),
        style: _suffixType == _AffixType.dropdownSubtle
            ? SDGAInputAffixStyle.subtle
            : SDGAInputAffixStyle.solid,
      ),
    };
  }

  /// [SDGATextField.hintLocales] asks the keyboard to open in a given
  /// language, and [SDGATextField.selectAllOnFocus] selects the whole value
  /// when the field gains focus from the keyboard (Tab). A tap or a click
  /// still puts the caret where it lands, as in a native field.
  ///
  /// The name and email fields have a fixed text direction on purpose (an
  /// Arabic name is always typed RTL, an email LTR), which the note above
  /// them says; their labels follow the app's language.
  Widget _buildKeyboardAndSelection() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SDGANumbers.spacingXL,
      children: [
        buildHintText(l10n.textInputDirectionNote),
        SDGATextField(
          focusNode: focusNode,
          hintLocales: const [Locale('ar')],
          textDirection: TextDirection.rtl,
          onTapOutside: (event) =>
              FocusManager.instance.primaryFocus?.unfocus(),
          decoration: SDGAInputDecoration(
            style: _style,
            size: _size,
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
            size: _size,
            label: SDGALabel(l10n.emailLabel),
            hintText: l10n.textInputEmailHint,
            hintTextDirection: TextDirection.ltr,
            helperText: l10n.emailHelper,
          ),
        ),
        SDGATextField(
          controller: _amountController,
          selectAllOnFocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          // Arabic-Indic digits become 0-9 first, then only digits and one
          // decimal point with two places are let through.
          inputFormatters: [
            const SDGAWesternDigitsFormatter(),
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
          ],
          onTapOutside: (event) =>
              FocusManager.instance.primaryFocus?.unfocus(),
          decoration: SDGAInputDecoration(
            style: _style,
            size: _size,
            label: SDGALabel(l10n.amountLabel),
            helperText: l10n.amountHelper,
            // The Riyal sign moves itself to the left of the field in
            // Arabic too.
            prefix: const SDGARiyalAffix(),
          ),
        ),
      ],
    );
  }

  /// [SDGATextFormField.errorBuilder] replaces the validator's error widget.
  /// The field keeps its error styling and the error is still announced.
  Widget _buildValidation() {
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SDGANumbers.spacingXL,
        children: [
          buildHintText(l10n.textInputValidationNote),
          SDGATextFormField(
            focusNode: focusNode,
            keyboardType: TextInputType.number,
            maxLength: 10,
            onTapOutside: (event) =>
                FocusManager.instance.primaryFocus?.unfocus(),
            decoration: SDGAInputDecoration(
              style: _style,
              size: _size,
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
            errorBuilder: (context, errorText) => Wrap(
              spacing: SDGANumbers.spacingMD,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                // Turns red on its own: the field is in its error state.
                SDGAInputHelper(errorText),
                SDGALink(
                  size: SDGALinkSize.small,
                  inline: true,
                  onPressed: _showNationalIdFormat,
                  child: Text(l10n.learnMore),
                ),
              ],
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SDGAButton(
              style: SDGAButtonStyle.primaryNeutral,
              size: SDGAWidgetSize.medium,
              onPressed: () => _formKey.currentState?.validateAndReveal(),
              child: Text(l10n.validate),
            ),
          ),
        ],
      ),
    );
  }

  void _showNationalIdFormat() {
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

  @override
  List<Widget> buildProperties() {
    return [
      buildFocusProperty(),
      buildSelectionProperty(
        title: l10n.textInputExample,
        value: _exampleLabel(_example),
        values: _Example.values,
        getText: _exampleLabel,
        onSelected: (item) => setState(() => _example = item),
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
      if (_example == _Example.playground) ..._buildPlaygroundProperties(),
    ];
  }

  List<Widget> _buildPlaygroundProperties() {
    Widget toggle(String title, bool value, void Function(bool) update) =>
        buildSwitchProperty(
          title: title,
          value: value,
          onChanged: (v) => setState(() => update(v)),
        );
    return [
      buildPropertySection(l10n.inputSectionState),
      toggle(l10n.textInputMultiline, _multiline, (v) => _multiline = v),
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
      if (!_multiline) ...[
        buildPropertySection(l10n.inputSectionAffixes),
        buildSelectionProperty(
          title: l10n.textInputPrefix,
          value: _affixLabel(_prefixType),
          values: _AffixType.values,
          getText: _affixLabel,
          onSelected: (item) => setState(() => _prefixType = item),
        ),
        buildSelectionProperty(
          title: l10n.textInputSuffix,
          value: _affixLabel(_suffixType),
          values: _AffixType.values,
          getText: _affixLabel,
          onSelected: (item) => setState(() => _suffixType = item),
        ),
        toggle(
          l10n.textInputPrefixIcon,
          _showPrefixIcon,
          (v) => _showPrefixIcon = v,
        ),
        toggle(
          l10n.textInputSuffixIcon,
          _showSuffixIcon,
          (v) => _showSuffixIcon = v,
        ),
      ],
    ];
  }
}
