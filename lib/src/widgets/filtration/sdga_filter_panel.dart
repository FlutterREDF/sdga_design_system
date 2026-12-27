import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// The DGA panel width (`width-xxs`).
const double _kPanelWidth = 320.0;

/// Below this window width, [showSDGAFilterPanel] uses a bottom sheet.
const double _kSheetBreakpoint = SDGABreakpoints.medium;

/// The gap between the trigger and the anchored panel.
const double _kAnchorGap = SDGANumbers.spacingMD;

/// The smallest distance between the anchored panel and the window edges.
const double _kScreenMargin = SDGANumbers.spacingXL;

/// Stands in for an unbounded height (a panel inside a scroll view), so the
/// panel's scrollable body can be [Flexible]: the body then just takes the
/// height of its content.
const double _kUnboundedHeight = 1000000.0;

/// Where a filter panel, or the applied filters of an [SDGAFilterBar], line
/// up with the filter button: the DGA "Placement" property.
enum SDGAFilterPlacement {
  /// Aligned with the start edge of the button (left in LTR, right in RTL).
  start,

  /// Centered on the button.
  center,

  /// Aligned with the end edge of the button (right in LTR, left in RTL).
  end,
}

/// The DGA "Filtration" panel: a list of [SDGAFilterSection]s separated by
/// dividers, with an optional footer holding the apply and clear buttons.
///
/// The sections scroll when the panel is shorter than its content, while the
/// footer stays visible. Inside a parent of unbounded height (a scroll view)
/// the panel is as tall as its content.
///
/// The panel itself has no state: the sections are controlled, so the parent
/// keeps the filter values (usually a draft that [onApply] commits) and
/// rebuilds the panel when they change.
///
/// Show it with [showSDGAFilterPanel], which picks a bottom sheet on phones
/// and a panel anchored to the filter button on wider windows, or place it
/// directly in a layout, for example as a side column on a tablet.
///
/// {@tool snippet}
///
/// ```dart
/// SDGAFilterPanel(
///   title: const Text('Filters'),
///   sections: [
///     SDGAFilterSection<String>.chips(
///       title: 'Type',
///       options: const [
///         SDGAFilterOption(value: 'new', label: 'New'),
///         SDGAFilterOption(value: 'used', label: 'Used'),
///       ],
///       values: types,
///       onChanged: (value) => setState(() => types = value),
///     ),
///   ],
///   applyLabel: Text('Apply filters (${types.length})'),
///   onApply: () => apply(types),
///   clearLabel: const Text('Clear'),
///   onClear: () => setState(() => types = {}),
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [SDGAFilterSection], the sections.
///  * [showSDGAFilterPanel], to show the panel from a filter button.
///  * [SDGAFilterBar], the filter button with the applied filters below it.
class SDGAFilterPanel extends StatefulWidget {
  /// Creates a filter panel.
  ///
  /// The apply button shows when [applyLabel] or [onApply] is set, and the
  /// clear button when [clearLabel] or [onClear] is set. The footer shows
  /// when either button does. A button whose callback is null is disabled.
  const SDGAFilterPanel({
    super.key,
    required this.sections,
    this.title,
    this.applyLabel,
    this.onApply,
    this.clearLabel,
    this.onClear,
    this.elevated = false,
    this.resultCount,
  }) : assert(resultCount == null || resultCount >= 0);

  /// The sections, usually [SDGAFilterSection]s. A divider is drawn between
  /// each pair.
  final List<Widget> sections;

  /// The title of the bottom sheet that [showSDGAFilterPanel] shows on
  /// phones, for example "Filters".
  ///
  /// The panel itself has no header, as in the DGA design, so the title isn't
  /// shown elsewhere.
  ///
  /// When null, the sheet's header shows only the close button, and the
  /// sheet is announced to screen readers by the `semanticsLabel` of
  /// [showSDGAFilterPanel] ("Filters" by default) instead.
  final Widget? title;

  /// The label of the apply button (a primary button), for example
  /// "Apply filters (9)".
  ///
  /// When null and [onApply] is set, defaults to a [Text] of
  /// [SDGALocalizations.filterApplyButtonLabel]: "Apply", or "تطبيق" in
  /// Arabic; or, with a [resultCount], of
  /// [SDGALocalizations.filterShowResultsLabel]: "Show results (12)".
  final Widget? applyLabel;

  /// Called when the apply button is pressed.
  final VoidCallback? onApply;

