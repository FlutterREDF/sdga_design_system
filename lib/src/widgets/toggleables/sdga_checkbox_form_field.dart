// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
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
/// When [enabled] is false, the checkbox is disabled and the form field is
/// not autovalidated (see [FormField.enabled]).
///
/// For a documentation about the various parameters, see [SDGACheckbox].
class SDGACheckboxFormField extends FormField<bool> {
  /// Creates a [FormField] that contains a [SDGACheckbox.layout].
  ///
  /// Either [label] or [labelText] must be provided. [initialValue] can only
  /// be null if [tristate] is true.
  SDGACheckboxFormField({
    super.key,
    super.initialValue = false,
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
       super(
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
}
