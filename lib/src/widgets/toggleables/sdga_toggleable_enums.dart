/// Defines the visual style variants for toggleable components.
///
/// This enum provides style options that can be applied to toggleable widgets
/// like checkboxes and radio buttons to match different design requirements.
enum SDGAToggleableStyle {
  /// Uses neutral colors
  neutral,

  /// Uses brand colors
  brand,
}

/// Defines the available size options for checkbox components.
///
/// Each size variant provides a predefined dimension that ensures consistent
/// checkbox sizes across the application. The size value represents the width
/// and height of the checkbox in logical pixels.
enum SDGACheckBoxSize {
  /// Standard checkbox size (24.0 logical pixels).
  medium(24.0),

  /// Compact checkbox size (20.0 logical pixels).
  small(20.0),

  /// Minimal checkbox size (16.0 logical pixels).
  extraSmall(16.0);

  /// The dimension of the checkbox in logical pixels.
  ///
  /// This value determines both the width and height of the checkbox.
  final double size;

  const SDGACheckBoxSize(this.size);
}
