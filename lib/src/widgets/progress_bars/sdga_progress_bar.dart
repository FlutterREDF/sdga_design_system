import 'dart:math' as math;

// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_design_system/src/widgets/indicators/sdga_paused_indeterminate.dart';
import 'package:sdga_icons/sdga_icons.dart';

const double _kGap = SDGANumbers.spacingXS;
const double _kHelperGap = SDGANumbers.spacingMD;
const double _kHelperIconSize = 16.0;
const double _kPercentagePadding = SDGANumbers.spacingMD;
const Duration _kValueAnimationDuration = Duration(milliseconds: 300);
const Curve _kValueAnimationCurve = Curves.easeInOut;

// The indeterminate animation is paused at this point of its cycle when the
// platform asks for reduced motion. At 30% of the cycle the first line is a
// segment in the middle of the track, so the bar reads as "in progress"
// rather than as a value.
const double _kReducedMotionAnimationValue = 0.3;

/// A horizontal bar that shows the progress of a task, such as an upload, a
/// download or the steps of a form.
///
/// The bar itself is a [LinearProgressIndicator] styled with the DGA colors,
/// so it brings Flutter's progress semantics and, when [value] is null, the
/// indeterminate animation. An optional label is shown above the bar and an
/// optional helper text below it.
///
/// * [value] between 0.0 and 1.0 shows how much of the task is done. Null
///   shows an indeterminate (animated) bar, for tasks whose progress can't be
///   measured.
/// * [success] and [error] show the outcome of the task: the whole bar turns
///   green or red, and the helper text gets the matching color and icon.
///
/// The bar takes the full width it is given, so it needs a bounded width
/// (it can't be placed directly in a [Row] without an [Expanded]).
///
/// {@tool snippet}
///
/// An upload in progress:
///
/// ```dart
/// SDGAProgressBar(
///   value: 0.5,
///   labelText: 'Uploading report.pdf',
///   helperText: '2.4 MB of 4.8 MB',
/// )
/// ```
/// {@end-tool}
///
/// {@tool snippet}
///
/// A large bar that shows the percentage, after the upload failed:
///
/// ```dart
/// SDGAProgressBar(
///   value: 0.3,
///   size: SDGAWidgetSize.large,
///   error: true,
///   labelText: 'Uploading report.pdf',
///   helperText: 'The connection was lost',
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [SDGASpinner], a circular indicator for short waits.
///  * [LinearProgressIndicator], the Material widget this bar is built on.
class SDGAProgressBar extends StatelessWidget {
  /// Creates an SDGA progress bar.
  ///
  /// [success] and [error] can't both be true. Only one of [label] and
  /// [labelText], and only one of [helper] and [helperText], can be set.
  const SDGAProgressBar({
    super.key,
    this.value,
    this.label,
    this.labelText,
    this.helper,
    this.helperText,
    this.showPercentage = true,
    this.size = SDGAWidgetSize.small,
    this.style = SDGAWidgetStyle.brand,
    this.success = false,
    this.error = false,
    this.semanticsLabel,
    this.semanticsValue,
  }) : assert(
         style != SDGAWidgetStyle.onColor,
         'SDGAProgressBar supports the brand and neutral styles only.',
       ),
       assert(
         !(success && error),
         'A progress bar can show success or error, not both.',
       ),
       assert(
         label == null || labelText == null,
         'Declaring both label and labelText is not supported.',
       ),
       assert(
         helper == null || helperText == null,
         'Declaring both helper and helperText is not supported.',
       );

  /// How much of the task is done, from 0.0 to 1.0.
  ///
  /// Values outside that range are clamped. If null, the bar is
  /// indeterminate: it shows an animation instead of a value. When the
  /// platform asks for reduced motion
  /// ([MediaQueryData.disableAnimations]), the animation is paused.
  ///
  /// When the value changes, the fill animates to the new value over 300ms,
  /// or jumps there when the platform asks for reduced motion. The
  /// percentage text and the semantics report the new value straight away.
  ///
  /// While [success] or [error] is true, the bar is filled completely, as in
  /// the DGA design. The percentage text and the semantics still report this
  /// value.
  final double? value;

  /// An optional widget above the bar that describes the task, usually a
  /// [Text].
  ///
  /// It gets the DGA label text style. Only one of [label] and [labelText]
  /// can be set.
  final Widget? label;

  /// An optional text above the bar that describes the task.
  ///
  /// It is shown with an [SDGALabel] and, unless [semanticsLabel] is set, is
  /// also the bar's accessibility label. Only one of [label] and [labelText]
  /// can be set.
  final String? labelText;

  /// An optional widget below the bar with more details, usually a [Text].
  ///
  /// It is shown after the helper icon and gets the helper text style and
  /// color. Only one of [helper] and [helperText] can be set.
  final Widget? helper;

