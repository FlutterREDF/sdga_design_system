import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

part 'sdga_skeleton_presets.dart';
part 'sdga_skeleton_shapes.dart';

const Duration _kBackAndForthPeriod = Duration(seconds: 2);
const Duration _kSweepPeriod = Duration(milliseconds: 1500);

// The DGA skeleton fill is drawn at 20% opacity.
const double _kFillOpacity = 0.2;

// The soft highlight band of the sweep, as gradient stops.
const List<double> _kSweepStops = [0.35, 0.5, 0.65];

// Start -> End -> Start, easing in and out of each end like Figma's smart
// animate between the two "Animation State" variants.
final Animatable<double> _kPingPong = TweenSequence<double>([
  TweenSequenceItem(
    tween: Tween<double>(
      begin: 0,
      end: 1,
    ).chain(CurveTween(curve: Curves.easeInOut)),
    weight: 1,
  ),
  TweenSequenceItem(
    tween: Tween<double>(
      begin: 1,
      end: 0,
    ).chain(CurveTween(curve: Curves.easeInOut)),
    weight: 1,
  ),
]);

/// How an [SDGASkeleton] animates its placeholders.
enum SDGASkeletonAnimation {
  /// The DGA design: each placeholder is filled with a gradient of the neutral
  /// 200, 300 and 400 background colors at 20% opacity, and the two ends of
  /// the gradient swap places and back ("Start" and "End" in Figma).
  backAndForth,

  /// A shimmer: a light band sweeps across the whole skeleton from the start
  /// edge to the end edge, over and over.
  ///
  /// Everything below the [SDGASkeleton] is painted in the skeleton colors,
  /// so any opaque widget (a [Text], an [Icon], an image) becomes a
  /// silhouette, not only the skeleton shapes.
  sweep,
}

/// Animates the skeleton placeholders below it while content is loading.
///
/// Build a rough outline of the content that is loading out of
/// [SDGASkeletonBox], [SDGASkeletonCircle] and [SDGASkeletonLine], and wrap it
/// in an [SDGASkeleton]. One animation drives every placeholder in the
/// subtree, so they all move together.
///
/// [animation] picks the effect:
///
/// * [SDGASkeletonAnimation.backAndForth] (default): the DGA design. Each
///   placeholder is filled with a horizontal gradient of the neutral 200, 300
///   and 400 background colors at 20% opacity, and the light end of the
///   gradient moves from the start edge to the end edge and back.
/// * [SDGASkeletonAnimation.sweep]: a light band sweeps across the whole
///   skeleton from the start edge to the end edge. Any opaque widget below the
///   skeleton is painted as a silhouette.
///
/// Both follow the reading direction: left to right in left-to-right layouts,
/// right to left in right-to-left layouts.
///
/// The animation stops, and the placeholders show the first frame, when
/// [enabled] is false, when the platform asks for reduced motion
/// ([MediaQueryData.disableAnimations]), and while a [TickerMode] above turns
/// tickers off (for example on a route that is not visible).
///
/// Placeholders also work without an [SDGASkeleton] above them. They then
/// show the first frame of the [SDGASkeletonAnimation.backAndForth]
/// animation, in the default colors.
///
/// ## Accessibility
///
/// Everything below an [SDGASkeleton] is hidden from screen readers. Set
/// [semanticLabel] (for example "Loading") to announce the skeleton as a
/// single node instead.
///
/// {@tool snippet}
///
/// A list item that is loading:
///
/// ```dart
/// SDGASkeleton(
///   semanticLabel: 'Loading',
///   child: Row(
///     children: [
///       const SDGASkeletonCircle(size: 48),
///       const SizedBox(width: 12),
///       Expanded(
///         child: Column(
///           crossAxisAlignment: CrossAxisAlignment.start,
///           children: const [
///             SDGASkeletonLine(size: SDGASkeletonLineSize.small),
///             SizedBox(height: 10),
///             SDGASkeletonBox.rectangle(
///               size: SDGAWidgetSize.medium,
///               short: true,
///             ),
///           ],
///         ),
///       ),
///     ],
///   ),
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [SDGASpinner], for a loading indicator that doesn't show the layout of
///    the content.
class SDGASkeleton extends StatefulWidget {
  /// Creates a skeleton that animates the placeholders in [child].
  const SDGASkeleton({
    super.key,
    required this.child,
    this.animation = SDGASkeletonAnimation.backAndForth,
    this.enabled = true,
    this.baseColor,
    this.highlightColor,
    this.period,
    this.semanticLabel,
  });

