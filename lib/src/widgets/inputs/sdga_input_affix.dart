// Derived from Flutter 3.50.3: `DropdownMenu`
// (packages/flutter/lib/src/material/dropdown_menu.dart).

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:sdga_design_system/src/src.dart';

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
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final SDGAInputAffixWrapper? wrapper =
        SDGAInputAffixWrapper.maybeOf(context);
    final bool disabled = wrapper?.disabled == true;
    final Color? color = style == SDGAInputAffixStyle.solid
        ? disabled
            ? colors.globals.backgroundDisabled
            : isDark
                ? SDGAColors.neutral.shade700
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
            ? const EdgeInsets.symmetric(
                horizontal: SDGANumbers.spacingLG,
                vertical: SDGANumbers.spacingXXS,
              )
            : EdgeInsets.zero,
        child: AnimatedDefaultTextStyle(
          duration: kThemeAnimationDuration,
          style: SDGATextStyles.textMediumRegular.copyWith(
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
    return SDGAInputAffix(
      style: style,
      child: Text(text),
    );
  }
}

/// A widget that represents a dropdown prefix or suffix element in an input field.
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
  }) : assert(
          () {
            // Group titles and dividers have no value, so they are skipped.
            final values = items
                .map((item) => item.value)
                .where((value) => value != null)
                .toList();
            return values.toSet().length == values.length;
          }(),
          'All values within the items must be unique',
        );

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
        widget.items.length, (int index) => GlobalKey());
    _menuHasEnabledItem = widget.items.any((item) => item.enabled) == true;
  }

  @override
  void didUpdateWidget(SDGAInputDropdownAffix<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.items != widget.items) {
      _buttonItemKeys =
          List<GlobalKey>.generate(widget.items.length, (_) => GlobalKey());
      _menuHasEnabledItem = widget.items.any((item) => item.enabled) == true;
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _handleOpen(bool open) {
    if (open != _isOpen) {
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
    final SDGAInputAffixWrapper? wrapper =
        SDGAInputAffixWrapper.maybeOf(context);
    final bool disabled = !_menuHasEnabledItem || wrapper?.disabled == true;
    final Size? containerSize = wrapper?.containerSize;
    final Size? affixSize = wrapper?.affixSize;
    final BoxConstraints constraints;
    final Widget text =
        Text(_value, maxLines: 1, overflow: TextOverflow.ellipsis);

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
      buildItems: (context, controller) => List.generate(
        widget.items.length,
        (index) {
          final SDGADropdownItem<T> item = widget.items[index];
          return RenderDropdownItem(
            key: _buttonItemKeys[index],
            item: item,
            multiselect: false,
            onTap: () => _onItemSelected(item),
            selected: widget.selectedItem == item.value,
          );
        },
      ),
      builder: (context, controller, child) {
        return SDGAInputAffix(
          style: SDGAInputAffixStyle.subtle,
          padded: false,
          center: false,
          child: SDGAAction(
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
                focused:
                    Border.all(color: colors.controls.neutralFocused, width: 4),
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
              padding: const EdgeInsets.symmetric(
                vertical: SDGANumbers.spacingXXS,
                horizontal: SDGANumbers.spacingXL,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.icon != null) ...[
                    widget.icon!,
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
                  SDGAExpandIcon(isExpanded: _isOpen, iconSize: 20),
                ],
              ),
            ),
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

  @override
  bool updateShouldNotify(covariant SDGAInputAffixWrapper oldWidget) {
    return isPrefix != oldWidget.isPrefix ||
        disabled != oldWidget.disabled ||
        containerSize != oldWidget.containerSize ||
        affixSize != oldWidget.affixSize;
  }

  /// Finds this [SDGAInputAffixWrapper] in the widget tree.
  static SDGAInputAffixWrapper of(BuildContext context) => maybeOf(context)!;

  /// Finds this [SDGAInputAffixWrapper] in the widget tree.
  static SDGAInputAffixWrapper? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SDGAInputAffixWrapper>();
}
