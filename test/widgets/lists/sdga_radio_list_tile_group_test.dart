// SDGARadioListTile inside a RadioGroup: selection, keyboard navigation and
// the deprecated groupValue/onChanged API.
import 'dart:ui' show CheckedState;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

bool _checked(WidgetTester tester, String label) =>
    tester
        .getSemantics(find.text(label))
        .getSemanticsData()
        .flagsCollection
        .isChecked ==
    CheckedState.isTrue;

void _disposeAll(List<FocusNode> nodes) {
  for (final n in nodes) {
    n.dispose();
  }
}

Widget _group({
  required int? value,
  required ValueChanged<int?> onChanged,
  required List<FocusNode> nodes,
  bool toggleable = false,
}) {
  return RadioGroup<int>(
    groupValue: value,
    onChanged: onChanged,
    child: Column(
      children: [
        for (var i = 0; i < nodes.length; i++)
          SDGARadioListTile<int>(
            value: i,
            focusNode: nodes[i],
            toggleable: toggleable,
            title: Text('Tile $i'),
          ),
      ],
    ),
  );
}

void main() {
  testWidgets('SDGARadioListTile selects through its RadioGroup ancestor', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    final nodes = List.generate(2, (_) => FocusNode());
    addTearDown(() => _disposeAll(nodes));
    int? value = 0;
    await pumpSDGA(
      tester,
      StatefulBuilder(
        builder: (context, setState) => _group(
          value: value,
          nodes: nodes,
          toggleable: true,
          onChanged: (v) => setState(() => value = v),
        ),
      ),
    );
    expect(_checked(tester, 'Tile 0'), isTrue);

    await tester.tap(find.text('Tile 1'));
    await tester.pumpAndSettle();
    expect(value, 1);
    expect(_checked(tester, 'Tile 1'), isTrue);
    expect(_checked(tester, 'Tile 0'), isFalse);

    // The trailing radio also selects through the group.
    await tester.tap(find.byType(SDGARadio<int>).first);
    await tester.pumpAndSettle();
    expect(value, 0);

    // Toggleable: tapping the selected tile clears the group value.
    await tester.tap(find.text('Tile 0'));
    await tester.pumpAndSettle();
    expect(value, isNull);
    h.dispose();
  });

  testWidgets('arrow keys move selection and focus between tiles', (
    tester,
  ) async {
    final nodes = List.generate(3, (_) => FocusNode());
    addTearDown(() => _disposeAll(nodes));
    final log = <int?>[];
    int? value = 0;
    await pumpSDGA(
      tester,
      StatefulBuilder(
        builder: (context, setState) => _group(
          value: value,
          nodes: nodes,
          onChanged: (v) {
            log.add(v);
            setState(() => value = v);
          },
        ),
      ),
    );
    nodes[0].requestFocus();
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(log, [1]);
    expect(nodes[1].hasFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(log, [1, 0, 2], reason: 'wraps around');
    expect(nodes[2].hasFocus, isTrue);
  });

  testWidgets('Tab enters the group on the selected tile and leaves it', (
    tester,
  ) async {
    final nodes = List.generate(3, (_) => FocusNode());
    addTearDown(() => _disposeAll(nodes));
    final after = FocusNode();
    addTearDown(after.dispose);
    await pumpSDGA(
      tester,
      Column(
        children: [
          _group(value: 2, nodes: nodes, onChanged: (_) {}),
          TextButton(
            focusNode: after,
            onPressed: () {},
            child: const Text('A'),
          ),
        ],
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(nodes[2].hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(after.hasFocus, isTrue);
  });

  testWidgets('enabled: false disables a tile inside a group', (tester) async {
    final log = <int?>[];
    await pumpSDGA(
      tester,
      RadioGroup<int>(
        groupValue: 0,
        onChanged: log.add,
        child: const SDGARadioListTile<int>(
          value: 1,
          enabled: false,
          title: Text('Off'),
        ),
      ),
    );
    await tester.tap(find.text('Off'));
    await tester.tap(find.byType(SDGARadio<int>));
    await tester.pumpAndSettle();
    expect(log, isEmpty);
  });

  testWidgets('without a RadioGroup the tile is unselected and disabled', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    await pumpSDGA(
      tester,
      const SDGARadioListTile<int>(value: 1, title: Text('Tile')),
    );
    expect(_checked(tester, 'Tile'), isFalse);
    await tester.tap(find.text('Tile'));
    await tester.pumpAndSettle();
    expect(_checked(tester, 'Tile'), isFalse);
    expect(tester.takeException(), isNull);
    h.dispose();
  });
}
