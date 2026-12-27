import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

void main() {
  testWidgets('SDGATooltip shows on long press below its target', (
    tester,
  ) async {
    await pumpSDGA(
      tester,
      const Center(
        child: SDGATooltip(
          body: Text('Tip'),
          child: SizedBox(key: Key('t'), width: 40, height: 40),
        ),
      ),
    );
    await tester.longPress(find.byKey(const Key('t')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Tip'), findsOneWidget);
    final t = tester.getRect(find.byKey(const Key('t')));
    expect(tester.getRect(find.text('Tip')).top, greaterThan(t.bottom));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle(const Duration(seconds: 3));
  });

  testWidgets(
    'Navigation L4: hovered SDGATooltip repositions when its target grows',
    (tester) async {
      final height = ValueNotifier<double>(40);
      await pumpSDGA(
        tester,
        Center(
          child: SDGATooltip(
            body: const Text('Tip'),
            child: ValueListenableBuilder<double>(
              valueListenable: height,
              builder: (c, h, _) =>
                  SizedBox(key: const Key('t'), width: 40, height: h),
            ),
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.byKey(const Key('t'))));
      await tester.pumpAndSettle();
      expect(find.text('Tip'), findsOneWidget);

      height.value = 160;
      await tester.pumpAndSettle();
      expect(find.text('Tip'), findsOneWidget);
      final t = tester.getRect(find.byKey(const Key('t')));
      final tip = tester.getRect(find.text('Tip'));
      expect(tip.overlaps(t), isFalse, reason: 'target=$t tip=$tip');
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
    },
  );

  group('SDGATooltip.positionDelegate', () {
    testWidgets('places the bubble where the delegate says', (tester) async {
      final key = GlobalKey<SDGATooltipState>();
      final contexts = <TooltipPositionContext>[];
      await pumpSDGA(
        tester,
        Center(
          child: SDGATooltip(
            key: key,
            body: const Text('Tip'),
            positionDelegate: (context) {
              contexts.add(context);
              // To the right of the target, vertically centered.
              return Offset(
                context.target.dx + context.targetSize.width / 2 + 6,
                context.target.dy - context.tooltipSize.height / 2,
              );
            },
            child: const SizedBox(key: Key('t'), width: 40, height: 30),
          ),
        ),
      );
      key.currentState!.ensureTooltipVisible();
      await tester.pumpAndSettle();

      final t = tester.getRect(find.byKey(const Key('t')));
      final tip = tester.getRect(find.text('Tip'));
      final c = contexts.last;
      expect(c.target, t.center);
      expect(c.targetSize, t.size);
      expect(c.preferBelow, isTrue);
      expect(c.verticalOffset, 15 + 6, reason: 'half the target + the beak');
      expect(
        c.overlaySize,
        tester.view.physicalSize / tester.view.devicePixelRatio,
      );
      // The bubble is the text plus 8px of padding on each side.
      expect(c.tooltipSize, Size(tip.width + 16, tip.height + 16));
      expect(tip.left, t.right + 6 + 8);
      expect(tip.center.dy, moreOrLessEquals(t.center.dy));
      expect(tester.takeException(), isNull);
    });

    testWidgets('preferBelow is false only for SDGATooltipPosition.top', (
      tester,
    ) async {
      final key = GlobalKey<SDGATooltipState>();
      TooltipPositionContext? last;
      await pumpSDGA(
        tester,
        Center(
          child: SDGATooltip(
            key: key,
            body: const Text('Tip'),
            showBeak: false,
            preferredPosition: SDGATooltipPosition.top,
            positionDelegate: (context) {
              last = context;
              return Offset.zero;
            },
            child: const SizedBox(width: 40, height: 30),
          ),
        ),
      );
      key.currentState!.ensureTooltipVisible();
      await tester.pumpAndSettle();
      expect(last!.preferBelow, isFalse);
      expect(last!.verticalOffset, 15, reason: 'no room for a beak');
      expect(tester.getTopLeft(find.text('Tip')), const Offset(8, 8));
    });

    testWidgets('without a delegate the default placement is unchanged', (
      tester,
    ) async {
      final key = GlobalKey<SDGATooltipState>();
      await pumpSDGA(
        tester,
        Center(
          child: SDGATooltip(
            key: key,
            body: const Text('Tip'),
            child: const SizedBox(key: Key('t'), width: 40, height: 30),
          ),
        ),
      );
      key.currentState!.ensureTooltipVisible();
      await tester.pumpAndSettle();
      final t = tester.getRect(find.byKey(const Key('t')));
      // Below the target, leaving room for the 6px beak and 8px padding.
      expect(tester.getRect(find.text('Tip')).top, t.bottom + 6 + 8);
    });
  });

  group('SDGATooltip.constraints', () {
    const long =
        'A long tooltip message that would normally wrap at the '
        'default maximum width of the SDGA tooltip bubble';

    Future<Rect> showTip(
      WidgetTester tester,
      Widget body, {
      BoxConstraints? constraints,
    }) async {
      final key = GlobalKey<SDGATooltipState>();
      await pumpSDGA(
        tester,
        Center(
          child: SDGATooltip(
            key: key,
            body: body,
            constraints: constraints,
            child: const SizedBox(width: 40, height: 30),
          ),
        ),
      );
      key.currentState!.ensureTooltipVisible();
      await tester.pumpAndSettle();
      return tester.getRect(find.byWidget(body));
    }

    testWidgets('default keeps the bubble at most 240px wide', (tester) async {
      final rect = await showTip(tester, const Text(long));
      // 240 - 16 padding - 6 beak.
      expect(rect.width, lessThanOrEqualTo(224));
    });

    testWidgets('maxWidth widens the bubble', (tester) async {
      final rect = await showTip(
        tester,
        const Text(long),
        constraints: const BoxConstraints(maxWidth: 400),
      );
      expect(rect.width, greaterThan(240));
      expect(rect.width, lessThanOrEqualTo(400 - 16));
    });

    testWidgets('minWidth and minHeight size the bubble', (tester) async {
      final rect = await showTip(
        tester,
        const Text('Tip'),
        constraints: const BoxConstraints(minWidth: 300, minHeight: 100),
      );
      expect(rect.size, const Size(300 - 16, 100 - 16));
    });
  });

  group('SDGATooltip.ignorePointer', () {
    Future<int> tapBubble(WidgetTester tester, {required bool ignore}) async {
      var behindTaps = 0;
      final key = GlobalKey<SDGATooltipState>();
      await pumpSDGA(
        tester,
        Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => behindTaps++,
              ),
            ),
            Center(
              child: SDGATooltip(
                key: key,
                ignorePointer: ignore,
                body: const Text('Tip'),
                child: const SizedBox(width: 40, height: 30),
              ),
            ),
          ],
        ),
      );
      key.currentState!.ensureTooltipVisible();
      await tester.pumpAndSettle();
      await tester.tapAt(tester.getCenter(find.text('Tip')));
      await tester.pumpAndSettle();
      return behindTaps;
    }

    testWidgets('defaults to false: the bubble absorbs taps', (tester) async {
      expect(await tapBubble(tester, ignore: false), 0);
    });

    testWidgets('true lets taps reach the widgets below the bubble', (
      tester,
    ) async {
      expect(await tapBubble(tester, ignore: true), 1);
    });
  });

  group('showOnFocus', () {
    Widget app({
      required bool? showOnFocus,
      FocusNode? node,
      FocusNode? other,
    }) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SDGATooltip(
            showOnFocus: showOnFocus,
            body: const Text('Tip'),
            child: Focus(
              focusNode: node,
              child: const SizedBox(width: 40, height: 40),
            ),
          ),
          Focus(focusNode: other, child: const SizedBox(width: 40, height: 40)),
        ],
      );
    }

    testWidgets('shows on keyboard focus and hides when focus leaves', (
      tester,
    ) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      final node = FocusNode();
      final other = FocusNode();
      addTearDown(node.dispose);
      addTearDown(other.dispose);
      await pumpSDGA(tester, app(showOnFocus: true, node: node, other: other));

      node.requestFocus();
      await tester.pumpAndSettle();
      expect(find.text('Tip'), findsOneWidget);

      // Stays up: a focus-shown tooltip doesn't time out.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('Tip'), findsOneWidget);

      other.requestFocus();
      await tester.pumpAndSettle();
      expect(find.text('Tip'), findsNothing);
    });

    testWidgets('null falls back to TooltipThemeData.showOnFocus', (
      tester,
    ) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      final node = FocusNode();
      addTearDown(node.dispose);
      await pumpSDGA(
        tester,
        TooltipTheme(
          data: const TooltipThemeData(showOnFocus: true),
          child: app(showOnFocus: null, node: node),
        ),
      );
      node.requestFocus();
      await tester.pumpAndSettle();
      expect(find.text('Tip'), findsOneWidget);

      // Without the theme, null means false.
      node.unfocus();
      await tester.pumpAndSettle();
      await pumpSDGA(tester, app(showOnFocus: null, node: node));
      node.requestFocus();
      await tester.pumpAndSettle();
      expect(find.text('Tip'), findsNothing);
    });

    testWidgets('Escape dismisses it without moving focus', (tester) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      final node = FocusNode();
      addTearDown(node.dispose);
      await pumpSDGA(tester, app(showOnFocus: true, node: node));

      node.requestFocus();
      await tester.pumpAndSettle();
      expect(find.text('Tip'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Tip'), findsNothing);
      expect(node.hasPrimaryFocus, isTrue);
    });

    testWidgets('does not show for touch focus', (tester) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      final node = FocusNode();
      addTearDown(node.dispose);
      await pumpSDGA(tester, app(showOnFocus: true, node: node));

      node.requestFocus();
      await tester.pumpAndSettle();
      expect(find.text('Tip'), findsNothing);
    });

    testWidgets('defaults to null, off without a theme', (tester) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      final node = FocusNode();
      addTearDown(node.dispose);
      await pumpSDGA(tester, app(showOnFocus: false, node: node));
      expect(
        const SDGATooltip(body: Text('x'), child: SizedBox()).showOnFocus,
        isNull,
      );

      node.requestFocus();
      await tester.pumpAndSettle();
      expect(find.text('Tip'), findsNothing);
    });
  });
}
