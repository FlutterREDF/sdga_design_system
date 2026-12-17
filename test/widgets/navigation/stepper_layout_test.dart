// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

List<SDGAStep> _steps(int count) => [
  for (var i = 0; i < count; i++) SDGAStep(title: 'Step ${i + 1}'),
];

void main() {
  group('a vertical stepper wider than its steps', () {
    for (final textDirection in TextDirection.values) {
      testWidgets('puts the steps at the start edge (${textDirection.name})', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 600,
              child: SDGAStepper(
                direction: Axis.vertical,
                currentStepIndex: 1,
                steps: _steps(3),
              ),
            ),
          ),
          textDirection: textDirection,
          surfaceSize: const Size(800, 600),
          settle: true,
        );
        final Rect stepper = tester.getRect(find.byType(SDGAStepper));
        final Rect title = tester.getRect(find.text('Step 1'));
        expect(stepper.width, 600);
        if (textDirection == TextDirection.rtl) {
          expect(title.right, greaterThan(stepper.right - 100));
        } else {
          expect(title.left, lessThan(stepper.left + 100));
        }
      });
    }
  });

  group('scrolling to the current step', () {
    Widget page({
      required double gapBefore,
      required int current,
      double gapAfter = 2000,
    }) => SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: gapBefore),
          SDGAStepper(
            direction: Axis.vertical,
            currentStepIndex: current,
            steps: _steps(12),
          ),
          SizedBox(height: gapAfter),
        ],
      ),
    );

    double offset(WidgetTester tester) =>
        tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels;

    testWidgets('doesn\'t scroll the page when the step is in view', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        page(gapBefore: 100, current: 1),
        surfaceSize: const Size(400, 800),
        settle: true,
      );
      expect(offset(tester), 0);
    });

    testWidgets('doesn\'t scroll the page to a stepper out of view', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        page(gapBefore: 1500, current: 8),
        surfaceSize: const Size(400, 800),
        settle: true,
      );
      expect(offset(tester), 0);
    });

    testWidgets('scrolls to a hidden step of a stepper in view', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        page(gapBefore: 0, current: 11),
        surfaceSize: const Size(400, 400),
        settle: true,
      );
      expect(offset(tester), greaterThan(0));
      expect(
        tester.getRect(find.text('Step 12')).bottom,
        lessThanOrEqualTo(400),
      );
    });

    testWidgets(
      'a horizontal stepper scrolls its own scroll view, not the page',
      (tester) async {
        await pumpSDGA(
          tester,
          SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 1500),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SDGAStepper(currentStepIndex: 0, steps: _steps(12)),
                ),
              ],
            ),
          ),
          surfaceSize: const Size(400, 800),
          settle: true,
        );
        final page = tester.state<ScrollableState>(
          find.byType(Scrollable).first,
        );
        page.position.jumpTo(page.position.maxScrollExtent);
        await tester.pump();

        await pumpSDGA(
          tester,
          SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 1500),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SDGAStepper(currentStepIndex: 11, steps: _steps(12)),
                ),
              ],
            ),
          ),
          surfaceSize: const Size(400, 800),
          settle: true,
        );
        final row = tester.state<ScrollableState>(find.byType(Scrollable).last);
        expect(row.position.pixels, greaterThan(0));
        expect(page.position.pixels, page.position.maxScrollExtent);
      },
    );
  });
}
