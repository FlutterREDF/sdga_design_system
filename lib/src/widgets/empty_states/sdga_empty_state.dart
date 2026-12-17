import 'package:flutter/widgets.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// A centred message for a screen, list or section with nothing to show: a
/// neutral featured icon, a title, a line of help and the action that gets
/// the user going again.
///
/// Use it for:
///
/// * **Empty**: nothing here yet ("No requests yet"), with the action that
///   fills it ("Browse services").
/// * **No results**: a search or filters matched nothing, with the action
///   that widens it ("Clear the search and filters"). Word it differently
///   from the empty state: the user can fix it.
/// * **Error**: the content couldn't load at all, with a retry action ("Try
///   again"). For an error next to content that did load, use an
///   [SDGAInlineAlert] instead.
///
/// ```dart
/// SDGAEmptyState(
///   icon: const Icon(SDGAIconsStroke.folderOpen),
///   title: const Text('No requests yet'),
///   description: const Text('The requests you submit appear here.'),
///   actions: [
///     SDGAButton(
///       style: SDGAButtonStyle.secondary,
///       onPressed: _browse,
///       child: const Text('Browse services'),
///     ),
///   ],
/// )
/// ```
///
/// The icon sits in a neutral, circular, extra-large [SDGAFeaturedIcon]:
/// status colours are for status only (DGA checklist #6), and the words say
/// what happened. The title is a heading for screen readers. The content is
/// at most 480 wide, centred in the available width.
///
/// When the state appears in place of content the user was waiting for (an
/// error that replaces a loading skeleton, "no results" after a search), set
/// [liveRegion] so screen readers announce it:
///
/// ```dart
/// SDGAEmptyState(
///   liveRegion: true,
///   icon: const Icon(SDGAIconsStroke.wifiDisconnected01),
///   title: const Text("We couldn't load your requests"),
///   description: const Text('Check your connection and try again.'),
///   actions: [
///     SDGAButton(
///       style: SDGAButtonStyle.secondary,
///       onPressed: _retry,
///       child: const Text('Try again'),
///     ),
///   ],
/// )
/// ```
///
/// It is as tall as its content plus [padding]. To centre it in a screen,
/// wrap it in a [Center] (or put it in a `SliverFillRemaining` after the
/// other slivers).
class SDGAEmptyState extends StatelessWidget {
  /// Creates an empty, no-results or error state.
  const SDGAEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.description,
    this.actions = const <Widget>[],
    this.liveRegion = false,
    this.padding = const EdgeInsets.symmetric(vertical: SDGANumbers.spacing4XL),
  });

  /// The icon, usually an [Icon], shown in a neutral featured icon. It is
  /// decorative and hidden from screen readers.
  final Widget icon;

  /// The title, usually a [Text]: what is (not) here, e.g. "No requests
  /// yet" or "We couldn't load your requests".
  final Widget title;

  /// A line of help below the title, usually a [Text]: why, or what to do.
  final Widget? description;

  /// The actions below the text, usually one [SDGAButton]
  /// (`SDGAButtonStyle.secondary`, or the default primary style when it is
  /// the only thing to do on the screen). They are centred in a row and
  /// wrap onto more lines when there is no room.
  final List<Widget> actions;

  /// Whether screen readers announce the title and description when the
  /// state appears.
  ///
  /// Set it when the state shows up in place of content without the user
  /// moving to it: an error that replaces a loading skeleton, or "no
  /// results" after a search or a filter change. Leave it off for a state
  /// that is there when the screen opens (an empty list), which is read
  /// like the rest of the screen. See [Semantics.liveRegion].
  final bool liveRegion;

  /// The space around the content. Defaults to 32 above and below.
  final EdgeInsetsGeometry padding;

  /// The widest the icon, text and actions get.
  static const double maxContentWidth = 480;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    return Padding(
      padding: padding,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxContentWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: SDGAFeaturedIcon(
                  icon: icon,
                  circular: true,
                  size: SDGAFeaturedIconSizes.extraLarge,
                  style: SDGAFeaturedIconStyle.light,
                  color: SDGAWidgetColor.neutral,
                ),
              ),
              const SizedBox(height: SDGANumbers.spacingXL),
              Semantics(
                liveRegion: liveRegion,
                container: liveRegion,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // A node of its own, so the description isn't read as
                    // part of the heading.
                    Semantics(
                      container: true,
                      header: true,
                      child: DefaultTextStyle.merge(
                        textAlign: TextAlign.center,
                        style: SDGATextStyles.textLargeSemiBold.copyWith(
                          color: colors.texts.display,
                        ),
                        child: title,
                      ),
                    ),
                    if (description != null) ...[
                      const SizedBox(height: SDGANumbers.spacingSM),
                      DefaultTextStyle.merge(
                        textAlign: TextAlign.center,
                        style: SDGATextStyles.textMediumRegular.copyWith(
                          color: colors.texts.secondaryParagraph,
                        ),
                        child: description!,
                      ),
                    ],
                  ],
                ),
              ),
              if (actions.isNotEmpty) ...[
                const SizedBox(height: SDGANumbers.spacingXL),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: SDGANumbers.spacingMD,
                  runSpacing: SDGANumbers.spacingMD,
                  children: actions,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
