import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../inputs/sdga_form_field_error_semantics.dart';

/// A [FormField] that contains a [SDGACheckbox.layout].
///
/// This is a convenience widget that wraps a labelled [SDGACheckbox] in a
/// [FormField], so a checkbox, such as an "I accept the terms and
/// conditions" checkbox that must be checked, joins the validation of a
/// [Form]. Its value is whether the checkbox is checked.
///
/// The [validator]'s error is shown as the checkbox's alert message (see
/// [SDGACheckbox.alertMessage]), below the label and the [helperText]. To
/// show a custom widget instead, provide [errorBuilder]; its result is shown
/// below the checkbox.
///
/// A [Form] ancestor is not required. The [Form] allows one to save, reset,
/// or validate multiple fields at once. To use without a [Form], pass a
/// `GlobalKey<FormFieldState<bool>>` to the constructor and use
/// [GlobalKey.currentState] to save or reset the form field.
///
/// ```dart
/// SDGACheckboxFormField(
///   labelText: 'I accept the terms and conditions',
///   validator: (bool? value) =>
///       value == true ? null : 'Please accept the terms and conditions',
///   onSaved: (bool? value) {},
/// )
/// ```
///
/// ## Following a value held by a parent
///
/// When whether the box is checked lives outside the field, for example in a
/// cubit or a bloc, pass it as [value] instead of [initialValue]. The field
/// follows [value] when it changes: whenever a rebuild passes a [value] that
/// is different (`!=`) from the previous one, the field takes it, as with
/// [FormFieldState.setValue], and the checkbox shows it. This is how an
/// agreement is unchecked again when another field changes. A change to null
/// unchecks the box (or makes a [tristate] one indeterminate). This doesn't
/// call [onChanged] and doesn't count as user interaction, so
/// [AutovalidateMode.onUserInteraction] doesn't validate because of it.
///
/// A user check still calls [onChanged]. Report it to the parent, which then
/// passes the new [value]; if the parent doesn't change [value], the field
/// keeps the user's choice. [FormFieldState.reset] puts the current [value]
/// back in the field.
///
/// ```dart
/// BlocBuilder<RequestCubit, RequestState>(
///   builder: (BuildContext context, RequestState state) =>
///       SDGACheckboxFormField(
///         labelText: 'I confirm the amount above',
///         // false again whenever the cubit resets it, such as when the
///         // amount changes.
///         value: state.amountConfirmed,
///         onChanged: context.read<RequestCubit>().amountConfirmedChanged,
///         validator: (bool? value) =>
///             value == true ? null : 'Please confirm the amount',
///       ),
/// )
/// ```
///
/// When [enabled] is false, the checkbox is disabled and the form field is
/// not autovalidated (see [FormField.enabled]).
///
/// For a documentation about the various parameters, see [SDGACheckbox].
class SDGACheckboxFormField extends FormField<bool> {
  /// Creates a [FormField] that contains a [SDGACheckbox.layout].
  ///
  /// Either [label] or [labelText] must be provided. [initialValue] can only
  /// be null if [tristate] is true. Give at most one of [value] and
  /// [initialValue].
  SDGACheckboxFormField({
    super.key,
    this.value,
    bool? initialValue = false,
    this.onChanged,
    bool tristate = false,
    bool readonly = false,
    FocusNode? focusNode,
    bool autofocus = false,
    SDGAToggleableStyle style = SDGAToggleableStyle.brand,
    SDGACheckBoxSize size = SDGACheckBoxSize.medium,
    String? semanticLabel,
    bool disableRipple = false,
    bool disableFocusBorder = false,
    Widget? label,
    String? labelText,
    String? helperText,
    super.onSaved,
    super.validator,
    super.errorBuilder,
    super.forceErrorText,
    super.enabled,
    AutovalidateMode? autovalidateMode,
    super.restorationId,
  }) : assert(tristate || initialValue != null),
       assert(
         label != null || labelText != null,
         'You need to provide either label or labelText',
       ),
       // initialValue's default (false), or null for a tristate field that
       // starts indeterminate, can be given with value.
       assert(
         value == null ||
             initialValue == false ||
             (tristate && initialValue == null),
         'Give either value or initialValue, not both.',
       ),
       _tristate = tristate,
       super(
         initialValue: value ?? initialValue,
         autovalidateMode: autovalidateMode ?? AutovalidateMode.disabled,
         builder: (FormFieldState<bool> field) {
           void onChangedHandler(bool? value) {
             field.didChange(value);
             onChanged?.call(value);
           }

           final String? errorText = field.errorText;
           final bool customError = errorText != null && errorBuilder != null;
           final Widget checkbox = SDGACheckbox.layout(
             value: field.value,
             onChanged: field.widget.enabled ? onChangedHandler : null,
             tristate: tristate,
             readonly: readonly,
             focusNode: focusNode,
             autofocus: autofocus,
             style: style,
             size: size,
             semanticLabel: semanticLabel,
             disableRipple: disableRipple,
             disableFocusBorder: disableFocusBorder,
             label: label,
             labelText: labelText,
             helperText: helperText,
             alertMessage: customError ? null : errorText,
           );
           if (!customError) return checkbox;
           return Column(
             mainAxisSize: MainAxisSize.min,
             crossAxisAlignment: CrossAxisAlignment.stretch,
             children: <Widget>[
               checkbox,
               SDGAFormFieldErrorSemantics(
                 child: errorBuilder(field.context, errorText),
               ),
             ],
           );
         },
       );

