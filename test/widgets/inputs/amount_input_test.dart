import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

final Finder _field = find.byType(EditableText).first;
final Finder _sign = find.text(SDGARiyal.symbol, findRichText: true);

TextEditingValue _value(WidgetTester tester) =>
    tester.widget<EditableText>(_field).controller.value;

// Sends [text] with the caret at [caret] (the end by default) as if typed.
Future<void> _edit(WidgetTester tester, String text, [int? caret]) async {
  tester.testTextInput.updateEditingValue(
    TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: caret ?? text.length),
    ),
  );
  await tester.pump();
}

class _AmountHost extends StatefulWidget {
  const _AmountHost({this.initial, this.onChanged, this.decimalPlaces = 2});

  final num? initial;
  final ValueChanged<num?>? onChanged;
  final int decimalPlaces;

  @override
  State<_AmountHost> createState() => _AmountHostState();
}

class _AmountHostState extends State<_AmountHost> {
  late num? _value = widget.initial;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SDGANumberInput.amount(
        value: _value,
        decimalPlaces: widget.decimalPlaces,
        onChanged: (num? value) {
          setState(() => _value = value);
          widget.onChanged?.call(value);
        },
      ),
      // Something else to move the focus to.
      const SDGATextField(key: ValueKey('other')),
    ],
  );
}

