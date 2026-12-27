import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// The scrolling body of a screen: [children] in a column centered at most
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
/// ## A pinned header
///
/// A search field, a filter row or a form's progress that stays on screen
/// while the content scrolls goes in [header]. It sits above the scroll
/// view, 24 below the top, with the same side padding and width as the
/// content, on the screen's background. Keep it short: it takes room from
/// the scrolling content on a small screen. A row of chips that scrolls to
/// the edges of the screen takes no side padding: see [headerPadding].
///
/// ## Long lists
///
/// The default constructor builds its children at once, like a
/// [SingleChildScrollView]'s. For a long or endless list use
/// [SDGAPageBody.builder], which builds its rows lazily as a
/// `ListView.builder` does, or [SDGAPageBody.slivers] for full control
/// (content above the list, several lists, a grid). Both have the same
/// padding, width and [header], but no [actions]: put a list's main action
/// in a fixed [SDGABottomActionBar] in `SDGAScaffold.bottomNavigationBar`.
///
/// ```dart
/// SDGAScaffold(
///   appBar: SDGAAppBar(title: const Text('My requests')),
///   body: SDGAPageBody.builder(
///     maxWidth: SDGAPageBody.wideWidth,
///     header: const RequestSearchField(),
///     itemCount: requests.length,
///     itemBuilder: (context, index) => RequestCard(requests[index]),
///     separatorBuilder: (context, index) =>
///         const SizedBox(height: SDGANumbers.spacingLG),
///   ),
/// )
/// ```
///
/// ## Loading, empty and results
///
/// While a screen loads, show its shape in the same body: an [SDGASkeleton]
/// of [SDGASkeletonLine]s and [SDGASkeletonBox]es in the [children] lines
/// up with the content that replaces it.
///
/// Return one [SDGAPageBody] with the same [header] in every state and
/// switch only its content (any constructor per state: the default one
/// for a skeleton or an empty state, [SDGAPageBody.builder] for the
/// results). The header keeps its state, so a focused search field keeps
/// the focus and its text while results load. Don't wrap the body in a
/// different parent per state: that rebuilds the header.
///
/// ```dart
/// final Widget search = RequestSearchField(controller: _search);
/// return switch (state) {
///   ViewState.loading => SDGAPageBody(
///     header: search,
///     children: const [RequestListSkeleton()],
///   ),
///   ViewState.data => SDGAPageBody.builder(
///     header: search,
///     onRefresh: _reload,
///     itemCount: requests.length,
///     itemBuilder: (context, index) => RequestCard(requests[index]),
///   ),
/// };
/// ```
///
/// ## Pull to refresh
///
/// Give [onRefresh] rather than wrapping the body in a [RefreshIndicator]:
/// the spinner then comes from under the [header], and short content can
/// be pulled too.
///
/// ## A welcome screen
///
/// `mainAxisAlignment: MainAxisAlignment.center` centers the [children] in
/// the height of the screen when they fit, with the [actions] at the
/// bottom on a phone; they scroll when they don't fit.
///
/// ## Content that doesn't scroll
///
/// For a screen whose content mustn't scroll (a map under a search field),
/// use a plain `Column` and [SDGAPageWidth] for the parts that line up
/// with the content: `Column(children: [SDGAPageWidth(child: search),
/// Expanded(child: map)])`.
///
/// The body clears the status bar and the home indicator when nothing else
/// does (no app bar, no bottom bar), as a [ListView] does: as padding at the
/// end of the content, or under the [actions]. A [SliverFillRemaining] of
/// your own in [SDGAPageBody.slivers] pushes that padding below the screen;
/// pass [actions] instead.
class SDGAPageBody extends StatelessWidget {
  /// Creates the scrolling body of a screen.
  const SDGAPageBody({
    super.key,
    required this.children,
    this.actions = const <Widget>[],
    this.actionsHeader,
    this.maxWidth = formWidth,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.header,
    this.headerPadding,
    this.padding,
    this.onRefresh,
    this.controller,
    this.physics,
    this.keyboardDismissBehavior,
    this.restorationId,
  }) : itemBuilder = null,
       itemCount = null,
       findItemIndexCallback = null,
       separatorBuilder = null,
       slivers = null;