  /// An optional text below the bar with more details, such as the size
  /// uploaded so far or the reason of an error.
  ///
  /// It is shown after an icon: a help icon by default, a check mark when
  /// [success] is true and an "X" when [error] is true. Only one of [helper]
  /// and [helperText] can be set.
  final String? helperText;

  /// Whether a large bar shows the percentage inside its fill.
  ///
  /// Only [SDGAWidgetSize.large] bars are tall enough for the text, so this
  /// has no effect on the other sizes. The percentage isn't shown while the
  /// bar is indeterminate, or when the fill is too short for the text.
  ///
  /// Defaults to true.
  final bool showPercentage;

  /// The thickness of the bar: 4, 8 or 16 pixels for small (default), medium
  /// and large.
  ///
  /// The size also sets the label and helper text sizes. A large bar grows
  /// with the system text size so that the percentage text still fits.
  final SDGAWidgetSize size;

  /// The color of the fill.
  ///
  /// * [SDGAWidgetStyle.brand] (default): green, the DGA "Primary" style.
  /// * [SDGAWidgetStyle.neutral]: dark gray.
  ///
  /// [SDGAWidgetStyle.onColor] isn't supported. [success] and [error]
  /// override the fill color.
  final SDGAWidgetStyle style;

  /// Whether the task finished successfully.
  ///
  /// The bar is filled completely in the success color, and the helper text
  /// turns green with a check mark icon.
  final bool success;

  /// Whether the task failed.
  ///
  /// The bar is filled completely in the error color, and the helper text
  /// turns red with an "X" icon.
  final bool error;

  /// {@macro flutter.progress_indicator.ProgressIndicator.semanticsLabel}
  ///
  /// Defaults to [labelText]. When the bar has a semantics label, screen
  /// readers announce it with the value instead of the visible label, so the
  /// label isn't read twice.
  final String? semanticsLabel;

  /// {@macro flutter.progress_indicator.ProgressIndicator.semanticsValue}
  ///
  /// Defaults to [value] as a whole percentage, for example "50". Flutter
  /// reports the bar with a range of 0 to 100, so a custom value must be a
  /// number in that range. A trailing "%" is accepted and dropped (Flutter
  /// 3.41 rejects it).
  final String? semanticsValue;

  bool get _hasFeedback => success || error;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final TextScaler textScaler = MediaQuery.textScalerOf(context);
    final _ProgressBarMetrics metrics = _ProgressBarMetrics.of(size);
    final double? clampedValue = value?.clamp(0.0, 1.0);

    final String? effectiveSemanticsLabel = semanticsLabel ?? labelText;
    // Report the target value, not the animated one, and the real value
    // rather than the full bar while success or error fills it.
    final String? effectiveSemanticsValue =
        _withoutPercentSign(semanticsValue) ??
        (clampedValue != null ? '${(clampedValue * 100).round()}' : null);

