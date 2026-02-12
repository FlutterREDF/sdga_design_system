import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

part 'sdga_dropdown_item.dart';

/// A customizable dropdown input widget for single or multi selections.
///
/// This widget provides a an input field that, when tapped, displays a dropdown
/// menu for selecting a single/multiple items from a list of options.
///
/// {@tool sample}
/// ```dart
/// SDGADropdownInput.multiselect(
///   labelText: 'Label',
///   hintText: 'Select',
///   addClearButton: true,
///   customizeSelectionsText: (selectedItems) =>
///       '${selectedItems.length} items selected',
///   items: List.generate(
///     10,
///     (index) => SDGADropdownItem(
///       value: index,
///       label: 'Option ${index + 1}',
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
    this.onSelected,
    this.onFilter,
    this.customizeSelectionText,
    this.useBuilder = false,
    this.customSuffixIcon,
  })  : _multiselect = false,
        initialSelections = null,
        onMultiSelected = null,
        customizeSelectionsText = null,
        assert(
          items == null ||
              items.isEmpty ||
              items.map((item) => item.value).toSet().length == items.length,
          'All values within the items must be unique',
        ),
        assert(!(label != null && labelText != null),
            'Declaring both label and labelText is not supported.'),
        assert(!(helper != null && helperText != null),
            'Declaring both helper and helperText is not supported.'),
        assert(!(error != null && errorText != null),
            'Declaring both error and errorText is not supported.');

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
    this.onMultiSelected,
    this.onFilter,
    this.customizeSelectionsText,
    this.useBuilder = false,
    this.customSuffixIcon,
  })  : _multiselect = true,
        initialSelection = null,
        onSelected = null,
        customizeSelectionText = null,
        assert(
          items == null ||
              items.isEmpty ||
              items.map((item) => item.value).toSet().length == items.length,
          'All values within the items must be unique',
        ),
        assert(!(label != null && labelText != null),
            'Declaring both label and labelText is not supported.'),
        assert(!(helper != null && helperText != null),
            'Declaring both helper and helperText is not supported.'),
        assert(!(error != null && errorText != null),
            'Declaring both error and errorText is not supported.');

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

  /// The value used for an initial selection.
  ///
  /// Defaults to null.
  final T? initialSelection;

  /// The values used for an initial selection.
  ///
  /// Defaults to null.
  final List<T>? initialSelections;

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

  final bool _multiselect;

  @override
  State<SDGADropdownInput<T>> createState() => _SDGADropdownInputState<T>();
}

class _SDGADropdownInputState<T> extends State<SDGADropdownInput<T>> {
  final SDGAMenuController _controller = SDGAMenuController();
  final TextEditingController _searchController = TextEditingController();
  final List<SDGADropdownItem<T>> _selectedItems = List.empty(growable: true);
  List<SDGADropdownItem<T>>? _filteredItems;
  SDGADropdownItem<T>? _selectedItem;
  late List<GlobalKey> _buttonItemKeys;

