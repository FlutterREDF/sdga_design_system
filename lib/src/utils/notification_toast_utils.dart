import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import 'root_overlay.dart';

/// Where [showSDGANotificationToast] places a toast on the screen.
///
/// Start and end follow the ambient [Directionality]: in a right-to-left app,
/// [bottomEnd] is the bottom-left corner.
///
/// In the compact (mobile) layout the toast spans the screen width (minus the
/// margin), so only the vertical part of the position applies there.
enum SDGAToastPosition {
  /// The top start corner.
  topStart(AlignmentDirectional.topStart),

  /// The top edge, centered.
  topCenter(AlignmentDirectional.topCenter),

  /// The top end corner.
  topEnd(AlignmentDirectional.topEnd),

  /// The bottom start corner.
  bottomStart(AlignmentDirectional.bottomStart),

  /// The bottom edge, centered.
  bottomCenter(AlignmentDirectional.bottomCenter),

  /// The bottom end corner.
  bottomEnd(AlignmentDirectional.bottomEnd);

  const SDGAToastPosition(this.alignment);

  /// The alignment of the toast within the screen's safe area.
  final AlignmentDirectional alignment;

  /// Whether the toast sits along the top edge of the screen.
  bool get isTop => alignment.y < 0;
}

/// Why a toast shown with [showSDGANotificationToast] closed.
enum SDGAToastClosedReason {
  /// The user pressed the toast's close button, or used the screen reader's
  /// dismiss action.
  dismiss,

  /// The user swiped the toast away.
  swipe,

  /// The toast's duration elapsed.
  timeout,

  /// The app closed the toast with [SDGANotificationToastController.close],
  /// or its overlay went away.
  hide,
}

/// Controls a toast shown with [showSDGANotificationToast].
///
/// Use [close] to close the toast early (or to drop it from the queue if it
/// isn't showing yet), and [closed] to wait until it has closed.
class SDGANotificationToastController {
  SDGANotificationToastController._(this._queue, this._request);

  final _SDGAToastQueue _queue;
  final _SDGAToastRequest _request;
  final Completer<SDGAToastClosedReason> _completer =
      Completer<SDGAToastClosedReason>();
  _SDGAToastHostState? _host;

  /// Completes with the reason the toast closed, once its exit animation has
  /// finished and it's gone from the screen.
  Future<SDGAToastClosedReason> get closed => _completer.future;

  /// Whether the toast is on the screen (including its enter and exit
  /// animations).
  ///
  /// False while the toast waits in the queue and after it has closed.
  bool get isShowing => _host != null && !_completer.isCompleted;

  /// Closes the toast with [SDGAToastClosedReason.hide].
  ///
  /// A toast that is still waiting in the queue is removed from it without
  /// ever being shown. Does nothing if the toast has already closed.
  void close() => _queue.close(this, SDGAToastClosedReason.hide);

  void _complete(SDGAToastClosedReason reason) {
    if (!_completer.isCompleted) _completer.complete(reason);
  }
}

