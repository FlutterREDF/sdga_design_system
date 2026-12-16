// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// Builds the accessibility label of one page (dot or slide).
///
/// [index] is zero-based and [count] is the number of pages.
typedef SDGACarouselLabelBuilder = String Function(int index, int count);

const Duration _kDotAnimationDuration = Duration(milliseconds: 200);

/// The page indicator ("Carousel Controls" in Figma): a row of dots, one per
/// page, with the current page highlighted.
///
/// [SDGACarousel] shows one below its slides, but the indicator works with
/// any paged widget, for example a [PageView]:
///
/// ```dart
/// SDGACarouselIndicator(
///   count: 4,
///   currentIndex: _page,
///   onDotPressed: (index) => _controller.animateToPage(
///     index,
///     duration: const Duration(milliseconds: 300),
///     curve: Curves.easeInOut,
///   ),
/// )
/// ```
///
/// The dot sizes follow Figma: [SDGAWidgetSize.large] is 16px,
/// [SDGAWidgetSize.medium] 12px and [SDGAWidgetSize.small] 8px, 8px apart.
/// The selected dot changes colour with a short animation, which is skipped
/// when [MediaQueryData.disableAnimations] is set.
///
/// When [onDotPressed] is set, each dot is tappable. Its hit area covers the
/// [padding] and half the gap on each side, so the 8 to 16px dots get a
/// bigger target without changing the layout. Each dot is a button for
/// assistive technology, labelled "Page 2 of 4" by default (see
/// [semanticLabelBuilder]) and marked selected when it's the current page.
/// The dots aren't keyboard focus stops: [SDGACarousel] moves between pages
/// with the arrow keys instead.
class SDGACarouselIndicator extends StatelessWidget {
  /// Creates a page indicator with [count] dots.
  const SDGACarouselIndicator({
    super.key,
    required this.count,
    required this.currentIndex,
    this.onDotPressed,
    this.size = SDGAWidgetSize.medium,
    this.padding = const EdgeInsets.all(SDGANumbers.spacingLG),
    this.semanticLabelBuilder,
  }) : assert(count >= 0);

  /// The number of dots (pages).
  final int count;

  /// The zero-based index of the selected dot.
  ///
  /// Values outside `0..count - 1` select no dot.
  final int currentIndex;

  /// Called with the dot's index when the user taps a dot.
  ///
  /// When null, the dots are only a visual indicator.
  final ValueChanged<int>? onDotPressed;

  /// The dot size: large (16px), medium (12px, the default) or small (8px).
  final SDGAWidgetSize size;

  /// The space around the dots.
  ///
  /// Defaults to 12px on every side, Figma's "Dots" carousel. The "Dots Only"
  /// carousel uses 4px vertically and 12px horizontally.
  final EdgeInsetsGeometry padding;

  /// Builds each dot's accessibility label from its zero-based index and
  /// [count].
  ///
  /// Defaults to [SDGALocalizations.carouselPageLabel]: "Page 2 of 4", or
  /// "الصفحة 2 من 4" when the app's locale is Arabic.
  final SDGACarouselLabelBuilder? semanticLabelBuilder;

  /// The diameter of a dot of [size].
  static double dotSize(SDGAWidgetSize size) => switch (size) {
    SDGAWidgetSize.large => 16,
    SDGAWidgetSize.medium => 12,
    SDGAWidgetSize.small => 8,
  };

  static SDGACarouselLabelBuilder _defaultLabel(BuildContext context) {
    final SDGALocalizations localizations = SDGALocalizations.of(context);
    return (index, count) => localizations.carouselPageLabel(index + 1, count);
  }

  @override
  Widget build(BuildContext context) {
    final colors = SDGAColorScheme.of(context);
    final resolved = padding.resolve(Directionality.of(context));
    const double halfGap = SDGANumbers.spacingMD / 2;
    final double diameter = dotSize(size);
    final Duration duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : _kDotAnimationDuration;
    final labelBuilder = semanticLabelBuilder ?? _defaultLabel(context);

    // The vertical padding and half of the gap go inside each dot's hit
    // area, so the outer padding loses half a gap horizontally.
    return Padding(
      padding: EdgeInsets.only(
        left: (resolved.left - halfGap).clamp(0, double.infinity),
        right: (resolved.right - halfGap).clamp(0, double.infinity),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        children: [
          for (int i = 0; i < count; i++)
            _Dot(
              selected: i == currentIndex,
              diameter: diameter,
              duration: duration,
              padding: EdgeInsets.fromLTRB(
                halfGap,
                resolved.top,
                halfGap,
                resolved.bottom,
              ),
              color: i == currentIndex
                  ? colors.steppers.buttonCompleted
                  : colors.backgrounds.neutral200,
              label: labelBuilder(i, count),
              onPressed: onDotPressed == null ? null : () => onDotPressed!(i),
            ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({
    required this.selected,
    required this.diameter,
    required this.duration,
    required this.padding,
    required this.color,
    required this.label,
    required this.onPressed,
  });

  final bool selected;
  final double diameter;
  final Duration duration;
  final EdgeInsets padding;
  final Color color;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    Widget dot = Padding(
      padding: padding,
      child: AnimatedContainer(
        duration: duration,
        curve: Curves.easeInOut,
        width: diameter,
        height: diameter,
        decoration: ShapeDecoration(color: color, shape: const CircleBorder()),
      ),
    );
    if (onPressed != null) {
      dot = SDGAAction(onTap: onPressed, canRequestFocus: false, child: dot);
    }
    return MergeSemantics(
      child: Semantics(
        container: true,
        button: onPressed != null,
        selected: selected,
        label: label,
        child: dot,
      ),
    );
  }
}
