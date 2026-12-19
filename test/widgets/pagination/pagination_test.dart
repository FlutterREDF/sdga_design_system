import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

void main() {
  testWidgets('tapping a page number reports it', (tester) async {
    int? page;
    await pumpSDGA(
      tester,
      SizedBox(
        width: 400,
        child: SDGAPagination(
          currentPage: 1,
          totalPageCount: 5,
          onPageChange: (p) => page = p,
        ),
      ),
    );
    await tester.tap(find.text('3'));
    expect(page, 3);
  });

  reviewTestWidgets(
    'Actions M8: pagination in a Row (unbounded width) builds',
    (tester) async {
      await pumpSDGA(
        tester,
        Row(
          children: [
            const Text('Page'),
            SDGAPagination(
              currentPage: 1,
              totalPageCount: 5,
              onPageChange: (_) {},
            ),
          ],
        ),
      );
      expect(tester.takeException(), isNull);
    },
  );

  reviewTestWidgets(
    'Actions L8: every pagination control is a labelled button',
    (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SizedBox(
          width: 400,
          child: SDGAPagination(
            currentPage: 2,
            totalPageCount: 5,
            onPageChange: (_) {},
          ),
        ),
      );
      final tappable = allSemanticsNodes(tester)
          .map((n) => n.getSemanticsData())
          .where((d) => d.hasAction(SemanticsAction.tap))
          .toList();
      expect(
        tappable.length,
        greaterThanOrEqualTo(6),
      ); // prev, 1..5 (minus current), next
      for (final d in tappable) {
        expect(d.label, isNotEmpty);
        expect(d.flagsCollection.isButton, isTrue, reason: d.label);
      }
      handle.dispose();
    },
  );

  testWidgets(
    'Actions L8: arrows use the localized previous/next page labels',
    (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SizedBox(
          width: 400,
          child: SDGAPagination(
            currentPage: 2,
            totalPageCount: 5,
            onPageChange: (_) {},
          ),
        ),
      );
      final l10n = MaterialLocalizations.of(scaffoldContext(tester));
      expect(find.bySemanticsLabel(l10n.previousPageTooltip), findsOneWidget);
      expect(find.bySemanticsLabel(l10n.nextPageTooltip), findsOneWidget);
      handle.dispose();
    },
  );
}