  /// The number of results the draft filters lead to, shown in the default
  /// apply label as "Show results (12)"
  /// ([SDGALocalizations.filterShowResultsLabel]).
  ///
  /// For a paged list, pass the total the server reports for the draft
  /// filters (for example from a count request as the user changes them),
  /// not the number of loaded items. Unused when [applyLabel] is given.
  ///
  /// Since 2.0.0.
  final int? resultCount;

  /// The label of the clear button (a secondary button), for example
  /// "Clear filters".
  ///
  /// When null and [onClear] is set, defaults to a [Text] of
  /// [SDGALocalizations.filterClearButtonLabel]: "Clear", or "مسح" in
  /// Arabic.
  final Widget? clearLabel;

  /// Called when the clear button is pressed.
  final VoidCallback? onClear;

  /// Whether the panel floats above the content, with the DGA `shadow-xl`
  /// shadow (the "Overlay" variant). The panel shown by
  /// [showSDGAFilterPanel] next to its button is always elevated.
  final bool elevated;

  @override
  State<SDGAFilterPanel> createState() => _SDGAFilterPanelState();
}

class _SDGAFilterPanelState extends State<SDGAFilterPanel> {
  ScrollController? _internalController;

  ScrollController get _scrollController =>
      _internalController ??= ScrollController();

  @override
  void dispose() {
    _internalController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final _FilterPresentation? presentation = _FilterPresentation.maybeOf(
      context,
    );
    final ScrollController? sheetController = presentation?.sheetController;
    final bool inSheet = sheetController != null;
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    // The DGA panel is 8px from its edges; a sheet lines up with its 16px
    // header instead.
    final double horizontalPadding = inSheet
        ? SDGANumbers.spacingXL
        : SDGANumbers.spacingMD;

    Widget sections = Padding(
      padding: EdgeInsets.only(
        left: horizontalPadding,
        right: horizontalPadding,
        bottom: SDGANumbers.spacingMD,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, section) in widget.sections.indexed) ...[
            if (index > 0) ...[
              const SizedBox(height: SDGANumbers.spacingMD),
              const SDGADivider(),
              const SizedBox(height: SDGANumbers.spacingMD),
            ],
            section,
          ],
        ],
      ),
    );

    final Widget? buttons = _buildButtons();

    if (inSheet) {
      // SDGAModal gives the sheet its notch, title and close button, and pins
      // the buttons below the sections, clear of the bottom safe area.
      Widget sheet = DefaultTextStyle.merge(
        style: SDGATextStyles.textMediumRegular.copyWith(
          color: colors.texts.defaultColor,
        ),
        child: SDGAModal(
          title: widget.title ?? const SizedBox.shrink(),
          padChildHorizontally: false,
          pinActions: true,
          scrollController: sheetController,
          actions: buttons == null ? null : [buttons],
          child: DefaultTextStyle.merge(
            style: SDGATextStyles.textMediumRegular,
            child: sections,
          ),
        ),
      );
      // Without a title nothing names the sheet: give it the accessible name
      // the anchored panel has.
      final String? semanticsLabel = presentation!.semanticsLabel;
      if (widget.title == null && semanticsLabel != null) {
        sheet = Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: semanticsLabel,
          child: sheet,
        );
      }
      return sheet;
    }

    final Widget body = RawScrollbar(
      controller: _scrollController,
      thumbVisibility: true,
      thickness: SDGANumbers.spacingMD,
      radius: const Radius.circular(SDGANumbers.radiusFull),
      thumbColor: colors.forms.textareaScrollbarBar,
      crossAxisMargin: SDGANumbers.spacingXS,
      mainAxisMargin: SDGANumbers.spacingXXS,
      child: SingleChildScrollView(
        controller: _scrollController,
        child: sections,
      ),
    );

    Widget panel = LimitedBox(
      maxHeight: _kUnboundedHeight,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(child: body),
          if (buttons != null)
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: colors.borders.neutralPrimary),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(SDGANumbers.spacingMD),
                child: buttons,
              ),
            ),
        ],
      ),
    );

    final bool elevated = widget.elevated || presentation != null;
    const BorderRadius radius = BorderRadius.all(
      Radius.circular(SDGANumbers.radiusSmall),
    );
    panel = DecoratedBox(
      decoration: BoxDecoration(
        color: colors.backgrounds.white,
        border: Border.all(color: colors.borders.neutralPrimary),
        borderRadius: radius,
        boxShadow: elevated ? SDGAShadows.shadowXL : null,
      ),
      child: Padding(
        // Keep the content inside the 1px border.
        padding: const EdgeInsets.all(1),
        child: ClipRRect(borderRadius: radius, child: panel),
      ),
    );

    return Material(
      type: MaterialType.transparency,
      child: DefaultTextStyle.merge(
        style: SDGATextStyles.textMediumRegular.copyWith(
          color: colors.texts.defaultColor,
        ),
        child: panel,
      ),
    );
  }

  /// The apply and clear buttons, or null when neither is shown. A button
  /// shows when its label or its callback is set; the label defaults to the
  /// localized "Apply" / "Clear".
  Widget? _buildButtons() {
    final SDGALocalizations localizations = SDGALocalizations.of(context);
    final Widget? applyLabel =
        widget.applyLabel ??
        (widget.onApply == null
            ? null
            : Text(switch (widget.resultCount) {
                final int count => localizations.filterShowResultsLabel(
                  MaterialLocalizations.of(context).formatDecimal(count),
                  count,
                ),
                null => localizations.filterApplyButtonLabel,
              }));
    final Widget? clearLabel =
        widget.clearLabel ??
        (widget.onClear == null
            ? null
            : Text(localizations.filterClearButtonLabel));
    if (applyLabel == null && clearLabel == null) return null;
    // A Wrap rather than a Row, so the buttons go on two lines instead of
    // overflowing with large text; a long label wraps inside its button.
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: SDGANumbers.spacingMD,
      runSpacing: SDGANumbers.spacingMD,
      children: [
        if (applyLabel != null)
          SDGAButton(
            style: SDGAButtonStyle.primaryBrand,
            onPressed: widget.onApply,
            child: applyLabel,
          ),
        if (clearLabel != null)
          SDGAButton(
            style: SDGAButtonStyle.secondary,
            onPressed: widget.onClear,
            child: clearLabel,
          ),
      ],
    );
  }
}

