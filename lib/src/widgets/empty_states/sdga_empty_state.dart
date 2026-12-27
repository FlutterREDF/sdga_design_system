import 'package:flutter/widgets.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// A centered message for a screen, list or section with nothing to show: a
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
/// status colors are for status only (DGA checklist #6), and the words say
/// what happened. The title is a heading for screen readers. The content is
/// at most 480 wide, centered in the available width.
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
/// [SDGAEmptyState.error] builds that error state with localized texts and
/// a "Try again" button. For an empty section among loaded content (no
/// documents in one card of a details page), use [SDGAEmptyState.compact].
///
/// It is as tall as its content plus [padding]. To center it in a screen,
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
  }) : onRetry = null,
       retryLabel = null,
       _compact = false;

  /// Creates the state for content that couldn't load at all, with a
  /// "Try again" button that calls [onRetry].
  ///
  /// The [icon], [title] and [description] default to an alert icon and
  /// the localized "We couldn't load this content" and "Check your internet
  /// connection and try again." ([SDGALocalizations.emptyStateErrorTitle],
  /// [SDGALocalizations.emptyStateErrorDescription]). Name what didn't load
  /// when you can: "We couldn't load your requests".
  ///
  /// The retry button is a secondary [SDGAButton] labeled [retryLabel]
  /// (by default the localized "Try again",
  /// [SDGALocalizations.emptyStateRetryLabel]), followed by any [actions]
  /// ("Contact us"). Without [onRetry] there is no retry button.
  ///
  /// [liveRegion] defaults to true: the error usually replaces a loading
  /// skeleton, so screen readers announce it.
  ///
  /// ```dart
  /// SDGAEmptyState.error(onRetry: _reload)
  /// ```
  ///
  /// Since 2.0.0.
  const SDGAEmptyState.error({
    super.key,
    this.onRetry,
    this.icon = const Icon(SDGAIconsStroke.alertCircle),
    this.title = const _LocalizedText(_LocalizedTextKind.errorTitle),
    this.description = const _LocalizedText(
      _LocalizedTextKind.errorDescription,
    ),
    this.retryLabel,
    this.actions = const <Widget>[],
    this.liveRegion = true,
    this.padding = const EdgeInsets.symmetric(vertical: SDGANumbers.spacing4XL),
  }) : _compact = false;

  /// Creates a small, one-sentence empty state for a section among loaded
  /// content: no documents in one card of a details page, no recent
  /// activity under a section heading.
  ///
  /// It is a row at the start edge: [icon] in a small neutral circle, and
  /// [title] (the sentence, "No documents attached yet.") with the
  /// [actions] (usually one [SDGALink]) below it. The title is regular body
  /// text, not a heading: the section's own heading names it. A
  /// [description] is not shown; keep to one sentence.
  ///
  /// ```dart
  /// SDGAEmptyState.compact(
  ///   icon: const Icon(SDGAIconsStroke.file01),
  ///   title: const Text('No documents attached yet.'),
  ///   actions: [
  ///     SDGALink(onPressed: _attach, child: const Text('Attach a document')),
  ///   ],
  /// )
  /// ```
  ///
  /// For a whole screen or list with nothing to show, use the default
  /// constructor.
  ///
  /// Since 2.0.0.
  const SDGAEmptyState.compact({
    super.key,
    required this.icon,
    required this.title,
    this.actions = const <Widget>[],
    this.liveRegion = false,
    this.padding = const EdgeInsets.symmetric(vertical: SDGANumbers.spacingLG),
  }) : description = null,
       onRetry = null,
       retryLabel = null,
       _compact = true;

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
  /// the only thing to do on the screen). They are centered in a row and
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

  /// The space around the content. Defaults to 32 above and below, or 12
  /// for [SDGAEmptyState.compact].
  final EdgeInsetsGeometry padding;

  /// Called by the "Try again" button of [SDGAEmptyState.error]. Null for
  /// the other constructors, and for an error state without the button.
  final VoidCallback? onRetry;

  /// The label of the retry button of [SDGAEmptyState.error], usually a
  /// [Text]. Defaults to the localized "Try again".
  final Widget? retryLabel;

  final bool _compact;

  /// The widest the icon, text and actions get.
  static const double maxContentWidth = 480;

  List<Widget> _effectiveActions(BuildContext context) {
    if (onRetry == null) return actions;
    return <Widget>[
      SDGAButton(
        style: SDGAButtonStyle.secondary,
        leadingIcon: const Icon(SDGAIconsStroke.refresh),
        onPressed: onRetry,
        child:
            retryLabel ??
            Text(SDGALocalizations.of(context).emptyStateRetryLabel),
      ),
      ...actions,
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (_compact) return _buildCompact(context);
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final List<Widget> actions = _effectiveActions(context);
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

  Widget _buildCompact(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: SDGAFeaturedIcon(
              icon: icon,
              circular: true,
              size: SDGAFeaturedIconSizes.small,
              style: SDGAFeaturedIconStyle.light,
              color: SDGAWidgetColor.neutral,
            ),
          ),
          const SizedBox(width: SDGANumbers.spacingLG),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Centered on the icon while it is one line.
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: _compactIconSize,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Semantics(
                      liveRegion: liveRegion,
                      container: liveRegion,
                      child: DefaultTextStyle.merge(
                        style: SDGATextStyles.textMediumRegular.copyWith(
                          color: colors.texts.secondaryParagraph,
                        ),
                        child: title,
                      ),
                    ),
                  ),
                ),
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: SDGANumbers.spacingXS),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: SDGANumbers.spacingMD,
                    runSpacing: SDGANumbers.spacingXS,
                    children: actions,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // The small featured icon's box.
  static const double _compactIconSize = 32;
}

enum _LocalizedTextKind { errorTitle, errorDescription }

/// A default text of [SDGAEmptyState.error], read from [SDGALocalizations]
/// when it is built, so the constructor can stay const.
class _LocalizedText extends StatelessWidget {
  const _LocalizedText(this.kind);

  final _LocalizedTextKind kind;

  @override
  Widget build(BuildContext context) {
    final SDGALocalizations l10n = SDGALocalizations.of(context);
    return Text(switch (kind) {
      _LocalizedTextKind.errorTitle => l10n.emptyStateErrorTitle,
      _LocalizedTextKind.errorDescription => l10n.emptyStateErrorDescription,
    });
  }
}
