import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

void main() {
  testWidgets('SDGATooltip shows on long press below its target',
      (tester) async {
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
  });
}
