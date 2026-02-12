part of 'sdga_tag.dart';

/// Defines the color scheme for a tag.
///
/// Used to visually differentiate tags based on their purpose or context.
/// The color choice helps users quickly identify the tag's meaning within
/// the user interface.
enum SDGATagColor {
  /// Default color scheme for tags that don't require specific emphasis.
  ///
  /// Used when the tag needs to convey information without drawing excessive attention.
  neutral,

  /// Color scheme indicating a successful or positive state.
  ///
  /// Typically used to highlight completed actions or positive outcomes.
  success,

  /// Color scheme indicating an error or critical state.
  ///
  /// Used to draw immediate attention to issues or problems that need addressing.
  error,

  /// Color scheme indicating a warning or cautionary state.
  ///
  /// Used for situations that require user attention but aren't critical errors.
  warning,

  /// Color scheme designed to be visible on colored backgrounds.
  ///
  /// Ensures readability when the tag is placed on various background colors.
  onColor,

  /// Color scheme for informational or neutral states.
  ///
  /// Used to present additional information without implying success or error.
  info,
}

/// Defines the size variations available for tags.
///
/// Provides different size options to accommodate various use cases and
/// layout requirements within the interface.
enum SDGATagSize {
  /// Standard size for most common use cases.
  ///
  /// Recommended for general purpose tags in normal content flows.
  medium,

  /// Compact size for space-constrained situations.
  ///
  /// Useful when tags need to fit in tighter spaces while remaining readable.
  small,

  /// Smallest available size for tags.
  ///
  /// Best used when space is very limited or when tags need to be especially compact.
  extraSmall,
}

/// Defines the status indicators for status-type tags.
///
/// Status tags are specifically designed to visually indicate the status
/// or condition of an item, task, or process within the system.
enum SDGATagStatus {
  /// Default status indicating a neutral or unchanged state.
  ///
  /// Used when an item doesn't require specific status emphasis.
  neutral,

  /// Status indicating an error or problem state.
  ///
  /// Used to highlight issues that need attention or resolution.
  error,

  /// Status indicating a successful or completed state.
  ///
  /// Used to show that an item or process has completed successfully.
  success,

  /// Status indicating a warning or potential issue.
  ///
  /// Used for items that require attention but aren't in an error state.
  warning,

  /// Status providing additional information.
  ///
  /// Used for general informational status updates without implied urgency.
  info,
}

/// Defines the visual style variations available for tags.
///
/// These styles provide different levels of visual emphasis and can be used
/// to establish hierarchy or importance within the interface.
enum SDGATagStyle {
  /// High-contrast style with inverted colors.
  ///
  /// Creates strong visual emphasis, often used for important or critical
  /// status information.
  inverted,

  /// Soft, understated appearance using subtle color variations.
  ///
  /// Provides gentle visual cues without overwhelming the interface,
  /// suitable for secondary information.
  subtle,

  /// Minimal, transparent style that blends with surroundings.
  ///
  /// Creates a subdued visual presence while maintaining functionality,
  /// ideal for less prominent status indicators.
  ghost,
}

enum _SDGATagType {
  tag,
  icon,
  status,
  custom,
}
