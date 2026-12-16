import 'dart:async';

// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// The layout of an [SDGACarousel] (the Figma "Style" property).
enum SDGACarouselStyle {
  /// The slides with a page indicator below them, inside 32px vertical and
  /// 24px horizontal padding. This is the default.
  dots,

  /// The slides between a previous and a next [SDGACarouselArrow], 44px
  /// away, inside 32px vertical and 24px horizontal padding. No indicator.
  arrows,

  /// The slides with a compact page indicator below them (4px vertical
  /// padding around the dots) and no outer padding, for placing a carousel
  /// inside a card or other container.
  dotsOnly,
}

const Duration _kDefaultAutoPlayInterval = Duration(seconds: 5);
const Duration _kDefaultAnimationDuration = Duration(milliseconds: 300);

/// A horizontally swipeable set of slides with a page indicator or arrows
/// (Figma "Carousel").
///
/// The slides are a [PageView], so swiping, page snapping, scroll physics,
/// right-to-left layout and the page semantics work as they do there. Like
/// [PageView], the default constructor takes a list of [children] and
/// [SDGACarousel.builder] builds slides on demand.
///
/// ```dart
/// SDGACarousel.builder(
///   height: 200,
///   itemCount: banners.length,
///   itemBuilder: (context, index) => BannerCard(banners[index]),
///   onPageChanged: (index) => debugPrint('Slide $index'),
/// )
/// ```
///
/// ## Height
///
/// A horizontal [PageView] needs a bounded height. Pass [height] for the
/// slide area, or leave it null and give the carousel a bounded height from
/// its parent (for example an [Expanded]); the slides then fill what's left
/// after the indicator and padding.
///
/// ## Navigation
///
/// * Swipe, as with [PageView].
/// * The arrows of [SDGACarouselStyle.arrows]. They're disabled at the first
///   and last slide unless [loop] is true.
/// * The dots of [SDGACarouselStyle.dots] and [SDGACarouselStyle.dotsOnly].
/// * The left and right arrow keys while the carousel itself or one of its
///   arrows has focus, following the text direction: in Arabic the left
///   arrow key goes to the next slide. The carousel itself is a focus stop,
///   so a keyboard user can reach it even without arrows. While focus is on
///   something inside a slide, such as a text field, the keys are left to
///   it, and at the first or last slide of a carousel that doesn't [loop]
///   they're left to the app (for example for directional focus traversal).
///
/// ## Auto-play
///
/// With [autoPlay], the carousel moves to the next slide every
/// [autoPlayInterval], and from the last slide back to the first. It pauses
/// while a pointer is down on the slides, while the user drags, while the
/// mouse is over the carousel, while focus is inside it and while tickers are
/// disabled by a [TickerMode] (for example while another route covers it),
/// and starts the interval again afterwards and after every page change.
/// It's off when [MediaQueryData.disableAnimations] is set. Content that moves by itself
/// can be hard to follow, so keep it off unless the slides are decorative or
/// the app offers a way to stop it.
///
/// ## Accessibility
///
/// The slide area is labelled with the current position, "Slide 2 of 5"
/// ("الشريحة 2 من 5" in Arabic) by default (see [semanticLabelBuilder]). The label is a live region, so
/// screen readers announce manual page changes; while auto-play runs (and
/// isn't paused by focus, hover or a touch) it isn't, so the carousel doesn't
/// interrupt the user every few seconds.
/// The arrows are buttons labelled "Previous page" / "Next page" and the
/// dots are buttons labelled with the same text as the slide area.
///
/// Page changes animate over [animationDuration], or jump when
/// [MediaQueryData.disableAnimations] is set.
///
/// See also:
///
///  * [SDGACarouselIndicator] and [SDGACarouselArrow], the parts this
///    widget is made of, for building a custom layout around a [PageView].
class SDGACarousel extends StatefulWidget {
  /// Creates a carousel from a list of slides.
  const SDGACarousel({
    super.key,
    required List<Widget> this.children,
    this.height,
    this.style = SDGACarouselStyle.dots,
    this.controller,
    this.onPageChanged,
    this.physics,
    this.loop = false,
    this.autoPlay = false,
    this.autoPlayInterval = _kDefaultAutoPlayInterval,
    this.animationDuration = _kDefaultAnimationDuration,
    this.animationCurve = Curves.easeInOut,
    this.padding,
    this.arrowStyle = SDGACarouselArrowStyle.primary,
    this.arrowSize = SDGAWidgetSize.large,
    this.indicatorSize = SDGAWidgetSize.medium,
    this.semanticLabelBuilder,
    this.previousSemanticLabel,
    this.nextSemanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.clipBehavior = Clip.hardEdge,
  }) : itemBuilder = null,
       _itemCount = null;

