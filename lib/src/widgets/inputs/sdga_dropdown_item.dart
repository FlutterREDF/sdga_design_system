part of 'sdga_dropdown_input.dart';

enum _SDGADropdownItemType { item, title, divider }

/// Defines a [SDGADropdownInput] menu button that represents one item view in the dropdown.
///
/// See also:
///
/// * [SDGADropdownInput]
class SDGADropdownItem<T> {
  /// Creates an item that is used with [SDGADropdownInput.items].
  const SDGADropdownItem({
    required T this.value,
    required String this.label,
    this.enabled = true,
  }) : _type = _SDGADropdownItemType.item;

  /// Creates a group title.
  const SDGADropdownItem.groupTitle({required String this.label})
      : _type = _SDGADropdownItemType.title,
        enabled = true,
        value = null;

  /// Creates a divider.
  const SDGADropdownItem.divider()
      : _type = _SDGADropdownItemType.divider,
        label = null,
        enabled = true,
        value = null;

  /// The value used to identify this item.
  ///
  /// This value must be unique across all entries in a [SDGADropdownInput].
  final T? value;

  /// The label displayed in the center of the dropdown item.
  final String? label;

  /// Whether the dropdown item is enabled or disabled.
  ///
  /// The default value is true.
  final bool enabled;

  final _SDGADropdownItemType _type;

  @override
  int get hashCode => Object.hash(value, label, enabled, _type);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is SDGADropdownItem &&
            value == other.value &&
            label == other.label &&
            enabled == other.enabled &&
            _type == other._type;
  }
}

/// A widget that renders an [SDGADropdownItem]
class RenderDropdownItem<T> extends StatelessWidget {
  /// Creates a [RenderDropdownItem] widget.
  const RenderDropdownItem({
    super.key,
    required this.item,
    required this.onTap,
    required this.multiselect,
    required this.selected,
    this.highlighted = false,
  });

  /// The item to render.
  final SDGADropdownItem<T> item;

  /// The callback when the item is tapped.
  final VoidCallback onTap;

  /// Whether the item is selected or not.
  final bool selected;

  /// Whether the parent dropdown has multiselect enabled or not.
  final bool multiselect;

  /// Whether the item is highlighted by keyboard navigation.
  ///
  /// A highlighted item is drawn like a focused one, while the keyboard focus
  /// stays on the dropdown field.
  final bool highlighted;

  // Keyboard navigation helpers shared by [SDGADropdownInput] and
  // [SDGAInputDropdownAffix]. This class is hidden from the public API.

  /// Whether the keyboard highlight can land on [item]: an enabled item that
  /// is not a group title or a divider.
  static bool isSelectable<T>(SDGADropdownItem<T> item) =>
      item._type == _SDGADropdownItemType.item && item.enabled;

  /// The index of the next item in [items] that [isSelectable], moving by
  /// [step] (1 or -1) from [from] and wrapping around at either end.
  ///
  /// When [from] is null, a step of 1 starts at the first item and a step of
  /// -1 at the last one. [items] must contain a selectable item.
  static int nextSelectableIndex<T>(
    List<SDGADropdownItem<T>> items,
    int? from,
    int step,
  ) {
    int index = from ?? (step > 0 ? -1 : 0);
    do {
      index = (index + step) % items.length;
    } while (!isSelectable(items[index]));
    return index;
  }

