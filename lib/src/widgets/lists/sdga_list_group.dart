import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import 'sdga_list_group_scope.dart';

/// List tiles in a card, with dividers between them: a group of settings,
/// the files of a request, a short list of queues or accounts.
///
/// ```dart
/// SDGAListGroup(
///   title: const Text('Preferences'),
///   children: [
///     SDGASwitchListTile(
///       leading: const Icon(SDGAIconsStroke.notification01),
///       title: const Text('Notifications'),
///       subtitle: const Text('Updates on your requests'),
///       value: _notifications,
///       onChanged: (value) => setState(() => _notifications = value),
///     ),
///     SDGAListTile(
///       leading: const Icon(SDGAIconsStroke.globe02),
///       title: const Text('Language'),
///       subtitle: const Text('English'),
///       trailing: const Icon(SDGAIconsStroke.arrowRight01),
///       onTap: _chooseLanguage,
///     ),
///   ],
/// )
/// ```
///
/// Use it instead of tiles in an [SDGACard], whose padding leaves an empty
/// band around them. Here the tiles run from edge to edge: their content
/// starts 16 from the border, in line with the dividers, and their hovered,
/// pressed and focused looks follow the group's corners. Don't add
/// [SDGADivider]s or padding of your own.
///
/// The [children] are usually [SDGAListTile], [SDGASwitchListTile],
/// [SDGACheckboxListTile] and [SDGARadioListTile]. Pass each tile as a child
/// of its own, not a [Column] of tiles, so each gets its divider and
/// corners. For radio tiles, put the `RadioGroup` around the group. Any
/// other widget gets the full width with no padding: give it 16
/// (`SDGANumbers.spacingXL`) at the sides.
///
/// It builds all its children at once, so it's for short lists. Two
/// constructors build only the rows on screen, for long ones:
///
///  * [SDGAListGroup.builder] scrolls inside its card, for a picker with
///    hundreds of people in a sheet.
///  * [SDGAListGroup.sliver] scrolls with the page, among the slivers of an
///    [SDGAPageBody.slivers] or a [CustomScrollView].
///
/// Since 2.0.3.
class SDGAListGroup extends StatelessWidget {
  /// Creates a group of list tiles in a card.
  const SDGAListGroup({
    super.key,
    this.title,
    this.effect = SDGACardEffect.stroke,
    required this.children,
  }) : itemBuilder = null,
       itemCount = null,
       findItemIndexCallback = null,
       maxHeight = null,
       controller = null,
       physics = null,
       keyboardDismissBehavior = null,
       restorationId = null,
       _isSliver = false;

  /// Creates a long group of list tiles that scrolls inside its card and
  /// builds only the rows on screen.
  ///
  /// The card's border stays in place while the rows scroll under it, and so
  /// does the [title]. The card is as tall as its rows, up to the height it
  /// is given, so a search with two results shows a short card.
  ///
  /// It needs a limit to its height: pass [maxHeight], or put it in an
  /// [Expanded] or a [SizedBox]. In a sheet:
  ///
  /// ```dart
  /// SDGAListGroup.builder(
  ///   maxHeight: 400,
  ///   itemCount: agents.length,
  ///   itemBuilder: (context, index) => SDGAListTile(
  ///     title: Text(agents[index].name),
  ///     subtitle: Text(agents[index].team),
  ///     onTap: () => Navigator.pop(context, agents[index]),
  ///   ),
  /// )
  /// ```
  ///
  /// For a long list that scrolls with the rest of the page, use
  /// [SDGAListGroup.sliver] instead.
  const SDGAListGroup.builder({
    super.key,
    this.title,
    this.effect = SDGACardEffect.stroke,
    required int this.itemCount,
    required IndexedWidgetBuilder this.itemBuilder,
    this.findItemIndexCallback,
    this.maxHeight,
    this.controller,
    this.physics,
    this.keyboardDismissBehavior,
    this.restorationId,
  }) : assert(itemCount >= 0),
       assert(maxHeight == null || maxHeight > 0),
       children = const <Widget>[],
       _isSliver = false;

  /// Creates a long group of list tiles that scrolls with the page and
  /// builds only the rows on screen.
  ///
  /// It is a sliver, with no height to set: put it among the slivers of an
  /// [SDGAPageBody.slivers] or a [CustomScrollView], not in a [Column] or a
  /// [SingleChildScrollView]. The card and its [title] scroll with the rows.
  ///
  /// ```dart
  /// SDGAPageBody.slivers(
  ///   slivers: [
  ///     SDGAListGroup.sliver(
  ///       title: const Text('Agents'),
  ///       itemCount: agents.length,
  ///       itemBuilder: (context, index) => SDGAListTile(
  ///         title: Text(agents[index].name),
  ///         subtitle: Text(agents[index].team),
  ///         onTap: () => _openAgent(agents[index]),
  ///       ),
  ///     ),
  ///   ],
  /// )
  /// ```
  ///
  /// List tiles take the corners of the card. Another widget as the first or
  /// last row isn't clipped to them, as it is in the other constructors, so
  /// it shouldn't paint a background up to its edges.
  const SDGAListGroup.sliver({
    super.key,
    this.title,
    this.effect = SDGACardEffect.stroke,
    required int this.itemCount,
    required IndexedWidgetBuilder this.itemBuilder,
    this.findItemIndexCallback,
  }) : assert(itemCount >= 0),
       children = const <Widget>[],
       maxHeight = null,
       controller = null,
       physics = null,
       keyboardDismissBehavior = null,
       restorationId = null,
       _isSliver = true;

