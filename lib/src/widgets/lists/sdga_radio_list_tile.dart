// Derived from material_ui 1.14.0: `RadioListTile`
// (lib/src/radio_list_tile.dart).

import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../toggleables/sdga_radio_group_enabled.dart';

/// A widget that combines a list tile with a radio button.
///
/// This widget provides a standard list tile layout with a trailing radio button
/// that can be selected/unselected. It's typically used in forms or settings
/// where users need to make a single selection from a list of options.
///
/// This widget typically has a [RadioGroup] ancestor, which takes in a
/// [RadioGroup.groupValue], and the [SDGARadioListTile] under it with matching
/// [value] will be selected. The [RadioGroup] also provides keyboard
/// navigation (arrow keys move the selection, Tab moves focus into and out of
/// the group) and the radio group semantics.
///
/// ```dart
/// RadioGroup<String>(
///   groupValue: _selectedValue,
///   onChanged: (value) => setState(() => _selectedValue = value),
///   child: const Column(
///     children: <Widget>[
///       SDGARadioListTile<String>(value: 'option1', title: Text('Option 1')),
///       SDGARadioListTile<String>(value: 'option2', title: Text('Option 2')),
///     ],
///   ),
/// )
/// ```
class SDGARadioListTile<T> extends StatefulWidget {
  /// Creates a combination of a list tile and a radio button.
  ///
  /// This widget typically has a [RadioGroup] ancestor, which takes in a
  /// [RadioGroup.groupValue], and the [SDGARadioListTile] under it with
  /// matching [value] will be selected.
  ///
  /// The radio tile itself does not maintain any state. Instead, when the radio
  /// button is selected, the widget calls [RadioGroup.onChanged]. Most widgets
  /// that use a radio button will listen for that callback and rebuild the
  /// [RadioGroup] with a new [RadioGroup.groupValue] to update the visual
  /// appearance of the radio button.
  const SDGARadioListTile({
    super.key,
    required this.value,
    this.toggleable = false,
    this.leading,
    this.title,
    this.subtitle,
    this.onFocusChange,
    this.focusNode,
    this.autofocus = false,
    this.enableFeedback,
    this.style = SDGAToggleableStyle.brand,
    this.enabled,
    this.statesController,
  });

  /// The value represented by this radio button.
  final T value;

  /// Set to true if this radio list tile is allowed to be returned to an
  /// indeterminate state by selecting it again when selected.
  ///
  /// To indicate returning to an indeterminate state, [RadioGroup.onChanged]
  /// will be called with null.
  ///
  /// If true, [RadioGroup.onChanged] is called with [value] when selected while
  /// [RadioGroup.groupValue] != [value], and with null when selected again
  /// while [RadioGroup.groupValue] == [value].
  ///
  /// If false, [RadioGroup.onChanged] will be called with [value] when it is
  /// selected while [RadioGroup.groupValue] != [value], and only by selecting
  /// another radio button in the group (i.e. changing the value of
  /// [RadioGroup.groupValue]) can this radio list tile be unselected.
  ///
  /// The default is false.
  final bool toggleable;

  /// A widget to display before the title.
  ///
  /// Typically an [Icon] or a [CircleAvatar] widget.
  final Widget? leading;

  /// The primary content of the list tile.
  ///
  /// Typically a [Text] widget.
  ///
  /// This should not wrap. To enforce the single line limit, use
  /// [Text.maxLines].
  final Widget? title;

  /// Additional content displayed below the title.
  ///
  /// Typically a [Text] widget.
  ///
  /// You can use [Text.maxLines] to enforce the number of lines.
  final Widget? subtitle;

  /// {@macro cupertino_ui.inkwell.onFocusChange}
  final ValueChanged<bool>? onFocusChange;

  /// {@macro flutter.widgets.Focus.focusNode}
  final FocusNode? focusNode;

  /// {@macro flutter.widgets.Focus.autofocus}
  final bool autofocus;

  /// {@macro material_ui.ListTile.enableFeedback}
  ///
  /// See also:
  ///
  ///  * [Feedback] for providing platform-specific feedback to certain actions.
  final bool? enableFeedback;

  /// The style for this radio button, whether to use brand colors or neutral colors
  ///
  /// The default is [SDGAToggleableStyle.brand]
  final SDGAToggleableStyle style;

  /// Whether this widget is interactable.
  ///
  /// If not provided, this widget will be interactable if one of the following
  /// is true:
  ///
  /// * Having a [RadioGroup] with the same type T above this widget.
  ///
  /// If this is set to true, that condition must also be true.
  /// Otherwise, an assertion error is thrown.
  final bool? enabled;

  /// Controls the interactive states of the backing [SDGAListTile].
  ///
  /// See [SDGAListTile.statesController].
  final WidgetStatesController? statesController;

  @override
  State<SDGARadioListTile<T>> createState() => _SDGARadioListTileState<T>();
}

class _SDGARadioListTileState<T> extends State<SDGARadioListTile<T>>
    with RadioClient<T> {
  FocusNode? _internalFocusNode;

  @override
  FocusNode get focusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  T get radioValue => widget.value;

  @override
  bool get tristate => widget.toggleable;

  @override
  bool get enabled => _enabled;

  bool get checked => radioValue == effectiveGroupValue;

  late final _RadioRegistry<T> _radioRegistry = _RadioRegistry<T>(this);

  T? get effectiveGroupValue => registry?.groupValue;

  bool get _enabled =>
      SDGARadioGroupEnabled.of(context) && (widget.enabled ?? registry != null);

  void _handleListTileTap() {
    if (!widget.toggleable && checked) {
      return;
    }
    T? newValue;
    if (checked) {
      newValue = null;
    } else {
      newValue = radioValue;
    }
    handleChange(newValue);
  }

  void handleChange(T? value) => registry?.onChanged(value);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    registry = RadioGroup.maybeOf<T>(context);
  }

  @override
  void dispose() {
    registry = null;
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    assert(
      !(widget.enabled ?? false) || RadioGroup.maybeOf<T>(context) != null,
      'SDGARadioListTile is enabled but has no RadioGroup above it',
    );
    return MergeSemantics(
      child: SDGAListTile(
        leading: widget.leading,
        title: widget.title,
        subtitle: widget.subtitle,
        onFocusChange: widget.onFocusChange,
        focusNode: focusNode,
        autofocus: widget.autofocus,
        enableFeedback: widget.enableFeedback,
        statesController: widget.statesController,
        internalAddSemanticForOnTap: false,
        enabled: _enabled,
        onTap: _enabled ? _handleListTileTap : null,
        trailing: ExcludeFocus(
          child: SDGARadio<T>(
            value: radioValue,
            style: widget.style,
            toggleable: widget.toggleable,
            enabled: _enabled,
            groupRegistry: _radioRegistry,
          ),
        ),
      ),
    );
  }
}

/// A registry to control the internal [SDGARadio] and hide it from the
/// [RadioGroup] ancestor.
///
/// [SDGARadioListTile] implements the [RadioClient] directly to register to
/// the [RadioGroup] ancestor. Therefore, it has to hide the internal
/// [SDGARadio] from participating in the [RadioGroup] ancestor.
class _RadioRegistry<T> extends RadioGroupRegistry<T> {
  _RadioRegistry(this.state);

  final _SDGARadioListTileState<T> state;

  @override
  T? get groupValue => state.effectiveGroupValue;

  @override
  ValueChanged<T?> get onChanged => state.handleChange;

  @override
  void registerClient(RadioClient<T> radio) {}

  @override
  void unregisterClient(RadioClient<T> radio) {}
}
