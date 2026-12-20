import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

const _surface = Size(800, 600);
const _bodyKey = Key('body');

/// Opens a modal whose content is an [SDGAModal] with a [bodyHeight] body.
/// Returns a flag that flips when the modal route completes.
Future<ValueNotifier<bool>> _openModal(
  WidgetTester tester, {
  double bodyHeight = 180,
  bool shouldCloseOnMinExtent = true,
  bool isDismissible = true,
  bool snap = true,
  List<Widget>? actions,
  Widget? body,
}) async {
  final closed = ValueNotifier(false);
  showSDGAModal<void>(
    context: scaffoldContext(tester),
    shouldCloseOnMinExtent: shouldCloseOnMinExtent,
    isDismissible: isDismissible,
    snap: snap,
    builder: (ctx, sc) => SingleChildScrollView(
      controller: sc,
      physics: const ClampingScrollPhysics(),
      child: SDGAModal(
        title: const Text('Title'),
        actions: actions,
        child: body ?? SizedBox(key: _bodyKey, height: bodyHeight),
      ),
    ),
  ).then((_) => closed.value = true);
  await tester.pumpAndSettle();
  return closed;
}

double _sheetHeight(WidgetTester tester) =>
    tester.getSize(find.byType(SDGADraggableScrollable)).height;

Finder get _handle => find.byWidgetPredicate(
  (w) => w is GestureDetector && w.onVerticalDragEnd != null,
);