  /// Creates the skeleton of a form: [fields] label and input placeholders,
  /// one below the other.
  ///
  /// Each field is a line the size of an [SDGALabel] (it grows with the
  /// text size), 8 above a 40 px input box with the inputs' 4 px corners;
  /// the fields are 16 apart, as in the package's form examples. It takes
  /// the full width it is given.
  ///
  /// With [heading], the skeleton starts with an [SDGAPageHeading]: a title
  /// line in its style and a line of description, 24 above the fields, so
  /// a screen with a heading and a form needs one skeleton.
  ///
  /// ```dart
  /// SDGASkeleton.form(fields: 4, heading: true, semanticLabel: 'Loading')
  /// ```
  ///
  /// Since 2.0.0.
  SDGASkeleton.form({
    super.key,
    int fields = 4,
    bool heading = false,
    this.animation = SDGASkeletonAnimation.backAndForth,
    this.enabled = true,
    this.baseColor,
    this.highlightColor,
    this.period,
    this.semanticLabel,
  }) : assert(fields > 0),
       child = _SkeletonForm(fields: fields, heading: heading);

  /// Creates the skeleton of an [SDGACard]: a card with a title line and a
  /// paragraph of [lines] lines below it, the last one shorter.
  ///
  /// The card is a real [SDGACard] with the given [effect], so it has the
  /// card's padding, corners and border or shadow; the lines are sized like
  /// the card's title and description text. With `lines: 0` only the title
  /// line is shown. It takes the full width it is given.
  ///
  /// ```dart
  /// Column(
  ///   spacing: SDGANumbers.spacingLG,
  ///   children: [
  ///     for (var i = 0; i < 3; i++) SDGASkeleton.card(lines: 2),
  ///   ],
  /// )
  /// ```
  ///
  /// Since 2.0.0.
  SDGASkeleton.card({
    super.key,
    int lines = 3,
    SDGACardEffect effect = SDGACardEffect.shadow,
    this.animation = SDGASkeletonAnimation.backAndForth,
    this.enabled = true,
    this.baseColor,
    this.highlightColor,
    this.period,
    this.semanticLabel,
  }) : assert(lines >= 0),
       child = _SkeletonCard(lines: lines, effect: effect);

  /// The loading layout, built from [SDGASkeletonBox], [SDGASkeletonCircle]
  /// and [SDGASkeletonLine].
  ///
  /// With [SDGASkeletonAnimation.sweep], other opaque widgets are painted as
  /// silhouettes. With [SDGASkeletonAnimation.backAndForth], they are shown as
  /// they are. Either way they are hidden from screen readers.
  final Widget child;

  /// How the placeholders animate.
  ///
  /// Defaults to [SDGASkeletonAnimation.backAndForth], the DGA design.
  final SDGASkeletonAnimation animation;

  /// Whether the placeholders animate.
  ///
  /// When false the animation stops and the placeholders show its first
  /// frame. The placeholders stay visible either way: to show the loaded
  /// content, replace the [SDGASkeleton].
  final bool enabled;

  /// The main placeholder color.
  ///
  /// * [SDGASkeletonAnimation.backAndForth]: the light end of the gradient.
  ///   Defaults to [BackgroundColorScheme.neutral200] at 20% opacity.
  /// * [SDGASkeletonAnimation.sweep]: the color outside the band. Defaults to
  ///   [BackgroundColorScheme.neutral100].
  ///
  /// In [SDGASkeletonAnimation.backAndForth], when [baseColor] or
  /// [highlightColor] is set, the middle of the gradient is the color halfway
  /// between the two.
  final Color? baseColor;

  /// The contrasting placeholder color.
  ///
  /// * [SDGASkeletonAnimation.backAndForth]: the other end of the gradient.
  ///   Defaults to [BackgroundColorScheme.neutral400] at 20% opacity.
  /// * [SDGASkeletonAnimation.sweep]: the color in the middle of the band.
  ///   Defaults to [BackgroundColorScheme.neutral25].
  final Color? highlightColor;

