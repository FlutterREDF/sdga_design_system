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
      await pumpSDGA(
        tester,
        ListView(children: const [SDGAPlaceholder(fallbackHeight: 400)]),
      );
      expect(tester.getSize(find.byType(SDGAPlaceholder)).height, 400);
    },
  );

  testWidgets('Actions L9: placeholder fills a bounded slot', (tester) async {
    await pumpSDGA(
      tester,
      const Center(
        child: SizedBox(width: 300, height: 500, child: SDGAPlaceholder()),
      ),
    );
    expect(tester.getSize(find.byType(SDGAPlaceholder)), const Size(300, 500));
  });

  testWidgets('Actions L9: placeholder colours follow the dark theme', (
    tester,
  ) async {
    Color? fill() =>
        (tester
                    .widget<DecoratedBox>(
                      find.descendant(
                        of: find.byType(SDGAPlaceholder),
                        matching: find.byType(DecoratedBox),
                      ),
                    )
                    .decoration
                as BoxDecoration)
            .color;
    await pumpSDGA(tester, const SDGAPlaceholder());
    final light = fill();
    await pumpSDGA(
      tester,
      const SDGAPlaceholder(),
      brightness: Brightness.dark,
      settle: true,
    );
    expect(fill(), isNot(light));
  });
}
