// Web-only placement tests (the code path is guarded by `kIsWeb`).
// Run with: flutter test --platform chrome test/widgets/menu/sdga_menu_web_test.dart
@TestOn('browser')
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

const _anchorKey = Key('anchor');

Widget _menu(SDGAMenuController c, {Offset? alignmentOffset}) => Align(
  alignment: const Alignment(0, 0.2),
  child: SDGAMenu(
    controller: c,
    alignmentOffset: alignmentOffset,
    buildItems: (ctx, ctrl) => [
      SDGAMenuItem(label: const Text('item'), onTap: () {}),
    ],
    builder: (ctx, ctl, child) =>
        const SizedBox(key: _anchorKey, width: 200, height: 200),
  ),
);

void main() {
  testWidgets('Navigation M3: web menu opens at open(position:)', (
    tester,
  ) async {
    final c = SDGAMenuController();
    await pumpSDGA(tester, _menu(c), surfaceSize: const Size(800, 800));
    c.open(position: const Offset(20, 100));
    await tester.pumpAndSettle();
    final anchor = tester.getRect(find.byKey(_anchorKey));
    final item = tester.getRect(find.text('item'));
    expect(item.top, greaterThanOrEqualTo(anchor.top + 100));
    expect(item.top, lessThan(anchor.bottom));
  });

  testWidgets('Navigation M3: web menu respects alignmentOffset', (
    tester,
  ) async {
    final c = SDGAMenuController();
    await pumpSDGA(
      tester,
      _menu(c, alignmentOffset: const Offset(0, 8)),
      surfaceSize: const Size(800, 800),
    );
    c.open();
    await tester.pumpAndSettle();
    final anchor = tester.getRect(find.byKey(_anchorKey));
    expect(
      tester.getRect(find.text('item')).top,
      greaterThanOrEqualTo(anchor.bottom + 8),
    );
  });

  testWidgets('SDGAMenu on web still prefers above when nothing is specified', (
    tester,
  ) async {
    final c = SDGAMenuController();
    await pumpSDGA(tester, _menu(c), surfaceSize: const Size(800, 800));
    c.open();
    await tester.pumpAndSettle();
    final anchor = tester.getRect(find.byKey(_anchorKey));
    expect(
      tester.getRect(find.text('item')).bottom,
      lessThanOrEqualTo(anchor.top),
    );
  });
}
