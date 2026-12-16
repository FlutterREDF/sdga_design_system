part of 'sdga_skeleton.dart';

/// The width a shape with no width takes in a parent of unbounded width (a
/// [Row] or a horizontal list): the DGA long rectangle's width.
const double _kUnboundedWidth = 320;

/// The height a box with no height takes in a parent of unbounded height (a
/// [Column] or a vertical list): the DGA large rectangle's height.
const double _kUnboundedHeight = 40;

/// The heights of the DGA skeleton line.
enum SDGASkeletonLineSize {
  /// A 22px high line, for titles and body text.
  large(22),

  /// A 14px high line, for captions and small text.
  small(14);

  const SDGASkeletonLineSize(this.height);

  /// The height of the line, in logical pixels.
  final double height;
}

/// A rectangular skeleton placeholder: an image, a button, a card or a block
/// of text that is loading.
///
/// It's usually placed inside an [SDGASkeleton], which animates it. On its
/// own it shows the first frame of the animation.
///
/// The named constructors match the DGA presets:
///
/// * [SDGASkeletonBox.square]: the "Skeleton Square" sizes 24, 48, 64, 80,
///   120, 170 and 240px. The corner radius grows with the size.
/// * [SDGASkeletonBox.rectangle]: the "Skeleton Rectangle" sizes large (40px
///   high), medium (32px) and small (24px), long or short.
///
/// See also:
///
///  * [SDGASkeletonCircle], for avatars and round images.
///  * [SDGASkeletonLine], for lines of text.
class SDGASkeletonBox extends StatelessWidget {
  /// Creates a rectangular placeholder.
  ///
  /// When [width] or [height] is null, the placeholder takes the largest size
  /// its parent allows in that direction (inside a [Row], wrap it in an
  /// [Expanded] to fill the rest of the row). Where the parent leaves that
  /// direction unbounded, it falls back to the DGA long rectangle: 320px wide
  /// and 40px high. The corners have the medium radius (8px) unless
  /// [borderRadius] is set.
  const SDGASkeletonBox({super.key, this.width, this.height, this.borderRadius})
    : _defaultRadius = SDGANumbers.radiusMedium;

  /// Creates a square placeholder [size] pixels wide and high.
  ///
  /// The DGA sizes are 24, 48, 64, 80, 120, 170 and 240px. The corner radius
  /// follows the DGA design: 2px below 64px, 4px below 120px, 8px below 240px
  /// and 16px from 240px. Set [borderRadius] to change it.
  const SDGASkeletonBox.square({
    super.key,
    required double size,
    this.borderRadius,
  }) : width = size,
       height = size,
       _defaultRadius = size >= 240
           ? SDGANumbers.radiusLarge
           : size >= 120
           ? SDGANumbers.radiusMedium
           : size >= 64
           ? SDGANumbers.radiusSmall
           : SDGANumbers.radiusExtraSmall;

  /// Creates a DGA "Skeleton Rectangle", for example for a button or an input
  /// that is loading.
  ///
  /// [size] sets the height: 40, 32 or 24px for large (default), medium and
  /// small.
  ///
  /// A long rectangle (default) is 320px wide with 4px corners. A [short] one
  /// is 90, 75 or 59px wide for large, medium and small, with 8px corners.
  /// Set [width] to use a different width.
  const SDGASkeletonBox.rectangle({
    super.key,
    SDGAWidgetSize size = SDGAWidgetSize.large,
    bool short = false,
    double? width,
    this.borderRadius,
  }) : height = size == SDGAWidgetSize.large
           ? 40
           : size == SDGAWidgetSize.medium
           ? 32
           : 24,
       width =
           width ??
           (!short
               ? 320
               : size == SDGAWidgetSize.large
               ? 90
               : size == SDGAWidgetSize.medium
               ? 75
               : 59),
       _defaultRadius = short
           ? SDGANumbers.radiusMedium
           : SDGANumbers.radiusSmall;

  /// The width of the placeholder. When null it takes the largest width its
  /// parent allows, or 320px when the parent's width is unbounded.
  final double? width;

  /// The height of the placeholder. When null it takes the largest height its
  /// parent allows, or 40px when the parent's height is unbounded.
  final double? height;

  /// The corner radius. When null it depends on the constructor (see each
  /// constructor).
  final BorderRadiusGeometry? borderRadius;

