// Derived from material_ui 1.14.0: `DropdownMenu`
// (lib/src/dropdown_menu.dart).

import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:sdga_design_system/src/src.dart';
import 'package:sdga_design_system/src/widgets/inputs/input_size_metrics.dart';

const Radius _affixRadius = Radius.circular(SDGANumbers.radiusSmall);

/// Defines the visual style of an input affix.
///
/// The style determines how the affix appears in relation to the input field.
enum SDGAInputAffixStyle {
  /// Affix appears with a solid background, clearly separated from the input.
  solid,

  /// Affix appears with a subtle visual treatment, more integrated with the input.
  subtle,
}

/// A widget that represents a custom prefix or suffix element in an input field.
class SDGAInputAffix extends StatelessWidget {
  /// Creates a custom widget input affix.
  const SDGAInputAffix({
    super.key,
    required this.child,
    this.padded = true,
    this.center = true,
    this.style = SDGAInputAffixStyle.solid,
  });

  /// The custom widget to display in the affix.
  final Widget child;

  /// Whether to apply standard padding to the affix content.
  ///
  /// When true, the affix content will have padding applied according to the
  /// design system's specifications. Defaults to true.
  final bool padded;

  /// Whether to center the child or not.
  final bool center;

  /// The visual style of the affix.
  ///
  /// Determines how the affix appears in relation to the input field.
  /// Defaults to [SDGAInputAffixStyle.solid].
  final SDGAInputAffixStyle style;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final SDGAInputAffixWrapper? wrapper = SDGAInputAffixWrapper.maybeOf(
      context,
    );
    final bool disabled = wrapper?.disabled == true;
    final SDGAInputSize size = wrapper?.size ?? SDGAInputSize.large;
    // The DGA "Input Prefix-Suffix" binds Button/button-background-neutral-
    // default (and Global/background-disabled when disabled), like the
    // buttons of SDGANumberInput and SDGAInputDropdownAffix.
    final Color? color = style == SDGAInputAffixStyle.solid
        ? disabled
              ? colors.globals.backgroundDisabled
              : colors.buttons.backgroundNeutralDefault
        : null;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: wrapper != null
            ? BorderRadiusDirectional.only(
                topStart: wrapper.isPrefix ? _affixRadius : Radius.zero,
                topEnd: wrapper.isPrefix ? Radius.zero : _affixRadius,
                bottomStart: wrapper.isPrefix ? _affixRadius : Radius.zero,
                bottomEnd: wrapper.isPrefix ? Radius.zero : _affixRadius,
              )
            : null,
        color: color,
      ),
      child: Padding(
        padding: padded
            ? EdgeInsets.symmetric(
                horizontal: size.affixHorizontalPadding,
                vertical: SDGANumbers.spacingXXS,
              )
            : EdgeInsets.zero,
        child: AnimatedDefaultTextStyle(
          duration: kThemeAnimationDuration,
          style: size.textStyle.copyWith(
            color: disabled
                ? colors.globals.textDefaultDisabled
                : colors.texts.secondaryParagraph,
          ),
          child: center
              ? Center(widthFactor: 1, heightFactor: 1, child: child)
              : child,
        ),
      ),
    );
  }
}

/// A widget that represents a text prefix or suffix element in an input field.
class SDGAInputTextAffix extends StatelessWidget {
  /// Creates a text-based input affix.
  const SDGAInputTextAffix(
    this.text, {
    super.key,
    this.style = SDGAInputAffixStyle.solid,
  });

  /// The text to display in the affix.
  final String text;

  /// The visual style of the affix.
  ///
  /// Determines how the affix appears in relation to the input field.
  /// Defaults to [SDGAInputAffixStyle.solid].
  final SDGAInputAffixStyle style;

  @override
  Widget build(BuildContext context) {
    return SDGAInputAffix(style: style, child: Text(text));
  }
}

