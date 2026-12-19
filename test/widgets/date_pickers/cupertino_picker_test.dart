import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

void main() {
  group('SDGACupertinoPicker', () {
    Widget picker({FixedExtentScrollController? controller}) => SizedBox(
      height: 200,
      child: SDGACupertinoPicker(
        scrollController: controller,
        itemExtent: 32,
        onSelectedItemChanged: (_) {},
        children: [for (var i = 0; i < 10; i++) Text('item $i')],
      ),
    );

    testWidgets('tapping an item scrolls to it', (tester) async {
      final controller = FixedExtentScrollController();
      addTearDown(controller.dispose);
      await pumpSDGA(tester, picker(controller: controller));
      await tester.tap(find.text('item 2'));
      await tester.pumpAndSettle();
      expect(controller.selectedItem, 2);
    });

    testWidgets('removing the picker while a tap scrolls it does not throw', (
      tester,
    ) async {
      await pumpSDGA(tester, picker());
      await tester.tap(find.text('item 2'));
      await tester.pump(const Duration(milliseconds: 50));
      // The tap-to-scroll animation is still running.
      await pumpSDGA(tester, const SizedBox());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