  final double _defaultRadius;

  @override
  Widget build(BuildContext context) {
    return _SkeletonShape(
      width: width ?? double.infinity,
      height: height ?? double.infinity,
      borderRadius:
          borderRadius ?? BorderRadius.all(Radius.circular(_defaultRadius)),
    );
  }
}

/// A round skeleton placeholder, for an avatar, an icon or a chart that is
/// loading.
///
/// It's usually placed inside an [SDGASkeleton], which animates it. On its
/// own it shows the first frame of the animation.
///
/// The DGA "Skeleton Circle" sizes are 24, 48, 64, 80, 120, 170 and 240px.
class SDGASkeletonCircle extends StatelessWidget {
  /// Creates a circle [size] pixels across.
  const SDGASkeletonCircle({super.key, required this.size});

  /// The diameter of the circle.
  final double size;

  @override
  Widget build(BuildContext context) {
    return _SkeletonShape(width: size, height: size, circle: true);
  }
}

/// A skeleton placeholder for a line or a paragraph of text that is loading.
///
/// It's usually placed inside an [SDGASkeleton], which animates it. On its
/// own it shows the first frame of the animation.
///
/// The default constructor uses the DGA "Skeleton Line" sizes (see
/// [SDGASkeletonLineSize]). [SDGASkeletonLine.text] sizes the line to match a
/// [TextStyle] instead, so the placeholder takes the same room as the text
/// that replaces it.
///
/// By default the line takes the full width its parent allows (inside a
/// [Row], wrap it in an [Expanded] to fill the rest of the row), or 320px
/// where the parent's width is unbounded. Set [width] for a fixed width, or
/// [widthFactor] for a fraction of the available width.
///
/// {@tool snippet}
///
/// A three-line paragraph whose last line is shorter:
///
/// ```dart
/// const SDGASkeletonLine(lines: 3, lastLineWidthFactor: 0.6)
/// ```
/// {@end-tool}
class SDGASkeletonLine extends StatelessWidget {
  /// Creates a DGA skeleton line of the given [size].
  ///
  /// When [lines] is more than one, the lines are [spacing] pixels apart
  /// (12px by default).
  const SDGASkeletonLine({
    super.key,
    SDGASkeletonLineSize this.size = SDGASkeletonLineSize.large,
    this.width,
    this.widthFactor,
    this.lines = 1,
    this.lastLineWidthFactor,
    double this.spacing = SDGANumbers.spacingLG,
  }) : style = null,
       text = null,
       assert(lines > 0),
       assert(width == null || widthFactor == null),
       assert(widthFactor == null || (widthFactor > 0 && widthFactor <= 1)),
       assert(
         lastLineWidthFactor == null ||
             (lastLineWidthFactor > 0 && lastLineWidthFactor <= 1),
       );

  /// Creates a line sized like text in [style].
  ///
  /// [style] is merged with the ambient [DefaultTextStyle], and the system
  /// text size ([MediaQueryData.textScaler]) is applied. Each line is as high
  /// as the font size and sits in a slot as high as one line of that text, so
  /// [lines] placeholder lines take the same height as [lines] lines of text.
  ///
  /// When [text] is set, the line is as wide as [text] in [style] (a single
  /// line, up to the available width) unless [width] or [widthFactor] is set.
  const SDGASkeletonLine.text({
    super.key,
    this.style,
    this.text,
    this.width,
    this.widthFactor,
    this.lines = 1,
    this.lastLineWidthFactor,
  }) : size = null,
       spacing = null,
       assert(lines > 0),
       assert(width == null || widthFactor == null),
       assert(widthFactor == null || (widthFactor > 0 && widthFactor <= 1)),
       assert(
         lastLineWidthFactor == null ||
             (lastLineWidthFactor > 0 && lastLineWidthFactor <= 1),
       );

  /// The DGA size of the line. Null for [SDGASkeletonLine.text].
  final SDGASkeletonLineSize? size;

  /// The text style the line is sized from. Null for the default
  /// constructor.
  final TextStyle? style;

  /// Sample text that sets the width of an [SDGASkeletonLine.text].
  final String? text;

  /// A fixed width for the line.
  final double? width;

  /// The fraction of the available width the line takes, between 0 and 1.
  final double? widthFactor;

  /// The number of lines. More than one makes a paragraph.
  final int lines;

