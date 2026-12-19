// Keyboard navigation and menu item semantics of SDGADropdownInput, mirroring
// Flutter's DropdownMenu (upstream 04e1b17, ce2fe59, 896cd91, c093967) and
// PopupMenuItem/MenuItemButton semantics (upstream 681e341, 7015afc).
import 'dart:ui' show CheckedState, SemanticsRole, Tristate;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_design_system/src/src.dart' show RenderDropdownItem;
import 'package:sdga_icons/sdga_icons.dart';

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

/// Pumps [dropdown] and focuses it like Tab would, which opens the menu.
Future<void> _pumpAndFocus(
  WidgetTester tester,
  FocusNode focusNode,
  Widget dropdown, {
  TextDirection textDirection = TextDirection.ltr,
}) async {
  await pumpSDGA(
    tester,
    Padding(padding: const EdgeInsets.all(16), child: dropdown),
    textDirection: textDirection,
  );
  focusNode.requestFocus();
  await tester.pumpAndSettle();
  expect(_isOpen(tester), isTrue);
}

void main() {
  late FocusNode focusNode;
  setUp(() => focusNode = FocusNode());
  tearDown(() => focusNode.dispose());

  group('SDGADropdownInput keyboard navigation', () {
    for (final direction in TextDirection.values) {
      testWidgets('arrows skip titles, dividers and disabled items and wrap '
          '(${direction.name})', (tester) async {
        await _pumpAndFocus(
          tester,
          focusNode,
          SDGADropdownInput<int>(focusNode: focusNode, items: _groupedItems),
          textDirection: direction,
        );
        expect(_highlighted(tester), isNull);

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

        // Left and right don't move the highlight in either direction.
        await _key(tester, LogicalKeyboardKey.arrowLeft);
        await _key(tester, LogicalKeyboardKey.arrowRight);
        expect(_highlighted(tester), 'Three');
        expect(_isOpen(tester), isTrue);
      });
    }

    testWidgets('up first highlights the last item', (tester) async {
      await _pumpAndFocus(
        tester,
        focusNode,
        SDGADropdownInput<int>(focusNode: focusNode, items: _groupedItems),
      );
      await _key(tester, LogicalKeyboardKey.arrowUp);
      expect(_highlighted(tester), 'Four');
    });

    testWidgets('the first press highlights the current selection', (
      tester,
    ) async {
      await _pumpAndFocus(
        tester,
        focusNode,
        SDGADropdownInput<int>(
          focusNode: focusNode,
          initialSelection: 3,
          items: _groupedItems,
        ),
      );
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
      await _pumpAndFocus(
        tester,
        focusNode,
        SDGADropdownInput<int>(
          focusNode: focusNode,
          items: _groupedItems,
          onSelected: selected.add,
        ),
      );
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await _key(tester, LogicalKeyboardKey.enter);
      expect(selected, [3]);
      expect(_isOpen(tester), isFalse);
      expect(find.text('Three'), findsOneWidget); // shown in the field
    });

    testWidgets('Escape closes the menu without selecting', (tester) async {
      final selected = <int?>[];
      await _pumpAndFocus(
        tester,
        focusNode,
        SDGADropdownInput<int>(
          focusNode: focusNode,
          items: _groupedItems,
          onSelected: selected.add,
        ),
      );
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await _key(tester, LogicalKeyboardKey.escape);
      expect(_isOpen(tester), isFalse);
      expect(selected, isEmpty);
    });

    testWidgets('the highlight is cleared when the menu reopens', (
      tester,
    ) async {
      await _pumpAndFocus(
        tester,
        focusNode,
        SDGADropdownInput<int>(focusNode: focusNode, items: _groupedItems),
      );
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await _key(tester, LogicalKeyboardKey.escape);
      focusNode.requestFocus();
      await tester.pumpAndSettle();
      expect(_isOpen(tester), isTrue);
      expect(_highlighted(tester), isNull);
    });

    testWidgets('the highlighted item is drawn like a focused item', (
      tester,
    ) async {
      await _pumpAndFocus(
        tester,
        focusNode,
        SDGADropdownInput<int>(focusNode: focusNode, items: _groupedItems),
      );
      Border? borderOf(String label) {
        final box = tester.widget<DecoratedBox>(
          find
              .ancestor(
                of: find.text(label),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        return (box.decoration as BoxDecoration).border as Border?;
      }

      expect(borderOf('One'), isNull);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(
        borderOf('One'),
        Border.all(color: colorsOf(tester).controls.neutralFocused),
      );
      expect(borderOf('Three'), isNull);
    });

    testWidgets('multiselect: Enter toggles the highlighted item, menu stays', (
      tester,
    ) async {
      final changes = <List<int>>[];
      await _pumpAndFocus(
        tester,
        focusNode,
        SDGADropdownInput<int>.multiselect(
          focusNode: focusNode,
          items: _groupedItems,
          onMultiSelected: changes.add,
        ),
      );
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await _key(tester, LogicalKeyboardKey.enter);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await _key(tester, LogicalKeyboardKey.enter);
      expect(changes, [
        [1],
        [1, 3],
      ]);
      expect(_isOpen(tester), isTrue);
      expect(_highlighted(tester), 'Three');
      await _key(tester, LogicalKeyboardKey.enter);
      expect(changes.last, [1]);
    });

    testWidgets('searchable: typing filters and highlights the first match', (
      tester,
    ) async {
      final selected = <int?>[];
      const items = <SDGADropdownItem<int>>[
        SDGADropdownItem(value: 1, label: 'Riyadh'),
        SDGADropdownItem(value: 2, label: 'Jeddah', enabled: false),
        SDGADropdownItem(value: 3, label: 'Dammam'),
        SDGADropdownItem(value: 4, label: 'Medina'),
      ];
      await _pumpAndFocus(
        tester,
        focusNode,
        SDGADropdownInput<int>(
          focusNode: focusNode,
          items: items,
          onSelected: selected.add,
          onFilter: (text) => items
              .where((i) => i.label!.toLowerCase().contains(text.toLowerCase()))
              .toList(),
        ),
      );
      await tester.enterText(find.byType(EditableText), 'E');
      await tester.pumpAndSettle();
      // Jeddah is disabled, so Medina is the first match.
      expect(find.byType(RenderDropdownItem<int>), findsNWidgets(2));
      expect(_highlighted(tester), 'Medina');

      await tester.enterText(find.byType(EditableText), 'a');
      await tester.pumpAndSettle();
      expect(_highlighted(tester), 'Riyadh');
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_highlighted(tester), 'Dammam');
      // Left and right move the caret, not the highlight.
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_highlighted(tester), 'Dammam');
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .controller
            .selection,
        const TextSelection.collapsed(offset: 0),
      );

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(selected, [3]);
      expect(_isOpen(tester), isFalse);
    });

    testWidgets('searchable: clearing the text clears the highlight', (
      tester,
    ) async {
      const items = <SDGADropdownItem<int>>[
        SDGADropdownItem(value: 1, label: 'Riyadh'),
        SDGADropdownItem(value: 2, label: 'Dammam'),
      ];
      await _pumpAndFocus(
        tester,
        focusNode,
        SDGADropdownInput<int>(
          focusNode: focusNode,
          items: items,
          onFilter: (text) => items,
        ),
      );
      await tester.enterText(find.byType(EditableText), 'dam');
      await tester.pumpAndSettle();
      expect(_highlighted(tester), 'Dammam');
      await tester.enterText(find.byType(EditableText), '');
      await tester.pumpAndSettle();
      expect(_highlighted(tester), isNull);
    });

    testWidgets('searchable multiselect: submitting keeps the field focused', (
      tester,
    ) async {
      final changes = <List<int>>[];
      const items = <SDGADropdownItem<int>>[
        SDGADropdownItem(value: 1, label: 'Riyadh'),
        SDGADropdownItem(value: 2, label: 'Dammam'),
      ];
      await _pumpAndFocus(
        tester,
        focusNode,
        SDGADropdownInput<int>.multiselect(
          focusNode: focusNode,
          items: items,
          onMultiSelected: changes.add,
          onFilter: (text) => items,
        ),
      );
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(changes, [
        [1],
      ]);
      expect(focusNode.hasFocus, isTrue);
      expect(_isOpen(tester), isTrue);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_highlighted(tester), 'Dammam');
    });

    for (final useBuilder in [false, true]) {
      testWidgets('the highlighted item is scrolled into view '
          '(useBuilder: $useBuilder)', (tester) async {
        await _pumpAndFocus(
          tester,
          focusNode,
          SDGADropdownInput<int>(
            focusNode: focusNode,
            useBuilder: useBuilder,
            items: [
              for (var i = 0; i < 40; i++)
                SDGADropdownItem(value: i, label: 'Item $i'),
            ],
          ),
        );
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
    }

    testWidgets('tapping still works and shows no highlight', (tester) async {
      final selected = <int?>[];
      await pumpSDGA(
        tester,
        SDGADropdownInput<int>(items: _groupedItems, onSelected: selected.add),
      );
      await tester.tap(find.byType(SDGADropdownInput<int>));
      await tester.pumpAndSettle();
      expect(_isOpen(tester), isTrue);
      expect(_highlighted(tester), isNull);
      await tester.tap(find.text('Four'));
      await tester.pumpAndSettle();
      expect(selected, [4]);
      expect(_isOpen(tester), isFalse);
    });

    testWidgets('disabled and read-only dropdowns ignore the keys', (
      tester,
    ) async {
      await _pumpAndFocus(
        tester,
        focusNode,
        SDGADropdownInput<int>(focusNode: focusNode, items: _groupedItems),
      );
      await _key(tester, LogicalKeyboardKey.escape);
      expect(_isOpen(tester), isFalse);
      // Closed: arrows do nothing and don't throw.
      focusNode.requestFocus();
      await tester.pump();
      await pumpSDGA(
        tester,
        SDGADropdownInput<int>(
          focusNode: focusNode,
          readOnly: true,
          items: _groupedItems,
        ),
      );
      focusNode.requestFocus();
      await tester.pumpAndSettle();
      expect(_isOpen(tester), isFalse);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await _key(tester, LogicalKeyboardKey.enter);
      expect(_isOpen(tester), isFalse);
      expect(tester.takeException(), isNull);
    });

    // material_ui 1.14.0 DropdownMenu restores the focus node's
    // canRequestFocus when the menu is enabled again.
    for (final bool searchable in <bool>[false, true]) {
      testWidgets('takes the focus again after it is re-enabled '
          '(searchable: $searchable)', (tester) async {
        Widget dropdown(bool enabled) => SDGADropdownInput<int>(
          focusNode: focusNode,
          items: _groupedItems,
          enabled: enabled,
          onFilter: searchable ? (_) => _groupedItems : null,
        );
        await pumpSDGA(tester, dropdown(false));
        focusNode.requestFocus();
        await tester.pumpAndSettle();
        expect(focusNode.hasFocus, isFalse);

        await pumpSDGA(tester, dropdown(true));
        await pumpSDGA(tester, dropdown(false));
        await pumpSDGA(tester, dropdown(true));
        expect(focusNode.canRequestFocus, isTrue);
        focusNode.requestFocus();
        await tester.pumpAndSettle();
        expect(focusNode.hasFocus, isTrue);
      });
    }
  });

  group('SDGADropdownInput item semantics', () {
    SemanticsData dataOf(WidgetTester tester, String label) => tester
        .getSemantics(
          find.descendant(
            of: find.byType(RenderDropdownItem<int>),
            matching: find.text(label),
          ),
        )
        .getSemanticsData();

    testWidgets('items are menu items with enabled and selected state', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SDGADropdownInput<int>(initialSelection: 3, items: _groupedItems),
      );
      await tester.tap(find.byType(SDGADropdownInput<int>));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final three = dataOf(tester, 'Three');
      expect(three.role, SemanticsRole.menuItem);
      expect(three.label, 'Three');
      expect(three.flagsCollection.isButton, isTrue);
      expect(three.flagsCollection.isEnabled, Tristate.isTrue);
      expect(three.flagsCollection.isSelected, Tristate.isTrue);
      expect(three.hasAction(SemanticsAction.tap), isTrue);

      final one = dataOf(tester, 'One');
      expect(one.role, SemanticsRole.menuItem);
      expect(one.flagsCollection.isSelected, Tristate.isFalse);

      final two = dataOf(tester, 'Two');
      expect(two.role, SemanticsRole.menuItem);
      expect(two.flagsCollection.isEnabled, Tristate.isFalse);
      expect(two.hasAction(SemanticsAction.tap), isFalse);

      // Group titles are plain text, inside the menu.
      expect(dataOf(tester, 'Group A').role, SemanticsRole.none);
      final menu = allSemanticsNodes(tester)
          .where((n) => n.getSemanticsData().role == SemanticsRole.menu);
      expect(menu, hasLength(1));
      handle.dispose();
    });

    testWidgets('multiselect items are checkbox menu items', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SDGADropdownInput<int>.multiselect(
          initialSelections: const [1],
          items: _groupedItems,
        ),
      );
      await tester.tap(find.byType(SDGADropdownInput<int>));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final one = dataOf(tester, 'One');
      expect(one.role, SemanticsRole.menuItemCheckbox);
      expect(one.flagsCollection.isChecked, CheckedState.isTrue);
      expect(one.flagsCollection.isEnabled, Tristate.isTrue);
      final three = dataOf(tester, 'Three');
      expect(three.role, SemanticsRole.menuItemCheckbox);
      expect(three.flagsCollection.isChecked, CheckedState.isFalse);

      await tester.tap(find.text('Three'));
      await tester.pumpAndSettle();
      expect(
        dataOf(tester, 'Three').flagsCollection.isChecked,
        CheckedState.isTrue,
      );
      handle.dispose();
    });

    testWidgets('dropdown affix items are menu items', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SDGATextField(
          decoration: SDGAInputDecoration(
            prefix: SDGAInputDropdownAffix<int>(
              hint: 'Code',
              selectedItem: 1,
              onSelected: (_) {},
              items: _groupedItems,
            ),
          ),
        ),
      );
      await tester.tap(find.text('One'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final data = dataOf(tester, 'Four');
      expect(data.role, SemanticsRole.menuItem);
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.flagsCollection.isEnabled, Tristate.isTrue);
      handle.dispose();
    });
  });

  for (final (TextDirection direction, String clear) in [
    (TextDirection.ltr, 'Clear text'),
    (TextDirection.rtl, 'محو النص'),
  ]) {
    testWidgets('the clear button is announced as "$clear" '
        '(${direction.name})', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SDGADropdownInput<int>(
          items: _groupedItems,
          value: 1,
          addClearButton: true,
          onSelected: (_) {},
        ),
        textDirection: direction,
      );
      expect(
        tester.getSemantics(
          find.widgetWithIcon(SDGAButton, SDGAIconsStroke.cancel01),
        ),
        containsSemantics(isButton: true, tooltip: clear, hasTapAction: true),
      );
      handle.dispose();
    });
  }

  testWidgets('the open menu is named after the field label', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpSDGA(
      tester,
      Center(
        child: SizedBox(
          width: 300,
          child: SDGADropdownInput<int>(
            labelText: 'City',
            items: _groupedItems,
          ),
        ),
      ),
    );
    await tester.tap(find.byType(SDGADropdownInput<int>));
    await tester.pumpAndSettle();
    final SemanticsNode menu = tester.getSemantics(
      find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.role == SemanticsRole.menu,
      ),
    );
    expect(menu.label, 'City');
    handle.dispose();
  });
}
