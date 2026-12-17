// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// A [FormField] that contains a [SDGADropdownInput].
///
/// This is a convenience widget that wraps a single-selection
/// [SDGADropdownInput] in a [FormField], the way [SDGATextFormField] wraps a
/// [SDGATextField]. Its value is the value of the selected item, or null when
/// nothing is selected.
///
/// The dropdown is driven by the form field's value (see
/// [SDGADropdownInput.value]), so [FormFieldState.reset] puts the
/// [initialValue] back in the field, and clears it when [initialValue] is
/// null.
///
/// A [Form] ancestor is not required. The [Form] allows one to save, reset,
/// or validate multiple fields at once. To use without a [Form], pass a
/// `GlobalKey<FormFieldState<T>>` to the constructor and use
/// [GlobalKey.currentState] to save or reset the form field.
///
/// By default the [validator]'s error string is shown with the standard SDGA
/// error styling, in place of the [helperText], and the border turns red. To
/// show a custom widget instead, provide [errorBuilder]; its result is passed
/// to [SDGADropdownInput.error].
///
/// ```dart
/// SDGADropdownFormField<String>(
///   label: const SDGALabel('City', required: true),
///   hintText: 'Select',
///   items: const <SDGADropdownItem<String>>[
///     SDGADropdownItem<String>(value: 'RUH', label: 'Riyadh'),
///     SDGADropdownItem<String>(value: 'JED', label: 'Jeddah'),
///   ],
///   validator: (String? value) =>
///       value == null ? 'Please select a city' : null,
///   onSaved: (String? value) {},
/// )
/// ```
///
/// ## Following a value held by a parent
///
/// When the selection lives outside the field, for example in a cubit or a
/// bloc, pass it as [value] instead of [initialValue]. The field follows
/// [value] when it changes: whenever a rebuild passes a [value] that is
/// different (`!=`) from the previous one, the field takes it, as with
/// [FormFieldState.setValue], and the dropdown shows it. A change to null
/// clears the field. This doesn't call [onSelected] and doesn't count as
/// user interaction, so [AutovalidateMode.onUserInteraction] doesn't
/// validate because of it.
///
/// A user pick still calls [onSelected]. Report it to the parent, which then
/// passes the new [value]; if the parent doesn't change [value], the field
/// keeps the user's pick. [FormFieldState.reset] puts the current [value]
/// back in the field.
///
/// ```dart
/// BlocBuilder<AddressCubit, AddressState>(
///   builder: (BuildContext context, AddressState state) =>
///       SDGADropdownFormField<String>(
///         labelText: 'City',
///         items: cities,
///         value: state.city, // followed when the cubit emits a new city
///         onSelected: context.read<AddressCubit>().citySelected,
///         validator: (String? value) =>
///             value == null ? 'Please select a city' : null,
///       ),
/// )
/// ```
///
/// Unlike the `value` parameter of Material's [DropdownButtonFormField],
/// which was only the initial value (and is deprecated in favour of
/// `initialValue`), [value] here follows the parent.
///
/// When [enabled] is false, the dropdown is disabled and the form field is
/// not autovalidated (see [FormField.enabled]).
///
/// For a documentation about the various parameters, see
/// [SDGADropdownInput].
class SDGADropdownFormField<T> extends FormField<T> {
  /// Creates a [FormField] that contains a single-selection
  /// [SDGADropdownInput].
  ///
  /// Give at most one of [value] and [initialValue].
  SDGADropdownFormField({
    super.key,
    this.value,
    T? initialValue,
    required List<SDGADropdownItem<T>>? items,
    this.onSelected,
    bool readOnly = false,
    bool addClearButton = false,
    bool autofocus = false,
    bool canRequestFocus = true,
    FocusNode? focusNode,
    WidgetStatesController? statesController,
    SDGAInputDecorationStyle style = SDGAInputDecorationStyle.filledDefault,
    SDGAInputSize size = SDGAInputSize.large,
    Widget? label,
    String? labelText,
    Widget? helper,
    String? helperText,
    int? helperMaxLines,
    String? hintText,
    TextDirection? hintTextDirection,
    int? hintMaxLines,
    Duration? hintFadeDuration,
    int? errorMaxLines,
    List<SDGADropdownItem<T>> Function(String value)? onFilter,
    String Function(T? selectedItem)? customizeSelectionText,
    bool useBuilder = false,
    Widget? customSuffixIcon,
    TextOverflow? overflow = TextOverflow.ellipsis,
    int? maxLines = 1,
    bool wrapMenuItems = false,
    super.onSaved,
    super.validator,
    super.errorBuilder,
    super.forceErrorText,
    super.enabled,
    AutovalidateMode? autovalidateMode,
    super.restorationId,
  }) : assert(
         value == null || initialValue == null,
         'Give either value or initialValue, not both.',
       ),
       super(
         initialValue: value ?? initialValue,
         autovalidateMode: autovalidateMode ?? AutovalidateMode.disabled,
         builder: (FormFieldState<T> field) {
           void onSelectedHandler(T? value) {
             field.didChange(value);
             onSelected?.call(value);
           }

           final String? errorText = field.errorText;
           return SDGADropdownInput<T>(
             // Controlled by the form field's value. Until it has a value the
             // dropdown is uncontrolled and empty, which is the same thing.
             value: field.value,
             onSelected: onSelectedHandler,
             items: items,
             enabled: field.widget.enabled,
             readOnly: readOnly,
             addClearButton: addClearButton,
             autofocus: autofocus,
             canRequestFocus: canRequestFocus,
             focusNode: focusNode,
             statesController: statesController,
             style: style,
             size: size,
             label: label,
             labelText: labelText,
             helper: helper,
             helperText: helperText,
             helperMaxLines: helperMaxLines,
             hintText: hintText,
             hintTextDirection: hintTextDirection,
             hintMaxLines: hintMaxLines,
             hintFadeDuration: hintFadeDuration,
             error: errorText != null && errorBuilder != null
                 ? errorBuilder(field.context, errorText)
                 : null,
             errorText: errorBuilder == null ? errorText : null,
             errorMaxLines: errorMaxLines,
             onFilter: onFilter,
             customizeSelectionText: customizeSelectionText,
             useBuilder: useBuilder,
             customSuffixIcon: customSuffixIcon,
             overflow: overflow,
             maxLines: maxLines,
             wrapMenuItems: wrapMenuItems,
           );
         },
       );

