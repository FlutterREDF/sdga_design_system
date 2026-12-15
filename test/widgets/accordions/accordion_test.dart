import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

void main() {
  testWidgets('opening an accordion closes the previous one', (tester) async {
    final calls = <(int, bool)>[];
    await pumpSDGA(
      tester,
      SingleChildScrollView(
        child: SDGAAccordionList<int>(
          initialOpenAccordionValue: 1,
          expansionCallback: (i, e) => calls.add((i, e)),
          children: const [
            SDGAAccordion(value: 1, title: Text('One'), body: Text('Body 1')),
            SDGAAccordion(value: 2, title: Text('Two'), body: Text('Body 2')),
          ],
        ),
      ),
      settle: true,
    );
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    expect(calls, [(0, false), (1, true)]);
  });

  reviewTestWidgets(
    'Actions L7: flushPadding + flushEndPadding removes the end padding',
    (tester) async {
      await pumpSDGA(
        tester,
        const SingleChildScrollView(
          child: SDGAAccordionList<int>(
            initialOpenAccordionValue: 1,
            flushPadding: true,
            flushEndPadding: true,
            children: [
              SDGAAccordion(
                value: 1,
                title: Text('One'),
                body: SizedBox(
                  key: Key('body'),
                  height: 10,
                  width: double.infinity,
                ),
              ),
            ],
          ),
        ),
        settle: true,
      );
      final list = tester.getRect(find.byType(SDGAAccordionList<int>));
      final body = tester.getRect(find.byKey(const Key('body')));
      expect(body.left, moreOrLessEquals(list.left));
      expect(body.right, moreOrLessEquals(list.right));
    },
  );
}
