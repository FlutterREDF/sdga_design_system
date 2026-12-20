import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

void main() {
  group('SDGAAction tertiary (middle) button', () {
    Future<TestGesture> middleClick(WidgetTester tester) async {
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('a'))),
        kind: PointerDeviceKind.mouse,
        buttons: kTertiaryButton,
      );
      await tester.pump();
      return gesture;
    }

    testWidgets('calls onTertiaryTapDown and onTertiaryTapUp', (tester) async {
      final List<String> log = <String>[];
      final List<bool> highlights = <bool>[];
      await pumpSDGA(
        tester,
        Center(
          child: SDGAAction(
            key: const Key('a'),
            onTertiaryTapDown: (_) => log.add('down'),
            onTertiaryTapUp: (_) => log.add('up'),
            onTertiaryTapCancel: () => log.add('cancel'),
            onHighlightChanged: highlights.add,
            child: const SizedBox(width: 40, height: 40),
          ),
        ),
      );
      final TestGesture gesture = await middleClick(tester);
      expect(log, <String>['down']);
      await gesture.up();
      await tester.pump();
      expect(log, <String>['down', 'up']);
      expect(highlights, <bool>[true, false]);
    });

    testWidgets('calls onTertiaryTapCancel when the pointer moves away', (
      tester,
    ) async {
      final List<String> log = <String>[];
      await pumpSDGA(
        tester,
        Center(
          child: SDGAAction(
            key: const Key('a'),
            onTertiaryTapDown: (_) => log.add('down'),
            onTertiaryTapUp: (_) => log.add('up'),
            onTertiaryTapCancel: () => log.add('cancel'),
            child: const SizedBox(width: 40, height: 40),
          ),
        ),
      );
      final TestGesture gesture = await middleClick(tester);
      await gesture.moveBy(const Offset(200, 200));
      await tester.pump();
      await gesture.up();
      await tester.pump();
      expect(log, <String>['down', 'cancel']);
    });

    testWidgets('tertiary callbacks alone enable the action', (tester) async {
      await pumpSDGA(
        tester,
        Center(
          child: SDGAAction(
            key: const Key('a'),
            onTertiaryTapUp: (_) {},
            child: const SizedBox(width: 40, height: 40),
          ),
        ),
      );
      final Focus focus = tester.widget<Focus>(
        find
            .descendant(
              of: find.byKey(const Key('a')),
              matching: find.byType(Focus),
            )
            .first,
      );
      expect(focus.canRequestFocus, isTrue);
    });
  });
}
