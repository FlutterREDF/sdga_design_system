import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

SemanticsNode _drawerNode(WidgetTester tester) => tester.getSemantics(
  find
      .descendant(
        of: find.byType(SDGADrawer),
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.scopesRoute == true,
        ),
      )
      .first,
);

void main() {
  testWidgets('a drawer shown by Scaffold.drawer has the dialog role', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final key = GlobalKey<ScaffoldState>();
    await pumpSDGA(
      tester,
      SDGAScaffold(
        key: key,
        drawer: SDGADrawer(
          semanticLabel: 'Main menu',
          items: [SDGADrawerItem(label: 'Home', onTap: () {})],
        ),
        body: const Text('body'),
      ),
      scaffold: false,
    );
    key.currentState!.openDrawer();
    await tester.pumpAndSettle();
    final SemanticsNode node = _drawerNode(tester);
    expect(node.role, SemanticsRole.dialog);
    expect(node.label, 'Main menu');
    handle.dispose();
  });

  testWidgets('a drawer outside a DrawerController has no dialog role', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpSDGA(
      tester,
      Row(
        children: [
          SDGADrawer(
            items: [SDGADrawerItem(label: 'Home', onTap: () {})],
          ),
        ],
      ),
      platform: TargetPlatform.android,
    );
    final SemanticsNode node = _drawerNode(tester);
    expect(node.role, SemanticsRole.none);
    // The default label still applies on Android.
    expect(node.label, isNotEmpty);
    handle.dispose();
  });
}
