part of 'sdga_dropdown_input.dart';

/// A private inherited widget that propagates overflow and layout options
/// down to the dropdown menu items.
class _SDGADropdownScope extends InheritedWidget {
  /// Creates a [_SDGADropdownScope] inherited widget.
  const _SDGADropdownScope({
    required super.child,
    required this.wrapMenuItems,
    this.overflow,
  });

  /// Whether the items inside the dropdown menu list should wrap onto multiple lines.
  final bool wrapMenuItems;

  /// How visual overflow of the text should be handled if wrapping is disabled.
  final TextOverflow? overflow;

  @override
  bool updateShouldNotify(covariant _SDGADropdownScope oldWidget) {
    return wrapMenuItems != oldWidget.wrapMenuItems ||
        overflow != oldWidget.overflow;
  }

  /// Finds this [_SDGADropdownScope] in the widget tree.
  static _SDGADropdownScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SDGADropdownScope>();
}
