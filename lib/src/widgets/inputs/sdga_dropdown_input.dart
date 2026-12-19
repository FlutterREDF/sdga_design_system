// Derived from material_ui 1.14.0: `DropdownMenu`
// (lib/src/dropdown_menu.dart).

import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

part 'sdga_dropdown_item.dart';
part 'sdga_dropdown_scope.dart';

/// A customizable dropdown input widget for single or multi selections.
///
/// This widget provides an input field that, when tapped, displays a dropdown
/// menu for selecting single or multiple items from a list of options.
///
/// ### State Management Modes
///
/// This widget supports both **Uncontrolled** and **Controlled** state modes:
///
/// 1. **Uncontrolled (Stateful)**: Let the widget manage its own state internally.
///    Pass an optional initial value using [initialSelection] (or [initialSelections]
///    for multi-select). Use the callbacks [onSelected] or [onMultiSelected] to respond
///    to user changes.
///
/// 2. **Controlled**: Explicitly drive the selection state from an external parent widget.
///    Pass the current selection using [value] (or [values] for multi-select). When the state
///    is controlled, the dropdown ignores internal selection changes and strictly displays the
///    provided property value. You must handle updates manually within the callbacks to rebuild
///    the parent with the new state.
///
///    The dropdown becomes controlled the first time it is given a non-null [value] (or
///    [values]), and stays controlled from then on, so setting [value] back to `null` clears
///    the field. Until then a `null` [value] behaves like the uncontrolled mode, which keeps
///    existing [initialSelection] usage working.
///
/// ### Keyboard navigation
///
/// While the menu is open, the focus stays on the field, like
/// [DropdownMenu]. The up and down arrow keys move a highlight through the
/// items, skipping group titles, dividers and disabled items, and wrapping
/// around at either end. The first press highlights the current selection if
/// there is one. Enter (or submitting the search field) selects the
/// highlighted item, toggling it in [SDGADropdownInput.multiselect], and Escape
/// closes the menu. In a searchable dropdown ([onFilter] is not null), typing
/// highlights the first enabled item whose label contains the text, or else
/// the first enabled item that [onFilter] returned.
///
/// {@tool sample}
/// **Uncontrolled Single Selection Example:**
/// ```dart
/// SDGADropdownInput<int>(
///   labelText: 'Choose Option',
///   hintText: 'Select',
///   initialSelection: 1, // Controlled internally after initiation
///   onSelected: (value) => print('Selected item value: $value'),
///   items: [
///     SDGADropdownItem(value: 1, label: 'Option 1'),
///     SDGADropdownItem(value: 2, label: 'Option 2'),
///   ],
/// );
/// ```
/// {@end-tool}
///
/// {@tool sample}
/// **Controlled Multi-Selection Example:**
/// ```dart
/// // Driven by an external parent widget's state variable (e.g. `List<int> currentSelections`)
/// SDGADropdownInput<int>.multiselect(
///   labelText: 'Select Features',
///   hintText: 'Select multiple',
///   values: currentSelections, // Driven strictly by parent state
///   onMultiSelected: (nextValues) {
///     setState(() {
///       currentSelections = nextValues;
///     });
///   },
///   customizeSelectionsText: (selectedItems) => '${selectedItems.length} items active',
///   items: List.generate(
///     5,
///     (index) => SDGADropdownItem(
///       value: index,
///       label: 'Feature ${index + 1}',
///     ),
///   ),
/// );
/// ```
/// {@end-tool}
class SDGADropdownInput<T> extends StatefulWidget {
  /// Creates a dropdown input for single selection.
  SDGADropdownInput({
    super.key,
    this.enabled = true,
    this.readOnly = false,
    this.addClearButton = false,
    this.autofocus = false,
    this.canRequestFocus = true,
    this.focusNode,
    this.statesController,
    this.style = SDGAInputDecorationStyle.filledDefault,
    this.size = SDGAInputSize.large,
    this.label,
    this.labelText,
    this.helper,
    this.helperText,
    this.helperMaxLines,
    this.hintText,
    this.hintTextDirection,
    this.hintMaxLines,
    this.hintFadeDuration,
    this.error,
    this.errorText,
    this.errorMaxLines,
    this.items,
    this.initialSelection,
    this.value,
    this.onSelected,
    this.onFilter,
    this.customizeSelectionText,
    this.useBuilder = false,
    this.customSuffixIcon,
    this.overflow = TextOverflow.ellipsis,
    this.maxLines = 1,
    this.wrapMenuItems = false,
  }) : _multiselect = false,
       initialSelections = null,
       values = null,
       onMultiSelected = null,
       customizeSelectionsText = null,
       assert(
         items == null || _hasUniqueValues(items),
         'All values within the items must be unique',
       ),
       assert(
         !(label != null && labelText != null),
         'Declaring both label and labelText is not supported.',
       ),
       assert(
         !(helper != null && helperText != null),
         'Declaring both helper and helperText is not supported.',
       ),
       assert(
         !(error != null && errorText != null),
         'Declaring both error and errorText is not supported.',
       );