  /// How long one cycle takes.
  ///
  /// * [SDGASkeletonAnimation.backAndForth]: from the start edge to the end
  ///   edge and back. Defaults to two seconds.
  /// * [SDGASkeletonAnimation.sweep]: one pass of the band. Defaults to 1.5
  ///   seconds.
  final Duration? period;

  /// The label screen readers announce for the skeleton, for example
  /// "Loading".
  ///
  /// When null the skeleton is hidden from screen readers.
  final String? semanticLabel;

  Duration get _effectivePeriod =>
      period ??
      switch (animation) {
        SDGASkeletonAnimation.backAndForth => _kBackAndForthPeriod,
        SDGASkeletonAnimation.sweep => _kSweepPeriod,
      };

  @override
  State<SDGASkeleton> createState() => _SDGASkeletonState();
}

class _SDGASkeletonState extends State<SDGASkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget._effectivePeriod,
  );
  late final Animation<double> _pingPong = _controller.drive(_kPingPong);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateAnimation();
  }

  @override
  void didUpdateWidget(SDGASkeleton oldWidget) {
    super.didUpdateWidget(oldWidget);
    final Duration period = widget._effectivePeriod;
    if (period != oldWidget._effectivePeriod ||
        widget.animation != oldWidget.animation) {
      _controller.duration = period;
      if (_controller.isAnimating) {
        // Restart so the new duration takes effect.
        _controller.repeat();
      }
    }
    _updateAnimation();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _updateAnimation() {
    final bool reduceMotion =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.enabled && !reduceMotion) {
      if (!_controller.isAnimating) _controller.repeat();
    } else if (_controller.isAnimating || _controller.value != 0) {
      _controller.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool sweep = widget.animation == SDGASkeletonAnimation.sweep;
    // The placeholders repaint on every frame in back-and-forth mode; keep
    // that from repainting the widgets around the skeleton. In sweep mode only
    // the mask changes, and the boundary keeps the child from repainting.
    Widget content = RepaintBoundary(child: widget.child);
    if (sweep) {
      final BackgroundColorScheme backgrounds = SDGAColorScheme.of(context)
          .backgrounds;
      content = _SweepMask(
        animation: _controller,
        baseColor: widget.baseColor ?? backgrounds.neutral100,
        highlightColor: widget.highlightColor ?? backgrounds.neutral25,
        textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
        child: content,
      );
    }

    final Widget skeleton = ExcludeSemantics(
      child: _SkeletonScope(
        // In sweep mode the placeholders paint a static base; the mask moves.
        animation: sweep ? kAlwaysDismissedAnimation : _pingPong,
        sweep: sweep,
        baseColor: widget.baseColor,
        highlightColor: widget.highlightColor,
        child: content,
      ),
    );
    if (widget.semanticLabel == null) return skeleton;
    return Semantics(
      container: true,
      label: widget.semanticLabel,
      child: skeleton,
    );
  }
}

/// Paints [child] with a light band that sweeps from the start edge to the
/// end edge, using [BlendMode.srcIn] so only the child's opaque pixels show.
class _SweepMask extends AnimatedWidget {
  const _SweepMask({
    required Animation<double> animation,
    required this.baseColor,
    required this.highlightColor,
    required this.textDirection,
    required this.child,
  }) : super(listenable: animation);

  final Color baseColor;
  final Color highlightColor;
  final TextDirection textDirection;
  final Widget child;

  /// The gradient for the current animation value. Read by the tests.
  LinearGradient get gradient {
    final double t = (listenable as Animation<double>).value;
    final bool rtl = textDirection == TextDirection.rtl;
    return LinearGradient(
      begin: rtl ? Alignment.centerRight : Alignment.centerLeft,
      end: rtl ? Alignment.centerLeft : Alignment.centerRight,
      colors: [baseColor, highlightColor, baseColor],
      stops: _kSweepStops,
      // At 0 the band is just before the start edge, at 1 just past the end
      // edge.
      transform: _SlideGradient(rtl ? 1 - 2 * t : 2 * t - 1),
    );
  }

  @override
  Widget build(BuildContext context) {
    final LinearGradient gradient = this.gradient;
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: gradient.createShader,
      child: child,
    );
  }
}

