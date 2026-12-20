part of 'sdga_text_form_field.dart';

/// The [SDGALocalizations] of the field state that last built a preset
/// field, for its default error messages: a [FormFieldValidator] gets no
/// context.
class _FieldLocalizations {
  SDGALocalizations value = const SDGALocalizationsEn();
}

/// A [SDGATextFormField] preset whose default validator needs the field's
/// [SDGALocalizations], which [_TextFormFieldState.build] fills in.
abstract interface class _LocalizedTextFormField {
  _FieldLocalizations get _localizations;
}

/// A [SDGATextFormField] for a Saudi mobile number: `+966` before the
/// number, formatted as `5X XXX XXXX` while typing, validated.
///
/// The field:
///
/// - reads left to right in Arabic screens too, with `+966` (the
///   decoration's `prefixText`) on its left and the number after it;
/// - opens the phone keyboard and offers the phone number for autofill
///   ([autofillHints]);
/// - formats the number with [SDGASaudiMobileFormatter]: Eastern Arabic
///   digits become Western, a typed leading `0` and a pasted `+966` are
///   dropped, 9 digits at most;
/// - checks the number ([SDGAValidators.isSaudiMobile]) before [validator]
///   runs: a wrong number fails with [errorInvalidText] or the localized
///   [SDGALocalizations.saudiMobileErrorText] ("Enter a valid mobile
///   number, for example 512345678."); an empty field fails with
///   [errorRequiredText] when given and is left to [validator] otherwise.
///
/// Validating elsewhere, such as in a bloc with your own messages? Pass the
/// message as [forceErrorText]. The built-in check runs only when the
/// field or its `Form` validates, so outside a `Form` it stays quiet.
///
/// The field's value (in [onChanged], [onSaved] and the controller) is the
/// text it shows, such as `50 123 4567`. Get the number to send with
/// [SDGASaudiMobileFormatter.canonical] (`+966501234567`):
///
/// ```dart
/// SDGASaudiMobileFormField(
///   decoration: const SDGAInputDecoration(
///     label: SDGALabel('رقم الجوال', required: true),
///   ),
///   errorRequiredText: 'الرجاء إدخال رقم الجوال',
///   onSaved: (value) =>
///       _mobile = SDGASaudiMobileFormatter.canonical(value ?? ''),
/// )
/// ```
///
/// [decoration] gets `prefixText: '+966'` unless it has a `prefix` or
/// `prefixText`, and the hint `5X XXX XXXX` unless it has a `hintText`.
/// [initialValue] may be in any form the validator accepts
/// (`0501234567`, `+966501234567`); it is shown formatted. Text put into a
/// [controller] isn't formatted: pass it through
/// [SDGASaudiMobileFormatter.format].
///
/// Since 2.0.0.
class SDGASaudiMobileFormField extends SDGATextFormField
    implements _LocalizedTextFormField {
  /// Creates a Saudi mobile number field.
  ///
  /// The other parameters are those of [SDGATextFormField.new].
  SDGASaudiMobileFormField({
    super.key,
    super.controller,
    String? initialValue,
    super.focusNode,
    super.forceErrorText,
    SDGAInputDecoration decoration = const SDGAInputDecoration(),
    super.textInputAction,
    super.autofocus,
    super.readOnly,
    super.onChanged,
    super.onTap,
    super.onTapOutside,
    super.onEditingComplete,
    super.onFieldSubmitted,
    super.onFocusChanged,
    super.onSaved,
    this._validator,
    super.errorBuilder,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    super.scrollPadding,
    Iterable<String> super.autofillHints = const <String>[
      AutofillHints.telephoneNumber,
    ],
    this.errorInvalidText,
    this.errorRequiredText,
  }) : super(
         initialValue: initialValue == null
             ? null
             : SDGASaudiMobileFormatter.format(initialValue),
         decoration: decoration.copyWith(
           prefixText:
               decoration.prefix == null && decoration.prefixText == null
               ? '+966'
               : null,
           hintText: decoration.hintText == null ? '5X XXX XXXX' : null,
           hintTextDirection: decoration.hintTextDirection ?? TextDirection.ltr,
         ),
         keyboardType: TextInputType.phone,
         textDirection: TextDirection.ltr,
         autocorrect: false,
         enableSuggestions: false,
         inputFormatters: const <TextInputFormatter>[
           SDGASaudiMobileFormatter(),
         ],
       );

  /// The error shown when the field has text that isn't a Saudi mobile
  /// number. Defaults to [SDGALocalizations.saudiMobileErrorText] with the
  /// example `512345678`.
  final String? errorInvalidText;

  /// The error shown when the field is empty, for example "الرجاء إدخال
  /// رقم الجوال". When null, an empty field is left to [validator].
  final String? errorRequiredText;

  final FormFieldValidator<String>? _validator;

  @override
  final _FieldLocalizations _localizations = _FieldLocalizations();

  /// Checks the number, then runs the `validator` given to the constructor.
  @override
  FormFieldValidator<String> get validator => _validate;

  String? _validate(String? value) =>
      sdgaValidateText(
        value,
        isValid: SDGAValidators.isSaudiMobile,
        errorInvalidText:
            errorInvalidText ??
            _localizations.value.saudiMobileErrorText('512345678'),
        errorRequiredText: errorRequiredText,
      ) ??
      _validator?.call(value);
}