  /// Creates a dropdown input for multi selections.
  SDGADropdownInput.multiselect({
    super.key,
    this.enabled = true,
    this.readOnly = false,
    this.addClearButton = false,
    this.autofocus = false,
    this.canRequestFocus = true,
    this.focusNode,
    this.statesController,
    this.style = SDGAInputDecorationStyle.filledDefault,
    this.size = SDGAInputSize.large,
    this.label,
    this.labelText,
    this.helper,
    this.helperText,
    this.helperMaxLines,
    this.hintText,
    this.hintTextDirection,
    this.hintMaxLines,
    this.hintFadeDuration,
    this.error,
    this.errorText,
    this.errorMaxLines,
    this.items,
    this.initialSelections,
    this.values,
    this.onMultiSelected,
    this.onFilter,
    this.customizeSelectionsText,
    this.useBuilder = false,
    this.customSuffixIcon,
    this.overflow = TextOverflow.ellipsis,
    this.maxLines = 1,
    this.wrapMenuItems = false,
  }) : _multiselect = true,
       initialSelection = null,
       value = null,
       onSelected = null,
       customizeSelectionText = null,
       assert(
         items == null || _hasUniqueValues(items),
         'All values within the items must be unique',
       ),
       assert(
         !(label != null && labelText != null),
         'Declaring both label and labelText is not supported.',
       ),
       assert(
         !(helper != null && helperText != null),
         'Declaring both helper and helperText is not supported.',
       ),
       assert(
         !(error != null && errorText != null),
         'Declaring both error and errorText is not supported.',
       );

  /// Whether or not a user can interact with this dropdown.
  ///
  /// The dropdown and it's decoration will be grayed out.
  ///
  /// Defaults to `true`.
  final bool enabled;

  /// Whether or not a user can interact with this dropdown.
  ///
  /// Defaults to `false`.
  final bool readOnly;

  /// Whether to add a clear selection button to the dropdown or not.
  ///
  /// Defaults to `false`.
  final bool addClearButton;

  /// {@macro flutter.widgets.Focus.canRequestFocus}
  final bool canRequestFocus;

  /// {@macro flutter.widgets.Focus.focusNode}
  final FocusNode? focusNode;

  /// {@macro flutter.widgets.Focus.autofocus}
  final bool autofocus;

  /// Represents the interactive "state" of this widget in terms of a set of
  /// [WidgetState]s, including [WidgetState.disabled], [WidgetState.hovered],
  /// [WidgetState.pressed], [WidgetState.error], and [WidgetState.focused].
  ///
  /// Classes based on this one can provide their own
  /// [WidgetStatesController] to which they've added listeners.
  /// They can also update the controller's [WidgetStatesController.value]
  /// however, this may only be done when it's safe to call
  /// [State.setState], like in an event handler.
  ///
  /// The controller's [WidgetStatesController.value] represents the set of
  /// states that a widget's visual properties, typically [WidgetStateProperty]
  /// values, are resolved against. It is _not_ the intrinsic state of the widget.
  /// The widget is responsible for ensuring that the controller's
  /// [WidgetStatesController.value] tracks its intrinsic state. For example
  /// one cannot request the keyboard focus for a widget by adding [WidgetState.focused]
  /// to its controller. When the widget gains the or loses the focus it will
  /// [WidgetStatesController.update] its controller's [WidgetStatesController.value]
  /// and notify listeners of the change.
  final WidgetStatesController? statesController;

  /// Defines the visual style variant for the input decoration.
  final SDGAInputDecorationStyle style;

  /// The size of the field: its height and its text style.
  ///
  /// Defaults to [SDGAInputSize.large], the 40px field.
  final SDGAInputSize size;

  /// Optional widget that describes the input field.
  ///
  /// Typically a [SDGALabel] widget.
  ///
  /// {@macro sdga.text_style}
  ///
  /// Only one of [label] and [labelText] can be specified.
  final Widget? label;

  /// Optional text that describes the input field.
  ///
  /// If a more elaborate label is required, consider using [label] instead.
  /// Only one of [label] and [labelText] can be specified.
  final String? labelText;

  /// Optional widget that appears below the [SDGAInputDecorator.child].
  ///
  /// Preferably a [SDGAInputHelper] widget.
  ///
  /// If non-null, the [helper] is displayed below the [SDGAInputDecorator.child], in
  /// the same location as [error]. If a non-null [error] or [errorText] value is
  /// specified then the [helper] is not shown.
  ///
  /// Only one of [helper] and [helperText] can be specified.
  final Widget? helper;

  /// Text that provides context about the [SDGAInputDecorator.child]'s value, such
  /// as how the value will be used.
  ///
  /// If non-null, the text is displayed below the [SDGAInputDecorator.child], in
  /// the same location as [errorText]. If a non-null [errorText] value is
  /// specified then the helper text is not shown.
  ///
  /// If a more elaborate helper text is required, consider using [helper] instead.
  ///
  /// Only one of [helper] and [helperText] can be specified.
  final String? helperText;

