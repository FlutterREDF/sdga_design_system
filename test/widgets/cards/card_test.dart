import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../../helpers/helpers.dart';

/// The visible indicator of a selectable card: the checkbox, or the 24px
/// circle of the radio (centred in its 32px paint box).
Rect _indicatorRect(WidgetTester tester, SDGASelectableIndicator indicator) {
  if (indicator == SDGASelectableIndicator.checkbox) {
    return tester.getRect(find.byType(SDGACheckbox));
  }
  return Rect.fromCenter(
    center: tester.getCenter(find.byType(SDGARadio<bool>)),
    width: 24,
    height: 24,
  );
}

/// The vertical centre of the first line of the paragraph showing [text].
double _firstLineCenter(WidgetTester tester, String text) {
  final RenderParagraph paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: find.text(text).first, matching: find.byType(RichText)),
  );
  // The box of the first character, as tall as its line.
  final TextBox first = paragraph
      .getBoxesForSelection(
        const TextSelection(baseOffset: 0, extentOffset: 1),
        boxHeightStyle: ui.BoxHeightStyle.max,
      )
      .first;
  return paragraph.localToGlobal(Offset(0, (first.top + first.bottom) / 2)).dy;
}

Widget _selectable({
  SDGASelectableIndicator indicator = SDGASelectableIndicator.checkbox,
  String? title,
  Widget? icon,
  bool isSelected = false,
  ValueChanged<bool>? onSelectionChanged,
}) => Align(
  alignment: Alignment.topCenter,
  child: SizedBox(
    width: 320,
    child: SDGACard.selectable(
      indicator: indicator,
      icon: icon,
      title: title != null ? Text(title) : null,
      isSelected: isSelected,
      onSelectionChanged: onSelectionChanged ?? (_) {},
    ),
  ),
);

const _longTitle =
    'A licence for commercial activities with a title long enough to wrap';

Color? _cardBackground(WidgetTester tester, Finder card) {
  final boxes = tester.widgetList<DecoratedBox>(
    find.descendant(of: card, matching: find.byType(DecoratedBox)),
  );
  for (final b in boxes) {
    final d = b.decoration;
    if (d is BoxDecoration && d.color != null) return d.color;
  }
  return null;
}

Widget _expandable({
  String? title = 'Applicant',
  String? description,
  bool isExpanded = false,
  ValueChanged<bool>? onExpandedChanged,
  bool withAction = false,
}) => Column(
  children: [
    SizedBox(
      width: 390,
      child: SDGACard.expandable(
        title: title != null ? Text(title) : null,
        description: description != null ? Text(description) : null,
        primaryAction: withAction
            ? SDGAButton(onPressed: () {}, child: const Text('Edit'))
            : null,
        isExpanded: isExpanded,
        expandedChild: const Text('Body'),
        onExpandedChanged: onExpandedChanged,
      ),
    ),
  ],
);

/// An expandable card that toggles itself, calling [onChanged] too.
Widget _togglingExpandable({
  String? description,
  bool withAction = false,
  ValueChanged<bool>? onChanged,
}) {
  bool expanded = false;
  return StatefulBuilder(
    builder: (context, setState) => _expandable(
      description: description,
      withAction: withAction,
      isExpanded: expanded,
      onExpandedChanged: (value) {
        onChanged?.call(value);
        setState(() => expanded = value);
      },
    ),
  );
}

final Finder _chevron = find.byIcon(SDGAIconsStroke.arrowDown01);

double _chevronTurns(WidgetTester tester) => tester
    .widget<RotationTransition>(
      find.ancestor(of: _chevron, matching: find.byType(RotationTransition)),
    )
    .turns
    .value;

