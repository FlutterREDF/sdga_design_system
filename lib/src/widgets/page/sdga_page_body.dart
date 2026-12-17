import 'package:flutter/widgets.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// The scrolling body of a screen: [children] in a column centred at most
/// [maxWidth] wide, with the DGA side padding (16 below 600 wide, 32 from
/// 600) and 24 above and below.
///
/// Pick [maxWidth] for the kind of screen:
///
/// * [compactWidth] (480): a single task (sign in, a verification code, a
///   result).
/// * [formWidth] (720, the default): forms, a service page, the details of
///   a request: text that reads in lines of a comfortable length.
/// * [wideWidth] (1280): lists, grids and dashboards.
///
/// ```dart
/// SDGAScaffold(
///   appBar: SDGAAppBar(title: const Text('Request details')),
///   body: SDGAPageBody(
///     children: [
///       SDGAPageHeading(title: const Text('Building permit')),
///       const SizedBox(height: 24),
///       SDGADescriptionList(children: [...]),
///     ],
///   ),
/// )
/// ```
///
/// ## Actions at the end of a short screen
///
/// Give a short, single-task screen its buttons in [actions] (the primary
/// one last). They follow the content in an [SDGABottomActionBar.inline] in
/// a `SliverFillRemaining`: on a phone they are pushed to the bottom of the
/// screen, in thumb reach and above the keyboard, and scroll with the
/// content when there is no room; from 600 wide they sit right under the
/// content.
///
/// ```dart
/// SDGAScaffold(
///   appBar: SDGAAppBar(title: const Text('Sign in')),
///   body: SDGAPageBody(
///     maxWidth: SDGAPageBody.compactWidth,
///     actions: [
///       SDGAButton(onPressed: _signIn, child: const Text('Sign in')),
///     ],
///     children: [
///       SDGAPageHeading(
///         title: const Text('Sign in'),
///         description: const Text('Use your national ID and password.'),
///       ),
///       const SizedBox(height: 24),
///       const NationalIdField(),
///     ],
///   ),
/// )
/// ```
///
/// A long screen whose main action must stay in reach while the content
/// scrolls (a service page, a multi-step form) leaves [actions] empty and
/// puts a fixed [SDGABottomActionBar] in `SDGAScaffold.bottomNavigationBar`
/// instead, with the same `maxWidth` so their edges line up.
///
/// The content is built at once, like a [SingleChildScrollView]'s. For a
/// long or endless list, build a `ListView.builder` with
/// [horizontalPadding] instead.
///
/// The body clears the status bar and the home indicator when nothing else
/// does (no app bar, no bottom bar), as a [ListView] does.
class SDGAPageBody extends StatelessWidget {
  /// Creates the scrolling body of a screen.
  const SDGAPageBody({
    super.key,
    required this.children,
    this.actions = const <Widget>[],
    this.maxWidth = formWidth,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    this.controller,
    this.physics,
    this.restorationId,
  });

  /// The content, top to bottom. Space it with `SizedBox`es of the
  /// [SDGANumbers] spacings.
  final List<Widget> children;

  /// The actions at the end of a short screen, usually [SDGAButton]s, in
  /// reading order with the primary action last. See
  /// [SDGABottomActionBar.inline].
  ///
  /// Leave it empty for a long screen; it then ends 24 below the content.
  final List<Widget> actions;

  /// The widest the content (and the [actions]) gets, centred in the
  /// screen: [compactWidth], [formWidth] (the default) or [wideWidth].
  final double maxWidth;

  /// How the children are placed across the content width. Defaults to
  /// stretching them to the full width.
  final CrossAxisAlignment crossAxisAlignment;

  /// See [ScrollView.controller].
  final ScrollController? controller;

  /// See [ScrollView.physics].
  final ScrollPhysics? physics;

  /// See [ScrollView.restorationId].
  final String? restorationId;

  /// The width of a single-task screen: sign in, a verification code, a
  /// result.
  static const double compactWidth = 480;

  /// The width of a form, a service page or a request's details (the DGA
  /// paragraph width).
  static const double formWidth = 720;

  /// The width of lists, grids and dashboards (the DGA container width).
  static const double wideWidth = 1280;

  /// The DGA side padding of a screen: 16 when the window is below 600 wide
  /// ([SDGABottomActionBar.compactBreakpoint]), 32 from 600.
  ///
  /// Use it to line up content that isn't in an [SDGAPageBody], such as a
  /// `ListView.builder`.
  static double horizontalPadding(BuildContext context) =>
      MediaQuery.sizeOf(context).width < SDGABottomActionBar.compactBreakpoint
      ? SDGANumbers.spacingXL
      : SDGANumbers.spacing4XL;

  @override
  Widget build(BuildContext context) {
    final double side = horizontalPadding(context);
    final EdgeInsets insets = MediaQuery.paddingOf(context);
    final bool hasActions = actions.isNotEmpty;

    // The insets are padding here, so the content mustn't add them again.
    final Widget content = MediaQuery.removePadding(
      context: context,
      removeTop: true,
      removeBottom: true,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: crossAxisAlignment,
              children: children,
            ),
          ),
        ),
      ),
    );

    return CustomScrollView(
      controller: controller,
      physics: physics,
      restorationId: restorationId,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            side,
            insets.top + SDGANumbers.spacing3XL,
            side,
            hasActions ? 0 : insets.bottom + SDGANumbers.spacing3XL,
          ),
          sliver: SliverToBoxAdapter(child: content),
        ),
        if (hasActions)
          SliverFillRemaining(
            hasScrollBody: false,
            child: SDGABottomActionBar.inline(
              maxWidth: maxWidth,
              children: actions,
            ),
          ),
      ],
    );
  }
}