  /// Creates a carousel whose slides are built on demand.
  const SDGACarousel.builder({
    super.key,
    required int itemCount,
    required IndexedWidgetBuilder this.itemBuilder,
    this.height,
    this.style = SDGACarouselStyle.dots,
    this.controller,
    this.onPageChanged,
    this.physics,
    this.loop = false,
    this.autoPlay = false,
    this.autoPlayInterval = _kDefaultAutoPlayInterval,
    this.animationDuration = _kDefaultAnimationDuration,
    this.animationCurve = Curves.easeInOut,
    this.padding,
    this.arrowStyle = SDGACarouselArrowStyle.primary,
    this.arrowSize = SDGAWidgetSize.large,
    this.indicatorSize = SDGAWidgetSize.medium,
    this.semanticLabelBuilder,
    this.previousSemanticLabel,
    this.nextSemanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.clipBehavior = Clip.hardEdge,
  }) : assert(itemCount >= 0),
       children = null,
       _itemCount = itemCount;

  /// The slides, for the default constructor.
  final List<Widget>? children;

  /// Builds the slide at an index, for [SDGACarousel.builder].
  final IndexedWidgetBuilder? itemBuilder;

  final int? _itemCount;

  /// The number of slides.
  int get itemCount => _itemCount ?? children!.length;

  /// The height of the slide area, without the indicator and padding.
  ///
  /// When null, the slide area takes the height left by the parent's
  /// constraints, which must then be bounded.
  final double? height;

  /// The layout: dots (the default), arrows or dots only.
  final SDGACarouselStyle style;

  /// Controls the underlying [PageView].
  ///
  /// Use it to read the page, move between pages or set
  /// [PageController.viewportFraction] to let the neighbouring slides peek
  /// in. When null, the carousel creates one starting at the first slide.
  final PageController? controller;

  /// Called with the new index whenever the slide in the middle of the
  /// viewport changes, as [PageView.onPageChanged].
  final ValueChanged<int>? onPageChanged;

  /// How the slides respond to drags, as [PageView.physics].
  final ScrollPhysics? physics;

  /// Whether the arrows and arrow keys wrap around from the last slide to the
  /// first and back. Auto-play always wraps to the first slide.
  ///
  /// The slides don't scroll endlessly: the wrap animates back across the
  /// slides, and swiping stops at either end.
  final bool loop;

  /// Whether to move to the next slide every [autoPlayInterval].
  ///
  /// Off by default, and always off when [MediaQueryData.disableAnimations]
  /// is set. See the class documentation for when it pauses.
  final bool autoPlay;

  /// How long each slide stays before auto-play moves on. Defaults to 5
  /// seconds.
  final Duration autoPlayInterval;

  /// How long the arrows, dots, keys and auto-play take to move between
  /// slides. Defaults to 300ms.
  final Duration animationDuration;

  /// The curve of the page change animation.
  final Curve animationCurve;

  /// The space around the carousel.
  ///
  /// Defaults to Figma's 32px vertical and 24px horizontal padding for
  /// [SDGACarouselStyle.dots] and [SDGACarouselStyle.arrows], and none for
  /// [SDGACarouselStyle.dotsOnly].
  final EdgeInsetsGeometry? padding;

  /// The style of the arrows of [SDGACarouselStyle.arrows].
  final SDGACarouselArrowStyle arrowStyle;

  /// The size of the arrows of [SDGACarouselStyle.arrows]. Defaults to large
  /// (48px), as in Figma.
  final SDGAWidgetSize arrowSize;

  /// The dot size of the indicator. Defaults to medium (12px), as in Figma.
  final SDGAWidgetSize indicatorSize;

  /// Builds the accessibility label of the slide area and of each dot from
  /// a zero-based index and [itemCount].
  ///
  /// Defaults to [SDGALocalizations.carouselSlideLabel]: "Slide 2 of 5", or
  /// "الشريحة 2 من 5" when the app's locale is Arabic.
  final SDGACarouselLabelBuilder? semanticLabelBuilder;

  /// The accessibility label of the previous arrow. Defaults to
  /// [SDGALocalizations.carouselPreviousButtonLabel] ("Previous page", or
  /// "الصفحة السابقة" in Arabic).
  final String? previousSemanticLabel;