  /// The maximum number of lines the [helperText] can occupy.
  ///
  /// Defaults to null, which means that the [helperText] is not limited.
  ///
  /// This value is passed along to the [Text.maxLines] attribute
  /// of the [Text] widget used to display the helper.
  ///
  /// See also:
  ///
  ///  * [errorMaxLines], the equivalent but for the [errorText].
  final int? helperMaxLines;

  /// Text that suggests what sort of input the field accepts.
  ///
  /// Displayed on top of the [SDGAInputDecorator.child] (i.e., at the same location
  /// on the screen where text may be entered in the [SDGAInputDecorator.child])
  /// when the input [isEmpty].
  final String? hintText;

  /// The direction to use for the [hintText].
  ///
  /// If null, defaults to a value derived from [Directionality] for the
  /// input field and the current context.
  final TextDirection? hintTextDirection;

  /// The maximum number of lines the [hintText] can occupy.
  ///
  /// Defaults to the value of [TextField.maxLines] attribute.
  ///
  /// This value is passed along to the [Text.maxLines] attribute
  /// of the [Text] widget used to display the hint text. [TextOverflow.ellipsis] is
  /// used to handle the overflow when it is limited to single line.
  final int? hintMaxLines;

  /// The duration of the [hintText] fade in and fade out animations.
  ///
  /// If null, defaults to 20ms.
  final Duration? hintFadeDuration;

  /// Optional widget that appears below the [SDGAInputDecorator.child] and the border.
  ///
  /// Preferably a [SDGAInputHelper] widget.
  ///
  /// If non-null, the border's color animates to red and the [helperText] is not shown.
  ///
  /// Only one of [error] and [errorText] can be specified.
  final Widget? error;

  /// Text that appears below the [SDGAInputDecorator.child] and the border.
  ///
  /// If non-null, the border's color animates to red and the [helperText] is
  /// not shown.
  ///
  /// In a [SDGATextFormField], this is overridden by the value returned from
  /// [SDGATextFormField.validator], if that is not null.
  ///
  /// If a more elaborate error is required, consider using [error] instead.
  ///
  /// Only one of [error] and [errorText] can be specified.
  final String? errorText;

  /// The maximum number of lines the [errorText] can occupy.
  ///
  /// Defaults to null, which means that the [errorText] is not limited.
  ///
  /// This value is passed along to the [Text.maxLines] attribute
  /// of the [Text] widget used to display the error.
  ///
  /// See also:
  ///
  ///  * [helperMaxLines], the equivalent but for the [helperText].
  final int? errorMaxLines;

  /// The list of items the user can select.
  ///
  /// If the list of items is null or empty then the dropdown
  /// will be disabled.
  final List<SDGADropdownItem<T>>? items;

  /// (Uncontrolled) The value used for an initial selection.
  /// The widget manages its own state after initialization.
  final T? initialSelection;

  /// (Controlled) The current selection. If provided, the widget
  /// will always display this value, ignoring internal state.
  ///
  /// Once this has been non-null, the dropdown stays controlled, and a later
  /// `null` shows an empty field.
  final T? value;

  /// (Uncontrolled) The values used for initial multi-selection.
  final List<T>? initialSelections;

  /// (Controlled) The current multi-selection list.
  final List<T>? values;

  /// The callback is called when a selection is made.
  ///
  /// Defaults to null. If null, only the text is updated.
  final ValueChanged<T?>? onSelected;

  /// The callback is called when a selection is made.
  ///
  /// Defaults to null. If null, only the text is updated.
  final ValueChanged<List<T>>? onMultiSelected;

  /// The callback is called when the user types in the search field.
  ///
  /// If this is null, there will be no search.
  final List<SDGADropdownItem<T>> Function(String value)? onFilter;

  /// A custom function to customize the text displayed in the dropdown
  /// input field when an item is selected.
  ///
  /// If this callback is null, the [SDGADropdownItem.label] of the
  /// selected item will be displayed.
  final String Function(T? selectedItem)? customizeSelectionText;

  /// A custom function to customize the text displayed in the dropdown
  /// input field when one or more items are selected.
  ///
  /// If this callback is null, the default behavior is to display a comma-separated
  /// list of the selected items' `label` properties.
  final String Function(List<T> selectedItems)? customizeSelectionsText;

  /// Whether to use [SDGAMenu.builder] or not.
  ///
  /// This is useful if your list of items is huge, and it causes
  /// some performance issues when opening/closing the dropdown.
  ///
  /// If it's set to `true` items will be laid out as they are needed.
  ///
  /// Default to `false`
  final bool useBuilder;

  /// A widget that replaces the default down arrow in the dropdown input
  final Widget? customSuffixIcon;

  /// How visual overflow of the selected value text should be handled.
  ///
  /// Typically used alongside [maxLines] to truncate long selection text nicely
  /// within the dropdown field button.
  final TextOverflow? overflow;

  /// The maximum number of lines for the selected value text to span, wrapping if necessary.
  ///
  /// If the text exceeds this limit, it will be truncated according to [overflow].
  ///
  /// Defaults to 1, which forces the selected text onto a single line. If null,
  /// the text will wrap indefinitely to fit the input's visual constraints.
  final int? maxLines;