/// The Saudi Riyal sign ([SDGARiyal.symbol]) as the prefix or suffix of an
/// amount field.
///
/// Give it as the decoration's [SDGAInputDecoration.prefix] or
/// [SDGAInputDecoration.suffix]: it shows on the **left** of the field in
/// both directions, as the Saudi Central Bank (SAMA) guidelines put the sign
/// left of the number. In a right-to-left layout a prefix moves to the
/// suffix side (and a suffix to the prefix side in a left-to-right one),
/// unless that side already has an affix.
///
/// ```dart
/// SDGATextFormField(
///   keyboardType: const TextInputType.numberWithOptions(decimal: true),
///   decoration: const SDGAInputDecoration(
///     label: SDGALabel('المبلغ'),
///     prefix: SDGARiyalAffix(),
///   ),
/// )
/// ```
///
/// Screen readers hear [semanticsLabel], by default "Saudi riyal" ("ريال
/// سعودي" in Arabic) from [SDGALocalizations.riyalAffixSemanticLabel].
///
/// For an amount field that also groups thousands and returns a number, use
/// [SDGANumberInput.amount] or [SDGANumberFormField.amount], which add this
/// affix themselves.
class SDGARiyalAffix extends StatelessWidget {
  /// Creates a Riyal sign affix.
  const SDGARiyalAffix({
    super.key,
    this.style = SDGAInputAffixStyle.solid,
    this.semanticsLabel,
  });

  /// The visual style of the affix.
  ///
  /// Defaults to [SDGAInputAffixStyle.solid].
  final SDGAInputAffixStyle style;

  /// What screen readers hear for the sign.
  ///
  /// Defaults to [SDGALocalizations.riyalAffixSemanticLabel]: "Saudi
  /// riyal", or "ريال سعودي" when the app's locale is Arabic.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return SDGAInputAffix(
      style: style,
      child: Semantics(
        label:
            semanticsLabel ??
            SDGALocalizations.of(context).riyalAffixSemanticLabel,
        child: ExcludeSemantics(child: Text.rich(SDGARiyal.symbolSpan())),
      ),
    );
  }
}

/// A widget that represents a dropdown prefix or suffix element in an input field.
///
/// ### Keyboard navigation
///
/// Like [SDGADropdownInput], while the menu is open the up and down arrow keys
/// move a highlight through the items, skipping group titles, dividers and
/// disabled items, and wrapping around at either end. The first press
/// highlights the current selection if there is one. Enter selects the
/// highlighted item and Escape closes the menu.
///
/// The keys work whether the focus is on the affix itself (for example after
/// tabbing to it and opening the menu with Enter or Space) or on the text
/// field it decorates (after opening the menu with a tap while typing). The
/// focus stays where it is in both cases.
class SDGAInputDropdownAffix<T> extends StatefulWidget {
  /// Creates a text-based input affix.
  SDGAInputDropdownAffix({
    super.key,
    required this.hint,
    required this.items,
    this.icon,
    this.customizeSelectionText,
    this.selectedItem,
    this.onSelected,
    this.maxTextWidth,
    this.style = SDGAInputAffixStyle.solid,
  }) : assert(() {
         // Group titles and dividers have no value, so they are skipped.
         final values = items
             .map((item) => item.value)
             .where((value) => value != null)
             .toList();
         return values.toSet().length == values.length;
       }(), 'All values within the items must be unique');

  /// The hint to display in the dropdown affix.
  ///
  /// Only shown when no item is selected.
  final String hint;

  /// The visual style of the affix.
  ///
  /// Determines how the affix appears in relation to the input field.
  /// Defaults to [SDGAInputAffixStyle.solid].
  final SDGAInputAffixStyle style;

  /// The icon to display in the affix before the text.
  final Widget? icon;

  /// The list of items the user can select.
  ///
  /// If the list of items is null or empty then the dropdown
  /// will be disabled.
  final List<SDGADropdownItem<T>> items;

  /// A custom function to customize the text displayed in the dropdown
  /// input field when an item is selected.
  ///
  /// If this callback is null, the [SDGADropdownItem.label] of the
  /// selected item will be displayed.
  final String Function(T? selectedItem)? customizeSelectionText;

