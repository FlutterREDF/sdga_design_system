import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

const _cities = <SDGADropdownItem<String>>[
  SDGADropdownItem(value: 'RUH', label: 'Riyadh'),
  SDGADropdownItem(value: 'JED', label: 'Jeddah'),
  SDGADropdownItem(value: 'DMM', label: 'Dammam'),
];

const _languages = <SDGADropdownItem<String>>[
  SDGADropdownItem(value: 'ar', label: 'Arabic'),
  SDGADropdownItem(value: 'en', label: 'English'),
  SDGADropdownItem(value: 'fr', label: 'French'),
];

final Finder _dropdown = find.byType(SDGADropdownInput<String>);

/// The text shown in the dropdown field (the selection or the hint).
bool _shows(WidgetTester tester, String text) => find
    .descendant(of: _dropdown, matching: find.text(text))
    .evaluate()
    .isNotEmpty;

/// Holds the "parent" state, like a cubit would, and rebuilds the field.
class _Parent<V> extends StatefulWidget {
  const _Parent({super.key, required this.initial, required this.builder});

  final V initial;
  final Widget Function(V value) builder;

  @override
  State<_Parent<V>> createState() => _ParentState<V>();
}

class _ParentState<V> extends State<_Parent<V>> {
  late V value = widget.initial;

  void emit(V next) => setState(() => value = next);

  @override
  Widget build(BuildContext context) => widget.builder(value);
}

Future<void> _pump(WidgetTester tester, Widget child) => pumpSDGA(
  tester,
  SingleChildScrollView(padding: const EdgeInsets.all(16), child: child),
);

