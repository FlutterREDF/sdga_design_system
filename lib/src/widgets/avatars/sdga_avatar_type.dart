part of 'sdga_avatar.dart';

/// Defines the type of content to be displayed in an [SDGAAvatar].
///
/// This enum determines how the avatar will render its content, whether as
/// initials, an icon, or an image.
enum SDGAAvatarType {
  /// Displays text initials, typically representing a user's name.
  initials,

  /// Displays an icon, useful for placeholder or default avatars.
  icon,

  /// Displays an image, typically a user's profile picture.
  image,
}