  /// Called when the user selects an item, or clears the selection, after
  /// the form field's value changes. See [SDGADropdownInput.onSelected].
  final ValueChanged<T?>? onSelected;

  /// The value held by a parent, which the field follows when it changes.
  ///
  /// When non-null at creation, it is the field's initial value (do not
  /// also give [initialValue]). Whenever a later build passes a [value]
  /// that is different (`!=`) from the previous one, the field takes it,
  /// as with [FormFieldState.setValue]: the dropdown shows it, a null
  /// [value] clears it, and [onSelected] is not called.
  /// [FormFieldState.reset] returns to the current [value].
  ///
  /// The field keeps a user's pick until [value] changes, so report the
  /// pick to the parent in [onSelected].
  ///
  /// Unlike the deprecated `value` of Material's [DropdownButtonFormField],
  /// which was only the initial value, this one follows the parent.
  final T? value;

  @override
  FormFieldState<T> createState() => _SDGADropdownFormFieldState<T>();
}

class _SDGADropdownFormFieldState<T> extends FormFieldState<T> {
  @override
  SDGADropdownFormField<T> get widget =>
      super.widget as SDGADropdownFormField<T>;

  @override
  void didUpdateWidget(SDGADropdownFormField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Follows the parent's value when it changes. reset() needs nothing
    // more: the widget's initialValue is the current value.
    if (widget.value != oldWidget.value) {
      setValue(widget.value);
    }
  }
}
