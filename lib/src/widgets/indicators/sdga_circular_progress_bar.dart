import 'dart:math' as math;

// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_design_system/src/widgets/indicators/sdga_progress_ring.dart';

// The side of the centre content box, as a fraction of the ring's inner
// diameter. Close to the DGA text frames (111px wide in the 200px ring).
const double _kContentRatio = 0.8;

/// The five sizes of [SDGACircularProgressBar], from the DGA design.
///
/// Each size sets the ring's [diameter] and [strokeWidth], and the text
/// styles and icon size of the centre content.
enum SDGACircularProgressBarSize {
  /// 64px ring with a 4px stroke. Has no room for a caption.
  extraSmall(64.0, 4.0),

  /// 80px ring with a 7px stroke. Has no room for a caption.
  small(80.0, 7.0),

  /// 120px ring with a 10px stroke.
  medium(120.0, 10.0),

  /// 160px ring with a 14px stroke.
  large(160.0, 14.0),

  /// 200px ring with a 20px stroke. The default.
  extraLarge(200.0, 20.0);

  const SDGACircularProgressBarSize(this.diameter, this.strokeWidth);

  /// The outer diameter of the ring, in logical pixels.
  final double diameter;

  /// The width of the ring, in logical pixels.
  final double strokeWidth;

  /// Whether the DGA design has a caption at this size.
  bool get supportsCaption =>
      this != SDGACircularProgressBarSize.extraSmall &&
      this != SDGACircularProgressBarSize.small;
}

/// The color styles of [SDGACircularProgressBar].
enum SDGACircularProgressBarStyle {
  /// A green (brand) progress arc.
  primary,

  /// A dark gray progress arc.
  neutral,

  /// A full green (success) ring with a check icon in the centre. Use it
  /// when the task has completed.
  ///
  /// The ring is always full, whatever the value.
  success,

  /// A full red ring with an "X" icon in the centre. Use it when the task
  /// has failed.
  ///
  /// The ring is always full, whatever the value.
  error,
}

/// A ring that shows how far a task has progressed, with the percentage (or
/// any other short content) in the middle.
///
/// This is the DGA "Circular Progress Bar". It is a [CircularProgressIndicator]
/// styled for SDGA, so it has the same progress-bar semantics, and it spins
/// like a spinner when [value] is null. For a small indeterminate loading
/// spinner, use [SDGASpinner].
///
/// The arc starts at the left (9 o'clock) and grows clockwise. In
/// right-to-left layouts it is mirrored: it starts at the right and grows
/// counter-clockwise.
///
/// By default the centre shows the rounded percentage (for example `50%`)
/// for the [SDGACircularProgressBarStyle.primary] and
/// [SDGACircularProgressBarStyle.neutral] styles, and a check or "X" icon for
/// [SDGACircularProgressBarStyle.success] and
/// [SDGACircularProgressBarStyle.error]. Use [label] to show something else,
/// and [caption] to add a short line of text under it.
///
/// The success and error styles always draw a full ring, as they mark a
/// finished or failed task. Their [value], if given, is still announced to
/// screen readers.
///
/// The centre content is scaled down to stay inside the ring, for example
/// when the system text size is large.
///
/// {@tool snippet}
///
/// ```dart
/// SDGACircularProgressBar(
///   value: 0.5,
///   size: SDGACircularProgressBarSize.medium,
///   caption: const Text('Active users'),
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [SDGASpinner], for an indeterminate loading indicator.
///  * [SDGAStepper], for progress through a number of steps.
class SDGACircularProgressBar extends StatelessWidget {
  /// Creates an SDGA circular progress bar.
  ///
  /// A [caption] can only be used with sizes that have room for it (see
  /// [SDGACircularProgressBarSize.supportsCaption]).
  const SDGACircularProgressBar({
    super.key,
    this.value,
    this.size = SDGACircularProgressBarSize.extraLarge,
    this.style = SDGACircularProgressBarStyle.primary,
    this.label,
    this.showLabel = true,
    this.caption,
    this.semanticsLabel,
    this.semanticsValue,
  }) : assert(
         caption == null ||
             (size != SDGACircularProgressBarSize.extraSmall &&
                 size != SDGACircularProgressBarSize.small),
         'The extraSmall and small sizes have no room for a caption.',
       );

