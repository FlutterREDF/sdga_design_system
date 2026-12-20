// Derived from material_ui 1.14.0: `TextFormField`
// (lib/src/text_form_field.dart).

import 'package:material_ui/material_ui.dart';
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
/// ## Following a value held by a parent
///
/// When the number lives outside the field, for example in a cubit or a
/// bloc, pass it as [value] instead of [initialValue]. The field follows
/// [value] when it changes: whenever a rebuild passes a [value] that is
/// different (`!=`) from the previous one, the field takes it, as with
/// [FormFieldState.setValue], rounded to [decimalPlaces] like
/// [initialValue], and the input shows it, replacing what the user typed.
/// A change to null clears the field. This doesn't call [onChanged] and
/// doesn't count as user interaction, so
/// [AutovalidateMode.onUserInteraction] doesn't validate because of it.
///
/// Typing and the step buttons still call [onChanged]. Report the number to
/// the parent, which then passes the new [value]; if the parent doesn't
/// change [value], the field keeps what the user typed.
/// [FormFieldState.reset] puts the current [value] back in the field.
///
/// ```dart
/// BlocBuilder<BookingCubit, BookingState>(
///   builder: (BuildContext context, BookingState state) =>
///       SDGANumberFormField(
///         value: state.guests, // followed when the cubit emits a new count
///         onChanged: context.read<BookingCubit>().guestsChanged,
///         min: 1,
///         max: 10,
///         decoration: const SDGAInputDecoration(labelText: 'Guests'),
///       ),
/// )
/// ```
///
/// For a documentation about the various parameters, see [SDGANumberInput].
class SDGANumberFormField extends FormField<num> {
  /// Creates a [FormField] that contains a [SDGANumberInput].
  ///
  /// Give at most one of [value] and [initialValue].
  SDGANumberFormField({
    super.key,
    this.value,
    num? initialValue,
    this.onChanged,
    ValueChanged<num?>? onSubmitted,
    num? min,
    num? max,
    bool clampOnBlur = true,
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
    bool groupDigits = false,
    EdgeInsets scrollPadding = const EdgeInsets.all(20.0),
    super.onSaved,
    super.validator,
    super.errorBuilder,
    super.forceErrorText,
    AutovalidateMode? autovalidateMode,
    super.restorationId,
  }) : assert(
         value == null || initialValue == null,
         'Give either value or initialValue, not both.',
       ),
       assert(
         errorBuilder == null || decoration.errorText == null,
         'Declaring both errorBuilder and decoration.errorText is not supported.',
       ),
       super(
         initialValue: value ?? initialValue,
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
               clampOnBlur: clampOnBlur,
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
               groupDigits: groupDigits,
               scrollPadding: scrollPadding,
             ),
           );
         },
       );

  /// Creates a [FormField] that contains an [SDGANumberInput.amount]: an
  /// amount of money in Saudi riyals, with the Riyal sign on the left of the
  /// field in both directions, thousands grouped as the user types and no
  /// step buttons. By default it takes amounts from 0 with up to two
  /// decimals.
  ///
  /// The [decoration] must not have a prefix or a suffix: the sign takes
  /// the left one.
  ///
  /// ```dart
  /// SDGANumberFormField.amount(
  ///   decoration: const SDGAInputDecoration(label: SDGALabel('المبلغ')),
  ///   validator: (num? value) =>
  ///       value == null || value == 0 ? 'أدخل المبلغ' : null,
  ///   onSaved: (num? value) => request.amount = value,
  /// )
  /// ```
  SDGANumberFormField.amount({
    Key? key,
    num? value,
    num? initialValue,
    ValueChanged<num?>? onChanged,
    ValueChanged<num?>? onSubmitted,
    num? min = 0,
    num? max,
    bool clampOnBlur = true,
    int decimalPlaces = 2,
    SDGAInputDecoration decoration = const SDGAInputDecoration(),
    bool? enabled,
    bool readOnly = false,
    FocusNode? focusNode,
    bool autofocus = false,
    TextInputAction? textInputAction,
    TextAlign textAlign = TextAlign.start,
    EdgeInsets scrollPadding = const EdgeInsets.all(20.0),
    FormFieldSetter<num>? onSaved,
    FormFieldValidator<num>? validator,
    FormFieldErrorBuilder? errorBuilder,
    String? forceErrorText,
    AutovalidateMode? autovalidateMode,
    String? restorationId,
  }) : this(
         key: key,
         value: value,
         initialValue: initialValue,
         onChanged: onChanged,
         onSubmitted: onSubmitted,
         min: min,
         max: max,
         clampOnBlur: clampOnBlur,
         decimalPlaces: decimalPlaces,
         decoration: _withRiyal(decoration),
         enabled: enabled,
         readOnly: readOnly,
         focusNode: focusNode,
         autofocus: autofocus,
         textInputAction: textInputAction,
         textAlign: textAlign,
         showButtons: false,
         groupDigits: true,
         scrollPadding: scrollPadding,
         onSaved: onSaved,
         validator: validator,
         errorBuilder: errorBuilder,
         forceErrorText: forceErrorText,
         autovalidateMode: autovalidateMode,
         restorationId: restorationId,
       );

  static SDGAInputDecoration _withRiyal(SDGAInputDecoration decoration) {
    assert(
      decoration.prefix == null &&
          decoration.prefixText == null &&
          decoration.suffix == null &&
          decoration.suffixText == null,
      'The Riyal sign takes the prefix or suffix place, so the decoration '
      'of SDGANumberFormField.amount cannot have a prefix or a suffix.',
    );
    return decoration.copyWith(
      prefix: SDGARiyalAffix(
        style: decoration.style == SDGAInputDecorationStyle.filledLighter
            ? SDGAInputAffixStyle.subtle
            : SDGAInputAffixStyle.solid,
      ),
    );
  }

  /// Called when the user changes the value. See [SDGANumberInput.onChanged].
  final ValueChanged<num?>? onChanged;

  /// The number held by a parent, which the field follows when it changes.
  ///
  /// When non-null at creation, it is the field's initial value (do not
  /// also give [initialValue]). Whenever a later build passes a [value]
  /// that is different (`!=`) from the previous one, the field takes it,
  /// as with [FormFieldState.setValue], rounded to [decimalPlaces]: the
  /// input shows it in place of what the user typed, a null [value] clears
  /// it, and [onChanged] is not called. Like [initialValue], it is not
  /// clamped to `min` and `max`, so the [validator] can report it.
  /// [FormFieldState.reset] returns to the current [value].
  ///
  /// The field keeps what the user types until [value] changes, so report
  /// the number to the parent in [onChanged].
  final num? value;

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
  void didUpdateWidget(SDGANumberFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Follows the parent's value when it changes. reset() needs nothing
    // more: the widget's initialValue is the current value.
    // A parent that passes back the value from onChanged is not a change:
    // rewriting the text then would reformat what the user is typing and
    // stop a held step button.
    if (_numberFormField.value != oldWidget.value &&
        _numberFormField.value != value) {
      setValue(_numberFormField.value);
      _roundValue();
      // Makes the input show the new value.
      _resetCount++;
    }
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