  /// Creates the scrolling body of a long list, whose rows are built lazily
  /// as they scroll into view, like a `ListView.builder` (or a
  /// `ListView.separated` with [separatorBuilder]).
  ///
  /// The rows are stretched to the content width. Content above the list
  /// that stays on screen goes in [header]; for content that scrolls with
  /// the list, use [SDGAPageBody.slivers].
  const SDGAPageBody.builder({
    super.key,
    required NullableIndexedWidgetBuilder this.itemBuilder,
    this.itemCount,
    this.findItemIndexCallback,
    this.separatorBuilder,
    this.maxWidth = formWidth,
    this.header,
    this.headerPadding,
    this.padding,
    this.onRefresh,
    this.controller,
    this.physics,
    this.keyboardDismissBehavior,
    this.restorationId,
  }) : children = const <Widget>[],
       actions = const <Widget>[],
       actionsHeader = null,
       crossAxisAlignment = CrossAxisAlignment.stretch,
       mainAxisAlignment = MainAxisAlignment.start,
       slivers = null;

  /// Creates the scrolling body of a screen out of [slivers], each given the
  /// side padding and centered at most [maxWidth] wide.
  ///
  /// ```dart
  /// SDGAPageBody.slivers(
  ///   maxWidth: SDGAPageBody.wideWidth,
  ///   slivers: [
  ///     SliverToBoxAdapter(
  ///       child: SDGAPageHeading(title: const Text('My requests')),
  ///     ),
  ///     const SliverToBoxAdapter(
  ///       child: SizedBox(height: SDGANumbers.spacing3XL),
  ///     ),
  ///     SliverList.builder(
  ///       itemCount: requests.length,
  ///       itemBuilder: (context, index) => RequestCard(requests[index]),
  ///     ),
  ///   ],
  /// )
  /// ```
  ///
  /// The slivers are placed in a [SliverMainAxisGroup]. A sliver that fills
  /// the cross axis (a `SliverAppBar`) doesn't belong here: put it in the
  /// app bar instead.
  ///
  /// For actions at the end of a short screen, pass [actions] (and
  /// [actionsHeader]) as with the default constructor, rather than a
  /// [SliverFillRemaining] among the [slivers]: a sliver that fills the rest
  /// of the screen there pushes the [padding]'s bottom and the home
  /// indicator inset below the screen, so its content ends on the home
  /// indicator and the body scrolls by the lost space.
  const SDGAPageBody.slivers({
    super.key,
    required List<Widget> this.slivers,
    this.actions = const <Widget>[],
    this.actionsHeader,
    this.maxWidth = formWidth,
    this.header,
    this.headerPadding,
    this.padding,
    this.onRefresh,
    this.controller,
    this.physics,
    this.keyboardDismissBehavior,
    this.restorationId,
  }) : children = const <Widget>[],
       crossAxisAlignment = CrossAxisAlignment.stretch,
       mainAxisAlignment = MainAxisAlignment.start,
       itemBuilder = null,
       itemCount = null,
       findItemIndexCallback = null,
       separatorBuilder = null;

  /// The content, top to bottom. Space it with `SizedBox`es of the
  /// [SDGANumbers] spacings.
  ///
  /// Empty in [SDGAPageBody.builder] and [SDGAPageBody.slivers].
  final List<Widget> children;

  /// The actions at the end of a short screen, usually [SDGAButton]s, in
  /// reading order with the primary action last. See
  /// [SDGABottomActionBar.inline].
  ///
  /// Leave it empty for a long screen; it then ends 24 below the content.
  /// The default constructor and [SDGAPageBody.slivers] have actions;
  /// [SDGAPageBody.builder] doesn't (a long list has no end of screen).
  ///
  /// On a phone the body asks the actions their intrinsic height, so they
  /// can't hold a `LayoutBuilder`; the same goes for [actionsHeader].
  final List<Widget> actions;

