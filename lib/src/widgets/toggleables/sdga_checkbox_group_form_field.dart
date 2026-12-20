import 'package:flutter/foundation.dart' show setEquals;
import 'package:material_ui/material_ui.dart';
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
/// ## Following a value held by a parent
///
/// When the checked values live outside the field, for example in a cubit
/// or a bloc, pass them as [value] instead of [initialValue]. The field
/// follows [value] when it changes: whenever a rebuild passes a [value]
/// whose elements differ ([setEquals]) from the previous one, the field
/// takes it, as with [FormFieldState.setValue], and the checkboxes show it.
/// A change to null or an empty set unchecks every checkbox. This doesn't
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
///       SDGACheckboxGroupFormField<String>(
///         labelText: 'Services',
///         options: services,
///         value: state.services, // followed when the cubit emits new ones
///         onChanged: context.read<RequestCubit>().servicesChanged,
///       ),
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
  /// specified. Give at most one of [value] and [initialValue].
  ///
  /// [direction] is the axis the checkboxes are laid out along. By default
  /// they are stacked, each as wide as the field. [Axis.horizontal] puts them
  /// side by side, for a few short options: each checkbox is as wide as its
  /// label, they start at the start edge (the right in RTL), and they wrap
  /// onto more lines when there is no room. The gap between two checkboxes
  /// is 24 from one label to the next checkbox, and 8 between lines as
  /// between stacked checkboxes. The error still lines up with the first
  /// checkbox's label, and the keyboard and screen reader order is the order
  /// of [options].
  /// Side by side, each option is measured at its intrinsic width, so a
  /// custom `label` must support intrinsic sizing (a [LayoutBuilder] in it
  /// throws); `labelText` always does.
  SDGACheckboxGroupFormField({
    super.key,
    required List<SDGACheckboxGroupOption<T>> options,
    Set<T>? value,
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
    Axis direction = Axis.vertical,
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
  }) : // A copy, so a set the parent changes in place and passes again is
       // still seen as a change.
       value = value == null ? null : Set<T>.unmodifiable(value),
       assert(
         options.map((o) => o.value).toSet().length == options.length,
         'All values within the options must be unique',
       ),
       assert(
         !(label != null && labelText != null),
         'Declaring both label and labelText is not supported.',
       ),
       assert(
         value == null || initialValue == null,
         'Give either value or initialValue, not both.',
       ),
       super(
         initialValue: Set<T>.unmodifiable(value ?? initialValue ?? <T>{}),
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
               sdgaToggleableGroupOptions(
                 direction: direction,
                 options: <Widget>[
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
                 ],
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

  /// The checked values held by a parent, which the field follows when they
  /// change.
  ///
  /// When non-null at creation, it is the field's initial value (do not
  /// also give [initialValue]). Whenever a later build passes a [value]
  /// whose elements differ ([setEquals]) from the previous one, the field
  /// takes it, as with [FormFieldState.setValue]: the checkboxes show it, a
  /// null or empty [value] unchecks them all, and [onChanged] is not called.
  /// [FormFieldState.reset] returns to the current [value].
  ///
  /// The field keeps a user's choice until [value] changes, so report it to
  /// the parent in [onChanged].
  final Set<T>? value;

  @override
  FormFieldState<Set<T>> createState() => _SDGACheckboxGroupFormFieldState<T>();
}

class _SDGACheckboxGroupFormFieldState<T> extends FormFieldState<Set<T>> {
  @override
  SDGACheckboxGroupFormField<T> get widget =>
      super.widget as SDGACheckboxGroupFormField<T>;

  @override
  void didUpdateWidget(SDGACheckboxGroupFormField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Follows the parent's value when its elements change. reset() needs
    // nothing more: the widget's initialValue is the current value.
    if (!setEquals(widget.value, oldWidget.value)) {
      setValue(Set<T>.unmodifiable(widget.value ?? <T>{}));
    }
  }
}
