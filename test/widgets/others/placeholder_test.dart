import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

void main() {
  testWidgets('placeholder shows its message', (tester) async {
    await pumpSDGA(tester, const SDGAPlaceholder(message: 'MAP'));
    expect(find.text('MAP'), findsOneWidget);
  });

  reviewTestWidgets(
      'Actions L9: fallbackHeight above 280 is used when unbounded',
      (tester) async {
    await pumpSDGA(tester,
        ListView(children: const [SDGAPlaceholder(fallbackHeight: 400)]));
    expect(tester.getSize(find.byType(SDGAPlaceholder)).height, 400);
  }, skip: 'REVIEW Actions L9');
}
