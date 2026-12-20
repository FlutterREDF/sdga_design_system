import 'package:example/example.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

enum _NumberMode { integer, decimal }

/// The step buttons' affix style; [byDefault] leaves it to the field style.
enum _ButtonStyle { byDefault, solid, subtle }

class NumberInputPage extends BaseComponentsPage {
  const NumberInputPage({super.key});

  @override
  State<NumberInputPage> createState() => _NumberInputPageState();
}

class _NumberInputPageState extends BaseComponentsPageState<NumberInputPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  SDGAInputDecorationStyle _style = SDGAInputDecorationStyle.filledDefault;
  SDGAInputSize _size = SDGAInputSize.large;
  _NumberMode _mode = _NumberMode.integer;
  _ButtonStyle _buttonStyle = _ButtonStyle.byDefault;
  num? _value = 1;
  num? _submitted;
  bool _bounded = true;
  bool _showLabel = true;
  bool _showHelper = true;
  bool _showButtons = true;
  bool _hasError = false;
  bool _readOnly = false;
  bool _disabled = false;
  bool _groupDigits = false;
  bool _clampOnBlur = true;

  bool get _decimal => _mode == _NumberMode.decimal;

  @override
  bool get wrapWithFill => false;

  @override
  Widget buildContent() {
    final colors = SDGAColorScheme.of(context);
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SDGANumberInput(
              focusNode: focusNode,
              value: _value,
              min: _bounded ? 0 : null,
              max: _bounded ? 10 : null,
              step: _decimal ? 0.25 : 1,
              decimalPlaces: _decimal ? 2 : 0,
              enabled: !_disabled,
              readOnly: _readOnly,
              showButtons: _showButtons,
              // New in 2.0: 1,500,000 grouped as it is typed.
              groupDigits: _groupDigits,
              // New in 2.0.2: false keeps a typed value outside the bounds.
              clampOnBlur: _clampOnBlur,
              buttonStyle: switch (_buttonStyle) {
                _ButtonStyle.byDefault => null,
                _ButtonStyle.solid => SDGAInputAffixStyle.solid,
                _ButtonStyle.subtle => SDGAInputAffixStyle.subtle,
              },
              decoration: SDGAInputDecoration(
                style: _style,
                size: _size,
                label: _showLabel ? SDGALabel(l10n.numberQuantity) : null,
                hintText: '0',
                helperText: _showHelper && !_hasError
                    ? (_bounded ? l10n.numberBetween : l10n.numberAny)
                    : null,
                errorText: _hasError ? l10n.numberInvalid : null,
              ),
              onChanged: (value) => setState(() => _value = value),
            ),
            const SizedBox(height: SDGANumbers.spacingMD),
            buildHintText(
              '${l10n.numberValue('${_value ?? l10n.numberEmpty}')}\n'
              '${l10n.numberKeyboardHint}',
            ),
            const SizedBox(height: SDGANumbers.spacing4XL),
            Text(
              l10n.numberFormSection,
              style: SDGATextStyles.textMediumSemiBold.copyWith(
                color: colors.texts.defaultColor,
              ),
            ),
            const SizedBox(height: SDGANumbers.spacingLG),
            Form(
              key: _formKey,
              child: SDGANumberFormField(
                initialValue: 2,
                min: 1,
                max: 8,
                // Off: a typed 12 stays 12, and the validator says why.
                clampOnBlur: _clampOnBlur,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                decoration: SDGAInputDecoration(
                  style: _style,
                  size: _size,
                  label: SDGALabel(l10n.numberGuests, required: true),
                  helperText: l10n.numberGuestsHelper,
                ),
                validator: (value) {
                  if (value == null) return l10n.numberGuestsRequired;
                  if (value < 1 || value > 8) return l10n.numberGuestsHelper;
                  return null;
                },
                onSaved: (value) => setState(() => _submitted = value),
              ),
            ),
            const SizedBox(height: SDGANumbers.spacingLG),
            // Wraps instead of overflowing with large text.
            Wrap(
              alignment: WrapAlignment.end,
              spacing: SDGANumbers.spacingMD,
              runSpacing: SDGANumbers.spacingMD,
              children: [
                SDGAButton(
                  style: SDGAButtonStyle.secondary,
                  onPressed: () => setState(() {
                    _formKey.currentState!.reset();
                    _submitted = null;
                  }),
                  child: Text(l10n.reset),
                ),
                SDGAButton(
                  onPressed: () {
                    final FormState form = _formKey.currentState!;
                    if (form.validate()) form.save();
                  },
                  child: Text(l10n.numberSubmit),
                ),
              ],
            ),
            if (_submitted != null) ...[
              const SizedBox(height: SDGANumbers.spacingMD),
              buildHintText(l10n.numberSubmitted('$_submitted')),
            ],
          ],
        ),
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildFocusProperty(),
      buildSelectionProperty(
        title: l10n.propStyle,
        value: _styleLabel(_style),
        values: SDGAInputDecorationStyle.values,
        getText: _styleLabel,
        onSelected: (item) => setState(() => _style = item),
      ),
      buildSelectionProperty(
        title: l10n.propSize,
        value: _size.label(l10n),
        values: SDGAInputSize.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _size = item),
      ),
      buildSelectionProperty(
        title: l10n.numberMode,
        value: _modeLabel(_mode),
        values: _NumberMode.values,
        getText: _modeLabel,
        onSelected: (item) => setState(() {
          _mode = item;
          _value = 1;
        }),
      ),
      buildSwitchProperty(
        title: l10n.numberBounds,
        value: _bounded,
        onChanged: (v) => setState(() => _bounded = v),
      ),
      buildSwitchProperty(
        title: l10n.numberButtons,
        value: _showButtons,
        onChanged: (v) => setState(() => _showButtons = v),
      ),
      if (_showButtons)
        buildSelectionProperty(
          title: l10n.numberButtonStyle,
          value: _buttonStyleLabel(_buttonStyle),
          values: _ButtonStyle.values,
          getText: _buttonStyleLabel,
          onSelected: (item) => setState(() => _buttonStyle = item),
        ),
      buildSwitchProperty(
        title: l10n.propLabel,
        value: _showLabel,
        onChanged: (v) => setState(() => _showLabel = v),
      ),
      buildSwitchProperty(
        title: l10n.propHelperText,
        value: _showHelper,
        onChanged: (v) => setState(() => _showHelper = v),
      ),
      buildSwitchProperty(
        title: l10n.propError,
        value: _hasError,
        onChanged: (v) => setState(() => _hasError = v),
      ),
      buildSwitchProperty(
        title: l10n.numberGroupDigits,
        value: _groupDigits,
        // Grouping shows from 1,000, so lift the 0-10 range with it.
        onChanged: (v) => setState(() {
          _groupDigits = v;
          if (v) _bounded = false;
        }),
      ),
      buildSwitchProperty(
        title: l10n.numberClampOnBlur,
        subtitle: l10n.numberClampOnBlurHint,
        value: _clampOnBlur,
        onChanged: (v) => setState(() => _clampOnBlur = v),
      ),
      buildSwitchProperty(
        title: l10n.controlsReadOnly,
        value: _readOnly,
        onChanged: (v) => setState(() => _readOnly = v),
      ),
      buildSwitchProperty(
        title: l10n.propDisabled,
        value: _disabled,
        onChanged: (v) => setState(() => _disabled = v),
      ),
    ];
  }

  String _styleLabel(SDGAInputDecorationStyle style) => switch (style) {
    SDGAInputDecorationStyle.filledDefault => l10n.optDefault,
    SDGAInputDecorationStyle.filledLighter => l10n.numberStyleLighter,
    SDGAInputDecorationStyle.filledDarker => l10n.numberStyleDarker,
  };

  String _modeLabel(_NumberMode mode) => switch (mode) {
    _NumberMode.integer => l10n.numberModeInteger,
    _NumberMode.decimal => l10n.numberModeDecimal,
  };

  String _buttonStyleLabel(_ButtonStyle style) => switch (style) {
    _ButtonStyle.byDefault => l10n.optDefault,
    _ButtonStyle.solid => l10n.numberButtonSolid,
    _ButtonStyle.subtle => l10n.numberButtonSubtle,
  };
}