/// Shows [toast] over the app and returns a controller for it.
///
/// The toast is placed in the root [Overlay] (the one of the app's root
/// [Navigator]), so it stays on the screen across route changes and above
/// dialogs. It never blocks the rest of the app: taps outside it go through.
///
/// **One at a time.** Like [ScaffoldMessenger.showSnackBar], toasts are
/// queued: while one is showing, newer ones wait and show, in order, after it
/// closes. Close a toast early with [SDGANotificationToastController.close].
///
/// **Placement.** [position] defaults to [SDGAToastPosition.bottomCenter] in
/// the compact (mobile) layout, where the toast spans the screen width, and to
/// [SDGAToastPosition.bottomEnd] otherwise, where it is at most 484 pixels
/// wide (the DGA desktop toast). The layout follows [SDGANotificationToast.compact],
/// which by default depends on the screen width (see
/// [SDGANotificationToast.compactBreakpoint]). The toast keeps [margin]
/// (16 pixels in the compact layout, 24 otherwise) from the edges of the
/// safe area, and stays above the on-screen keyboard. Increase the bottom
/// [margin] to keep it clear of a bottom navigation bar.
///
/// **Timing.** The toast closes by itself after [duration], which defaults to
/// 5 seconds, or 10 seconds when the toast has [SDGANotificationToast.actions].
/// The countdown pauses while the pointer is over the toast or the keyboard
/// focus is in it, and starts again from the full [duration] when it leaves.
/// Set [persistent] to keep the toast until it is closed. Like a
/// [SnackBar], the toast never closes by itself while
/// [MediaQueryData.accessibleNavigation] is true (a screen reader is on).
///
/// **Dismissing.** The toast always shows its close button: pressing it calls
/// [SDGANotificationToast.onDismissPressed] (if any) and closes the toast. It
/// can also be swiped away towards [dismissDirection] (by default towards the
/// nearest screen edge: down for bottom positions, up for top ones), and
/// closed through the screen reader's dismiss action.
///
/// **Actions.** Pressing an action doesn't close the toast. Close it from the
/// action's callback when needed:
///
/// ```dart
/// late final SDGANotificationToastController controller;
/// controller = showSDGANotificationToast(
///   context: context,
///   toast: SDGANotificationToast(
///     type: SDGAAlertType.success,
///     icon: const Icon(SDGAIconsStroke.checkmarkCircle02),
///     title: const Text('File deleted'),
///     actions: [
///       SDGAButton(
///         style: SDGAButtonStyle.subtle,
///         size: SDGAWidgetSize.small,
///         onPressed: () {
///           restoreFile();
///           controller.close();
///         },
///         child: const Text('Undo'),
///       ),
///     ],
///   ),
/// );
/// final SDGAToastClosedReason reason = await controller.closed;
/// ```
///
/// **Accessibility.** The toast is a live region, so screen readers announce
/// it once when it appears, without moving the focus to it. Its close button
/// and actions join the keyboard focus order of the screen that has the focus
/// (in reading order, so usually after the page's content).
///
/// **Motion.** The toast slides in from, and out to, its edge while fading.
/// With [MediaQueryData.disableAnimations] it appears and disappears at once.
///
/// **Context.** [context] can be any context below the app's [Navigator],
/// e.g. the context of a page or a button under a [MaterialApp], or the
/// context of the [Navigator] itself (`navigatorKey.currentContext`). The
/// toast uses the themes (including the SDGA theme) of [context]. It throws a
/// [FlutterError] when [context] is above the [Navigator] and so has no
/// [Overlay], e.g. the context of a widget in [MaterialApp.builder] or of the
/// widget that builds the [MaterialApp] itself.
///
/// **An app-wide host.** To show toasts from a widget above the [Navigator],
/// such as a host in [MaterialApp.builder] that listens to an event bus, or
/// from code without a context, put an [SDGAMessenger] in
/// [MaterialApp.builder] and call [SDGAMessengerState.showNotificationToast]
/// through a `GlobalKey<SDGAMessengerState>`, or pass a context below the
/// messenger. Without a messenger, give the [MaterialApp] a `navigatorKey`
/// and pass its `currentContext`. Either way the toasts stay on the screen
/// across route changes:
///
/// ```dart
/// final navigatorKey = GlobalKey<NavigatorState>();
///
/// MaterialApp(
///   navigatorKey: navigatorKey,
///   builder: (context, child) =>
///       ToastHost(navigatorKey: navigatorKey, child: child!),
///   // ...
/// );
///
/// // In the host's State, listening to the app's messages:
/// void _show(AppMessage message) {
///   final BuildContext? context = widget.navigatorKey.currentContext;
///   if (context == null) return; // The Navigator isn't built yet.
///   showSDGANotificationToast(
///     context: context,
///     toast: SDGANotificationToast(
///       type: message.type,
///       icon: Icon(message.icon),
///       title: Text(message.title),
///     ),
///   );
/// }
/// ```
SDGANotificationToastController showSDGANotificationToast({
  required BuildContext context,
  required SDGANotificationToast toast,
  Duration? duration,
  bool persistent = false,
  SDGAToastPosition? position,
  EdgeInsetsGeometry? margin,
  DismissDirection? dismissDirection,
}) {
  final (OverlayState overlay, BuildContext? themesTo) = sdgaRootOverlayOf(
    context,
    function: 'showSDGANotificationToast',
    shows: 'the toast',
  );
  final _SDGAToastQueue queue = _SDGAToastQueue._of(overlay);
  final bool hasActions = toast.actions?.isNotEmpty ?? false;
  final controller = SDGANotificationToastController._(
    queue,
    _SDGAToastRequest(
      toast: toast,
      duration: persistent
          ? null
          : duration ?? (hasActions ? _kActionsDuration : _kDuration),
      position: position,
      margin: margin,
      dismissDirection: dismissDirection,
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

// Figma: the desktop toast is 484 pixels wide; the mobile one is 343 pixels
// wide on a 375 pixel screen (16 pixels on each side).
const double _kDesktopMaxWidth = 484.0;
const double _kCompactMargin = SDGANumbers.spacingXL;
const double _kDesktopMargin = SDGANumbers.spacing3XL;

class _SDGAToastRequest {
  const _SDGAToastRequest({
    required this.toast,
    required this.duration,
    required this.position,
    required this.margin,
    required this.dismissDirection,
    required this.themes,
    required this.textDirection,
  });

  final SDGANotificationToast toast;
  final Duration? duration;
  final SDGAToastPosition? position;
  final EdgeInsetsGeometry? margin;
  final DismissDirection? dismissDirection;
  final CapturedThemes themes;
  final TextDirection? textDirection;
}

/// The toasts of one [Overlay]: the one on the screen and the waiting ones.
class _SDGAToastQueue {
  _SDGAToastQueue._(this.overlay);

  static final Expando<_SDGAToastQueue> _queues = Expando<_SDGAToastQueue>(
    'SDGA toast queues',
  );

  static _SDGAToastQueue _of(OverlayState overlay) =>
      _queues[overlay] ??= _SDGAToastQueue._(overlay);

  final OverlayState overlay;
  final List<SDGANotificationToastController> _waiting = [];
  SDGANotificationToastController? _current;
  OverlayEntry? _entry;

  void add(SDGANotificationToastController controller) {
    _waiting.add(controller);
    if (_current == null) _showNext();
  }

  void close(
    SDGANotificationToastController controller,
    SDGAToastClosedReason reason,
  ) {
    if (controller._completer.isCompleted) return;
    if (controller != _current) {
      _waiting.remove(controller);
      controller._complete(reason);
      return;
    }
    final _SDGAToastHostState? host = controller._host;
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
        controller._complete(SDGAToastClosedReason.hide);
      }
      _waiting.clear();
      return;
    }
    final SDGANotificationToastController controller = _waiting.removeAt(0);
    _current = controller;
    _entry = OverlayEntry(
      builder: (context) => _SDGAToastHost(controller: controller),
    );
    overlay.insert(_entry!);
  }

  /// Removes [controller]'s toast from the screen and shows the next one.
  void _finish(
    SDGANotificationToastController controller,
    SDGAToastClosedReason reason,
  ) {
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

  /// The toast's widget went away without being closed (e.g. the overlay
  /// was disposed): closes it and every waiting toast with
  /// [SDGAToastClosedReason.hide].
  void _lost(SDGANotificationToastController controller) {
    if (controller != _current) return;
    controller._complete(SDGAToastClosedReason.hide);
    _current = null;
    for (final SDGANotificationToastController waiting in _waiting) {
      waiting._complete(SDGAToastClosedReason.hide);
    }
    _waiting.clear();
    final OverlayEntry? entry = _entry;
    _entry = null;
    // remove() does nothing more than forget the overlay once it's gone, and
    // dispose() waits for the overlay to drop the entry's widget.
    entry?.remove();
    entry?.dispose();
  }
}

class _SDGAToastHost extends StatefulWidget {
  const _SDGAToastHost({required this.controller});

  final SDGANotificationToastController controller;

  @override
  State<_SDGAToastHost> createState() => _SDGAToastHostState();
}

class _SDGAToastHostState extends State<_SDGAToastHost>
    with SingleTickerProviderStateMixin {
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
  final FocusNode _focusNode = FocusNode(debugLabel: 'SDGA toast');

  Timer? _timer;
  bool _started = false;
  bool _hovered = false;
  bool _focused = false;
  bool _accessibleNavigation = false;
  bool _disableAnimations = false;
  SDGAToastClosedReason? _closing;

  // The focus scope the toast's buttons join, so that they're in the
  // keyboard focus order of the screen that has the focus. Without it, they
  // would be under the navigator's scope, which Tab never leaves a route for.
  FocusScopeNode? _hostScope;

  _SDGAToastRequest get _request => widget.controller._request;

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
    _focusNode.dispose();
    super.dispose();
  }

  static FocusScopeNode? _focusScopeOf(FocusNode? node) {
    final FocusScopeNode? scope = node?.nearestScope;
    // The root scope is the toast's natural ancestor anyway.
    if (scope == null || scope == FocusManager.instance.rootScope) return null;
    return scope;
  }

  void _handlePrimaryFocusChange() {
    final FocusNode? primary = FocusManager.instance.primaryFocus;
    // Keep the scope while the focus is in the toast itself.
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
    } else {
      _timer ??= Timer(duration, () {
        _timer = null;
        close(SDGAToastClosedReason.timeout);
      });
    }
  }

  void close(SDGAToastClosedReason reason) {
    if (_closing != null) return;
    _closing = reason;
    _updateTimer();
    if (reason == SDGAToastClosedReason.swipe ||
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
    final SDGANotificationToast source = _request.toast;
    final TextDirection textDirection =
        _request.textDirection ?? Directionality.of(context);
    final Size screen = MediaQuery.sizeOf(context);
    final EdgeInsets padding = MediaQuery.paddingOf(context);
    final EdgeInsets viewInsets = MediaQuery.viewInsetsOf(context);
    final bool compact =
        source.compact ??
        screen.width < SDGANotificationToast.compactBreakpoint;
    final SDGAToastPosition position =
        _request.position ??
        (compact
            ? SDGAToastPosition.bottomCenter
            : SDGAToastPosition.bottomEnd);
    final EdgeInsets margin =
        (_request.margin ??
                EdgeInsets.all(compact ? _kCompactMargin : _kDesktopMargin))
            .resolve(textDirection);

    // Always show the close button, so that a toast can be closed before its
    // timeout (and at all when it's persistent or a screen reader is on).
    final Widget toast = SDGANotificationToast(
      key: source.key,
      type: source.type,
      title: source.title,
      icon: source.icon,
      helperText: source.helperText,
      actions: source.actions,
      compact: source.compact,
      onDismissPressed: () {
        source.onDismissPressed?.call();
        close(SDGAToastClosedReason.dismiss);
      },
    );

    final bool isTop = position.isTop;
    Widget result = MouseRegion(
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: Focus(
        focusNode: _focusNode,
        parentNode: _hostScope?.context?.mounted == true ? _hostScope : null,
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: _setFocused,
        child: FocusTraversalGroup(
          child: Material(type: MaterialType.transparency, child: toast),
        ),
      ),
    );
    result = Dismissible(
      key: ObjectKey(widget.controller),
      direction:
          _request.dismissDirection ??
          (isTop ? DismissDirection.up : DismissDirection.down),
      resizeDuration: null,
      onDismissed: (_) => close(SDGAToastClosedReason.swipe),
      child: result,
    );
    result = FadeTransition(
      opacity: _curve,
      alwaysIncludeSemantics: true,
      child: SlideTransition(
        position: _curve.drive(
          Tween<Offset>(
            begin: Offset(0.0, isTop ? -0.5 : 0.5),
            end: Offset.zero,
          ),
        ),
        child: result,
      ),
    );

    return Directionality(
      textDirection: textDirection,
      child: _request.themes.wrap(
        Padding(
          padding: EdgeInsets.fromLTRB(
            padding.left + margin.left,
            padding.top + margin.top,
            padding.right + margin.right,
            math.max(padding.bottom, viewInsets.bottom) + margin.bottom,
          ),
          child: Align(
            alignment: position.alignment,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: compact ? double.infinity : _kDesktopMaxWidth,
              ),
              child: result,
            ),
          ),
        ),
      ),
    );
  }
}