void main() {
  testWidgets('tapping a card calls onTap', (tester) async {
    var taps = 0;
    await pumpSDGA(
      tester,
      SDGACard(title: const Text('T'), onTap: () => taps++),
    );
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
        onSelectionChanged: (s) => v = s,
      ),
    );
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
        onExpandedChanged: (e) => v = e,
      ),
      settle: true,
    );
    await tester.tap(find.text('Exp'));
    expect(v, isTrue);
  });

  reviewTestWidgets('Actions M5: a tappable card is reachable by keyboard', (
    tester,
  ) async {
    var taps = 0;
    await pumpSDGA(
      tester,
      SDGACard(title: const Text('T'), onTap: () => taps++),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(taps, 1);
  });

  reviewTestWidgets('Actions M6: a card without onTap exposes no tap action', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpSDGA(
      tester,
      const SDGACard(title: Text('Info'), description: Text('Static')),
    );
    final tappable = allSemanticsNodes(tester)
        .where((n) => n.getSemanticsData().hasAction(SemanticsAction.tap));
    expect(tappable, isEmpty);
    handle.dispose();
  });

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
          onExpandedChanged: (_) {},
        ),
        settle: true,
      );
      expect(find.bySemanticsLabel(RegExp('Hidden body')), findsNothing);
      handle.dispose();
    },
  );

  reviewTestWidgets(
    'Actions L4: expandable card with null onExpandedChanged is not greyed out',
    (tester) async {
      await pumpSDGA(
        tester,
        Column(
          children: [
            SDGACard.expandable(
              key: const Key('locked'),
              title: const Text('A'),
              isExpanded: false,
              expandedChild: const Text('x'),
              onExpandedChanged: null,
            ),
            SDGACard.expandable(
              key: const Key('normal'),
              title: const Text('B'),
              isExpanded: false,
              expandedChild: const Text('y'),
              onExpandedChanged: (_) {},
            ),
          ],
        ),
        settle: true,
      );
      expect(
        _cardBackground(tester, find.byKey(const Key('locked'))),
        _cardBackground(tester, find.byKey(const Key('normal'))),
      );
    },
  );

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
          onExpandedChanged: (_) {},
        ),
        settle: true,
      );
      final gap =
          tester.getRect(find.text('Body')).top -
          tester.getRect(find.text('Desc')).bottom;
      expect(gap, lessThanOrEqualTo(SDGANumbers.spacing3XL));
    },
  );

  testWidgets('Actions M5: a tappable card shows a focus border', (
    tester,
  ) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await pumpSDGA(
      tester,
      SDGACard(title: const Text('T'), focusNode: node, onTap: () {}),
    );
    node.requestFocus();
    await tester.pumpAndSettle();
    expect(node.hasFocus, isTrue);
  });

  testWidgets('Actions M5: a card without onTap is not focusable', (
    tester,
  ) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await pumpSDGA(
      tester,
      SDGACard(title: const Text('Info'), focusNode: node),
    );
    node.requestFocus();
    await tester.pump();
    expect(node.hasFocus, isFalse);
  });

  testWidgets('Actions M6: a card without onTap shows no hover feedback', (
    tester,
  ) async {
    await pumpSDGA(tester, const SDGACard(title: Text('Info')), settle: true);
    final card = find.byType(SDGACard);
    final before = _cardBackground(tester, card);
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(gesture.removePointer);
    await gesture.addPointer(location: tester.getCenter(card));
    await tester.pumpAndSettle();
    expect(_cardBackground(tester, card), before);
  });

  testWidgets('Actions M7: collapsed expandedChild cannot take focus', (
    tester,
  ) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await pumpSDGA(
      tester,
      SDGACard.expandable(
        title: const Text('Exp'),
        isExpanded: false,
        expandedChild: Focus(focusNode: node, child: const Text('Body')),
        onExpandedChanged: (_) {},
      ),
      settle: true,
    );
    node.requestFocus();
    await tester.pump();
    expect(node.hasFocus, isFalse);
  });

  testWidgets(
    'Actions L5: a collapsed card has no stray gap above the actions',
    (tester) async {
      await pumpSDGA(
        tester,
        SingleChildScrollView(
          child: SDGACard.expandable(
            title: const Text('Title'),
            primaryAction: SDGAButton(
              key: const Key('action'),
              onPressed: () {},
              child: const Text('Edit'),
            ),
            isExpanded: false,
            expandedChild: const Text('Body'),
            onExpandedChanged: (_) {},
          ),
        ),
        settle: true,
      );
      final gap =
          tester.getRect(find.byKey(const Key('action'))).top -
          tester.getRect(find.text('Title')).bottom;
      expect(gap, moreOrLessEquals(SDGANumbers.spacingXL));
    },
  );

  group('selectable indicator', () {
    testWidgets('radio card: tapping an unselected card selects it', (
      tester,
    ) async {
      final List<bool> calls = [];
      await pumpSDGA(
        tester,
        _selectable(
          indicator: SDGASelectableIndicator.radio,
          title: 'Plan',
          onSelectionChanged: calls.add,
        ),
      );
      expect(find.byType(SDGACheckbox), findsNothing);
      await tester.tap(find.text('Plan'));
      // The indicator ignores pointers: the tap goes to the card.
      await tester.tapAt(tester.getCenter(find.byType(SDGARadio<bool>)));
      expect(calls, [true, true]);
    });

    testWidgets('radio card: tapping the selected card does nothing', (
      tester,
    ) async {
      final List<bool> calls = [];
      await pumpSDGA(
        tester,
        _selectable(
          indicator: SDGASelectableIndicator.radio,
          title: 'Plan',
          isSelected: true,
          onSelectionChanged: calls.add,
        ),
      );
      await tester.tap(find.text('Plan'));
      // The indicator ignores pointers: the tap goes to the card.
      await tester.tapAt(tester.getCenter(find.byType(SDGARadio<bool>)));
      expect(calls, isEmpty);
    });

    testWidgets('checkbox card: tapping the checkbox toggles the card', (
      tester,
    ) async {
      final List<bool> calls = [];
      await pumpSDGA(
        tester,
        _selectable(
          title: 'Plan',
          isSelected: true,
          onSelectionChanged: calls.add,
        ),
      );
      // The indicator ignores pointers: the tap goes to the card.
      await tester.tapAt(tester.getCenter(find.byType(SDGACheckbox)));
      expect(calls, [false]);
    });

    for (final selected in [false, true]) {
      testWidgets('checkbox card is announced as a checkbox (selected: '
          '$selected)', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpSDGA(
          tester,
          _selectable(title: 'Plan', isSelected: selected),
        );
        expect(
          tester.getSemantics(find.byType(SDGACard)),
          matchesSemantics(
            label: 'Plan',
            hasCheckedState: true,
            isChecked: selected,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
            textDirection: TextDirection.ltr,
          ),
        );
        // The checkbox has no node of its own.
        expect(
          allSemanticsNodes(tester)
              .where((n) => n.hasFlag(SemanticsFlag.hasCheckedState)),
          hasLength(1),
        );
        handle.dispose();
      });

      testWidgets('radio card is announced as a radio button (selected: '
          '$selected)', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpSDGA(
          tester,
          _selectable(
            indicator: SDGASelectableIndicator.radio,
            title: 'Plan',
            isSelected: selected,
          ),
        );
        expect(
          tester.getSemantics(find.byType(SDGACard)),
          matchesSemantics(
            label: 'Plan',
            hasCheckedState: true,
            isChecked: selected,
            isInMutuallyExclusiveGroup: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
            textDirection: TextDirection.ltr,
          ),
        );
        expect(
          allSemanticsNodes(tester)
              .where((n) => n.hasFlag(SemanticsFlag.hasCheckedState)),
          hasLength(1),
        );
        handle.dispose();
      });
    }

    testWidgets('a disabled selectable card is announced as disabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        const SDGACard.selectable(
          indicator: SDGASelectableIndicator.radio,
          title: Text('Plan'),
          isSelected: false,
          onSelectionChanged: null,
        ),
      );
      expect(
        tester.getSemantics(find.byType(SDGACard)),
        matchesSemantics(
          label: 'Plan',
          hasCheckedState: true,
          isInMutuallyExclusiveGroup: true,
          hasEnabledState: true,
          textDirection: TextDirection.ltr,
        ),
      );
      handle.dispose();
    });

    for (final indicator in SDGASelectableIndicator.values) {
      for (final direction in TextDirection.values) {
        testWidgets('${indicator.name} ${direction.name}: a long title wraps '
            'before the indicator, centred on its first line', (tester) async {
          await pumpSDGA(
            tester,
            _selectable(indicator: indicator, title: _longTitle),
            textDirection: direction,
          );
          final Rect title = tester.getRect(find.text(_longTitle));
          final Rect box = _indicatorRect(tester, indicator);
          final Rect card = tester.getRect(find.byType(SDGACard));
          expect(title.height, greaterThan(40), reason: 'wraps');
          expect(title.overlaps(box), isFalse);
          if (direction == TextDirection.ltr) {
            expect(box.right, lessThan(card.right));
            expect(box.left, greaterThan(title.right));
          } else {
            expect(box.left, greaterThan(card.left));
            expect(box.right, lessThan(title.left));
          }
          expect(
            box.center.dy,
            moreOrLessEquals(_firstLineCenter(tester, _longTitle), epsilon: 1),
          );
        });
      }

      testWidgets('${indicator.name}: a one-line card is centred on the '
          'title', (tester) async {
        await pumpSDGA(
          tester,
          _selectable(indicator: indicator, title: 'Plan'),
        );
        final double indicatorCenter = _indicatorRect(
          tester,
          indicator,
        ).center.dy;
        expect(
          indicatorCenter,
          moreOrLessEquals(_firstLineCenter(tester, 'Plan'), epsilon: 1),
        );
        expect(
          indicatorCenter,
          moreOrLessEquals(
            tester.getCenter(find.byType(SDGACard)).dy,
            epsilon: 1,
          ),
        );
      });

      testWidgets('${indicator.name}: follows the inherited text height '
          'behaviour', (tester) async {
        await pumpSDGA(
          tester,
          DefaultTextHeightBehavior(
            textHeightBehavior: const TextHeightBehavior(
              applyHeightToFirstAscent: false,
              applyHeightToLastDescent: false,
            ),
            child: _selectable(indicator: indicator, title: 'Plan'),
          ),
        );
        expect(
          _indicatorRect(tester, indicator).center.dy,
          moreOrLessEquals(_firstLineCenter(tester, 'Plan'), epsilon: 0.5),
        );
      });

      testWidgets('${indicator.name}: the indicator stays in the corner when '
          'an icon comes first', (tester) async {
        await pumpSDGA(
          tester,
          _selectable(
            indicator: indicator,
            title: _longTitle,
            icon: const SizedBox.square(dimension: 48),
          ),
        );
        final Rect card = tester.getRect(find.byType(SDGACard));
        final Rect box = _indicatorRect(tester, indicator);
        // Centred in a 44px slot 16px from the top-end corner.
        expect(box.center.dx, moreOrLessEquals(card.right - 16 - 22));
        expect(box.center.dy, moreOrLessEquals(card.top + 16 + 22));
      });
    }

    testWidgets('the description is not narrowed by the indicator', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 320,
            child: SDGACard.selectable(
              title: const Text('Plan'),
              description: const Text(_longTitle),
              isSelected: false,
              onSelectionChanged: (_) {},
            ),
          ),
        ),
      );
      final Rect card = tester.getRect(find.byType(SDGACard));
      final RenderParagraph description = tester.renderObject(
        find.descendant(
          of: find.text(_longTitle),
          matching: find.byType(RichText),
        ),
      );
      expect(description.constraints.maxWidth, card.width - 32);
    });

    testWidgets('radio cards in an SDGARadioGroupFormField', (tester) async {
      final key = GlobalKey<FormFieldState<String>>();
      var enabled = true;
      late StateSetter setOuter;
      await pumpSDGA(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            setOuter = setState;
            return SDGARadioGroupFormField<String>(
              key: key,
              enabled: enabled,
              errorPadding: const EdgeInsets.symmetric(
                vertical: SDGANumbers.spacingXS,
              ),
              validator: (v) => v == null ? 'Choose a licence' : null,
              child: Builder(
                builder: (context) {
                  final group = RadioGroup.maybeOf<String>(context)!;
                  return Column(
                    spacing: SDGANumbers.spacingMD,
                    children: [
                      for (final l in ['a', 'b'])
                        SDGACard.selectable(
                          key: ValueKey(l),
                          indicator: SDGASelectableIndicator.radio,
                          title: Text('Licence $l'),
                          isSelected: group.groupValue == l,
                          onSelectionChanged: (_) => group.onChanged(l),
                        ),
                    ],
                  );
                },
              ),
            );
          },
        ),
      );
      expect(key.currentState!.validate(), isFalse);
      await tester.pump();
      // The error row starts at the cards' edge.
      expect(
        tester.getRect(find.byType(SDGAFeedbackIcon)).left,
        moreOrLessEquals(
          tester.getRect(find.byKey(const ValueKey('a'))).left + 4,
        ),
      );
      await tester.tap(find.text('Licence b'));
      await tester.pump();
      expect(key.currentState!.value, 'b');
      expect(
        tester.widget<SDGACard>(find.byKey(const ValueKey('b'))).isSelected,
        isTrue,
      );

      setOuter(() => enabled = false);
      await tester.pump();
      await tester.tap(find.text('Licence a'));
      await tester.pump();
      expect(key.currentState!.value, 'b');
    });
  });

  group('expandable', () {
    for (final withAction in [false, true]) {
      for (final expanded in [false, true]) {
        testWidgets('the chevron points ${expanded ? 'up' : 'down'} when '
            '${expanded ? 'expanded' : 'collapsed'} (actions: $withAction)', (
          tester,
        ) async {
          await pumpSDGA(
            tester,
            _expandable(
              withAction: withAction,
              isExpanded: expanded,
              onExpandedChanged: (_) {},
            ),
            settle: true,
          );
          // A down arrow, turned half a turn when expanded, like the
          // accordion's SDGAExpandIcon.
          expect(_chevron, findsOneWidget);
          expect(find.byIcon(SDGAIconsStroke.arrowUp01), findsNothing);
          expect(_chevronTurns(tester), expanded ? 0.5 : 0.0);
        });
      }
    }

    testWidgets('the chevron turns when the card is toggled', (tester) async {
      await pumpSDGA(tester, _togglingExpandable(), settle: true);
      expect(_chevronTurns(tester), 0.0);
      await tester.tap(find.text('Applicant'));
      await tester.pumpAndSettle();
      expect(_chevronTurns(tester), 0.5);
    });

    testWidgets('with a title and no actions the chevron is in the title row '
        'and there is no button', (tester) async {
      await pumpSDGA(
        tester,
        _expandable(onExpandedChanged: (_) {}),
        settle: true,
      );
      expect(find.byType(SDGAButton), findsNothing);
      expect(
        find.ancestor(of: _chevron, matching: find.byType(SDGAButton)),
        findsNothing,
      );
    });

    for (final (String name, Widget card) in [
      ('with actions', _expandable(withAction: true, onExpandedChanged: _noop)),
      (
        'without a title',
        _expandable(title: null, description: 'D', onExpandedChanged: _noop),
      ),
    ]) {
      testWidgets('$name the chevron is an icon button in the bottom row', (
        tester,
      ) async {
        await pumpSDGA(tester, card, settle: true);
        expect(
          find.ancestor(of: _chevron, matching: find.byType(SDGAButton)),
          findsOneWidget,
        );
        final Rect button = tester.getRect(
          find.ancestor(of: _chevron, matching: find.byType(SDGAButton)),
        );
        final Rect card0 = tester.getRect(find.byType(SDGACard));
        expect(button.bottom, moreOrLessEquals(card0.bottom - 16));
      });
    }

    testWidgets('a tap on the header toggles the card', (tester) async {
      final List<bool> changes = [];
      await pumpSDGA(
        tester,
        _togglingExpandable(description: 'Desc', onChanged: changes.add),
        settle: true,
      );
      await tester.tap(find.text('Applicant'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Desc'));
      await tester.pumpAndSettle();
      // The chevron ignores pointers; the header under it takes the tap.
      await tester.tap(_chevron, warnIfMissed: false);
      await tester.pumpAndSettle();
      // The header reaches the card's top edge.
      final Rect card = tester.getRect(find.byType(SDGACard));
      await tester.tapAt(card.topLeft + const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(changes, [true, false, true, false]);
    });

    testWidgets('a tap on the expanded content does not toggle the card', (
      tester,
    ) async {
      final List<bool> changes = [];
      await pumpSDGA(
        tester,
        _togglingExpandable(onChanged: changes.add),
        settle: true,
      );
      await tester.tap(find.text('Applicant'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Body'), warnIfMissed: false);
      await tester.pumpAndSettle();
      final Rect card = tester.getRect(find.byType(SDGACard));
      await tester.tapAt(card.bottomLeft + const Offset(4, -4));
      await tester.pumpAndSettle();
      expect(changes, [true]);
    });

    testWidgets('with actions only the icon button toggles the card', (
      tester,
    ) async {
      final List<bool> changes = [];
      await pumpSDGA(
        tester,
        _togglingExpandable(withAction: true, onChanged: changes.add),
        settle: true,
      );
      await tester.tap(find.text('Applicant'));
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
      await tester.tap(_chevron);
      await tester.pumpAndSettle();
      expect(changes, [true]);
    });

    testWidgets('a collapsed title-only card is at most 64 high', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _expandable(onExpandedChanged: (_) {}),
        settle: true,
      );
      expect(
        tester.getSize(find.byType(SDGACard)).height,
        lessThanOrEqualTo(64),
      );
    });

    for (final direction in TextDirection.values) {
      testWidgets('${direction.name}: the chevron is at the end edge, centred '
          'on the first line of a wrapped title', (tester) async {
        await pumpSDGA(
          tester,
          Column(
            children: [
              SizedBox(
                width: 320,
                child: SDGACard.expandable(
                  title: const Text(_longTitle),
                  isExpanded: false,
                  expandedChild: const Text('Body'),
                  onExpandedChanged: (_) {},
                ),
              ),
            ],
          ),
          textDirection: direction,
          settle: true,
        );
        final Rect title = tester.getRect(find.text(_longTitle));
        final Rect chevron = tester.getRect(_chevron);
        final Rect card = tester.getRect(find.byType(SDGACard));
        expect(title.height, greaterThan(40), reason: 'wraps');
        expect(chevron.size, const Size.square(16));
        expect(title.overlaps(chevron), isFalse);
        if (direction == TextDirection.ltr) {
          expect(chevron.right, moreOrLessEquals(card.right - 16));
          expect(chevron.left, greaterThanOrEqualTo(title.right + 16));
        } else {
          expect(chevron.left, moreOrLessEquals(card.left + 16));
          expect(chevron.right, lessThanOrEqualTo(title.left - 16));
        }
        expect(
          chevron.center.dy,
          moreOrLessEquals(_firstLineCenter(tester, _longTitle), epsilon: 1),
        );
      });
    }

    testWidgets('the expanded content opens downwards below the header', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _togglingExpandable(description: 'Desc'),
        settle: true,
      );
      final Rect titleBefore = tester.getRect(find.text('Applicant'));
      await tester.tap(find.text('Applicant'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      // Halfway: the header has not moved and the content's top is already
      // in place under the description (a bottom-aligned reveal would have
      // it higher, behind the header).
      final Rect desc = tester.getRect(find.text('Desc'));
      expect(tester.getRect(find.text('Applicant')), titleBefore);
      expect(
        tester.getRect(find.text('Body')).top,
        moreOrLessEquals(desc.bottom + SDGANumbers.spacing2XL),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.text('Body')).top,
        moreOrLessEquals(desc.bottom + SDGANumbers.spacing2XL),
      );
      expect(
        tester.getRect(find.byType(SDGACard)).bottom,
        moreOrLessEquals(tester.getRect(find.text('Body')).bottom + 16),
      );
    });

    for (final expanded in [false, true]) {
      testWidgets('without actions the card is a button with the expanded '
          'state (expanded: $expanded)', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpSDGA(
          tester,
          _expandable(isExpanded: expanded, onExpandedChanged: (_) {}),
          settle: true,
        );
        // The header is the button; the expanded content is not part of it.
        expect(
          tester.getSemantics(find.text('Applicant')),
          containsSemantics(
            label: 'Applicant',
            isButton: true,
            hasExpandedState: true,
            isExpanded: expanded,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
          ),
        );
        // The chevron has no node of its own.
        expect(
          allSemanticsNodes(tester)
              .where((n) => n.hasFlag(SemanticsFlag.hasExpandedState)),
          hasLength(1),
        );
        handle.dispose();
      });

      testWidgets('with actions the icon button is named and has the '
          'expanded state (expanded: $expanded)', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpSDGA(
          tester,
          _expandable(
            withAction: true,
            isExpanded: expanded,
            onExpandedChanged: (_) {},
          ),
          settle: true,
        );
        expect(
          tester.getSemantics(
            find.ancestor(of: _chevron, matching: find.byType(SDGAButton)),
          ),
          containsSemantics(
            label: expanded ? 'Collapse' : 'Expand',
            isButton: true,
            hasExpandedState: true,
            isExpanded: expanded,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
          ),
        );
        expect(
          allSemanticsNodes(tester)
              .where((n) => n.hasFlag(SemanticsFlag.hasExpandedState)),
          hasLength(1),
        );
        expect(
          tester.getSemantics(find.byType(SDGACard)),
          isNot(containsSemantics(isButton: true)),
        );
        handle.dispose();
      });
    }

    testWidgets('without onExpandedChanged the card is a disabled button', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(tester, _expandable(), settle: true);
      expect(
        tester.getSemantics(find.text('Applicant')),
        containsSemantics(
          label: 'Applicant',
          isButton: true,
          hasExpandedState: true,
          isExpanded: false,
          hasEnabledState: true,
          isEnabled: false,
          isFocusable: false,
          hasTapAction: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('without onExpandedChanged the icon button is disabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(tester, _expandable(withAction: true), settle: true);
      expect(
        tester.getSemantics(
          find.ancestor(of: _chevron, matching: find.byType(SDGAButton)),
        ),
        containsSemantics(
          label: 'Expand',
          isButton: true,
          hasExpandedState: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('Enter and Space toggle a focused card', (tester) async {
      final List<bool> changes = [];
      await pumpSDGA(
        tester,
        _togglingExpandable(onChanged: changes.add),
        settle: true,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(changes, [true, false]);
    });
  });

  group('expandable header', () {
    /// A card toggled from its title row, with an Edit button in its
    /// expanded content; it toggles itself and records the changes.
    Widget editableCard({
      required List<bool> changes,
      VoidCallback? onEdit,
      bool initiallyExpanded = true,
      bool enabled = true,
    }) {
      bool expanded = initiallyExpanded;
      return StatefulBuilder(
        builder: (context, setState) => Column(
          children: [
            SizedBox(
              width: 390,
              child: SDGACard.expandable(
                title: const Text('Applicant'),
                description: const Text('Step 1'),
                isExpanded: expanded,
                expandedChild: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Body'),
                    SDGAButton(
                      onPressed: onEdit ?? () {},
                      child: const Text('Edit'),
                    ),
                  ],
                ),
                onExpandedChanged: enabled
                    ? (value) {
                        changes.add(value);
                        setState(() => expanded = value);
                      }
                    : null,
              ),
            ),
          ],
        ),
      );
    }

    final Finder edit = find.widgetWithText(SDGAButton, 'Edit');

    Border? cardBorder(WidgetTester tester) {
      for (final DecoratedBox box in tester.widgetList<DecoratedBox>(
        find.descendant(
          of: find.byType(SDGACard),
          matching: find.byType(DecoratedBox),
        ),
      )) {
        final Decoration d = box.decoration;
        if (d is BoxDecoration && d.color != null) return d.border as Border?;
      }
      return null;
    }

    testWidgets('a button in the expanded content has a button node of its '
        'own, outside the header button', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(tester, editableCard(changes: []), settle: true);
      expect(
        tester.getSemantics(edit),
        containsSemantics(
          label: 'Edit',
          isButton: true,
          hasTapAction: true,
          hasExpandedState: false,
        ),
      );
      expect(
        tester.getSemantics(find.text('Applicant')),
        containsSemantics(
          label: 'Applicant\nStep 1',
          isButton: true,
          hasExpandedState: true,
          isExpanded: true,
        ),
      );
      expect(
        tester.getSemantics(edit),
        isNot(same(tester.getSemantics(find.text('Applicant')))),
      );
      // One button node per control: the header and Edit.
      final buttons = allSemanticsNodes(tester)
          .where((n) => n.hasFlag(SemanticsFlag.isButton))
          .toList();
      expect(buttons, hasLength(2));
      expect(
        buttons.where((n) => n.getSemanticsData().label.contains('Edit')),
        hasLength(1),
      );
      expect(
        buttons.where((n) => n.getSemanticsData().label.contains('Applicant')),
        hasLength(1),
      );
      // The card itself is not a button.
      expect(
        tester.getSemantics(find.byType(SDGACard)),
        isNot(containsSemantics(isButton: true)),
      );
      handle.dispose();
    });

    testWidgets('tapping a button in the expanded content does not toggle '
        'the card', (tester) async {
      final List<bool> changes = [];
      var edits = 0;
      await pumpSDGA(
        tester,
        editableCard(changes: changes, onEdit: () => edits++),
        settle: true,
      );
      await tester.tap(edit);
      await tester.pumpAndSettle();
      expect(edits, 1);
      expect(changes, isEmpty);
      await tester.tap(find.text('Applicant'));
      await tester.pumpAndSettle();
      expect(changes, [false]);
    });

    for (final direction in TextDirection.values) {
      testWidgets('${direction.name}: the header node is a button with the '
          'expanded state and the localized tap hint', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpSDGA(
          tester,
          editableCard(changes: [], initiallyExpanded: false),
          textDirection: direction,
          settle: true,
        );
        final MaterialLocalizations l10n = MaterialLocalizations.of(
          tester.element(find.byType(SDGACard)),
        );
        expect(
          tester.getSemantics(find.text('Applicant')),
          matchesSemantics(
            label: 'Applicant\nStep 1',
            isButton: true,
            hasExpandedState: true,
            isExpanded: false,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
            onTapHint: l10n.collapsedIconTapHint,
            textDirection: direction,
          ),
        );
        handle.dispose();
      });

      testWidgets('${direction.name}: at rest the card is laid out like a '
          'normal card with the same content', (tester) async {
        Widget card(Widget c) =>
            Column(children: [SizedBox(width: 390, child: c)]);
        // The start edge, top and bottom of the texts in the card (the
        // title is narrowed by the chevron at its end), and the card's size.
        Map<String, Object> layout() {
          final Rect card = tester.getRect(find.byType(SDGACard));
          return {
            for (final String text in ['Applicant', 'Step 1', 'Child'])
              text: () {
                final Rect r = tester.getRect(find.text(text));
                return (
                  direction == TextDirection.ltr
                      ? r.left - card.left
                      : card.right - r.right,
                  r.top - card.top,
                  r.bottom - card.top,
                );
              }(),
            'card': card.size,
          };
        }

        await pumpSDGA(
          tester,
          card(
            const SDGACard(
              title: Text('Applicant'),
              description: Text('Step 1'),
              child: Text('Child'),
            ),
          ),
          textDirection: direction,
          settle: true,
        );
        final Map<String, Object> normal = layout();
        await pumpSDGA(
          tester,
          card(
            SDGACard.expandable(
              title: const Text('Applicant'),
              description: const Text('Step 1'),
              isExpanded: false,
              expandedChild: SDGAButton(
                onPressed: () {},
                child: const Text('Edit'),
              ),
              onExpandedChanged: (_) {},
              child: const Text('Child'),
            ),
          ),
          textDirection: direction,
          settle: true,
        );
        expect(layout(), normal);
      });
    }

    testWidgets('Tab focuses the header, which shows the card focus border; '
        'Enter and Space toggle; Tab then moves to the expanded content', (
      tester,
    ) async {
      final List<bool> changes = [];
      await pumpSDGA(
        tester,
        editableCard(changes: changes, initiallyExpanded: false),
        settle: true,
      );
      final Border? rest = cardBorder(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final Border? focused = cardBorder(tester);
      expect(focused, isNotNull);
      expect(focused!.top.width, 2);
      expect(focused, isNot(rest));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(changes, [true, false, true]);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(cardBorder(tester), rest);
      expect(Focus.of(tester.element(find.text('Edit'))).hasFocus, isTrue);
    });

    testWidgets('hovering the header highlights the whole card, hovering the '
        'expanded content does not', (tester) async {
      await pumpSDGA(tester, editableCard(changes: []), settle: true);
      final Finder card = find.byType(SDGACard);
      final Color? rest = _cardBackground(tester, card);
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(gesture.removePointer);
      await gesture.addPointer(location: tester.getCenter(find.text('Body')));
      await tester.pumpAndSettle();
      expect(_cardBackground(tester, card), rest);
      await gesture.moveTo(tester.getCenter(find.text('Applicant')));
      await tester.pumpAndSettle();
      expect(_cardBackground(tester, card), isNot(rest));
    });

    testWidgets('without onExpandedChanged the header is not focusable and '
        'the expanded content still works', (tester) async {
      final List<bool> changes = [];
      var edits = 0;
      await pumpSDGA(
        tester,
        editableCard(changes: changes, enabled: false, onEdit: () => edits++),
        settle: true,
      );
      await tester.tap(find.text('Applicant'));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(Focus.of(tester.element(find.text('Edit'))).hasFocus, isTrue);
      await tester.tap(edit);
      await tester.pumpAndSettle();
      expect(edits, 1);
      expect(changes, isEmpty);
    });
  });

  group('title heading', () {
    Iterable<SemanticsNode> headers(WidgetTester tester) =>
        allSemanticsNodes(tester)
            .where((n) => n.hasFlag(SemanticsFlag.isHeader));

    testWidgets('a card title is a heading node of its own', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        const SDGACard(title: Text('Licence'), description: Text('Active')),
      );
      expect(
        tester.getSemantics(find.text('Licence')),
        matchesSemantics(
          label: 'Licence',
          isHeader: true,
          textDirection: TextDirection.ltr,
        ),
      );
      // The description is not part of the heading.
      expect(headers(tester), hasLength(1));
      expect(
        tester.getSemantics(find.byType(SDGACard)),
        containsSemantics(label: 'Active', isHeader: false),
      );
      handle.dispose();
    });

    testWidgets('a card tapped as a whole is one tap node, announced as a '
        'heading with the title in its label', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SDGACard(
          title: const Text('Licence'),
          description: const Text('Active'),
          onTap: () {},
        ),
      );
      expect(
        tester.getSemantics(find.byType(SDGACard)),
        matchesSemantics(
          label: 'Licence\nActive',
          isHeader: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
          textDirection: TextDirection.ltr,
        ),
      );
      expect(headers(tester), hasLength(1));
      handle.dispose();
    });

    testWidgets('a disabled card with onTap has a heading node of its own', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SDGACard(
          enabled: false,
          title: const Text('Licence'),
          description: const Text('Active'),
          onTap: () {},
        ),
      );
      expect(
        tester.getSemantics(find.text('Licence')),
        containsSemantics(label: 'Licence', isHeader: true),
      );
      expect(headers(tester), hasLength(1));
      handle.dispose();
    });

    testWidgets('an expandable card with actions has a heading title and a '
        'separate toggle button', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        _expandable(withAction: true, onExpandedChanged: (_) {}),
        settle: true,
      );
      expect(
        tester.getSemantics(find.text('Applicant')),
        matchesSemantics(
          label: 'Applicant',
          isHeader: true,
          textDirection: TextDirection.ltr,
        ),
      );
      expect(headers(tester), hasLength(1));
      expect(
        tester.getSemantics(
          find.ancestor(of: _chevron, matching: find.byType(SDGAButton)),
        ),
        containsSemantics(label: 'Expand', isButton: true, isHeader: false),
      );
      handle.dispose();
    });

    for (final expanded in [false, true]) {
      testWidgets('an expandable card toggled by its header is one button '
          'labelled by its title, not a heading (expanded: $expanded)', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpSDGA(
          tester,
          _expandable(
            description: 'Step 1',
            isExpanded: expanded,
            onExpandedChanged: (_) {},
          ),
          settle: true,
        );
        expect(
          tester.getSemantics(find.text('Applicant')),
          containsSemantics(
            label: 'Applicant\nStep 1',
            isButton: true,
            isHeader: false,
            hasTapAction: true,
          ),
        );
        expect(headers(tester), isEmpty);
        expect(
          allSemanticsNodes(tester)
              .where((n) => n.getSemanticsData().label.contains('Applicant')),
          hasLength(1),
        );
        handle.dispose();
      });
    }

    for (final indicator in SDGASelectableIndicator.values) {
      testWidgets('a selectable card is one control labelled by its title, '
          'not a heading (${indicator.name})', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpSDGA(
          tester,
          _selectable(indicator: indicator, title: 'Plan'),
        );
        expect(
          tester.getSemantics(find.byType(SDGACard)),
          containsSemantics(
            label: 'Plan',
            hasCheckedState: true,
            isHeader: false,
          ),
        );
        expect(headers(tester), isEmpty);
        expect(
          allSemanticsNodes(tester)
              .where((n) => n.getSemanticsData().label.contains('Plan')),
          hasLength(1),
        );
        handle.dispose();
      });
    }
  });

  group('header action', () {
    /// A card toggled from its title row with an Edit [SDGAButton] in its
    /// title row; it toggles itself and records the changes.
    Widget actionCard({
      required List<bool> changes,
      VoidCallback? onEdit,
      bool initiallyExpanded = false,
      String title = 'Applicant',
      Widget? icon,
      double width = 390,
    }) {
      bool expanded = initiallyExpanded;
      return StatefulBuilder(
        builder: (context, setState) => Column(
          children: [
            SizedBox(
              width: width,
              child: SDGACard.expandable(
                icon: icon,
                title: Text(title),
                description: const Text('Step 1'),
                headerAction: SDGAButton(
                  style: SDGAButtonStyle.subtle,
                  size: SDGAWidgetSize.small,
                  onPressed: onEdit ?? () {},
                  child: const Text('Edit'),
                ),
                isExpanded: expanded,
                expandedChild: const Text('Body'),
                onExpandedChanged: (value) {
                  changes.add(value);
                  setState(() => expanded = value);
                },
              ),
            ),
          ],
        ),
      );
    }

    final Finder edit = find.widgetWithText(SDGAButton, 'Edit');

    testWidgets('a tap on the action does not toggle the card; the title, '
        'the chevron and the icon do', (tester) async {
      final List<bool> changes = [];
      var edits = 0;
      await pumpSDGA(
        tester,
        actionCard(
          changes: changes,
          onEdit: () => edits++,
          icon: const Icon(SDGAIconsStroke.user, key: Key('icon')),
        ),
        settle: true,
      );
      await tester.tap(edit);
      await tester.pumpAndSettle();
      expect(edits, 1);
      expect(changes, isEmpty);
      await tester.tap(find.text('Applicant'));
      await tester.pumpAndSettle();
      await tester.tap(_chevron, warnIfMissed: false);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('icon')), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(changes, [true, false, true]);
      expect(edits, 1);
    });

    for (final direction in TextDirection.values) {
      testWidgets('${direction.name}: title, action and chevron share one '
          'row, centred on the first line of the title', (tester) async {
        await pumpSDGA(
          tester,
          actionCard(changes: [], title: _longTitle, width: 320),
          textDirection: direction,
          settle: true,
        );
        final Rect title = tester.getRect(find.text(_longTitle));
        final Rect description = tester.getRect(find.text('Step 1'));
        final Rect action = tester.getRect(edit);
        final Rect chevron = tester.getRect(_chevron);
        final Rect card = tester.getRect(find.byType(SDGACard));
        expect(title.height, greaterThan(40), reason: 'wraps');
        expect(title.overlaps(action), isFalse);
        expect(description.overlaps(action), isFalse);
        if (direction == TextDirection.ltr) {
          expect(chevron.right, moreOrLessEquals(card.right - 16));
          expect(action.right, moreOrLessEquals(chevron.left - 8));
          expect(action.left, greaterThanOrEqualTo(title.right + 16));
        } else {
          expect(chevron.left, moreOrLessEquals(card.left + 16));
          expect(action.left, moreOrLessEquals(chevron.right + 8));
          expect(action.right, lessThanOrEqualTo(title.left - 16));
        }
        final double firstLine = _firstLineCenter(tester, _longTitle);
        expect(action.center.dy, moreOrLessEquals(firstLine, epsilon: 1));
        expect(chevron.center.dy, moreOrLessEquals(firstLine, epsilon: 1));
      });
    }

    testWidgets('a collapsed card stays one row tall (no bottom row)', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        Column(
          children: [
            SizedBox(
              width: 390,
              child: SDGACard.expandable(
                title: const Text('Applicant'),
                headerAction: SDGAButton(
                  style: SDGAButtonStyle.subtle,
                  size: SDGAWidgetSize.small,
                  onPressed: () {},
                  child: const Text('Edit'),
                ),
                isExpanded: false,
                expandedChild: const Text('Body'),
                onExpandedChanged: (_) {},
              ),
            ),
          ],
        ),
        settle: true,
      );
      expect(tester.getSize(find.byType(SDGACard)).height, lessThan(80));
    });

    testWidgets('the action has a button node of its own, outside the '
        'header button', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(tester, actionCard(changes: []), settle: true);
      expect(
        tester.getSemantics(find.text('Applicant')),
        containsSemantics(
          label: 'Applicant\nStep 1',
          isButton: true,
          hasExpandedState: true,
          isExpanded: false,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(edit),
        containsSemantics(
          label: 'Edit',
          isButton: true,
          hasTapAction: true,
          hasExpandedState: false,
        ),
      );
      final buttons = allSemanticsNodes(tester)
          .where((n) => n.hasFlag(SemanticsFlag.isButton))
          .toList();
      expect(buttons, hasLength(2));
      handle.dispose();
    });

    testWidgets('Tab focuses the header, then the action; Enter on the '
        'action does not toggle the card', (tester) async {
      final List<bool> changes = [];
      var edits = 0;
      await pumpSDGA(
        tester,
        actionCard(changes: changes, onEdit: () => edits++),
        settle: true,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(changes, [true]);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(Focus.of(tester.element(find.text('Edit'))).hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(edits, 1);
      expect(changes, [true]);
    });

    testWidgets('hovering the chevron highlights the card, hovering the '
        'expanded content does not', (tester) async {
      await pumpSDGA(
        tester,
        actionCard(changes: [], initiallyExpanded: true),
        settle: true,
      );
      final Finder card = find.byType(SDGACard);
      final Color? rest = _cardBackground(tester, card);
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(gesture.removePointer);
      await gesture.addPointer(location: tester.getCenter(find.text('Body')));
      await tester.pumpAndSettle();
      expect(_cardBackground(tester, card), rest);
      await gesture.moveTo(tester.getCenter(_chevron));
      await tester.pumpAndSettle();
      expect(_cardBackground(tester, card), isNot(rest));
    });

    testWidgets('with actions, the action sits in the title row and the '
        'icon button still toggles', (tester) async {
      final List<bool> changes = [];
      await pumpSDGA(
        tester,
        Column(
          children: [
            SizedBox(
              width: 390,
              child: SDGACard.expandable(
                title: const Text('Applicant'),
                headerAction: const SDGATag(label: Text('New')),
                primaryAction: SDGAButton(
                  onPressed: () {},
                  child: const Text('Open'),
                ),
                isExpanded: false,
                expandedChild: const Text('Body'),
                onExpandedChanged: changes.add,
              ),
            ),
          ],
        ),
        settle: true,
      );
      final Rect title = tester.getRect(find.text('Applicant'));
      final Rect tag = tester.getRect(find.byType(SDGATag));
      expect(tag.center.dy, moreOrLessEquals(title.center.dy, epsilon: 1));
      expect(tag.left, greaterThan(title.right));
      await tester.tap(find.byType(SDGATag));
      await tester.tap(find.text('Applicant'));
      expect(changes, isEmpty);
      await tester.tap(_chevron);
      expect(changes, [true]);
    });
  });
  group('selectable header action', () {
    /// A radio card (or checkbox card) with a "Details" link in its title
    /// row; it records the selection changes and the action's taps. (The
    /// test font's glyphs are squares, so a short label keeps the link
    /// beside the title at the text scale 1.)
    Widget actionCard({
      required List<bool> changes,
      VoidCallback? onDetails,
      SDGASelectableIndicator indicator = SDGASelectableIndicator.radio,
      String? title = 'Licence',
      String? description = 'No. 1234',
      Widget? icon,
      Widget? child,
      bool isSelected = false,
      double width = 320,
    }) => Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: width,
        child: SDGACard.selectable(
          indicator: indicator,
          icon: icon,
          title: title != null ? Text(title) : null,
          description: description != null ? Text(description) : null,
          headerAction: SDGALink(
            onPressed: onDetails ?? () {},
            child: const Text('Details'),
          ),
          isSelected: isSelected,
          onSelectionChanged: changes.add,
          child: child,
        ),
      ),
    );

    final Finder details = find.byType(SDGALink);

    for (final indicator in SDGASelectableIndicator.values) {
      testWidgets('${indicator.name}: a tap on the action does not select '
          'the card; the title, the description, the child and the padding '
          'do', (tester) async {
        final List<bool> changes = [];
        var taps = 0;
        await pumpSDGA(
          tester,
          actionCard(
            changes: changes,
            indicator: indicator,
            onDetails: () => taps++,
            child: const Text('Fee: 100'),
          ),
        );
        await tester.tap(details);
        await tester.pump();
        expect(taps, 1);
        expect(changes, isEmpty);
        await tester.tap(find.text('Licence'));
        await tester.tap(find.text('No. 1234'));
        await tester.tap(find.text('Fee: 100'), warnIfMissed: false);
        final Rect card = tester.getRect(find.byType(SDGACard));
        await tester.tapAt(card.bottomLeft + const Offset(4, -4));
        await tester.pump();
        expect(changes, hasLength(4));
        expect(taps, 1);
      });
    }

    testWidgets('pressing or hovering the action does not show a pressed or '
        'hovered card', (tester) async {
      await pumpSDGA(tester, actionCard(changes: []), settle: true);
      final Finder card = find.byType(SDGACard);
      final Color? rest = _cardBackground(tester, card);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: tester.getCenter(details));
      await tester.pumpAndSettle();
      expect(_cardBackground(tester, card), rest);

      final press = await tester.startGesture(tester.getCenter(details));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(_cardBackground(tester, card), rest);
      await press.up();
      await tester.pumpAndSettle();

      // Pressing the rest of the card shows it pressed.
      final cardPress = await tester.startGesture(
        tester.getCenter(find.text('No. 1234')),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(_cardBackground(tester, card), isNot(rest));
      await cardPress.up();
      await tester.pumpAndSettle();
    });

    testWidgets('the card is a radio button labelled by its title and '
        'description; the action is a node of its own outside it', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        actionCard(changes: [], isSelected: true),
        settle: true,
      );
      final SemanticsNode radio = tester.getSemantics(find.text('Licence'));
      expect(
        radio,
        containsSemantics(
          label: 'Licence\nNo. 1234',
          hasCheckedState: true,
          isChecked: true,
          isInMutuallyExclusiveGroup: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
        ),
      );
      final SemanticsNode link = tester.getSemantics(find.text('Details'));
      expect(link, isNot(same(radio)));
      expect(link, containsSemantics(label: 'Details', isLink: true));
      expect(link.hasFlag(SemanticsFlag.hasCheckedState), isFalse);
      for (SemanticsNode? n = link.parent; n != null; n = n.parent) {
        expect(n, isNot(same(radio)), reason: 'not inside the radio node');
        expect(n.hasFlag(SemanticsFlag.hasCheckedState), isFalse);
      }
      // One checked node: the card's.
      expect(
        allSemanticsNodes(tester)
            .where((n) => n.hasFlag(SemanticsFlag.hasCheckedState)),
        hasLength(1),
      );
      handle.dispose();
    });

    testWidgets('Tab focuses the card, which shows its focus border, then '
        'the action; Enter on the action does not select the card', (
      tester,
    ) async {
      final List<bool> changes = [];
      var taps = 0;
      await pumpSDGA(
        tester,
        actionCard(
          changes: changes,
          indicator: SDGASelectableIndicator.checkbox,
          onDetails: () => taps++,
        ),
        settle: true,
      );
      final Finder card = find.byType(SDGACard);
      // The card's own box, around everything else in it.
      BoxBorder? border() =>
          (tester
                      .widget<DecoratedBox>(
                        find
                            .descendant(
                              of: card,
                              matching: find.byType(DecoratedBox),
                            )
                            .first,
                      )
                      .decoration
                  as BoxDecoration)
              .border;
      final BoxBorder? rest = border();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(
        Focus.of(tester.element(find.text('Licence'))).hasPrimaryFocus,
        isTrue,
      );
      expect(border(), isNot(rest));
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(changes, [true]);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(Focus.of(tester.element(find.text('Details'))).hasFocus, isTrue);
      // The card no longer shows a focus border.
      expect(border(), rest);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(changes, [true]);
    });

    for (final direction in TextDirection.values) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('${direction.name} x$scale: the indicator stays at the '
            'end edge, centred on the first line of the title; the action '
            '${scale == 1 ? 'sits before it' : 'goes below the title'}', (
          tester,
        ) async {
          await pumpSDGA(
            tester,
            Column(
              children: [
                actionCard(changes: [], title: _longTitle, width: 390),
                // A card without an action, for the indicator's position.
                SizedBox(
                  width: 390,
                  child: SDGACard.selectable(
                    indicator: SDGASelectableIndicator.radio,
                    title: const Text(_longTitle),
                    isSelected: false,
                    onSelectionChanged: (_) {},
                  ),
                ),
              ],
            ),
            textDirection: direction,
            mediaQuery: (data) =>
                data.copyWith(textScaler: TextScaler.linear(scale)),
            surfaceSize: const Size(800, 2000),
            settle: true,
          );
          expect(tester.takeException(), isNull);
          final Rect title = tester.getRect(find.text(_longTitle).first);
          final Rect description = tester.getRect(find.text('No. 1234'));
          final Rect action = tester.getRect(details);
          final Rect card = tester.getRect(find.byType(SDGACard).first);
          final List<Rect> radios = [
            for (final Element e in find.byType(SDGARadio<bool>).evaluate())
              tester.getRect(find.byWidget(e.widget)),
          ];
          final Rect radio = Rect.fromCenter(
            center: radios.first.center,
            width: 24,
            height: 24,
          );
          expect(title.height, greaterThan(40 * scale), reason: 'wraps');
          expect(title.overlaps(action), isFalse);
          expect(description.overlaps(action), isFalse);
          expect(radio.overlaps(action), isFalse);
          expect(title.overlaps(radio), isFalse);
          expect(card.contains(action.topLeft), isTrue);
          expect(card.contains(action.bottomRight), isTrue);
          // In line with the indicator of a card without an action.
          expect(radios.first.center.dx, moreOrLessEquals(radios[1].center.dx));
          final double firstLine = _firstLineCenter(tester, _longTitle);
          expect(radio.center.dy, moreOrLessEquals(firstLine, epsilon: 1));
          final bool ltr = direction == TextDirection.ltr;
          if (scale == 1) {
            // "Title · Details · radio" on one row.
            expect(action.center.dy, moreOrLessEquals(firstLine, epsilon: 1));
            if (ltr) {
              expect(action.right, lessThanOrEqualTo(radio.left));
              expect(action.left, greaterThanOrEqualTo(title.right + 16));
            } else {
              expect(action.left, greaterThanOrEqualTo(radio.right));
              expect(action.right, lessThanOrEqualTo(title.left - 16));
            }
          } else {
            // Too wide to fit beside the title without wrapping: below the
            // description, at the start edge, on one line.
            expect(action.top, greaterThanOrEqualTo(description.bottom));
            expect(action.height, lessThan(60 * scale));
            if (ltr) {
              expect(action.left, moreOrLessEquals(card.left + 16));
            } else {
              expect(action.right, moreOrLessEquals(card.right - 16));
            }
            // The title is as wide as on the card without an action.
            expect(
              title.width,
              moreOrLessEquals(
                tester.getRect(find.text(_longTitle).last).width,
              ),
            );
          }
        });
      }
    }

    for (final direction in TextDirection.values) {
      testWidgets('${direction.name}: with an icon, the indicator stays in '
          'the corner and the action ends the title row', (tester) async {
        final List<bool> changes = [];
        await pumpSDGA(
          tester,
          actionCard(
            changes: changes,
            icon: const SizedBox.square(key: Key('icon'), dimension: 48),
          ),
          textDirection: direction,
          settle: true,
        );
        final Rect card = tester.getRect(find.byType(SDGACard));
        final Rect title = tester.getRect(find.text('Licence'));
        final Rect action = tester.getRect(details);
        final Rect radio = tester.getRect(find.byType(SDGARadio<bool>));
        expect(radio.center.dy, moreOrLessEquals(card.top + 16 + 22));
        expect(
          action.center.dy,
          moreOrLessEquals(_firstLineCenter(tester, 'Licence'), epsilon: 1),
        );
        if (direction == TextDirection.ltr) {
          expect(radio.center.dx, moreOrLessEquals(card.right - 16 - 22));
          expect(action.right, moreOrLessEquals(card.right - 16));
          expect(action.left, greaterThan(title.right));
        } else {
          expect(radio.center.dx, moreOrLessEquals(card.left + 16 + 22));
          expect(action.left, moreOrLessEquals(card.left + 16));
          expect(action.right, lessThan(title.left));
        }
        await tester.tap(find.byKey(const Key('icon')), warnIfMissed: false);
        await tester.tap(details);
        expect(changes, [true]);
      });
    }

    testWidgets('without a title, the description takes its place', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final List<bool> changes = [];
      await pumpSDGA(
        tester,
        actionCard(changes: changes, title: null, description: _longTitle),
        settle: true,
      );
      final Rect description = tester.getRect(find.text(_longTitle));
      final Rect action = tester.getRect(details);
      final Rect radio = _indicatorRect(tester, SDGASelectableIndicator.radio);
      expect(description.overlaps(action), isFalse);
      expect(description.overlaps(radio), isFalse);
      final double firstLine = _firstLineCenter(tester, _longTitle);
      expect(action.center.dy, moreOrLessEquals(firstLine, epsilon: 1));
      expect(radio.center.dy, moreOrLessEquals(firstLine, epsilon: 1));
      expect(
        tester.getSemantics(find.text(_longTitle)),
        containsSemantics(label: _longTitle, isInMutuallyExclusiveGroup: true),
      );
      await tester.tap(find.text(_longTitle));
      expect(changes, [true]);
      handle.dispose();
    });
  });

  group('selectable without a title', () {
    for (final direction in TextDirection.values) {
      testWidgets('${direction.name}: the indicator sits at the end of the '
          'description, centred on its first line', (tester) async {
        await pumpSDGA(
          tester,
          Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 320,
              child: SDGACard.selectable(
                indicator: SDGASelectableIndicator.radio,
                description: const Text(_longTitle),
                isSelected: false,
                onSelectionChanged: (_) {},
              ),
            ),
          ),
          textDirection: direction,
        );
        final Rect description = tester.getRect(find.text(_longTitle));
        final Rect radio = _indicatorRect(
          tester,
          SDGASelectableIndicator.radio,
        );
        expect(description.overlaps(radio), isFalse);
        if (direction == TextDirection.ltr) {
          expect(radio.left, greaterThan(description.right));
        } else {
          expect(radio.right, lessThan(description.left));
        }
        expect(
          radio.center.dy,
          moreOrLessEquals(_firstLineCenter(tester, _longTitle), epsilon: 1),
        );
      });
    }

    testWidgets('is a radio button labelled by its description', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SDGACard.selectable(
          indicator: SDGASelectableIndicator.radio,
          description: const Text('Contract 42'),
          isSelected: false,
          onSelectionChanged: (_) {},
        ),
      );
      expect(
        tester.getSemantics(find.text('Contract 42')),
        containsSemantics(
          label: 'Contract 42',
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
        ),
      );
      handle.dispose();
    });
  });
}

void _noop(bool _) {}
