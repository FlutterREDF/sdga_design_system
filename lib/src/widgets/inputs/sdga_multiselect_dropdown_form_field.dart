import 'package:flutter/foundation.dart' show listEquals;
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// A [FormField] that contains a [SDGADropdownInput.multiselect].
///
/// This is the multiple-selection counterpart of [SDGADropdownFormField]: it
/// wraps a [SDGADropdownInput.multiselect] in a [FormField], so the dropdown
/// joins the validation of a [Form]. Its value is the list of selected
/// values, in the order of [SDGADropdownInput.items], and is empty (never
/// null) when nothing is selected.
///
/// The dropdown is driven by the form field's value (see
/// [SDGADropdownInput.values]), so [FormFieldState.reset] puts the
/// [initialValue] back in the field, and clears it when [initialValue] is
/// null or empty.
///
/// A [Form] ancestor is not required. The [Form] allows one to save, reset,
/// or validate multiple fields at once. To use without a [Form], pass a
/// `GlobalKey<FormFieldState<List<T>>>` to the constructor and use
/// [GlobalKey.currentState] to save or reset the form field.
///
/// By default the [validator]'s error string is shown with the standard SDGA
/// error styling, in place of the [helperText], and the border turns red. To
/// show a custom widget instead, provide [errorBuilder]; its result is passed
/// to [SDGADropdownInput.error].
///
/// ```dart
/// SDGAMultiselectDropdownFormField<String>(
///   label: const SDGALabel('Languages', required: true),
///   hintText: 'Select',
///   items: const <SDGADropdownItem<String>>[
///     SDGADropdownItem<String>(value: 'ar', label: 'Arabic'),
///     SDGADropdownItem<String>(value: 'en', label: 'English'),
///     SDGADropdownItem<String>(value: 'fr', label: 'French'),
///   ],
///   validator: (List<String>? values) => values == null || values.isEmpty
///       ? 'Please select at least one language'
///       : null,
///   onSaved: (List<String>? values) {},
/// )
/// ```
///
/// ## Following a value held by a parent
///
/// When the selection lives outside the field, for example in a cubit or a
/// bloc, pass it as [value] instead of [initialValue]. The field follows
/// [value] when it changes: whenever a rebuild passes a [value] whose
/// elements differ from the previous one's (compared with [listEquals]),
/// the field takes it, as with [FormFieldState.setValue], and the dropdown
/// shows it. A change to null or to an empty list clears the field. This
/// doesn't call [onMultiSelected] and doesn't count as user interaction, so
/// [AutovalidateMode.onUserInteraction] doesn't validate because of it.
///
/// A user pick still calls [onMultiSelected]. Report it to the parent,
/// which then passes the new [value]; if the parent doesn't change [value],
/// the field keeps the user's picks. [FormFieldState.reset] puts the current
/// [value] back in the field.
///
/// ```dart
/// BlocBuilder<ProfileCubit, ProfileState>(
///   builder: (BuildContext context, ProfileState state) =>
///       SDGAMultiselectDropdownFormField<String>(
///         labelText: 'Languages',
///         items: languages,
///         value: state.languages, // followed when the cubit emits new ones
///         onMultiSelected: context.read<ProfileCubit>().languagesSelected,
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
/// [SDGADropdownInput.multiselect].
class SDGAMultiselectDropdownFormField<T> extends FormField<List<T>> {
  /// Creates a [FormField] that contains a [SDGADropdownInput.multiselect].
  ///
  /// A null [initialValue] is the same as an empty list. Give at most one
  /// of [value] and [initialValue].
  SDGAMultiselectDropdownFormField({
    super.key,
    this.value,
    List<T>? initialValue,
    required List<SDGADropdownItem<T>>? items,
    this.onMultiSelected,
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
    String Function(List<T> selectedItems)? customizeSelectionsText,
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
         initialValue: List<T>.unmodifiable(value ?? initialValue ?? <T>[]),
         autovalidateMode: autovalidateMode ?? AutovalidateMode.disabled,
         builder: (FormFieldState<List<T>> field) {
           void onMultiSelectedHandler(List<T> values) {
             field.didChange(List<T>.unmodifiable(values));
             onMultiSelected?.call(field.value!);
           }

           final String? errorText = field.errorText;
           return SDGADropdownInput<T>.multiselect(
             // Always controlled by the form field's value, so an empty list
             // after a reset clears the field.
             values: field.value ?? <T>[],
             onMultiSelected: onMultiSelectedHandler,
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
             customizeSelectionsText: customizeSelectionsText,
             useBuilder: useBuilder,
             customSuffixIcon: customSuffixIcon,
             overflow: overflow,
             maxLines: maxLines,
             wrapMenuItems: wrapMenuItems,
           );
         },
       );

  /// Called when the user selects or unselects an item, or clears the
  /// selection, after the form field's value changes. See
  /// [SDGADropdownInput.onMultiSelected].
  final ValueChanged<List<T>>? onMultiSelected;

  /// The values held by a parent, which the field follows when they change.
  ///
  /// When non-null at creation, they are the field's initial value (do not
  /// also give [initialValue]). Whenever a later build passes a [value]
  /// whose elements differ from the previous one's (compared with
  /// [listEquals]), the field takes it, as with [FormFieldState.setValue]:
  /// the dropdown shows it, a null or empty [value] clears it, and
  /// [onMultiSelected] is not called. [FormFieldState.reset] returns to the
  /// current [value].
  ///
  /// The field keeps a user's picks until [value] changes, so report them to
  /// the parent in [onMultiSelected].
  ///
  /// Unlike the deprecated `value` of Material's [DropdownButtonFormField],
  /// which was only the initial value, this one follows the parent.
  final List<T>? value;

  @override
  FormFieldState<List<T>> createState() =>
      _SDGAMultiselectDropdownFormFieldState<T>();
}

class _SDGAMultiselectDropdownFormFieldState<T>
    extends FormFieldState<List<T>> {
  @override
  SDGAMultiselectDropdownFormField<T> get widget =>
      super.widget as SDGAMultiselectDropdownFormField<T>;

  @override
  void didUpdateWidget(SDGAMultiselectDropdownFormField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Follows the parent's values when they change. reset() needs nothing
    // more: the widget's initialValue is the current value.
    if (!listEquals(widget.value, oldWidget.value)) {
      setValue(List<T>.unmodifiable(widget.value ?? <T>[]));
    }
  }
}
