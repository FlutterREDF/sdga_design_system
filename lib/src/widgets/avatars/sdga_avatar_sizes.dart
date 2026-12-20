part of 'sdga_avatar.dart';

/// Defines the available size presets for [SDGAAvatar].
///
/// Each size is optimized for specific use cases and includes both the avatar's
/// outer dimensions and the appropriate icon size for that preset.
///
/// ```dart
/// SDGAAvatar.icon(
///   size: SDGAAvatarSizes.medium,  // Creates a 48x48 avatar
///   icon: Icon(SDGAIconsStroke.user),
/// )
/// ```
enum SDGAAvatarSizes {
  /// Size preset of 24x24 pixels.
  ///
  /// Suitable for compact spaces like table cells or dense lists where space
  /// is limited but user representation is still needed.
  tiny(24.0, 16.0),

  /// Size preset of 32x32 pixels.
  ///
  /// Ideal for smaller components where the avatar needs to be visible but
  /// not prominent, such as comment threads or secondary navigation.
  extraSmall(32.0, 24.0),

  /// Size preset of 40x40 pixels.
  ///
  /// The standard size for profile panels and user lists where the avatar
  /// needs to be clearly visible but not dominate the layout.
  small(40.0, 32.0),

  /// Size preset of 48x48 pixels.
  ///
  /// The default size for cards and primary navigation elements where
  /// the avatar serves as a key identifier.
  medium(48.0, 32.0),

  /// Size preset of 64x64 pixels.
  ///
  /// Used for highlighting important users or primary profile displays
  /// where the avatar should command attention.
  large(64.0, 40.0),

  /// Size preset of 80x80 pixels.
  ///
  /// For prominent display in spacious layouts such as profile headers
  /// or user detail pages.
  extraLarge(80.0, 56.0),

  /// Size preset of 120x120 pixels.
  ///
  /// The largest preset, suitable for hero sections or primary profile
  /// displays where the avatar is a focal point of the design.
  huge(120.0, 80.0);

  /// The outer dimensions of the avatar in logical pixels.
  final double size;

  /// The size to use for icons when [SDGAAvatarType.icon] is used.
  final double iconSize;

  const SDGAAvatarSizes(this.size, this.iconSize);
}