/// Drags the desktop grab handle by [dy] slowly and releases with ~0 velocity.
Future<void> _slowHandleDrag(WidgetTester tester, double dy) async {
  final g = await tester.startGesture(tester.getCenter(_handle));
  const steps = 20;
  for (var i = 0; i < steps; i++) {
    await g.moveBy(Offset(0, dy / steps));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pump(const Duration(milliseconds: 300));
  await g.up();
  await tester.pumpAndSettle();
}

const Map<TextDirection, String> _closeLabels = {
  TextDirection.ltr: 'Close',
  TextDirection.rtl: 'إغلاق',
};

void main() {
  testWidgets('modal closes after a slow drag to min with snap', (
    tester,
  ) async {
    await pumpSDGA(tester, const SizedBox(), surfaceSize: _surface);
    final closed = ValueNotifier(false);
    showSDGAModal<void>(
      context: scaffoldContext(tester),
      builder: (context, controller) => ListView(
        shrinkWrap: true,
        controller: controller,
        children: [
          for (int i = 0; i < 6; i++)
            SizedBox(height: 50, child: Text('Item $i')),
        ],
      ),
    ).then((_) => closed.value = true);
    await tester.pumpAndSettle();
    expect(find.text('Item 0'), findsOneWidget);
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Item 0')),
    );
    for (int i = 0; i < 40; i++) {
      await gesture.moveBy(const Offset(0, 3.3));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(closed.value, isTrue);
  });

  testWidgets('modal at max does not collapse when bouncing', (tester) async {
    await pumpSDGA(tester, const SizedBox(), surfaceSize: _surface);
    final closed = ValueNotifier(false);
    showSDGAModal<void>(
      context: scaffoldContext(tester),
      shouldCloseOnMinExtent: false,
      builder: (context, controller) => ListView(
        shrinkWrap: true,
        physics: const BouncingScrollPhysics(),
        controller: controller,
        children: [
          for (int i = 0; i < 30; i++)
            SizedBox(height: 50, child: Text('Item $i')),
        ],
      ),
    ).then((_) => closed.value = true);
    await tester.pumpAndSettle();
    final Size before = tester.getSize(find.byType(ListView));
    await tester.fling(find.text('Item 0'), const Offset(0, -50), 100);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.fling(find.text('Item 2'), const Offset(0, 50), 500);
    await tester.pumpAndSettle();
    expect(closed.value, isFalse);
    expect(tester.getSize(find.byType(ListView)), before);
  });

  reviewTestWidgets('Overlays H1: dragging the sheet follows the finger 1:1', (
    tester,
  ) async {
    await pumpSDGA(tester, const SizedBox(), surfaceSize: _surface);
    await _openModal(tester, shouldCloseOnMinExtent: false);
    final g = await tester.startGesture(tester.getCenter(find.byKey(_bodyKey)));
    // Get past the touch slop first.
    for (var i = 0; i < 6; i++) {
      await g.moveBy(const Offset(0, 5));
      await tester.pump(const Duration(milliseconds: 50));
    }
    final h1 = _sheetHeight(tester);
    for (var i = 0; i < 6; i++) {
      await g.moveBy(const Offset(0, 5));
      await tester.pump(const Duration(milliseconds: 50));
    }
    final h2 = _sheetHeight(tester);
    expect(h1 - h2, moreOrLessEquals(30, epsilon: 3));
    await g.up();
    await tester.pumpAndSettle();
  });

  reviewTestWidgets('Overlays M1: the sheet resizes when its content grows', (
    tester,
  ) async {
    await pumpSDGA(tester, const SizedBox(), surfaceSize: _surface);
    final height = ValueNotifier<double>(100);
    await _openModal(
      tester,
      body: ValueListenableBuilder<double>(
        valueListenable: height,
        builder: (c, h, _) => SizedBox(key: _bodyKey, height: h),
      ),
    );
    final before = _sheetHeight(tester);
    height.value = 250;
    await tester.pumpAndSettle();
    expect(_sheetHeight(tester), moreOrLessEquals(before + 150, epsilon: 1));
    expect(
      tester.getRect(find.byKey(_bodyKey)).bottom,
      lessThanOrEqualTo(_surface.height),
    );
  });

  reviewTestWidgets(
    'Overlays M1: the sheet re-measures its content after the screen height changes',
    (tester) async {
      setSurfaceSize(tester, const Size(400, 800));
      await pumpSDGA(tester, const SizedBox());
      await _openModal(tester, bodyHeight: 200);
      final portrait = _sheetHeight(tester);
      tester.view.physicalSize = const Size(800, 400);
      await tester.pumpAndSettle();
      // Content (≈ portrait height) still fits in 400 - 56, so it is unchanged.
      expect(_sheetHeight(tester), moreOrLessEquals(portrait, epsilon: 1));
    },
  );

  reviewTestWidgets(
    'Overlays M2: desktop handle drag does not close when shouldCloseOnMinExtent is false',
    (tester) async {
      await pumpSDGA(
        tester,
        const SizedBox(),
        surfaceSize: _surface,
        platform: TargetPlatform.macOS,
      );
      final closed = await _openModal(
        tester,
        isDismissible: false,
        shouldCloseOnMinExtent: false,
      );
      expect(_handle, findsOneWidget);
      // Drag well below 80% of minSize.
      await _slowHandleDrag(tester, _sheetHeight(tester) * 0.6);
      expect(closed.value, isFalse);
      expect(find.byType(SDGAModal), findsOneWidget);
    },
  );

  testWidgets('desktop handle drag below min closes by default', (
    tester,
  ) async {
    await pumpSDGA(
      tester,
      const SizedBox(),
      surfaceSize: _surface,
      platform: TargetPlatform.macOS,
    );
    final closed = await _openModal(tester);
    await _slowHandleDrag(tester, _sheetHeight(tester) * 0.6);
    expect(closed.value, isTrue);
  });

  reviewTestWidgets('Overlays M3: the modal sheet sits above the keyboard', (
    tester,
  ) async {
    await pumpSDGA(
      tester,
      const SizedBox(),
      surfaceSize: _surface,
      mediaQuery: (m) =>
          m.copyWith(viewInsets: const EdgeInsets.only(bottom: 300)),
    );
    await _openModal(
      tester,
      bodyHeight: 80,
      actions: [SDGAButton(onPressed: () {}, child: const Text('Save'))],
    );
    expect(
      tester.getRect(find.text('Save')).bottom,
      lessThanOrEqualTo(_surface.height - 300),
    );
  });

  reviewTestWidgets(
    'Overlays M4: SDGAModal header is mirrored in RTL (close button on the left)',
    (tester) async {
      await pumpSDGA(
        tester,
        Align(
          alignment: Alignment.bottomCenter,
          child: SDGAModal(
            title: const Text('Title'),
            headerLeadingAction: SDGAButton(
              key: const Key('leading'),
              style: SDGAButtonStyle.subtle,
              size: SDGAWidgetSize.small,
              onPressed: () {},
              child: const Text('Back'),
            ),
            child: const Text('Body'),
          ),
        ),
        surfaceSize: _surface,
        textDirection: TextDirection.rtl,
      );
      final modal = tester.getRect(find.byType(SDGAModal));
      final leading = tester.getRect(find.byKey(const Key('leading')));
      final close = tester.getRect(
        find.byWidgetPredicate(
          (w) => w is SDGAButton && w.key != const Key('leading'),
        ),
      );
      expect(leading.center.dx, greaterThan(modal.center.dx));
      expect(close.center.dx, lessThan(modal.center.dx));
    },
  );

  testWidgets(
    'SDGAModal header in LTR: leading on the left, close on the right',
    (tester) async {
      await pumpSDGA(
        tester,
        Align(
          alignment: Alignment.bottomCenter,
          child: SDGAModal(
            title: const Text('Title'),
            headerLeadingAction: SDGAButton(
              key: const Key('leading'),
              onPressed: () {},
              child: const Text('Back'),
            ),
            child: const Text('Body'),
          ),
        ),
        surfaceSize: _surface,
      );
      final modal = tester.getRect(find.byType(SDGAModal));
      expect(
        tester.getRect(find.byKey(const Key('leading'))).center.dx,
        lessThan(modal.center.dx),
      );
    },
  );

  reviewTestWidgets(
    'Overlays M5: SDGAModal without actions keeps its body above the home indicator',
    (tester) async {
      await pumpSDGA(
        tester,
        const SizedBox(),
        surfaceSize: _surface,
        mediaQuery: (m) => m.copyWith(
          padding: const EdgeInsets.only(bottom: 34),
          viewPadding: const EdgeInsets.only(bottom: 34),
        ),
      );
      await _openModal(tester, body: const Text('Last line'));
      expect(
        tester.getRect(find.text('Last line')).bottom,
        lessThanOrEqualTo(_surface.height - 34),
      );
    },
  );

  reviewTestWidgets(
    'Overlays L1: SDGADraggableScrollable under tight constraints lays out without asserting',
    (tester) async {
      await pumpSDGA(
        tester,
        SizedBox.expand(
          child: SDGADraggableScrollable(
            builder: (c, sc) => SingleChildScrollView(
              controller: sc,
              child: const SizedBox(height: 100),
            ),
          ),
        ),
        surfaceSize: _surface,
      );
      expect(tester.takeException(), isNull);
    },
  );

  reviewTestWidgets(
    'Overlays L1: first layout honours padding.bottom like later layouts',
    (tester) async {
      await pumpSDGA(
        tester,
        Align(
          alignment: Alignment.bottomCenter,
          child: SDGADraggableScrollable(
            padding: const EdgeInsets.only(top: 56, bottom: 40),
            builder: (c, sc) => SingleChildScrollView(
              controller: sc,
              child: const SizedBox(height: 2000),
            ),
          ),
        ),
        surfaceSize: _surface,
      );
      final first = _sheetHeight(tester);
      tester
          .renderObject(find.byType(SDGADraggableScrollable))
          .markNeedsLayout();
      await tester.pump();
      final second = _sheetHeight(tester);
      expect(first, second);
      expect(first, lessThanOrEqualTo(_surface.height - 56 - 40));
    },
  );

  reviewTestWidgets(
    'Overlays L2: default top gap clears a status bar taller than 56px',
    (tester) async {
      await pumpSDGA(
        tester,
        const SizedBox(),
        surfaceSize: const Size(400, 800),
        mediaQuery: (m) => m.copyWith(
          padding: const EdgeInsets.only(top: 62),
          viewPadding: const EdgeInsets.only(top: 62),
        ),
      );
      await _openModal(tester, bodyHeight: 2000);
      expect(
        tester.getRect(find.byType(SDGADraggableScrollable)).top,
        greaterThanOrEqualTo(62),
      );
    },
  );

  reviewTestWidgets(
    'Overlays L3: replacing SDGAModal content after a drag does not touch a disposed controller',
    (tester) async {
      await pumpSDGA(
        tester,
        const SizedBox(),
        surfaceSize: _surface,
        platform: TargetPlatform.macOS,
      );
      final loading = ValueNotifier(false);
      showSDGAModal<void>(
        context: scaffoldContext(tester),
        shouldCloseOnMinExtent: false,
        builder: (ctx, sc) => ValueListenableBuilder<bool>(
          valueListenable: loading,
          builder: (c, isLoading, _) => isLoading
              ? const SizedBox(height: 100, child: Text('Loading'))
              : SingleChildScrollView(
                  controller: sc,
                  child: const SDGAModal(
                    title: Text('Title'),
                    child: SizedBox(height: 200),
                  ),
                ),
        ),
      );
      await tester.pumpAndSettle();
      // A small drag makes the sheet track an explicit size.
      await _slowHandleDrag(tester, 20);
      loading.value = true;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Loading'), findsOneWidget);
    },
  );

  reviewTestWidgets(
    'Overlays L4: desktop snap releases just below min settle at min, not max',
    (tester) async {
      await pumpSDGA(
        tester,
        const SizedBox(),
        surfaceSize: _surface,
        platform: TargetPlatform.macOS,
      );
      await _openModal(tester, bodyHeight: 200, shouldCloseOnMinExtent: false);
      final maxHeight = _sheetHeight(tester);
      final minHeight = maxHeight - 0.1 * _surface.height;
      // Drag to ~90% of the min size (above the 80% close threshold).
      await _slowHandleDrag(tester, (maxHeight - minHeight * 0.9) + kTouchSlop);
      expect(_sheetHeight(tester), moreOrLessEquals(minHeight, epsilon: 2));
    },
  );

  for (final MapEntry(key: direction, value: close) in _closeLabels.entries) {
    testWidgets(
      'the close button is announced as "$close" (${direction.name})',
      (tester) async {
        final handle = tester.ensureSemantics();
        await pumpSDGA(tester, const SizedBox(), textDirection: direction);
        showSDGAModal<void>(
          context: scaffoldContext(tester),
          builder: (ctx, sc) => SingleChildScrollView(
            controller: sc,
            child: const SDGAModal(title: Text('Title'), child: SizedBox()),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.getSemantics(find.bySemanticsLabel(close)),
          containsSemantics(isButton: true, label: close, hasTapAction: true),
        );
        handle.dispose();
      },
    );
  }
}