  /// The progress, from 0.0 (nothing done) to 1.0 (complete).
  ///
  /// Values outside that range are clamped. If null, the ring spins to show
  /// progress without a known amount, and the default label is hidden.
  ///
  /// The [SDGACircularProgressBarStyle.success] and
  /// [SDGACircularProgressBarStyle.error] styles always draw a full ring;
  /// for them the value is only announced to screen readers, and nothing is
  /// announced when it is null (so an error doesn't read as "100%").
  ///
  /// Changes are animated, unless [MediaQueryData.disableAnimations] is set.
  final double? value;

  /// The size of the ring and its centre content. Defaults to
  /// [SDGACircularProgressBarSize.extraLarge] (200px).
  final SDGACircularProgressBarSize size;

  /// The color style. Defaults to [SDGACircularProgressBarStyle.primary].
  final SDGACircularProgressBarStyle style;

  /// The main content in the centre of the ring, usually a [Text].
  ///
  /// It gets the size's bold text style. If null, shows the rounded
  /// percentage, or for the [SDGACircularProgressBarStyle.success] and
  /// [SDGACircularProgressBarStyle.error] styles, a check or "X" icon.
  final Widget? label;

  /// Whether to show the [label] (or the default percentage or icon).
  ///
  /// Defaults to true.
  final bool showLabel;

  /// An optional short text under the [label], usually a [Text] such as
  /// "Active users".
  ///
  /// It is limited to two lines, and is included in the accessibility label.
  /// The extraSmall and small sizes have no room for it.
  final Widget? caption;

  /// {@macro flutter.progress_indicator.ProgressIndicator.semanticsLabel}
  ///
  /// The [caption] text, if any, is added to this label.
  final String? semanticsLabel;

  /// {@macro flutter.progress_indicator.ProgressIndicator.semanticsValue}
  ///
  /// Defaults to the rounded percentage, as for [CircularProgressIndicator].
  /// When [value] is not null, it must be a number from 0 to 100, because
  /// the bar is announced as a progress bar with that range. A trailing "%"
  /// is accepted and dropped (Flutter 3.41 rejects it).
  final String? semanticsValue;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final _Metrics metrics = _Metrics.of(size);
    final double? target = value?.clamp(0.0, 1.0);
    // Success and error always draw a full ring.
    final double? arcValue = _isFinal ? 1.0 : target;

    Widget ring = SDGAProgressRing(
      value: arcValue,
      diameter: size.diameter,
      strokeWidth: size.strokeWidth,
      trackColor: colors.backgrounds.neutral100,
      color: _arcColor(colors),
      // From 9 o'clock.
      startAngle: -math.pi / 2,
      semanticsLabel: semanticsLabel,
      semanticsValue:
          _withoutPercentSign(semanticsValue) ??
          (value == null ? null : '${_percent(value!)}'),
    );

    // A success or error ring without a value would be announced as 100%,
    // which reads as "done" even for an error. Leave the number out; the
    // label and caption still describe it.
    if (_isFinal && value == null && semanticsValue == null) {
      ring = ExcludeSemantics(child: ring);
      if (semanticsLabel != null) {
        ring = Semantics(label: semanticsLabel, child: ring);
      }
    }

    final Widget? centre = _centre(colors, metrics, target);

