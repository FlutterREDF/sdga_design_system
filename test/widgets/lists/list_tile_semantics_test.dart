import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

void main() {
  testWidgets('SDGAListTile with onTap is announced as a button', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    await pumpSDGA(
      tester,
      Center(
        child: SDGAListTile(title: const Text('A'), onTap: () {}),
      ),
    );
    expect(
      tester.getSemantics(find.text('A')),
      matchesSemantics(
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
        label: 'A',
        textDirection: TextDirection.ltr,
      ),
    );
    h.dispose();
  });

  testWidgets('SDGAListTile without onTap is not a button', (tester) async {
    final h = tester.ensureSemantics();
    await pumpSDGA(tester, const Center(child: SDGAListTile(title: Text('A'))));
    expect(
      tester.getSemantics(find.text('A')).flagsCollection.isButton,
      isFalse,
    );
    h.dispose();
  });

  testWidgets('SDGASwitchListTile is a toggle, not a button', (tester) async {
    final h = tester.ensureSemantics();
    await pumpSDGA(
      tester,
      Center(
        child: SDGASwitchListTile(
          title: const Text('S'),
          value: true,
          onChanged: (_) {},
        ),
      ),
    );
    final n = tester.getSemantics(find.text('S'));
    expect(n.flagsCollection.isButton, isFalse);
    expect(n.getSemanticsData().hasFlag(SemanticsFlag.isToggled), isTrue);
    h.dispose();
  });
}
