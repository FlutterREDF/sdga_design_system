import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../helpers/helpers.dart';

final Finder _banner = find.byType(SDGABanner);
final Finder _close = find.widgetWithIcon(SDGAButton, SDGAIconsStroke.cancel01);

const Size _phone = Size(390, 844);

SDGABanner _bannerWidget({
  String title = 'Important:',
  bool actions = false,
  VoidCallback? onDismissPressed,
}) => SDGABanner(
  type: SDGAAlertType.info,
  title: title,
  content: 'The service will be unavailable tonight.',
  onDismissPressed: onDismissPressed,
  linkChild: actions ? const Text('Details') : null,
  onLinkPressed: actions ? () {} : null,
);

/// Pumps a page with an app bar and a "Page" button.
Future<void> _pump(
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
}

SDGABannerController _show(
  WidgetTester tester, {
  SDGABanner? banner,
  Duration? duration,
  bool persistent = false,
  bool showCountdown = true,
}) => showSDGABanner(
  context: scaffoldContext(tester),
  banner: banner ?? _bannerWidget(),
  duration: duration,
  persistent: persistent,
  showCountdown: showCountdown,
);

/// Pumps [time] in small steps, so that timers and animations both run.
Future<void> _wait(WidgetTester tester, Duration time) async {
  const step = Duration(milliseconds: 100);
  for (var t = Duration.zero; t < time; t += step) {
    await tester.pump(step);
  }
}

/// Lets the enter or exit animation finish. (pumpAndSettle would also run
/// the countdown, until the banner closes.)
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump();
}

/// The share of the bottom line that is drawn.
double _line(WidgetTester tester) =>
    tester.widget<SDGABanner>(_banner).lineProgress?.value ?? 1.0;

void _closeAll(WidgetTester tester) {
  tester.widget<SDGAButton>(_close).onPressed!();
}