  FocusNode? _focusNode;
  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_focusNode ??= FocusNode());

  bool _menuHasEnabledItem = false;
  bool _isOpen = false;
  bool _isHovering = false;

  // Material states controller.
  WidgetStatesController? _internalStatesController;

  WidgetStatesController get _statesController =>
      widget.statesController ?? _internalStatesController!;
  List<SDGADropdownItem<T>>? get _items => _filteredItems ?? widget.items;
  bool get _searchable => widget.onFilter != null;
  bool get _hasError => widget.errorText != null || widget.error != null;
  bool get _isEnabled => _menuHasEnabledItem && widget.enabled;
  bool get _isEmpty =>
      widget._multiselect ? _selectedItems.isEmpty : _selectedItem == null;

  int? get _selectedIndex {
    if (widget._multiselect) {
      return _selectedItems.isNotEmpty
          ? widget.items
              ?.indexWhere((item) => item.value == _selectedItems.first.value)
          : null;
    } else {
      return _selectedItem != null
          ? widget.items
              ?.indexWhere((item) => item.value == _selectedItem!.value)
          : null;
    }
  }

  void _scrollToHighlight() {
    final int? index = _selectedIndex;
    if (index == null || index == -1) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      final BuildContext? highlightContext =
          _buttonItemKeys[index].currentContext;
      if (highlightContext != null) {
        Scrollable.ensureVisible(highlightContext, alignment: 0.5);
      } else if (widget.useBuilder) {
        for (var i = 0; i < _buttonItemKeys.length; i++) {
          final BuildContext? highlightContext =
              _buttonItemKeys[i].currentContext;
          if (highlightContext != null) {
            final ScrollableState? scrollable =
                Scrollable.maybeOf(highlightContext);
            if (scrollable != null) {
              final double total = scrollable.position.extentTotal -
                  scrollable.position.extentInside;
              scrollable.position
                  .jumpTo(((index - 3) * 36.0).clamp(0.0, total));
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

  @override
  void initState() {
    super.initState();
    _effectiveFocusNode.canRequestFocus = widget.canRequestFocus && _isEnabled;
    _effectiveFocusNode.addListener(_handleFocusChanged);
    _buttonItemKeys = List<GlobalKey>.generate(
        widget.items?.length ?? 0, (int index) => GlobalKey());
    _menuHasEnabledItem = widget.items?.any((item) => item.enabled) == true;

    if (widget._multiselect && widget.initialSelections != null) {
      _selectedItems
          .addAll(widget.initialSelections!.map(_getItem).whereType());
    } else if (!widget._multiselect && widget.initialSelection != null) {
      _selectedItem = _getItem(widget.initialSelection);
    }
    _initStatesController();
  }

  @override
  void didUpdateWidget(SDGADropdownInput<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _focusNode)?.removeListener(_handleFocusChanged);
      (widget.focusNode ?? _focusNode)?.addListener(_handleFocusChanged);
    }

    _effectiveFocusNode.canRequestFocus = widget.canRequestFocus;
    if (oldWidget.items != widget.items) {
      _buttonItemKeys = List<GlobalKey>.generate(
          widget.items?.length ?? 0, (_) => GlobalKey());
      _menuHasEnabledItem = widget.items?.any((item) => item.enabled) == true;

      if (widget._multiselect && _selectedItems.isNotEmpty) {
        if (widget.items == null || widget.items!.isEmpty) {
          _selectedItems.clear();
        } else {
          final List<T?> values =
              _selectedItems.map((item) => item.value).toList();
          _selectedItems.clear();
          _selectedItems.addAll(values.map(_getItem).whereType());
        }
      } else if (!widget._multiselect) {
        _selectedItem = _getItem(_selectedItem?.value);
      }
    }
    if (oldWidget._multiselect != widget._multiselect) {
      _selectedItems.clear();
      _selectedItem = null;
      if (widget._multiselect && widget.initialSelections != null) {
        _selectedItems
            .addAll(widget.initialSelections!.map(_getItem).whereType());
      } else if (!widget._multiselect && widget.initialSelection != null) {
        _selectedItem = _getItem(widget.initialSelection);
      }
    }
    if (widget.statesController == oldWidget.statesController) {
      _statesController.update(WidgetState.disabled, !_isEnabled);
      _statesController.update(WidgetState.hovered, _isHovering);
      _statesController.update(
          WidgetState.focused, _effectiveFocusNode.hasFocus);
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
    if (_statesController.value.contains(WidgetState.focused)) {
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
        child: LayoutBuilder(builder: (context, constraints) {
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
              itemExtent: 36,
              controller: _controller,
              consumeOutsideTap: true,
              constraints:
                  constraints.copyWith(minHeight: 36.0, maxHeight: 254.0),
              alignmentOffset: const Offset(0, SDGANumbers.spacingMD),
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
                  multiselect: widget._multiselect,
                  onTap: () => _onItemSelected(item),
                  selected: widget._multiselect
                      ? _selectedItems.contains(item)
                      : _selectedItem == item,
                );
              },
              builder: _builder,
            );
          } else {
            return SDGAMenu(
              controller: _controller,
              consumeOutsideTap: true,
              constraints:
                  constraints.copyWith(minHeight: 36.0, maxHeight: 254.0),
              alignmentOffset: const Offset(0, SDGANumbers.spacingMD),
              childFocusNode: _effectiveFocusNode,
              onOpen: () {
                _handleOpen(true);
                _scrollToHighlight();
              },
              onClose: () => _handleOpen(false),
              decoration: decoration,
              buildItems: (context, controller) {
                if (_items == null) return [];
                return List.generate(
                  _items!.length,
                  (index) {
                    final SDGADropdownItem<T> item = _items![index];
                    return RenderDropdownItem(
                      key: _buttonItemKeys[index],
                      item: item,
                      multiselect: widget._multiselect,
                      onTap: () => _onItemSelected(item),
                      selected: widget._multiselect
                          ? _selectedItems.contains(item)
                          : _selectedItem == item,
                    );
                  },
                );
              },
              builder: _builder,
            );
          }
        }),
      ),
      decoration: SDGAInputDecoration(
        enabled: _isEnabled,
        label: widget.label,
        labelText: widget.labelText,
        hintFadeDuration: widget.hintFadeDuration,
        hintMaxLines: !_controller.isOpen ? widget.hintMaxLines : null,
        hintText: !_controller.isOpen ? widget.hintText : null,
        hintTextDirection:
            !_controller.isOpen ? widget.hintTextDirection : null,
        error: widget.error,
        errorText: widget.errorText,
        errorMaxLines: widget.errorMaxLines,
        helper: widget.helper,
        helperText: widget.helperText,
        helperMaxLines: widget.helperMaxLines,
        style: widget.style,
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
                icon: const SDGAIcon(SDGAIconsStroke.cancel01),
                size: SDGAWidgetSize.small,
                style: SDGAButtonStyle.subtle,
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
      child: child,
    );
  }

  Widget _buildChild() {
    if (_isEmpty || (_searchable && _controller.isOpen)) {
      return const SizedBox();
    }
    String text;
    if (widget._multiselect) {
      if (widget.customizeSelectionsText != null) {
        text = widget.customizeSelectionsText!(
          _selectedItems.map((item) => item.value).whereType<T>().toList(),
        );
      } else {
        text = _selectedItems.map((item) => item.label!).join(', ');
      }
    } else {
      if (widget.customizeSelectionText != null) {
        text = widget.customizeSelectionText!(_selectedItem!.value);
      } else {
        text = _selectedItem!.label!;
      }
    }
    return Text(
      text,
      style: SDGATextStyles.textMediumRegular,
      overflow: TextOverflow.ellipsis,
      maxLines: 1,
    );
  }

  Widget _builder(
      BuildContext context, SDGAMenuController controller, Widget? child) {
    if (_searchable) {
      return SDGATextField(
        enabled: _isEnabled,
        controller: _searchController,
        focusNode: _effectiveFocusNode,
        mouseCursor: _controller.isOpen
            ? SystemMouseCursors.text
            : SystemMouseCursors.click,
        onTap: _isEnabled ? _controller.open : null,
        onChanged: (value) {
          _filteredItems = widget.onFilter!(value);
          setState(() {});
        },
        onSubmitted: (value) {
          final List<SDGADropdownItem<T>>? items = _filteredItems;
          if (items != null && items.length == 1) {
            _onItemSelected(items[0]);
          }
        },
        decoration: SDGAInputDecoration(
          style: widget.style,
          suffix: const SizedBox(width: SDGANumbers.spacingXS + 20),
          hintText: _controller.isOpen ? widget.hintText : null,
          hintMaxLines: _controller.isOpen ? widget.hintMaxLines : null,
          hintTextDirection:
              _controller.isOpen ? widget.hintTextDirection : null,
        ),
      );
    } else {
      return SDGAAction(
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
  }

  int _getIndex(SDGADropdownItem<T> item) {
    if (widget.items == null || widget.items!.isEmpty) return -1;
    return widget.items!.indexOf(item);
  }

  void _toggleDropdown() {
    if (_controller.isOpen) {
      _controller.close();
    } else {
      _controller.open();
    }
  }

  void _onItemSelected(SDGADropdownItem<T> item) {
    if (widget._multiselect) {
      if (_selectedItems.contains(item)) {
        _selectedItems.remove(item);
      } else {
        _selectedItems.add(item);
        _selectedItems.sort((a, b) => _getIndex(a).compareTo(_getIndex(b)));
      }
      if (widget.onMultiSelected != null) {
        widget.onMultiSelected!(
            _selectedItems.map((item) => item.value).whereType<T>().toList());
      }
      setState(() {});
    } else if (_selectedItem != item) {
      _controller.close();
      widget.onSelected?.call(item.value);
      setState(() => _selectedItem = item);
    }
  }

  void _clear() {
    _controller.close();
    if (widget._multiselect) {
      _selectedItems.clear();
      widget.onMultiSelected?.call(List.empty());
      setState(() {});
    } else {
      _selectedItem = null;
      widget.onSelected?.call(null);
      setState(() {});
    }
  }
}
