import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

void main() {
  // The background colour SDGAAction paints for the tile.
  Color? tileColor(WidgetTester tester) {
    final box = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byType(SDGAAction),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    return (box.decoration as BoxDecoration).color;
  }

  group('SDGAListTile.statesController', () {
    testWidgets('reports hovered, pressed and disabled', (tester) async {
      final controller = WidgetStatesController();
      addTearDown(controller.dispose);
      await pumpSDGA(
        tester,
        Center(
          child: SDGAListTile(
            statesController: controller,
            title: const Text('A'),
            onTap: () {},
          ),
        ),
      );
      expect(controller.value, isEmpty);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('A')));
      await tester.pump();
      expect(controller.value, contains(WidgetState.hovered));

      final touch = await tester.startGesture(tester.getCenter(find.text('A')));
      await tester.pump();
      expect(controller.value, contains(WidgetState.pressed));
      await touch.up();
      await tester.pumpAndSettle();
      expect(controller.value, isNot(contains(WidgetState.pressed)));

      await pumpSDGA(
        tester,
        Center(
          child: SDGAListTile(
            statesController: controller,
            enabled: false,
            title: const Text('A'),
            onTap: () {},
          ),
        ),
      );
      expect(controller.value, contains(WidgetState.disabled));
    });

    testWidgets('states set on the controller drive the SDGA styling', (
      tester,
    ) async {
      final controller = WidgetStatesController();
      addTearDown(controller.dispose);
      await pumpSDGA(
        tester,
        Center(
          child: SDGAListTile(
            statesController: controller,
            title: const Text('A'),
            onTap: () {},
          ),
        ),
      );
      final colors = colorsOf(tester);
      expect(tileColor(tester), isNull);

      controller.update(WidgetState.hovered, true);
      await tester.pumpAndSettle();
      expect(tileColor(tester), colors.buttons.backgroundNeutralHovered);

      controller.update(WidgetState.pressed, true);
      await tester.pumpAndSettle();
      expect(tileColor(tester), colors.buttons.backgroundNeutralPressed);

      controller.update(WidgetState.pressed, false);
      controller.update(WidgetState.hovered, false);
      await tester.pumpAndSettle();
      expect(tileColor(tester), isNull);
    });

    testWidgets('SDGACheckboxListTile and SDGASwitchListTile pass it through', (
      tester,
    ) async {
      final checkbox = WidgetStatesController();
      final switchController = WidgetStatesController();
      addTearDown(checkbox.dispose);
      addTearDown(switchController.dispose);
      await pumpSDGA(
        tester,
        Column(
          children: [
            SDGACheckboxListTile(
              statesController: checkbox,
              value: false,
              onChanged: (_) {},
              title: const Text('Checkbox'),
            ),
            SDGASwitchListTile(
              statesController: switchController,
              value: false,
              onChanged: null,
              title: const Text('Switch'),
            ),
          ],
        ),
      );
      expect(checkbox.value, isNot(contains(WidgetState.disabled)));
      expect(switchController.value, contains(WidgetState.disabled));

      final touch = await tester.startGesture(
        tester.getCenter(find.text('Checkbox')),
      );
      await tester.pump();
      expect(checkbox.value, contains(WidgetState.pressed));
      await touch.up();
      await tester.pumpAndSettle();
    });
  });

  testWidgets('SDGARadioListTile passes its statesController to the tile', (
    tester,
  ) async {
    final controller = WidgetStatesController();
    addTearDown(controller.dispose);
    await pumpSDGA(
      tester,
      Center(
        child: RadioGroup<int>(
          groupValue: 0,
          onChanged: (_) {},
          child: SDGARadioListTile<int>(
            value: 1,
            statesController: controller,
            title: const Text('A'),
          ),
        ),
      ),
    );
    final touch = await tester.startGesture(tester.getCenter(find.text('A')));
    await tester.pump();
    expect(controller.value, contains(WidgetState.pressed));
    await touch.up();
    await tester.pumpAndSettle();
  });
}