    return MergeSemantics(
      child: SizedBox.square(
        dimension: size.diameter,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(child: ring),
            ?centre,
          ],
        ),
      ),
    );
  }

  Widget? _centre(SDGAColorScheme colors, _Metrics metrics, double? value) {
    Widget? main;
    if (showLabel) {
      if (label != null) {
        main = DefaultTextStyle.merge(
          maxLines: 1,
          softWrap: false,
          child: label!,
        );
      } else {
        main = _defaultLabel(metrics, value);
      }
      if (main != null) {
        main = FittedBox(fit: BoxFit.scaleDown, child: main);
      }
    }

    final TextStyle? captionStyle = metrics.captionStyle;
    final Widget? caption = this.caption == null || captionStyle == null
        ? null
        : DefaultTextStyle.merge(
            style: captionStyle.copyWith(color: _captionColor(colors)),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            child: this.caption!,
          );

    if (main == null && caption == null) return null;

    // The content fits in a square inside the inner circle and scales down
    // instead of overflowing the ring.
    final double box = (size.diameter - 2 * size.strokeWidth) * _kContentRatio;
    return SizedBox.square(
      dimension: box,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: box,
          child: DefaultTextStyle.merge(
            style: metrics.labelStyle.copyWith(
              color: colors.texts.primaryParagraph,
            ),
            textAlign: TextAlign.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [?main, ?caption],
            ),
          ),
        ),
      ),
    );
  }

  Widget? _defaultLabel(_Metrics metrics, double? value) {
    switch (style) {
      case SDGACircularProgressBarStyle.primary:
      case SDGACircularProgressBarStyle.neutral:
        if (value == null) return null;
        // The value is already announced by the progress semantics.
        return ExcludeSemantics(
          child: Text('${_percent(value)}%', maxLines: 1),
        );
      case SDGACircularProgressBarStyle.success:
        return SDGAFeedbackIcon.customSize(
          type: SDGAFeedbackIconType.success,
          color: SDGAWidgetColor.success,
          size: metrics.iconSize,
        );
      case SDGACircularProgressBarStyle.error:
        return SDGAFeedbackIcon.customSize(
          type: SDGAFeedbackIconType.error,
          color: SDGAWidgetColor.error,
          size: metrics.iconSize,
        );
    }
  }

  bool get _isFinal =>
      style == SDGACircularProgressBarStyle.success ||
      style == SDGACircularProgressBarStyle.error;

  static int _percent(double value) => (value.clamp(0.0, 1.0) * 100).round();

  Color _arcColor(SDGAColorScheme colors) {
    switch (style) {
      case SDGACircularProgressBarStyle.primary:
        return colors.backgrounds.primary;
      case SDGACircularProgressBarStyle.neutral:
        return colors.progressBars.fillNeutral;
      case SDGACircularProgressBarStyle.success:
        return colors.backgrounds.success;
      case SDGACircularProgressBarStyle.error:
        return colors.backgrounds.error;
    }
  }

  Color _captionColor(SDGAColorScheme colors) {
    switch (style) {
      case SDGACircularProgressBarStyle.primary:
      case SDGACircularProgressBarStyle.neutral:
        return colors.texts.primaryParagraph;
      case SDGACircularProgressBarStyle.success:
        return colors.texts.success;
      case SDGACircularProgressBarStyle.error:
        return colors.texts.error;
    }
  }
}

class _Metrics {
  const _Metrics({
    required this.labelStyle,
    this.captionStyle,
    required this.iconSize,
  });

  final TextStyle labelStyle;

  /// Null for the sizes that have no caption.
  final TextStyle? captionStyle;
  final double iconSize;

  static _Metrics of(SDGACircularProgressBarSize size) {
    switch (size) {
      case SDGACircularProgressBarSize.extraSmall:
        return const _Metrics(
          labelStyle: SDGATextStyles.textSmallBold,
          iconSize: 24,
        );
      case SDGACircularProgressBarSize.small:
        return const _Metrics(
          labelStyle: SDGATextStyles.textLargeBold,
          iconSize: 32,
        );
      case SDGACircularProgressBarSize.medium:
        return const _Metrics(
          labelStyle: SDGATextStyles.displayExtraSmallBold,
          captionStyle: SDGATextStyles.textSmallRegular,
          iconSize: 40,
        );
      case SDGACircularProgressBarSize.large:
        return const _Metrics(
          labelStyle: SDGATextStyles.displaySmallBold,
          captionStyle: SDGATextStyles.textMediumRegular,
          iconSize: 48,
        );
      case SDGACircularProgressBarSize.extraLarge:
        return const _Metrics(
          labelStyle: SDGATextStyles.displayMediumBold,
          captionStyle: SDGATextStyles.textExtraLargeRegular,
          iconSize: 64,
        );
    }
  }
}

/// Flutter checks that a progress bar's semantics value is a plain number;
/// before Flutter 3.50 that check also rejects a trailing "%".
String? _withoutPercentSign(String? value) =>
    value?.trim().replaceFirst(RegExp(r'\s*%$'), '');
