import 'package:material_ui/material_ui.dart';

/// The root [Overlay] that [showSDGANotificationToast] and [showSDGABanner]
/// put their entries in.
///
/// [context] is usually under the app's [Navigator]. It can also be the
/// context of the [Navigator] or of its [Overlay] itself
/// (`navigatorKey.currentContext`, `navigatorKey.currentState!.overlay!.context`),
/// which an app-wide host above the [Navigator] (in `MaterialApp.builder`)
/// can reach through a navigator key: [Overlay.of] doesn't find the [Overlay]
/// from those, because it is below them.
///
/// Also returns the context to capture [context]'s themes up to, for
/// [InheritedTheme.capture]: the overlay's, or null (all of them) when the
/// overlay is below [context].
///
/// Throws a [FlutterError] that names [function] and explains the fix when
/// there is no [Overlay].
(OverlayState, BuildContext?) sdgaRootOverlayOf(
  BuildContext context, {
  required String function,
  required String shows,
}) {
  final OverlayState? ancestor = Overlay.maybeOf(context, rootOverlay: true);
  if (ancestor != null) return (ancestor, ancestor.context);
  final OverlayState? own = _ownOverlay(context);
  if (own != null) return (own, null);
  throw FlutterError.fromParts(<DiagnosticsNode>[
    ErrorSummary('$function() was called with a context that has no Overlay.'),
    ErrorDescription(
      '$function() puts $shows in the root Overlay, the one the app\'s '
      'Navigator creates, and looks for it above the given context. The '
      'context is above the Navigator, for example the context of a widget '
      'in MaterialApp.builder (an app-wide host that listens to an event bus) '
      'or of the widget that builds the MaterialApp, so there is no Overlay '
      'above it.',
    ),
    ErrorHint(
      'Pass a context under the Navigator, such as the context of a page. '
      'For an app-wide host, put an SDGAMessenger in MaterialApp.builder '
      '(builder: (context, child) => SDGAMessenger(key: messengerKey, '
      'child: child!)) and call messengerKey.currentState!.'
      'showNotificationToast() or showBanner(), or use a context below the '
      'SDGAMessenger. Or give the MaterialApp a navigatorKey (a '
      'GlobalKey<NavigatorState>) and pass navigatorKey.currentContext! (or '
      'navigatorKey.currentState!.overlay!.context) as the context.',
    ),
    context.describeElement('The context used was'),
  ]);
}

/// The [Overlay] of [context] when it is the context of a [Navigator] or of
/// an [Overlay] itself.
OverlayState? _ownOverlay(BuildContext context) {
  if (context is! StatefulElement) return null;
  return switch (context.state) {
    final OverlayState overlay => overlay,
    final NavigatorState navigator => navigator.overlay,
    _ => null,
  };
}
