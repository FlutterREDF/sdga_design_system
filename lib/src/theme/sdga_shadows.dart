// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// A utility class that defines the standard shadow configurations for the SDGA design system.
///
/// This class provides a set of predefined shadow configurations that create consistent
/// elevation effects across the application. Each shadow configuration is designed to
/// represent different levels of elevation from the background surface, helping establish
/// visual hierarchy and depth in the user interface.
///
/// The shadows are implemented using [BoxShadow] configurations with carefully calibrated
/// values for:
/// * Shadow direction (offset): Controls the perceived light source and depth
/// * Shadow spread: Determines the shadow's reach and impact
/// * Shadow blur: Affects the softness and realistic appearance
/// * Shadow color: Uses a consistent base color with varying opacity levels
///
/// Example usage:
/// ```dart
/// Container(
///   decoration: BoxDecoration(
///     boxShadow: SDGAShadows.shadowMedium,
///   ),
///   child: YourWidget(),
/// )
/// ```
class SDGAShadows {
  /// The base shadow color used across all shadow configurations.
  /// This color is combined with different opacity values to create
  /// varying shadow intensities.
  static const int _shadowColor = 0x101828;

  /// Extra small shadow configuration.
  ///
  /// Creates a subtle elevation effect suitable for:
  /// * Hover states
  /// * Selected items
  /// * Minor interactive elements
  static const List<BoxShadow> shadowXS = [
    BoxShadow(
      blurRadius: 2,
      offset: Offset(0, 1),
      color: Color(_shadowColor | 0x0D000000),
    ),
  ];

  /// Small shadow configuration.
  ///
  /// Provides a light elevation effect suitable for:
  /// * Cards
  /// * Buttons
  /// * Interactive elements requiring slight emphasis
  static const List<BoxShadow> shadowSmall = [
    BoxShadow(
      blurRadius: 3,
      offset: Offset(0, 1),
      color: Color(_shadowColor | 0x0D000000),
    ),
    BoxShadow(
      blurRadius: 2,
      offset: Offset(0, 1),
      color: Color(_shadowColor | 0x0D000000),
    ),
  ];

  /// Medium shadow configuration.
  ///
  /// Creates a moderate elevation effect ideal for:
  /// * Floating action buttons
  /// * Dropdown menus
  /// * Modal dialogs
  /// Uses two shadow layers for a more natural appearance
  static const List<BoxShadow> shadowMedium = [
    BoxShadow(
      blurRadius: 8,
      spreadRadius: -2,
      offset: Offset(0, 4),
      color: Color(_shadowColor | 0x1A000000),
    ),
    BoxShadow(
      blurRadius: 4,
      spreadRadius: -2,
      offset: Offset(0, 2),
      color: Color(_shadowColor | 0x0F000000),
    ),
  ];

  /// Large shadow configuration.
  ///
  /// Provides significant elevation suitable for:
  /// * Popovers
  /// * Navigation drawers
  /// * Temporary UI elements
  /// Uses dual shadows for enhanced depth perception
  static const List<BoxShadow> shadowLarge = [
    BoxShadow(
      blurRadius: 16,
      spreadRadius: -4,
      offset: Offset(0, 12),
      color: Color(_shadowColor | 0x14000000),
    ),
    BoxShadow(
      blurRadius: 6,
      spreadRadius: -2,
      offset: Offset(0, 4),
      color: Color(_shadowColor | 0x08000000),
    ),
  ];

  /// Extra large shadow configuration.
  ///
  /// Creates pronounced elevation effects suitable for:
  /// * Modal windows
  /// * Important dialogs
  /// * Featured content containers
  static const List<BoxShadow> shadowXL = [
    BoxShadow(
      blurRadius: 24,
      spreadRadius: -4,
      offset: Offset(0, 20),
      color: Color(_shadowColor | 0x14000000),
    ),
    BoxShadow(
      blurRadius: 8,
      spreadRadius: -4,
      offset: Offset(0, 8),
      color: Color(_shadowColor | 0x08000000),
    ),
  ];

  /// 2XL shadow configuration.
  ///
  /// Provides dramatic elevation effects for:
  /// * Full-screen modals
  /// * Critical notifications
  /// * Spotlight elements
  static const List<BoxShadow> shadow2XL = [
    BoxShadow(
      blurRadius: 48,
      spreadRadius: -12,
      offset: Offset(0, 24),
      color: Color(_shadowColor | 0x2E000000),
    ),
  ];

  /// 3XL shadow configuration.
  ///
  /// Creates maximum elevation effect for:
  /// * Top-level modals
  /// * System alerts
  /// * Highest priority UI elements
  static const List<BoxShadow> shadow3XL = [
    BoxShadow(
      blurRadius: 64,
      spreadRadius: -12,
      offset: Offset(0, 32),
      color: Color(_shadowColor | 0x24000000),
    ),
  ];

  /// Specialized shadow configuration for drawers.
  ///
  /// Optimized for:
  /// * Navigation drawers
  /// * Side panels
  /// * Slide-out menus
  static const List<BoxShadow> shadowDrawer = [
    BoxShadow(
      blurRadius: 24,
      spreadRadius: 0,
      offset: Offset(4, 18),
      color: Color(_shadowColor | 0x1A000000),
    ),
  ];
}