/// Moves a gradient horizontally by [fraction] of the painted width.
@immutable
class _SlideGradient extends GradientTransform {
  const _SlideGradient(this.fraction);

  final double fraction;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * fraction, 0, 0);

  @override
  bool operator ==(Object other) =>
      other is _SlideGradient && other.fraction == fraction;

  @override
  int get hashCode => fraction.hashCode;
}

class _SkeletonScope extends InheritedWidget {
  const _SkeletonScope({
    required this.animation,
    required this.sweep,
    required this.baseColor,
    required this.highlightColor,
    required super.child,
  });

  final Animation<double> animation;
  final bool sweep;
  final Color? baseColor;
  final Color? highlightColor;

  static _SkeletonScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SkeletonScope>();

  @override
  bool updateShouldNotify(_SkeletonScope oldWidget) =>
      animation != oldWidget.animation ||
      sweep != oldWidget.sweep ||
      baseColor != oldWidget.baseColor ||
      highlightColor != oldWidget.highlightColor;
}

/// The three gradient stops of a placeholder in the "Start" state, from the
/// start edge to the end edge.
@immutable
class _SkeletonColors {
  const _SkeletonColors(this.start, this.middle, this.end);

  factory _SkeletonColors.of(BuildContext context, _SkeletonScope? scope) {
    final BackgroundColorScheme backgrounds = SDGAColorScheme.of(context)
        .backgrounds;
    final Color? base = scope?.baseColor;
    final Color? highlight = scope?.highlightColor;
    if (scope != null && scope.sweep) {
      // A solid fill: the sweep mask above recolors it.
      final Color fill = base ?? backgrounds.neutral100;
      return _SkeletonColors(fill, fill, fill);
    }
    if (base == null && highlight == null) {
      return _SkeletonColors(
        backgrounds.neutral200.withValues(alpha: _kFillOpacity),
        backgrounds.neutral300.withValues(alpha: _kFillOpacity),
        backgrounds.neutral400.withValues(alpha: _kFillOpacity),
      );
    }
    final Color start =
        base ?? backgrounds.neutral200.withValues(alpha: _kFillOpacity);
    final Color end =
        highlight ?? backgrounds.neutral400.withValues(alpha: _kFillOpacity);
    return _SkeletonColors(start, Color.lerp(start, end, 0.5)!, end);
  }

  final Color start;
  final Color middle;
  final Color end;

  @override
  bool operator ==(Object other) =>
      other is _SkeletonColors &&
      other.start == start &&
      other.middle == middle &&
      other.end == end;

  @override
  int get hashCode => Object.hash(start, middle, end);
}

/// Paints one placeholder: a rounded rectangle or a circle filled with the
/// skeleton gradient for the current animation value.
///
/// At 0 the gradient runs start -> middle -> end ("Start" in Figma); at 1 the
/// two outer stops have swapped ("End").
class _SkeletonPainter extends CustomPainter {
  _SkeletonPainter({
    required this.animation,
    required this.colors,
    required this.borderRadius,
    required this.circle,
    required this.textDirection,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final _SkeletonColors colors;
  final BorderRadius borderRadius;
  final bool circle;
  final TextDirection textDirection;

  /// The gradient for the current animation value. Read by the tests.
  LinearGradient get gradient {
    final double t = animation.value;
    final bool rtl = textDirection == TextDirection.rtl;
    return LinearGradient(
      begin: rtl ? Alignment.centerRight : Alignment.centerLeft,
      end: rtl ? Alignment.centerLeft : Alignment.centerRight,
      colors: [
        Color.lerp(colors.start, colors.end, t)!,
        colors.middle,
        Color.lerp(colors.end, colors.start, t)!,
      ],
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final Rect rect = Offset.zero & size;
    final Paint paint = Paint()..shader = gradient.createShader(rect);
    if (circle) {
      canvas.drawOval(rect, paint);
    } else {
      canvas.drawRRect(borderRadius.toRRect(rect), paint);
    }
  }

  @override
  bool shouldRepaint(_SkeletonPainter oldDelegate) =>
      oldDelegate.animation != animation ||
      oldDelegate.colors != colors ||
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.circle != circle ||
      oldDelegate.textDirection != textDirection;
}