  /// The selected item in this dropdown.
  final T? selectedItem;

  /// The callback is called when a selection is made.
  ///
  /// If null, the dropdown will be disabled.
  final ValueChanged<T?>? onSelected;

  /// The maximum width the text can take.
  ///
  /// If null the text will not be constrained
  final double? maxTextWidth;

  @override
  State<SDGAInputDropdownAffix<T>> createState() =>
      _SDGAInputDropdownAffixState<T>();
}

class _SDGAInputDropdownAffixState<T> extends State<SDGAInputDropdownAffix<T>> {
  final FocusNode _focusNode = FocusNode();
  final SDGAMenuController _controller = SDGAMenuController();
  late List<GlobalKey> _buttonItemKeys;
  bool _menuHasEnabledItem = false;
  bool _isOpen = false;

  // The index in [SDGAInputDropdownAffix.items] of the item that the arrow
  // keys highlighted, like `_DropdownMenuState.currentHighlight`.
  int? _highlightedIndex;

  // A context below [_keyboardActions], used to run them for key events that
  // reach the decorated text field instead of the affix.
  final GlobalKey _shortcutsKey = GlobalKey();

  // The affix is not a text field, so Enter needs a shortcut of its own, like
  // `DropdownMenu._selectOnlyShortcuts`. Escape goes to SDGAMenu's dismiss
  // action.
  static const Map<ShortcutActivator, Intent> _shortcuts =
      <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.arrowUp): _ArrowUpIntent(),
        SingleActivator(LogicalKeyboardKey.arrowDown): _ArrowDownIntent(),
        SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
        SingleActivator(LogicalKeyboardKey.enter): _EnterIntent(),
      };

  late final Map<Type, Action<Intent>> _keyboardActions =
      <Type, Action<Intent>>{
        _ArrowUpIntent: _AffixKeyAction<_ArrowUpIntent>(
          isEnabled: () => _canNavigate,
          onInvoke: () => _moveHighlight(-1),
        ),
        _ArrowDownIntent: _AffixKeyAction<_ArrowDownIntent>(
          isEnabled: () => _canNavigate,
          onInvoke: () => _moveHighlight(1),
        ),
        _EnterIntent: _AffixKeyAction<_EnterIntent>(
          isEnabled: () => _highlightedItem != null,
          onInvoke: _selectHighlighted,
        ),
      };

  bool get _isDisabled {
    final SDGAInputAffixWrapper? wrapper = context
        .getInheritedWidgetOfExactType<SDGAInputAffixWrapper>();
    return !_menuHasEnabledItem || wrapper?.disabled == true;
  }

  bool get _canNavigate =>
      _controller.isOpen &&
      !_isDisabled &&
      widget.items.any(RenderDropdownItem.isSelectable);

  // The highlighted item, if it is still a selectable item of an open menu.
  SDGADropdownItem<T>? get _highlightedItem {
    final int? index = _highlightedIndex;
    if (index == null || index >= widget.items.length) return null;
    if (!_controller.isOpen) return null;
    final SDGADropdownItem<T> item = widget.items[index];
    return RenderDropdownItem.isSelectable(item) ? item : null;
  }

  // Moves the highlight by [step] (1 or -1), wrapping around and skipping
  // group titles, dividers and disabled items, like SDGADropdownInput.
  void _moveHighlight(int step) {
    final List<SDGADropdownItem<T>> items = widget.items;
    final int? index = _highlightedItem != null ? _highlightedIndex : null;
    if (index == null && widget.selectedItem != null) {
      // Start on the current selection, so the first press shows it.
      final int selected = items.indexWhere(
        (item) =>
            RenderDropdownItem.isSelectable(item) &&
            item.value == widget.selectedItem,
      );
      if (selected != -1) {
        _setHighlight(selected);
        return;
      }
    }
    _setHighlight(RenderDropdownItem.nextSelectableIndex(items, index, step));
  }

  void _setHighlight(int index) {
    setState(() => _highlightedIndex = index);
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _highlightedIndex != index) return;
      if (index >= _buttonItemKeys.length) return;
      final BuildContext? itemContext = _buttonItemKeys[index].currentContext;
      if (itemContext != null) RenderDropdownItem.revealInMenu(itemContext);
    }, debugLabel: 'SDGAInputDropdownAffix.scrollHighlightIntoView');
  }

  void _selectHighlighted() {
    final SDGADropdownItem<T>? item = _highlightedItem;
    if (item != null) _onItemSelected(item);
  }

  // Whether the primary focus is on the text field that this affix decorates,
  // as it is when the menu was opened with a tap while typing.
  bool get _decoratedFieldHasFocus {
    final BuildContext? focused = FocusManager.instance.primaryFocus?.context;
    if (focused == null || !focused.mounted) return false;
    if (focused.findAncestorStateOfType<EditableTextState>() == null) {
      return false;
    }
    final BuildContext? decorator = context
        .findAncestorStateOfType<State<SDGAInputDecorator>>()
        ?.context;
    if (decorator == null) return false;
    bool inField = false;
    focused.visitAncestorElements((Element element) {
      // Inside this affix (for example its menu) is not the field.
      if (element == context) return false;
      if (element == decorator) {
        inField = true;
        return false;
      }
      return true;
    });
    return inField;
  }

  // While the menu is open, the arrow keys, Enter and Escape that reach the
  // decorated text field drive the menu, like they do on the affix itself.
  // The affix is not an ancestor of the field, so its Shortcuts never see
  // these events.
  KeyEventResult _handleFieldKeyEvent(KeyEvent event) {
    if (event is KeyUpEvent || !_controller.isOpen) {
      return KeyEventResult.ignored;
    }
    final BuildContext? shortcutsContext = _shortcutsKey.currentContext;
    if (shortcutsContext == null || !_decoratedFieldHasFocus) {
      return KeyEventResult.ignored;
    }
    for (final MapEntry<ShortcutActivator, Intent> entry
        in _shortcuts.entries) {
      if (!entry.key.accepts(event, HardwareKeyboard.instance)) continue;
      final Intent intent = entry.value;
      final Action<Intent>? action = Actions.maybeFind<Intent>(
        shortcutsContext,
        intent: intent,
      );
      if (action == null || !action.isEnabled(intent)) {
        return KeyEventResult.ignored;
      }
      Actions.invoke(shortcutsContext, intent);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  SDGADropdownItem<T>? get _selectedItem {
    if (widget.selectedItem == null) return null;
    if (widget.items.isEmpty) return null;
    for (SDGADropdownItem<T> item in widget.items) {
      if (item.value == widget.selectedItem) return item;
    }
    return null;
  }

  String get _value {
    if (widget.selectedItem != null) {
      if (widget.customizeSelectionText != null) {
        return widget.customizeSelectionText!(widget.selectedItem);
      } else {
        return _selectedItem?.label ?? widget.hint;
      }
    } else {
      return _selectedItem?.label ?? widget.hint;
    }
  }

  void _scrollToHighlight() {
    final int? index = widget.selectedItem != null
        ? widget.items.indexWhere((item) => item.value == widget.selectedItem!)
        : null;
    if (index == null || index == -1) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      final BuildContext? highlightContext =
          _buttonItemKeys[index].currentContext;
      if (highlightContext != null) {
        // Only scroll the menu's own list, not the Scrollables that contain
        // the field.
        Scrollable.of(highlightContext).position.ensureVisible(
          highlightContext.findRenderObject()!,
          alignment: 0.5,
        );
      }
    }, debugLabel: 'DropdownMenu.scrollToHighlight');
  }

  @override
  void initState() {
    super.initState();
    _buttonItemKeys = List<GlobalKey>.generate(
      widget.items.length,
      (int index) => GlobalKey(),
    );
    _menuHasEnabledItem = widget.items.any((item) => item.enabled) == true;
  }

  @override
  void didUpdateWidget(SDGAInputDropdownAffix<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.items != widget.items) {
      _buttonItemKeys = List<GlobalKey>.generate(
        widget.items.length,
        (_) => GlobalKey(),
      );
      _menuHasEnabledItem = widget.items.any((item) => item.enabled) == true;
    }
  }

  @override
  void dispose() {
    if (_isOpen) {
      FocusManager.instance.removeEarlyKeyEventHandler(_handleFieldKeyEvent);
    }
    _focusNode.dispose();
    super.dispose();
  }

  void _handleOpen(bool open) {
    _highlightedIndex = null;
    if (open != _isOpen) {
      if (open) {
        FocusManager.instance.addEarlyKeyEventHandler(_handleFieldKeyEvent);
      } else {
        FocusManager.instance.removeEarlyKeyEventHandler(_handleFieldKeyEvent);
      }
      _isOpen = open;
      SchedulerBinding.instance.addPostFrameCallback((Duration _) {
        // Mark dirty after this frame, but only if in a build.
        if (mounted) setState(() {});
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final SDGAInputAffixWrapper? wrapper = SDGAInputAffixWrapper.maybeOf(
      context,
    );
    final bool disabled = !_menuHasEnabledItem || wrapper?.disabled == true;
    final SDGAInputSize size = wrapper?.size ?? SDGAInputSize.large;
    final Size? containerSize = wrapper?.containerSize;
    final Size? affixSize = wrapper?.affixSize;
    final BoxConstraints constraints;
    final Widget text = Text(
      _value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );

    if (containerSize != null && affixSize != null) {
      constraints = BoxConstraints(
        minWidth: affixSize.width,
        maxWidth: containerSize.width,
        minHeight: 36.0,
        maxHeight: 254.0,
      );
    } else {
      constraints = const BoxConstraints(minWidth: 240);
    }
    return SDGAMenu(
      controller: _controller,
      childFocusNode: _focusNode,
      constraints: constraints,
      onOpen: () {
        _scrollToHighlight();
        _handleOpen(true);
      },
      onClose: () => _handleOpen(false),
      alignmentOffset: const Offset(0, SDGANumbers.spacingXS),
      decoration: BoxDecoration(
        color: colors.forms.fieldBackgroundDefault,
        boxShadow: SDGAShadows.shadowXL,
        border: Border.all(color: colors.borders.neutralPrimary),
        borderRadius: const BorderRadius.all(
          Radius.circular(SDGANumbers.radiusSmall),
        ),
      ),
      buildItems: (context, controller) =>
          List.generate(widget.items.length, (index) {
            final SDGADropdownItem<T> item = widget.items[index];
            return RenderDropdownItem(
              key: _buttonItemKeys[index],
              item: item,
              multiselect: false,
              highlighted: index == _highlightedIndex,
              onTap: () => _onItemSelected(item),
              selected: widget.selectedItem == item.value,
            );
          }),
      builder: (context, controller, child) {
        final Widget affix = SDGAInputAffix(
          style: SDGAInputAffixStyle.subtle,
          padded: false,
          center: false,
          child: SDGAAction(
            focusNode: _focusNode,
            onTap: disabled ? null : _toggleDropdown,
            textColor: WidgetStateProperty.resolveWith(
              (states) => SDGAUtils.resolveWidgetState(
                states,
                fallback: colors.texts.defaultColor,
                selected: colors.texts.onColorPrimary,
                disabled: colors.globals.textDefaultDisabled,
              ),
            ),
            border: WidgetStateProperty.resolveWith(
              (states) => SDGAUtils.resolveWidgetState<Border?>(
                states,
                fallback: null,
                focused: Border.all(
                  color: colors.controls.neutralFocused,
                  width: 4,
                ),
              ),
            ),
            borderRadius: wrapper != null
                ? BorderRadiusDirectional.only(
                    topStart: wrapper.isPrefix ? _affixRadius : Radius.zero,
                    topEnd: wrapper.isPrefix ? Radius.zero : _affixRadius,
                    bottomStart: wrapper.isPrefix ? _affixRadius : Radius.zero,
                    bottomEnd: wrapper.isPrefix ? Radius.zero : _affixRadius,
                  )
                : null,
            backgroundColor: WidgetStateProperty.resolveWith(
              (states) => SDGAUtils.resolveWidgetState<Color?>(
                states,
                fallback: widget.style == SDGAInputAffixStyle.solid
                    ? colors.buttons.backgroundNeutralDefault
                    : null,
                focused: colors.buttons.backgroundNeutralFocused,
                hovered: colors.buttons.backgroundNeutralHovered,
                pressed: colors.buttons.backgroundNeutralPressed,
                selected: colors.buttons.backgroundBlackSelected,
              ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: SDGANumbers.spacingXXS,
                horizontal: size.affixHorizontalPadding,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.icon != null) ...[
                    IconTheme.merge(
                      data: IconThemeData(size: size.affixIconSize),
                      child: widget.icon!,
                    ),
                    const SizedBox(width: SDGANumbers.spacingXS),
                  ],
                  if (widget.maxTextWidth != null) ...[
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: widget.maxTextWidth!,
                      ),
                      child: text,
                    ),
                  ] else ...[
                    text,
                  ],
                  const SizedBox(width: SDGANumbers.spacingXS),
                  SDGAExpandIcon(
                    isExpanded: _isOpen,
                    iconSize: size.affixChevronSize,
                  ),
                ],
              ),
            ),
          ),
        );
        return Actions(
          actions: _keyboardActions,
          child: Shortcuts(
            key: _shortcutsKey,
            shortcuts: _shortcuts,
            child: affix,
          ),
        );
      },
    );
  }

  void _toggleDropdown() {
    if (_controller.isOpen) {
      _controller.close();
    } else {
      _controller.open();
    }
  }

  void _onItemSelected(SDGADropdownItem<T> item) {
    _controller.close();
    if (_selectedItem != item) {
      widget.onSelected?.call(item.value);
      // setState(() => _selectedItem = item);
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
// shortcuts, for example Enter to the affix's own activation. The same as
// the one in SDGADropdownInput.
class _AffixKeyAction<I extends Intent> extends Action<I> {
  _AffixKeyAction({required this._isEnabled, required this.onInvoke});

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

/// A widget that inherit some options for the [SDGAInputAffix].
class SDGAInputAffixWrapper extends InheritedWidget {
  /// Create a [SDGAInputAffixWrapper] inherited widget.
  const SDGAInputAffixWrapper({
    super.key,
    required super.child,
    required this.isPrefix,
    required this.disabled,
    required this.containerSize,
    required this.affixSize,
    this.size = SDGAInputSize.large,
  });

  /// If the affix is displayed as prefix, if false it means it's displayed
  /// as suffix
  /// Whether the affix under this wrapper is displayed as prefix, if false
  /// it means that the affix is displayed as suffix.
  final bool isPrefix;

  /// Whether the affix under this wrapper should be disabled or not.
  final bool disabled;

  /// The parent input's container size
  final Size? containerSize;

  /// The size this affix takes
  final Size? affixSize;

  /// The size of the parent input, which sets the affix's padding, text
  /// style and icon size.
  ///
  /// Defaults to [SDGAInputSize.large].
  final SDGAInputSize size;

  @override
  bool updateShouldNotify(covariant SDGAInputAffixWrapper oldWidget) {
    return isPrefix != oldWidget.isPrefix ||
        disabled != oldWidget.disabled ||
        containerSize != oldWidget.containerSize ||
        affixSize != oldWidget.affixSize ||
        size != oldWidget.size;
  }

  /// Finds this [SDGAInputAffixWrapper] in the widget tree.
  static SDGAInputAffixWrapper of(BuildContext context) => maybeOf(context)!;

  /// Finds this [SDGAInputAffixWrapper] in the widget tree.
  static SDGAInputAffixWrapper? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SDGAInputAffixWrapper>();
}
