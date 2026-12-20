import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

void main() {
  testWidgets('SDGAScaffold: a GlobalKey<ScaffoldState> opens the drawer', (
    tester,
  ) async {
    final key = GlobalKey<ScaffoldState>();
    await pumpSDGA(
      tester,
      SDGAScaffold(
        key: key,
        drawer: SDGADrawer(
          items: [SDGADrawerItem(label: 'Home', onTap: () {})],
        ),
        body: const Text('body'),
      ),
      scaffold: false,
    );
    expect(key.currentState, isNotNull);
    expect(key.currentState!.isDrawerOpen, isFalse);
    key.currentState!.openDrawer();
    await tester.pumpAndSettle();
    expect(key.currentState!.isDrawerOpen, isTrue);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('SDGAScaffold: other key types stay on the SDGAScaffold', (
    tester,
  ) async {
    const key = ValueKey('scaffold');
    await pumpSDGA(
      tester,
      const SDGAScaffold(key: key, body: Text('body')),
      scaffold: false,
    );
    expect(tester.widget(find.byKey(key)), isA<SDGAScaffold>());
  });
}