    final Widget? labelWidget = _buildLabel(colors, metrics);
    final Widget bar = _buildBar(
      context,
      colors,
      metrics,
      textScaler,
      clampedValue,
      effectiveSemanticsLabel,
      effectiveSemanticsValue,
    );
    final Widget? helperWidget = _buildHelper(colors, metrics, textScaler);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (labelWidget != null) ...[
          // The bar's semantics label (labelText by default) replaces the
          // visible label for screen readers, so it isn't read twice.
          if (effectiveSemanticsLabel != null)
            ExcludeSemantics(child: labelWidget)
          else
            labelWidget,
          const SizedBox(height: _kGap),
        ],
        bar,
        if (helperWidget != null) ...[
          const SizedBox(height: _kGap),
          helperWidget,
        ],
      ],
    );
  }

  Widget? _buildLabel(SDGAColorScheme colors, _ProgressBarMetrics metrics) {
    if (labelText != null) {
      return SDGALabel(labelText!, size: metrics.labelSize, disabled: false);
    }
    if (label != null) {
      return DefaultTextStyle.merge(
        style: metrics.labelStyle.copyWith(color: colors.forms.fieldTextLabel),
        child: label!,
      );
    }
    return null;
  }

  Color _fillColor(SDGAColorScheme colors) {
    if (error) return colors.backgrounds.error;
    if (success) return colors.backgrounds.success;
    switch (style) {
      case SDGAWidgetStyle.brand:
      case SDGAWidgetStyle.onColor:
        return colors.backgrounds.primary;
      case SDGAWidgetStyle.neutral:
        return colors.progressBars.fillNeutral;
    }
  }

  Widget _buildBar(
    BuildContext context,
    SDGAColorScheme colors,
    _ProgressBarMetrics metrics,
    TextScaler textScaler,
    double? clampedValue,
    String? effectiveSemanticsLabel,
    String? effectiveSemanticsValue,
  ) {
    final bool large = size == SDGAWidgetSize.large;
    final TextStyle percentageStyle = SDGATextStyles.textExtraSmallRegular
        .copyWith(color: colors.texts.onColorPrimary, height: 1.0);
    // A large bar grows with the text size so that the percentage still fits
    // with 2px above and below it.
    final double height = large
        ? math.max(
            metrics.barHeight,
            textScaler.scale(percentageStyle.fontSize!) + 4,
          )
        : metrics.barHeight;
    final BorderRadius borderRadius = BorderRadius.circular(metrics.radius);
    // Success and error fill the whole bar, as in the DGA design.
    final double? visualValue = _hasFeedback ? 1.0 : clampedValue;
    final bool disableAnimations = MediaQuery.disableAnimationsOf(context);

    // LinearProgressIndicator rounds its fill with the full radius even when
    // the fill is narrower than two radii, which squashes the corners as the
    // value nears 0. So the indicator is drawn one corner diameter wider,
    // reaching past the start edge, with its value shifted to match, and
    // clipped to the track's rounded shape. The fill is then always at least
    // two radii wide, and near 0 its rounded end slides in from the start.
    Widget indicator(double? value, AnimationController? controller) {
      final double extra = 2 * metrics.radius;
      return _FixedHeightBar(
        height: height,
        child: ClipRRect(
          borderRadius: borderRadius,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double width = constraints.maxWidth;
              final bool widen = width.isFinite && width > 0;
              final Widget bar = LinearProgressIndicator(
                value: value == null || !widen
                    ? value
                    : (value * width + extra) / (width + extra),
                controller: controller,
                minHeight: height,
                backgroundColor: colors.backgrounds.neutral100,
                color: _fillColor(colors),
                borderRadius: borderRadius,
                // Keep the Material 3 (2024) track gap and stop indicator out
                // of the DGA look, even if the app's ProgressIndicatorTheme
                // opts in.
                trackGap: 0,
                stopIndicatorRadius: 0,
                semanticsLabel: effectiveSemanticsLabel,
                // Always the real value, not the shifted one.
                semanticsValue: effectiveSemanticsValue,
              );
              if (!widen) return bar;
              return SizedBox(
                width: width,
                height: height,
                child: OverflowBox(
                  alignment: AlignmentDirectional.centerEnd,
                  minWidth: width + extra,
                  maxWidth: width + extra,
                  child: bar,
                ),
              );
            },
          ),
        ),
      );
    }

    // The percentage text follows the animated fill but always shows the
    // target value.
    Widget withPercentage(Widget bar, double fill) {
      if (!large || !showPercentage || clampedValue == null) return bar;
      return Stack(
        children: [
          bar,
          Positioned.fill(
            child: ExcludeSemantics(
              child: _PercentageLabel(
                fill: fill,
                text: '${(clampedValue * 100).round()}%',
                style: percentageStyle,
                textScaler: textScaler,
              ),
            ),
          ),
        ],
      );
    }

    Widget result;
    if (visualValue == null) {
      result = disableAnimations
          ? SDGAPausedIndeterminate(
              value: _kReducedMotionAnimationValue,
              builder: (controller) => indicator(null, controller),
            )
          : indicator(null, null);
    } else {
      // Value changes animate; the first value, and a switch from or to
      // indeterminate, don't (a new TweenAnimationBuilder starts at its end).
      result = TweenAnimationBuilder<double>(
        tween: Tween<double>(end: visualValue),
        duration: disableAnimations ? Duration.zero : _kValueAnimationDuration,
        curve: _kValueAnimationCurve,
        builder: (context, fill, _) =>
            withPercentage(indicator(fill, null), fill),
      );
    }

    // An indeterminate task that ended in success or error has no value to
    // report, while the indicator would report its full bar (100). Keep only
    // the label; the helper text tells the outcome.
    if (_hasFeedback && clampedValue == null) {
      result = Semantics(
        container: true,
        label: effectiveSemanticsLabel,
        child: ExcludeSemantics(child: result),
      );
    }

    return result;
  }

  Widget? _buildHelper(
    SDGAColorScheme colors,
    _ProgressBarMetrics metrics,
    TextScaler textScaler,
  ) {
    if (helper == null && helperText == null) return null;

    final Color color;
    final Widget icon;
    if (error) {
      color = colors.texts.error;
      icon = const SDGAFeedbackIcon(
        type: SDGAFeedbackIconType.error,
        color: SDGAWidgetColor.error,
        size: SDGAWidgetSize.small,
      );
    } else if (success) {
      color = colors.texts.success;
      icon = const SDGAFeedbackIcon(
        type: SDGAFeedbackIconType.success,
        color: SDGAWidgetColor.success,
        size: SDGAWidgetSize.small,
      );
    } else {
      color = colors.texts.primaryParagraph;
      icon = Icon(
        SDGAIconsStroke.helpCircle,
        size: _kHelperIconSize,
        color: color,
      );
    }

    final TextStyle style = metrics.helperStyle.copyWith(color: color);
    // Center the icon on the first line of text, which can wrap.
    final double lineHeight = textScaler.scale(style.fontSize!) * style.height!;
    final double iconTop = math.max(0, (lineHeight - _kHelperIconSize) / 2);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: iconTop),
          child: icon,
        ),
        const SizedBox(width: _kHelperGap),
        Expanded(
          child: DefaultTextStyle.merge(
            style: style,
            child: helper ?? Text(helperText!),
          ),
        ),
      ],
    );
  }
}