void main() {
  group('SDGADropdownFormField value', () {
    Future<void> select(WidgetTester tester, String label) async {
      await tester.tap(_dropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }

    testWidgets('follows the parent, without calling onSelected', (
      tester,
    ) async {
      final parentKey = GlobalKey<_ParentState<String?>>();
      final fieldKey = GlobalKey<FormFieldState<String>>();
      final changes = <String?>[];
      await _pump(
        tester,
        _Parent<String?>(
          key: parentKey,
          initial: 'RUH',
          builder: (value) => SDGADropdownFormField<String>(
            key: fieldKey,
            value: value,
            hintText: 'Select',
            items: _cities,
            onSelected: changes.add,
          ),
        ),
      );
      expect(fieldKey.currentState!.value, 'RUH');
      expect(_shows(tester, 'Riyadh'), isTrue);

      parentKey.currentState!.emit('JED');
      await tester.pumpAndSettle();
      expect(fieldKey.currentState!.value, 'JED');
      expect(_shows(tester, 'Jeddah'), isTrue);
      expect(_shows(tester, 'Riyadh'), isFalse);

      parentKey.currentState!.emit(null);
      await tester.pumpAndSettle();
      expect(fieldKey.currentState!.value, isNull);
      expect(_shows(tester, 'Jeddah'), isFalse);
      expect(_shows(tester, 'Select'), isTrue);

      expect(changes, isEmpty);
      expect(fieldKey.currentState!.hasInteractedByUser, isFalse);
    });

    testWidgets('a user pick calls onSelected and is kept', (tester) async {
      final parentKey = GlobalKey<_ParentState<String?>>();
      final fieldKey = GlobalKey<FormFieldState<String>>();
      final changes = <String?>[];
      await _pump(
        tester,
        _Parent<String?>(
          key: parentKey,
          initial: 'RUH',
          builder: (value) => SDGADropdownFormField<String>(
            key: fieldKey,
            value: value,
            items: _cities,
            onSelected: changes.add,
          ),
        ),
      );
      await select(tester, 'Dammam');
      expect(changes, <String?>['DMM']);
      expect(fieldKey.currentState!.value, 'DMM');

      // A rebuild with the same value keeps the pick.
      parentKey.currentState!.emit('RUH');
      await tester.pumpAndSettle();
      expect(fieldKey.currentState!.value, 'DMM');
      expect(_shows(tester, 'Dammam'), isTrue);
    });

    testWidgets('reset returns to the current value', (tester) async {
      final parentKey = GlobalKey<_ParentState<String?>>();
      final fieldKey = GlobalKey<FormFieldState<String>>();
      await _pump(
        tester,
        _Parent<String?>(
          key: parentKey,
          initial: 'RUH',
          builder: (value) => SDGADropdownFormField<String>(
            key: fieldKey,
            value: value,
            items: _cities,
          ),
        ),
      );
      parentKey.currentState!.emit('JED');
      await tester.pumpAndSettle();
      await select(tester, 'Dammam');
      fieldKey.currentState!.reset();
      await tester.pumpAndSettle();
      expect(fieldKey.currentState!.value, 'JED');
      expect(_shows(tester, 'Jeddah'), isTrue);
    });

    testWidgets('validation sees the new value', (tester) async {
      final parentKey = GlobalKey<_ParentState<String?>>();
      final formKey = GlobalKey<FormState>();
      await _pump(
        tester,
        Form(
          key: formKey,
          child: _Parent<String?>(
            key: parentKey,
            initial: null,
            builder: (value) => SDGADropdownFormField<String>(
              value: value,
              items: _cities,
              validator: (value) => value == null ? 'Required' : null,
            ),
          ),
        ),
      );
      expect(formKey.currentState!.validate(), isFalse);
      parentKey.currentState!.emit('JED');
      await tester.pumpAndSettle();
      expect(formKey.currentState!.validate(), isTrue);
      await tester.pumpAndSettle();
      expect(find.text('Required'), findsNothing);
    });

    test('asserts when both value and initialValue are given', () {
      expect(
        () => SDGADropdownFormField<String>(
          value: 'RUH',
          initialValue: 'JED',
          items: _cities,
        ),
        throwsAssertionError,
      );
    });
  });

  group('SDGAMultiselectDropdownFormField value', () {
    Future<void> toggle(WidgetTester tester, List<String> labels) async {
      await tester.tap(_dropdown);
      await tester.pumpAndSettle();
      for (final label in labels) {
        await tester.tap(find.text(label).last);
        await tester.pumpAndSettle();
      }
      await tester.tap(_dropdown, warnIfMissed: false);
      await tester.pumpAndSettle();
    }

    testWidgets('follows the parent, without calling onMultiSelected', (
      tester,
    ) async {
      final parentKey = GlobalKey<_ParentState<List<String>?>>();
      final fieldKey = GlobalKey<FormFieldState<List<String>>>();
      final changes = <List<String>>[];
      await _pump(
        tester,
        _Parent<List<String>?>(
          key: parentKey,
          initial: const <String>['en'],
          builder: (value) => SDGAMultiselectDropdownFormField<String>(
            key: fieldKey,
            value: value,
            hintText: 'Select',
            items: _languages,
            onMultiSelected: changes.add,
          ),
        ),
      );
      expect(fieldKey.currentState!.value, <String>['en']);
      expect(_shows(tester, 'English'), isTrue);

      // A new list with the same elements changes nothing.
      parentKey.currentState!.emit(<String>['en']);
      await tester.pumpAndSettle();
      expect(fieldKey.currentState!.value, <String>['en']);

      parentKey.currentState!.emit(<String>['ar', 'fr']);
      await tester.pumpAndSettle();
      expect(fieldKey.currentState!.value, <String>['ar', 'fr']);
      expect(_shows(tester, 'Arabic, French'), isTrue);

      parentKey.currentState!.emit(<String>[]);
      await tester.pumpAndSettle();
      expect(fieldKey.currentState!.value, isEmpty);
      expect(_shows(tester, 'Select'), isTrue);

      parentKey.currentState!.emit(<String>['fr']);
      await tester.pumpAndSettle();
      expect(_shows(tester, 'French'), isTrue);
      parentKey.currentState!.emit(null);
      await tester.pumpAndSettle();
      expect(fieldKey.currentState!.value, isEmpty);
      expect(_shows(tester, 'Select'), isTrue);

      expect(changes, isEmpty);
      expect(fieldKey.currentState!.hasInteractedByUser, isFalse);
    });

    testWidgets('a user pick calls onMultiSelected and is kept', (
      tester,
    ) async {
      final parentKey = GlobalKey<_ParentState<List<String>?>>();
      final fieldKey = GlobalKey<FormFieldState<List<String>>>();
      final changes = <List<String>>[];
      await _pump(
        tester,
        _Parent<List<String>?>(
          key: parentKey,
          initial: const <String>['en'],
          builder: (value) => SDGAMultiselectDropdownFormField<String>(
            key: fieldKey,
            value: value,
            items: _languages,
            onMultiSelected: changes.add,
          ),
        ),
      );
      await toggle(tester, <String>['French']);
      expect(changes, <List<String>>[
        <String>['en', 'fr'],
      ]);
      parentKey.currentState!.emit(<String>['en']);
      await tester.pumpAndSettle();
      expect(fieldKey.currentState!.value, <String>['en', 'fr']);
      expect(_shows(tester, 'English, French'), isTrue);
    });

    testWidgets('reset returns to the current value', (tester) async {
      final parentKey = GlobalKey<_ParentState<List<String>?>>();
      final fieldKey = GlobalKey<FormFieldState<List<String>>>();
      await _pump(
        tester,
        _Parent<List<String>?>(
          key: parentKey,
          initial: const <String>['en'],
          builder: (value) => SDGAMultiselectDropdownFormField<String>(
            key: fieldKey,
            value: value,
            items: _languages,
          ),
        ),
      );
      parentKey.currentState!.emit(<String>['ar']);
      await tester.pumpAndSettle();
      await toggle(tester, <String>['French']);
      expect(fieldKey.currentState!.value, <String>['ar', 'fr']);
      fieldKey.currentState!.reset();
      await tester.pumpAndSettle();
      expect(fieldKey.currentState!.value, <String>['ar']);
      expect(_shows(tester, 'Arabic'), isTrue);
    });

    testWidgets('validation sees the new value', (tester) async {
      final parentKey = GlobalKey<_ParentState<List<String>?>>();
      final formKey = GlobalKey<FormState>();
      await _pump(
        tester,
        Form(
          key: formKey,
          child: _Parent<List<String>?>(
            key: parentKey,
            initial: null,
            builder: (value) => SDGAMultiselectDropdownFormField<String>(
              value: value,
              items: _languages,
              validator: (value) =>
                  value == null || value.isEmpty ? 'Required' : null,
            ),
          ),
        ),
      );
      expect(formKey.currentState!.validate(), isFalse);
      parentKey.currentState!.emit(<String>['ar']);
      await tester.pumpAndSettle();
      expect(formKey.currentState!.validate(), isTrue);
    });

    test('asserts when both value and initialValue are given', () {
      expect(
        () => SDGAMultiselectDropdownFormField<String>(
          value: const <String>['ar'],
          initialValue: const <String>['en'],
          items: _languages,
        ),
        throwsAssertionError,
      );
    });
  });
}
