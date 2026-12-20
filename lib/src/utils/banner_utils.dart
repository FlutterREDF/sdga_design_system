import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import 'root_overlay.dart';

/// Why a banner shown with [showSDGABanner] closed.
enum SDGABannerClosedReason {
  /// The user pressed the banner's close button, or used the screen reader's
  /// dismiss action.
  dismiss,

  /// The user swiped the banner away.
  swipe,

  /// The banner's duration elapsed.
  timeout,

  /// The app closed the banner with [SDGABannerController.close], or its
  /// overlay went away.
  hide,
}

/// Controls a banner shown with [showSDGABanner].
///
/// Use [close] to close the banner early (or to drop it from the queue if it
/// isn't showing yet), and [closed] to wait until it has closed.
class SDGABannerController {
  SDGABannerController._(this._queue, this._request);

  final _SDGABannerQueue _queue;
  final _SDGABannerRequest _request;
  final Completer<SDGABannerClosedReason> _completer =
      Completer<SDGABannerClosedReason>();
  _SDGABannerHostState? _host;

  /// Completes with the reason the banner closed, once its exit animation
  /// has finished and it's gone from the screen.
  Future<SDGABannerClosedReason> get closed => _completer.future;

  /// Whether the banner is on the screen (including its enter and exit
  /// animations).
  ///
  /// False while the banner waits in the queue and after it has closed.
  bool get isShowing => _host != null && !_completer.isCompleted;

  /// Closes the banner with [SDGABannerClosedReason.hide].
  ///
  /// A banner that is still waiting in the queue is removed from it without
  /// ever being shown. Does nothing if the banner has already closed.
  void close() => _queue.close(this, SDGABannerClosedReason.hide);

  void _complete(SDGABannerClosedReason reason) {
    if (!_completer.isCompleted) _completer.complete(reason);
  }
}

/// Shows [banner] over the top of the screen and returns a controller for it.
///
/// The banner spans the width of the screen, just below the status bar (the
/// top of the safe area), and slides down over whatever is there, usually
/// the app bar. Use it for short-lived, page-level messages; to keep a
/// message on a page, put an [SDGABanner] in the page's layout instead.
///
/// The banner is placed in the root [Overlay] (the one of the app's root
/// [Navigator]), so it stays on the screen across route changes and above
/// dialogs. Taps outside it go through to the app.
///
/// **One at a time.** Banners are queued: while one is showing, newer ones
/// wait and show, in order, after it closes. Close a banner early with
/// [SDGABannerController.close]. Banners and toasts
/// ([showSDGANotificationToast]) have separate queues.
///
/// **Timing.** The banner closes by itself after [duration], which defaults
/// to 5 seconds, or 10 seconds when the banner has a link or a button
/// ([SDGABanner.linkChild], [SDGABanner.buttonChild]). Its bottom line counts
/// down: it shrinks towards the start edge and is gone when the banner
/// closes. Set [showCountdown] to false to keep the line full instead.
///
/// The countdown pauses while the pointer is over the banner or the keyboard
/// focus is in it: the line fills up again, and the countdown starts again
/// from the full [duration] when the pointer or the focus leaves. Set
/// [persistent] to keep the banner until it is closed. The banner never
/// closes by itself while [MediaQueryData.accessibleNavigation] is true (a
/// screen reader is on).
///
/// **Dismissing.** The banner always shows its close button: pressing it
/// calls [SDGABanner.onDismissPressed] (if any) and closes the banner. It can
/// also be swiped up, and closed through the screen reader's dismiss action.
/// Pressing the link or the button doesn't close the banner; close it from
/// their callbacks when needed, as with [showSDGANotificationToast].
///
/// **Accessibility.** The banner is a live region, so screen readers announce
/// it once when it appears, without moving the focus to it. Its link, button
/// and close button join the keyboard focus order of the screen that has the
/// focus.
///
/// **Motion.** The banner slides down from the top edge, and back up when it
/// closes. With [MediaQueryData.disableAnimations] it appears and disappears
/// at once, and the bottom line stays full.
///
/// **Context.** [context] can be any context below the app's [Navigator],
/// or the context of the [Navigator] itself (`navigatorKey.currentContext`).
/// The banner uses the themes (including the SDGA theme) and the
/// [Directionality] of [context]. It throws a [FlutterError] when [context]
/// is above the [Navigator] and so has no [Overlay], e.g. the context of a
/// widget in [MaterialApp.builder]. An app-wide host there (one that listens
/// to an event bus) uses an [SDGAMessenger] ([SDGAMessengerState.showBanner])
/// or gives the [MaterialApp] a `navigatorKey` and passes
/// `navigatorKey.currentContext!`, as shown for [showSDGANotificationToast].
///
/// ```dart
/// final SDGABannerController controller = showSDGABanner(
///   context: context,
///   banner: const SDGABanner(
///     type: SDGAAlertType.info,
///     title: 'Important:',
///     content: 'The service will be unavailable tonight from 1 to 3 AM.',
///   ),
/// );
/// final SDGABannerClosedReason reason = await controller.closed;
/// ```
SDGABannerController showSDGABanner({
  required BuildContext context,
  required SDGABanner banner,
  Duration? duration,
  bool persistent = false,
  bool showCountdown = true,
}) {
  final (OverlayState overlay, BuildContext? themesTo) = sdgaRootOverlayOf(
    context,
    function: 'showSDGABanner',
    shows: 'the banner',
  );
  final _SDGABannerQueue queue = _SDGABannerQueue._of(overlay);
  final bool hasActions =
      banner.linkChild != null || banner.buttonChild != null;
  final controller = SDGABannerController._(
    queue,
    _SDGABannerRequest(
      banner: banner,
      duration: persistent
          ? null
          : duration ?? (hasActions ? _kActionsDuration : _kDuration),
      showCountdown: showCountdown,
      themes: InheritedTheme.capture(from: context, to: themesTo),
      // InheritedTheme.capture doesn't carry the Directionality, and the
      // root overlay's may differ from the one of context.
      textDirection: Directionality.maybeOf(context),
    ),
  );
  queue.add(controller);
  return controller;
}

