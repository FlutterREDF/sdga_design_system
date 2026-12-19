import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

void main() {
  // REVIEW Navigation M7 (found by the gallery test): SDGATabBar used to
  // look up DefaultTabController.maybeOf(context) from initState. Depending
  // on an inherited widget in initState asserts, so SDGATabBar without an
  // explicit controller (the documented fallback) threw in debug.
  reviewTestWidgets(
    'Navigation M7: SDGATabBar works under a DefaultTabController',
    (tester) async {
      await pumpSDGA(
        tester,
        const DefaultTabController(
          length: 3,
          child: SDGATabBar(
            tabs: [
              SDGATab(text: 'T0'),
              SDGATab(text: 'T1'),
              SDGATab(text: 'T2'),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('T2'));
      await tester.pumpAndSettle();
      expect(DefaultTabController.of(tester.element(find.text('T2'))).index, 2);
    },
  );
}