/// Tells an [SDGAFilterPanel] how [showSDGAFilterPanel] presents it.
class _FilterPresentation extends InheritedWidget {
  const _FilterPresentation({
    this.sheetController,
    this.semanticsLabel,
    required super.child,
  });

  /// The bottom sheet's scroll controller, or null for the anchored panel.
  final ScrollController? sheetController;

  /// The accessible name of a bottom sheet whose panel has no title.
  final String? semanticsLabel;

  static _FilterPresentation? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_FilterPresentation>();

  @override
  bool updateShouldNotify(_FilterPresentation oldWidget) =>
      sheetController != oldWidget.sheetController ||
      semanticsLabel != oldWidget.semanticsLabel;
}

/// Shows the [SDGAFilterPanel] returned by [builder]: as a bottom sheet on
/// phones, or anchored to the filter button on wider windows.
///
/// The panel is in a new route, which doesn't rebuild when the page that
/// opened it calls `setState`. So [builder] is a [StatefulBuilder] builder:
/// call its `setState` when the filter values change, for example:
///
/// ```dart
/// showSDGAFilterPanel<void>(
///   context: buttonContext,
///   builder: (context, setState) => SDGAFilterPanel(
///     title: const Text('Filters'),
///     sections: [
///       SDGAFilterSection<String>.chips(
///         title: 'Type',
///         options: typeOptions,
///         values: draft,
///         onChanged: (value) => setState(() => draft = value),
///       ),
///     ],
///     applyLabel: const Text('Apply'),
///     onApply: () => Navigator.pop(context),
///   ),
/// );
/// ```
///
/// The presentation:
///
/// * When [asBottomSheet] is true, or when it is null and the window is less
///   than 600 pixels wide, the panel is shown in an [SDGAModal] bottom sheet
///   (see [showSDGAModal]), whose header shows [SDGAFilterPanel.title]. The
///   sections scroll under the header and the footer stays at the bottom.
/// * Otherwise the panel, 320 pixels wide and with a shadow, opens below the
///   widget that [context] belongs to (above it when there's more room
///   there), lined up with it as [placement] says. Pass the filter button's
///   context, for example from a [Builder] around the button. Tapping outside
///   the panel or pressing Escape closes it.
///
///   When [context] has no laid-out box to anchor to (for example it's the
///   context of a sliver, or of a widget that isn't laid out yet), the panel
///   is shown in the bottom sheet instead.
///
///   The panel follows the button when the window is resized or the page
///   lays out again while it is open. It closes, as if tapped outside, when
///   the button is removed or, unless [asBottomSheet] is false, when the
///   window gets narrower than 600 pixels: open it again to get the bottom
///   sheet. The filter values belong to the caller, so nothing is lost.
///
/// The anchored panel is announced to screen readers by [semanticsLabel],
/// which defaults to [SDGALocalizations.filterPanelLabel] ("Filters", or
/// "عوامل التصفية" in Arabic). The bottom sheet is announced by
/// [SDGAFilterPanel.title], or by [semanticsLabel] when the panel has no
/// title.
///
/// The returned future completes with the value passed to [Navigator.pop]
/// when the panel closes.
@awaitNotRequired
Future<T?> showSDGAFilterPanel<T>({
  required BuildContext context,
  required StatefulWidgetBuilder builder,
  SDGAFilterPlacement placement = SDGAFilterPlacement.start,
  bool? asBottomSheet,
  bool useRootNavigator = false,
  String? semanticsLabel,
}) {
  final String label =
      semanticsLabel ?? SDGALocalizations.of(context).filterPanelLabel;
  final NavigatorState navigator = Navigator.of(
    context,
    rootNavigator: useRootNavigator,
  );
  final bool sheet =
      asBottomSheet ?? MediaQuery.sizeOf(context).width < _kSheetBreakpoint;
  // Without a laid-out box to anchor to, fall back to the bottom sheet.
  final Rect? anchorRect = sheet
      ? null
      : _measureAnchor(context, navigator.overlay?.context.findRenderObject());
  if (anchorRect == null) {
    return showSDGAModal<T>(
      context: context,
      useRootNavigator: useRootNavigator,
      builder: (context, scrollController) => _FilterPresentation(
        sheetController: scrollController,
        semanticsLabel: label,
        child: StatefulBuilder(builder: builder),
      ),
    );
  }

  return navigator.push(
    _FilterPanelRoute<T>(
      anchor: context,
      anchorRect: anchorRect,
      closeWhenNarrow: asBottomSheet == null,
      placement: placement,
      builder: builder,
      semanticsLabel: label,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      capturedThemes: InheritedTheme.capture(
        from: context,
        to: navigator.context,
      ),
    ),
  );
}

