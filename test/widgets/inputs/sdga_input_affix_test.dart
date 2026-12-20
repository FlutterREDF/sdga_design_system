// Keyboard navigation and menu item semantics of SDGAInputDropdownAffix,
// matching SDGADropdownInput (which mirrors Flutter's DropdownMenu).
import 'dart:ui' show SemanticsRole, Tristate;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_design_system/src/src.dart' show RenderDropdownItem;

import '../../helpers/helpers.dart';

const _groupedItems = <SDGADropdownItem<int>>[
  SDGADropdownItem.groupTitle(label: 'Group A'),
  SDGADropdownItem(value: 1, label: 'One'),
  SDGADropdownItem(value: 2, label: 'Two', enabled: false),
  SDGADropdownItem.divider(),
  SDGADropdownItem.groupTitle(label: 'Group B'),
  SDGADropdownItem(value: 3, label: 'Three'),
  SDGADropdownItem(value: 4, label: 'Four'),
];

/// The label of the highlighted item, or null.
String? _highlighted(WidgetTester tester) {
  final items = tester
      .widgetList<RenderDropdownItem<int>>(find.byType(RenderDropdownItem<int>))
      .where((item) => item.highlighted)
      .toList();
  expect(items.length, lessThanOrEqualTo(1));
  return items.isEmpty ? null : items.single.item.label;
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

bool _isOpen(WidgetTester tester) =>
    find.byType(RenderDropdownItem<int>).evaluate().isNotEmpty;

FocusNode? get _primaryFocus => FocusManager.instance.primaryFocus;

/// The focus node of the affix button, the one Tab reaches.
FocusNode _affixFocusNode(WidgetTester tester) => Focus.of(
  tester.element(
    find.descendant(
      of: find.byType(SDGAInputDropdownAffix<int>),
      matching: find.byType(SDGAExpandIcon),
    ),
  ),
);

/// A text field with a country-code style dropdown prefix.
Widget _field({
  FocusNode? focusNode,
  List<SDGADropdownItem<int>> items = _groupedItems,
  int? selectedItem,
  ValueChanged<int?>? onSelected,
  bool enabled = true,
}) {
  return Padding(
    padding: const EdgeInsets.all(16),
    child: SDGATextField(
      focusNode: focusNode,
      enabled: enabled,
      decoration: SDGAInputDecoration(
        prefix: SDGAInputDropdownAffix<int>(
          hint: 'Code',
          items: items,
          selectedItem: selectedItem,
          onSelected: onSelected ?? (_) {},
        ),
      ),
    ),
  );
}

/// Focuses the affix button, like Tab would, and opens the menu with Enter.
Future<void> _focusAffixAndOpen(WidgetTester tester) async {
  _affixFocusNode(tester).requestFocus();
  await tester.pumpAndSettle();
  expect(_isOpen(tester), isFalse);
  await _key(tester, LogicalKeyboardKey.enter);
  expect(_isOpen(tester), isTrue);
  expect(_highlighted(tester), isNull);
}

void main() {
  group('SDGAInputDropdownAffix keyboard navigation', () {
    for (final direction in TextDirection.values) {
      testWidgets('arrows skip titles, dividers and disabled items and wrap '
          '(${direction.name})', (tester) async {
        await pumpSDGA(tester, _field(), textDirection: direction);
        await _focusAffixAndOpen(tester);

        await _key(tester, LogicalKeyboardKey.arrowDown);
        expect(_highlighted(tester), 'One');
        await _key(tester, LogicalKeyboardKey.arrowDown);
        expect(_highlighted(tester), 'Three'); // skips Two, divider, title
        await _key(tester, LogicalKeyboardKey.arrowDown);
        expect(_highlighted(tester), 'Four');
        await _key(tester, LogicalKeyboardKey.arrowDown);
        expect(_highlighted(tester), 'One'); // wraps
        await _key(tester, LogicalKeyboardKey.arrowUp);
        expect(_highlighted(tester), 'Four'); // wraps back
        await _key(tester, LogicalKeyboardKey.arrowUp);
        expect(_highlighted(tester), 'Three');
        // The focus stays on the affix.
        expect(_primaryFocus, _affixFocusNode(tester));
        expect(_isOpen(tester), isTrue);
      });
    }

    testWidgets('up first highlights the last item', (tester) async {
      await pumpSDGA(tester, _field());
      await _focusAffixAndOpen(tester);
      await _key(tester, LogicalKeyboardKey.arrowUp);
      expect(_highlighted(tester), 'Four');
    });

    testWidgets('the first press highlights the current selection', (
      tester,
    ) async {
      await pumpSDGA(tester, _field(selectedItem: 3));
      _affixFocusNode(tester).requestFocus();
      await tester.pumpAndSettle();
      await _key(tester, LogicalKeyboardKey.enter);
      expect(_highlighted(tester), isNull);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_highlighted(tester), 'Three');
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_highlighted(tester), 'Four');
    });

    testWidgets('Enter selects the highlighted item and closes the menu', (
      tester,
    ) async {
      final selected = <int?>[];
      await pumpSDGA(tester, _field(onSelected: selected.add));
      await _focusAffixAndOpen(tester);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await _key(tester, LogicalKeyboardKey.enter);
      expect(selected, [3]);
      expect(_isOpen(tester), isFalse);
      expect(_primaryFocus, _affixFocusNode(tester));
    });

    testWidgets('Escape closes the menu without selecting', (tester) async {
      final selected = <int?>[];
      await pumpSDGA(tester, _field(onSelected: selected.add));
      await _focusAffixAndOpen(tester);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await _key(tester, LogicalKeyboardKey.escape);
      expect(_isOpen(tester), isFalse);
      expect(selected, isEmpty);
      expect(_primaryFocus, _affixFocusNode(tester));
    });

    testWidgets('the highlight is cleared when the menu reopens', (
      tester,
    ) async {
      await pumpSDGA(tester, _field());
      await _focusAffixAndOpen(tester);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_highlighted(tester), 'One');
      await _key(tester, LogicalKeyboardKey.escape);
      // Enter with no highlight still toggles the menu.
      await _key(tester, LogicalKeyboardKey.enter);
      expect(_isOpen(tester), isTrue);
      expect(_highlighted(tester), isNull);
    });

    testWidgets('the highlighted item is scrolled into view', (tester) async {
      await pumpSDGA(
        tester,
        _field(
          items: [
            for (var i = 0; i < 40; i++)
              SDGADropdownItem(value: i, label: 'Item $i'),
          ],
        ),
      );
      await _focusAffixAndOpen(tester);
      Rect menuRect() => tester.getRect(
        find
            .ancestor(
              of: find.byType(RenderDropdownItem<int>).first,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      bool fullyVisible(String label) {
        final rect = tester.getRect(find.text(label));
        final menu = menuRect();
        return rect.top >= menu.top - 0.5 && rect.bottom <= menu.bottom + 0.5;
      }

      // Up wraps around to the last item, far below the fold.
      await _key(tester, LogicalKeyboardKey.arrowUp);
      expect(_highlighted(tester), 'Item 39');
      expect(fullyVisible('Item 39'), isTrue);
      // Down wraps back to the first item, at the top.
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_highlighted(tester), 'Item 0');
      expect(fullyVisible('Item 0'), isTrue);
      for (var i = 0; i < 10; i++) {
        await _key(tester, LogicalKeyboardKey.arrowDown);
      }
      expect(_highlighted(tester), 'Item 10');
      expect(fullyVisible('Item 10'), isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'with the text field focused, the keys drive the menu and the field '
      'keeps the focus',
      (tester) async {
        final fieldFocus = FocusNode();
        addTearDown(fieldFocus.dispose);
        final selected = <int?>[];
        await pumpSDGA(
          tester,
          _field(focusNode: fieldFocus, onSelected: selected.add),
        );
        fieldFocus.requestFocus();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Code'));
        await tester.pumpAndSettle();
        expect(_isOpen(tester), isTrue);
        expect(fieldFocus.hasPrimaryFocus, isTrue);

        // With nothing highlighted, Enter is left to the field.
        expect(await tester.sendKeyEvent(LogicalKeyboardKey.enter), isFalse);
        await tester.pumpAndSettle();
        expect(_isOpen(tester), isTrue);

        await _key(tester, LogicalKeyboardKey.arrowDown);
        expect(_highlighted(tester), 'One');
        await _key(tester, LogicalKeyboardKey.arrowDown);
        expect(_highlighted(tester), 'Three');
        await _key(tester, LogicalKeyboardKey.arrowUp);
        expect(_highlighted(tester), 'One');
        // Enter goes to the menu, so the field does not see it.
        expect(await tester.sendKeyEvent(LogicalKeyboardKey.enter), isTrue);
        await tester.pumpAndSettle();
        expect(selected, [1]);
        expect(_isOpen(tester), isFalse);
        expect(fieldFocus.hasPrimaryFocus, isTrue);

        // With the menu closed, the keys are left to the field again.
        await _key(tester, LogicalKeyboardKey.arrowDown);
        expect(await tester.sendKeyEvent(LogicalKeyboardKey.enter), isFalse);
        await tester.pumpAndSettle();
        expect(selected, [1]);
        expect(_isOpen(tester), isFalse);
      },
    );

    testWidgets('with the text field focused, Escape closes the menu', (
      tester,
    ) async {
      final fieldFocus = FocusNode();
      addTearDown(fieldFocus.dispose);
      final selected = <int?>[];
      await pumpSDGA(
        tester,
        _field(focusNode: fieldFocus, onSelected: selected.add),
      );
      fieldFocus.requestFocus();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Code'));
      await tester.pumpAndSettle();
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await _key(tester, LogicalKeyboardKey.escape);
      expect(_isOpen(tester), isFalse);
      expect(selected, isEmpty);
      expect(fieldFocus.hasPrimaryFocus, isTrue);
    });

    testWidgets('keys in another text field do not drive the menu', (
      tester,
    ) async {
      final otherFocus = FocusNode();
      addTearDown(otherFocus.dispose);
      final selected = <int?>[];
      await pumpSDGA(
        tester,
        Column(
          children: [
            _field(onSelected: selected.add),
            SDGATextField(focusNode: otherFocus),
          ],
        ),
      );
      await tester.tap(find.text('Code'));
      await tester.pumpAndSettle();
      expect(_isOpen(tester), isTrue);
      otherFocus.requestFocus();
      await tester.pump();
      expect(_isOpen(tester), isTrue);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await _key(tester, LogicalKeyboardKey.enter);
      expect(_highlighted(tester), isNull);
      expect(selected, isEmpty);
      expect(otherFocus.hasPrimaryFocus, isTrue);
    });

    testWidgets('tapping still works and shows no highlight', (tester) async {
      final selected = <int?>[];
      await pumpSDGA(tester, _field(onSelected: selected.add));
      await tester.tap(find.text('Code'));
      await tester.pumpAndSettle();
      expect(_isOpen(tester), isTrue);
      expect(_highlighted(tester), isNull);
      await tester.tap(find.text('Four'));
      await tester.pumpAndSettle();
      expect(selected, [4]);
      expect(_isOpen(tester), isFalse);
    });

    testWidgets('a disabled affix ignores the keys', (tester) async {
      final selected = <int?>[];
      await pumpSDGA(tester, _field(enabled: false, onSelected: selected.add));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.enter);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await _key(tester, LogicalKeyboardKey.enter);
      expect(_isOpen(tester), isFalse);
      expect(selected, isEmpty);
    });

    testWidgets('removing the affix while its menu is open is safe', (
      tester,
    ) async {
      final fieldFocus = FocusNode();
      addTearDown(fieldFocus.dispose);
      final show = ValueNotifier(true);
      addTearDown(show.dispose);
      await pumpSDGA(
        tester,
        ValueListenableBuilder<bool>(
          valueListenable: show,
          builder: (_, v, _) => v
              ? _field(focusNode: fieldFocus)
              : SDGATextField(focusNode: fieldFocus),
        ),
      );
      fieldFocus.requestFocus();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Code'));
      await tester.pumpAndSettle();
      expect(_isOpen(tester), isTrue);
      show.value = false;
      await tester.pumpAndSettle();
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await _key(tester, LogicalKeyboardKey.enter);
      expect(tester.takeException(), isNull);
    });
  });

  group('SDGAInputDropdownAffix item semantics', () {
    testWidgets('items are menu items with enabled and selected state', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(tester, _field(selectedItem: 3));
      await tester.tap(find.text('Three'));
      await tester.pumpAndSettle();
      SemanticsData dataOf(String label) => tester
          .getSemantics(
            find.descendant(
              of: find.byType(RenderDropdownItem<int>),
              matching: find.text(label),
            ),
          )
          .getSemanticsData();

      final three = dataOf('Three');
      expect(three.role, SemanticsRole.menuItem);
      expect(three.flagsCollection.isButton, isTrue);
      expect(three.flagsCollection.isEnabled, Tristate.isTrue);
      expect(three.flagsCollection.isSelected, Tristate.isTrue);
      expect(dataOf('Four').flagsCollection.isSelected, Tristate.isFalse);
      expect(dataOf('Two').flagsCollection.isEnabled, Tristate.isFalse);
      handle.dispose();
    });
  });
}
