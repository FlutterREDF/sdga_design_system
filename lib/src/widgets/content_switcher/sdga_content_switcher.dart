// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// A widget that displays a content switcher, allowing the user
/// to switch between different items.
///
/// The [SDGAContentSwitcher] widget provides a tabbed interface
/// for switching between multiple items. It displays a list of
/// items as tabs, and the user can select one of them to display
/// its corresponding content.
///
/// {@tool sample}
///
/// ```dart
/// SDGAContentSwitcher<int>(
///   items: [1, 2, 3],
///   selectedItem: 2,
///   getText: (item) => 'Item $item',
///   onChanged: (item) {
///     print('Selected item: $item');
///   },
///   scrollable: true,
/// )
/// ```
/// {@end-tool}
class SDGAContentSwitcher<T> extends StatelessWidget {
  /// Creates a [SDGAContentSwitcher] widget
  ///
  /// The [SDGAContentSwitcher] widget itself does not maintain any
  /// state. Instead, when the selected item changes, the widget calls
  /// the [onChanged] callback. Most widgets that use the [SDGAContentSwitcher]
  /// will listen for the [onChanged] callback and rebuild the content switcher
  /// with a new [selectedItem] value to update the visual appearance and display
  /// the corresponding content.
  const SDGAContentSwitcher({
    super.key,
    required this.items,
    required this.selectedItem,
    required this.onChanged,
    required this.getText,
    this.scrollable = true,
    this.onColor = false,
    this.physics,
    this.padding,
  }) : assert(items.length > 0,
            'The [items] array must contain at least one item');

  /// The list of items to be displayed in the content switcher.
  ///
  /// This list must contain at least one item.
  final List<T> items;

  /// The currently selected item.
  final T? selectedItem;

  /// Callback function called when the selected item is changed by the user.
  ///
  /// The new selected item is passed as an argument to the callback.
  ///
  /// If this callback is null, the content switcher will be disabled.
  final ValueChanged<T>? onChanged;

  /// A function that converts an item to a string representation for display.
  ///
  /// This function will be used to display the text for each item in the content switcher.
  final String Function(T item) getText;

  /// Determines whether the content switcher should be scrollable.
  ///
  /// If set to `true` (default), the content switcher will be scrollable if the items cannot fit within the available space.
  /// If set to `false`, the content switcher will not be scrollable, and items will share the same width.
  final bool scrollable;

  /// Indicates whether the content switcher is on a darker background.
  final bool onColor;

  /// How the scroll view should respond to user input.
  ///
  /// For example, determines how the scroll view continues to animate after the
  /// user stops dragging the scroll view.
  ///
  /// Defaults to matching platform conventions.
  final ScrollPhysics? physics;

  /// The amount of space by which to inset the content inside he scroll view.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    Widget child = SizedBox(
      height: 32.0,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: List.generate(
          items.length,
          (index) {
            final child = _buildTab(index, colors);
            if (scrollable) return child;
            return Expanded(child: child);
          },
        ),
      ),
    );
    if (scrollable) {
      child = SingleChildScrollView(
        padding: padding,
        physics: physics,
        scrollDirection: Axis.horizontal,
        child: child,
      );
    }

    return DefaultTextStyle(
      style: SDGATextStyles.textMediumRegular,
      child: child,
    );
  }

  Widget _buildTab(int index, SDGAColorScheme colors) {
    const Radius radius = Radius.circular(SDGANumbers.radiusMedium);
    final T item = items[index];
    final String text = getText(item);
    final bool startCorner = index == 0;
    final bool endCorner = index == items.length - 1;
    final bool isSelected = selectedItem == item;

    return SDGAAction(
      key: ValueKey(item),
      animationDuration:
          onColor ? Duration.zero : const Duration(milliseconds: 100),
      borderRadius: BorderRadiusDirectional.only(
        topStart: startCorner ? radius : Radius.zero,
        bottomStart: startCorner ? radius : Radius.zero,
        topEnd: endCorner ? radius : Radius.zero,
        bottomEnd: endCorner ? radius : Radius.zero,
      ),
      selected: isSelected,
      border: WidgetStateProperty.resolveWith(
        (states) => _getBorder(states, colors),
      ),
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => _getBackgroundColor(states, colors, isSelected),
      ),
      textColor: WidgetStateProperty.resolveWith(
        (states) => _getTextColor(states, colors, isSelected),
      ),
      onTap: onChanged != null ? () => onChanged?.call(item) : null,
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SDGANumbers.spacingLG,
            vertical: SDGANumbers.spacingXS,
          ),
          child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ),
    );
  }

  BoxBorder? _getBorder(Set<WidgetState> states, SDGAColorScheme colors) {
    return SDGAUtils.resolveWidgetState(
      states,
      fallback: null,
      focused: onColor
          ? Border.all(
              color: colors.borders.white,
              width: 2,
            )
          : SDGADoubleBorder(
              firstBorder: Border.all(
                color: colors.texts.onColorPrimary,
                width: 3,
              ),
              secondBorder: Border.all(
                color: colors.borders.black,
                width: 2,
              ),
            ),
    );
  }

  Color? _getBackgroundColor(
      Set<WidgetState> states, SDGAColorScheme colors, bool isSelected) {
    return SDGAUtils.resolveWidgetState(
      states,
      fallback: onColor
          ? colors.buttons.backgroundOnColorDefault
          : colors.buttons.backgroundNeutralDefault,
      selected: onColor
          ? colors.buttons.backgroundPrimaryDefault
          : colors.controls.neutralChecked,
      pressed: isSelected
          ? onColor
              ? colors.buttons.backgroundPrimaryPressed
              : colors.buttons.backgroundBlackPressed
          : onColor
              ? colors.buttons.backgroundTransparentPressed
              : colors.buttons.backgroundNeutralPressed,
      focused: isSelected
          ? onColor
              ? colors.buttons.backgroundPrimaryFocused
              : colors.buttons.backgroundBlackFocused
          : onColor
              ? colors.buttons.backgroundOnColorFocused
              : colors.buttons.backgroundNeutralFocused,
      hovered: isSelected
          ? onColor
              ? colors.buttons.backgroundPrimaryHovered
              : colors.buttons.backgroundBlackHovered
          : onColor
              ? colors.buttons.backgroundOnColorHovered
              : colors.buttons.backgroundNeutralHovered,
    );
  }

  Color? _getTextColor(
      Set<WidgetState> states, SDGAColorScheme colors, bool isSelected) {
    return SDGAUtils.resolveWidgetState(
      states,
      fallback:
          onColor ? colors.texts.onColorPrimary : colors.texts.defaultColor,
      pressed: (isSelected || onColor)
          ? colors.texts.onColorPrimary
          : colors.texts.defaultColor,
      hovered: (isSelected || onColor)
          ? colors.texts.onColorPrimary
          : colors.texts.defaultColor,
      focused: (isSelected || onColor)
          ? colors.texts.onColorPrimary
          : colors.texts.defaultColor,
      selected: colors.texts.onColorPrimary,
      disabled: !isSelected && onColor
          ? colors.globals.textDefaultOnColorDisabled
          : colors.globals.textDefaultDisabled,
    );
  }
}