/// The rectangle of [anchor] in the coordinates of [overlay], or null when
/// the anchor is no longer laid out on screen.
Rect? _measureAnchor(BuildContext anchor, RenderObject? overlay) {
  if (!anchor.mounted || overlay == null || !overlay.attached) return null;
  final RenderObject? box = anchor.findRenderObject();
  if (box is! RenderBox || !box.attached || !box.hasSize) return null;
  return MatrixUtils.transformRect(
    box.getTransformTo(overlay),
    Offset.zero & box.size,
  );
}

class _FilterPanelRoute<T> extends PopupRoute<T> {
  _FilterPanelRoute({
    required this.anchor,
    required Rect anchorRect,
    required this.closeWhenNarrow,
    required this.placement,
    required this.builder,
    required this.semanticsLabel,
    required this.barrierLabel,
    required this.capturedThemes,
  }) : _anchorRect = ValueNotifier<Rect>(anchorRect);

  /// The context of the widget the panel is anchored to.
  final BuildContext anchor;

  /// Whether the panel closes when the window gets narrower than the bottom
  /// sheet breakpoint (when [showSDGAFilterPanel] picked the presentation).
  final bool closeWhenNarrow;

  final SDGAFilterPlacement placement;
  final StatefulWidgetBuilder builder;
  final String semanticsLabel;
  final CapturedThemes capturedThemes;

  /// Where [anchor] is in the overlay, updated after every frame.
  final ValueNotifier<Rect> _anchorRect;

