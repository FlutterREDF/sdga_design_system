// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../inputs/sdga_form_field_error_semantics.dart';
import 'sdga_toggleable_alert.dart';
import 'sdga_toggleable_group.dart';

/// An option of a [SDGACheckboxGroupFormField]: one [SDGACheckbox.layout]
/// in the group.
///
/// Either [label] or [labelText] must be provided.
@immutable
class SDGACheckboxGroupOption<T> {
  /// Creates an option of a [SDGACheckboxGroupFormField].
  const SDGACheckboxGroupOption({
    required this.value,
    this.label,
    this.labelText,
    this.helperText,
    this.enabled = true,
  }) : assert(
         label != null || labelText != null,
         'You need to provide either label or labelText',
       );

  /// The value that is in the group's value while this option is checked.
  final T value;

  /// The label of the checkbox. See [SDGACheckbox.label].
  final Widget? label;

  /// The text of the label of the checkbox. See [SDGACheckbox.labelText].
  final String? labelText;

  /// The helper text below the label. See [SDGACheckbox.helperText].
  final String? helperText;

  /// Whether the user can check or uncheck this option.
  ///
  /// A disabled option keeps its value: if it is in the group's value it
  /// stays there.
  final bool enabled;
}

/// A [FormField] that contains a group of [SDGACheckbox.layout]s, one for
/// each of [options], for a multiple-choice question ("select all that
/// apply").
///
/// Its value is the set of the checked options' values, in the order of
/// [options], and is empty (never null) when nothing is checked. Checking an
/// option adds its [SDGACheckboxGroupOption.value] to the set and unchecking
/// removes it.
///
/// The group's [label] (or [labelText]) is shown above the checkboxes and is
/// announced by screen readers as the name of the group; each checkbox is
/// announced with its own label and checked state. A [helperText] for the
/// whole group goes below the label and is read as the group's hint.
///
/// The [validator]'s error is shown once for the whole group, below the
/// checkboxes, with the alert style of [SDGACheckbox.layout]'s
/// `alertMessage`: an error icon and the message in the error colour,
/// lined up with the checkbox labels. To show a custom widget instead,
/// provide [errorBuilder].
///
/// A [Form] ancestor is not required. The [Form] allows one to save, reset,
/// or validate multiple fields at once. To use without a [Form], pass a
/// `GlobalKey<FormFieldState<Set<T>>>` to the constructor and use
/// [GlobalKey.currentState] to save or reset the form field.
///
/// ```dart
/// SDGACheckboxGroupFormField<String>(
///   label: const SDGALabel('Services', required: true),
///   options: const <SDGACheckboxGroupOption<String>>[
///     SDGACheckboxGroupOption<String>(value: 'water', labelText: 'Water'),
///     SDGACheckboxGroupOption<String>(
///       value: 'power',
///       labelText: 'Electricity',
///     ),
///   ],
///   validator: (Set<String>? values) => values == null || values.isEmpty
///       ? 'Please choose at least one service'
///       : null,
///   onSaved: (Set<String>? values) {},
/// )
/// ```
///
/// When [enabled] is false, every checkbox is disabled and the form field is
/// not autovalidated (see [FormField.enabled]).
///
/// For a documentation about the checkbox parameters, see [SDGACheckbox].
class SDGACheckboxGroupFormField<T> extends FormField<Set<T>> {
  /// Creates a [FormField] that contains a group of [SDGACheckbox.layout]s.
  ///
  /// The values of [options] must be unique. A null [initialValue] is the
  /// same as an empty set. Only one of [label] and [labelText] can be
  /// specified.
  SDGACheckboxGroupFormField({
    super.key,
    required List<SDGACheckboxGroupOption<T>> options,
    Set<T>? initialValue,
    this.onChanged,
    Widget? label,
    String? labelText,
    String? semanticLabel,
    String? helperText,
    bool readonly = false,
    SDGAToggleableStyle style = SDGAToggleableStyle.brand,
    SDGACheckBoxSize size = SDGACheckBoxSize.medium,
    bool disableRipple = false,
    EdgeInsetsGeometry errorPadding = const EdgeInsets.all(
      SDGANumbers.spacingXS,
    ),
    super.onSaved,
    super.validator,
    super.errorBuilder,
    super.forceErrorText,
    super.enabled,
    AutovalidateMode? autovalidateMode,
    super.restorationId,
  }) : assert(
         options.map((o) => o.value).toSet().length == options.length,
         'All values within the options must be unique',
       ),
       assert(
         !(label != null && labelText != null),
         'Declaring both label and labelText is not supported.',
       ),
       super(
         initialValue: Set<T>.unmodifiable(initialValue ?? <T>{}),
         autovalidateMode: autovalidateMode ?? AutovalidateMode.disabled,
         builder: (FormFieldState<Set<T>> field) {
           final Set<T> value = field.value ?? <T>{};

           void toggle(T option, bool checked) {
             // Keeps the order of the options, then any value that is not
             // an option (from initialValue or didChange) after them.
             final Set<T> next = <T>{
               for (final SDGACheckboxGroupOption<T> o in options)
                 if (o.value == option ? checked : value.contains(o.value))
                   o.value,
               ...value.where((v) => v != option),
             };
             field.didChange(Set<T>.unmodifiable(next));
             onChanged?.call(field.value!);
           }

           final String? errorText = field.errorText;
           return SDGAToggleableGroup(
             label: label,
             labelText: labelText,
             semanticLabel: semanticLabel,
             helperText: helperText,
             children: <Widget>[
               for (final SDGACheckboxGroupOption<T> option in options)
                 SDGACheckbox.layout(
                   value: value.contains(option.value),
                   onChanged: field.widget.enabled && option.enabled
                       ? (bool? checked) =>
                             toggle(option.value, checked ?? false)
                       : null,
                   readonly: readonly,
                   style: style,
                   size: size,
                   disableRipple: disableRipple,
                   label: option.label,
                   labelText: option.labelText,
                   helperText: option.helperText,
                 ),
               // An empty error marks the group invalid without a message.
               if (errorText != null &&
                   (errorBuilder != null || errorText.isNotEmpty))
                 Padding(
                   padding: errorPadding,
                   child: SDGAFormFieldErrorSemantics(
                     child: errorBuilder != null
                         ? errorBuilder(field.context, errorText)
                         : SDGAToggleableAlert(
                             message: errorText,
                             toggleableWidth: size.size,
                           ),
                   ),
                 ),
             ],
           );
         },
       );

  /// Called when the user checks or unchecks an option, after the form
  /// field's value changes, with the new set of checked values.
  final ValueChanged<Set<T>>? onChanged;
}
