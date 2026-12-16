// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

/// Steps with a long title and description, so they wrap in a narrow
/// vertical stepper (more so at 2x text). A horizontal stepper doesn't wrap,
/// so it gets shorter labels to fit the test surface.
List<SDGAStep> _steps([Axis direction = Axis.vertical]) =>
    direction == Axis.vertical
    ? [
        SDGAStep(
          title: 'Personal information',
          description: 'Your name, national ID and date of birth',
        ),
        SDGAStep(title: 'Address'),
        SDGAStep(
          title: 'Documents and attachments for the request',
          description: 'Upload a copy of the ID',
        ),
        SDGAStep(description: 'Only a description'),
        SDGAStep(),
      ]
    : [
        SDGAStep(title: 'Personal info', description: 'Name and ID'),
        SDGAStep(title: 'Address'),
        SDGAStep(title: 'Documents', description: 'Upload the ID'),
        SDGAStep(description: 'Description'),
        SDGAStep(),
      ];

SDGAStepper _stepper(Axis direction, SDGAStepperStyle style) => SDGAStepper(
  direction: direction,
  style: style,
  currentStepIndex: 1,
  steps: _steps(direction),
);

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  required TextDirection textDirection,
  required double textScale,
}) => pumpSDGA(
  tester,
  child,
  textDirection: textDirection,
  surfaceSize: const Size(2400, 4000),
  settle: true,
  mediaQuery: (m) => m.copyWith(textScaler: TextScaler.linear(textScale)),
);

RenderBox _box(WidgetTester tester) =>
    tester.renderObject<RenderBox>(find.byType(SDGAStepper));

void main() {
  for (final direction in Axis.values) {
    for (final style in SDGAStepperStyle.values) {
      for (final textDirection in TextDirection.values) {
        for (final textScale in [1.0, 2.0]) {
          final name =
              '${direction.name} ${style.name} ${textDirection.name} '
              '${textScale}x';

          testWidgets('$name: intrinsic sizes match the laid-out size', (
            tester,
          ) async {
            // Unbounded in both axes: nothing wraps.
            await _pump(
              tester,
              UnconstrainedBox(
                alignment: AlignmentDirectional.topStart,
                child: _stepper(direction, style),
              ),
              textDirection: textDirection,
              textScale: textScale,
            );
            final box = _box(tester);
            final size = box.size;
            expect(box.getMaxIntrinsicWidth(double.infinity), size.width);
            expect(box.getMaxIntrinsicHeight(double.infinity), size.height);
            expect(box.getMinIntrinsicHeight(double.infinity), size.height);
            expect(box.getMaxIntrinsicHeight(size.width), size.height);
            expect(box.getMinIntrinsicHeight(size.width), size.height);
            expect(box.getMaxIntrinsicWidth(size.height), size.width);
            if (direction == Axis.horizontal) {
              // Labels never wrap in a horizontal stepper.
              expect(box.getMinIntrinsicWidth(size.height), size.width);
            } else {
              expect(
                box.getMinIntrinsicWidth(size.height),
                lessThanOrEqualTo(size.width),
              );
            }
            expect(box.getDryLayout(const BoxConstraints()), size);
            expect(tester.takeException(), isNull);
          });

          if (direction == Axis.vertical) {
            testWidgets('$name: wrapped labels: intrinsic height matches', (
              tester,
            ) async {
              const double width = 220;
              await _pump(
                tester,
                Align(
                  alignment: AlignmentDirectional.topStart,
                  child: SizedBox(
                    width: width,
                    child: UnconstrainedBox(
                      constrainedAxis: Axis.horizontal,
                      alignment: AlignmentDirectional.topStart,
                      child: _stepper(direction, style),
                    ),
                  ),
                ),
                textDirection: textDirection,
                textScale: textScale,
              );
              final box = _box(tester);
              final size = box.size;
              expect(size.width, lessThanOrEqualTo(width));
              expect(box.getMinIntrinsicHeight(width), size.height);
              expect(box.getMaxIntrinsicHeight(width), size.height);
              expect(
                box.getDryLayout(const BoxConstraints(maxWidth: width)),
                size,
              );
              // Taller than the unwrapped stepper.
              expect(
                size.height,
                greaterThan(box.getMaxIntrinsicHeight(double.infinity)),
              );
              expect(tester.takeException(), isNull);
            });
          }

          testWidgets('$name: no overflow under IntrinsicHeight', (
            tester,
          ) async {
            await _pump(
              tester,
              SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: direction == Axis.vertical ? 260 : null,
                      child: IntrinsicHeight(child: _stepper(direction, style)),
                    ),
                  ],
                ),
              ),
              textDirection: textDirection,
              textScale: textScale,
            );
            expect(tester.takeException(), isNull);
          });

          testWidgets('$name: no overflow under IntrinsicWidth', (
            tester,
          ) async {
            await _pump(
              tester,
              UnconstrainedBox(
                alignment: AlignmentDirectional.topStart,
                child: IntrinsicWidth(child: _stepper(direction, style)),
              ),
              textDirection: textDirection,
              textScale: textScale,
            );
            expect(tester.takeException(), isNull);
          });

          testWidgets(
            '$name: no overflow in SliverFillRemaining(hasScrollBody: false)',
            (tester) async {
              await _pump(
                tester,
                SizedBox(
                  width: direction == Axis.vertical ? 260 : null,
                  height: 200,
                  child: CustomScrollView(
                    slivers: [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Align(
                          alignment: AlignmentDirectional.topStart,
                          child: _stepper(direction, style),
                        ),
                      ),
                    ],
                  ),
                ),
                textDirection: textDirection,
                textScale: textScale,
              );
              expect(tester.takeException(), isNull);
              // The sliver is as tall as the stepper (it scrolls), so the
              // stepper isn't squeezed.
              final box = _box(tester);
              expect(
                box.size.height,
                box.getMaxIntrinsicHeight(box.size.width),
              );
            },
          );
        }
      }
    }
  }

  testWidgets('custom constraints: intrinsic sizes match the layout', (
    tester,
  ) async {
    for (final direction in Axis.values) {
      await _pump(
        tester,
        UnconstrainedBox(
          alignment: AlignmentDirectional.topStart,
          child: SDGAStepper(
            direction: direction,
            currentStepIndex: 0,
            constraints: const BoxConstraints(minWidth: 120, maxWidth: 160),
            steps: _steps(direction),
          ),
        ),
        textDirection: TextDirection.ltr,
        textScale: 1,
      );
      final box = _box(tester);
      final size = box.size;
      expect(box.getMaxIntrinsicWidth(double.infinity), size.width);
      expect(box.getMinIntrinsicWidth(double.infinity), size.width);
      expect(box.getMaxIntrinsicHeight(double.infinity), size.height);
      expect(box.getMinIntrinsicHeight(double.infinity), size.height);
      expect(box.getDryLayout(const BoxConstraints()), size);
      expect(tester.takeException(), isNull);
    }
  });
}
