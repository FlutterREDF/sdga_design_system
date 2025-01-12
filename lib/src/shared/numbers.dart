// ignore_for_file: public_member_api_docs

import 'constants.dart';

/// A collection of standard numerical values for sizes, spacings and radii used
/// throughout the SDGA design system.
///
/// This class provides a centralized set of constants for maintaining consistent
/// spacing and sizing across the application. All values are mapped to
/// corresponding SDGAConstants values.
/// ```
class SDGANumbers {
  static const double cardRadius = SDGAConstants.spacing4;
  static const double radiusNone = SDGAConstants.radius0;
  static const double radiusExtraSmall = SDGAConstants.radius2;
  static const double radiusSmall = SDGAConstants.radius4;
  static const double radiusMedium = SDGAConstants.radius8;
  static const double radiusLarge = SDGAConstants.radius16;
  static const double radiusExtraLarge = SDGAConstants.radius24;
  static const double radiusFull = SDGAConstants.radius9999;
  static const double spacingNone = SDGAConstants.spacing0;
  static const double spacingXXS = SDGAConstants.spacingHalf;
  static const double spacingXS = SDGAConstants.spacing1;
  static const double spacingSM = SDGAConstants.spacingOneHalf;
  static const double spacingMD = SDGAConstants.spacing2;
  static const double spacingLG = SDGAConstants.spacing3;
  static const double spacingXL = SDGAConstants.spacing4;
  static const double spacing2XL = SDGAConstants.spacing5;
  static const double spacing3XL = SDGAConstants.spacing6;
  static const double spacing4XL = SDGAConstants.spacing8;
  static const double spacing5XL = SDGAConstants.spacing10;
  static const double spacing6XL = SDGAConstants.spacing12;
  static const double spacing7XL = SDGAConstants.spacing16;
  static const double spacing8XL = SDGAConstants.spacing20;
  static const double spacing9XL = SDGAConstants.spacing24;
  static const double spacing10XL = SDGAConstants.spacing32;
  static const double spacing11XL = SDGAConstants.spacing40;
}

/// A collection of specific numerical values for notification-related components
/// in the SDGA design system.
///
/// This class contains standardized spacing and padding values specifically for
/// notifications, toasts, and alerts to ensure consistent appearance across
/// the application.
class SDGANumbersNotifications {
  static const double gap = SDGAConstants.spacing2;
  static const double verticalPadding = SDGAConstants.spacing3;
  static const double horizontalPadding = SDGAConstants.spacing4;
  static const double toastVerticalPadding = SDGAConstants.spacing3;
  static const double alertVerticalPadding = SDGAConstants.spacing2;
  static const double alertHorizontalPadding = SDGAConstants.spacing4;
  static const double toastHorizontalPadding = SDGAConstants.spacing4;
}