void main() {
  group('timing', () {
    testWidgets('shows, then closes itself after 5 seconds', (tester) async {
      await _pump(tester);
      final controller = _show(tester);
      SDGABannerClosedReason? reason;
      controller.closed.then((r) => reason = r);
      await tester.pump();
      expect(_banner, findsOneWidget);
      expect(controller.isShowing, isTrue);

      await _wait(tester, const Duration(milliseconds: 4900));
      expect(_banner, findsOneWidget);
      await _wait(tester, const Duration(milliseconds: 500));
      await _settle(tester);
      expect(_banner, findsNothing);
      expect(reason, SDGABannerClosedReason.timeout);
      expect(controller.isShowing, isFalse);
    });

    testWidgets('defaults to 10 seconds with a link or a button', (
      tester,
    ) async {
      await _pump(tester);
      _show(tester, banner: _bannerWidget(actions: true));
      await _wait(tester, const Duration(seconds: 8));
      expect(_banner, findsOneWidget);
      await _wait(tester, const Duration(seconds: 3));
      await _settle(tester);
      expect(_banner, findsNothing);
    });

    testWidgets('uses a custom duration', (tester) async {
      await _pump(tester);
      _show(tester, duration: const Duration(seconds: 1));
      await _wait(tester, const Duration(milliseconds: 1200));
      await _settle(tester);
      expect(_banner, findsNothing);
    });

    testWidgets('a persistent banner stays until closed, with a full line', (
      tester,
    ) async {
      await _pump(tester);
      final controller = _show(tester, persistent: true);
      await _wait(tester, const Duration(seconds: 60));
      expect(_banner, findsOneWidget);
      expect(_line(tester), 1.0);
      controller.close();
      await _settle(tester);
      expect(_banner, findsNothing);
      expect(await controller.closed, SDGABannerClosedReason.hide);
    });

    testWidgets('pauses while hovered', (tester) async {
      await _pump(tester);
      _show(tester);
      await _settle(tester);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(10, 800));
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(_banner));
      await _wait(tester, const Duration(seconds: 20));
      expect(_banner, findsOneWidget);
      // The line fills up again while paused.
      expect(_line(tester), 1.0);

      // Leaving restarts the full countdown.
      await mouse.moveTo(const Offset(10, 800));
      await _wait(tester, const Duration(seconds: 4));
      expect(_banner, findsOneWidget);
      await _wait(tester, const Duration(seconds: 2));
      await _settle(tester);
      expect(_banner, findsNothing);
    });

    testWidgets('pauses while the focus is in it, reached with Tab', (
      tester,
    ) async {
      await _pump(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final FocusNode pageFocus = FocusManager.instance.primaryFocus!;
      _show(tester);
      await _settle(tester);
      expect(FocusManager.instance.primaryFocus, pageFocus);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        find
            .descendant(
              of: _banner,
              matching: find.byElementPredicate(
                (e) => e == FocusManager.instance.primaryFocus!.context,
              ),
            )
            .evaluate(),
        isNotEmpty,
      );
      await _wait(tester, const Duration(seconds: 30));
      expect(_banner, findsOneWidget);

      // Tab wraps back to the page; the countdown starts again.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, pageFocus);
      await _wait(tester, const Duration(seconds: 6));
      await _settle(tester);
      expect(_banner, findsNothing);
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
      expect(_banner, findsOneWidget);
      expect(_line(tester), 1.0);
      controller.close();
      await _settle(tester);
      expect(_banner, findsNothing);
    });
  });

  group('countdown line', () {
    testWidgets('shrinks with the time left', (tester) async {
      await _pump(tester);
      _show(tester, duration: const Duration(seconds: 4));
      await tester.pump();
      expect(_line(tester), 1.0);
      await _wait(tester, const Duration(seconds: 1));
      expect(_line(tester), closeTo(0.75, 0.03));
      await _wait(tester, const Duration(seconds: 2));
      expect(_line(tester), closeTo(0.25, 0.03));
      await _settle(tester);
    });

    testWidgets('stays full with showCountdown false', (tester) async {
      await _pump(tester);
      _show(tester, showCountdown: false);
      await _wait(tester, const Duration(seconds: 3));
      expect(_line(tester), 1.0);
      await _settle(tester);
    });

    testWidgets('stays full with disableAnimations', (tester) async {
      await _pump(
        tester,
        mediaQuery: (m) => m.copyWith(disableAnimations: true),
      );
      final controller = _show(tester);
      await tester.pump();
      expect(tester.hasRunningAnimations, isFalse);
      await _wait(tester, const Duration(seconds: 3));
      expect(_line(tester), 1.0);
      controller.close();
      await tester.pump();
      expect(_banner, findsNothing);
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
        banner: _bannerWidget(onDismissPressed: () => dismissed++),
      );
      await _settle(tester);
      await tester.tap(_close);
      await _settle(tester);
      expect(_banner, findsNothing);
      expect(dismissed, 1);
      expect(await controller.closed, SDGABannerClosedReason.dismiss);
    });

    testWidgets('shows a close button even without onDismissPressed', (
      tester,
    ) async {
      await _pump(tester);
      _show(tester);
      await _settle(tester);
      expect(_close, findsOneWidget);
      await tester.tap(_close);
      await _settle(tester);
      expect(_banner, findsNothing);
    });

    testWidgets('swiping it up closes it', (tester) async {
      await _pump(tester);
      final controller = _show(tester);
      await _settle(tester);
      await tester.fling(_banner, const Offset(0, -300), 1000);
      await _settle(tester);
      expect(_banner, findsNothing);
      expect(await controller.closed, SDGABannerClosedReason.swipe);
    });

    testWidgets('is a live region with a dismiss action', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester);
      final controller = _show(tester);
      await _settle(tester);

      final SemanticsNode node = tester.getSemantics(_banner);
      expect(node.hasFlag(SemanticsFlag.isLiveRegion), isTrue);
      expect(
        node.getSemanticsData().hasAction(SemanticsAction.dismiss),
        isTrue,
      );
      tester.binding.pipelineOwner.semanticsOwner!.performAction(
        node.id,
        SemanticsAction.dismiss,
      );
      await _settle(tester);
      expect(_banner, findsNothing);
      expect(await controller.closed, SDGABannerClosedReason.dismiss);
      handle.dispose();
    });

    testWidgets('lets taps through below it', (tester) async {
      var taps = 0;
      await pumpSDGA(
        tester,
        Center(
          child: SDGAButton(onPressed: () => taps++, child: const Text('Page')),
        ),
        surfaceSize: _phone,
      );
      _show(tester, persistent: true);
      await _settle(tester);
      await tester.tap(find.text('Page'));
      expect(taps, 1);
      _closeAll(tester);
      await _settle(tester);
    });
  });

  group('queue', () {
    testWidgets('shows one banner at a time, in order', (tester) async {
      await _pump(tester);
      final first = _show(tester, banner: _bannerWidget(title: 'First'));
      final second = _show(tester, banner: _bannerWidget(title: 'Second'));
      await _settle(tester);
      expect(find.textContaining('First', findRichText: true), findsOneWidget);
      expect(find.textContaining('Second', findRichText: true), findsNothing);
      expect(second.isShowing, isFalse);

      first.close();
      await _settle(tester);
      expect(find.textContaining('First', findRichText: true), findsNothing);
      expect(find.textContaining('Second', findRichText: true), findsOneWidget);

      await _wait(tester, const Duration(seconds: 6));
      await _settle(tester);
      expect(_banner, findsNothing);
      expect(await second.closed, SDGABannerClosedReason.timeout);
    });

    testWidgets('closing a waiting banner drops it from the queue', (
      tester,
    ) async {
      await _pump(tester);
      final first = _show(tester, banner: _bannerWidget(title: 'First'));
      final second = _show(tester, banner: _bannerWidget(title: 'Second'));
      await _settle(tester);
      second.close();
      expect(await second.closed, SDGABannerClosedReason.hide);
      first.close();
      await _settle(tester);
      expect(_banner, findsNothing);
    });

    testWidgets('banners and toasts have separate queues', (tester) async {
      await _pump(tester);
      final banner = _show(tester, persistent: true);
      final toast = showSDGANotificationToast(
        context: scaffoldContext(tester),
        toast: const SDGANotificationToast(
          icon: Icon(SDGAIconsStroke.checkmarkCircle02),
          title: Text('Saved'),
        ),
        persistent: true,
      );
      await _settle(tester);
      expect(_banner, findsOneWidget);
      expect(find.byType(SDGANotificationToast), findsOneWidget);
      toast.close();
      banner.close();
      await _settle(tester);
    });

    testWidgets('closes every banner with hide when the overlay goes away', (
      tester,
    ) async {
      await _pump(tester);
      final first = _show(tester, persistent: true);
      final second = _show(tester);
      await _settle(tester);
      final reasons = <SDGABannerClosedReason>[];
      first.closed.then(reasons.add);
      second.closed.then(reasons.add);

      await tester.pumpWidget(
        KeyedSubtree(key: UniqueKey(), child: sdgaApp(const SizedBox())),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(reasons, [
        SDGABannerClosedReason.hide,
        SDGABannerClosedReason.hide,
      ]);
      expect(_banner, findsNothing);
    });
  });

  group('placement', () {
    testWidgets('spans the width below the status bar, over the app bar', (
      tester,
    ) async {
      await _pump(
        tester,
        mediaQuery: (m) =>
            m.copyWith(padding: const EdgeInsets.only(top: 47, bottom: 34)),
      );
      _show(tester, persistent: true);
      await _settle(tester);
      final Rect rect = tester.getRect(_banner);
      expect(rect.top, 47);
      expect(rect.left, 0);
      expect(rect.right, _phone.width);
      // The strip under the status bar has the banner's tint.
      final colors = SDGAColorScheme.of(tester.element(_banner));
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is ColoredBox &&
              w.color == SDGAAlertType.info.color.getLightColor(colors),
        ),
        findsWidgets,
      );
      _closeAll(tester);
      await _settle(tester);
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
        surfaceSize: _phone,
        textDirection: TextDirection.ltr,
      );
      final controller = showSDGABanner(
        context: rtlContext,
        banner: _bannerWidget(),
        persistent: true,
      );
      await _settle(tester);
      expect(Directionality.of(tester.element(_banner)), TextDirection.rtl);
      controller.close();
      await _settle(tester);
    });

    testWidgets('fits 2x text on a phone', (tester) async {
      await _pump(
        tester,
        mediaQuery: (m) => m.copyWith(textScaler: const TextScaler.linear(2)),
      );
      _show(tester, banner: _bannerWidget(actions: true), persistent: true);
      await _settle(tester);
      expect(tester.takeException(), isNull);
      _closeAll(tester);
      await _settle(tester);
    });
  });

  testWidgets('slides in from the top and back out', (tester) async {
    await _pump(tester);
    final controller = _show(tester);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.getRect(_banner).top, lessThan(0));
    await _settle(tester);
    expect(tester.getRect(_banner).top, 0);
    controller.close();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.getRect(_banner).top, lessThan(0));
    await _settle(tester);
    expect(_banner, findsNothing);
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
      () => showSDGABanner(context: context, banner: _bannerWidget()),
      throwsFlutterError,
    );
  });

  testWidgets('above the Navigator, throws an error that names the fix', (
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
    Object? error;
    try {
      showSDGABanner(context: hostContext, banner: _bannerWidget());
    } catch (e) {
      error = e;
    }
    expect(error, isA<FlutterError>());
    final String message = error.toString();
    expect(message, contains('showSDGABanner()'));
    expect(message, contains('the banner'));
    expect(message, contains('MaterialApp.builder'));
    expect(message, contains('navigatorKey.currentContext'));
  });

  testWidgets('the navigator key\'s context shows the banner', (tester) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        theme: sdgaTheme(),
        home: const SizedBox(),
      ),
    );
    final controller = showSDGABanner(
      context: navigatorKey.currentContext!,
      banner: _bannerWidget(),
    );
    await tester.pump();
    expect(_banner, findsOneWidget);
    controller.close();
    await _settle(tester);
    expect(_banner, findsNothing);
  });
}
