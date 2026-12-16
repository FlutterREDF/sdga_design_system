// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// Which way a [SDGACarouselArrow] moves the carousel.
///
/// The direction is logical, not visual: [previous] points to the start
/// side (left in English, right in Arabic) and [next] to the end side.
enum SDGACarouselArrowDirection {
  /// Moves to the previous slide. Points left in LTR and right in RTL.
  previous,

  /// Moves to the next slide. Points right in LTR and left in RTL.
  next,
}

/// The visual style of a [SDGACarouselArrow].
enum SDGACarouselArrowStyle {
  /// A filled brand-green circle with a white arrow (the default).
  primary,

  /// A transparent circle with a dark arrow and a neutral hover/press fill.
  subtle,
}

/// A round previous/next button ("Carousel Arrows" in Figma), shown on each
/// side of an [SDGACarousel] with [SDGACarouselStyle.arrows].
///
/// It uses the same colour tokens and focus ring as [SDGAButton]:
/// [SDGACarouselArrowStyle.primary] matches [SDGAButtonStyle.primaryBrand]
/// and [SDGACarouselArrowStyle.subtle] matches [SDGAButtonStyle.subtle].
/// The circle sizes come from Figma: [SDGAWidgetSize.large] is 48px with a
/// 24px icon, [SDGAWidgetSize.medium] 40px and [SDGAWidgetSize.small] 32px,
/// both with a 16px icon.
///
/// The arrow mirrors in right-to-left layouts, so the [next] arrow points
/// left in Arabic. Unless [semanticLabel] is set, the button is labelled
/// from [SDGALocalizations]: "Previous page" / "Next page", or
/// "الصفحة السابقة" / "الصفحة التالية" in Arabic. It's disabled when
/// [onPressed] is null.
///
/// [next]: SDGACarouselArrowDirection.next
class SDGACarouselArrow extends StatelessWidget {
  /// Creates a carousel arrow button.
  const SDGACarouselArrow({
    super.key,
    required this.direction,
    required this.onPressed,
    this.style = SDGACarouselArrowStyle.primary,
    this.size = SDGAWidgetSize.large,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  /// Whether this arrow goes to the previous or the next slide.
  final SDGACarouselArrowDirection direction;

  /// Called when the arrow is tapped or activated with the keyboard.
  ///
  /// When null, the arrow is disabled.
  final VoidCallback? onPressed;

  /// The visual style. Defaults to [SDGACarouselArrowStyle.primary].
  final SDGACarouselArrowStyle style;

  /// The circle size. Defaults to [SDGAWidgetSize.large] (48px).
  final SDGAWidgetSize size;

  /// The accessibility label. Defaults to
  /// [SDGALocalizations.carouselPreviousButtonLabel] or
  /// [SDGALocalizations.carouselNextButtonLabel].
  final String? semanticLabel;

  /// {@macro flutter.widgets.Focus.focusNode}
  final FocusNode? focusNode;

  /// {@macro flutter.widgets.Focus.autofocus}
  final bool autofocus;

  /// The diameter of an arrow of [size].
  static double diameter(SDGAWidgetSize size) => switch (size) {
    SDGAWidgetSize.large => 48,
    SDGAWidgetSize.medium => 40,
    SDGAWidgetSize.small => 32,
  };

  /// The icon size of an arrow of [size].
  static double iconSize(SDGAWidgetSize size) => switch (size) {
    SDGAWidgetSize.large => 24,
    SDGAWidgetSize.medium || SDGAWidgetSize.small => 16,
  };

  String _defaultLabel(BuildContext context) {
    final SDGALocalizations localizations = SDGALocalizations.of(context);
    return direction == SDGACarouselArrowDirection.previous
        ? localizations.carouselPreviousButtonLabel
        : localizations.carouselNextButtonLabel;
  }

  @override
  Widget build(BuildContext context) {
    final colors = SDGAColorScheme.of(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final bool pointsLeft =
        (direction == SDGACarouselArrowDirection.previous) != rtl;
    final String label = semanticLabel ?? _defaultLabel(context);
    final Color transparent = colors.backgrounds.white.withAlpha(0);
    final bool primary = style == SDGACarouselArrowStyle.primary;
    final double side = diameter(size);

    return MergeSemantics(
      child: Semantics(
        container: true,
        button: true,
        enabled: onPressed != null,
        label: label,
        child: SDGAAction(
          onTap: onPressed,
          focusNode: focusNode,
          autofocus: autofocus,
          borderRadius: const BorderRadius.all(
            Radius.circular(SDGANumbers.radiusFull),
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => SDGAUtils.resolveWidgetState(
              states,
              fallback: primary
                  ? colors.buttons.backgroundPrimaryDefault
                  : transparent,
              disabled: primary ? colors.globals.backgroundDisabled : null,
              pressed: primary
                  ? colors.buttons.backgroundPrimaryPressed
                  : colors.buttons.backgroundNeutralPressed,
              hovered: primary
                  ? colors.buttons.backgroundPrimaryHovered
                  : colors.buttons.backgroundNeutralHovered,
            ),
          ),
          textColor: WidgetStateProperty.resolveWith(
            (states) => SDGAUtils.resolveWidgetState(
              states,
              fallback: primary
                  ? colors.texts.onColorPrimary
                  : colors.texts.defaultColor,
              disabled: colors.globals.textDefaultDisabled,
            ),
          ),
          border: WidgetStateProperty.resolveWith(
            (states) => SDGAUtils.resolveWidgetState<BoxBorder?>(
              states,
              fallback: null,
              disabled: null,
              focused: primary
                  ? SDGADoubleBorder(
                      firstBorder: Border.all(
                        color: colors.texts.onColorPrimary,
                        width: 3,
                      ),
                      secondBorder: Border.all(
                        color: colors.borders.black,
                        width: 2,
                      ),
                    )
                  : Border.all(color: colors.borders.black, width: 2),
            ),
          ),
          child: SizedBox.square(
            dimension: side,
            child: Center(
              child: Icon(
                pointsLeft
                    ? SDGAIconsStroke.arrowLeft01
                    : SDGAIconsStroke.arrowRight01,
                size: iconSize(size),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