  /// Shown right above the [actions], such as a consent
  /// [SDGACheckboxFormField] the user ticks before the primary action. It is
  /// the [SDGABottomActionBar.header] of the actions' bar, so on a phone it
  /// stays with the actions at the bottom of the screen.
  ///
  /// Ignored without [actions].
  final Widget? actionsHeader;

  /// The widest the content (and the [header] and the [actions]) gets,
  /// centered in the screen: [compactWidth], [formWidth] (the default) or
  /// [wideWidth].
  final double maxWidth;

  /// How the children are placed across the content width. Defaults to
  /// stretching them to the full width.
  final CrossAxisAlignment crossAxisAlignment;

  /// Where the children go in the height of the screen when they fit in
  /// it. Defaults to [MainAxisAlignment.start]: from the top, followed by
  /// the [actions].
  ///
  /// [MainAxisAlignment.center] centers them in the room the screen has
  /// left (above the [actions] on a phone), for a welcome or landing
  /// screen. When they don't fit, they scroll as with `start`. To lay them
  /// out in the screen's height, the body asks the children their
  /// intrinsic height: a `LayoutBuilder` among them can't answer (nor an
  /// [SDGASectionHeading] with an action), keep it `start` then.
  ///
  /// On a phone the [actions] stay at the bottom of the screen; from 600
  /// wide they follow the children and move with them.
  ///
  /// Only the default constructor has it.
  final MainAxisAlignment mainAxisAlignment;

  /// Content that stays above the scrolling body: a search field, a filter
  /// row, a form's progress.
  ///
  /// It is 24 below the top of the body (and below the status bar when
  /// nothing else clears it), with the same side padding and [maxWidth] as
  /// the content, and doesn't scroll. The [padding]'s top is then the space
  /// between it and the content.
  ///
  /// Keep the same [header] widget (with the same key, or none) in every
  /// state of the screen and change only the content: the header then
  /// keeps its state (a focused search field stays focused, with its text)
  /// when loading turns into results or an empty state, whichever
  /// constructor each state uses. Wrapping the body in a different parent
  /// per state rebuilds it, header included.
  final Widget? header;

  /// The space around the [header], inside a box as wide as the content
  /// and its side padding (at most [maxWidth] plus the [padding]'s sides),
  /// centered.
  ///
  /// Defaults to the [padding]'s sides and 24 above. Pass
  /// `EdgeInsets.only(top: SDGANumbers.spacing3XL)` for a header that
  /// reaches the edges of a phone screen, such as a horizontal row of chips
  /// that scrolls under the edges, and give that row the side padding
  /// itself, so its first chip lines up with the content:
  ///
  /// ```dart
  /// SDGAPageBody.builder(
  ///   headerPadding: const EdgeInsets.only(top: SDGANumbers.spacing3XL),
  ///   header: SizedBox(
  ///     height: 40,
  ///     child: ListView.separated(
  ///       scrollDirection: Axis.horizontal,
  ///       padding: EdgeInsets.symmetric(
  ///         horizontal: SDGAPageBody.horizontalPadding(context),
  ///       ),
  ///       itemCount: categories.length,
  ///       itemBuilder: (context, index) => CategoryChip(categories[index]),
  ///       separatorBuilder: (context, index) =>
  ///           const SizedBox(width: SDGANumbers.spacingMD),
  ///     ),
  ///   ),
  ///   itemCount: services.length,
  ///   itemBuilder: (context, index) => ServiceCard(services[index]),
  /// )
  /// ```
  ///
  /// The status bar inset is added above it when nothing else clears it.
  final EdgeInsetsGeometry? headerPadding;

