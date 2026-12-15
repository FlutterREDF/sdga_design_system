import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

BoxDecoration _decoration(WidgetTester tester, Finder tag) => tester
    .widgetList<Container>(
      find.descendant(of: tag, matching: find.byType(Container)),
    )
    .map((c) => c.decoration)
    .whereType<BoxDecoration>()
    .first;

void main() {
  testWidgets('status tags are pill-shaped', (tester) async {
    await pumpSDGA(tester, const SDGATag.status(label: Text('OK')));
    expect(
      _decoration(tester, find.byType(SDGATag)).borderRadius,
      const BorderRadius.all(Radius.circular(SDGANumbers.radiusFull)),
    );
  });

  testWidgets('ghost status tags have no background', (tester) async {
    await pumpSDGA(
      tester,
      const SDGATag.status(label: Text('OK'), style: SDGATagStyle.ghost),
    );
    expect(_decoration(tester, find.byType(SDGATag)).color, isNull);
  });

  reviewTestWidgets(
    'Actions L1: customStatus renders like a status tag and honours style',
    (tester) async {
      await pumpSDGA(
        tester,
        const SDGATag.customStatus(
          label: Text('Custom'),
          backgroundColor: Color(0xFF6A1B9A),
          textColor: Color(0xFFFFFFFF),
          dotColor: Color(0xFFFFFFFF),
          style: SDGATagStyle.ghost,
        ),
      );
      final d = _decoration(tester, find.byType(SDGATag));
      expect(d.color, isNull, reason: 'ghost has no background');
      expect(d.border, isNull, reason: 'status tags have no border');
      expect(
        d.borderRadius,
        const BorderRadius.all(Radius.circular(SDGANumbers.radiusFull)),
      );
    },
  );
}
