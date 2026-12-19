import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

const _surface = Size(390, 700);

/// A pinned [SDGAModal] with [items] 50px rows and a "Save" action.
SDGAModal _pinnedModal({
  int items = 40,
  ScrollController? scrollController,
  List<Widget>? actions,
}) => SDGAModal(
  pinActions: true,
  scrollController: scrollController,
  title: const Text('Title'),
  actions: actions ?? [SDGAButton(onPressed: () {}, child: const Text('Save'))],
  child: Column(
    children: [
      for (int i = 0; i < items; i++)
        SizedBox(height: 50, child: Text('Item $i')),
    ],
  ),
);

Future<void> _openPinned(
  WidgetTester tester, {
  int items = 40,
  bool snap = true,
  Widget? Function(ScrollController)? content,
}) async {
  showSDGAModal<void>(
    context: scaffoldContext(tester),
    snap: snap,
    builder: (context, controller) =>
        content?.call(controller) ?? _pinnedModal(items: items),
  );
  await tester.pumpAndSettle();
}

Rect _saveRect(WidgetTester tester) =>
    tester.getRect(find.widgetWithText(SDGAButton, 'Save'));

void main() {
  group('SDGAModal.pinActions', () {
    testWidgets('keeps the actions visible below long content', (tester) async {
      await pumpSDGA(tester, const SizedBox(), surfaceSize: _surface);
      await _openPinned(tester);
      expect(tester.takeException(), isNull);
      final Rect save = _saveRect(tester);
      // Above the 16px bottom padding, at the bottom of the screen.
      expect(save.bottom, _surface.height - SDGANumbers.spacingXL);
      // The last item is below the fold, but the content scrolls to it while
      // the actions stay where they are.
      expect(find.text('Item 39').hitTestable(), findsNothing);
      await tester.drag(find.text('Item 3'), const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(find.text('Item 39').hitTestable(), findsOneWidget);
      expect(_saveRect(tester), save);
      expect(
        tester.getRect(find.text('Item 39')).bottom,
        lessThanOrEqualTo(save.top),
      );
    });

    testWidgets('draws a divider above the actions', (tester) async {
      await pumpSDGA(tester, const SizedBox(), surfaceSize: _surface);
      await _openPinned(tester, items: 2);
      final DecoratedBox footer = tester.widget(
        find
            .ancestor(
              of: find.widgetWithText(SDGAButton, 'Save'),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final Border border =
          (footer.decoration as BoxDecoration).border! as Border;
      expect(border.top.color, colorsOf(tester).borders.neutralPrimary);
    });

    testWidgets('a short modal is as tall as its content', (tester) async {
      await pumpSDGA(tester, const SizedBox(), surfaceSize: _surface);
      await _openPinned(tester, items: 2);
      final double sheet = tester
          .getSize(find.byType(SDGADraggableScrollable))
          .height;
      expect(sheet, lessThan(_surface.height / 2));
      expect(_saveRect(tester).bottom, _surface.height - SDGANumbers.spacingXL);
    });

    testWidgets('stays above the keyboard and the home indicator', (
      tester,
    ) async {
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await pumpSDGA(tester, const SizedBox(), surfaceSize: _surface);
      await _openPinned(tester);
      expect(tester.takeException(), isNull);
      expect(
        _saveRect(tester).bottom,
        _surface.height - 300 - SDGANumbers.spacingXL,
      );

      // Without the keyboard, the actions keep clear of the safe area.
      tester.view.resetViewInsets();
      tester.view.padding = const FakeViewPadding(bottom: 34);
      tester.view.viewPadding = const FakeViewPadding(bottom: 34);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(_saveRect(tester).bottom, _surface.height - 34);
    });

    testWidgets('dragging the content shrinks the sheet, the actions stay', (
      tester,
    ) async {
      await pumpSDGA(tester, const SizedBox(), surfaceSize: _surface);
      await _openPinned(tester, items: 6, snap: false);
      final double maxHeight = tester
          .getSize(find.byType(SDGADraggableScrollable))
          .height;
      final Rect save = _saveRect(tester);
      // The content uses the sheet's controller, so a downward drag at the
      // top of the content drags the whole sheet.
      await tester.drag(
        find.text('Item 1'),
        const Offset(0, 40),
        touchSlopY: 0,
      );
      await tester.pumpAndSettle();
      final double height = tester
          .getSize(find.byType(SDGADraggableScrollable))
          .height;
      expect(height, lessThan(maxHeight));
      expect(height, greaterThan(maxHeight - 0.1 * _surface.height - 1));
      // The sheet is cut at the top of the content, not at the actions.
      expect(_saveRect(tester), save);
      expect(find.widgetWithText(SDGAButton, 'Save').hitTestable(), findsOne);
    });

    testWidgets('uses an explicit scroll controller', (tester) async {
      await pumpSDGA(tester, const SizedBox(), surfaceSize: _surface);
      final ScrollController controller = ScrollController();
      addTearDown(controller.dispose);
      await _openPinned(
        tester,
        content: (_) => _pinnedModal(scrollController: controller),
      );
      controller.jumpTo(200);
      await tester.pump();
      expect(controller.offset, 200);
      expect(find.text('Item 0').hitTestable(), findsNothing);
    });

    testWidgets('reports being wrapped in the sheet\'s scroll view', (
      tester,
    ) async {
      // The pre-pinActions pattern, with pinActions added.
      await pumpSDGA(tester, const SizedBox(), surfaceSize: _surface);
      await _openPinned(
        tester,
        content: (controller) => SingleChildScrollView(
          controller: controller,
          child: _pinnedModal(),
        ),
      );
      final Object? error = tester.takeException();
      expect(error, isA<FlutterError>());
      expect(
        error.toString(),
        contains('pinActions: true was placed in a vertical scroll view'),
      );
      // The sheet's controller is attached once (to the outer scroll view),
      // so scrolling the content still works.
      await tester.drag(find.text('Item 3'), const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Item 39').hitTestable(), findsOneWidget);
    });

    testWidgets('takes its content height in an unbounded parent', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        SingleChildScrollView(child: _pinnedModal(items: 3)),
        surfaceSize: _surface,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Item 2'), findsOneWidget);
      expect(
        tester.getSize(find.byType(SDGAModal)).height,
        lessThan(_surface.height / 2),
      );
    });

    testWidgets('answers intrinsic size queries', (tester) async {
      await pumpSDGA(
        tester,
        CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: IntrinsicHeight(child: _pinnedModal(items: 3)),
            ),
          ],
        ),
        surfaceSize: _surface,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Save'), findsOneWidget);
    });

    for (final c in SDGATestConfig.all) {
      testWidgets('lays out at 2x text with stacked actions [$c]', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          const SizedBox(),
          surfaceSize: _surface,
          brightness: c.brightness,
          textDirection: c.textDirection,
          mediaQuery: (m) => m.copyWith(textScaler: const TextScaler.linear(2)),
        );
        await _openPinned(
          tester,
          content: (_) => _pinnedModal(
            actions: [
              SDGAButton(onPressed: () {}, child: const Text('Save')),
              SDGAButton(
                style: SDGAButtonStyle.secondaryOutline,
                onPressed: () {},
                child: const Text('Cancel'),
              ),
            ],
          ),
        );
        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(find.text('Cancel')).bottom,
          lessThanOrEqualTo(_surface.height),
        );
      });
    }
  });
}