/// A [SDGATextFormField] for a Saudi IBAN: `SA` and 22 digits, shown in
/// groups of 4 while typing, validated with its checksum.
///
/// The field:
///
/// - reads left to right in Arabic screens too;
/// - formats the IBAN with [SDGASaudiIbanFormatter]: upper case, Western
///   digits, `SA` added when the user types the digits alone, groups of 4
///   (`SA03 8000 0000 6080 1016 7519`), 24 characters at most;
/// - opens a keyboard with Latin letters ([hintLocales]), without
///   autocorrect or suggestions;
/// - checks the IBAN, its checksum included ([SDGAValidators.isSaudiIban]),
///   before [validator] runs: a wrong IBAN fails with [errorInvalidText] or
///   the localized [SDGALocalizations.saudiIbanErrorText] ("Enter a valid
///   IBAN: SA followed by 22 digits."); an empty field fails with
///   [errorRequiredText] when given and is left to [validator] otherwise.
///
/// Validating elsewhere, such as in a bloc with your own messages? Pass the
/// message as [forceErrorText]. The built-in check runs only when the
/// field or its `Form` validates, so outside a `Form` it stays quiet.
///
/// The field's value (in [onChanged], [onSaved] and the controller) is the
/// text it shows, with spaces. Get the IBAN to send with
/// [SDGASaudiIbanFormatter.canonical] (`SA0380000000608010167519`):
///
/// ```dart
/// SDGASaudiIbanFormField(
///   decoration: const SDGAInputDecoration(
///     label: SDGALabel('رقم الآيبان', required: true),
///   ),
///   errorRequiredText: 'الرجاء إدخال رقم الآيبان',
///   onSaved: (value) => _iban = SDGASaudiIbanFormatter.canonical(value ?? ''),
/// )
/// ```
///
/// [decoration] gets the hint `SA00 0000 0000 0000 0000 0000` unless it
/// has a `hintText`. [initialValue] is shown formatted. Text put into a
/// [controller] isn't formatted: pass it through
/// [SDGASaudiIbanFormatter.format].
///
/// Since 2.0.0.
class SDGASaudiIbanFormField extends SDGATextFormField
    implements _LocalizedTextFormField {
  /// Creates a Saudi IBAN field.
  ///
  /// The other parameters are those of [SDGATextFormField.new].
  SDGASaudiIbanFormField({
    super.key,
    super.controller,
    String? initialValue,
    super.focusNode,
    super.forceErrorText,
    SDGAInputDecoration decoration = const SDGAInputDecoration(),
    super.textInputAction,
    super.autofocus,
    super.readOnly,
    super.onChanged,
    super.onTap,
    super.onTapOutside,
    super.onEditingComplete,
    super.onFieldSubmitted,
    super.onFocusChanged,
    super.onSaved,
    this._validator,
    super.errorBuilder,
    super.enabled,
    super.autovalidateMode,
    super.restorationId,
    super.scrollPadding,
    super.autofillHints,
    List<Locale> super.hintLocales = const <Locale>[Locale('en')],
    this.errorInvalidText,
    this.errorRequiredText,
    this.digitsOnly = false,
  }) : super(
         initialValue: initialValue == null
             ? null
             : SDGASaudiIbanFormatter.format(initialValue),
         decoration: decoration.copyWith(
           hintText: decoration.hintText == null
               ? 'SA00 0000 0000 0000 0000 0000'
               : null,
           hintTextDirection: decoration.hintTextDirection ?? TextDirection.ltr,
         ),
         keyboardType: TextInputType.text,
         textCapitalization: TextCapitalization.characters,
         textDirection: TextDirection.ltr,
         autocorrect: false,
         enableSuggestions: false,
         smartDashesType: SmartDashesType.disabled,
         smartQuotesType: SmartQuotesType.disabled,
         inputFormatters: const <TextInputFormatter>[SDGASaudiIbanFormatter()],
       );

  /// The error shown when the field has text that isn't a valid Saudi
  /// IBAN. Defaults to [SDGALocalizations.saudiIbanErrorText].
  final String? errorInvalidText;

  /// The error shown when the field is empty, for example "الرجاء إدخال
  /// رقم الآيبان". When null, an empty field is left to [validator].
  final String? errorRequiredText;

  final FormFieldValidator<String>? _validator;

  @override
  final _FieldLocalizations _localizations = _FieldLocalizations();

  /// Checks the IBAN, then runs the `validator` given to the constructor.
  @override
  FormFieldValidator<String> get validator => _validate;

  /// Whether the 18-character account number after the bank code must be
  /// all digits, as Saudi banks issue them. An IBAN with letters there then
  /// fails with [errorInvalidText], so the field needs no extra
  /// [SDGAValidators.saudiIban] validator. See [SDGAValidators.isSaudiIban].
  ///
  /// Defaults to false: the IBAN registry allows letters.
  final bool digitsOnly;

  String? _validate(String? value) =>
      sdgaValidateText(
        value,
        isValid: (String iban) =>
            SDGAValidators.isSaudiIban(iban, digitsOnly: digitsOnly),
        errorInvalidText:
            errorInvalidText ?? _localizations.value.saudiIbanErrorText,
        errorRequiredText: errorRequiredText,
      ) ??
      _validator?.call(value);
}