  /// Whether the items inside the expanded dropdown menu list should wrap onto multiple
  /// lines or truncate when they exceed the width of the menu.
  ///
  /// * When `true`, text wraps dynamically, allowing long item names to display fully.
  /// * When `false` (default), text is restricted to a single line and will truncate
  ///   according to the [overflow] property.
  final bool wrapMenuItems;

  final bool _multiselect;

  // Group titles and dividers have no value, so only real items are compared.
  static bool _hasUniqueValues<T>(List<SDGADropdownItem<T>> items) {
    final List<T?> values = items
        .where((item) => item._type == _SDGADropdownItemType.item)
        .map((item) => item.value)
        .toList();
    return values.toSet().length == values.length;
  }

  @override
  State<SDGADropdownInput<T>> createState() => _SDGADropdownInputState<T>();
}

class _SDGADropdownInputState<T> extends State<SDGADropdownInput<T>> {
  final SDGAMenuController _controller = SDGAMenuController();
  final TextEditingController _searchController = TextEditingController();
  final List<SDGADropdownItem<T>> _internalSelectedItems = List.empty(
    growable: true,
  );
  List<SDGADropdownItem<T>>? _filteredItems;
  SDGADropdownItem<T>? _internalSelectedItem;
  late List<GlobalKey> _buttonItemKeys;

