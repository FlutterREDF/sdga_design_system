// Derived from Flutter 3.50.3: `RadioListTile`
// (packages/flutter/lib/src/material/radio_list_tile.dart).

// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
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
    @Deprecated(
      'Use a RadioGroup ancestor to manage group value instead. '
      'This feature was deprecated after v1.2.0.',
    )
    this.groupValue,
    @Deprecated(
      'Use RadioGroup to handle value change instead. '
      'This feature was deprecated after v1.2.0.',
    )
    this.onChanged,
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
  });

  /// The value represented by this radio button.
  final T value;

  /// The currently selected value for this group of radio buttons.
  ///
  /// This radio button is considered selected if its [value] matches the
  /// [groupValue].
  ///
  /// Leave this unassigned or null if building this widget under a
  /// [RadioGroup]. When a [RadioGroup] ancestor has a non-null
  /// [RadioGroup.groupValue], that value is used instead.
  ///
  /// This is deprecated, use [RadioGroup] to manage group value instead.
  @Deprecated(
    'Use a RadioGroup ancestor to manage group value instead. '
    'This feature was deprecated after v1.2.0.',
  )
  final T? groupValue;

  /// Called when the user selects this radio button.
  ///
  /// The radio button passes [value] as a parameter to this callback. The radio
  /// button does not actually change state until the parent widget rebuilds the
  /// radio tile with the new [groupValue].
  ///
  /// If null, and there is no [RadioGroup] ancestor, the radio button will be
  /// displayed as disabled.
  ///
  /// The provided callback will not be invoked if this radio button is already
  /// selected and [toggleable] is not set to true.
  ///
  /// If a [RadioGroup] ancestor is present, both [RadioGroup.onChanged] and
  /// this callback are called.
  ///
  /// This is deprecated, use [RadioGroup] to handle value change instead.
  @Deprecated(
    'Use RadioGroup to handle value change instead. '
    'This feature was deprecated after v1.2.0.',
  )
  final ValueChanged<T?>? onChanged;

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

  /// {@macro flutter.material.inkwell.onFocusChange}
  final ValueChanged<bool>? onFocusChange;

  /// {@macro flutter.widgets.Focus.focusNode}
  final FocusNode? focusNode;

  /// {@macro flutter.widgets.Focus.autofocus}
  final bool autofocus;

  /// {@macro flutter.material.ListTile.enableFeedback}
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
  /// * A [onChanged] is provided.
  /// * Having a [RadioGroup] with the same type T above this widget.
  ///
  /// If this is set to true, one of the above condition must also be true.
  /// Otherwise, an assertion error is thrown.
  final bool? enabled;

  /// Whether this radio button is checked.
  ///
  /// To control this value, set [value] and [groupValue] appropriately.
  @Deprecated(
    'Use RadioGroup.groupValue to find which radio is checked. '
    'This feature was deprecated after v1.2.0.',
  )
  bool get checked => value == groupValue;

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

  T? get effectiveGroupValue => registry?.groupValue ?? widget.groupValue;

  bool get _enabled =>
      SDGARadioGroupEnabled.of(context) &&
      (widget.enabled ?? (widget.onChanged != null || registry != null));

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

  void handleChange(T? value) {
    if (registry != null) {
      registry!.onChanged(value);
    }

    if (widget.onChanged != null) {
      widget.onChanged!(value);
    }
  }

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
      !(widget.enabled ?? false) ||
          widget.onChanged != null ||
          RadioGroup.maybeOf<T>(context) != null,
      'SDGARadioListTile is enabled but has no SDGARadioListTile.onChanged or '
      'registry above',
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
