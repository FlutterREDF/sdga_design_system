// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../helpers/helpers.dart';

/// Text that used to overflow its widget in a narrow space or at 2x text
/// instead of wrapping (found by the example app's 2x text tests).
void main() {
  const String long =
      'A label that is much longer than the narrow box it is given';

  MediaQueryData twoX(MediaQueryData data) =>
      data.copyWith(textScaler: const TextScaler.linear(2));

  testWidgets('a vertical SDGAStepper wraps its titles and descriptions', (
    tester,
  ) async {
    await pumpSDGA(
      tester,
      SingleChildScrollView(
        child: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 200,
            child: SDGAStepper(
              direction: Axis.vertical,
              currentStepIndex: 0,
              steps: [
                SDGAStep(title: long, description: long),
                SDGAStep(title: long, description: long),
              ],
            ),
          ),
        ),
      ),
      mediaQuery: twoX,
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(SDGAStepper)).width, 200);
  });

  testWidgets('a vertical SDGAStepper still works with an unbounded width', (
    tester,
  ) async {
    await pumpSDGA(
      tester,
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SDGAStepper(
          direction: Axis.vertical,
          currentStepIndex: 0,
          steps: [
            SDGAStep(title: 'One'),
            SDGAStep(title: 'Two'),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('SDGATag wraps a long label', (tester) async {
    await pumpSDGA(
      tester,
      const Center(
        child: SizedBox(
          width: 160,
          child: SDGATag(leadingIcon: Icon(Icons.star), label: Text(long)),
        ),
      ),
      mediaQuery: twoX,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('SDGATag keeps its natural width in an unbounded Row', (
    tester,
  ) async {
    await pumpSDGA(
      tester,
      const SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [SDGATag(label: Text('Label'))]),
      ),
    );
    expect(tester.takeException(), isNull);
    final double width = tester.getSize(find.byType(SDGATag)).width;
    expect(width, lessThan(200));
  });

  testWidgets('SDGAFilterButton wraps a long label', (tester) async {
    await pumpSDGA(
      tester,
      Center(
        child: SizedBox(
          width: 280,
          child: SDGAFilterButton(
            label: const Text(long),
            activeCount: 3,
            onPressed: () {},
          ),
        ),
      ),
      mediaQuery: twoX,
    );
    expect(tester.takeException(), isNull);
  });
}