  /// The space around the scrolling content.
  ///
  /// Defaults to [defaultPadding]: the DGA side padding of the window
  /// ([horizontalPadding]) and 24 above and below. To change only the top
  /// or the bottom, keep the DGA sides:
  ///
  /// ```dart
  /// padding: SDGAPageBody.defaultPadding(context).copyWith(top: 0),
  /// ```
  ///
  /// The status bar and home indicator insets are added to it when nothing
  /// else clears them. With [actions], the bottom isn't used: the actions
  /// are 24 below the content and 16 above the bottom, with the same sides.
  final EdgeInsetsGeometry? padding;

  /// Called when the user pulls the content down from its top to refresh
  /// it; the spinner shows until the returned future completes. Null (the
  /// default) has no pull to refresh.
  ///
  /// Only the scrolling content is in the [RefreshIndicator], so the
  /// spinner comes from under the [header], which doesn't move. The content
  /// can be pulled even when it is shorter than the screen (a loading or an
  /// empty state): [physics] is then wrapped in an
  /// [AlwaysScrollableScrollPhysics], unless it is a
  /// [NeverScrollableScrollPhysics] (a body that mustn't scroll can't be
  /// pulled either). The spinner has the colors of an [SDGASpinner].
  ///
  /// It may change between null and a callback (null while the screen
  /// loads, say): the content keeps its scroll position.
  ///
  /// Don't wrap the body in a [RefreshIndicator] of your own: its spinner
  /// would come from above the header.
  final RefreshCallback? onRefresh;

  /// The builder of the rows of [SDGAPageBody.builder]. See
  /// [ListView.builder].
  final NullableIndexedWidgetBuilder? itemBuilder;

  /// The number of rows of [SDGAPageBody.builder]. Null for an endless
  /// list: [itemBuilder] returns null after the last row. See
  /// [ListView.builder].
  final int? itemCount;

  /// Finds the index of a row (not counting separators) from its key, so
  /// rows with keys keep their state when the list is reordered.
  ///
  /// The counterpart of [ListView.builder]'s `findChildIndexCallback`, with
  /// the same indices: separators aren't counted, with or without a
  /// [separatorBuilder]. See `SliverList.separated.findItemIndexCallback`.
  final ChildIndexGetter? findItemIndexCallback;

  /// Builds the widget between two rows of [SDGAPageBody.builder], usually a
  /// `SizedBox` of an [SDGANumbers] spacing or an [SDGADivider]. See
  /// [ListView.separated].
  final IndexedWidgetBuilder? separatorBuilder;

  /// The slivers of [SDGAPageBody.slivers].
  ///
  /// Don't end them with a [SliverFillRemaining] for the actions: pass
  /// [actions] instead. See [SDGAPageBody.slivers].
  final List<Widget>? slivers;

  /// See [ScrollView.controller].
  final ScrollController? controller;

  /// See [ScrollView.physics].
  final ScrollPhysics? physics;

  /// Whether dragging the content hides the keyboard, for a screen whose
  /// [header] is a search field. See [ScrollView.keyboardDismissBehavior].
  /// Null follows the app's [ScrollBehavior] (manual by default).
  final ScrollViewKeyboardDismissBehavior? keyboardDismissBehavior;

  /// See [ScrollView.restorationId].
  final String? restorationId;

  /// The width of a single-task screen: sign in, a verification code, a
  /// result.
  static const double compactWidth = 480;

  /// The width of a form, a service page or a request's details (the DGA
  /// paragraph width).
  static const double formWidth = 720;

  /// The width of lists, grids and dashboards (the DGA container width).
  static const double wideWidth = SDGABreakpoints.extraLarge;

  /// The DGA side padding of a screen: 16 when the window is below 600 wide
  /// ([SDGABottomActionBar.compactBreakpoint]), 32 from 600.
  ///
  /// Use it to line up content that isn't in an [SDGAPageBody].
  static double horizontalPadding(BuildContext context) =>
      MediaQuery.sizeOf(context).width < SDGABottomActionBar.compactBreakpoint
      ? SDGANumbers.spacingXL
      : SDGANumbers.spacing4XL;

