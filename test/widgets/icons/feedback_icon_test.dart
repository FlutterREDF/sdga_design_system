import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

dynamic _painter(WidgetTester tester) => tester
    .widget<CustomPaint>(
      find.descendant(
        of: find.byType(SDGAFeedbackIcon),
        matching: find.byType(CustomPaint),
      ),
    )
    .painter;

void main() {
  for (final type in SDGAFeedbackIconType.values) {
    testWidgets('SDGAFeedbackIcon ${type.name} builds', (tester) async {
      await pumpSDGA(
        tester,
        SDGAFeedbackIcon(type: type, addRing: true, useTriangle: true),
      );
      expect(tester.takeException(), isNull);
    });
  }

  reviewTestWidgets(
    'Actions M9: feedback icon ring colour follows the dark theme',
    (tester) async {
      await pumpSDGA(tester, const SDGAFeedbackIcon(addRing: true));
      final Color? lightRing = _painter(tester).ringColor;
      // settle: MaterialApp animates the theme change.
      await pumpSDGA(
        tester,
        const SDGAFeedbackIcon(addRing: true),
        brightness: Brightness.dark,
        settle: true,
      );
      final Color? darkRing = _painter(tester).ringColor;
      expect(lightRing, isNotNull);
      expect(darkRing, isNot(lightRing));
    },
  );

  reviewTestWidgets('Actions L2: changing iconFillColor repaints', (
    tester,
  ) async {
    await pumpSDGA(
      tester,
      const SDGAFeedbackIcon(iconFillColor: Color(0xFFFF0000)),
    );
    final old = _painter(tester);
    await pumpSDGA(
      tester,
      const SDGAFeedbackIcon(iconFillColor: Color(0xFF0000FF)),
    );
    final current = _painter(tester);
    expect(current.shouldRepaint(old), isTrue);
  });
}