class _ProgressBarMetrics {
  const _ProgressBarMetrics({
    required this.barHeight,
    required this.radius,
    required this.labelSize,
    required this.labelStyle,
    required this.helperStyle,
  });

  final double barHeight;
  final double radius;
  final SDGALabelSize labelSize;
  final TextStyle labelStyle;
  final TextStyle helperStyle;

  static _ProgressBarMetrics of(SDGAWidgetSize size) {
    switch (size) {
      case SDGAWidgetSize.small:
        return const _ProgressBarMetrics(
          barHeight: 4,
          radius: SDGANumbers.radiusSmall,
          labelSize: SDGALabelSize.medium,
          labelStyle: SDGATextStyles.textSmallRegular,
          helperStyle: SDGATextStyles.textExtraSmallRegular,
        );
      case SDGAWidgetSize.medium:
        return const _ProgressBarMetrics(
          barHeight: 8,
          radius: SDGANumbers.radiusSmall,
          labelSize: SDGALabelSize.medium,
          labelStyle: SDGATextStyles.textSmallRegular,
          helperStyle: SDGATextStyles.textSmallRegular,
        );
      case SDGAWidgetSize.large:
        return const _ProgressBarMetrics(
          barHeight: 16,
          radius: SDGANumbers.radiusMedium,
          labelSize: SDGALabelSize.large,
          labelStyle: SDGATextStyles.textMediumRegular,
          helperStyle: SDGATextStyles.textSmallRegular,
        );
    }
  }
}

/// Reports the bar's size without laying out its child.
///
/// The bar measures its width with a [LayoutBuilder], which can't report
/// intrinsic sizes, so parents such as `IntrinsicHeight` or
/// `SliverFillRemaining(hasScrollBody: false)` would throw. The bar's size
/// doesn't depend on its content anyway: it is [height] tall and as wide as
/// it is allowed to be.
class _FixedHeightBar extends SingleChildRenderObjectWidget {
  const _FixedHeightBar({required this.height, required super.child});

  final double height;

  @override
  _RenderFixedHeightBar createRenderObject(BuildContext context) =>
      _RenderFixedHeightBar(height);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFixedHeightBar renderObject,
  ) {
    renderObject.height = height;
  }
}

class _RenderFixedHeightBar extends RenderProxyBox {
  _RenderFixedHeightBar(this._height);

  double _height;
  set height(double value) {
    if (value == _height) return;
    _height = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMaxIntrinsicWidth(double height) => 0;

  @override
  double computeMinIntrinsicHeight(double width) => _height;

  @override
  double computeMaxIntrinsicHeight(double width) => _height;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      constraints.constrain(
        Size(constraints.hasBoundedWidth ? constraints.maxWidth : 0, _height),
      );

  @override
  void performLayout() {
    size = computeDryLayout(constraints);
    child?.layout(BoxConstraints.tight(size));
  }
}

/// The percentage text at the end of a large bar's fill.
///
/// It is hidden when the fill is too short to hold it.
class _PercentageLabel extends StatelessWidget {
  const _PercentageLabel({
    required this.fill,
    required this.text,
    required this.style,
    required this.textScaler,
  });

  final double fill;
  final String text;
  final TextStyle style;
  final TextScaler textScaler;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double fillWidth = constraints.maxWidth * fill;
        final TextPainter painter = TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: Directionality.of(context),
          textScaler: textScaler,
          maxLines: 1,
        )..layout();
        final double needed = painter.width + 2 * _kPercentagePadding;
        painter.dispose();
        if (needed > fillWidth) return const SizedBox.shrink();

        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox(
            width: fillWidth,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: _kPercentagePadding,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text(text, style: style, maxLines: 1, softWrap: false),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Flutter checks that a progress bar's semantics value is a plain number;
/// before Flutter 3.50 that check also rejects a trailing "%".
String? _withoutPercentSign(String? value) =>
    value?.trim().replaceFirst(RegExp(r'\s*%$'), '');