const Duration _kDuration = Duration(seconds: 5);
const Duration _kActionsDuration = Duration(seconds: 10);
const Duration _kEnterDuration = Duration(milliseconds: 250);
const Duration _kExitDuration = Duration(milliseconds: 200);
// How fast the line fills up again when the countdown pauses.
const Duration _kRefillDuration = Duration(milliseconds: 200);

class _SDGABannerRequest {
  const _SDGABannerRequest({
    required this.banner,
    required this.duration,
    required this.showCountdown,
    required this.themes,
    required this.textDirection,
  });

  final SDGABanner banner;
  final Duration? duration;
  final bool showCountdown;
  final CapturedThemes themes;
  final TextDirection? textDirection;
}

/// The banners of one [Overlay]: the one on the screen and the waiting ones.
class _SDGABannerQueue {
  _SDGABannerQueue._(this.overlay);

  static final Expando<_SDGABannerQueue> _queues = Expando<_SDGABannerQueue>(
    'SDGA banner queues',
  );

  static _SDGABannerQueue _of(OverlayState overlay) =>
      _queues[overlay] ??= _SDGABannerQueue._(overlay);

  final OverlayState overlay;
  final List<SDGABannerController> _waiting = [];
  SDGABannerController? _current;
  OverlayEntry? _entry;

  void add(SDGABannerController controller) {
    _waiting.add(controller);
    if (_current == null) _showNext();
  }

  void close(SDGABannerController controller, SDGABannerClosedReason reason) {
    if (controller._completer.isCompleted) return;
    if (controller != _current) {
      _waiting.remove(controller);
      controller._complete(reason);
      return;
    }
    final _SDGABannerHostState? host = controller._host;
    if (host != null) {
      host.close(reason);
    } else {
      // Inserted but not built yet: remove it right away.
      _finish(controller, reason);
    }
  }

