import 'package:flutter/widgets.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// The heading of a group of cards, fields or rows inside a screen: "My
/// requests", "Personal information", "Recent activity".
///
/// A title in `textLargeSemiBold`, an optional line of help below it, and an
/// optional [action] at the end edge of the title's line, usually a "View
/// all" [SDGALink]. The title is a heading for screen readers, so they can
/// jump from section to section.
///
/// ```dart
/// SDGAPageBody(
///   children: [
///     SDGASectionHeading(
///       title: const Text('My requests'),
///       action: SDGALink(
///         onPressed: _openRequests,
///         child: const Text('View all'),
///       ),
///     ),
///     const RequestCard(),
///     const SizedBox(height: SDGANumbers.spacing3XL),
///     SDGASectionHeading(title: const Text('Services')),
///     const ServicesGrid(),
///   ],
/// )
/// ```
///
/// It has 12 (`SDGANumbers.spacingLG`) below it by default ([padding]), so
/// the content follows it directly. Leave 24 (`SDGANumbers.spacing3XL`, the
/// top and bottom padding of an [SDGAPageBody]) between the end of one
/// section and the next heading.
///
/// It is below the screen's [SDGAPageHeading] in the hierarchy: use one
/// [SDGAPageHeading] per screen and a section heading per group.
///
/// It takes the full width it is given, so it needs a bounded width (as in
/// an [SDGAPageBody]).
///
/// Since 2.0.0.
class SDGASectionHeading extends StatelessWidget {
  /// Creates a section heading.
  const SDGASectionHeading({
    super.key,
    required this.title,
    this.icon,
    this.description,
    this.action,
    this.padding = const EdgeInsets.only(bottom: SDGANumbers.spacingLG),
  });

  /// The title, usually a [Text], in `textLargeSemiBold` and
  /// `texts.display`.
  final Widget title;

  /// An icon before the title, usually an [Icon] from `sdga_icons`, drawn
  /// at 24 in the title's color and centered on the title's first line.
  /// It is decorative: screen readers read only the title. The description
  /// lines up with the title, after the icon.
  final Widget? icon;

  static const double _iconGap = SDGANumbers.spacingMD;

  /// A line of help below the title, usually a [Text], in
  /// `textMediumRegular` and `texts.secondaryParagraph`.
  final Widget? description;

  /// A widget at the end edge of the title's line, usually an [SDGALink]
  /// such as "View all", or a transparent small [SDGAButton]. It is centered
  /// on the title's line (or its lines, when the title wraps).
  ///
  /// The action keeps its own width and the title wraps in the rest, so
  /// keep it short. When the heading is narrower than [stackBelowWidth]
  /// at the current text size (a narrow column, large text), the action
  /// moves below the text, at the start edge.
  ///
  /// With an action the heading measures its width with a `LayoutBuilder`,
  /// so it can't sit where its intrinsic height is asked for, such as an
  /// [IntrinsicHeight] or the centered children of an [SDGAPageBody].
  final Widget? action;

  /// The width below which the [action] goes below the text instead of at
  /// the end of the title's line, at the default text size. It grows with
  /// the text scale.
  static const double stackBelowWidth = 320;

  /// The space around the heading. Defaults to 12 below it.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final TextStyle titleStyle = SDGATextStyles.textLargeSemiBold.copyWith(
      color: colors.texts.display,
    );
    Widget titleWidget = DefaultTextStyle.merge(
      style: titleStyle,
      child: title,
    );
    if (icon != null) {
      // The icon's box is as tall as the title's first line, so the icon
      // is centered on it however the title wraps.
      final double lineHeight = MediaQuery.textScalerOf(context)
          .scale(titleStyle.fontSize! * (titleStyle.height ?? 1));
      titleWidget = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: SizedBox(
              height: lineHeight,
              child: Center(
                child: IconTheme.merge(
                  data: IconThemeData(
                    size: SDGAIconSizes.medium,
                    color: colors.texts.display,
                  ),
                  child: icon!,
                ),
              ),
            ),
          ),
          const SizedBox(width: _iconGap),
          Expanded(child: titleWidget),
        ],
      );
    }
    final Widget heading = Semantics(
      container: true,
      header: true,
      child: titleWidget,
    );
    final Widget? description = this.description == null
        ? null
        : DefaultTextStyle.merge(
            style: SDGATextStyles.textMediumRegular.copyWith(
              color: colors.texts.secondaryParagraph,
            ),
            child: this.description!,
          );

    Widget column({required bool actionBelow}) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (action != null && !actionBelow)
          Row(
            children: [
              Expanded(child: heading),
              const SizedBox(width: SDGANumbers.spacingXL),
              action!,
            ],
          )
        else
          heading,
        if (description != null) ...[
          const SizedBox(height: SDGANumbers.spacingXS),
          if (icon != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: SDGAIconSizes.medium + _iconGap,
              ),
              child: description,
            )
          else
            description,
        ],
        if (action != null && actionBelow) ...[
          const SizedBox(height: SDGANumbers.spacingSM),
          Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            heightFactor: 1,
            child: action,
          ),
        ],
      ],
    );

    final Widget content = action == null
        ? column(actionBelow: false)
        : LayoutBuilder(
            builder: (context, constraints) => column(
              actionBelow:
                  constraints.maxWidth <
                  MediaQuery.textScalerOf(context).scale(stackBelowWidth),
            ),
          );
    return Padding(padding: padding, child: content);
  }
}