  /// The accessibility label of the next arrow. Defaults to
  /// [SDGALocalizations.carouselNextButtonLabel] ("Next page", or
  /// "الصفحة التالية" in Arabic).
  final String? nextSemanticLabel;

  /// The focus node of the carousel, which handles the arrow keys.
  final FocusNode? focusNode;

  /// {@macro flutter.widgets.Focus.autofocus}
  final bool autofocus;

  /// How to clip the slides, as [PageView.clipBehavior].
  final Clip clipBehavior;

  static SDGACarouselLabelBuilder _defaultLabel(BuildContext context) {
    final SDGALocalizations localizations = SDGALocalizations.of(context);
    return (index, count) => localizations.carouselSlideLabel(index + 1, count);
  }

  @override
  State<SDGACarousel> createState() => _SDGACarouselState();
}

class _SDGACarouselState extends State<SDGACarousel> {
  PageController? _ownController;
  FocusNode? _ownFocusNode;
  Timer? _autoPlayTimer;
  int _index = 0;
  bool? _wasAutoPlayActive;

  // Auto-play pause reasons.
  int _pointersDown = 0;
  bool _dragging = false;
  bool _hovering = false;
  bool _hasFocus = false;

  PageController get _controller => widget.controller ?? _ownController!;
  FocusNode get _focusNode => widget.focusNode ?? _ownFocusNode!;

  int get _count => widget.itemCount;

  bool get _autoPlayActive =>
      widget.autoPlay && _count > 1 && !MediaQuery.disableAnimationsOf(context);

  // Separate from [_autoPlayActive] so the live region doesn't flip while
  // the carousel is covered by another route.
  bool get _autoPlayRunning =>
      _autoPlayActive && TickerMode.valuesOf(context).enabled;