  void _showNext() {
    if (_waiting.isEmpty) return;
    if (!overlay.mounted) {
      for (final controller in _waiting) {
        controller._complete(SDGABannerClosedReason.hide);
      }
      _waiting.clear();
      return;
    }
    final SDGABannerController controller = _waiting.removeAt(0);
    _current = controller;
    _entry = OverlayEntry(
      builder: (context) => _SDGABannerHost(controller: controller),
    );
    overlay.insert(_entry!);
  }

  /// Removes [controller]'s banner from the screen and shows the next one.
  void _finish(SDGABannerController controller, SDGABannerClosedReason reason) {
    if (controller != _current) return;
    controller._complete(reason);
    _current = null;
    final OverlayEntry? entry = _entry;
    _entry = null;
    // dispose() waits for the overlay to drop the entry's widget.
    entry?.remove();
    entry?.dispose();
    _showNext();
  }

  /// The banner's widget went away without being closed (e.g. the overlay
  /// was disposed): closes it and every waiting banner with
  /// [SDGABannerClosedReason.hide].
  void _lost(SDGABannerController controller) {
    if (controller != _current) return;
    controller._complete(SDGABannerClosedReason.hide);
    _current = null;
    for (final SDGABannerController waiting in _waiting) {
      waiting._complete(SDGABannerClosedReason.hide);
    }
    _waiting.clear();
    final OverlayEntry? entry = _entry;
    _entry = null;
    entry?.remove();
    entry?.dispose();
  }
}

class _SDGABannerHost extends StatefulWidget {
  const _SDGABannerHost({required this.controller});

  final SDGABannerController controller;

  @override
  State<_SDGABannerHost> createState() => _SDGABannerHostState();
}

