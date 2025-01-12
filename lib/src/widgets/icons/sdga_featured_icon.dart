import 'package:flutter/widgets.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

part 'sdga_featured_icon_enums.dart';

/// A widget that displays an icon with a styled background container.
///
/// This widget provides a customizable featured icon that can be rendered with
/// different sizes, styles, colors, and shapes. It supports both circular and
/// rounded rectangle containers, with various background and icon color
/// combinations.
///
/// ```dart
/// SDGAFeaturedIcon(
///   icon: SDGAIcon(SDGAIconsStroke.check),
///   color: SDGAWidgetColor.success,
///   size: SDGAFeaturedIconSizes.large,
/// )
/// ```
class SDGAFeaturedIcon extends StatelessWidget {
  /// Creates an SDGAFeaturedIcon.
  const SDGAFeaturedIcon({
    super.key,
    this.size = SDGAFeaturedIconSizes.large,
    this.style = SDGAFeaturedIconStyle.dark,
    this.color = SDGAWidgetColor.success,
    this.circular = false,
    required this.icon,
  });

  /// The size configuration for the featured icon.
  ///
  /// Controls both the container size and icon size. Defaults to
  /// [SDGAFeaturedIconSizes.large].
  final SDGAFeaturedIconSizes size;

  /// The visual style of the featured icon.
  ///
  /// Determines how the icon and its background are rendered. Defaults to
  /// [SDGAFeaturedIconStyle.dark].
  final SDGAFeaturedIconStyle style;

  /// The color theme of the featured icon.
  ///
  /// Affects both the background and icon colors based on the chosen style.
  /// Defaults to [SDGAWidgetColor.success].
  final SDGAWidgetColor color;

  /// Whether the container should be circular.
  ///
  /// When true, the container will be perfectly circular. When false, it will
  /// use rounded corners with [SDGANumbers.radiusMedium]. Defaults to false.
  final bool circular;

  /// The icon widget to be displayed.
  ///
  /// This widget will be centered within the container and sized according
  /// to the specified [size].
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);

    return Container(
      width: size.size,
      height: size.size,
      decoration: BoxDecoration(
        color: _getBackgroundColor(colors),
        border: style == SDGAFeaturedIconStyle.outline
            ? Border.all(color: color.getBorderColor(colors))
            : null,
        borderRadius: BorderRadius.all(
          Radius.circular(
            circular ? SDGANumbers.radiusFull : SDGANumbers.radiusMedium,
          ),
        ),
      ),
      child: IconTheme.merge(
        data: IconThemeData(
          size: size.iconSize,
          color: style != SDGAFeaturedIconStyle.dark
              ? color.getIconColor(colors)
              : colors.icons.onColor,
        ),
        child: Center(child: icon),
      ),
    );
  }

  Color? _getBackgroundColor(SDGAColorScheme colors) {
    switch (style) {
      case SDGAFeaturedIconStyle.dark:
        return color.getColor(colors);
      case SDGAFeaturedIconStyle.light:
        return color.getLightColor(colors);
      case SDGAFeaturedIconStyle.outline:
        return null;
    }
  }
}