  final bool _isSliver;

  /// The name of the group, usually a [Text], shown above the card as an
  /// [SDGASectionHeading] (a heading for screen readers).
  ///
  /// For a heading with an icon, a description or an action, leave it null
  /// and put an [SDGASectionHeading] before the group.
  final Widget? title;

  /// The border or shadow of the card.
  ///
  /// Defaults to [SDGACardEffect.stroke].
  final SDGACardEffect effect;

  /// The rows, from top to bottom, with a divider between each two.
  ///
  /// When empty, the group shows nothing, not even its [title].
  final List<Widget> children;

  /// Builds the rows of [SDGAListGroup.builder] and [SDGAListGroup.sliver],
  /// as they come on screen. The group adds the dividers.
  final IndexedWidgetBuilder? itemBuilder;

  /// The number of rows of [SDGAListGroup.builder] and
  /// [SDGAListGroup.sliver].
  ///
  /// When 0, the group shows nothing, not even its [title].
  final int? itemCount;

  /// Finds the new index of a row from its key, so that rows of
  /// [SDGAListGroup.builder] and [SDGAListGroup.sliver] keep their state when
  /// they move. See [ListView.separated].
  final ChildIndexGetter? findItemIndexCallback;

  /// The most height an [SDGAListGroup.builder] takes, with its [title].
  /// The rows scroll when they need more; with fewer rows it is shorter.
  ///
  /// When null, the parent must limit the height. When both do, the smaller
  /// limit applies.
  ///
  /// Leave room for the [title] and a row or two at large text: a title taller
  /// than the whole group overflows.
  final double? maxHeight;

  /// Controls the scrolling of [SDGAListGroup.builder].
  ///
  /// When null, the group has a controller of its own; it never uses the
  /// [PrimaryScrollController], which belongs to the page or sheet around it.
  final ScrollController? controller;

  /// See [ScrollView.physics].
  final ScrollPhysics? physics;

  /// Whether dragging the rows closes the keyboard, for a group under a
  /// search field. See [ScrollView.keyboardDismissBehavior].
  final ScrollViewKeyboardDismissBehavior? keyboardDismissBehavior;

  /// See [ScrollView.restorationId].
  final String? restorationId;

  static const double _borderWidth = 1;

  static const Widget _divider = SDGADivider(
    indent: SDGANumbers.spacingXL,
    endIndent: SDGANumbers.spacingXL,
  );

  Widget _buildRow(Widget child, int index, int count, Radius radius) =>
      SDGAListGroupScope(
        // A row that moves keeps its state, as in a Column.
        key: child.key == null ? null : ValueKey<Key>(child.key!),
        borderRadius: BorderRadius.vertical(
          top: index == 0 ? radius : Radius.zero,
          bottom: index == count - 1 ? radius : Radius.zero,
        ),
        child: child,
      );

  // From the key of the row back to the key of the child.
  ChildIndexGetter? get _findRowIndex {
    final ChildIndexGetter? findIndex = findItemIndexCallback;
    return findIndex == null
        ? null
        : (key) => findIndex((key as ValueKey<Key>).value);
  }

  Widget _buildList(int count, Radius radius) => ListView.separated(
    controller: controller,
    primary: false,
    physics: physics,
    keyboardDismissBehavior: keyboardDismissBehavior,
    restorationId: restorationId,
    // As tall as the rows, up to the height available. It is still lazy,
    // because that height is bounded (see [_GroupHeight]).
    shrinkWrap: true,
    // No safe area insets inside the card.
    padding: EdgeInsets.zero,
    itemCount: count,
    findItemIndexCallback: _findRowIndex,
    separatorBuilder: (context, index) => _divider,
    itemBuilder: (context, index) =>
        _buildRow(itemBuilder!(context, index), index, count, radius),
  );

