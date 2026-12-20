import 'package:material_ui/material_ui.dart';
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

/// An option of a [SDGARadioGroupFormField.cards]: one
/// [SDGACard.selectable] with a radio ([SDGASelectableIndicator.radio]) in
/// the group.
///
/// Either [title] or [description] must be provided: screen readers name
/// the card's radio button by them.
///
/// Since 2.0.0.
@immutable
class SDGARadioCardOption<T> {
  /// Creates an option of a [SDGARadioGroupFormField.cards].
  const SDGARadioCardOption({
    this.key,
    required this.value,
    this.title,
    this.description,
    this.icon,
    this.child,
    this.headerAction,
    this.enabled = true,
    this.semanticLabel,
  }) : assert(
         title != null || description != null || semanticLabel != null,
         'An option needs a title, a description or a semanticLabel, so '
         'screen readers can name its radio.',
       );

  /// The key of this option's card ([SDGACard.selectable]), for example a
  /// [ValueKey] to find the card in widget tests.
  final Key? key;

  /// The group's value while this card is selected.
  final T value;

  /// The title of the card, usually a short [Text]. See [SDGACard.title].
  ///
  /// Without a title, the [description] comes first: the radio sits at the
  /// end of its first line, and screen readers name the card by it.
  final Widget? title;

  /// The description below the title. See [SDGACard.description].
  final Widget? description;

  /// The icon above the title. See [SDGACard.icon].
  final Widget? icon;

  /// Content below the description, such as a fee. See [SDGACard.child].
  ///
  /// It is part of the card's radio button for screen readers (without a
  /// [headerAction]), so it mustn't hold buttons or links: put an action in
  /// [headerAction].
  final Widget? child;

  /// An action at the end of the card's title row, such as a "View details"
  /// [SDGALink], before the radio. A tap on it doesn't select the card; it
  /// keeps its own focus and screen reader node. See [SDGACard.headerAction].
  final Widget? headerAction;

  /// Whether the user can select this card.
  ///
  /// A disabled card that is the group's value stays selected until another
  /// card is selected.
  final bool enabled;