void main() {
  group('SDGARiyalAffix', () {
    for (final TextDirection direction in TextDirection.values) {
      for (final bool asPrefix in [true, false]) {
        testWidgets('is on the left as a ${asPrefix ? 'prefix' : 'suffix'} '
            '(${direction.name})', (tester) async {
          await pumpSDGA(
            tester,
            SDGATextField(
              decoration: SDGAInputDecoration(
                prefix: asPrefix ? const SDGARiyalAffix() : null,
                suffix: asPrefix ? null : const SDGARiyalAffix(),
              ),
            ),
            textDirection: direction,
          );
          final Rect field = tester.getRect(find.byType(SDGATextField));
          expect(tester.getCenter(_sign).dx, lessThan(field.center.dx));
        });
      }
    }

    testWidgets('keeps its side when the other one is taken', (tester) async {
      await pumpSDGA(
        tester,
        const SDGATextField(
          decoration: SDGAInputDecoration(
            prefix: SDGARiyalAffix(),
            suffixText: 'SAR',
          ),
        ),
        textDirection: TextDirection.rtl,
      );
      final Rect field = tester.getRect(find.byType(SDGATextField));
      // The prefix side of an RTL field is the right.
      expect(tester.getCenter(_sign).dx, greaterThan(field.center.dx));
    });

    for (final String lang in ['en', 'ar']) {
      testWidgets('is read as Saudi riyal ($lang)', (tester) async {
        final SemanticsHandle handle = tester.ensureSemantics();
        await pumpSDGA(
          tester,
          const SDGATextField(
            decoration: SDGAInputDecoration(prefix: SDGARiyalAffix()),
          ),
          locale: Locale(lang),
        );
        expect(
          find.bySemanticsLabel(
            RegExp(lang == 'en' ? 'Saudi riyal' : 'ريال سعودي'),
          ),
          findsWidgets,
        );
        expect(find.bySemanticsLabel(RegExp(SDGARiyal.symbol)), findsNothing);
        handle.dispose();
      });
    }

    testWidgets('semanticsLabel replaces the label', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        const SDGATextField(
          decoration: SDGAInputDecoration(
            prefix: SDGARiyalAffix(semanticsLabel: 'SAR'),
          ),
        ),
      );
      expect(find.bySemanticsLabel(RegExp('SAR')), findsWidgets);
      handle.dispose();
    });
  });

  group('SDGANumberInput.amount', () {
    for (final TextDirection direction in TextDirection.values) {
      testWidgets('shows the sign on the left (${direction.name})', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          const _AmountHost(initial: 1500),
          textDirection: direction,
        );
        final Rect field = tester.getRect(find.byType(SDGANumberInput));
        expect(tester.getCenter(_sign).dx, lessThan(field.center.dx));
        expect(_value(tester).text, '1,500.00');
        // No step buttons.
        expect(find.byType(SDGAAction), findsNothing);
      });
    }

    testWidgets('groups thousands as the user types', (tester) async {
      final List<num?> values = [];
      await pumpSDGA(tester, _AmountHost(onChanged: values.add));
      await tester.tap(_field);
      await tester.pump();
      for (final (String typed, String shown) in [
        ('1', '1'),
        ('12', '12'),
        ('123', '123'),
        ('1234', '1,234'),
        ('1,2345', '12,345'),
        ('12,3456', '123,456'),
        ('123,4567', '1,234,567'),
        ('1,234,567.', '1,234,567.'),
        ('1,234,567.5', '1,234,567.5'),
      ]) {
        await _edit(tester, typed);
        expect(_value(tester).text, shown, reason: typed);
        expect(_value(tester).selection.baseOffset, shown.length);
      }
      expect(values.last, 1234567.5);
      expect(values, everyElement(isNot(isA<String>())));
    });

    testWidgets('keeps the caret after the same digit', (tester) async {
      await pumpSDGA(
        tester,
        const _AmountHost(initial: 1234, decimalPlaces: 0),
      );
      await tester.tap(_field);
      await tester.pump();
      expect(_value(tester).text, '1,234');
      // Typing 9 after the 1: the caret stays after the 9.
      await _edit(tester, '19,234', 2);
      expect(_value(tester).text, '19,234');
      expect(_value(tester).selection.baseOffset, 2);
      // Typing 6 after the 9, then another: a new group, and the caret
      // still follows the typed digit.
      await _edit(tester, '196,234', 3);
      expect(_value(tester).text, '196,234');
      await _edit(tester, '1966,234', 4);
      expect(_value(tester).text, '1,966,234');
      expect(_value(tester).selection.baseOffset, 5);
    });

    testWidgets('backspace over a comma deletes the digit before it', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        const _AmountHost(initial: 1234, decimalPlaces: 0),
      );
      await tester.tap(_field);
      await tester.pump();
      // Caret after the comma of "1,234".
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: '1,234',
          selection: TextSelection.collapsed(offset: 2),
        ),
      );
      await tester.pump();
      await _edit(tester, '1234', 1);
      expect(_value(tester).text, '234');
      expect(_value(tester).selection.baseOffset, 0);
    });

    testWidgets('accepts Eastern digits and the Arabic separators', (
      tester,
    ) async {
      final List<num?> values = [];
      await pumpSDGA(tester, _AmountHost(onChanged: values.add));
      await tester.tap(_field);
      await tester.pump();
      await _edit(tester, '١٢٣٤٥٫٥');
      expect(_value(tester).text, '12,345.5');
      expect(values.last, 12345.5);
      await _edit(tester, '');
      await _edit(tester, '١٬٢٣٤');
      expect(_value(tester).text, '1,234');
      expect(values.last, 1234);
    });

    testWidgets('a typed comma is the decimal point, a pasted group is not', (
      tester,
    ) async {
      await pumpSDGA(tester, const _AmountHost());
      await tester.tap(_field);
      await tester.pump();
      await _edit(tester, '1,234');
      // Pasted at once: grouped.
      expect(_value(tester).text, '1,234');
      await _edit(tester, '1,234,');
      expect(_value(tester).text, '1,234.');
    });

    testWidgets('rejects a minus sign by default', (tester) async {
      await pumpSDGA(tester, const _AmountHost());
      await tester.tap(_field);
      await tester.pump();
      await _edit(tester, '-5');
      expect(_value(tester).text, '');
    });

    testWidgets('shows two decimals once the field loses focus', (
      tester,
    ) async {
      final List<num?> values = [];
      await pumpSDGA(tester, _AmountHost(onChanged: values.add));
      await tester.tap(_field);
      await tester.pump();
      await _edit(tester, '2500.5');
      expect(_value(tester).text, '2,500.5');
      await tester.tap(find.byKey(const ValueKey('other')));
      await tester.pump();
      expect(_value(tester).text, '2,500.50');
      expect(values.last, 2500.5);
    });

    testWidgets('groupDigits works on a plain number input', (tester) async {
      num? value;
      await pumpSDGA(
        tester,
        SDGANumberInput(
          value: 1234567,
          groupDigits: true,
          onChanged: (num? v) => value = v,
        ),
      );
      expect(_value(tester).text, '1,234,567');
      await tester.tap(_field);
      await tester.pump();
      await _edit(tester, '1,234,5678');
      expect(_value(tester).text, '12,345,678');
      expect(value, 12345678);
    });
  });

  group('SDGANumberFormField.amount', () {
    testWidgets('validates and saves the number', (tester) async {
      final GlobalKey<FormState> form = GlobalKey<FormState>();
      num? saved;
      await pumpSDGA(
        tester,
        Form(
          key: form,
          child: SDGANumberFormField.amount(
            decoration: const SDGAInputDecoration(labelText: 'Amount'),
            validator: (num? v) => v == null ? 'Enter the amount' : null,
            onSaved: (num? v) => saved = v,
          ),
        ),
        textDirection: TextDirection.rtl,
      );
      expect(form.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Enter the amount'), findsOneWidget);
      await tester.tap(_field);
      await tester.pump();
      await _edit(tester, '75000');
      expect(_value(tester).text, '75,000');
      expect(form.currentState!.validate(), isTrue);
      form.currentState!.save();
      expect(saved, 75000);
      final Rect field = tester.getRect(find.byType(SDGANumberInput));
      expect(tester.getCenter(_sign).dx, lessThan(field.center.dx));
    });

    testWidgets('asserts when the decoration has a prefix', (tester) async {
      expect(
        () => SDGANumberFormField.amount(
          decoration: const SDGAInputDecoration(prefixText: 'x'),
        ),
        throwsAssertionError,
      );
    });
  });
}
