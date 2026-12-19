// Regression tests for "Forms" issues in lib/src/widgets/inputs.
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

const _cities = [
  SDGADropdownItem(value: 'RUH', label: 'Riyadh'),
  SDGADropdownItem(value: 'JED', label: 'Jeddah'),
];

Widget _field(Widget child) =>
    Center(child: SizedBox(width: 300, child: child));

void main() {
  reviewTestWidgets(
    'Forms H1: autocomplete keeps its text field when the parent rebuilds',
    (tester) async {
      final rebuild = ValueNotifier(0);
      await pumpSDGA(
        tester,
        _field(
          ValueListenableBuilder<int>(
            valueListenable: rebuild,
            builder: (_, _, _) => SDGAAutocomplete<String>(
              optionsBuilder: (v) => const [
                'Riyadh',
                'Jeddah',
              ].where((c) => c.toLowerCase().contains(v.text.toLowerCase())),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      final before = tester.state<EditableTextState>(find.byType(EditableText));
      rebuild.value++;
      await tester.pump();
      final after = tester.state<EditableTextState>(find.byType(EditableText));
      expect(
        identical(before, after),
        isTrue,
        reason: 'the EditableText was torn down and recreated',
      );
    },
  );

  reviewTestWidgets(
    'Forms H2: controlled dropdown clears when value goes back to null',
    (tester) async {
      final city = ValueNotifier<String?>(null);
      await pumpSDGA(
        tester,
        _field(
          ValueListenableBuilder<String?>(
            valueListenable: city,
            builder: (_, v, _) => SDGADropdownInput<String>(
              hintText: 'Select',
              value: v,
              items: _cities,
              onSelected: (s) => city.value = s,
            ),
          ),
        ),
      );
      await tester.tap(find.byType(SDGADropdownInput<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Riyadh').last);
      await tester.pumpAndSettle();
      expect(city.value, 'RUH');
      // Close the menu if it is still open.
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.text('Riyadh'), findsOneWidget);

      city.value = null; // e.g. a form reset in the parent
      await tester.pumpAndSettle();
      expect(
        find.text('Riyadh'),
        findsNothing,
        reason: 'value: null must show the empty field, not stale state',
      );
      expect(find.text('Select'), findsOneWidget);
    },
  );

  reviewTestWidgets(
    'Forms H2: an uncontrolled dropdown still keeps its own selection',
    (tester) async {
      final selected = <String?>[];
      await pumpSDGA(
        tester,
        _field(
          SDGADropdownInput<String>(
            hintText: 'Select',
            initialSelection: 'RUH',
            addClearButton: true,
            items: _cities,
            onSelected: selected.add,
          ),
        ),
      );
      expect(find.text('Riyadh'), findsOneWidget);
      await tester.tap(find.byType(SDGADropdownInput<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Jeddah').last);
      await tester.pumpAndSettle();
      expect(selected, ['JED']);
      expect(find.text('Jeddah'), findsOneWidget);
      await tester.tap(find.byType(SDGAButton));
      await tester.pumpAndSettle();
      expect(selected, ['JED', null]);
      expect(find.text('Jeddah'), findsNothing);
      expect(find.text('Select'), findsOneWidget);
    },
  );

  reviewTestWidgets(
    'Forms H2: a controlled dropdown clear button empties the field',
    (tester) async {
      final city = ValueNotifier<String?>('RUH');
      await pumpSDGA(
        tester,
        _field(
          ValueListenableBuilder<String?>(
            valueListenable: city,
            builder: (_, v, _) => SDGADropdownInput<String>(
              hintText: 'Select',
              value: v,
              addClearButton: true,
              items: _cities,
              onSelected: (s) => city.value = s,
            ),
          ),
        ),
      );
      await tester.tap(find.byType(SDGAButton));
      await tester.pumpAndSettle();
      expect(city.value, isNull);
      expect(find.text('Riyadh'), findsNothing);
      expect(find.text('Select'), findsOneWidget);
    },
  );

  reviewTestWidgets(
    'Forms M3: a read-only searchable dropdown does not open on focus',
    (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await pumpSDGA(
        tester,
        _field(
          SDGADropdownInput<String>(
            readOnly: true,
            focusNode: node,
            initialSelection: 'RUH',
            items: _cities,
            onFilter: (q) => _cities,
            onSelected: (_) {},
          ),
        ),
      );
      node.requestFocus();
      await tester.pumpAndSettle();
      expect(find.text('Jeddah'), findsNothing, reason: 'menu opened');
    },
  );

  reviewTestWidgets(
    'Forms M3: read-only dropdown does not open its menu on keyboard focus',
    (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      String? selected;
      await pumpSDGA(
        tester,
        _field(
          SDGADropdownInput<String>(
            readOnly: true,
            focusNode: node,
            initialSelection: 'RUH',
            items: _cities,
            onSelected: (s) => selected = s,
          ),
        ),
      );
      node.requestFocus();
      await tester.pumpAndSettle();
      expect(find.text('Jeddah'), findsNothing, reason: 'menu opened');
      expect(selected, isNull);
    },
  );

  reviewTestWidgets(
    'Forms M4: several group titles and dividers in dropdown items are allowed',
    (tester) async {
      final items = <SDGADropdownItem<int>>[
        const SDGADropdownItem.groupTitle(label: 'A'),
        const SDGADropdownItem(value: 1, label: 'One'),
        const SDGADropdownItem.divider(),
        const SDGADropdownItem.groupTitle(label: 'B'),
        const SDGADropdownItem(value: 2, label: 'Two'),
      ];
      await pumpSDGA(
        tester,
        _field(
          Column(
            children: [
              SDGADropdownInput<int>(items: items, onSelected: (_) {}),
              SDGATextField(
                decoration: SDGAInputDecoration(
                  prefix: SDGAInputDropdownAffix<int>(
                    hint: 'x',
                    items: items,
                    onSelected: (_) {},
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    },
  );

  reviewTestWidgets(
    'Forms M5: prefix icon is greyed when disabled, not when in error',
    (tester) async {
      await pumpSDGA(
        tester,
        _field(
          const Column(
            children: [
              SDGATextField(
                enabled: false,
                decoration: SDGAInputDecoration(
                  prefixIcon: Icon(Icons.search, key: Key('disabled')),
                ),
              ),
              SDGATextField(
                decoration: SDGAInputDecoration(
                  errorText: 'Bad',
                  prefixIcon: Icon(Icons.search, key: Key('error')),
                ),
              ),
            ],
          ),
        ),
      );
      final colors = colorsOf(tester);
      Color? iconColor(String key) =>
          IconTheme.of(tester.element(find.byKey(Key(key)))).color;
      expect(iconColor('disabled'), colors.globals.iconDefaultDisabled);
      expect(iconColor('error'), isNot(colors.globals.iconDefaultDisabled));
    },
  );

  reviewTestWidgets(
    'Forms M7: a scroll that starts on the rating bar does not change the rating',
    (tester) async {
      final changes = <double>[];
      await pumpSDGA(
        tester,
        ListView(
          children: [
            const SizedBox(height: 100),
            Center(child: SDGARatingBar(value: 0, onChanged: changes.add)),
            const SizedBox(height: 2000),
          ],
        ),
      );
      await tester.drag(find.byType(SDGARatingBar), const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
    },
  );

  testWidgets('a whole-star rating bar steps from no rating to one star', (
    tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    final changes = <double>[];
    await pumpSDGA(
      tester,
      Center(
        child: SDGARatingBar(
          value: 0,
          allowFractions: false,
          onChanged: changes.add,
        ),
      ),
    );
    final SemanticsData data = tester
        .getSemantics(find.byType(SDGARatingBar))
        .getSemanticsData();
    expect(data.increasedValue, '1.0');
    expect(data.hasAction(SemanticsAction.decrease), isFalse);
    tester.semantics.performAction(
      find.semantics.byValue('0.0'),
      SemanticsAction.increase,
    );
    await tester.pump();
    expect(changes, [1]);
    handle.dispose();
  });

  testWidgets('a fractional rating bar steps from no rating to half a star', (
    tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    final changes = <double>[];
    await pumpSDGA(
      tester,
      Center(child: SDGARatingBar(value: 0, onChanged: changes.add)),
    );
    final SemanticsData data = tester
        .getSemantics(find.byType(SDGARatingBar))
        .getSemanticsData();
    expect(data.increasedValue, '0.5');
    expect(data.decreasedValue, isEmpty);
    expect(data.hasAction(SemanticsAction.decrease), isFalse);
    tester.semantics.performAction(
      find.semantics.byValue('0.0'),
      SemanticsAction.increase,
    );
    await tester.pump();
    expect(changes, [0.5]);
    handle.dispose();
  });

  for (final TextDirection direction in TextDirection.values) {
    for (final bool allowFractions in <bool>[false, true]) {
      final String mode = allowFractions ? 'fractional' : 'whole-star';
      testWidgets('keyboard from no rating, $mode, ${direction.name}', (
        tester,
      ) async {
        final changes = <double>[];
        await pumpSDGA(
          tester,
          Center(
            child: SDGARatingBar(
              value: 0,
              allowFractions: allowFractions,
              autofocus: true,
              onChanged: changes.add,
            ),
          ),
          textDirection: direction,
        );
        await tester.pump();
        final bool rtl = direction == TextDirection.rtl;
        // The decrease key does nothing at no rating.
        await tester.sendKeyEvent(
          rtl ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft,
        );
        await tester.pump();
        expect(changes, isEmpty);
        // The increase key picks the lowest rating.
        await tester.sendKeyEvent(
          rtl ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight,
        );
        await tester.pump();
        expect(changes, [if (allowFractions) 0.5 else 1.0]);
      });
    }
  }

  testWidgets('semanticFormatterCallback formats the announced ratings', (
    tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await pumpSDGA(
      tester,
      Center(
        child: SDGARatingBar(
          value: 3,
          allowFractions: false,
          onChanged: (_) {},
          semanticFormatterCallback: (value) => '${value.round()} stars',
        ),
      ),
    );
    final SemanticsData data = tester
        .getSemantics(find.byType(SDGARatingBar))
        .getSemanticsData();
    expect(data.value, '3 stars');
    expect(data.increasedValue, '4 stars');
    expect(data.decreasedValue, '2 stars');
    handle.dispose();
  });

  reviewTestWidgets(
    'Forms M7: tapping and sliding across the stars still rate',
    (tester) async {
      final changes = <double>[];
      await pumpSDGA(
        tester,
        Center(child: SDGARatingBar(value: 0, onChanged: changes.add)),
      );
      final bar = tester.getRect(find.byType(SDGARatingBar));
      // Tap the far half of the third star (48px stars with a 4px gap).
      await tester.tapAt(bar.centerLeft + const Offset(52.0 * 2 + 36, 0));
      await tester.pump();
      expect(changes, [3]);
      // Slide from the first star to the last one.
      await tester.dragFrom(
        bar.centerLeft + const Offset(10, 0),
        Offset(bar.width - 20, 0),
      );
      await tester.pump();
      expect(changes, [3, 5]);
    },
  );

  reviewTestWidgets(
    'Forms M8: rating bar survives switching focusNode from a node to null',
    (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      final useNode = ValueNotifier(true);
      await pumpSDGA(
        tester,
        ValueListenableBuilder<bool>(
          valueListenable: useNode,
          builder: (_, v, _) => SDGARatingBar(
            value: 2,
            focusNode: v ? node : null,
            onChanged: (_) {},
          ),
        ),
      );
      useNode.value = false;
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );

  reviewTestWidgets(
    'Forms L1: duplicate option instances in autocomplete do not collide',
    (tester) async {
      await pumpSDGA(
        tester,
        _field(
          SDGAAutocomplete<String>(
            optionsBuilder: (_) => const ['Jeddah', 'Jeddah'],
          ),
        ),
      );
      await tester.tap(find.byType(EditableText));
      await tester.enterText(find.byType(EditableText), 'J');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Jeddah'), findsNWidgets(2));
    },
  );

  reviewTestWidgets(
    'Forms L2: an error widget plus a failing validator does not assert',
    (tester) async {
      final key = GlobalKey<FormState>();
      await pumpSDGA(
        tester,
        _field(
          Form(
            key: key,
            child: SDGATextFormField(
              decoration: const SDGAInputDecoration(error: Text('custom')),
              validator: (_) => 'bad',
            ),
          ),
        ),
      );
      key.currentState!.validate();
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );

  reviewTestWidgets(
    'Forms L3: dropdown affix removed in onSelected does not setState after dispose',
    (tester) async {
      final show = ValueNotifier(true);
      await pumpSDGA(
        tester,
        _field(
          ValueListenableBuilder<bool>(
            valueListenable: show,
            builder: (_, v, _) => v
                ? SDGATextField(
                    decoration: SDGAInputDecoration(
                      prefix: SDGAInputDropdownAffix<String>(
                        hint: 'Code',
                        items: _cities,
                        onSelected: (_) => show.value = false,
                      ),
                    ),
                  )
                : const Text('gone'),
          ),
        ),
      );
      await tester.tap(find.text('Code'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Jeddah').last);
      await tester.pump();
      await tester.pump();
      expect(find.text('gone'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final (name, from, to) in <(String, bool, bool)>[
    ('a node to null', true, false),
    ('null to a node', false, true),
    ('node A to node B', true, true),
  ]) {
    testWidgets('Forms: text field focus styling follows a focusNode swap from '
        '$name', (tester) async {
      final a = FocusNode(), b = FocusNode();
      addTearDown(a.dispose);
      addTearDown(b.dispose);
      final states = WidgetStatesController();
      addTearDown(states.dispose);
      final focusChanges = <bool>[];
      final swapped = ValueNotifier(false);
      addTearDown(swapped.dispose);
      await pumpSDGA(
        tester,
        _field(
          ValueListenableBuilder<bool>(
            valueListenable: swapped,
            builder: (_, s, _) => SDGATextField(
              statesController: states,
              onFocusChanged: focusChanges.add,
              focusNode: s ? (to ? b : null) : (from ? a : null),
            ),
          ),
        ),
      );
      swapped.value = true;
      await tester.pump();

      await tester.tap(find.byType(EditableText));
      await tester.pump();
      if (to) expect(b.hasFocus, isTrue);
      expect(states.value, contains(WidgetState.focused));
      expect(focusChanges, [true]);

      FocusManager.instance.primaryFocus!.unfocus();
      await tester.pump();
      expect(states.value, isNot(contains(WidgetState.focused)));
      expect(focusChanges, [true, false]);
    });
  }
}
