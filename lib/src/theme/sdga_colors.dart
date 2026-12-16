// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// A base color class that provides alpha variations of colors with basic transparency levels.
///
/// This class extends the Color class to provide alpha channel modifications
/// with predefined transparency levels of 10% and 20%.
class BasicAlphaColor extends Color {
  /// Creates a new BasicAlphaColor with the given primary color value.
  const BasicAlphaColor(super.primary);

  /// Returns the color with 10% opacity (0x1A alpha).
  /// Useful for very subtle overlay effects and backgrounds.
  Color get alpha10 => withAlpha(0x1A);

  /// Returns the color with 20% opacity (0x33 alpha).
  /// Commonly used for light background variations.
  Color get alpha20 => withAlpha(0x33);
}

/// An extended color class that provides a full range of alpha transparency options.
/// Used for colors that need comprehensive alpha control, particularly for overlays
/// and varied transparency effects.
class AlphaColor extends BasicAlphaColor {
  /// Creates a new AlphaColor with the given primary color value.
  const AlphaColor(super.primary);

  /// Returns the color with 0% opacity (fully transparent).
  Color get alpha0 => withAlpha(0x00);

  /// Returns the color with 30% opacity (0x4D alpha).
  Color get alpha30 => withAlpha(0x4D);

  /// Returns the color with 40% opacity (0x66 alpha).
  Color get alpha40 => withAlpha(0x66);

  /// Returns the color with 50% opacity (0x80 alpha).
  Color get alpha50 => withAlpha(0x80);

  /// Returns the color with 60% opacity (0x99 alpha).
  Color get alpha60 => withAlpha(0x99);

  /// Returns the color with 70% opacity (0xB2 alpha).
  Color get alpha70 => withAlpha(0xB2);

  /// Returns the color with 80% opacity (0xCC alpha).
  Color get alpha80 => withAlpha(0xCC);

  /// Returns the color with 90% opacity (0xE5 alpha).
  Color get alpha90 => withAlpha(0xE5);

  /// Returns the color with 100% opacity (fully opaque).
  Color get alpha100 => withAlpha(0xFF);
}

/// A color swatch implementation that provides standardized shade variations
/// for the SDGA design system.
///
/// This class extends ColorSwatch to provide a consistent set of color shades
/// ranging from 25 to 950, following a design system scale.
class SDGAColor extends ColorSwatch<int> {
  /// Creates a new SDGAColor with the given primary color and swatch map.
  /// [primary] is the base color value
  /// [swatch] is a map of shade values (25-950) to their corresponding colors
  const SDGAColor(super.primary, super.swatch);

  /// Lightest shade - used for subtle backgrounds and hover states
  Color get shade25 => this[25]!;

  /// Very light shade - used for secondary backgrounds
  Color get shade50 => this[50]!;

  /// Light shade - used for tertiary backgrounds
  Color get shade100 => this[100]!;

  /// Light-medium shade - used for borders and dividers
  Color get shade200 => this[200]!;

  /// Medium shade - used for secondary elements
  Color get shade300 => this[300]!;

  /// Medium-dark shade - used for primary elements
  Color get shade400 => this[400]!;

  /// Base shade - used for primary interactive elements
  Color get shade500 => this[500]!;

  /// Dark shade - used for hover states on dark backgrounds
  Color get shade600 => this[600]!;

  /// Darker shade - used for active states
  Color get shade700 => this[700]!;

  /// Very dark shade - used for text on light backgrounds
  Color get shade800 => this[800]!;

  /// Extra dark shade - used for high-contrast text
  Color get shade900 => this[900]!;

  /// Darkest shade - used for maximum contrast situations
  Color get shade950 => this[950]!;
}

/// Represents the base colors of the SDGA design system.
///
/// This class implements the complete color palette including primary, secondary,
/// tertiary, neutral, and semantic colors with their respective variations.
class SDGAColors {
  // Base color values
  static const int _black = 0xFF161616;
  static const int _white = 0xFFFFFFFF;

