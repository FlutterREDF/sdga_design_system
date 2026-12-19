import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../helpers/helpers.dart';

final Finder _toast = find.byType(SDGANotificationToast);
final Finder _close = find.widgetWithIcon(SDGAButton, SDGAIconsStroke.cancel01);

const Size _phone = Size(390, 844);
const Size _desktop = Size(1280, 800);

SDGANotificationToast _toastWidget({
  String title = 'Saved',
  bool actions = false,
  bool? compact,
  VoidCallback? onDismissPressed,
}) => SDGANotificationToast(
  type: SDGAAlertType.success,
  icon: const Icon(SDGAIconsStroke.checkmarkCircle02),
  title: Text(title),
  helperText: const Text('Your changes were saved.'),
  compact: compact,
  onDismissPressed: onDismissPressed,
  actions: actions
      ? [
          SDGAButton(
            style: SDGAButtonStyle.subtle,
            size: SDGAWidgetSize.small,
            onPressed: () {},
            child: const Text('Undo'),
          ),
        ]
      : null,
);

/// Pumps a page with a "Page" button and returns its context.
Future<BuildContext> _pump(
  WidgetTester tester, {
  Size size = _phone,
  TextDirection? textDirection,
  MediaQueryData Function(MediaQueryData)? mediaQuery,
}) async {
  await pumpSDGA(
    tester,
    Center(
      child: SDGAButton(onPressed: () {}, child: const Text('Page')),
    ),
    surfaceSize: size,
    textDirection: textDirection,
    mediaQuery: mediaQuery,
  );
  return scaffoldContext(tester);
}

SDGANotificationToastController _show(
  WidgetTester tester, {
  SDGANotificationToast? toast,
  Duration? duration,
  bool persistent = false,
  SDGAToastPosition? position,
}) => showSDGANotificationToast(
  context: scaffoldContext(tester),
  toast: toast ?? _toastWidget(),
  duration: duration,
  persistent: persistent,
  position: position,
);

/// Pumps [time] in small steps, so that timers and animations both run.
Future<void> _wait(WidgetTester tester, Duration time) async {
  const step = Duration(milliseconds: 100);
  for (var t = Duration.zero; t < time; t += step) {
    await tester.pump(step);
  }
}