  bool get _paused => _pointersDown > 0 || _dragging || _hovering || _hasFocus;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) _ownController = PageController();
    if (widget.focusNode == null) _ownFocusNode = FocusNode();
    _index = _initialIndex();
    _focusNode.addListener(_handleFocusNodeChange);
  }

  int _initialIndex() {
    final controller = _controller;
    final int page = controller.hasClients && controller.position.haveDimensions
        ? (controller.page ?? controller.initialPage.toDouble()).round()
        : controller.initialPage;
    return _clampIndex(page);
  }

  int _clampIndex(int index) => _count == 0 ? 0 : index.clamp(0, _count - 1);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Only react when reduced motion or the ticker mode is switched (a route
    // covering the carousel disables tickers); other dependency changes
    // mustn't restart the interval.
    final bool active = _autoPlayRunning;
    if (active != _wasAutoPlayActive) {
      _wasAutoPlayActive = active;
      _restartAutoPlay();
    }
  }

  @override
  void didUpdateWidget(SDGACarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      if (oldWidget.controller == null) {
        _ownController!.dispose();
        _ownController = null;
      }
      if (widget.controller == null) _ownController = PageController();
      // The PageView's Scrollable hands the old position (and its pixels) to
      // the new controller, so the page doesn't change with the controller:
      // keep _index, then resync once the new position is attached in case
      // it lands elsewhere (for example with another viewportFraction).
      WidgetsBinding.instance.addPostFrameCallback((_) => _syncIndex());
    }
    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _ownFocusNode)?.removeListener(
        _handleFocusNodeChange,
      );
      if (oldWidget.focusNode == null) {
        _ownFocusNode?.dispose();
        _ownFocusNode = null;
      }
      if (widget.focusNode == null) _ownFocusNode = FocusNode();
      _focusNode.addListener(_handleFocusNodeChange);
      // Focus doesn't report a node swap, so update the pause state here.
      _setPaused(() => _hasFocus = _focusNode.hasFocus);
    }
    _index = _clampIndex(_index);
    if (widget.autoPlay != oldWidget.autoPlay ||
        widget.autoPlayInterval != oldWidget.autoPlayInterval ||
        widget.itemCount != oldWidget.itemCount) {
      _restartAutoPlay();
    }
  }

  void _syncIndex() {
    if (!mounted) return;
    final controller = _controller;
    if (!controller.hasClients || !controller.position.haveDimensions) return;
    final int index = _clampIndex((controller.page ?? 0).round());
    if (index != _index) setState(() => _index = index);
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _focusNode.removeListener(_handleFocusNodeChange);
    _ownFocusNode?.dispose();
    _ownController?.dispose();
    super.dispose();
  }

  // Auto-play

  void _restartAutoPlay() {
    _autoPlayTimer?.cancel();
    _autoPlayTimer = null;
    _wasAutoPlayActive = _autoPlayRunning;
    if (!_wasAutoPlayActive! || _paused) return;
    _autoPlayTimer = Timer(widget.autoPlayInterval, _handleAutoPlayTick);
  }

  void _handleAutoPlayTick() {
    _autoPlayTimer = null;
    if (!mounted || !_autoPlayRunning || _paused) return;
    _goTo(_index + 1 >= _count ? 0 : _index + 1);
    // Normally the page change restarts the timer; restart it here too in
    // case the controller isn't attached and no page change happens.
    _restartAutoPlay();
  }

  void _setPaused(VoidCallback update) {
    final bool wasPaused = _paused;
    update();
    if (wasPaused != _paused) _restartAutoPlay();
  }

  void _releasePointer() {
    if (_pointersDown > 0) _pointersDown--;
  }

  void _handleFocusNodeChange() {
    // Rebuild for the focus ring of the carousel itself.
    if (mounted) setState(() {});
  }

  // Navigation

  void _goTo(int page) {
    if (!_controller.hasClients || _count == 0) return;
    final int target = _clampIndex(page);
    if (MediaQuery.disableAnimationsOf(context) ||
        widget.animationDuration == Duration.zero) {
      _controller.jumpToPage(target);
    } else {
      _controller.animateToPage(
        target,
        duration: widget.animationDuration,
        curve: widget.animationCurve,
      );
    }
  }

  bool get _hasPrevious => _count > 1 && (widget.loop || _index > 0);
  bool get _hasNext => _count > 1 && (widget.loop || _index < _count - 1);

  void _previous() => _goTo(_index == 0 ? _count - 1 : _index - 1);
  void _next() => _goTo(_index >= _count - 1 ? 0 : _index + 1);

  void _handlePageChanged(int index) {
    setState(() => _index = _clampIndex(index));
    widget.onPageChanged?.call(index);
    _restartAutoPlay();
  }

  // Handles the arrow keys for the carousel's own focus node only: a key
  // that bubbles up from a slide's content (a text field moving its caret)
  // isn't the carousel's.
  KeyEventResult _handleCarouselKeyEvent(FocusNode node, KeyEvent event) {
    if (!node.hasPrimaryFocus) return KeyEventResult.ignored;
    return _handleKeyEvent(node, event);
  }

  // Also the handler of the Focus around each arrow, so the keys keep
  // working once focus moves onto an arrow.
  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final bool? forward = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowRight => !rtl,
      LogicalKeyboardKey.arrowLeft => rtl,
      _ => null,
    };
    if (forward == null) return KeyEventResult.ignored;
    // Nowhere to go: let the app use the key (directional focus traversal).
    if (forward ? !_hasNext : !_hasPrevious) return KeyEventResult.ignored;
    forward ? _next() : _previous();
    return KeyEventResult.handled;
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      _setPaused(() => _dragging = true);
    } else if (notification is ScrollEndNotification) {
      _setPaused(() => _dragging = false);
    }
    return false;
  }

  // Build

  EdgeInsetsGeometry get _padding =>
      widget.padding ??
      switch (widget.style) {
        SDGACarouselStyle.dots ||
        SDGACarouselStyle.arrows => const EdgeInsets.symmetric(
          vertical: SDGANumbers.spacing4XL,
          horizontal: SDGANumbers.spacing3XL,
        ),
        SDGACarouselStyle.dotsOnly => EdgeInsets.zero,
      };

  String _label(int index) =>
      (widget.semanticLabelBuilder ?? SDGACarousel._defaultLabel(context))(
        index,
        _count,
      );

  Widget _buildSlides(BuildContext context) {
    final colors = SDGAColorScheme.of(context);
    final itemBuilder =
        widget.itemBuilder ??
        (BuildContext context, int index) => widget.children![index];
    Widget slides = NotificationListener<ScrollNotification>(
      onNotification: _handleScrollNotification,
      child: Listener(
        onPointerDown: (_) => _setPaused(() => _pointersDown++),
        onPointerUp: (_) => _setPaused(_releasePointer),
        onPointerCancel: (_) => _setPaused(_releasePointer),
        child: PageView.builder(
          controller: _controller,
          physics: widget.physics,
          clipBehavior: widget.clipBehavior,
          itemCount: _count,
          itemBuilder: itemBuilder,
          onPageChanged: _handlePageChanged,
        ),
      ),
    );

    slides = Semantics(
      container: true,
      liveRegion: !_autoPlayActive || _paused,
      label: _count == 0 ? null : _label(_index),
      child: slides,
    );

    // Always wrapped, so showing the ring doesn't change the tree shape and
    // recreate the PageView (which would reset its scroll position).
    slides = DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: _focusNode.hasPrimaryFocus
          ? BoxDecoration(
              border: Border.all(color: colors.borders.black, width: 2),
              borderRadius: const BorderRadius.all(
                Radius.circular(SDGANumbers.radiusSmall),
              ),
            )
          : const BoxDecoration(),
      child: slides,
    );

    // A PageView can't answer intrinsic size queries, which an IntrinsicHeight
    // or a SliverFillRemaining(hasScrollBody: false) above would send.
    slides = _IntrinsicSizeBarrier(height: widget.height, child: slides);
    if (widget.height != null) {
      return SizedBox(height: widget.height, child: slides);
    }
    return Expanded(child: slides);
  }

  Widget _buildArrow(SDGACarouselArrowDirection direction) {
    final bool previous = direction == SDGACarouselArrowDirection.previous;
    // A handler for the arrow keys while the arrow has focus; not a focus
    // stop itself.
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _handleKeyEvent,
      child: SDGACarouselArrow(
        direction: direction,
        style: widget.arrowStyle,
        size: widget.arrowSize,
        semanticLabel: previous
            ? widget.previousSemanticLabel
            : widget.nextSemanticLabel,
        onPressed: previous
            ? (_hasPrevious ? _previous : null)
            : (_hasNext ? _next : null),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool boundedSlides = widget.height != null;
    final Widget slides = _buildSlides(context);
    Widget content;
    switch (widget.style) {
      case SDGACarouselStyle.arrows:
        content = Row(
          children: [
            _buildArrow(SDGACarouselArrowDirection.previous),
            const SizedBox(width: 44),
            if (boundedSlides) Expanded(child: slides) else slides,
            const SizedBox(width: 44),
            _buildArrow(SDGACarouselArrowDirection.next),
          ],
        );
        if (!boundedSlides) content = Expanded(child: content);
        content = Column(
          mainAxisSize: boundedSlides ? MainAxisSize.min : MainAxisSize.max,
          children: [content],
        );
      case SDGACarouselStyle.dots:
      case SDGACarouselStyle.dotsOnly:
        content = Column(
          mainAxisSize: boundedSlides ? MainAxisSize.min : MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            slides,
            const SizedBox(height: SDGANumbers.spacing3XL),
            Center(
              child: SDGACarouselIndicator(
                count: _count,
                currentIndex: _index,
                size: widget.indicatorSize,
                padding: widget.style == SDGACarouselStyle.dots
                    ? const EdgeInsets.all(SDGANumbers.spacingLG)
                    : const EdgeInsets.symmetric(
                        vertical: SDGANumbers.spacingXS,
                        horizontal: SDGANumbers.spacingLG,
                      ),
                semanticLabelBuilder:
                    widget.semanticLabelBuilder ??
                    SDGACarousel._defaultLabel(context),
                onDotPressed: _count > 1 ? _goTo : null,
              ),
            ),
          ],
        );
    }

    return Focus(
      focusNode: _focusNode,
      autofocus: widget.autofocus,
      onKeyEvent: _handleCarouselKeyEvent,
      onFocusChange: (focused) => _setPaused(() => _hasFocus = focused),
      child: MouseRegion(
        onEnter: (_) => _setPaused(() => _hovering = true),
        onExit: (_) => _setPaused(() => _hovering = false),
        child: Padding(padding: _padding, child: content),
      ),
    );
  }
}

/// Answers intrinsic size queries without asking its child, a [PageView]
/// whose viewport can't: the width is 0 and the height is [height] (or 0).
class _IntrinsicSizeBarrier extends SingleChildRenderObjectWidget {
  const _IntrinsicSizeBarrier({required this.height, required super.child});

  final double? height;

  @override
  _RenderIntrinsicSizeBarrier createRenderObject(BuildContext context) =>
      _RenderIntrinsicSizeBarrier(height);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderIntrinsicSizeBarrier renderObject,
  ) {
    renderObject.height = height;
  }
}

class _RenderIntrinsicSizeBarrier extends RenderProxyBox {
  _RenderIntrinsicSizeBarrier(this._height);

  double? _height;
  set height(double? value) {
    if (value == _height) return;
    _height = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMaxIntrinsicWidth(double height) => 0;

  @override
  double computeMinIntrinsicHeight(double width) => _height ?? 0;

  @override
  double computeMaxIntrinsicHeight(double width) => _height ?? 0;
}
