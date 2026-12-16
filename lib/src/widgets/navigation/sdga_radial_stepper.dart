// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_design_system/src/widgets/indicators/sdga_progress_ring.dart';

// The side of the box the step count fits in, as a fraction of the ring's
// inner diameter.
const double _kCountRatio = 0.8;

// The space between the ring and the text, and between the text lines.
const double _kRingGap = 8.0;
const double _kLineGap = 4.0;

// The DGA text frame keeps this much space after the text.
const double _kTextEndPadding = 16.0;

/// Builds the text for step [step] (1-based) of [stepCount], for example
/// `2 of 4`.
typedef SDGAStepCountFormatter =
    String Function(BuildContext context, int step, int stepCount);

/// The five sizes of [SDGARadialStepper], from the DGA design.
///
/// Each size sets the ring's [diameter] and [strokeWidth], and the text
/// styles of the step count and the step text.
enum SDGARadialStepperSize {
  /// 40px ring with a 2.5px stroke.
  extraSmall(40.0, 2.5),

  /// 48px ring with a 3px stroke.
  small(48.0, 3.0),

  /// 64px ring with a 4px stroke. The default.
  medium(64.0, 4.0),

  /// 80px ring with a 7px stroke.
  large(80.0, 7.0),

  /// 120px ring with a 10px stroke.
  extraLarge(120.0, 10.0);

  const SDGARadialStepperSize(this.diameter, this.strokeWidth);

  /// The outer diameter of the ring, in logical pixels.
  final double diameter;

  /// The width of the ring, in logical pixels.
  final double strokeWidth;
}

/// Shows progress through a known number of steps as a ring, with the step
/// count ("2 of 4") in the middle and, optionally, the current step's title,
/// description and the previous and next steps beside it.
///
/// This is the DGA "Radial Stepper". Without [title], [description],
/// [previousStep] and [nextStep] it is the ring alone, the DGA "Circular
/// Stepper". Use it where a horizontal [SDGAStepper] doesn't fit, such as on
/// a phone.
///
/// The ring is split into [stepCount] equal parts. The finished steps and the
/// current step are filled, the steps still to come are the track. So the
/// ring is full on the last step.
///
/// The ring starts at 12 o'clock and fills counter-clockwise, towards the
/// text beside it, as in the DGA design. In right-to-left layouts it is
/// mirrored: it fills clockwise, and the ring sits on the right.
///
/// Step changes are animated, unless [MediaQueryData.disableAnimations] is
/// set.
///
/// Screen readers hear one node, for example "Step 2 of 4, Payment details,
/// Enter your card, Next: Review".
///
/// {@tool snippet}
///
/// ```dart
/// SDGARadialStepper(
///   currentStepIndex: 1,
///   stepCount: 4,
///   title: const Text('Payment details'),
///   description: const Text('Enter your card details'),
///   nextStep: const Text('Next: Review'),
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [SDGAStepper], which shows every step in a row or column.
///  * [SDGACircularProgressBar], for a percentage.
class SDGARadialStepper extends StatelessWidget {
  /// Creates an SDGA radial stepper.
  ///
  /// [currentStepIndex] is 0-based, like [SDGAStepper.currentStepIndex], and
  /// must be less than [stepCount].
  const SDGARadialStepper({
    super.key,
    required this.currentStepIndex,
    required this.stepCount,
    this.title,
    this.description,
    this.previousStep,
    this.nextStep,
    this.size = SDGARadialStepperSize.medium,
    this.style = SDGAWidgetStyle.brand,
    this.showStepCount = true,
    this.stepCountFormatter,
    this.semanticsLabel,
  }) : assert(stepCount > 0, 'stepCount must be positive.'),
       assert(
         currentStepIndex >= 0 && currentStepIndex < stepCount,
         'currentStepIndex must be from 0 to stepCount - 1.',
       );

