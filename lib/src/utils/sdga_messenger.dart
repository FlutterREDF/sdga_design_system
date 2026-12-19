import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// An app-wide host for [showSDGANotificationToast] and [showSDGABanner],
/// to put in [MaterialApp.builder] around the [Navigator].
///
/// It gives the app a root [Overlay] above the [Navigator], so toasts and
/// banners can be shown from places with no context below the
/// [Navigator]: a widget in [MaterialApp.builder] that listens to an event
/// bus, a bloc listener at the top of the app, or code with no context at
/// all, through a [GlobalKey] of its state, like [ScaffoldMessenger] and
/// `scaffoldMessengerKey`:
///
/// ```dart
/// final GlobalKey<SDGAMessengerState> messengerKey =
///     GlobalKey<SDGAMessengerState>();
///
/// MaterialApp(
///   builder: (BuildContext context, Widget? child) =>
///       SDGAMessenger(key: messengerKey, child: child!),
///   // ...
/// );
///
/// // Anywhere, for example when the app's event bus reports a message:
/// messengerKey.currentState?.showNotificationToast(
///   toast: SDGANotificationToast(
///     type: SDGAAlertType.success,
///     icon: const Icon(SDGAIconsStroke.checkmarkCircle02),
///     title: Text(message.title),
///   ),
/// );
/// ```
///
/// A widget below it (also in [MaterialApp.builder], above the [Navigator])
/// can use [SDGAMessenger.of] instead of a key, and
/// `showSDGANotificationToast(context: context, ...)` and
/// `showSDGABanner(context: context, ...)` then work with its context too.
///
/// Toasts and banners shown in it stay on the screen across route changes,
/// and above dialogs and bottom sheets opened after them. Calls from a page
/// (below the [Navigator]) go to the same overlay, so they queue with the
/// others: one toast and one banner on the screen at a time.
///
/// The toasts and banners it shows from its own methods use the themes
/// (including the SDGA theme) and the [Directionality] around it, which in
/// [MaterialApp.builder] are the app's.
///
/// Since 2.0.0.
class SDGAMessenger extends StatefulWidget {
  /// Creates a host for toasts and banners around [child], usually the
  /// [Navigator] that [MaterialApp.builder] passes.
  const SDGAMessenger({super.key, required this.child});

  /// The widget below this one, usually the app's [Navigator].
  final Widget child;

  /// The state of the closest [SDGAMessenger] above [context], or null when
  /// there is none.
  static SDGAMessengerState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<SDGAMessengerState>();

  /// The state of the closest [SDGAMessenger] above [context].
  ///
  /// Throws a [FlutterError] when there is none. Code above the messenger
  /// (or without a context) uses a [GlobalKey] of its state instead.
  static SDGAMessengerState of(BuildContext context) {
    final SDGAMessengerState? state = maybeOf(context);
    if (state != null) return state;
    throw FlutterError.fromParts(<DiagnosticsNode>[
      ErrorSummary(
        'SDGAMessenger.of() called with a context that has no '
        'SDGAMessenger.',
      ),
      ErrorHint(
        'Put an SDGAMessenger in MaterialApp.builder: '
        'builder: (context, child) => SDGAMessenger(child: child!). From '
        'above it, or without a context, give it a '
        'GlobalKey<SDGAMessengerState> and use key.currentState.',
      ),
      context.describeElement('The context used was'),
    ]);
  }

  @override
  State<SDGAMessenger> createState() => SDGAMessengerState();
}

/// The state of an [SDGAMessenger], which shows toasts and banners.
///
/// Reach it with a [GlobalKey] or [SDGAMessenger.of].
class SDGAMessengerState extends State<SDGAMessenger> {
  final GlobalKey<OverlayState> _overlayKey = GlobalKey<OverlayState>(
    debugLabel: 'SDGAMessenger overlay',
  );

  late final OverlayEntry _childEntry = OverlayEntry(
    opaque: true,
    maintainState: true,
    builder: (BuildContext context) => widget.child,
  );

  /// The context of the messenger's [Overlay], which the toast and banner
  /// functions accept as the overlay to use.
  BuildContext get _overlayContext {
    final BuildContext? context = _overlayKey.currentContext;
    assert(
      context != null,
      'SDGAMessengerState was used before its first build.',
    );
    return context!;
  }

  /// Shows [toast] as with [showSDGANotificationToast], in this messenger's
  /// overlay, and returns its controller.
  SDGANotificationToastController showNotificationToast({
    required SDGANotificationToast toast,
    Duration? duration,
    bool persistent = false,
    SDGAToastPosition? position,
    EdgeInsetsGeometry? margin,
    DismissDirection? dismissDirection,
  }) => showSDGANotificationToast(
    context: _overlayContext,
    toast: toast,
    duration: duration,
    persistent: persistent,
    position: position,
    margin: margin,
    dismissDirection: dismissDirection,
  );

  /// Shows [banner] as with [showSDGABanner], in this messenger's overlay,
  /// and returns its controller.
  SDGABannerController showBanner({
    required SDGABanner banner,
    Duration? duration,
    bool persistent = false,
    bool showCountdown = true,
  }) => showSDGABanner(
    context: _overlayContext,
    banner: banner,
    duration: duration,
    persistent: persistent,
    showCountdown: showCountdown,
  );

  @override
  void didUpdateWidget(SDGAMessenger oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.child != oldWidget.child) _childEntry.markNeedsBuild();
  }

  @override
  void dispose() {
    // The overlay is already gone: this only forgets it.
    _childEntry
      ..remove()
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Overlay(
      key: _overlayKey,
      initialEntries: <OverlayEntry>[_childEntry],
    );
  }
}