  FocusNode? _focusNode;
  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_focusNode ??= FocusNode());
  // Controlled once the widget has been given a non-null value (or values),
  // and stays controlled, so that `value: null` can clear the selection.
  bool _wasControlled = false;
  bool get _isControlled =>
      _wasControlled ||
      (widget._multiselect ? widget.values != null : widget.value != null);

  bool _menuHasEnabledItem = false;
  bool _isOpen = false;
  bool _isHovering = false;

  // The index in [_items] of the item that the arrow keys highlighted, like
  // `_DropdownMenuState.currentHighlight`.
  int? _highlightedIndex;

  static const Map<ShortcutActivator, Intent> _searchShortcuts =
      <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.arrowUp): _ArrowUpIntent(),
        SingleActivator(LogicalKeyboardKey.arrowDown): _ArrowDownIntent(),
        SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
      };

  // The non-searchable field is not a text field, so Enter needs a shortcut
  // of its own (like `DropdownMenu._selectOnlyShortcuts`).
  static const Map<ShortcutActivator, Intent> _buttonShortcuts =
      <ShortcutActivator, Intent>{
        ..._searchShortcuts,
        SingleActivator(LogicalKeyboardKey.enter): _EnterIntent(),
      };

  late final Map<Type, Action<Intent>> _keyboardActions =
      <Type, Action<Intent>>{
        _ArrowUpIntent: _DropdownKeyAction<_ArrowUpIntent>(
          isEnabled: () => _canNavigate,
          onInvoke: () => _moveHighlight(-1),
        ),
        _ArrowDownIntent: _DropdownKeyAction<_ArrowDownIntent>(
          isEnabled: () => _canNavigate,
          onInvoke: () => _moveHighlight(1),
        ),
        _EnterIntent: _DropdownKeyAction<_EnterIntent>(
          isEnabled: () => _highlightedItem != null,
          onInvoke: _selectHighlighted,
        ),
      };

  // Material states controller.
  WidgetStatesController? _internalStatesController;

  WidgetStatesController get _statesController =>
      widget.statesController ?? _internalStatesController!;
  List<SDGADropdownItem<T>>? get _items => _filteredItems ?? widget.items;
  bool get _searchable => widget.onFilter != null;
  bool get _hasError => widget.errorText != null || widget.error != null;
  bool get _isEnabled => _menuHasEnabledItem && widget.enabled;
  bool get _isEmpty => widget._multiselect
      ? _effectiveSelectedItems.isEmpty
      : _effectiveSelectedItem == null;

  SDGADropdownItem<T>? get _effectiveSelectedItem {
    if (widget._multiselect) return null;
    return _isControlled ? _getItem(widget.value) : _internalSelectedItem;
  }

  List<SDGADropdownItem<T>> get _effectiveSelectedItems {
    if (!widget._multiselect) return const [];
    return _isControlled
        ? (widget.values
                  ?.map(_getItem)
                  .whereType<SDGADropdownItem<T>>()
                  .toList() ??
              [])
        : _internalSelectedItems;
  }

  int? get _selectedIndex {
    if (widget._multiselect) {
      return _effectiveSelectedItems.isNotEmpty
          ? widget.items?.indexWhere(
              (item) => item.value == _effectiveSelectedItems.first.value,
            )
          : null;
    } else {
      return _effectiveSelectedItem != null
          ? widget.items?.indexWhere(
              (item) => item.value == _effectiveSelectedItem!.value,
            )
          : null;
    }
  }

  static bool _isSelectable<T>(SDGADropdownItem<T> item) =>
      RenderDropdownItem.isSelectable(item);

  bool get _canNavigate =>
      _controller.isOpen &&
      _isEnabled &&
      !widget.readOnly &&
      (_items?.any(_isSelectable) ?? false);

  // The highlighted item, if it is still a selectable item of an open menu.
  SDGADropdownItem<T>? get _highlightedItem {
    final int? index = _highlightedIndex;
    final List<SDGADropdownItem<T>>? items = _items;
    if (index == null || items == null || index >= items.length) return null;
    if (!_controller.isOpen || widget.readOnly) return null;
    final SDGADropdownItem<T> item = items[index];
    return _isSelectable(item) ? item : null;
  }

  // Moves the highlight by [step] (1 or -1), wrapping around and skipping
  // group titles, dividers and disabled items. Mirrors
  // `_DropdownMenuState.handleDownKey` and `handleUpKey`.
  void _moveHighlight(int step) {
    final List<SDGADropdownItem<T>> items = _items!;
    int? index = _highlightedItem != null ? _highlightedIndex : null;
    if (index == null) {
      // Start on the current selection, so the first press shows it.
      if (!widget._multiselect && _effectiveSelectedItem != null) {
        final int selected = items.indexWhere(
          (item) =>
              item._type == _SDGADropdownItemType.item &&
              item.value == _effectiveSelectedItem!.value,
        );
        if (selected != -1 && _isSelectable(items[selected])) {
          _setHighlight(selected);
          return;
        }
      }
    }
    _setHighlight(RenderDropdownItem.nextSelectableIndex(items, index, step));
  }

  void _setHighlight(int index) {
    setState(() => _highlightedIndex = index);
    _scrollHighlightIntoView(index);
  }

  void _selectHighlighted() {
    final SDGADropdownItem<T>? item = _highlightedItem;
    if (item != null) _onItemSelected(item);
  }

  // Highlights the first match for the search text, like
  // `_DropdownMenuState.search`: the first enabled item whose label contains
  // the text, or else the first enabled item that `onFilter` returned.
  void _highlightFirstMatch(String text) {
    final List<SDGADropdownItem<T>>? items = _items;
    if (text.isEmpty || items == null) {
      _highlightedIndex = null;
      return;
    }
    final String query = text.toLowerCase();
    int index = items.indexWhere(
      (item) =>
          _isSelectable(item) && item.label!.toLowerCase().contains(query),
    );
    if (index == -1) index = items.indexWhere(_isSelectable);
    _highlightedIndex = index == -1 ? null : index;
    if (_highlightedIndex != null) _scrollHighlightIntoView(_highlightedIndex!);
  }

  // Scrolls the menu, and only the menu, so the highlighted item is visible.
  void _scrollHighlightIntoView(int index, {bool retry = true}) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _highlightedIndex != index) return;
      if (index >= _buttonItemKeys.length) return;
      final BuildContext? itemContext = _buttonItemKeys[index].currentContext;
      if (itemContext != null) {
        RenderDropdownItem.revealInMenu(itemContext);
        return;
      }
      // A lazily built item (useBuilder) may not exist yet: jump close to it
      // using the item extent, then reveal it once it has been built.
      if (!retry) return;
      for (final GlobalKey key in _buttonItemKeys) {
        final BuildContext? builtContext = key.currentContext;
        if (builtContext == null) continue;
        final ScrollableState? scrollable = Scrollable.maybeOf(builtContext);
        if (scrollable == null) return;
        final ScrollPosition position = scrollable.position;
        const double extent = 36.0;
        final double offset =
            SDGANumbers.spacingMD +
            index * extent +
            extent / 2 -
            position.viewportDimension / 2;
        position.jumpTo(
          offset.clamp(position.minScrollExtent, position.maxScrollExtent),
        );
        _scrollHighlightIntoView(index, retry: false);
        return;
      }
    }, debugLabel: 'SDGADropdownInput.scrollHighlightIntoView');
  }

  void _scrollToHighlight() {
    final int? index = _selectedIndex;
    if (index == null || index == -1) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      final BuildContext? highlightContext =
          _buttonItemKeys[index].currentContext;
      if (highlightContext != null) {
        // Only scroll the menu itself, not the Scrollables around the field.
        Scrollable.of(highlightContext).position.ensureVisible(
          highlightContext.findRenderObject()!,
          alignment: 0.5,
        );
      } else if (widget.useBuilder) {
        for (var i = 0; i < _buttonItemKeys.length; i++) {
          final BuildContext? highlightContext =
              _buttonItemKeys[i].currentContext;
          if (highlightContext != null) {
            final ScrollableState? scrollable = Scrollable.maybeOf(
              highlightContext,
            );
            if (scrollable != null) {
              final double total =
                  scrollable.position.extentTotal -
                  scrollable.position.extentInside;
              scrollable.position.jumpTo(
                ((index - 3) * 36.0).clamp(0.0, total),
              );
            }
            break;
          }
        }
      }
    }, debugLabel: 'SDGADropdownInput.scrollToHighlight');
  }

  SDGADropdownItem<T>? _getItem(T? value) {
    if (value == null) return null;
    final List<SDGADropdownItem<T>>? items = widget.items;
    if (items == null || items.isEmpty) return null;
    for (SDGADropdownItem<T> item in items) {
      if (item.value == value) return item;
    }
    return null;
  }

  String? get _menuSemanticLabel => switch (widget.label) {
    final SDGALabel label => label.text,
    _ => widget.labelText,
  };

  @override
  void initState() {
    super.initState();
    _effectiveFocusNode.addListener(_handleFocusChanged);
    _buttonItemKeys = List<GlobalKey>.generate(
      widget.items?.length ?? 0,
      (int index) => GlobalKey(),
    );
    _menuHasEnabledItem = widget.items?.any((item) => item.enabled) == true;

    _wasControlled = _isControlled;
    if (!_isControlled) {
      if (widget._multiselect && widget.initialSelections != null) {
        _internalSelectedItems.addAll(
          widget.initialSelections!.map(_getItem).whereType(),
        );
      } else if (!widget._multiselect && widget.initialSelection != null) {
        _internalSelectedItem = _getItem(widget.initialSelection);
      }
    }
    _initStatesController();
  }

  @override
  void didUpdateWidget(SDGADropdownInput<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _wasControlled = _isControlled;

    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _focusNode)?.removeListener(_handleFocusChanged);
      (widget.focusNode ?? _focusNode)?.addListener(_handleFocusChanged);
    }

    if (oldWidget.items != widget.items) {
      _buttonItemKeys = List<GlobalKey>.generate(
        widget.items?.length ?? 0,
        (_) => GlobalKey(),
      );
      _menuHasEnabledItem = widget.items?.any((item) => item.enabled) == true;

      if (!_isControlled) {
        if (widget._multiselect) {
          final List<T?> values = _internalSelectedItems
              .map((item) => item.value)
              .toList();
          _internalSelectedItems.clear();
          _internalSelectedItems.addAll(values.map(_getItem).whereType());
        } else {
          _internalSelectedItem = _getItem(_internalSelectedItem?.value);
        }
      }
    }

    if (widget.statesController == oldWidget.statesController) {
      _statesController.update(WidgetState.disabled, !_isEnabled);
      _statesController.update(WidgetState.hovered, _isHovering);
      _statesController.update(
        WidgetState.focused,
        _effectiveFocusNode.hasFocus,
      );
      _statesController.update(WidgetState.error, _hasError);
    } else {
      oldWidget.statesController?.removeListener(_handleStatesControllerChange);
      if (widget.statesController != null) {
        _internalStatesController?.dispose();
        _internalStatesController = null;
      }
      _initStatesController();
    }
  }

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_handleFocusChanged);
    _focusNode?.dispose();
    _statesController.removeListener(_handleStatesControllerChange);
    _internalStatesController?.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _handleFocusChanged() {
    _statesController.update(WidgetState.focused, _effectiveFocusNode.hasFocus);
  }

  void _handleHover(bool hovering) {
    if (hovering != _isHovering) {
      _isHovering = hovering;
      _statesController.update(WidgetState.hovered, _isHovering);
    }
  }

  void _handleOpen(bool open) {
    _highlightedIndex = null;
    if (open != _isOpen) {
      _isOpen = open;
      SchedulerBinding.instance.addPostFrameCallback((Duration _) {
        // Mark dirty after this frame, but only if in a build.
        if (mounted) setState(() {});
      });
    }
    if (!open) {
      _filteredItems = null;
      _searchController.text = "";
      FocusManager.instance.primaryFocus?.unfocus();
    }
  }

  void _handleStatesControllerChange() {
    // Force a rebuild to resolve WidgetStateProperty properties.
    setState(() {});
    if (_statesController.value.contains(WidgetState.focused) &&
        _isEnabled &&
        !widget.readOnly) {
      if (!_controller.isOpen) _controller.open();
    }
  }

  void _initStatesController() {
    if (widget.statesController == null) {
      _internalStatesController = WidgetStatesController();
    }
    _statesController.update(WidgetState.disabled, !_isEnabled);
    _statesController.update(WidgetState.hovered, _isHovering);
    _statesController.update(WidgetState.focused, _effectiveFocusNode.hasFocus);
    _statesController.update(WidgetState.error, _hasError);
    _statesController.addListener(_handleStatesControllerChange);
  }

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final MouseCursor effectiveMouseCursor =
        _searchable && _effectiveFocusNode.hasFocus
        ? SystemMouseCursors.text
        : WidgetStateProperty.resolveAs<MouseCursor>(
            WidgetStateMouseCursor.clickable,
            _statesController.value,
          );

    Widget child = SDGAInputDecorator(
      isHovering: _isHovering,
      isFocused: _effectiveFocusNode.hasFocus || _isOpen,
      isEmpty: _isEmpty,
      statesController: _statesController,
      container: MouseRegion(
        cursor: effectiveMouseCursor,
        opaque: false,
        onEnter: (PointerEnterEvent event) => _handleHover(true),
        onExit: (PointerExitEvent event) => _handleHover(false),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final BoxDecoration decoration = BoxDecoration(
              color: colors.forms.fieldBackgroundDefault,
              boxShadow: SDGAShadows.shadowXL,
              border: Border.all(color: colors.borders.neutralPrimary),
              borderRadius: const BorderRadius.all(
                Radius.circular(SDGANumbers.radiusSmall),
              ),
            );
            if (widget.useBuilder) {
              return SDGAMenu.builder(
                itemExtent: widget.wrapMenuItems ? null : 36.0,
                controller: _controller,
                consumeOutsideTap: true,
                constraints: constraints.copyWith(
                  minHeight: 36.0,
                  maxHeight: 254.0,
                ),
                alignmentOffset: const Offset(0, SDGANumbers.spacingMD),
                // The open list is named after the field for screen readers.
                semanticLabel: _menuSemanticLabel,
                childFocusNode: _effectiveFocusNode,
                onOpen: () {
                  _handleOpen(true);
                  _scrollToHighlight();
                },
                onClose: () => _handleOpen(false),
                decoration: decoration,
                itemCount: _items?.length ?? 0,
                itemBuilder: (context, index) {
                  final SDGADropdownItem<T> item = _items![index];
                  return RenderDropdownItem(
                    key: _buttonItemKeys[index],
                    item: item,
                    highlighted: index == _highlightedIndex,
                    multiselect: widget._multiselect,
                    onTap: () => _onItemSelected(item),
                    selected: widget._multiselect
                        ? _effectiveSelectedItems.contains(item)
                        : _effectiveSelectedItem == item,
                  );
                },
                builder: _builder,
              );
            } else {
              return SDGAMenu(
                controller: _controller,
                consumeOutsideTap: true,
                constraints: constraints.copyWith(
                  minHeight: 36.0,
                  maxHeight: 254.0,
                ),
                alignmentOffset: const Offset(0, SDGANumbers.spacingMD),
                // The open list is named after the field for screen readers.
                semanticLabel: _menuSemanticLabel,
                childFocusNode: _effectiveFocusNode,
                onOpen: () {
                  _handleOpen(true);
                  _scrollToHighlight();
                },
                onClose: () => _handleOpen(false),
                decoration: decoration,
                buildItems: (context, controller) {
                  if (_items == null) return [];
                  return List.generate(_items!.length, (index) {
                    final SDGADropdownItem<T> item = _items![index];
                    return RenderDropdownItem(
                      key: _buttonItemKeys[index],
                      item: item,
                      highlighted: index == _highlightedIndex,
                      multiselect: widget._multiselect,
                      onTap: () => _onItemSelected(item),
                      selected: widget._multiselect
                          ? _effectiveSelectedItems.contains(item)
                          : _effectiveSelectedItem == item,
                    );
                  });
                },
                builder: _builder,
              );
            }
          },
        ),
      ),
      decoration: SDGAInputDecoration(
        enabled: _isEnabled,
        label: widget.label,
        labelText: widget.labelText,
        hintFadeDuration: widget.hintFadeDuration,
        hintMaxLines: !_controller.isOpen ? widget.hintMaxLines : null,
        hintText: !_controller.isOpen ? widget.hintText : null,
        hintTextDirection: !_controller.isOpen
            ? widget.hintTextDirection
            : null,
        error: widget.error,
        errorText: widget.errorText,
        errorMaxLines: widget.errorMaxLines,
        helper: widget.helper,
        helperText: widget.helperText,
        helperMaxLines: widget.helperMaxLines,
        style: widget.style,
        size: widget.size,
      ),
      child: MouseRegion(
        cursor: effectiveMouseCursor,
        opaque: false,
        child: Row(
          children: [
            Expanded(child: _buildChild()),
            const SizedBox(width: SDGANumbers.spacingXS),
            if (_isEnabled &&
                widget.addClearButton &&
                !_isEmpty &&
                !widget.readOnly) ...[
              SDGAButton.icon(
                icon: const Icon(SDGAIconsStroke.cancel01),
                size: SDGAWidgetSize.small,
                style: SDGAButtonStyle.subtle,
                tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
                onPressed: _clear,
              ),
              const SizedBox(width: SDGANumbers.spacingXS),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.borders.backgroundNeutral,
                ),
                child: const SizedBox(width: 1, height: 16),
              ),
              const SizedBox(width: SDGANumbers.spacingXS),
            ],
            if (widget.customSuffixIcon != null)
              IconTheme.merge(
                data: IconThemeData(color: colors.icons.defaultColor),
                child: widget.customSuffixIcon!,
              )
            else
              SDGAExpandIcon(isExpanded: _isOpen, iconSize: 20),
          ],
        ),
      ),
    );

    return IgnorePointer(
      ignoring: !_isEnabled || widget.readOnly,
      child: _SDGADropdownScope(
        wrapMenuItems: widget.wrapMenuItems,
        overflow: widget.overflow,
        child: child,
      ),
    );
  }

  Widget _buildChild() {
    if (_isEmpty || (_searchable && _controller.isOpen)) {
      return const SizedBox();
    }

    String text;
    if (widget._multiselect) {
      final items = _effectiveSelectedItems;
      text =
          widget.customizeSelectionsText?.call(
            items.map((i) => i.value).whereType<T>().toList(),
          ) ??
          items.map((item) => item.label!).join(', ');
    } else {
      final item = _effectiveSelectedItem!;
      text = widget.customizeSelectionText?.call(item.value) ?? item.label!;
    }

    return Text(
      text,
      style: widget.size.textStyle,
      overflow: widget.overflow,
      maxLines: widget.maxLines,
    );
  }

  Widget _builder(
    BuildContext context,
    SDGAMenuController controller,
    Widget? child,
  ) {
    final Widget field;
    if (_searchable) {
      field = SDGATextField(
        enabled: _isEnabled,
        readOnly: widget.readOnly,
        controller: _searchController,
        focusNode: _effectiveFocusNode,
        mouseCursor: _controller.isOpen
            ? SystemMouseCursors.text
            : SystemMouseCursors.click,
        onTap: _isEnabled && !widget.readOnly ? _controller.open : null,
        onChanged: (value) {
          _filteredItems = widget.onFilter!(value);
          _highlightFirstMatch(value);
          setState(() {});
        },
        // Keep the focus (and the keyboard navigation) in the field while
        // toggling items of an open multiselect menu.
        onEditingComplete: widget._multiselect && _controller.isOpen
            ? () {}
            : null,
        onSubmitted: (value) {
          if (_highlightedItem != null) {
            _selectHighlighted();
            return;
          }
          final List<SDGADropdownItem<T>>? items = _filteredItems;
          if (items != null && items.length == 1) {
            _onItemSelected(items[0]);
          }
        },
        decoration: SDGAInputDecoration(
          style: widget.style,
          size: widget.size,
          suffix: const SizedBox(width: SDGANumbers.spacingXS + 20),
          hintText: _controller.isOpen ? widget.hintText : null,
          hintMaxLines: _controller.isOpen ? widget.hintMaxLines : null,
          hintTextDirection: _controller.isOpen
              ? widget.hintTextDirection
              : null,
        ),
      );
    } else {
      field = SDGAAction(
        focusNode: _effectiveFocusNode,
        canRequestFocus: widget.canRequestFocus,
        autofocus: widget.autofocus,
        onTap: _isEnabled ? _toggleDropdown : null,
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => SDGAUtils.resolveWidgetState<Color?>(
            states,
            fallback: null,
            pressed: SDGAColorScheme.of(context).forms.fieldBackgroundPressed,
          ),
        ),
        borderRadius: const BorderRadius.all(
          Radius.circular(SDGANumbers.radiusSmall),
        ),
      );
    }
    return Actions(
      actions: _keyboardActions,
      child: Shortcuts(
        shortcuts: _searchable ? _searchShortcuts : _buttonShortcuts,
        child: field,
      ),
    );
  }

  void _toggleDropdown() {
    if (widget.readOnly && !_controller.isOpen) return;
    if (_controller.isOpen) {
      _controller.close();
    } else {
      _controller.open();
    }
  }

  void _onItemSelected(SDGADropdownItem<T> item) {
    if (widget.readOnly) return;
    if (widget._multiselect) {
      final List<T> nextValues = _effectiveSelectedItems
          .map((e) => e.value)
          .whereType<T>()
          .toList();

      if (nextValues.contains(item.value)) {
        nextValues.remove(item.value);
      } else {
        nextValues.add(item.value as T);

        if (widget.items != null) {
          nextValues.sort(
            (a, b) => widget.items!
                .indexWhere((i) => i.value == a)
                .compareTo(widget.items!.indexWhere((i) => i.value == b)),
          );
        }
      }

      if (!_isControlled) {
        setState(() {
          _internalSelectedItems.clear();
          _internalSelectedItems.addAll(
            nextValues.map((v) => _getItem(v)).whereType<SDGADropdownItem<T>>(),
          );
        });
      }

      widget.onMultiSelected?.call(nextValues);
    } else if (_effectiveSelectedItem != item) {
      _controller.close();
      if (!_isControlled) {
        setState(() => _internalSelectedItem = item);
      }
      widget.onSelected?.call(item.value);
    }
  }

  void _clear() {
    _controller.close();

    if (widget._multiselect) {
      if (!_isControlled) {
        setState(() => _internalSelectedItems.clear());
      }
      widget.onMultiSelected?.call(List.empty());
    } else {
      if (!_isControlled) {
        setState(() => _internalSelectedItem = null);
      }
      widget.onSelected?.call(null);
    }
  }
}

class _ArrowUpIntent extends Intent {
  const _ArrowUpIntent();
}

class _ArrowDownIntent extends Intent {
  const _ArrowDownIntent();
}

class _EnterIntent extends Intent {
  const _EnterIntent();
}

// An action that is only enabled, and so only consumes its key, while
// [isEnabled] returns true. Otherwise the key goes on to the enclosing
// shortcuts, for example Enter to the field's own activation.
class _DropdownKeyAction<I extends Intent> extends Action<I> {
  _DropdownKeyAction({required this._isEnabled, required this.onInvoke});

  final bool Function() _isEnabled;
  final VoidCallback onInvoke;

  @override
  bool isEnabled(I intent) => _isEnabled();

  @override
  Object? invoke(I intent) {
    onInvoke();
    return null;
  }
}