  /// The name screen readers give this card's radio, in place of its
  /// [title] and [description].
  ///
  /// An option needs a [title], a [description] or a [semanticLabel]. For
  /// options built from data that may have no text, give a fallback name
  /// here, such as "Option 2 of 3", rather than an empty [description]: an
  /// empty description leaves the radio without a name.
  ///
  /// ```dart
  /// SDGARadioCardOption(
  ///   value: licence,
  ///   title: licence.title == null ? null : Text(licence.title!),
  ///   semanticLabel: licence.title ?? 'Licence ${i + 1} of ${licences.length}',
  /// )
  /// ```
  ///
  /// Since 2.0.0.
  final String? semanticLabel;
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
///
/// For a short question, such as yes or no, pass `direction: Axis.horizontal`
/// to [SDGARadioGroupFormField.options] to put the radios side by side.
///
/// ## Following a value held by a parent
///
/// When the selection lives outside the field, for example in a cubit or a
/// bloc, pass it as [value] instead of [initialValue]. The field follows
/// [value] when it changes: whenever a rebuild passes a [value] that is
/// different (`!=`) from the previous one, the field takes it, as with
/// [FormFieldState.setValue], and the radios show it. A change to null
/// clears the selection. This doesn't call [onChanged] and doesn't count as
/// user interaction, so [AutovalidateMode.onUserInteraction] doesn't
/// validate because of it.
///
/// A user selection still calls [onChanged]. Report it to the parent, which
/// then passes the new [value]; if the parent doesn't change [value], the
/// field keeps the user's selection. [FormFieldState.reset] puts the current
/// [value] back in the field.
///
/// ```dart
/// BlocBuilder<RequestCubit, RequestState>(
///   builder: (BuildContext context, RequestState state) =>
///       SDGARadioGroupFormField<bool>.options(
///         labelText: 'Is the applicant the owner?',
///         direction: Axis.horizontal,
///         options: const <SDGARadioGroupOption<bool>>[
///           SDGARadioGroupOption<bool>(value: true, labelText: 'Yes'),
///           SDGARadioGroupOption<bool>(value: false, labelText: 'No'),
///         ],
///         // Followed when the cubit emits a new answer, or clears it.
///         value: state.isOwner,
///         onChanged: context.read<RequestCubit>().isOwnerChanged,
///         validator: (bool? value) =>
///             value == null ? 'Please answer the question' : null,
///       ),
/// )
/// ```
class SDGARadioGroupFormField<T> extends FormField<T> {
  /// Creates a [FormField] that contains a [RadioGroup] of SDGA radios.
  ///
  /// Only one of [label] and [labelText] can be specified. Give at most one
  /// of [value] and [initialValue].
  ///
  /// `errorPadding` places the error below [child]. The default lines it up
  /// with [SDGARadio.layout]s placed directly in [child].
  ///
  /// For a single choice between cards, such as picking a licence, make
  /// each option an [SDGACard.selectable] with
  /// [SDGASelectableIndicator.radio], and read the group's value and
  /// `onChanged` with [RadioGroup.maybeOf] in a [Builder]. Pass
  /// `errorPadding: EdgeInsets.symmetric(vertical: SDGANumbers.spacingXS)`
  /// so the error starts at the cards' edge (its icon is centred in a 32px
  /// box, 4px in from the edge):
  ///
  /// ```dart
  /// SDGARadioGroupFormField<Licence>(
  ///   label: const SDGALabel('Licence type', required: true),
  ///   errorPadding: const EdgeInsets.symmetric(
  ///     vertical: SDGANumbers.spacingXS,
  ///   ),
  ///   validator: (Licence? value) =>
  ///       value == null ? 'Please choose a licence type' : null,
  ///   child: Builder(
  ///     builder: (BuildContext context) {
  ///       final RadioGroupRegistry<Licence> group =
  ///           RadioGroup.maybeOf<Licence>(context)!;
  ///       return Column(
  ///         spacing: SDGANumbers.spacingMD,
  ///         children: <Widget>[
  ///           for (final Licence licence in Licence.values)
  ///             SDGACard.selectable(
  ///               indicator: SDGASelectableIndicator.radio,
  ///               effect: SDGACardEffect.stroke,
  ///               title: Text(licence.title),
  ///               isSelected: group.groupValue == licence,
  ///               onSelectionChanged: (_) => group.onChanged(licence),
  ///             ),
  ///         ],
  ///       );
  ///     },
  ///   ),
  /// )
  /// ```
  ///
  /// The cards are disabled with the field when [enabled] is false.
  ///
  /// [SDGARadioGroupFormField.cards] builds such cards from a list of
  /// options, and adds the radio group's keyboard handling.
  SDGARadioGroupFormField({
    super.key,
    required Widget child,
    this.value,
    T? initialValue,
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
       assert(
         value == null || initialValue == null,
         'Give either value or initialValue, not both.',
       ),
       super(
         initialValue: value ?? initialValue,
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
  /// The values of [options] must be unique: no two may be equal under
  /// `==`, as the group selects by `==`. Mind a data class whose `==`
  /// compares one id that can be null, or isn't unique. Only one of [label] and
  /// [labelText] can be specified. Give at most one of [value] and
  /// [initialValue].
  ///
  /// [readonly], [style] and [toggleable] apply to every radio; see
  /// [SDGARadio.readonly], [SDGARadio.style] and [SDGARadio.toggleable].
  /// The [validator]'s error lines up with the radio labels.
  ///
  /// [direction] is the axis the radios are laid out along. By default they
  /// are stacked, each as wide as the field. [Axis.horizontal] puts them side
  /// by side, for a short question such as yes or no: each radio is as wide
  /// as its label, they start at the start edge (the right in RTL), and they
  /// wrap onto more lines when there is no room. The gap between two radios
  /// is 24 from one label to the next radio, and 8 between lines as between
  /// stacked radios. The error still lines up with the first radio's label,
  /// and the keyboard and screen reader order is the order of [options].
  /// Side by side, each option is measured at its intrinsic width, so a
  /// custom `label` must support intrinsic sizing (a [LayoutBuilder] in it
  /// throws); `labelText` always does.
  ///
  /// When [enabled] is false, every radio is disabled. To disable only some
  /// radios, set [SDGARadioGroupOption.enabled] to false.
  SDGARadioGroupFormField.options({
    super.key,
    required List<SDGARadioGroupOption<T>> options,
    this.value,
    T? initialValue,
    this.onChanged,
    Widget? label,
    String? labelText,
    String? semanticLabel,
    String? helperText,
    bool readonly = false,
    SDGAToggleableStyle style = SDGAToggleableStyle.brand,
    bool toggleable = false,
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
  }) : assert(
         options.map((o) => o.value).toSet().length == options.length,
         'Two options have equal values (==). Each option needs its own '
         'value, as RadioGroup selects by ==: a class whose == compares a '
         'nullable id makes two items with a null id equal.',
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
         initialValue: value ?? initialValue,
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
           child: sdgaToggleableGroupOptions(
             direction: direction,
             options: <Widget>[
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

  /// Creates a [FormField] that contains a [RadioGroup] with one
  /// [SDGACard.selectable] with a radio ([SDGASelectableIndicator.radio]) for
  /// each of [options]: a single choice between cards, such as a licence
  /// type or a delivery method with a description and a fee.
  ///
  /// The values of [options] must be unique: no two may be equal under
  /// `==`, as the group selects by `==`. Mind a data class whose `==`
  /// compares one id that can be null, or isn't unique. Only one of [label] and
  /// [labelText] can be specified. Give at most one of [value] and
  /// [initialValue].
  ///
  /// The cards are stacked, each as wide as the field, [spacing] apart, with
  /// [effect] (a stroke by default). The [validator]'s error is shown below
  /// the last card and starts at the cards' edge.
  ///
  /// The cards work like the radios of a [RadioGroup]: Tab moves the focus
  /// to the selected card (or the first one when none is selected) and then
  /// out of the group, the arrow keys select the next or previous enabled
  /// card, and Space selects the focused card. Screen readers announce each
  /// card as a radio button, in a radio group named by the [label].
  ///
  /// ```dart
  /// SDGARadioGroupFormField<Licence>.cards(
  ///   label: const SDGALabel('Licence type', required: true),
  ///   options: <SDGARadioCardOption<Licence>>[
  ///     for (final Licence licence in Licence.values)
  ///       SDGARadioCardOption<Licence>(
  ///         value: licence,
  ///         title: Text(licence.title),
  ///         description: Text(licence.description),
  ///       ),
  ///   ],
  ///   validator: (Licence? value) =>
  ///       value == null ? 'Please choose a licence type' : null,
  /// )
  /// ```
  ///
  /// When [enabled] is false, every card is disabled. To disable only some
  /// cards, set [SDGARadioCardOption.enabled] to false.
  ///
  /// Since 2.0.0.
  SDGARadioGroupFormField.cards({
    super.key,
    required List<SDGARadioCardOption<T>> options,
    this.value,
    T? initialValue,
    this.onChanged,
    Widget? label,
    String? labelText,
    String? semanticLabel,
    String? helperText,
    SDGACardEffect effect = SDGACardEffect.stroke,
    double spacing = SDGANumbers.spacingMD,
    EdgeInsetsGeometry errorPadding = const EdgeInsets.symmetric(
      vertical: SDGANumbers.spacingXS,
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
         'Two options have equal values (==). Each option needs its own '
         'value, as RadioGroup selects by ==: a class whose == compares a '
         'nullable id makes two items with a null id equal.',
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
         initialValue: value ?? initialValue,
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
             spacing: spacing,
             children: <Widget>[
               for (final SDGARadioCardOption<T> option in options)
                 _SDGARadioCard<T>(
                   // Values are distinct, so each card's state (its focus)
                   // stays with its option when options are reordered.
                   key: _RadioCardKey<T>(option.value),
                   option: option,
                   effect: effect,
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

  /// The value held by a parent, which the field follows when it changes.
  ///
  /// When non-null at creation, it is the field's initial value (do not
  /// also give [initialValue]). Whenever a later build passes a [value]
  /// that is different (`!=`) from the previous one, the field takes it,
  /// as with [FormFieldState.setValue]: the radios show it, a null [value]
  /// clears the selection, and [onChanged] is not called.
  /// [FormFieldState.reset] returns to the current [value].
  ///
  /// The field keeps a user's selection until [value] changes, so report
  /// the selection to the parent in [onChanged].
  final T? value;

  @override
  FormFieldState<T> createState() => _SDGARadioGroupFormFieldState<T>();
}

class _SDGARadioGroupFormFieldState<T> extends FormFieldState<T> {
  @override
  SDGARadioGroupFormField<T> get widget =>
      super.widget as SDGARadioGroupFormField<T>;

  @override
  void didUpdateWidget(SDGARadioGroupFormField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Follows the parent's value when it changes. reset() needs nothing
    // more: the widget's initialValue is the current value.
    if (widget.value != oldWidget.value) {
      setValue(widget.value);
    }
  }
}

/// A card of [SDGARadioGroupFormField.cards]: a radio [SDGACard.selectable]
/// that joins the [RadioGroup] above it as a radio, for its arrow keys,
/// Space and Tab order.
/// Keys a radio card by its option's value, without matching an app's own
/// [ValueKey] of the same value.
@immutable
class _RadioCardKey<T> extends LocalKey {
  const _RadioCardKey(this.value);

  final T value;

  @override
  bool operator ==(Object other) =>
      other is _RadioCardKey<T> && other.value == value;

  @override
  int get hashCode => Object.hash(_RadioCardKey, value);
}

class _SDGARadioCard<T> extends StatefulWidget {
  const _SDGARadioCard({super.key, required this.option, required this.effect});

  final SDGARadioCardOption<T> option;
  final SDGACardEffect effect;

  @override
  State<_SDGARadioCard<T>> createState() => _SDGARadioCardState<T>();
}

class _SDGARadioCardState<T> extends State<_SDGARadioCard<T>>
    with RadioClient<T> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'SDGA radio card');

  /// Whether the field is enabled (see [SDGARadioGroupEnabled]).
  bool _groupEnabled = true;

  @override
  T get radioValue => widget.option.value;

  @override
  bool get tristate => false;

  @override
  bool get enabled => widget.option.enabled && _groupEnabled;

  @override
  FocusNode get focusNode => _focusNode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _groupEnabled = SDGARadioGroupEnabled.of(context);
    registry = RadioGroup.maybeOf<T>(context);
  }

  @override
  void dispose() {
    registry = null;
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SDGARadioCardOption<T> option = widget.option;
    final RadioGroupRegistry<T>? group = registry;
    final String? label = option.semanticLabel;
    return SDGACard.selectable(
      key: option.key,
      indicator: SDGASelectableIndicator.radio,
      effect: widget.effect,
      focusNode: _focusNode,
      icon: option.icon,
      title: label == null
          ? option.title
          : Semantics(
              label: label,
              child: ExcludeSemantics(
                child: option.title ?? const SizedBox.shrink(),
              ),
            ),
      description: label == null || option.description == null
          ? option.description
          : ExcludeSemantics(child: option.description!),
      isSelected: group?.groupValue == option.value,
      onSelectionChanged: option.enabled && group != null
          ? (_) => group.onChanged(option.value)
          : null,
      headerAction: option.headerAction,
      child: option.child,
    );
  }
}
