import 'package:flutter/widgets.dart';

/// A default text style that inherits from Flutter's TextStyle while enforcing
/// the SDGA design system's typography guidelines.
///
/// This class ensures consistent use of the IBM Plex Sans Arabic font family
/// across the application while allowing customization of various text properties.
class SDGATextStyle extends TextStyle {
  /// Creates a new SDGATextStyle instance.
  ///
  /// All parameters are optional and follow Flutter's standard TextStyle properties.
  /// The font family is automatically set to 'IBMPlexSansArabic' to maintain
  /// design system consistency.
  const SDGATextStyle({
    bool inherit = true,
    Color? color,
    Color? backgroundColor,
    double? fontSize,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    double? letterSpacing,
    double? wordSpacing,
    TextBaseline? textBaseline,
    double? height,
    TextLeadingDistribution? leadingDistribution,
    Locale? locale,
    Paint? foreground,
    Paint? background,
    List<Shadow>? shadows,
    List<FontFeature>? fontFeatures,
    List<FontVariation>? fontVariations,
    TextDecoration? decoration,
    Color? decorationColor,
    TextDecorationStyle? decorationStyle,
    double? decorationThickness,
    String? debugLabel,
    List<String>? fontFamilyFallback,
    TextOverflow? overflow,
  }) : super(
          fontFamily: 'IBMPlexSansArabic',
          package: 'sdga_design_system',
          inherit: inherit,
          color: color,
          backgroundColor: backgroundColor,
          fontSize: fontSize,
          fontWeight: fontWeight,
          fontStyle: fontStyle,
          letterSpacing: letterSpacing,
          wordSpacing: wordSpacing,
          textBaseline: textBaseline,
          height: height,
          leadingDistribution: leadingDistribution,
          locale: locale,
          foreground: foreground,
          background: background,
          shadows: shadows,
          fontFeatures: fontFeatures,
          fontVariations: fontVariations,
          decoration: decoration,
          decorationColor: decorationColor,
          decorationStyle: decorationStyle,
          decorationThickness: decorationThickness,
          debugLabel: debugLabel,
          fontFamilyFallback: fontFamilyFallback,
          overflow: overflow,
        );
}

/// Defines the complete set of text styles used in the SDGA design system.
///
/// This class provides a comprehensive collection of predefined text styles,
/// organized by size (from extra-extra-large to extra-extra-small) and weight
/// (Regular, Medium, SemiBold, and Bold).
///
/// Font weights follow a consistent system:
/// - Regular: FontWeight.w400
/// - Medium: FontWeight.w500
/// - SemiBold: FontWeight.w600
/// - Bold: FontWeight.w700
///
/// Line heights (leading) are carefully calculated for optimal readability,
/// expressed as a ratio of line height to font size.
class SDGATextStyles {
  /* 
    Display Styles
    These styles are optimized for headings and large text elements.
    They feature larger sizes and specific letter spacing adjustments
    for better visual impact.
  */

  /// Extra Extra Large Display - Medium (72px)
  /// Used for hero headlines and major section headers with maximum impact
  static const TextStyle displayExtraExtraLargeMedium = SDGATextStyle(
    fontWeight: FontWeight.w500,
    fontSize: 72,
    letterSpacing: -0.02,
    height: 90 / 72,
  );