  /// The index of the current step, from 0 to [stepCount] - 1.
  ///
  /// The steps before it are finished, the steps after it are still to come.
  final int currentStepIndex;

  /// The number of steps.
  final int stepCount;

  /// The name of the current step, usually a [Text].
  final Widget? title;

  /// A short description of the current step, usually a [Text].
  final Widget? description;

  /// The previous step, usually a [Text] such as "Previous: Address".
  final Widget? previousStep;

  /// The next step, usually a [Text] such as "Next: Review".
  final Widget? nextStep;

  /// The size of the ring and the text. Defaults to
  /// [SDGARadialStepperSize.medium] (64px).
  final SDGARadialStepperSize size;

  /// The color style. Defaults to [SDGAWidgetStyle.brand].
  ///
  /// Use [SDGAWidgetStyle.onColor] on a colored (for example brand)
  /// background.
  final SDGAWidgetStyle style;

  /// Whether to show the step count ("2 of 4") in the ring.
  ///
  /// Defaults to true. Screen readers hear the step either way.
  final bool showStepCount;

  /// Builds the step count in the ring.
  ///
  /// Defaults to [defaultStepCountFormatter]: "2 of 4", or "2 من 4" in
  /// Arabic, with Western digits like the rest of the package.
  final SDGAStepCountFormatter? stepCountFormatter;

  /// What screen readers hear for the step, before the step's text.
  ///
  /// Defaults to [SDGALocalizations.stepSemanticLabel]: "Step 2 of 4", or
  /// "الخطوة 2 من 4" in Arabic.
  final String? semanticsLabel;

  /// The default [stepCountFormatter], [SDGALocalizations.stepCount]: "2 of
  /// 4", or "2 من 4" when the locale's language is Arabic.
  static String defaultStepCountFormatter(
    BuildContext context,
    int step,
    int stepCount,
  ) => SDGALocalizations.of(context).stepCount(step, stepCount);

  static String _defaultSemanticsLabel(
    BuildContext context,
    int step,
    int stepCount,
  ) => SDGALocalizations.of(context).stepSemanticLabel(step, stepCount);

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final _Colors palette = _Colors.of(colors, style);
    final _Metrics metrics = _Metrics.of(size);
    final int step = currentStepIndex + 1;

    Widget result = _ring(context, palette, metrics, step);

    final List<Widget> lines = [
      ?_line(previousStep, metrics.secondaryStyle, palette.tertiary),
      ?_line(title, metrics.titleStyle, palette.title),
      ?_line(description, metrics.secondaryStyle, palette.secondary),
      ?_line(nextStep, metrics.secondaryStyle, palette.tertiary),
    ];
    if (lines.isNotEmpty) {
      result = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          result,
          const SizedBox(width: _kRingGap),
          Flexible(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: _kTextEndPadding),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: _kLineGap,
                children: lines,
              ),
            ),
          ),
        ],
      );
    }

    return MergeSemantics(
      child: Semantics(
        // A live region, so screen readers announce the new step when
        // currentStepIndex changes (DGA: announce step changes).
        liveRegion: true,
        label:
            semanticsLabel ?? _defaultSemanticsLabel(context, step, stepCount),
        child: result,
      ),
    );
  }

  Widget _ring(
    BuildContext context,
    _Colors palette,
    _Metrics metrics,
    int step,
  ) {
    Widget? count;
    if (showStepCount) {
      final double box = (size.diameter - 2 * size.strokeWidth) * _kCountRatio;
      final String text = (stepCountFormatter ?? defaultStepCountFormatter)(
        context,
        step,
        stepCount,
      );
      count = SizedBox.square(
        dimension: box,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            maxLines: 1,
            softWrap: false,
            textAlign: TextAlign.center,
            style: metrics.countStyle.copyWith(color: palette.count),
          ),
        ),
      );
    }

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size.diameter,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: SDGAProgressRing(
                value: step / stepCount,
                diameter: size.diameter,
                strokeWidth: size.strokeWidth,
                trackColor: palette.track,
                color: palette.arc,
                // From 12 o'clock, counter-clockwise (towards the text).
                clockwise: false,
              ),
            ),
            ?count,
          ],
        ),
      ),
    );
  }

  static Widget? _line(Widget? child, TextStyle style, Color color) {
    if (child == null) return null;
    return DefaultTextStyle.merge(
      style: style.copyWith(color: color),
      child: child,
    );
  }
}

