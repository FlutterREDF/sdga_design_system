import 'package:material_ui/material_ui.dart';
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

  group('allowMultipleOpen', () {
    /// Whether each accordion of the list is open, in order.
    List<bool> openStates(WidgetTester tester) => tester
        .widgetList<AnimatedCrossFade>(find.byType(AnimatedCrossFade))
        .map((fade) => fade.crossFadeState == CrossFadeState.showSecond)
        .toList();

    Widget list({
      bool allowMultipleOpen = true,
      int? initialOpenAccordionValue,
      Set<int> initialOpenAccordionValues = const {},
      SDGAAccordionCallback? expansionCallback,
    }) => SingleChildScrollView(
      child: SDGAAccordionList<int>(
        allowMultipleOpen: allowMultipleOpen,
        initialOpenAccordionValue: initialOpenAccordionValue,
        initialOpenAccordionValues: initialOpenAccordionValues,
        expansionCallback: expansionCallback,
        children: const [
          SDGAAccordion(value: 1, title: Text('One'), body: Text('Body 1')),
          SDGAAccordion(value: 2, title: Text('Two'), body: Text('Body 2')),
          SDGAAccordion(value: 3, title: Text('Three'), body: Text('Body 3')),
        ],
      ),
    );

    testWidgets('several accordions open together; the callback is only '
        'called for the pressed one', (tester) async {
      final calls = <(int, bool)>[];
      await pumpSDGA(
        tester,
        list(expansionCallback: (i, e) => calls.add((i, e))),
        settle: true,
      );
      expect(openStates(tester), [false, false, false]);
      await tester.tap(find.text('One'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Three'));
      await tester.pumpAndSettle();
      expect(openStates(tester), [true, false, true]);
      await tester.tap(find.text('One'));
      await tester.pumpAndSettle();
      expect(openStates(tester), [false, false, true]);
      expect(calls, [(0, true), (2, true), (0, false)]);
    });

    testWidgets('initialOpenAccordionValues and initialOpenAccordionValue '
        'start open together', (tester) async {
      await pumpSDGA(
        tester,
        list(initialOpenAccordionValue: 1, initialOpenAccordionValues: {3}),
        settle: true,
      );
      expect(openStates(tester), [true, false, true]);
    });

    testWidgets('one at a time by default, also with '
        'initialOpenAccordionValues', (tester) async {
      await pumpSDGA(
        tester,
        list(allowMultipleOpen: false, initialOpenAccordionValues: {2}),
        settle: true,
      );
      expect(openStates(tester), [false, true, false]);
      await tester.tap(find.text('One'));
      await tester.pumpAndSettle();
      expect(openStates(tester), [true, false, false]);
    });

    testWidgets('turning it off keeps only the first open accordion', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        list(initialOpenAccordionValues: {2, 3}),
        settle: true,
      );
      expect(openStates(tester), [false, true, true]);
      await pumpSDGA(tester, list(allowMultipleOpen: false), settle: true);
      expect(openStates(tester), [false, true, false]);
    });
  });
}