class _SDGABannerHostState extends State<_SDGABannerHost>
    with TickerProviderStateMixin {
  late final AnimationController _animation = AnimationController(
    vsync: this,
    duration: _kEnterDuration,
    reverseDuration: _kExitDuration,
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );
  // The bottom line: 1.0 is full, 0.0 is gone (the banner closes).
  late final AnimationController _countdown = AnimationController(
    vsync: this,
    value: 1.0,
  );
  final FocusNode _focusNode = FocusNode(debugLabel: 'SDGA banner');

  Timer? _timer;
  bool _started = false;
  bool _hovered = false;
  bool _focused = false;
  bool _accessibleNavigation = false;
  bool _disableAnimations = false;
  SDGABannerClosedReason? _closing;

  // The focus scope the banner's buttons join, so that they're in the
  // keyboard focus order of the screen that has the focus. Without it, they
  // would be under the navigator's scope, which Tab never leaves a route for.
  FocusScopeNode? _hostScope;

  _SDGABannerRequest get _request => widget.controller._request;

  @override
  void initState() {
    super.initState();
    widget.controller._host = this;
    _hostScope = _focusScopeOf(FocusManager.instance.primaryFocus);
    FocusManager.instance.addListener(_handlePrimaryFocusChange);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _accessibleNavigation = MediaQuery.accessibleNavigationOf(context);
    _disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (!_started) {
      _started = true;
      if (_disableAnimations) {
        _animation.value = 1.0;
      } else {
        _animation.forward();
      }
    }
    _updateTimer();
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_handlePrimaryFocusChange);
    _timer?.cancel();
    if (widget.controller._host == this) widget.controller._host = null;
    widget.controller._queue._lost(widget.controller);
    _curve.dispose();
    _animation.dispose();
    _countdown.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  static FocusScopeNode? _focusScopeOf(FocusNode? node) {
    final FocusScopeNode? scope = node?.nearestScope;
    // The root scope is the banner's natural ancestor anyway.
    if (scope == null || scope == FocusManager.instance.rootScope) return null;
    return scope;
  }

  void _handlePrimaryFocusChange() {
    final FocusNode? primary = FocusManager.instance.primaryFocus;
    // Keep the scope while the focus is in the banner itself.
    if (primary == null || _focusNode.hasFocus) return;
    final FocusScopeNode? scope = _focusScopeOf(primary);
    if (scope != _hostScope && mounted) setState(() => _hostScope = scope);
  }

  void _updateTimer() {
    final Duration? duration = _request.duration;
    final bool run =
        duration != null &&
        _closing == null &&
        !_hovered &&
        !_focused &&
        !_accessibleNavigation;
    if (!run) {
      _timer?.cancel();
      _timer = null;
      // Paused or not counting: the line is full.
      if (_closing == null) _refillLine();
    } else if (_timer == null) {
      _timer = Timer(duration, () {
        _timer = null;
        close(SDGABannerClosedReason.timeout);
      });
      // The line counts down with the timer, from full.
      if (_disableAnimations) {
        _countdown.value = 1.0;
      } else {
        _countdown.value = 1.0;
        _countdown.animateTo(0.0, duration: duration, curve: Curves.linear);
      }
    }
  }

  void _refillLine() {
    if (_countdown.value == 1.0 && !_countdown.isAnimating) return;
    if (_disableAnimations) {
      _countdown.value = 1.0;
    } else {
      _countdown.animateTo(1.0, duration: _kRefillDuration);
    }
  }

  void close(SDGABannerClosedReason reason) {
    if (_closing != null) return;
    _closing = reason;
    _updateTimer();
    // Leave the line as it is while the banner leaves.
    _countdown.stop();
    if (reason == SDGABannerClosedReason.swipe ||
        _disableAnimations ||
        _animation.isDismissed) {
      _finish();
    } else {
      _animation.reverse().whenCompleteOrCancel(_finish);
    }
  }

  void _finish() {
    widget.controller._queue._finish(widget.controller, _closing!);
  }

  void _setHovered(bool value) {
    _hovered = value;
    _updateTimer();
  }

  void _setFocused(bool value) {
    _focused = value;
    _updateTimer();
  }

  @override
  Widget build(BuildContext context) {
    final TextDirection textDirection =
        _request.textDirection ?? Directionality.of(context);
    return Directionality(
      textDirection: textDirection,
      child: _request.themes.wrap(Builder(builder: _buildBanner)),
    );
  }

  Widget _buildBanner(BuildContext context) {
    final SDGABanner source = _request.banner;
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final EdgeInsets padding = MediaQuery.paddingOf(context);

    // Always show the close button, so that a banner can be closed before
    // its timeout (and at all when it's persistent or a screen reader is on).
    final Widget banner = SDGABanner(
      key: source.key,
      type: source.type,
      showIcon: source.showIcon,
      title: source.title,
      titleWidget: source.titleWidget,
      content: source.content,
      contentWidget: source.contentWidget,
      linkChild: source.linkChild,
      buttonChild: source.buttonChild,
      onLinkPressed: source.onLinkPressed,
      onButtonPressed: source.onButtonPressed,
      lineProgress: _request.showCountdown ? _countdown : source.lineProgress,
      onDismissPressed: () {
        source.onDismissPressed?.call();
        close(SDGABannerClosedReason.dismiss);
      },
    );

    // The banner's tint is translucent in dark mode, so it sits on the page
    // background instead of showing the app through. The strip under the
    // status bar gets the same tint.
    Widget result = ColoredBox(
      color: colors.backgrounds.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (padding.top > 0)
            SizedBox(
              height: padding.top,
              child: ColoredBox(color: source.type.color.getLightColor(colors)),
            ),
          Padding(
            padding: EdgeInsets.only(left: padding.left, right: padding.right),
            child: banner,
          ),
        ],
      ),
    );

    result = MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: Focus(
        focusNode: _focusNode,
        parentNode: _hostScope?.context?.mounted == true ? _hostScope : null,
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: _setFocused,
        child: FocusTraversalGroup(
          child: Material(type: MaterialType.transparency, child: result),
        ),
      ),
    );
    result = Dismissible(
      key: ObjectKey(widget.controller),
      direction: DismissDirection.up,
      resizeDuration: null,
      onDismissed: (_) => close(SDGABannerClosedReason.swipe),
      child: result,
    );
    result = SlideTransition(
      position: _curve.drive(
        Tween<Offset>(begin: const Offset(0.0, -1.0), end: Offset.zero),
      ),
      child: result,
    );

    return Align(alignment: Alignment.topCenter, child: result);
  }
}
