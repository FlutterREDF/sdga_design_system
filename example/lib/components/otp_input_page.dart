import 'package:example/example.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

class OtpInputPage extends BaseComponentsPage {
  const OtpInputPage({super.key});

  @override
  State<OtpInputPage> createState() => _OtpInputPageState();
}

class _OtpInputPageState extends BaseComponentsPageState<OtpInputPage> {
  final TextEditingController _controller = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  SDGAInputDecorationStyle _style = SDGAInputDecorationStyle.filledDefault;
  SDGAInputSize _size = SDGAInputSize.large;
  int _length = 6;
  bool _showLabel = true;
  bool _showHelper = true;
  bool _obscure = false;
  bool _readOnly = false;
  bool _disabled = false;
  // Set by the demo's check of a completed code, cleared on the next edit.
  bool _wrongCode = false;
  bool _verified = false;
  bool _pinSaved = false;

  // The demo accepts 1234…, cut to the length.
  String get _correctCode => '1234567890'.substring(0, _length);

  @override
  bool get wrapWithFill => false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _verify(String code) {
    setState(() {
      _verified = code == _correctCode;
      _wrongCode = !_verified;
    });
  }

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
            Center(
              child: SDGAOtpInput(
                controller: _controller,
                focusNode: focusNode,
                length: _length,
                obscureText: _obscure,
                readOnly: _readOnly,
                enabled: !_disabled,
                decoration: SDGAInputDecoration(
                  style: _style,
                  size: _size,
                  labelText: _showLabel ? l10n.otpLabel : null,
                  helperText: _showHelper && !_wrongCode
                      ? l10n.otpHelper
                      : null,
                  errorText: _wrongCode ? l10n.otpWrong : null,
                  helperMaxLines: 2,
                  errorMaxLines: 2,
                ),
                textAlign: TextAlign.center,
                // The error goes away as soon as the user edits the code.
                onChanged: (_) => setState(() {
                  _wrongCode = false;
                  _verified = false;
                }),
                onCompleted: _verify,
              ),
            ),
            const SizedBox(height: SDGANumbers.spacingMD),
            buildHintText(
              _verified ? l10n.otpVerified : l10n.otpDemoHint(_correctCode),
            ),
            const SizedBox(height: SDGANumbers.spacingMD),
            // New in 2.0: the resend countdown under the code.
            SDGAOtpResend(
              duration: const Duration(seconds: 30),
              textAlign: TextAlign.center,
              // Nothing to resend while the code can't be typed.
              onResend: _disabled || _readOnly
                  ? null
                  : () {
                      setState(() {
                        _controller.clear();
                        _wrongCode = false;
                        _verified = false;
                      });
                      return true;
                    },
            ),
            const SizedBox(height: SDGANumbers.spacing4XL),
            Text(
              l10n.otpFormSection,
              style: SDGATextStyles.textMediumSemiBold.copyWith(
                color: colors.texts.defaultColor,
              ),
            ),
            const SizedBox(height: SDGANumbers.spacingLG),
            Form(
              key: _formKey,
              child: SDGAOtpFormField(
                length: 4,
                obscureText: true,
                // A PIN the user makes up: no SMS autofill.
                autofillHints: const <String>[],
                decoration: SDGAInputDecoration(
                  style: _style,
                  size: _size,
                  label: SDGALabel(l10n.otpPinLabel, required: true),
                  errorMaxLines: 2,
                ),
                validator: (code) =>
                    (code?.length ?? 0) < 4 ? l10n.otpPinRequired : null,
                onChanged: (_) => setState(() => _pinSaved = false),
                onSaved: (_) => setState(() => _pinSaved = true),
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
                    _pinSaved = false;
                  }),
                  child: Text(l10n.reset),
                ),
                SDGAButton(
                  onPressed: () {
                    final FormState form = _formKey.currentState!;
                    if (form.validate()) form.save();
                  },
                  child: Text(l10n.otpSave),
                ),
              ],
            ),
            if (_pinSaved) ...[
              const SizedBox(height: SDGANumbers.spacingMD),
              buildHintText(l10n.otpPinSaved),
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
        title: l10n.otpLength,
        value: '$_length',
        values: const [4, 6, 8],
        getText: (item) => '$item',
        onSelected: (item) => setState(() {
          _length = item;
          _controller.clear();
          _wrongCode = false;
          _verified = false;
        }),
      ),
      buildSwitchProperty(
        title: l10n.otpObscure,
        value: _obscure,
        onChanged: (v) => setState(() => _obscure = v),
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
        value: _wrongCode,
        onChanged: (v) => setState(() => _wrongCode = v),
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
}