  /// Scrolls the menu that contains [itemContext], and only that menu, just
  /// enough for the item to be fully visible.
  static void revealInMenu(BuildContext itemContext) {
    final RenderObject object = itemContext.findRenderObject()!;
    final ScrollPosition position = Scrollable.of(itemContext).position;
    position.ensureVisible(
      object,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    );
    position.ensureVisible(
      object,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    );
  }

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    switch (item._type) {
      case _SDGADropdownItemType.item:
        return _buildItem(context, colors);
      case _SDGADropdownItemType.title:
        return AnimatedDefaultTextStyle(
          style: SDGATextStyles.textSmallSemiBold
              .copyWith(color: colors.forms.fieldTextLabel),
          duration: kThemeChangeDuration,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              top: SDGANumbers.spacingMD,
              start: SDGANumbers.spacingXL,
              end: SDGANumbers.spacingXL,
            ),
            child: Text(item.label!),
          ),
        );
      case _SDGADropdownItemType.divider:
        return Container(
          height: 1,
          color: colors.borders.backgroundNeutral,
          margin: const EdgeInsets.symmetric(
            horizontal: SDGANumbers.spacingXL,
          ),
        );
    }
  }

  Widget _buildItem(BuildContext context, SDGAColorScheme colors) {
    final _SDGADropdownScope? scope = _SDGADropdownScope.maybeOf(context);
    final TextStyle mainStyle = SDGATextStyles.textMediumRegular.copyWith(
      color: item.enabled
          ? colors.texts.defaultColor
          : colors.globals.textDefaultDisabled,
    );

    final Widget titleText = AnimatedDefaultTextStyle(
      style: mainStyle,
      duration: kThemeChangeDuration,
      child: Padding(
        padding: scope?.wrapMenuItems == true
            ? const EdgeInsets.symmetric(vertical: 6)
            : EdgeInsets.zero,
        child: Text(
          item.label!,
          maxLines: scope?.wrapMenuItems == true ? 3 : 1,
          overflow: scope?.overflow ?? TextOverflow.ellipsis,
        ),
      ),
    );

    // The keyboard highlight looks like focus.
    Set<WidgetState> effectiveStates(Set<WidgetState> states) =>
        highlighted ? <WidgetState>{...states, WidgetState.focused} : states;

    // Like PopupMenuItem and CheckedPopupMenuItem: one node per item, with the
    // menu item role (a checkbox menu item when multiselect), the enabled
    // state, and the selected or checked state.
    return MergeSemantics(
      child: Semantics(
        role: multiselect
            ? SemanticsRole.menuItemCheckbox
            : SemanticsRole.menuItem,
        button: true,
        enabled: item.enabled,
        selected: multiselect ? null : selected,
        checked: multiselect ? selected : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SDGANumbers.spacingMD,
          ),
          child: SDGAAction(
            borderRadius: const BorderRadius.all(
              Radius.circular(SDGANumbers.radiusSmall),
            ),
            border: WidgetStateProperty.resolveWith(
              (states) => SDGAUtils.resolveWidgetState<Border?>(
                effectiveStates(states),
                fallback: null,
                focused: Border.all(color: colors.controls.neutralFocused),
              ),
            ),
            onTap: item.enabled ? onTap : null,
            backgroundColor: WidgetStateProperty.resolveWith(
              (states) => SDGAUtils.resolveWidgetState<Color?>(
                effectiveStates(states),
                fallback: null,
                focused: colors.buttons.backgroundNeutralFocused,
                hovered: colors.buttons.backgroundNeutralHovered,
                pressed: colors.buttons.backgroundNeutralPressed,
              ),
            ),
            child: SafeArea(
              top: false,
              bottom: false,
              minimum: const EdgeInsets.symmetric(
                horizontal: SDGANumbers.spacingMD,
              ),
              child: SDGAAnimatedWidget<IconThemeData>(
                duration: kThemeChangeDuration,
                value: IconThemeData(
                  size: 24.0,
                  color: item.enabled
                      ? colors.icons.defaultColor
                      : colors.globals.iconDefaultDisabled,
                ),
                lerp: (a, b, t) => IconThemeData.lerp(a, b, t),
                builder: (context, value, child) {
                  return IconTheme.merge(data: value, child: child!);
                },
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 36),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (multiselect) ...[
                        // The item itself carries the checked state.
                        ExcludeSemantics(
                          child: SDGACheckbox(
                            value: selected,
                            size: SDGACheckBoxSize.small,
                            style: SDGAToggleableStyle.neutral,
                            onChanged: (value) => onTap(),
                          ),
                        ),
                        const SizedBox(width: SDGANumbers.spacingMD),
                      ],
                      Expanded(child: titleText),
                      if (!multiselect && selected) ...[
                        const SizedBox(width: SDGANumbers.spacingMD),
                        const SDGAIcon(
                          SDGAIconsStroke.tick02,
                          size: 20,
                          textDirection: TextDirection.ltr,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
