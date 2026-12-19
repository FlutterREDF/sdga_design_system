import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

void main() {
  group('SDGAAppBar.automaticallyImplyActions', () {
    Future<void> pumpWithEndDrawer(WidgetTester tester, SDGAAppBar appBar) =>
        pumpSDGA(
          tester,
          SDGAScaffold(
            appBar: appBar,
            endDrawer: const Drawer(child: Text('End drawer')),
            body: const SizedBox(),
          ),
          scaffold: false,
        );

    testWidgets('defaults to an SDGA button that opens the end drawer', (
      tester,
    ) async {
      await pumpWithEndDrawer(tester, SDGAAppBar(title: const Text('T')));
      final button = find.byType(SDGAAppBarAction);
      expect(button, findsOneWidget);
      expect(
        find.byTooltip('Open navigation menu'),
        findsNothing,
        reason: 'SDGA tooltips are not Material tooltips',
      );
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text('End drawer'), findsOneWidget);
    });

    testWidgets('false leaves the actions empty', (tester) async {
      await pumpWithEndDrawer(
        tester,
        SDGAAppBar(title: const Text('T'), automaticallyImplyActions: false),
      );
      expect(find.byType(SDGAAppBarAction), findsNothing);
    });

    testWidgets('SDGAAppBar.main also accepts it', (tester) async {
      await pumpWithEndDrawer(
        tester,
        SDGAAppBar.main(
          title: const Text('T'),
          automaticallyImplyActions: false,
        ),
      );
      expect(find.byType(SDGAAppBarAction), findsNothing);
      await pumpWithEndDrawer(tester, SDGAAppBar.main(title: const Text('T')));
      expect(find.byType(SDGAAppBarAction), findsOneWidget);
    });

    testWidgets('explicit actions win over the implied button', (tester) async {
      await pumpWithEndDrawer(
        tester,
        SDGAAppBar(title: const Text('T'), actions: const [Text('Mine')]),
      );
      expect(find.text('Mine'), findsOneWidget);
      expect(find.byType(SDGAAppBarAction), findsNothing);
    });
  });

  group('SDGAAppBar.useDefaultSemanticsOrder', () {
    Future<List<String>> traversal(
      WidgetTester tester, {
      required bool useDefault,
    }) async {
      await pumpSDGA(
        tester,
        SDGAAppBar(
          useDefaultSemanticsOrder: useDefault,
          automaticallyImplyLeading: false,
          leading: Semantics(
            sortKey: const OrdinalSortKey(0),
            child: const Text('Leading'),
          ),
          title: Semantics(
            sortKey: const OrdinalSortKey(2),
            child: const Text('Title'),
          ),
          flexibleSpace: Semantics(
            sortKey: const OrdinalSortKey(1),
            child: const Text('Flexible'),
          ),
        ),
      );
      return tester.semantics
          .simulatedAccessibilityTraversal()
          .map((n) => n.label)
          .where((l) => const {'Leading', 'Title', 'Flexible'}.contains(l))
          .toList();
    }

    testWidgets('defaults to reading the flexible space last', (tester) async {
      final h = tester.ensureSemantics();
      expect(await traversal(tester, useDefault: true), [
        'Leading',
        'Title',
        'Flexible',
      ]);
      h.dispose();
    });

    testWidgets('false lets the children\'s sort keys decide', (tester) async {
      final h = tester.ensureSemantics();
      expect(await traversal(tester, useDefault: false), [
        'Leading',
        'Flexible',
        'Title',
      ]);
      h.dispose();
    });
  });
}
