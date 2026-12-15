import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

void main() {
  // Found by the gallery test; not yet in REVIEW.md.
  // lib/src/widgets/navigation/sdga_tab_bar.dart:139 calls
  // _updateTabController() from initState, which calls
  // DefaultTabController.maybeOf(context) (:168). Depending on an inherited
  // widget in initState asserts, so SDGATabBar without an explicit controller
  // (the documented fallback) throws in debug.
  reviewTestWidgets('Navigation M7: SDGATabBar works under a DefaultTabController', (tester) async {
    await pumpSDGA(
      tester,
      const DefaultTabController(
        length: 3,
        child: SDGATabBar(tabs: [SDGATab(text: 'T0'), SDGATab(text: 'T1'), SDGATab(text: 'T2')]),
      ),
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('T2'));
    await tester.pumpAndSettle();
    expect(DefaultTabController.of(tester.element(find.text('T2'))).index, 2);
  }, skip: 'REVIEW Navigation M7 (new finding, not yet in REVIEW.md)');
}
