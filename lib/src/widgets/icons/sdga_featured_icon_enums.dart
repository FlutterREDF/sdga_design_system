part of 'sdga_featured_icon.dart';

/// Defines the visual style variants available for featured icons.
///
/// Featured icons can be rendered in different styles to match various design
/// contexts and background colors. Each style offers a distinct visual treatment
/// of the icon.
///
/// ```dart
/// SDGAFeaturedIcon(style: SDGAFeaturedIconStyle.outline)
/// ```
enum SDGAFeaturedIconStyle {
  /// A high-emphasis style with a dark (solid) background.
  ///
  /// Uses the solid, saturated color as the background and an on-color
  /// (light) icon.
  dark,

  /// A subtle style with a light background.
  ///
  /// Uses the pale tint of the color as the background and the saturated
  /// color for the icon.
  light,

  /// A style that uses outline treatment.
  ///
  /// Renders the icon with an outlined appearance for a more subtle look.
  outline,
}

/// Predefined size configurations for featured icons.
///
/// This enum provides standardized size combinations for featured icons,
/// where each variant defines both the container size and the icon size
/// to maintain consistent proportions.
///
/// ```dart
/// SDGAFeaturedIcon(size: SDGAFeaturedIconSizes.medium)
/// ```
enum SDGAFeaturedIconSizes {
  /// A featured icon of 32.0 pixels container size with 16.0 pixels icon size.
  ///
  /// Suitable for compact layouts where space is limited.
  small(32.0, 16.0),

  /// A featured icon of 40.0 pixels container size with 20.0 pixels icon size.
  ///
  /// The standard size, appropriate for most use cases.
  medium(40.0, 20.0),

  /// A featured icon of 48.0 pixels container size with 24.0 pixels icon size.
  ///
  /// Used when the icon needs to be more prominent.
  large(48.0, 24.0),

  /// A featured icon of 56.0 pixels container size with 28.0 pixels icon size.
  ///
  /// The largest option, suitable for key visual elements.
  extraLarge(56.0, 28.0);

  /// The size of the container in logical pixels.
  final double size;

  /// The size of the icon within the container in logical pixels.
  final double iconSize;

  const SDGAFeaturedIconSizes(this.size, this.iconSize);
}