void main() {
  group('timing', () {
    testWidgets('shows, then closes itself after 5 seconds', (tester) async {
      await _pump(tester);
      final controller = _show(tester);
      SDGAToastClosedReason? reason;
      controller.closed.then((r) => reason = r);
      await tester.pump();
      expect(_toast, findsOneWidget);
      expect(controller.isShowing, isTrue);

      await _wait(tester, const Duration(milliseconds: 4900));
      expect(_toast, findsOneWidget);
      await _wait(tester, const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(_toast, findsNothing);
      expect(reason, SDGAToastClosedReason.timeout);
      expect(controller.isShowing, isFalse);
    });

    testWidgets('defaults to 10 seconds with actions', (tester) async {
      await _pump(tester);
      _show(tester, toast: _toastWidget(actions: true));
      await _wait(tester, const Duration(seconds: 8));
      expect(_toast, findsOneWidget);
      await _wait(tester, const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(_toast, findsNothing);
    });

    testWidgets('uses a custom duration', (tester) async {
      await _pump(tester);
      _show(tester, duration: const Duration(seconds: 1));
      await _wait(tester, const Duration(milliseconds: 1200));
      await tester.pumpAndSettle();
      expect(_toast, findsNothing);
    });

    testWidgets('a persistent toast stays until closed', (tester) async {
      await _pump(tester);
      final controller = _show(tester, persistent: true);
      await _wait(tester, const Duration(seconds: 60));
      expect(_toast, findsOneWidget);
      controller.close();
      await tester.pumpAndSettle();
      expect(_toast, findsNothing);
      expect(await controller.closed, SDGAToastClosedReason.hide);
    });

    testWidgets('pauses while hovered', (tester) async {
      await _pump(tester);
      _show(tester);
      await tester.pumpAndSettle();

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(_toast));
      await _wait(tester, const Duration(seconds: 20));
      expect(_toast, findsOneWidget);

      // Leaving restarts the full countdown.
      await mouse.moveTo(Offset.zero);
      await _wait(tester, const Duration(seconds: 4));
      expect(_toast, findsOneWidget);
      await _wait(tester, const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(_toast, findsNothing);
    });

    testWidgets('pauses while the focus is in it, reached with Tab', (
      tester,
    ) async {
      await _pump(tester);
      // Focus the page's button, then show the toast.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final FocusNode pageFocus = FocusManager.instance.primaryFocus!;
      expect(_isIn(find.widgetWithText(SDGAButton, 'Page'), pageFocus), isTrue);
      _show(tester, toast: _toastWidget(actions: true));
      await tester.pumpAndSettle();
      // The page keeps the focus.
      expect(FocusManager.instance.primaryFocus, pageFocus);

      // Tab moves into the toast (after the page, in reading order).
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_isIn(_toast, FocusManager.instance.primaryFocus!), isTrue);
      await _wait(tester, const Duration(seconds: 30));
      expect(_toast, findsOneWidget);

      // Tab reaches the toast's other button, then wraps to the page.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, pageFocus);
      await _wait(tester, const Duration(seconds: 11));
      await tester.pumpAndSettle();
      expect(_toast, findsNothing);
    });

    testWidgets('never closes itself with accessibleNavigation', (
      tester,
    ) async {
      await _pump(
        tester,
        mediaQuery: (m) => m.copyWith(accessibleNavigation: true),
      );
      final controller = _show(tester);
      await _wait(tester, const Duration(seconds: 30));
      expect(_toast, findsOneWidget);
      controller.close();
      await tester.pumpAndSettle();
      expect(_toast, findsNothing);
    });
  });

  group('closing', () {
    testWidgets('the close button closes it and calls onDismissPressed', (
      tester,
    ) async {
      await _pump(tester);
      var dismissed = 0;
      final controller = _show(
        tester,
        toast: _toastWidget(onDismissPressed: () => dismissed++),
      );
      await tester.pumpAndSettle();
      await tester.tap(_close);
      await tester.pumpAndSettle();
      expect(_toast, findsNothing);
      expect(dismissed, 1);
      expect(await controller.closed, SDGAToastClosedReason.dismiss);
    });

    testWidgets('shows a close button even without onDismissPressed', (
      tester,
    ) async {
      await _pump(tester);
      _show(tester);
      await tester.pumpAndSettle();
      expect(_close, findsOneWidget);
      await tester.tap(_close);
      await tester.pumpAndSettle();
      expect(_toast, findsNothing);
    });

    testWidgets('swiping it down closes it', (tester) async {
      await _pump(tester);
      final controller = _show(tester);
      await tester.pumpAndSettle();
      await tester.fling(_toast, const Offset(0, 300), 1000);
      await tester.pumpAndSettle();
      expect(_toast, findsNothing);
      expect(await controller.closed, SDGAToastClosedReason.swipe);
    });

    testWidgets('is a live region with a dismiss action', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester);
      final controller = _show(tester);
      await tester.pumpAndSettle();

      final liveRegions = allSemanticsNodes(tester)
          .where((n) => n.hasFlag(SemanticsFlag.isLiveRegion))
          .toList();
      expect(liveRegions, hasLength(1));
      final SemanticsNode node = liveRegions.single;
      expect(
        node.getSemanticsData().hasAction(SemanticsAction.dismiss),
        isTrue,
      );

      tester.binding.pipelineOwner.semanticsOwner!.performAction(
        node.id,
        SemanticsAction.dismiss,
      );
      await tester.pumpAndSettle();
      expect(_toast, findsNothing);
      expect(await controller.closed, SDGAToastClosedReason.dismiss);
      handle.dispose();
    });

    testWidgets('lets taps through around it', (tester) async {
      var taps = 0;
      await pumpSDGA(
        tester,
        Center(
          child: SDGAButton(onPressed: () => taps++, child: const Text('Page')),
        ),
        surfaceSize: _phone,
      );
      _show(tester, persistent: true);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Page'));
      expect(taps, 1);
      _closeAll(tester);
      await tester.pumpAndSettle();
    });
  });

  group('queue', () {
    testWidgets('shows one toast at a time, in order', (tester) async {
      await _pump(tester);
      final first = _show(tester, toast: _toastWidget(title: 'First'));
      final second = _show(tester, toast: _toastWidget(title: 'Second'));
      await tester.pumpAndSettle();
      expect(find.text('First'), findsOneWidget);
      expect(find.text('Second'), findsNothing);
      expect(second.isShowing, isFalse);

      first.close();
      await tester.pumpAndSettle();
      expect(find.text('First'), findsNothing);
      expect(find.text('Second'), findsOneWidget);
      expect(second.isShowing, isTrue);

      await _wait(tester, const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(_toast, findsNothing);
      expect(await second.closed, SDGAToastClosedReason.timeout);
    });

    testWidgets('closing a waiting toast drops it from the queue', (
      tester,
    ) async {
      await _pump(tester);
      final first = _show(tester, toast: _toastWidget(title: 'First'));
      final second = _show(tester, toast: _toastWidget(title: 'Second'));
      final third = _show(tester, toast: _toastWidget(title: 'Third'));
      await tester.pumpAndSettle();
      second.close();
      expect(await second.closed, SDGAToastClosedReason.hide);

      first.close();
      await tester.pumpAndSettle();
      expect(find.text('Second'), findsNothing);
      expect(find.text('Third'), findsOneWidget);
      third.close();
      await tester.pumpAndSettle();
      expect(_toast, findsNothing);
    });

    testWidgets('stays on the screen across route changes', (tester) async {
      await _pump(tester);
      _show(tester, persistent: true);
      await tester.pumpAndSettle();
      Navigator.of(scaffoldContext(tester))
          .push(MaterialPageRoute<void>(builder: (_) => const Scaffold()));
      await tester.pumpAndSettle();
      expect(_toast, findsOneWidget);
      Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
      await tester.pumpAndSettle();
      expect(_toast, findsOneWidget);
      _closeAll(tester);
      await tester.pumpAndSettle();
    });

    testWidgets('closes every toast with hide when the overlay goes away', (
      tester,
    ) async {
      await _pump(tester);
      final first = _show(tester, persistent: true);
      final second = _show(tester, toast: _toastWidget(title: 'Second'));
      await tester.pumpAndSettle();
      expect(first.isShowing, isTrue);
      final reasons = <SDGAToastClosedReason>[];
      first.closed.then(reasons.add);
      second.closed.then(reasons.add);

      // E.g. a MaterialApp rebuilt with a new key on logout.
      await tester.pumpWidget(
        KeyedSubtree(key: UniqueKey(), child: sdgaApp(const SizedBox())),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(reasons, [SDGAToastClosedReason.hide, SDGAToastClosedReason.hide]);
      expect(first.isShowing, isFalse);
      expect(second.isShowing, isFalse);
      expect(_toast, findsNothing);

      // The new app's overlay gets toasts of its own.
      final third = _show(tester, persistent: true);
      await tester.pumpAndSettle();
      expect(third.isShowing, isTrue);
      expect(_toast, findsOneWidget);
      third.close();
      await tester.pumpAndSettle();
    });
  });

  group('placement', () {
    testWidgets('spans the width at the bottom on phones', (tester) async {
      await _pump(tester);
      _show(tester, persistent: true);
      await tester.pumpAndSettle();
      final Rect rect = tester.getRect(_toast);
      expect(rect.left, 16);
      expect(rect.right, _phone.width - 16);
      expect(rect.bottom, _phone.height - 16);
      _closeAll(tester);
      await tester.pumpAndSettle();
    });

    for (final TextDirection direction in TextDirection.values) {
      testWidgets('sits in the bottom end corner on desktop ($direction)', (
        tester,
      ) async {
        await _pump(tester, size: _desktop, textDirection: direction);
        _show(tester, persistent: true);
        await tester.pumpAndSettle();
        final Rect rect = tester.getRect(_toast);
        expect(rect.width, 484);
        expect(rect.bottom, _desktop.height - 24);
        if (direction == TextDirection.ltr) {
          expect(rect.right, _desktop.width - 24);
        } else {
          expect(rect.left, 24);
        }
        _closeAll(tester);
        await tester.pumpAndSettle();
      });
    }

    testWidgets('honours the position in RTL', (tester) async {
      await _pump(tester, size: _desktop, textDirection: TextDirection.rtl);
      _show(tester, persistent: true, position: SDGAToastPosition.topStart);
      await tester.pumpAndSettle();
      final Rect rect = tester.getRect(_toast);
      expect(rect.top, 24);
      expect(rect.right, _desktop.width - 24);
      _closeAll(tester);
      await tester.pumpAndSettle();
    });

    testWidgets('follows the Directionality of the given context', (
      tester,
    ) async {
      late BuildContext rtlContext;
      await pumpSDGA(
        tester,
        Directionality(
          textDirection: TextDirection.rtl,
          child: Builder(
            builder: (context) {
              rtlContext = context;
              return const SizedBox();
            },
          ),
        ),
        surfaceSize: _desktop,
        textDirection: TextDirection.ltr,
      );
      final controller = showSDGANotificationToast(
        context: rtlContext,
        toast: _toastWidget(),
        persistent: true,
      );
      await tester.pumpAndSettle();
      // bottomEnd is the bottom left corner in RTL.
      final Rect rect = tester.getRect(_toast);
      expect(rect.left, 24);
      expect(rect.bottom, _desktop.height - 24);
      expect(
        Directionality.of(tester.element(find.text('Saved'))),
        TextDirection.rtl,
      );
      controller.close();
      await tester.pumpAndSettle();
    });

    testWidgets('respects the safe area and the keyboard', (tester) async {
      await _pump(
        tester,
        mediaQuery: (m) => m.copyWith(
          padding: const EdgeInsets.only(top: 47, bottom: 34, left: 10),
          viewInsets: const EdgeInsets.only(bottom: 300),
        ),
      );
      _show(tester, persistent: true);
      await tester.pumpAndSettle();
      Rect rect = tester.getRect(_toast);
      expect(rect.bottom, _phone.height - 300 - 16);
      expect(rect.left, 10 + 16);
      _closeAll(tester);
      await tester.pumpAndSettle();

      _show(tester, persistent: true, position: SDGAToastPosition.topCenter);
      await tester.pumpAndSettle();
      rect = tester.getRect(_toast);
      expect(rect.top, 47 + 16);
      _closeAll(tester);
      await tester.pumpAndSettle();
    });

    testWidgets('fits 2x text on a phone', (tester) async {
      await _pump(
        tester,
        mediaQuery: (m) => m.copyWith(textScaler: const TextScaler.linear(2)),
      );
      _show(tester, toast: _toastWidget(actions: true), persistent: true);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(_toast, findsOneWidget);
      _closeAll(tester);
      await tester.pumpAndSettle();
    });
  });

  group('motion', () {
    testWidgets('animates in and out', (tester) async {
      await _pump(tester);
      final controller = _show(tester);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(_opacity(tester), inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(_opacity(tester), 1);
      controller.close();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(_toast, findsOneWidget);
      expect(_opacity(tester), inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(_toast, findsNothing);
    });

    testWidgets('skips the animations with disableAnimations', (tester) async {
      await _pump(
        tester,
        mediaQuery: (m) => m.copyWith(disableAnimations: true),
      );
      final controller = _show(tester);
      await tester.pump();
      expect(_opacity(tester), 1);
      expect(tester.hasRunningAnimations, isFalse);
      controller.close();
      await tester.pump();
      expect(_toast, findsNothing);
    });
  });

  testWidgets('uses the theme of the given context', (tester) async {
    await _pump(tester);
    final BuildContext context = scaffoldContext(tester);
    showSDGANotificationToast(
      context: context,
      toast: _toastWidget(),
      persistent: true,
    );
    await tester.pumpAndSettle();
    expect(
      SDGAColorScheme.of(tester.element(_toast)),
      SDGAColorScheme.of(context),
    );
    _closeAll(tester);
    await tester.pumpAndSettle();
  });

  testWidgets('throws without an Overlay', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    );
    expect(
      () => showSDGANotificationToast(context: context, toast: _toastWidget()),
      throwsFlutterError,
    );
  });

  group('above the Navigator', () {
    testWidgets('throws an error that names the cause and the fix', (
      tester,
    ) async {
      late BuildContext hostContext;
      await tester.pumpWidget(
        MaterialApp(
          theme: sdgaTheme(),
          builder: (context, child) {
            hostContext = context;
            return child!;
          },
          home: const SizedBox(),
        ),
      );
      final Object? error = _catch(
        () => showSDGANotificationToast(
          context: hostContext,
          toast: _toastWidget(),
        ),
      );
      expect(error, isA<FlutterError>());
      final String message = error.toString();
      expect(message, contains('showSDGANotificationToast()'));
      expect(message, contains('above the Navigator'));
      expect(message, contains('MaterialApp.builder'));
      expect(message, contains('navigatorKey.currentContext'));
    });

    testWidgets('the navigator key\'s contexts show the toast', (tester) async {
      final navigatorKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigatorKey,
          theme: sdgaTheme(),
          home: const SizedBox(),
        ),
      );
      for (final BuildContext context in [
        navigatorKey.currentContext!,
        navigatorKey.currentState!.overlay!.context,
      ]) {
        final controller = showSDGANotificationToast(
          context: context,
          toast: _toastWidget(),
        );
        await tester.pump();
        expect(_toast, findsOneWidget);
        controller.close();
        await tester.pumpAndSettle();
      }
    });

    // The recipe in the docs and the skill (overlays-and-feedback.md): an
    // app-wide host in MaterialApp.builder that shows a toast for each event
    // of an event bus, through a navigator key.
    testWidgets('an event-bus host in MaterialApp.builder shows toasts', (
      tester,
    ) async {
      final navigatorKey = GlobalKey<NavigatorState>();
      final messages = StreamController<String>.broadcast();
      addTearDown(messages.close);
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigatorKey,
          theme: sdgaTheme(),
          builder: (context, child) => _ToastHost(
            navigatorKey: navigatorKey,
            messages: messages.stream,
            child: child!,
          ),
          home: const Scaffold(body: Text('Home')),
        ),
      );

      messages.add('Saved');
      await tester.pump();
      await tester.pump();
      expect(find.text('Saved'), findsOneWidget);

      // It stays on the screen across a route push, and later events still
      // show.
      navigatorKey.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('Details')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Details'), findsOneWidget);
      expect(find.text('Saved'), findsOneWidget);
      _closeAll(tester);
      await tester.pumpAndSettle();

      messages.add('Sent');
      await tester.pump();
      await tester.pump();
      expect(find.text('Sent'), findsOneWidget);
      expect(tester.takeException(), isNull);
      _closeAll(tester);
      await tester.pumpAndSettle();
    });
  });
}