  /// The fraction of the paragraph's width the last line takes, between 0 and
  /// 1. When null the last line is as wide as the others.
  final double? lastLineWidthFactor;

  /// The space between lines of the default constructor. Null for
  /// [SDGASkeletonLine.text], where the line height of [style] sets it.
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    final _LineMetrics metrics = _metrics(context);
    final BorderRadius radius = BorderRadius.circular(SDGANumbers.radiusMedium);

    Widget line(double? factor) {
      Widget bar = _SkeletonShape(
        width: double.infinity,
        height: metrics.barHeight,
        borderRadius: radius,
      );
      if (factor != null) {
        bar = FractionallySizedBox(
          widthFactor: factor,
          alignment: AlignmentDirectional.centerStart,
          child: bar,
        );
      }
      return Padding(
        padding: EdgeInsets.symmetric(vertical: metrics.barInset),
        child: bar,
      );
    }

    Widget result = lines == 1
        ? line(lastLineWidthFactor)
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < lines; i++) ...[
                if (i > 0) SizedBox(height: metrics.gap),
                line(i == lines - 1 ? lastLineWidthFactor : null),
              ],
            ],
          );

    final double? fixedWidth = width ?? metrics.textWidth;
    if (fixedWidth != null) {
      result = SizedBox(width: fixedWidth, child: result);
    } else if (widthFactor != null) {
      result = FractionallySizedBox(
        widthFactor: widthFactor,
        alignment: AlignmentDirectional.centerStart,
        child: result,
      );
    }
    // In a parent of unbounded width, the lines fill a 320px slot instead.
    return LimitedBox(maxWidth: _kUnboundedWidth, child: result);
  }

  _LineMetrics _metrics(BuildContext context) {
    final SDGASkeletonLineSize? size = this.size;
    if (size != null) {
      return _LineMetrics(
        barHeight: size.height,
        barInset: 0,
        gap: spacing!,
        textWidth: null,
      );
    }

    final TextStyle effectiveStyle = DefaultTextStyle.of(
      context,
    ).style.merge(style);
    final TextScaler textScaler = MediaQuery.textScalerOf(context);
    final TextPainter painter = TextPainter(
      text: TextSpan(text: text ?? ' ', style: effectiveStyle),
      textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();
    final double lineHeight = painter.height;
    final double? textWidth = text != null && widthFactor == null
        ? painter.width
        : null;
    painter.dispose();

    final double fontSize = textScaler.scale(effectiveStyle.fontSize ?? 14);
    final double barHeight = fontSize < lineHeight ? fontSize : lineHeight;
    return _LineMetrics(
      barHeight: barHeight,
      barInset: (lineHeight - barHeight) / 2,
      gap: 0,
      textWidth: textWidth,
    );
  }
}

class _LineMetrics {
  const _LineMetrics({
    required this.barHeight,
    required this.barInset,
    required this.gap,
    required this.textWidth,
  });

  /// The height of the painted bar.
  final double barHeight;

  /// The empty space above and below each bar.
  final double barInset;

  /// The space between two lines (on top of [barInset]).
  final double gap;

  /// The width of the sample text, if there is one.
  final double? textWidth;
}

/// The placeholder all public shapes are built from.
class _SkeletonShape extends StatelessWidget {
  const _SkeletonShape({
    required this.width,
    required this.height,
    this.borderRadius = BorderRadius.zero,
    this.circle = false,
  });

  final double width;
  final double height;
  final BorderRadiusGeometry borderRadius;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final _SkeletonScope? scope = _SkeletonScope.maybeOf(context);
    final TextDirection textDirection =
        Directionality.maybeOf(context) ?? TextDirection.ltr;
    // An infinite width or height means "as large as the parent allows",
    // which needs a fallback where the parent's constraints are unbounded.
    return LimitedBox(
      maxWidth: width.isFinite ? double.infinity : _kUnboundedWidth,
      maxHeight: height.isFinite ? double.infinity : _kUnboundedHeight,
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: _SkeletonPainter(
            animation: scope?.animation ?? kAlwaysDismissedAnimation,
            colors: _SkeletonColors.of(context, scope),
            borderRadius: borderRadius.resolve(textDirection),
            circle: circle,
            textDirection: textDirection,
          ),
        ),
      ),
    );
  }
}