  /// Primary green - symbolizes growth, prosperity, and national solidarity
  static const int _primaryPrimary = 0xFF1B8354;

  /// Secondary gold - represents richness, elegance, and prestige
  static const int _secondaryGoldPrimary = 0xFFDBA102;

  /// Tertiary lavender - provides gentle, calming accent
  static const int _tertiaryLavenderPrimary = 0xFF80519F;

  /// Neutral gray - used for text and interface elements
  static const int _neutralPrimary = 0xFF4D5761;

  /// Error red - used for critical states and errors
  static const int _redPrimary = 0xFFD92D20;

  /// Information blue - used for informational content
  static const int _bluePrimary = 0xFF1570EF;

  /// Success green - indicates positive outcomes
  static const int _greenPrimary = 0xFF079455;

  /// Warning yellow - signals caution states
  static const int _yellowPrimary = 0xFFDC6803;

  /// Pure black color - used for maximum contrast text
  static const Color black = Color(_black);

  /// Pure white color - used for light text and backgrounds
  static const Color white = Color(_white);

  /// Primary green color swatch with all shade variations.
  /// The primary green was chosen to symbolize the values of growth,
  /// prosperity, unity, and national solidarity embodied by the flag
  /// of the Kingdom of Saudi Arabia.
  static const SDGAColor primary = SDGAColor(_primaryPrimary, {
    25: Color(0xFFF7FDF9), // Lightest background
    50: Color(0xFFF3FCF6), // Light background
    100: Color(0xFFDFF6E7), // Subtle elements
    200: Color(0xFFB8EACB), // Borders
    300: Color(0xFF88D8AD), // Secondary elements
    400: Color(0xFF54C08A), // Primary elements
    500: Color(0xFF25935F), // Interactive elements
    600: Color(_primaryPrimary), // Base color
    700: Color(0xFF166A45), // Hover state
    800: Color(0xFF14573A), // Active state
    900: Color(0xFF104631), // High contrast
    950: Color(0xFF092A1E), // Maximum contrast
  });

  /// Secondary gold color swatch - used for premium and important features
  static const SDGAColor secondaryGold = SDGAColor(_secondaryGoldPrimary, {
    25: Color(0xFFFFFEF7),
    50: Color(0xFFFFFEF2),
    100: Color(0xFFFFFCE6),
    200: Color(0xFFFCF3BD),
    300: Color(0xFFFAE996),
    400: Color(0xFFF7D54D),
    500: Color(0xFFF5BD02),
    600: Color(_secondaryGoldPrimary),
    700: Color(0xFFB87B02),
    800: Color(0xFF945C01),
    900: Color(0xFF6E3C00),
    950: Color(0xFF472400),
  });

  /// Tertiary lavender color swatch - provides gentle accent colors
  static const SDGAColor tertiaryLavender =
      SDGAColor(_tertiaryLavenderPrimary, {
        25: Color(0xFFFEFCFF),
        50: Color(0xFFF9F5FA),
        100: Color(0xFFF2E9F5),
        200: Color(0xFFE1CCE8),
        300: Color(0xFFCCADD9),
        400: Color(0xFFA57BBA),
        500: Color(_tertiaryLavenderPrimary),
        600: Color(0xFF6D428F),
        700: Color(0xFF532D75),
        800: Color(0xFF3D1D5E),
        900: Color(0xFF281047),
        950: Color(0xFF16072E),
      });

  /// Neutral color swatch - used for text and interface elements
  /// Provides a clean canvas that allows important elements to stand out
  static const SDGAColor neutral = SDGAColor(_neutralPrimary, {
    25: Color(0xFFFCFCFD),
    50: Color(0xFFF9FAFB),
    100: Color(0xFFF3F4F6),
    200: Color(0xFFE5E7EB),
    300: Color(0xFFD2D6DB),
    400: Color(0xFF9DA4AE),
    500: Color(0xFF6C737F),
    600: Color(_neutralPrimary),
    700: Color(0xFF384250),
    800: Color(0xFF1F2A37),
    900: Color(0xFF111927),
    950: Color(0xFF0D121C),
  });

