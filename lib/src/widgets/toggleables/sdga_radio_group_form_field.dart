// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../inputs/sdga_form_field_error_semantics.dart';
import 'sdga_radio_group_enabled.dart';
import 'sdga_toggleable_alert.dart';
import 'sdga_toggleable_group.dart';

/// An option of a [SDGARadioGroupFormField.options]: one [SDGARadio.layout]
/// in the group.
///
/// Either [label] or [labelText] must be provided.
@immutable
class SDGARadioGroupOption<T> {
  /// Creates an option of a [SDGARadioGroupFormField.options].
  const SDGARadioGroupOption({
    required this.value,
    this.label,
    this.labelText,
    this.helperText,
    this.enabled = true,
  }) : assert(
         label != null || labelText != null,
         'You need to provide either label or labelText',
       );

  /// The group's value while this option is selected.
  final T value;

  /// The label of the radio. See [SDGARadio.label].
  final Widget? label;

  /// The text of the label of the radio. See [SDGARadio.labelText].
  final String? labelText;

  /// The helper text below the label. See [SDGARadio.helperText].
  final String? helperText;

  /// Whether the user can select this option.
  ///
  /// A disabled option that is the group's value stays selected until
  /// another option is selected.
  final bool enabled;
}

/// A [FormField] that contains a [RadioGroup] of SDGA radios.
///
/// This is a convenience widget that puts the radios in [child] (for example
/// [SDGARadio.layout]s or [SDGARadioListTile]s) in a [RadioGroup] whose
/// value is the form field's value, so the group joins the validation of a
/// [Form]. The radios take no `groupValue` or `onChanged` of their own.
///
/// The [validator]'s error is shown once for the whole group, below [child],
/// with the alert style of [SDGARadio.layout]'s `alertMessage`: an error icon
/// and the message in the error colour. To show a custom widget instead,
/// provide [errorBuilder].
///
/// A [Form] ancestor is not required. The [Form] allows one to save, reset,
/// or validate multiple fields at once. To use without a [Form], pass a
/// `GlobalKey<FormFieldState<T>>` to the constructor and use
/// [GlobalKey.currentState] to save or reset the form field.
///
/// The group's [label] (or [labelText]) is shown above the radios and is
/// announced by screen readers as the name of the group ([semanticLabel]
/// overrides it). A [helperText] for the whole group goes below the label
/// and is read as the group's hint.
///
/// ```dart
/// SDGARadioGroupFormField<String>(
///   label: const SDGALabel('Delivery method', required: true),
///   helperText: 'You can change it until the request is approved.',
///   validator: (String? value) =>
///       value == null ? 'Please choose a delivery method' : null,
///   onSaved: (String? value) {},
///   child: const Column(
///     children: <Widget>[
///       SDGARadio<String>.layout(value: 'home', labelText: 'Home delivery'),
///       SDGARadio<String>.layout(value: 'pickup', labelText: 'Pick up'),
///     ],
///   ),
/// )
/// ```
///
/// When [enabled] is false, every [SDGARadio] and [SDGARadioListTile] in
/// [child] is disabled, whatever its own `enabled`, and the form field is
/// not autovalidated (see [FormField.enabled]). To disable only some radios,
/// set their own `enabled` to false.
///
/// To build the radios from a list of values, use
/// [SDGARadioGroupFormField.options], which makes one [SDGARadio.layout]
/// for each [SDGARadioGroupOption]:
///
/// ```dart
/// SDGARadioGroupFormField<String>.options(
///   label: const SDGALabel('Delivery method', required: true),
///   options: const <SDGARadioGroupOption<String>>[
///     SDGARadioGroupOption<String>(value: 'home', labelText: 'Home delivery'),
///     SDGARadioGroupOption<String>(value: 'pickup', labelText: 'Pick up'),
///   ],
///   validator: (String? value) =>
///       value == null ? 'Please choose a delivery method' : null,
/// )
/// ```
class SDGARadioGroupFormField<T> extends FormField<T> {
  /// Creates a [FormField] that contains a [RadioGroup] of SDGA radios.
  ///
  /// Only one of [label] and [labelText] can be specified.
  SDGARadioGroupFormField({
    super.key,
    required Widget child,
    super.initialValue,
    this.onChanged,
    Widget? label,
    String? labelText,
    String? semanticLabel,
    String? helperText,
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
         !(label != null && labelText != null),
         'Declaring both label and labelText is not supported.',
       ),
       super(
         autovalidateMode: autovalidateMode ?? AutovalidateMode.disabled,
         builder: (FormFieldState<T> field) => _buildGroup<T>(
           field: field,
           onChanged: onChanged,
           label: label,
           labelText: labelText,
           semanticLabel: semanticLabel,
           helperText: helperText,
           errorPadding: errorPadding,
           errorBuilder: errorBuilder,
           child: child,
         ),
       );

  /// Creates a [FormField] that contains a [RadioGroup] with one
  /// [SDGARadio.layout] for each of [options].
  ///
  /// The values of [options] must be unique. Only one of [label] and
  /// [labelText] can be specified.
  ///
  /// [readonly], [style] and [toggleable] apply to every radio; see
  /// [SDGARadio.readonly], [SDGARadio.style] and [SDGARadio.toggleable].
  /// The [validator]'s error lines up with the radio labels.
  ///
  /// When [enabled] is false, every radio is disabled. To disable only some
  /// radios, set [SDGARadioGroupOption.enabled] to false.
  SDGARadioGroupFormField.options({
    super.key,
    required List<SDGARadioGroupOption<T>> options,
    super.initialValue,
    this.onChanged,
    Widget? label,
    String? labelText,
    String? semanticLabel,
    String? helperText,
    bool readonly = false,
    SDGAToggleableStyle style = SDGAToggleableStyle.brand,
    bool toggleable = false,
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
         autovalidateMode: autovalidateMode ?? AutovalidateMode.disabled,
         builder: (FormFieldState<T> field) => _buildGroup<T>(
           field: field,
           onChanged: onChanged,
           label: label,
           labelText: labelText,
           semanticLabel: semanticLabel,
           helperText: helperText,
           errorPadding: errorPadding,
           errorBuilder: errorBuilder,
           child: Column(
             mainAxisSize: MainAxisSize.min,
             crossAxisAlignment: CrossAxisAlignment.stretch,
             children: <Widget>[
               for (final SDGARadioGroupOption<T> option in options)
                 SDGARadio<T>.layout(
                   value: option.value,
                   enabled: option.enabled ? null : false,
                   readonly: readonly,
                   style: style,
                   toggleable: toggleable,
                   label: option.label,
                   labelText: option.labelText,
                   helperText: option.helperText,
                 ),
             ],
           ),
         ),
       );

  static Widget _buildGroup<T>({
    required FormFieldState<T> field,
    required ValueChanged<T?>? onChanged,
    required Widget? label,
    required String? labelText,
    required String? semanticLabel,
    required String? helperText,
    required EdgeInsetsGeometry errorPadding,
    required FormFieldErrorBuilder? errorBuilder,
    required Widget child,
  }) {
    void onChangedHandler(T? value) {
      if (!field.widget.enabled) return;
      field.didChange(value);
      onChanged?.call(value);
    }

    final String? errorText = field.errorText;
    return SDGAToggleableGroup(
      label: label,
      labelText: labelText,
      semanticLabel: semanticLabel,
      helperText: helperText,
      children: <Widget>[
        RadioGroup<T>(
          groupValue: field.value,
          onChanged: onChangedHandler,
          child: SDGARadioGroupEnabled(
            enabled: field.widget.enabled,
            child: child,
          ),
        ),
        // An empty error marks the group invalid without a message.
        if (errorText != null && (errorBuilder != null || errorText.isNotEmpty))
          Padding(
            padding: errorPadding,
            child: SDGAFormFieldErrorSemantics(
              child: errorBuilder != null
                  ? errorBuilder(field.context, errorText)
                  // Lines the message up with the labels of 32px radios.
                  : SDGAToggleableAlert(message: errorText),
            ),
          ),
      ],
    );
  }

  /// Called when the user selects a radio, after the form field's value
  /// changes.
  ///
  /// The value is null when a radio with `toggleable` set to true is
  /// unselected.
  final ValueChanged<T?>? onChanged;
}
