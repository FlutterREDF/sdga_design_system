// Derived from Flutter 3.50.3: `TextFormField`
// (packages/flutter/lib/src/material/text_form_field.dart).

// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/src/src.dart';
import 'package:sdga_design_system/src/widgets/inputs/sdga_number_input.dart'
    show SDGANumberInputResync;

/// A [FormField] that contains a [SDGANumberInput].
///
/// This is a convenience widget that wraps a [SDGANumberInput] in a
/// [FormField], the way [SDGATextFormField] wraps a [SDGATextField]. Its
/// value is the number in the field, or null when the field is empty.
///
/// A [Form] ancestor is not required. The [Form] allows one to save, reset,
/// or validate multiple fields at once. To use without a [Form], pass a
/// `GlobalKey<FormFieldState<num>>` to the constructor and use
/// [GlobalKey.currentState] to save or reset the form field.
///
/// The [validator] sees the number as the user typed it, which can be outside
/// [SDGANumberInput.min] and [SDGANumberInput.max] until the field loses the
/// focus, so it can tell the user about the bounds.
///
/// By default the [validator]'s error string is shown with the standard SDGA
/// error styling. To show a custom widget instead, provide [errorBuilder];
/// its result is passed to [SDGAInputDecoration.error].
///
/// ```dart
/// SDGANumberFormField(
///   initialValue: 1,
///   min: 1,
///   max: 10,
///   decoration: const SDGAInputDecoration(labelText: 'Guests'),
///   validator: (num? value) => value == null ? 'Enter a number' : null,
///   onSaved: (num? value) {},
/// )
/// ```
///
/// Like the field, the form field rounds [initialValue] to
/// [SDGANumberInput.decimalPlaces], so [FormFieldState.value], the
/// [validator] and [onSaved] see the number the field shows.
///
/// For a documentation about the various parameters, see [SDGANumberInput].
class SDGANumberFormField extends FormField<num> {
  /// Creates a [FormField] that contains a [SDGANumberInput].
  SDGANumberFormField({
    super.key,
    super.initialValue,
    this.onChanged,
    ValueChanged<num?>? onSubmitted,
    num? min,
    num? max,
    num step = 1,
    this.decimalPlaces = 0,
    SDGAInputDecoration decoration = const SDGAInputDecoration(),
    bool? enabled,
    bool readOnly = false,
    FocusNode? focusNode,
    bool autofocus = false,
    TextInputAction? textInputAction,
    TextAlign textAlign = TextAlign.start,
    bool showButtons = true,
    SDGAInputAffixStyle? buttonStyle,
    String? increaseButtonLabel,
    String? decreaseButtonLabel,
    super.onSaved,
    super.validator,
    super.errorBuilder,
    super.forceErrorText,
    AutovalidateMode? autovalidateMode,
    super.restorationId,
  }) : assert(
         errorBuilder == null || decoration.errorText == null,
         'Declaring both errorBuilder and decoration.errorText is not supported.',
       ),
       super(
         enabled: enabled ?? decoration.enabled,
         autovalidateMode: autovalidateMode ?? AutovalidateMode.disabled,
         builder: (FormFieldState<num> field) {
           SDGAInputDecoration effectiveDecoration = decoration;
           final String? errorText = field.errorText;
           // A custom error widget on the decoration already puts the field
           // in its error state and cannot be combined with errorText, so it
           // wins.
           if (errorText != null && decoration.error == null) {
             effectiveDecoration = errorBuilder != null
                 ? decoration.copyWith(
                     error: errorBuilder(field.context, errorText),
                   )
                 : decoration.copyWith(errorText: errorText);
           }
           void onChangedHandler(num? value) {
             field.didChange(value);
             onChanged?.call(value);
           }

           return SDGANumberInputResync(
             generation: (field as _SDGANumberFormFieldState)._resetCount,
             child: SDGANumberInput(
               value: field.value,
               onChanged: onChangedHandler,
               onSubmitted: onSubmitted,
               min: min,
               max: max,
               step: step,
               decimalPlaces: decimalPlaces,
               decoration: effectiveDecoration,
               enabled: enabled ?? decoration.enabled,
               readOnly: readOnly,
               focusNode: focusNode,
               autofocus: autofocus,
               textInputAction: textInputAction,
               textAlign: textAlign,
               showButtons: showButtons,
               buttonStyle: buttonStyle,
               increaseButtonLabel: increaseButtonLabel,
               decreaseButtonLabel: decreaseButtonLabel,
             ),
           );
         },
       );

  /// Called when the user changes the value. See [SDGANumberInput.onChanged].
  final ValueChanged<num?>? onChanged;

  /// How many digits the user can type after the decimal separator. See
  /// [SDGANumberInput.decimalPlaces].
  final int decimalPlaces;

  @override
  FormFieldState<num> createState() => _SDGANumberFormFieldState();
}

class _SDGANumberFormFieldState extends FormFieldState<num> {
  SDGANumberFormField get _numberFormField =>
      super.widget as SDGANumberFormField;

  // Bumped on reset, so the input shows the value again even when it is
  // the same, clearing text like a lone "-" that isn't a number yet.
  int _resetCount = 0;

  // Rounds the value the way the input does, so the validator and onSaved
  // see the number the field shows.
  void _roundValue() {
    final num? current = value;
    if (current == null) return;
    final int places = _numberFormField.decimalPlaces;
    setValue(
      places == 0
          ? current.round()
          : double.parse(current.toStringAsFixed(places)),
    );
  }

  @override
  void initState() {
    super.initState();
    _roundValue();
  }

  @override
  void reset() {
    super.reset();
    setState(() {
      _resetCount++;
      _roundValue();
    });
    _numberFormField.onChanged?.call(value);
  }
}