  /// Error color swatch - used for error states and critical information
  /// Deliberately selected to capture immediate attention
  static const SDGAColor red = SDGAColor(_redPrimary, {
    25: Color(0xFFFFFBFA),
    50: Color(0xFFFEF3F2),
    100: Color(0xFFFEE4E2),
    200: Color(0xFFFECDCA),
    300: Color(0xFFFDA29B),
    400: Color(0xFFF97066),
    500: Color(0xFFF04438),
    600: Color(_redPrimary),
    700: Color(0xFFB42318),
    800: Color(0xFF912018),
    900: Color(0xFF7A271A),
    950: Color(0xFF54150C),
  });

  /// Information color swatch - used for informational content
  /// Selected to convey trust and clarity
  static const SDGAColor blue = SDGAColor(_bluePrimary, {
    25: Color(0xFFF5FAFF),
    50: Color(0xFFEFF8FF),
    100: Color(0xFFD1E9FF),
    200: Color(0xFFB2DDFF),
    300: Color(0xFF84CAFF),
    400: Color(0xFF53B1FD),
    500: Color(0xFF2E90FA),
    600: Color(_bluePrimary),
    700: Color(0xFF175CD3),
    800: Color(0xFF1849A9),
    900: Color(0xFF194084),
    950: Color(0xFF102A56),
  });

  /// Success color swatch - used for positive outcomes
  /// Chosen to symbolize successful operations
  static const SDGAColor green = SDGAColor(_greenPrimary, {
    25: Color(0xFFF6FEF9),
    50: Color(0xFFECFDF3),
    100: Color(0xFFDCFAE6),
    200: Color(0xFFABEFC6),
    300: Color(0xFF75E0A7),
    400: Color(0xFF47CD89),
    500: Color(0xFF17B26A),
    600: Color(_greenPrimary),
    700: Color(0xFF067647),
    800: Color(0xFF085D3A),
    900: Color(0xFF074D31),
    950: Color(0xFF053321),
  });

  /// Warning color swatch - used for cautionary information
  /// Intentionally chosen to attract attention for warnings
  static const SDGAColor yellow = SDGAColor(_yellowPrimary, {
    25: Color(0xFFFFFCF5),
    50: Color(0xFFFFFAEB),
    100: Color(0xFFFEF0C7),
    200: Color(0xFFFEDF89),
    300: Color(0xFFFEC84B),
    400: Color(0xFFFDB022),
    500: Color(0xFFF79009),
    600: Color(_yellowPrimary),
    700: Color(0xFFB54708),
    800: Color(0xFF93370D),
    900: Color(0xFF7A2E0E),
    950: Color(0xFF4E1D09),
  });

  /// Alpha variations for black - used for overlays and shadows
  static const AlphaColor blackAlpha = AlphaColor(_black);

  /// Alpha variations for white - used for light overlays
  static const AlphaColor whiteAlpha = AlphaColor(_white);

  /// Alpha variations for primary color - used for hover and focus states
  static const AlphaColor primaryAlpha = AlphaColor(_primaryPrimary);

  /// Basic alpha variations for error states
  static const BasicAlphaColor redAlpha = BasicAlphaColor(_redPrimary);

  /// Basic alpha variations for informational states
  static const BasicAlphaColor blueAlpha = BasicAlphaColor(_bluePrimary);

  /// Basic alpha variations for success states
  static const BasicAlphaColor greenAlpha = BasicAlphaColor(_greenPrimary);

  /// Basic alpha variations for warning states
  static const BasicAlphaColor yellowAlpha = BasicAlphaColor(_yellowPrimary);
}