  /// Extra Extra Large Display - Semi Bold (72px)
  /// Used for hero headlines and major section headers with maximum impact
  static const TextStyle displayExtraExtraLargeSemiBold = SDGATextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 72,
    letterSpacing: -0.02,
    height: 90 / 72,
  );

  /// Extra Extra Large Display - Bold (72px)
  /// Used for hero headlines and major section headers with maximum impact
  static const TextStyle displayExtraExtraLargeBold = SDGATextStyle(
    fontWeight: FontWeight.w700,
    fontSize: 72,
    letterSpacing: -0.02,
    height: 90 / 72,
  );

  /// Extra Extra Large Display - Regular (72px)
  /// Used for hero headlines and major section headers with maximum impact
  static const TextStyle displayExtraExtraLargeRegular = SDGATextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 72,
    letterSpacing: -0.02,
    height: 90 / 72,
  );

  /// Extra Large Display - Regular (60px)
  /// Used for prominent headlines and section introductions
  static const TextStyle displayExtraLargeRegular = SDGATextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 60,
    letterSpacing: -0.02,
    height: 72 / 60,
  );

  /// Extra Large Display - Medium (60px)
  /// Used for prominent headlines and section introductions
  static const TextStyle displayExtraLargeMedium = SDGATextStyle(
    fontWeight: FontWeight.w500,
    fontSize: 60,
    letterSpacing: -0.02,
    height: 72 / 60,
  );

  /// Extra Large Display - Semi Bold (60px)
  /// Used for prominent headlines and section introductions
  static const TextStyle displayExtraLargeSemiBold = SDGATextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 60,
    letterSpacing: -0.02,
    height: 72 / 60,
  );

  /// Extra Large Display - Bold (60px)
  /// Used for prominent headlines and section introductions
  static const TextStyle displayExtraLargeBold = SDGATextStyle(
    fontWeight: FontWeight.w700,
    fontSize: 60,
    letterSpacing: -0.02,
    height: 72 / 60,
  );

  /// Large Display - Regular (48px)
  /// For section headers and major content divisions
  static const TextStyle displayLargeRegular = SDGATextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 48,
    letterSpacing: -0.02,
    height: 60 / 48,
  );

  /// Large Display - Medium (48px)
  /// For section headers and major content divisions
  static const TextStyle displayLargeMedium = SDGATextStyle(
    fontWeight: FontWeight.w500,
    fontSize: 48,
    letterSpacing: -0.02,
    height: 60 / 48,
  );

  /// Large Display - Semi Bold (48px)
  /// For section headers and major content divisions
  static const TextStyle displayLargeSemiBold = SDGATextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 48,
    letterSpacing: -0.02,
    height: 60 / 48,
  );

  /// Large Display - Bold (48px)
  /// For section headers and major content divisions
  static const TextStyle displayLargeBold = SDGATextStyle(
    fontWeight: FontWeight.w700,
    fontSize: 48,
    letterSpacing: -0.02,
    height: 60 / 48,
  );

  /// Medium Display - Regular (36px)
  /// Used for subsection headers and dialog titles
  static const TextStyle displayMediumRegular = SDGATextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 36,
    letterSpacing: -0.02,
    height: 44 / 36,
  );

  /// Medium Display - Medium (36px)
  /// Used for subsection headers and dialog titles
  static const TextStyle displayMediumMedium = SDGATextStyle(
    fontWeight: FontWeight.w500,
    fontSize: 36,
    letterSpacing: -0.02,
    height: 44 / 36,
  );

  /// Medium Display - Semi Bold (36px)
  /// Used for subsection headers and dialog titles
  static const TextStyle displayMediumSemiBold = SDGATextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 36,
    letterSpacing: -0.02,
    height: 44 / 36,
  );

  /// Medium Display - Bold (36px)
  /// Used for subsection headers and dialog titles
  static const TextStyle displayMediumBold = SDGATextStyle(
    fontWeight: FontWeight.w700,
    fontSize: 36,
    letterSpacing: -0.02,
    height: 44 / 36,
  );

  /// Small Display - Regular (30px)
  /// For minor section headers and card titles
  static const TextStyle displaySmallRegular = SDGATextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 30,
    height: 38 / 30,
  );

  /// Small Display - Medium (30px)
  /// For minor section headers and card titles
  static const TextStyle displaySmallMedium = SDGATextStyle(
    fontWeight: FontWeight.w500,
    fontSize: 30,
    height: 38 / 30,
  );

  /// Small Display - Semi Bold (30px)
  /// For minor section headers and card titles
  static const TextStyle displaySmallSemiBold = SDGATextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 30,
    height: 38 / 30,
  );

  /// Small Display - Bold (30px)
  /// For minor section headers and card titles
  static const TextStyle displaySmallBold = SDGATextStyle(
    fontWeight: FontWeight.w700,
    fontSize: 30,
    height: 38 / 30,
  );

  /// Small Display - Regular (24px)
  static const TextStyle displayExtraSmallRegular = SDGATextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 24,
    height: 32 / 24,
  );

  /// Small Display - Medium (24px)
  static const TextStyle displayExtraSmallMedium = SDGATextStyle(
    fontWeight: FontWeight.w500,
    fontSize: 24,
    height: 32 / 24,
  );

  /// Small Display - Semi Bold (24px)
  static const TextStyle displayExtraSmallSemiBold = SDGATextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 24,
    height: 32 / 24,
  );

  /// Small Display - Bold (24px)
  static const TextStyle displayExtraSmallBold = SDGATextStyle(
    fontWeight: FontWeight.w700,
    fontSize: 24,
    height: 32 / 24,
  );

  /// Extra Large Text - Regular (20px)
  /// Used for emphasized body text and important notices
  static const TextStyle textExtraLargeRegular = SDGATextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 20,
    height: 30 / 20,
  );

  /// Extra Large Text - Medium (20px)
  /// Used for emphasized body text and important notices
  static const TextStyle textExtraLargeMedium = SDGATextStyle(
    fontWeight: FontWeight.w500,
    fontSize: 20,
    height: 30 / 20,
  );

  /// Extra Large Text - Semi Bold (20px)
  /// Used for emphasized body text and important notices
  static const TextStyle textExtraLargeSemiBold = SDGATextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 20,
    height: 30 / 20,
  );

  /// Extra Large Text - Bold (20px)
  /// Used for emphasized body text and important notices
  static const TextStyle textExtraLargeBold = SDGATextStyle(
    fontWeight: FontWeight.w700,
    fontSize: 20,
    height: 30 / 20,
  );

  /// Large Text - Regular (18px)
  /// Primary body text for important sections and feature descriptions
  static const TextStyle textLargeRegular = SDGATextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 18,
    height: 28 / 18,
  );

  /// Large Text - Medium (18px)
  /// Primary body text for important sections and feature descriptions
  static const TextStyle textLargeMedium = SDGATextStyle(
    fontWeight: FontWeight.w500,
    fontSize: 18,
    height: 28 / 18,
  );

  /// Large Text - Semi Bold (18px)
  /// Primary body text for important sections and feature descriptions
  static const TextStyle textLargeSemiBold = SDGATextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 18,
    height: 28 / 18,
  );

  /// Large Text - Bold (18px)
  /// Primary body text for important sections and feature descriptions
  static const TextStyle textLargeBold = SDGATextStyle(
    fontWeight: FontWeight.w700,
    fontSize: 18,
    height: 28 / 18,
  );

  /// Medium Text - Regular (16px)
  /// Standard body text and default paragraph styling
  static const TextStyle textMediumRegular = SDGATextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 16,
    height: 24 / 16,
  );

  /// Medium Text - Medium (16px)
  /// Standard body text and default paragraph styling
  static const TextStyle textMediumMedium = SDGATextStyle(
    fontWeight: FontWeight.w500,
    fontSize: 16,
    height: 24 / 16,
  );

  /// Medium Text - Semi Bold (16px)
  /// Standard body text and default paragraph styling
  static const TextStyle textMediumSemiBold = SDGATextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 16,
    height: 24 / 16,
  );

  /// Medium Text - Bold (16px)
  /// Standard body text and default paragraph styling
  static const TextStyle textMediumBold = SDGATextStyle(
    fontWeight: FontWeight.w700,
    fontSize: 16,
    height: 24 / 16,
  );

  /// Small Text - Regular (14px)
  /// Secondary text and navigation elements
  static const TextStyle textSmallRegular = SDGATextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 14,
    height: 20 / 14,
  );

  /// Small Text - Medium (14px)
  /// Secondary text and navigation elements
  static const TextStyle textSmallMedium = SDGATextStyle(
    fontWeight: FontWeight.w500,
    fontSize: 14,
    height: 20 / 14,
  );

  /// Small Text - Semi Bold (14px)
  /// Secondary text and navigation elements
  static const TextStyle textSmallSemiBold = SDGATextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 14,
    height: 20 / 14,
  );

  /// Small Text - Bold (14px)
  /// Secondary text and navigation elements
  static const TextStyle textSmallBold = SDGATextStyle(
    fontWeight: FontWeight.w700,
    fontSize: 14,
    height: 20 / 14,
  );

  /// Extra Small Text - Regular (12px)
  /// Used for captions, footnotes, and supporting text
  static const TextStyle textExtraSmallRegular = SDGATextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 12,
    height: 18 / 12,
  );

  /// Extra Small Text - Medium (12px)
  /// Used for captions, footnotes, and supporting text
  static const TextStyle textExtraSmallMedium = SDGATextStyle(
    fontWeight: FontWeight.w500,
    fontSize: 12,
    height: 18 / 12,
  );

  /// Extra Small Text - Semi Bold (12px)
  /// Used for captions, footnotes, and supporting text
  static const TextStyle textExtraSmallSemiBold = SDGATextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 12,
    height: 18 / 12,
  );

  /// Extra Small Text - Bold (12px)
  /// Used for captions, footnotes, and supporting text
  static const TextStyle textExtraSmallBold = SDGATextStyle(
    fontWeight: FontWeight.w700,
    fontSize: 12,
    height: 18 / 12,
  );

  /// Extra Extra Small Text - Regular (10px)
  /// Used for fine print, captions, and supplementary information
  static const TextStyle textExtraExtraSmallRegular = SDGATextStyle(
    fontWeight: FontWeight.w400,
    fontSize: 10,
    height: 14 / 10,
  );

  /// Extra Extra Small Text - Medium (10px)
  /// Used for fine print, captions, and supplementary information
  static const TextStyle textExtraExtraSmallMedium = SDGATextStyle(
    fontWeight: FontWeight.w500,
    fontSize: 10,
    height: 14 / 10,
  );

  /// Extra Extra Small Text - Semi Bold (10px)
  /// Used for fine print, captions, and supplementary information
  static const TextStyle textExtraExtraSmallSemiBold = SDGATextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 10,
    height: 14 / 10,
  );

  /// Extra Extra Small Text - Bold (10px)
  /// Used for fine print, captions, and supplementary information
  static const TextStyle textExtraExtraSmallBold = SDGATextStyle(
    fontWeight: FontWeight.w700,
    fontSize: 10,
    height: 14 / 10,
  );
}


  // static const TextStyle displaySmallMediumItalic = SDGATextStyle(
  //   fontFamily: 'IBM Plex Sans',
  //   fontWeight: FontWeight.w500,
  //   fontStyle: FontStyle.italic,
  //   fontSize: 30,
  //   height: 38 / 30,
  // );

  // static const TextStyle displayExtraSmallMediumItalic = SDGATextStyle(
  //   fontFamily: 'IBM Plex Sans',
  //   fontWeight: FontWeight.w500,
  //   fontStyle: FontStyle.italic,
  //   fontSize: 24,
  //   height: 32 / 24,
  // );

  // static const TextStyle textExtraLargeRegularItalic = SDGATextStyle(
  //   fontFamily: 'IBM Plex Sans',
  //   fontWeight: FontWeight.w400,
  //   fontStyle: FontStyle.italic,
  //   fontSize: 20,
  //   height: 30 / 20,
  // );

  // static const TextStyle textExtraLargeMediumItalic = SDGATextStyle(
  //   fontFamily: 'IBM Plex Sans',
  //   fontWeight: FontWeight.w500,
  //   fontStyle: FontStyle.italic,
  //   fontSize: 20,
  //   height: 30 / 20,
  // );

  // static const TextStyle textExtraLargeSemiBoldItalic = SDGATextStyle(
  //   fontFamily: 'IBM Plex Sans',
  //   fontWeight: FontWeight.w600,
  //   fontStyle: FontStyle.italic,
  //   fontSize: 20,
  //   height: 30 / 20,
  // );

  // static const TextStyle textExtraLargeBoldItalic = SDGATextStyle(
  //   fontFamily: 'IBM Plex Sans',
  //   fontWeight: FontWeight.w700,
  //   fontStyle: FontStyle.italic,
  //   fontSize: 20,
  //   height: 30 / 20,
  // );

  // static const TextStyle textLargeRegularItalic = SDGATextStyle(
  //   fontFamily: 'IBM Plex Sans',
  //   fontWeight: FontWeight.w400,
  //   fontStyle: FontStyle.italic,
  //   fontSize: 18,
  //   height: 28 / 18,
  // );

  // static const TextStyle textLargeMediumItalic = SDGATextStyle(
  //   fontFamily: 'IBM Plex Sans',
  //   fontWeight: FontWeight.w500,
  //   fontStyle: FontStyle.italic,
  //   fontSize: 18,
  //   height: 28 / 18,
  // );

  // static const TextStyle textLargeSemiBoldItalic = SDGATextStyle(
  //   fontFamily: 'IBM Plex Sans',
  //   fontWeight: FontWeight.w600,
  //   fontStyle: FontStyle.italic,
  //   fontSize: 18,
  //   height: 28 / 18,
  // );

  // static const TextStyle textLargeBoldItalic = SDGATextStyle(
  //   fontFamily: 'IBM Plex Sans',
  //   fontWeight: FontWeight.w700,
  //   fontStyle: FontStyle.italic,
  //   fontSize: 18,
  //   height: 28 / 18,
  // );
