import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

Color? _cardBackground(WidgetTester tester, Finder card) {
  final boxes = tester.widgetList<DecoratedBox>(
      find.descendant(of: card, matching: find.byType(DecoratedBox)));
  for (final b in boxes) {
    final d = b.decoration;
    if (d is BoxDecoration && d.color != null) return d.color;
  }
  return null;
}

void main() {
  testWidgets('tapping a card calls onTap', (tester) async {
    var taps = 0;
    await pumpSDGA(
        tester, SDGACard(title: const Text('T'), onTap: () => taps++));
    await tester.tap(find.text('T'));
    expect(taps, 1);
  });

  testWidgets('selectable card toggles selection', (tester) async {
    bool? v;
    await pumpSDGA(
        tester,
        SDGACard.selectable(
            title: const Text('Plan'),
            isSelected: false,
            onSelectionChanged: (s) => v = s));
    await tester.tap(find.text('Plan'));
    expect(v, isTrue);
  });

  testWidgets('expandable card reports expand requests', (tester) async {
    bool? v;
    await pumpSDGA(
        tester,
        SDGACard.expandable(
            title: const Text('Exp'),
            isExpanded: false,
            expandedChild: const Text('Body'),
            onExpandedChanged: (e) => v = e),
        settle: true);
    await tester.tap(find.byType(SDGAButton));
    expect(v, isTrue);
  });

  reviewTestWidgets('Actions M5: a tappable card is reachable by keyboard',
      (tester) async {
    var taps = 0;
    await pumpSDGA(
        tester, SDGACard(title: const Text('T'), onTap: () => taps++));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(taps, 1);
  }, skip: 'REVIEW Actions M5');

  reviewTestWidgets('Actions M6: a card without onTap exposes no tap action',
      (tester) async {
    final handle = tester.ensureSemantics();
    await pumpSDGA(tester,
        const SDGACard(title: Text('Info'), description: Text('Static')));
    final tappable = allSemanticsNodes(tester)
        .where((n) => n.getSemanticsData().hasAction(SemanticsAction.tap));
    expect(tappable, isEmpty);
    handle.dispose();
  }, skip: 'REVIEW Actions M6');

  reviewTestWidgets(
      'Actions M7: collapsed expandedChild is hidden from semantics',
      (tester) async {
    final handle = tester.ensureSemantics();
    await pumpSDGA(
        tester,
        SDGACard.expandable(
            title: const Text('Exp'),
            isExpanded: false,
            expandedChild: const Text('Hidden body'),
            onExpandedChanged: (_) {}),
        settle: true);
    expect(find.bySemanticsLabel(RegExp('Hidden body')), findsNothing);
    handle.dispose();
  }, skip: 'REVIEW Actions M7');

  reviewTestWidgets(
      'Actions L4: expandable card with null onExpandedChanged is not greyed out',
      (tester) async {
    await pumpSDGA(
        tester,
        Column(children: [
          SDGACard.expandable(
              key: const Key('locked'),
              title: const Text('A'),
              isExpanded: false,
              expandedChild: const Text('x'),
              onExpandedChanged: null),
          SDGACard.expandable(
              key: const Key('normal'),
              title: const Text('B'),
              isExpanded: false,
              expandedChild: const Text('y'),
              onExpandedChanged: (_) {}),
        ]),
        settle: true);
    expect(_cardBackground(tester, find.byKey(const Key('locked'))),
        _cardBackground(tester, find.byKey(const Key('normal'))));
  }, skip: 'REVIEW Actions L4');

  reviewTestWidgets(
      'Actions L5: expanded content is not preceded by a double gap',
      (tester) async {
    await pumpSDGA(
        tester,
        SDGACard.expandable(
            title: const Text('Title'),
            description: const Text('Desc'),
            isExpanded: true,
            expandedChild: const Text('Body'),
            onExpandedChanged: (_) {}),
        settle: true);
    final gap = tester.getRect(find.text('Body')).top -
        tester.getRect(find.text('Desc')).bottom;
    expect(gap, lessThanOrEqualTo(SDGANumbers.spacing3XL));
  }, skip: 'REVIEW Actions L5');
}