  /// The default [padding]: [horizontalPadding] at the sides and 24
  /// ([SDGANumbers.spacing3XL]) above and below.
  static EdgeInsets defaultPadding(BuildContext context) {
    final double side = horizontalPadding(context);
    return EdgeInsets.fromLTRB(
      side,
      SDGANumbers.spacing3XL,
      side,
      SDGANumbers.spacing3XL,
    );
  }

  @override
  Widget build(BuildContext context) {
    final EdgeInsets insets = MediaQuery.paddingOf(context);
    final TextDirection direction = Directionality.of(context);
    final EdgeInsets space = (padding ?? defaultPadding(context)).resolve(
      direction,
    );
    final bool hasHeader = header != null;
    // A header clears the status bar, so the scroll view mustn't again.
    final double top = (hasHeader ? 0 : insets.top) + space.top;

    Widget scrollView = slivers == null && itemBuilder == null
        ? _buildChildren(context, space, top, insets.bottom)
        : _buildList(context, space, top, insets.bottom);

    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    // Around the scroll view only, so the spinner comes from under the
    // header (or the status bar), not from above it. Always there, so
    // onRefresh coming and going (null while loading) doesn't rebuild the
    // scroll view and lose its position: without onRefresh it never starts
    // (and shows, paints and announces nothing).
    scrollView = RefreshIndicator(
      onRefresh: onRefresh ?? _noRefresh,
      notificationPredicate: onRefresh == null
          ? _never
          : defaultScrollNotificationPredicate,
      edgeOffset: hasHeader ? 0 : insets.top,
      // The colors of an SDGASpinner.
      color: colors.backgrounds.primary,
      backgroundColor: colors.backgrounds.white,
      child: scrollView,
    );

    // The same structure with and without a header, and for every
    // constructor, so a header that comes or goes doesn't rebuild the
    // scroll view, and switching constructors (loading, empty, results)
    // doesn't rebuild the header (a focused search field, its text).
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasHeader) _buildHeader(context, space, insets.top),
        Expanded(
          key: const ValueKey<String>('body'),
          child: MediaQuery.removePadding(
            context: context,
            removeTop: hasHeader,
            child: scrollView,
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, EdgeInsets space, double inset) {
    final EdgeInsets around =
        headerPadding?.resolve(Directionality.of(context)) ??
        EdgeInsets.fromLTRB(space.left, SDGANumbers.spacing3XL, space.right, 0);
    // The header's box is as wide as the content and its side padding, so
    // a header without side padding is full bleed on a phone, and stops
    // where the content's padding does on a wide window.
    final double width = maxWidth + space.horizontal - around.horizontal;
    return Padding(
      padding: EdgeInsets.only(top: inset),
      child: SDGAPageWidth(
        maxWidth: width < 0 ? 0 : width,
        padding: around,
        child: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          removeBottom: true,
          child: header!,
        ),
      ),
    );
  }

  // The actions at the end of a short screen: 24 below the content, 16
  // above the bottom (the inline bar adds the home indicator inset).
  Widget? _actionBar(EdgeInsets space) => actions.isEmpty
      ? null
      : SDGABottomActionBar.inline(
          maxWidth: maxWidth,
          padding: EdgeInsets.fromLTRB(
            space.left,
            SDGANumbers.spacing3XL,
            space.right,
            SDGANumbers.spacingXL,
          ),
          header: actionsHeader,
          children: actions,
        );

  static Future<void> _noRefresh() async {}

  static bool _never(ScrollNotification notification) => false;

  // Short content can be pulled to refresh, unless the body mustn't scroll.
  ScrollPhysics? get _physics =>
      onRefresh == null || physics is NeverScrollableScrollPhysics
      ? physics
      : AlwaysScrollableScrollPhysics(parent: physics);

  Widget _scrollView({
    required List<Widget> slivers,
    int? semanticChildCount,
  }) => CustomScrollView(
    controller: controller,
    physics: _physics,
    keyboardDismissBehavior: keyboardDismissBehavior,
    restorationId: restorationId,
    semanticChildCount: semanticChildCount,
    slivers: slivers,
  );

