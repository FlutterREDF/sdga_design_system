import 'package:flutter/widgets.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// The DGA window-width breakpoints, in logical pixels: where a layout
/// changes from phone to tablet to desktop.
///
/// | Range | Name | Screen padding |
/// |---|---|---|
/// | below [medium] (0–599) | small: phone | 16 |
/// | [medium] to [large] (600–959) | medium: tablet | 32 |
/// | [large] to [extraLarge] (960–1279) | large: desktop | 32 |
/// | from [extraLarge] (1280) | extra large: desktop, content capped at 1280 | 32 |
///
/// The widgets of this package switch to their phone layout below [medium]
/// (an [SDGABottomActionBar], an [SDGANotificationToast], an [SDGABanner],
/// the filter panel and the side padding of an [SDGAPageBody]).
///
/// ```dart
/// final bool twoColumns =
///     MediaQuery.sizeOf(context).width >= SDGABreakpoints.large;
/// ```
///
/// See [SDGABreakpoint.of] for the range a window is in.
///
/// Since 2.0.0.
abstract final class SDGABreakpoints {
  /// 600: the smallest tablet width. Below it, the phone layout.
  static const double medium = 600;

  /// 960: the smallest desktop width.
  static const double large = 960;

  /// 1280: the wide desktop width, also the widest content gets
  /// (`SDGAPageBody.wideWidth`).
  static const double extraLarge = 1280;
}

/// The DGA window-size ranges, from [SDGABreakpoints].
///
/// ```dart
/// final SDGABreakpoint breakpoint = SDGABreakpoint.of(context);
/// return breakpoint.isAtLeast(SDGABreakpoint.large)
///     ? const TwoColumnForm()
///     : const OneColumnForm();
/// ```
///
/// Since 2.0.0.
enum SDGABreakpoint {
  /// Below 600 wide: phones.
  small(0),

  /// From 600 to 959 wide: tablets.
  medium(SDGABreakpoints.medium),

  /// From 960 to 1279 wide: desktops.
  large(SDGABreakpoints.large),

  /// From 1280 wide: wide desktops.
  extraLarge(SDGABreakpoints.extraLarge);

  const SDGABreakpoint(this.minWidth);

  /// The smallest window width in this range.
  final double minWidth;

  /// The range [width] is in.
  static SDGABreakpoint fromWidth(double width) {
    if (width >= SDGABreakpoints.extraLarge) return extraLarge;
    if (width >= SDGABreakpoints.large) return large;
    if (width >= SDGABreakpoints.medium) return medium;
    return small;
  }

  /// The range the window is in, from [MediaQuery.sizeOf], so the caller
  /// rebuilds only when the window size changes.
  ///
  /// For a decision that depends on the space a widget is given rather than
  /// the window, use a [LayoutBuilder] and [fromWidth].
  static SDGABreakpoint of(BuildContext context) =>
      fromWidth(MediaQuery.sizeOf(context).width);

  /// Whether this range is [other] or a wider one.
  bool isAtLeast(SDGABreakpoint other) => index >= other.index;
}

/// The DGA icon sizes the package's widgets use, in logical pixels.
///
/// SDGA widgets size the icons in them already (button icons are 16, 20 and
/// 24 for small, medium and large): don't set `size` on an [Icon] inside
/// one. Use these for an [Icon] that stands on its own.
///
/// ```dart
/// Icon(SDGAIconsStroke.calendar03, size: SDGAIconSizes.small)
/// ```
///
/// Since 2.0.0.
abstract final class SDGAIconSizes {
  /// 12: the smallest icons, such as the chevron of a small menu button.
  static const double extraExtraSmall = 12;

  /// 16: icons in small buttons, tags, chips and the drawer.
  static const double extraSmall = 16;

  /// 20: icons in medium buttons, the app bar and description lists.
  static const double small = 20;

  /// 24: the default size for most icons, and icons in large buttons.
  static const double medium = 24;

  /// 28: the icon of an extra-large featured icon.
  static const double large = 28;

  /// 32: icons that need emphasis, in spacious areas. Use sparingly.
  static const double extraLarge = 32;
}