class _Colors {
  const _Colors({
    required this.track,
    required this.arc,
    required this.count,
    required this.title,
    required this.secondary,
    required this.tertiary,
  });

  final Color track;
  final Color arc;
  final Color count;
  final Color title;
  final Color secondary;
  final Color tertiary;

  static _Colors of(SDGAColorScheme colors, SDGAWidgetStyle style) {
    switch (style) {
      case SDGAWidgetStyle.brand:
      case SDGAWidgetStyle.neutral:
        return _Colors(
          track: colors.radialSteppers.track,
          arc: style == SDGAWidgetStyle.brand
              ? colors.backgrounds.primary
              : colors.backgrounds.black,
          count: colors.texts.primaryParagraph,
          title: colors.steppers.textPrimary,
          secondary: colors.steppers.textSecondary,
          tertiary: colors.steppers.textTertiary,
        );
      case SDGAWidgetStyle.onColor:
        return _Colors(
          track: colors.radialSteppers.trackOnColor,
          arc: colors.backgrounds.surfaceOnColor,
          count: colors.texts.onColorPrimary,
          title: colors.texts.onColorPrimary,
          secondary: colors.radialSteppers.textOnColorSecondary,
          tertiary: colors.radialSteppers.textOnColorTertiary,
        );
    }
  }
}

class _Metrics {
  const _Metrics({
    required this.countStyle,
    required this.titleStyle,
    required this.secondaryStyle,
  });

  /// The step count in the ring.
  final TextStyle countStyle;

  /// The step title.
  final TextStyle titleStyle;

  /// The description and the previous and next steps.
  final TextStyle secondaryStyle;

  static _Metrics of(SDGARadialStepperSize size) {
    switch (size) {
      case SDGARadialStepperSize.extraSmall:
        return _Metrics(
          // DGA scales the 64px count down to 8.75px for this ring.
          countStyle: SDGATextStyles.textExtraExtraSmallBold.copyWith(
            fontSize: 8.75,
            height: 12.5 / 8.75,
          ),
          titleStyle: SDGATextStyles.textExtraSmallSemiBold,
          secondaryStyle: SDGATextStyles.textExtraExtraSmallRegular,
        );
      case SDGARadialStepperSize.small:
        return _Metrics(
          countStyle: SDGATextStyles.textExtraExtraSmallBold.copyWith(
            fontSize: 10.5,
            height: 15 / 10.5,
          ),
          titleStyle: SDGATextStyles.textSmallSemiBold,
          secondaryStyle: SDGATextStyles.textExtraSmallRegular,
        );
      case SDGARadialStepperSize.medium:
        return const _Metrics(
          countStyle: SDGATextStyles.textSmallBold,
          titleStyle: SDGATextStyles.textSmallSemiBold,
          secondaryStyle: SDGATextStyles.textExtraSmallRegular,
        );
      case SDGARadialStepperSize.large:
        return const _Metrics(
          countStyle: SDGATextStyles.textLargeBold,
          titleStyle: SDGATextStyles.textMediumSemiBold,
          secondaryStyle: SDGATextStyles.textSmallRegular,
        );
      case SDGARadialStepperSize.extraLarge:
        return const _Metrics(
          countStyle: SDGATextStyles.displayExtraSmallBold,
          titleStyle: SDGATextStyles.textExtraLargeSemiBold,
          secondaryStyle: SDGATextStyles.textSmallRegular,
        );
    }
  }
}