  Widget _buildList(
    BuildContext context,
    EdgeInsets space,
    double top,
    double bottomInset,
  ) {
    final Widget list;
    if (itemBuilder != null) {
      list = separatorBuilder == null
          ? SliverList.builder(
              itemCount: itemCount,
              // No separators, so row and child indices are the same.
              findChildIndexCallback: findItemIndexCallback,
              itemBuilder: itemBuilder!,
            )
          : SliverList.separated(
              itemCount: itemCount,
              findItemIndexCallback: findItemIndexCallback,
              itemBuilder: itemBuilder!,
              separatorBuilder: separatorBuilder!,
            );
    } else {
      list = SliverMainAxisGroup(slivers: slivers!);
    }
    final Widget? actionBar = _actionBar(space);
    // Centered from the scroll view's width, which changes only on a
    // resize (a SliverLayoutBuilder would rebuild on every scroll frame).
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth - space.horizontal;
        final double extra = width.isFinite && width > maxWidth
            ? (width - maxWidth) / 2
            : 0;
        return _scrollView(
          semanticChildCount: itemBuilder != null ? itemCount : null,
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                space.left + extra,
                top,
                space.right + extra,
                // With actions, they end the screen and clear the home
                // indicator themselves.
                actionBar == null ? bottomInset + space.bottom : 0,
              ),
              // The insets are padding here, so the content mustn't add
              // them again.
              sliver: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                removeBottom: true,
                child: list,
              ),
            ),
            // After the padded slivers, not among them: a fill sliver
            // inside the padding would push its bottom off the screen.
            if (actionBar != null)
              SliverFillRemaining(hasScrollBody: false, child: actionBar),
          ],
        );
      },
    );
  }

  Widget _buildChildren(
    BuildContext context,
    EdgeInsets space,
    double top,
    double bottomInset,
  ) {
    final bool hasActions = actions.isNotEmpty;
    final bool fill = mainAxisAlignment != MainAxisAlignment.start;
    final bool compact =
        MediaQuery.sizeOf(context).width <
        SDGABottomActionBar.compactBreakpoint;

    // The insets are padding here, so the content mustn't add them again.
    Widget content(MainAxisSize size) => MediaQuery.removePadding(
      context: context,
      removeTop: true,
      removeBottom: true,
      child: SDGAPageWidth(
        maxWidth: maxWidth,
        padding: EdgeInsets.only(left: space.left, right: space.right),
        child: Column(
          mainAxisSize: size,
          mainAxisAlignment: mainAxisAlignment,
          crossAxisAlignment: crossAxisAlignment,
          children: children,
        ),
      ),
    );

    final Widget? actionBar = _actionBar(space);
    final EdgeInsets vertical = EdgeInsets.only(
      top: top,
      bottom: hasActions ? 0 : bottomInset + space.bottom,
    );

    if (!fill) {
      return _scrollView(
        slivers: [
          SliverPadding(
            padding: vertical,
            sliver: SliverToBoxAdapter(child: content(MainAxisSize.max)),
          ),
          if (actionBar != null)
            SliverFillRemaining(hasScrollBody: false, child: actionBar),
        ],
      );
    }

    // The children in the room the screen has left (measured from their
    // intrinsic height, so they still scroll when they don't fit).
    final Widget filled;
    if (actionBar == null) {
      filled = Padding(padding: vertical, child: content(MainAxisSize.max));
    } else if (compact) {
      // On a phone the actions stay at the bottom, below that room.
      filled = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Padding(padding: vertical, child: content(MainAxisSize.max)),
          ),
          actionBar,
        ],
      );
    } else {
      // From 600 wide they follow the children, as without alignment.
      filled = Padding(
        padding: vertical,
        child: Column(
          mainAxisAlignment: mainAxisAlignment,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [content(MainAxisSize.min), actionBar],
        ),
      );
    }
    return _scrollView(
      slivers: [SliverFillRemaining(hasScrollBody: false, child: filled)],
    );
  }
}