Object? _catch(void Function() body) {
  try {
    body();
  } catch (error) {
    return error;
  }
  return null;
}

/// The app-wide toast host of the recipe.
class _ToastHost extends StatefulWidget {
  const _ToastHost({
    required this.navigatorKey,
    required this.messages,
    required this.child,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final Stream<String> messages;
  final Widget child;

  @override
  State<_ToastHost> createState() => _ToastHostState();
}

class _ToastHostState extends State<_ToastHost> {
  late final StreamSubscription<String> _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = widget.messages.listen(_show);
  }

  void _show(String message) {
    final BuildContext? context = widget.navigatorKey.currentContext;
    if (context == null) return;
    showSDGANotificationToast(
      context: context,
      toast: SDGANotificationToast(
        type: SDGAAlertType.success,
        icon: const Icon(SDGAIconsStroke.checkmarkCircle02),
        title: Text(message),
      ),
    );
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

double _opacity(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find.ancestor(of: _toast, matching: find.byType(FadeTransition)).first,
    )
    .opacity
    .value;

/// Closes the toast on the screen with its close button.
void _closeAll(WidgetTester tester) {
  tester.widget<SDGAButton>(_close).onPressed!();
}

/// Whether [node]'s widget is inside [finder]'s widget.
bool _isIn(Finder finder, FocusNode node) => find
    .descendant(
      of: finder,
      matching: find.byElementPredicate((e) => e == node.context),
    )
    .evaluate()
    .isNotEmpty;