  @override
  final String barrierLabel;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 150);

  /// Re-reads where the anchor is, after a frame was laid out. Returns false
  /// when the anchor is gone.
  bool _updateAnchorRect() {
    final Rect? rect = _measureAnchor(
      anchor,
      navigator?.overlay?.context.findRenderObject(),
    );
    if (rect == null) return false;
    _anchorRect.value = rect;
    return true;
  }

  /// Closes the panel as tapping outside it would, even when another route
  /// (for example a date picker) is above it.
  void _dismiss() {
    if (!isActive) return;
    if (isCurrent) {
      navigator!.pop();
    } else {
      navigator!.removeRoute(this);
    }
  }

  @override
  void dispose() {
    _anchorRect.dispose();
    super.dispose();
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final MediaQueryData mediaQuery = MediaQuery.of(context);
    return capturedThemes.wrap(
      _AnchorTracker(
        route: this,
        narrow: closeWhenNarrow && mediaQuery.size.width < _kSheetBreakpoint,
        child: Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          label: semanticsLabel,
          child: CustomSingleChildLayout(
            delegate: _AnchoredPanelLayout(
              anchorRect: _anchorRect,
              placement: placement,
              textDirection: Directionality.of(context),
              padding: mediaQuery.padding + mediaQuery.viewInsets,
            ),
            child: _FilterPresentation(
              child: StatefulBuilder(builder: builder),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: child,
    );
  }
}

/// Keeps a [_FilterPanelRoute] next to its anchor.
///
/// After every frame (a window resize, or the page laying out again) it
/// re-reads where the anchor is, so the panel follows it in the next frame.
/// It closes the panel when the anchor is gone or, with [narrow], when the
/// window became too narrow for an anchored panel.
class _AnchorTracker extends StatefulWidget {
  const _AnchorTracker({
    required this.route,
    required this.narrow,
    required this.child,
  });

  final _FilterPanelRoute<dynamic> route;
  final bool narrow;
  final Widget child;

  @override
  State<_AnchorTracker> createState() => _AnchorTrackerState();
}

class _AnchorTrackerState extends State<_AnchorTracker> {
  @override
  void initState() {
    super.initState();
    _scheduleCheck();
  }

  // A post-frame callback doesn't schedule a frame itself, so this costs
  // nothing while nothing on screen changes.
  void _scheduleCheck() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final _FilterPanelRoute<dynamic> route = widget.route;
      if (!route.isActive) return;
      // Leave a closing panel where it is.
      if (route.animation?.status != AnimationStatus.reverse) {
        if (widget.narrow || !route._updateAnchorRect()) {
          route._dismiss();
          return;
        }
      }
      _scheduleCheck();
    }, debugLabel: 'SDGAFilterPanel.anchor');
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Places the panel below the anchor (or above it when there's more room
/// there), lined up with it as [placement] says and kept inside the window.
class _AnchoredPanelLayout extends SingleChildLayoutDelegate {
  _AnchoredPanelLayout({
    required ValueListenable<Rect> anchorRect,
    required this.placement,
    required this.textDirection,
    required this.padding,
  }) : _anchorRect = anchorRect,
       super(relayout: anchorRect);

  final ValueListenable<Rect> _anchorRect;

  Rect get anchorRect => _anchorRect.value;
  final SDGAFilterPlacement placement;
  final TextDirection textDirection;
  final EdgeInsets padding;

  double _spaceBelow(Size size) =>
      size.height -
      padding.bottom -
      _kScreenMargin -
      (anchorRect.bottom + _kAnchorGap);

  double _spaceAbove() =>
      anchorRect.top - _kAnchorGap - padding.top - _kScreenMargin;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final Size size = constraints.biggest;
    final double width = math.min(
      _kPanelWidth,
      math.max(0.0, size.width - padding.horizontal - _kScreenMargin * 2),
    );
    final double height = math.max(
      0.0,
      math.max(_spaceBelow(size), _spaceAbove()),
    );
    return BoxConstraints.tightFor(width: width).copyWith(maxHeight: height);
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final bool rtl = textDirection == TextDirection.rtl;
    final double x = switch ((placement, rtl)) {
      (SDGAFilterPlacement.center, _) =>
        anchorRect.center.dx - childSize.width / 2,
      (SDGAFilterPlacement.start, false) ||
      (SDGAFilterPlacement.end, true) => anchorRect.left,
      (SDGAFilterPlacement.start, true) ||
      (SDGAFilterPlacement.end, false) => anchorRect.right - childSize.width,
    };
    final double minX = padding.left + _kScreenMargin;
    final double maxX = size.width - padding.right - _kScreenMargin;
    final double clampedX = math.max(minX, math.min(x, maxX - childSize.width));

    final double spaceBelow = _spaceBelow(size);
    final bool below =
        childSize.height <= spaceBelow || spaceBelow >= _spaceAbove();
    final double y = below
        ? anchorRect.bottom + _kAnchorGap
        : anchorRect.top - _kAnchorGap - childSize.height;
    return Offset(clampedX, y);
  }

  @override
  bool shouldRelayout(_AnchoredPanelLayout oldDelegate) =>
      _anchorRect != oldDelegate._anchorRect ||
      placement != oldDelegate.placement ||
      textDirection != oldDelegate.textDirection ||
      padding != oldDelegate.padding;
}