  /// Called when the user checks or unchecks the checkbox, after the form
  /// field's value changes. See [SDGACheckbox.onChanged].
  final ValueChanged<bool?>? onChanged;

  /// Whether the box is checked, held by a parent, which the field follows
  /// when it changes.
  ///
  /// When non-null at creation, it is the field's initial value (do not
  /// also give [initialValue]). Whenever a later build passes a [value]
  /// that is different (`!=`) from the previous one, the field takes it,
  /// as with [FormFieldState.setValue]: the checkbox shows it, a null
  /// [value] unchecks it (or, when `tristate` is true, makes it
  /// indeterminate), and [onChanged] is not called.
  /// [FormFieldState.reset] returns to the current [value].
  ///
  /// The field keeps a user's choice until [value] changes, so report it to
  /// the parent in [onChanged].
  ///
  /// A null [value] when the field is created can't be told apart from not
  /// using [value], so a tristate checkbox then starts from [initialValue]
  /// (unchecked by default). To start indeterminate, also pass
  /// `initialValue: null`.
  final bool? value;

  final bool _tristate;

  @override
  FormFieldState<bool> createState() => _SDGACheckboxFormFieldState();
}

class _SDGACheckboxFormFieldState extends FormFieldState<bool> {
  /// Whether the field has been given a [SDGACheckboxFormField.value], so
  /// that [reset] returns to it.
  bool _followsValue = false;

  @override
  SDGACheckboxFormField get widget => super.widget as SDGACheckboxFormField;

  /// The field's value for the parent's value: null is unchecked unless the
  /// checkbox is tristate.
  bool? get _parentValue => widget.value ?? (widget._tristate ? null : false);

  @override
  void initState() {
    super.initState();
    _followsValue = widget.value != null;
  }

  @override
  void didUpdateWidget(SDGACheckboxFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Follows the parent's value when it changes.
    if (widget.value != oldWidget.value) {
      _followsValue = true;
      setValue(_parentValue);
    }
  }

  @override
  void reset() {
    super.reset();
    // FormFieldState.reset puts back initialValue, which falls back to the
    // initialValue parameter (false by default) when value is null; set the
    // current value explicitly so a parent-held value always wins, null on a
    // tristate checkbox included.
    if (_followsValue) setValue(_parentValue);
  }
}