  Widget _buildSliver(int count, Radius radius, BoxDecoration decoration) {
    final Widget card = DecoratedSliver(
      decoration: decoration,
      sliver: SliverPadding(
        padding: decoration.padding,
        sliver: SliverList.separated(
          itemCount: count,
          findItemIndexCallback: _findRowIndex,
          separatorBuilder: (context, index) => _divider,
          itemBuilder: (context, index) =>
              _buildRow(itemBuilder!(context, index), index, count, radius),
        ),
      ),
    );
    // Also without a title, so the rows keep their state when one is added.
    return SliverMainAxisGroup(
      slivers: [
        if (title != null)
          SliverToBoxAdapter(child: SDGASectionHeading(title: title!)),
        KeyedSubtree(key: const ValueKey<String>('card'), child: card),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool scrolls = itemBuilder != null;
    final int count = itemCount ?? children.length;
    if (count == 0) {
      return _isSliver ? const SliverToBoxAdapter() : const SizedBox.shrink();
    }

    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final bool stroke = effect == SDGACardEffect.stroke;
    const BorderRadius outerRadius = BorderRadius.all(
      Radius.circular(SDGANumbers.radiusLarge),
    );
    // The rows sit inside the border, so their corners are tighter by its
    // width.
    final Radius rowRadius = Radius.circular(
      SDGANumbers.radiusLarge - (stroke ? _borderWidth : 0),
    );

    final BoxDecoration decoration = BoxDecoration(
      color: colors.backgrounds.card,
      borderRadius: outerRadius,
      border: stroke
          ? Border.all(
              color: colors.borders.neutralPrimary,
              width: _borderWidth,
            )
          : null,
      boxShadow: effect == SDGACardEffect.shadow
          ? SDGAShadows.shadowMedium
          : null,
    );
    if (_isSliver) return _buildSliver(count, rowRadius, decoration);

    final Widget card = DecoratedBox(
      decoration: decoration,
      child: Padding(
        // The width of the border.
        padding: decoration.padding,
        // The tiles round their own corners; this is for other children.
        child: ClipRRect(
          borderRadius: BorderRadius.all(rowRadius),
          child: scrolls
              ? _buildList(count, rowRadius)
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (int i = 0; i < count; i++) ...[
                      if (i > 0) _divider,
                      _buildRow(children[i], i, count, rowRadius),
                    ],
                  ],
                ),
        ),
      ),
    );
    // Also without a title, so the rows keep their state when one is added.
    final Widget group = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null) SDGASectionHeading(title: title!),
        if (scrolls) Flexible(child: card) else card,
      ],
    );
    if (!scrolls) return group;
    return _GroupHeight(maxHeight: maxHeight, child: group);
  }
}

/// The height of an [SDGAListGroup.builder]: as tall as its [child], up to
/// [maxHeight] and the height available, at the top of a taller space.
///
/// It answers intrinsic sizes itself, because a lazy list can't, so the group
/// works in dialogs. Without any limit it says how to add one, instead of the
/// error of the [Flexible] inside the group.
class _GroupHeight extends SingleChildRenderObjectWidget {
  const _GroupHeight({required this.maxHeight, super.child});

  final double? maxHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderGroupHeight(maxHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderGroupHeight renderObject,
  ) => renderObject.maxHeight = maxHeight;
}

class _RenderGroupHeight extends RenderProxyBox {
  _RenderGroupHeight(this._maxHeight);

  double? _maxHeight;
  set maxHeight(double? value) {
    if (value == _maxHeight) return;
    _maxHeight = value;
    markNeedsLayout();
  }

  // The rows are not built to measure them, so a widget that asks how wide the
  // group would like to be, such as a dialog, gets a comfortable width for a
  // list. Dialogs keep it within the screen.
  static const double _intrinsicWidth = 400;

  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMaxIntrinsicWidth(double height) => _intrinsicWidth;

  @override
  double computeMinIntrinsicHeight(double width) => _intrinsicHeight;

  @override
  double computeMaxIntrinsicHeight(double width) => _intrinsicHeight;

  double get _intrinsicHeight {
    assert(() {
      if (_maxHeight != null) return true;
      throw FlutterError.fromParts(<DiagnosticsNode>[
        ErrorSummary('An SDGAListGroup.builder has no height of its own.'),
        ErrorDescription(
          'A widget around it, such as an IntrinsicHeight or the centered '
          'children of an SDGAPageBody, asked how tall it would like to be. '
          'It builds only the rows on screen, so it cannot tell.',
        ),
        ErrorHint('Pass maxHeight.'),
      ]);
    }());
    return _maxHeight ?? 0;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    assert(
      debugCannotComputeDryLayout(
        reason: 'The height of an SDGAListGroup.builder depends on its rows.',
      ),
    );
    return Size.zero;
  }

  @override
  void performLayout() {
    assert(() {
      if (_maxHeight != null || constraints.hasBoundedHeight) return true;
      throw FlutterError.fromParts(<DiagnosticsNode>[
        ErrorSummary('An SDGAListGroup.builder was given an unbounded height.'),
        ErrorDescription(
          'It scrolls inside its card, so it needs a limit to its height to '
          'know which rows are on screen. A Column or a scroll view around it '
          'gives none.',
        ),
        ErrorHint(
          'To scroll inside the card, pass maxHeight, or wrap the group in an '
          'Expanded or a SizedBox. To scroll with the page, use '
          'SDGAListGroup.sliver among the slivers of an SDGAPageBody.slivers '
          'or a CustomScrollView. For a few rows, use SDGAListGroup.',
        ),
      ]);
    }());
    child!.layout(
      constraints.copyWith(
        minHeight: 0,
        maxHeight: math.min(
          constraints.maxHeight,
          _maxHeight ?? double.infinity,
        ),
      ),
      parentUsesSize: true,
    );
    size = constraints.constrain(child!.size);
  }
}
