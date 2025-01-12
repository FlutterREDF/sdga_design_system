part of 'sdga_feedback_icon.dart';

/// Defines the types of feedback icons in the SDGA design system.
///
/// Each type represents a different feedback state with its own visual
/// treatment and semantic meaning. These icons are typically used to
/// provide visual feedback about the outcome of an action.
///
/// ```dart
/// SDGAFeedbackIcon(
///   type: SDGAFeedbackIconType.success,
/// )
/// ```
enum SDGAFeedbackIconType {
  /// Success state, indicates a successful action or positive outcome.
  ///
  /// Uses success color scheme with a checkmark icon.
  success,

  /// Error state, indicates a failed action or error condition.
  ///
  /// Uses error color scheme with an X icon.
  error,

  /// Confirmation state, indicates an action requiring verification.
  ///
  /// Uses confirmation color scheme with a checkmark icon.
  confirmation,

  /// Information state, indicates additional information is available.
  ///
  /// Uses info color scheme with an information (i) icon.
  info,

  /// Warning state, indicates potential issues requiring attention.
  ///
  /// Uses warning color scheme with an exclamation mark icon.
  warning,
}
