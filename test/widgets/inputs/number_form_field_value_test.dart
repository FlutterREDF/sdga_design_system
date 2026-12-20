import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../../helpers/helpers.dart';

final Finder _field = find.byType(EditableText);
final Finder _plus = find.byIcon(SDGAIconsStroke.plusSign);

String _text(WidgetTester tester) =>
    tester.widget<EditableText>(_field).controller.text;

/// Holds the "parent" state, like a cubit would, and rebuilds the field.
class _Parent extends StatefulWidget {
  const _Parent({super.key, required this.initial, required this.builder});

  final num? initial;
  final Widget Function(num? value) builder;

  @override
  State<_Parent> createState() => _ParentState();
}

class _ParentState extends State<_Parent> {
  late num? value = widget.initial;

  void emit(num? next) => setState(() => value = next);

  @override
  Widget build(BuildContext context) => widget.builder(value);
}

Future<void> _pump(WidgetTester tester, Widget child) => pumpSDGA(
  tester,
  SingleChildScrollView(padding: const EdgeInsets.all(16), child: child),
);

void main() {
  group('SDGANumberFormField value', () {
    testWidgets('follows the parent, without calling onChanged', (
      tester,
    ) async {
      final parentKey = GlobalKey<_ParentState>();
      final fieldKey = GlobalKey<FormFieldState<num>>();
      final changes = <num?>[];
      await _pump(
        tester,
        _Parent(
          key: parentKey,
          initial: 2,
          builder: (value) => SDGANumberFormField(
            key: fieldKey,
            value: value,
            onChanged: changes.add,
          ),
        ),
      );
      expect(fieldKey.currentState!.value, 2);
      expect(_text(tester), '2');

      parentKey.currentState!.emit(7);
      await tester.pump();
      expect(fieldKey.currentState!.value, 7);
      expect(_text(tester), '7');

      parentKey.currentState!.emit(null);
      await tester.pump();
      expect(fieldKey.currentState!.value, isNull);
      expect(_text(tester), '');
      expect(changes, isEmpty);
    });

    testWidgets('keeps what the user typed until the value changes', (
      tester,
    ) async {
      final parentKey = GlobalKey<_ParentState>();
      final fieldKey = GlobalKey<FormFieldState<num>>();
      final changes = <num?>[];
      await _pump(
        tester,
        _Parent(
          key: parentKey,
          initial: 2,
          builder: (value) => SDGANumberFormField(
            key: fieldKey,
            value: value,
            onChanged: changes.add,
          ),
        ),
      );
      await tester.tap(_plus);
      await tester.pump();
      expect(changes, [3]);
      expect(fieldKey.currentState!.value, 3);

      // A rebuild with the same value keeps the user's number.
      parentKey.currentState!.emit(2);
      await tester.pump();
      expect(_text(tester), '3');

      await tester.enterText(_field, '5');
      await tester.pump();
      parentKey.currentState!.emit(4);
      await tester.pump();
      expect(fieldKey.currentState!.value, 4);
      expect(_text(tester), '4');
      expect(changes, [3, 5]);
    });

    testWidgets('replaces text that is not a number yet', (tester) async {
      final parentKey = GlobalKey<_ParentState>();
      final fieldKey = GlobalKey<FormFieldState<num>>();
      await _pump(
        tester,
        _Parent(
          key: parentKey,
          initial: 1,
          builder: (value) => SDGANumberFormField(key: fieldKey, value: value),
        ),
      );
      await tester.enterText(_field, '-');
      await tester.pump();
      expect(fieldKey.currentState!.value, isNull);

      parentKey.currentState!.emit(7);
      await tester.pump();
      expect(_text(tester), '7');
      expect(fieldKey.currentState!.value, 7);
    });

    testWidgets('a parent passing back onChanged leaves the typing alone', (
      tester,
    ) async {
      final parentKey = GlobalKey<_ParentState>();
      final fieldKey = GlobalKey<FormFieldState<num>>();
      await _pump(
        tester,
        _Parent(
          key: parentKey,
          initial: null,
          builder: (value) => SDGANumberFormField(
            key: fieldKey,
            value: value,
            decimalPlaces: 2,
            onChanged: parentKey.currentState!.emit,
          ),
        ),
      );
      for (final text in ['1', '12', '12.', '12.5']) {
        await tester.enterText(_field, text);
        await tester.pump();
        expect(_text(tester), text);
      }
      expect(fieldKey.currentState!.value, 12.5);

      await tester.enterText(_field, '-');
      await tester.pump();
      expect(_text(tester), '-');
    });

    testWidgets('a parent passing back onChanged keeps a held step going', (
      tester,
    ) async {
      final parentKey = GlobalKey<_ParentState>();
      await _pump(
        tester,
        _Parent(
          key: parentKey,
          initial: 0,
          builder: (value) => SDGANumberFormField(
            value: value,
            onChanged: parentKey.currentState!.emit,
          ),
        ),
      );
      final gesture = await tester.startGesture(tester.getCenter(_plus));
      await tester.pump(const Duration(seconds: 3));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(num.parse(_text(tester)), greaterThan(3));
      expect(parentKey.currentState!.value, num.parse(_text(tester)));
    });

    testWidgets('rounds the value to decimalPlaces, without clamping', (
      tester,
    ) async {
      final parentKey = GlobalKey<_ParentState>();
      final fieldKey = GlobalKey<FormFieldState<num>>();
      await _pump(
        tester,
        _Parent(
          key: parentKey,
          initial: 1.26,
          builder: (value) => SDGANumberFormField(
            key: fieldKey,
            value: value,
            decimalPlaces: 1,
            max: 5,
          ),
        ),
      );
      expect(fieldKey.currentState!.value, 1.3);
      expect(_text(tester), '1.3');

      parentKey.currentState!.emit(8.04);
      await tester.pump();
      expect(fieldKey.currentState!.value, 8.0);
      expect(_text(tester), '8.0');
    });

    testWidgets('reset returns to the current value', (tester) async {
      final parentKey = GlobalKey<_ParentState>();
      final fieldKey = GlobalKey<FormFieldState<num>>();
      await _pump(
        tester,
        _Parent(
          key: parentKey,
          initial: 2,
          builder: (value) => SDGANumberFormField(key: fieldKey, value: value),
        ),
      );
      parentKey.currentState!.emit(6);
      await tester.pump();
      await tester.enterText(_field, '9');
      await tester.pump();
      expect(fieldKey.currentState!.value, 9);

      fieldKey.currentState!.reset();
      await tester.pump();
      expect(fieldKey.currentState!.value, 6);
      expect(_text(tester), '6');
    });

    testWidgets('a parent change does not autovalidate on interaction', (
      tester,
    ) async {
      final parentKey = GlobalKey<_ParentState>();
      await _pump(
        tester,
        _Parent(
          key: parentKey,
          initial: 2,
          builder: (value) => SDGANumberFormField(
            value: value,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (value) => value == null ? 'Required' : null,
          ),
        ),
      );
      parentKey.currentState!.emit(null);
      await tester.pump();
      expect(find.text('Required'), findsNothing);
    });

    test('asserts when both value and initialValue are given', () {
      expect(
        () => SDGANumberFormField(value: 1, initialValue: 2),
        throwsAssertionError,
      );
    });
  });
}
