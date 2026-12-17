import 'package:flutter/widgets.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// The heading at the top of a screen's content: a title in the Display
/// style, an optional line of help below it, and an optional icon above.
///
/// It is the page's main heading ("Sign in", "Your request was submitted"),
/// not the app bar title. The title is a heading for screen readers.
///
/// ```dart
/// SDGAPageHeading(
///   title: const Text('Sign in'),
///   description: const Text('Use your national ID and password.'),
/// )
/// ```
///
/// Leave 24 (`SDGANumbers.spacing3XL`) between it and the content below.
///
/// On a result or verification screen, centre it, put the outcome's
/// [SDGAFeaturedIcon] in [leading], and set [liveRegion] so screen readers
/// announce the outcome:
///
/// ```dart
/// SDGAPageHeading(
///   leading: const SDGAFeaturedIcon(
///     icon: Icon(SDGAIconsStroke.checkmarkCircle02),
///     circular: true,
///     size: SDGAFeaturedIconSizes.extraLarge,
///     style: SDGAFeaturedIconStyle.light,
///     color: SDGAWidgetColor.success,
///   ),
///   title: const Text('Your request was submitted'),
///   description: const Text("We'll let you know when it's reviewed."),
///   textAlign: TextAlign.center,
///   liveRegion: true,
/// )
/// ```
///
/// It takes the full width it is given, so it needs a bounded width (as in
/// an [SDGAPageBody]).
class SDGAPageHeading extends StatelessWidget {
  /// Creates a page heading.
  const SDGAPageHeading({
    super.key,
    required this.title,
    this.description,
    this.leading,
    this.textAlign = TextAlign.start,
    this.liveRegion = false,
  });

  /// The title, usually a [Text], in `displayExtraSmallSemiBold` and
  /// `texts.display`.
  final Widget title;

  /// A line of help below the title, usually a [Text], in
  /// `textMediumRegular` and `texts.secondaryParagraph`.
  final Widget? description;

  /// A widget above the title, usually an [SDGAFeaturedIcon] on a result
  /// screen. It lines up with the text ([textAlign]), 24 above the title.
  final Widget? leading;

  /// How the title, the description and the [leading] widget are aligned:
  /// [TextAlign.start] (the default) on most screens, [TextAlign.center] on
  /// a result or verification screen.
  final TextAlign textAlign;

  /// Whether screen readers announce the title and description when the
  /// heading appears.
  ///
  /// Set it on a result screen, or wherever the heading replaces content
  /// without the user moving to it. See [Semantics.liveRegion].
  final bool liveRegion;

  AlignmentGeometry get _leadingAlignment => switch (textAlign) {
    TextAlign.center => Alignment.center,
    TextAlign.end => AlignmentDirectional.centerEnd,
    TextAlign.left => Alignment.centerLeft,
    TextAlign.right => Alignment.centerRight,
    TextAlign.start || TextAlign.justify => AlignmentDirectional.centerStart,
  };

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (leading != null) ...[
          Align(alignment: _leadingAlignment, child: leading),
          const SizedBox(height: SDGANumbers.spacing3XL),
        ],
        Semantics(
          liveRegion: liveRegion,
          container: liveRegion,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // A node of its own, so the description isn't read as part of
              // the heading.
              Semantics(
                container: true,
                header: true,
                child: DefaultTextStyle.merge(
                  textAlign: textAlign,
                  style: SDGATextStyles.displayExtraSmallSemiBold.copyWith(
                    color: colors.texts.display,
                  ),
                  child: title,
                ),
              ),
              if (description != null) ...[
                const SizedBox(height: SDGANumbers.spacingMD),
                DefaultTextStyle.merge(
                  textAlign: textAlign,
                  style: SDGATextStyles.textMediumRegular.copyWith(
                    color: colors.texts.secondaryParagraph,
                  ),
                  child: description!,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
