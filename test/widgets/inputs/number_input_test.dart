import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../../helpers/helpers.dart';

final Finder _field = find.byType(EditableText);
final Finder _plus = find.byIcon(SDGAIconsStroke.plusSign);
final Finder _minus = find.byIcon(SDGAIconsStroke.minusSign);

String _text(WidgetTester tester) =>
    tester.widget<EditableText>(_field).controller.text;

// The box that paints a step button's fill.
Color? _buttonFill(WidgetTester tester, Finder icon) {
  final Finder boxes = find.ancestor(
    of: icon,
    matching: find.byType(DecoratedBox),
  );
  for (final Element element in boxes.evaluate()) {
    final Decoration decoration = (element.widget as DecoratedBox).decoration;
    if (decoration is BoxDecoration && decoration.color != null) {
      return decoration.color;
    }
  }
  return null;
}

Color? _iconColor(WidgetTester tester, Finder icon) => tester
    .widget<RichText>(
      find.descendant(of: icon, matching: find.byType(RichText)),
    )
    .text
    .style
    ?.color;

// A number input whose value lives in the test, like a real parent's.
class _Host extends StatefulWidget {
  const _Host({
    super.key,
    this.initial,
    this.min,
    this.max,
    this.step = 1,
    this.decimalPlaces = 0,
    this.clampOnBlur = true,
    this.enabled,
    this.readOnly = false,
    this.decoration = const SDGAInputDecoration(),
    this.onChanged,
    this.onSubmitted,
  });

  final num? initial;
  final num? min;
  final num? max;
  final num step;
  final int decimalPlaces;
  final bool clampOnBlur;
  final bool? enabled;
  final bool readOnly;
  final SDGAInputDecoration decoration;
  final ValueChanged<num?>? onChanged;
  final ValueChanged<num?>? onSubmitted;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late num? value = widget.initial;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 240,
        child: SDGANumberInput(
          value: value,
          min: widget.min,
          max: widget.max,
          step: widget.step,
          decimalPlaces: widget.decimalPlaces,
          clampOnBlur: widget.clampOnBlur,
          enabled: widget.enabled,
          readOnly: widget.readOnly,
          decoration: widget.decoration,
          onSubmitted: widget.onSubmitted,
          onChanged: (v) {
            setState(() => value = v);
            widget.onChanged?.call(v);
          },
        ),
      ),
    );
  }
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection? textDirection,
}) => pumpSDGA(
  tester,
  child,
  brightness: brightness,
  textDirection: textDirection,
);

void main() {
  group('layout', () {
    testWidgets('+ is the prefix and - the suffix in LTR', (tester) async {
      await _pump(tester, const _Host(initial: 5));
      final Rect field = tester.getRect(find.byType(SDGANumberInput));
      expect(tester.getCenter(_plus).dx, lessThan(field.center.dx));
      expect(tester.getCenter(_minus).dx, greaterThan(field.center.dx));
      expect(_text(tester), '5');
    });

    testWidgets('the buttons mirror in RTL', (tester) async {
      await _pump(
        tester,
        const _Host(initial: 5),
        textDirection: TextDirection.rtl,
      );
      final Rect field = tester.getRect(find.byType(SDGANumberInput));
      expect(tester.getCenter(_plus).dx, greaterThan(field.center.dx));
      expect(tester.getCenter(_minus).dx, lessThan(field.center.dx));
    });

    testWidgets('the field is 40px high with 56x40 buttons and 24px icons', (
      tester,
    ) async {
      await _pump(tester, const _Host(initial: 5));
      expect(tester.getSize(find.byType(SDGANumberInput)).height, 40);
      final Finder plusButton = find
          .ancestor(of: _plus, matching: find.byType(SDGAAction))
          .first;
      expect(tester.getSize(plusButton), const Size(56, 40));
      expect(tester.getSize(_plus), const Size.square(24));
    });

    testWidgets('showButtons: false hides the buttons', (tester) async {
      await _pump(tester, const SDGANumberInput(value: 1, showButtons: false));
      expect(_plus, findsNothing);
      expect(_minus, findsNothing);
    });

    testWidgets('does not overflow at 2x text scale', (tester) async {
      await pumpSDGA(
        tester,
        const _Host(
          initial: 12345,
          decoration: SDGAInputDecoration(
            labelText: 'Label',
            helperText: 'Help text',
          ),
        ),
        mediaQuery: (data) =>
            data.copyWith(textScaler: const TextScaler.linear(2)),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('works under IntrinsicHeight and SliverFillRemaining', (
      tester,
    ) async {
      await _pump(
        tester,
        CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    SDGANumberInput(
                      value: 3,
                      decoration: const SDGAInputDecoration(labelText: 'Qty'),
                      onChanged: (_) {},
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
      expect(tester.takeException(), isNull);
      expect(_plus, findsOneWidget);
    });
  });

  group('buttons', () {
    testWidgets('step the value and report ints', (tester) async {
      final values = <num?>[];
      await _pump(tester, _Host(initial: 5, onChanged: values.add));
      await tester.tap(_plus);
      await tester.pump();
      expect(_text(tester), '6');
      await tester.tap(_minus);
      await tester.tap(_minus);
      await tester.pump();
      expect(_text(tester), '4');
      expect(values, [6, 5, 4]);
      expect(values.every((v) => v is int), isTrue);
    });

    testWidgets('use step and round decimals', (tester) async {
      final values = <num?>[];
      await _pump(
        tester,
        _Host(initial: 0.1, step: 0.2, decimalPlaces: 2, onChanged: values.add),
      );
      expect(_text(tester), '0.10');
      await tester.tap(_plus);
      await tester.pump();
      // 0.1 + 0.2 is 0.30000000000000004 in floating point.
      expect(values.single, 0.3);
      expect(_text(tester), '0.30');
    });

    testWidgets('start from 0 clamped to the bounds when empty', (
      tester,
    ) async {
      final values = <num?>[];
      await _pump(tester, _Host(min: 10, max: 20, onChanged: values.add));
      expect(_text(tester), '');
      await tester.tap(_plus);
      await tester.pump();
      expect(values, [10]);
    });

    testWidgets('disable at the bounds', (tester) async {
      final handle = tester.ensureSemantics();
      final values = <num?>[];
      await _pump(
        tester,
        _Host(initial: 9, min: 8, max: 10, onChanged: values.add),
      );
      await tester.tap(_plus);
      await tester.pump();
      expect(_text(tester), '10');
      expect(
        tester.getSemantics(find.bySemanticsLabel('Increase')),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
      await tester.tap(_plus);
      await tester.pump();
      expect(values, [10]);

      await tester.tap(_minus);
      await tester.tap(_minus);
      await tester.tap(_minus);
      await tester.pump();
      expect(values, [10, 9, 8]);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Decrease')),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
      // Let the color animation finish.
      await tester.pumpAndSettle();
      final colors = colorsOf(tester);
      expect(_buttonFill(tester, _minus), colors.globals.backgroundDisabled);
      expect(_iconColor(tester, _minus), colors.globals.iconDefaultDisabled);
      expect(
        _buttonFill(tester, _plus),
        colors.buttons.backgroundNeutralDefault,
      );
      expect(_iconColor(tester, _plus), colors.icons.defaultColor);
      handle.dispose();
    });

    testWidgets('a held button repeats until the bound', (tester) async {
      final values = <num?>[];
      await _pump(tester, _Host(initial: 0, max: 5, onChanged: values.add));
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(_plus),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      expect(values, [1]);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(values, [1, 2, 3]);
      await tester.pump(const Duration(seconds: 1));
      expect(values, [1, 2, 3, 4, 5]);
      await gesture.up();
      await tester.pump();
      // Releasing does not add a step of its own.
      expect(values, [1, 2, 3, 4, 5]);
      // And the long press did not select the field's text.
      expect(
        tester.widget<EditableText>(_field).controller.selection.isCollapsed ||
            !tester.widget<EditableText>(_field).controller.selection.isValid,
        isTrue,
      );
    });

    testWidgets('releasing a held button stops the repeat', (tester) async {
      final values = <num?>[];
      await _pump(tester, _Host(initial: 0, onChanged: values.add));
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(_minus),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.up();
      await tester.pump(const Duration(seconds: 1));
      expect(values, [-1, -2]);
    });

    testWidgets('tapping a button does not focus the field', (tester) async {
      await _pump(tester, const _Host(initial: 1));
      await tester.tap(_plus);
      await tester.pump();
      expect(tester.widget<EditableText>(_field).focusNode.hasFocus, isFalse);
    });

    testWidgets('are not in the focus order', (tester) async {
      await _pump(
        tester,
        Column(
          children: [
            const _Host(initial: 1),
            TextButton(onPressed: () {}, child: const Text('After')),
          ],
        ),
      );
      final FocusNode fieldFocus = tester
          .widget<EditableText>(_field)
          .focusNode;
      fieldFocus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(fieldFocus.hasFocus, isFalse);
      expect(
        Focus.of(tester.element(find.text('After'))).hasPrimaryFocus,
        isTrue,
      );
    });

    testWidgets('use the subtle style with filledLighter', (tester) async {
      await _pump(
        tester,
        const _Host(
          initial: 1,
          decoration: SDGAInputDecoration(
            style: SDGAInputDecorationStyle.filledLighter,
          ),
        ),
      );
      expect(_buttonFill(tester, _plus), isNull);
    });

    for (final brightness in Brightness.values) {
      testWidgets('use the scheme colors in ${brightness.name} mode', (
        tester,
      ) async {
        await _pump(tester, const _Host(initial: 1), brightness: brightness);
        final colors = colorsOf(tester);
        expect(
          _buttonFill(tester, _plus),
          colors.buttons.backgroundNeutralDefault,
        );
        expect(_iconColor(tester, _plus), colors.icons.defaultColor);
      });
    }
  });

  group('typing', () {
    Future<void> enter(WidgetTester tester, String text) async {
      await tester.enterText(_field, text);
      await tester.pump();
    }

    testWidgets('reports typed values, even out of bounds', (tester) async {
      final values = <num?>[];
      await _pump(tester, _Host(min: 0, max: 10, onChanged: values.add));
      await enter(tester, '7');
      await enter(tester, '75');
      await enter(tester, '');
      expect(values, [7, 75, null]);
    });

    testWidgets('rejects letters and extra separators', (tester) async {
      await _pump(tester, const _Host(initial: 12));
      await enter(tester, '12a');
      expect(_text(tester), '12');
      await enter(tester, '1.5');
      expect(_text(tester), '12');
    });

    testWidgets('limits decimals to decimalPlaces', (tester) async {
      await _pump(tester, const _Host(decimalPlaces: 2));
      await enter(tester, '1.25');
      expect(_text(tester), '1.25');
      await enter(tester, '1.257');
      expect(_text(tester), '1.25');
    });

    testWidgets('only accepts a minus sign when min is negative', (
      tester,
    ) async {
      await _pump(tester, const _Host(min: 0));
      await enter(tester, '-3');
      expect(_text(tester), '');
      await _pump(tester, const _Host(min: -10, key: ValueKey('neg')));
      await enter(tester, '-3');
      expect(_text(tester), '-3');
    });

    testWidgets('allows a minus sign without a min', (tester) async {
      final values = <num?>[];
      await _pump(tester, _Host(onChanged: values.add));
      await enter(tester, '-');
      await enter(tester, '-4');
      expect(values, [-4]);
    });

    testWidgets('accepts Eastern Arabic and Persian digits', (tester) async {
      final values = <num?>[];
      await _pump(tester, _Host(onChanged: values.add));
      await enter(tester, '١٢');
      expect(_text(tester), '12');
      await enter(tester, '۳۴');
      expect(_text(tester), '34');
      expect(values, [12, 34]);
    });

    testWidgets('reads , and ٫ as the decimal separator', (tester) async {
      final values = <num?>[];
      await _pump(tester, _Host(decimalPlaces: 1, onChanged: values.add));
      await enter(tester, '٢٫٥');
      expect(_text(tester), '2.5');
      await enter(tester, '3,5');
      expect(_text(tester), '3.5');
      expect(values, [2.5, 3.5]);
    });

    testWidgets('drops thousands separators from a pasted number', (
      tester,
    ) async {
      final values = <num?>[];
      await _pump(tester, _Host(decimalPlaces: 3, onChanged: values.add));
      await enter(tester, '1,234');
      expect(_text(tester), '1234');
      await enter(tester, '١٬٠٠٠');
      expect(_text(tester), '1000');
      await enter(tester, '1,234.5');
      expect(_text(tester), '1234.5');
      expect(values, [1234, 1000, 1234.5]);
    });

    testWidgets('a single typed , is still the decimal separator', (
      tester,
    ) async {
      await _pump(tester, const _Host(decimalPlaces: 3));
      await enter(tester, '1234');
      // Typing a comma after the 1.
      await enter(tester, '1,234');
      expect(_text(tester), '1.234');
    });

    testWidgets('clamps and formats on blur', (tester) async {
      final values = <num?>[];
      await _pump(
        tester,
        Column(
          children: [
            _Host(min: 0, max: 10, decimalPlaces: 1, onChanged: values.add),
            TextButton(onPressed: () {}, child: const Text('Other')),
          ],
        ),
      );
      await enter(tester, '25');
      expect(_text(tester), '25');
      tester.widget<EditableText>(_field).focusNode.unfocus();
      await tester.pump();
      expect(_text(tester), '10.0');
      expect(values, [25.0, 10.0]);
    });

    testWidgets('clamps on submit and reports the clamped value', (
      tester,
    ) async {
      final submitted = <num?>[];
      await _pump(tester, _Host(min: 5, max: 10, onSubmitted: submitted.add));
      await enter(tester, '2');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(_text(tester), '5');
      expect(submitted, [5]);
    });

    testWidgets('clears a lone minus sign on blur', (tester) async {
      await _pump(tester, const _Host(initial: 3));
      await enter(tester, '-');
      tester.widget<EditableText>(_field).focusNode.unfocus();
      await tester.pump();
      expect(_text(tester), '');
    });

    testWidgets('formats -0.00 as 0.00 on blur', (tester) async {
      await _pump(tester, const _Host(initial: 3, decimalPlaces: 2));
      await enter(tester, '-0.00');
      tester.widget<EditableText>(_field).focusNode.unfocus();
      await tester.pump();
      expect(_text(tester), '0.00');
    });

    testWidgets('clampOnBlur: false keeps a typed value out of range', (
      tester,
    ) async {
      final values = <num?>[];
      final submitted = <num?>[];
      await _pump(
        tester,
        _Host(
          max: 1500,
          decimalPlaces: 2,
          clampOnBlur: false,
          onChanged: values.add,
          onSubmitted: submitted.add,
        ),
      );
      await enter(tester, '2000.5');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(_text(tester), '2000.50');
      expect(submitted, [2000.5]);
      expect(values.last, 2000.5);
    });

    testWidgets('uses a numeric keyboard', (tester) async {
      await _pump(tester, const _Host(min: -1, decimalPlaces: 2));
      expect(
        tester.widget<EditableText>(_field).keyboardType,
        const TextInputType.numberWithOptions(signed: true, decimal: true),
      );
      await _pump(tester, const _Host(min: 0, key: ValueKey('int')));
      expect(
        tester.widget<EditableText>(_field).keyboardType,
        const TextInputType.numberWithOptions(),
      );
    });

    testWidgets('the buttons step from the typed text', (tester) async {
      final values = <num?>[];
      await _pump(tester, _Host(initial: 1, max: 10, onChanged: values.add));
      await enter(tester, '7');
      await tester.tap(_plus);
      await tester.pump();
      expect(values, [7, 8]);
      await enter(tester, '50');
      // Above the max, + is disabled and - steps back into the bounds.
      await tester.tap(_plus);
      await tester.tap(_minus);
      await tester.pump();
      expect(values, [7, 8, 50, 10]);
    });
  });

  group('direction', () {
    testWidgets('the number is laid out left to right in RTL', (tester) async {
      await _pump(
        tester,
        const _Host(initial: -5),
        textDirection: TextDirection.rtl,
      );
      final EditableText editable = tester.widget<EditableText>(_field);
      expect(editable.textDirection, TextDirection.ltr);
      expect(_text(tester), '-5');
      // The default start alignment still puts the number on the right.
      expect(editable.textAlign, TextAlign.right);
      // The buttons keep the ambient direction: + on the right.
      expect(
        tester.getCenter(_plus).dx,
        greaterThan(tester.getCenter(_minus).dx),
      );
    });

    testWidgets('start and end map to left and right in LTR', (tester) async {
      await _pump(
        tester,
        const SDGANumberInput(value: 1, textAlign: TextAlign.end),
      );
      final EditableText editable = tester.widget<EditableText>(_field);
      expect(editable.textDirection, TextDirection.ltr);
      expect(editable.textAlign, TextAlign.right);
    });
  });

  group('decimalPlaces and step', () {
    test('decimalPlaces must be 0 to 20', () {
      expect(() => SDGANumberInput(decimalPlaces: 21), throwsAssertionError);
      expect(() => SDGANumberInput(decimalPlaces: -1), throwsAssertionError);
      expect(SDGANumberInput(decimalPlaces: 20).decimalPlaces, 20);
    });

    testWidgets('a step finer than decimalPlaces is caught', (tester) async {
      await _pump(
        tester,
        const _Host(initial: 0.1, decimalPlaces: 1, step: 0.05),
      );
      expect(tester.takeException(), isAssertionError);
    });

    testWidgets('a step that is a multiple of 10^-decimalPlaces works', (
      tester,
    ) async {
      final values = <num?>[];
      await _pump(
        tester,
        _Host(initial: 0.3, decimalPlaces: 2, step: 0.1, onChanged: values.add),
      );
      expect(tester.takeException(), isNull);
      await tester.tap(_minus);
      await tester.tap(_minus);
      await tester.tap(_minus);
      await tester.pump();
      expect(values, [0.2, 0.1, 0.0]);
    });
  });

  group('decimalPlaces changes', () {
    testWidgets('reformat the value straight away', (tester) async {
      final values = <num?>[];
      await _pump(tester, _Host(initial: 1, onChanged: values.add));
      expect(_text(tester), '1');
      await _pump(
        tester,
        _Host(initial: 1, decimalPlaces: 2, onChanged: values.add),
      );
      expect(_text(tester), '1.00');
      await tester.pump();
      // 1 and 1.00 are the same number: nothing to report.
      expect(values, isEmpty);
    });

    testWidgets('report a value that fewer places round', (tester) async {
      final values = <num?>[];
      await _pump(
        tester,
        _Host(initial: 1.25, decimalPlaces: 2, onChanged: values.add),
      );
      await _pump(
        tester,
        _Host(initial: 1.25, decimalPlaces: 1, onChanged: values.add),
      );
      expect(_text(tester), '1.3');
      await tester.pump();
      expect(values, [1.3]);
      expect(tester.takeException(), isNull);
    });
  });

  group('keyboard', () {
    testWidgets('arrow up and down step the value', (tester) async {
      final values = <num?>[];
      await _pump(tester, _Host(initial: 5, max: 6, onChanged: values.add));
      tester.widget<EditableText>(_field).focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(values, [6]);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(values, [6, 5]);
      expect(_text(tester), '5');
    });
  });

  group('value', () {
    testWidgets('a new value from the parent replaces the text', (
      tester,
    ) async {
      Widget build(num? value) => SDGANumberInput(value: value);
      await _pump(tester, build(1));
      await _pump(tester, build(42));
      expect(_text(tester), '42');
      await _pump(tester, build(null));
      expect(_text(tester), '');
    });

    testWidgets('works without a parent storing the value', (tester) async {
      await _pump(tester, const SDGANumberInput(value: 1));
      await tester.tap(_plus);
      await tester.pump();
      expect(_text(tester), '2');
    });
  });

  group('states', () {
    testWidgets('disabled disables the field and both buttons', (tester) async {
      final values = <num?>[];
      await _pump(
        tester,
        _Host(initial: 1, enabled: false, onChanged: values.add),
      );
      await tester.tap(_plus, warnIfMissed: false);
      await tester.pump();
      expect(values, isEmpty);
      final colors = colorsOf(tester);
      expect(_buttonFill(tester, _plus), colors.globals.backgroundDisabled);
      expect(_iconColor(tester, _minus), colors.globals.iconDefaultDisabled);
    });

    testWidgets('read-only keeps the look but ignores the buttons and keys', (
      tester,
    ) async {
      final values = <num?>[];
      await _pump(
        tester,
        _Host(initial: 1, readOnly: true, onChanged: values.add),
      );
      await tester.tap(_plus);
      tester.widget<EditableText>(_field).focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(values, isEmpty);
      final colors = colorsOf(tester);
      expect(
        _buttonFill(tester, _plus),
        colors.buttons.backgroundNeutralDefault,
      );
      expect(_iconColor(tester, _plus), colors.icons.defaultColor);
    });

    testWidgets('read-only never reports a change on blur', (tester) async {
      final values = <num?>[];
      await _pump(
        tester,
        _Host(initial: 15, max: 10, readOnly: true, onChanged: values.add),
      );
      final FocusNode focusNode = tester.widget<EditableText>(_field).focusNode;
      focusNode.requestFocus();
      await tester.pump();
      focusNode.unfocus();
      await tester.pump();
      expect(values, isEmpty);
      expect(_text(tester), '15');
    });

    testWidgets('shows the error text', (tester) async {
      await _pump(
        tester,
        const _Host(
          initial: 1,
          decoration: SDGAInputDecoration(errorText: 'Too many'),
        ),
      );
      expect(find.text('Too many'), findsOneWidget);
    });
  });

  group('semantics', () {
    testWidgets('labels the buttons and exposes the value', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const _Host(
          initial: 7,
          decoration: SDGAInputDecoration(labelText: 'Guests'),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Increase')),
        isSemantics(
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      expect(find.bySemanticsLabel('Decrease'), findsOneWidget);
      expect(
        allSemanticsNodes(tester).where(
          (node) => node.flagsCollection.isTextField && node.value == '7',
        ),
        isNotEmpty,
      );
      handle.dispose();
    });

    testWidgets('the field node can be increased and decreased', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final values = <num?>[];
      await _pump(tester, _Host(initial: 7, max: 8, onChanged: values.add));
      final SemanticsNode node = allSemanticsNodes(tester)
          .firstWhere((node) => node.flagsCollection.isTextField);
      final data = node.getSemanticsData();
      expect(data.increasedValue, '8');
      expect(data.decreasedValue, '6');
      tester.binding.pipelineOwner.semanticsOwner!.performAction(
        node.id,
        SemanticsAction.increase,
      );
      await tester.pump();
      expect(values, [8]);
      // At the max, increase is no longer offered.
      final SemanticsNode after = allSemanticsNodes(tester)
          .firstWhere((node) => node.flagsCollection.isTextField);
      expect(
        after.getSemanticsData().hasAction(SemanticsAction.increase),
        isFalse,
      );
      expect(
        after.getSemanticsData().hasAction(SemanticsAction.decrease),
        isTrue,
      );
      handle.dispose();
    });

    testWidgets('a semantics tap steps the value', (tester) async {
      final handle = tester.ensureSemantics();
      final values = <num?>[];
      await _pump(tester, _Host(initial: 7, onChanged: values.add));
      tester.semantics.tap(find.semantics.byLabel('Increase'));
      await tester.pump();
      expect(values, [8]);
      handle.dispose();
    });

    testWidgets('uses Arabic labels in an Arabic app', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const _Host(initial: 7),
        textDirection: TextDirection.rtl,
      );
      expect(find.bySemanticsLabel('زيادة'), findsOneWidget);
      expect(find.bySemanticsLabel('إنقاص'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('custom labels win', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const SDGANumberInput(
          value: 1,
          increaseButtonLabel: 'More',
          decreaseButtonLabel: 'Less',
        ),
      );
      expect(find.bySemanticsLabel('More'), findsOneWidget);
      expect(find.bySemanticsLabel('Less'), findsOneWidget);
      handle.dispose();
    });
  });

  group('SDGANumberFormField', () {
    testWidgets('validates, saves and resets', (tester) async {
      final formKey = GlobalKey<FormState>();
      num? saved;
      await _pump(
        tester,
        Form(
          key: formKey,
          child: SDGANumberFormField(
            initialValue: 2,
            max: 5,
            decoration: const SDGAInputDecoration(labelText: 'Guests'),
            validator: (value) =>
                value != null && value > 5 ? 'At most 5' : null,
            onSaved: (value) => saved = value,
          ),
        ),
      );
      expect(_text(tester), '2');
      await tester.tap(_plus);
      await tester.pump();
      expect(formKey.currentState!.validate(), isTrue);
      formKey.currentState!.save();
      expect(saved, 3);

      await tester.enterText(_field, '9');
      await tester.pump();
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('At most 5'), findsOneWidget);

      formKey.currentState!.reset();
      await tester.pump();
      expect(_text(tester), '2');
      expect(find.text('At most 5'), findsNothing);
    });

    testWidgets('clamps on blur and updates its value', (tester) async {
      final fieldKey = GlobalKey<FormFieldState<num>>();
      await _pump(tester, SDGANumberFormField(key: fieldKey, min: 1, max: 5));
      await tester.enterText(_field, '9');
      await tester.pump();
      expect(fieldKey.currentState!.value, 9);
      tester.widget<EditableText>(_field).focusNode.unfocus();
      await tester.pump();
      expect(fieldKey.currentState!.value, 5);
      expect(_text(tester), '5');
    });

    testWidgets('its value is the rounded initial value', (tester) async {
      final fieldKey = GlobalKey<FormFieldState<num>>();
      final formKey = GlobalKey<FormState>();
      num? saved;
      await _pump(
        tester,
        Form(
          key: formKey,
          child: SDGANumberFormField(
            key: fieldKey,
            initialValue: 2.6,
            onSaved: (value) => saved = value,
          ),
        ),
      );
      expect(_text(tester), '3');
      expect(fieldKey.currentState!.value, 3);
      formKey.currentState!.save();
      expect(saved, 3);

      await tester.enterText(_field, '7');
      await tester.pump();
      formKey.currentState!.reset();
      await tester.pump();
      expect(fieldKey.currentState!.value, 3);
      expect(_text(tester), '3');
    });

    testWidgets('reset clears text that is not a number yet', (tester) async {
      final fieldKey = GlobalKey<FormFieldState<num>>();
      await _pump(tester, SDGANumberFormField(key: fieldKey, decimalPlaces: 1));
      for (final String text in ['-', '.']) {
        await tester.enterText(_field, text);
        await tester.pump();
        expect(_text(tester), text);
        expect(fieldKey.currentState!.value, isNull);
        fieldKey.currentState!.reset();
        await tester.pump();
        expect(_text(tester), '', reason: text);
      }
    });

    testWidgets('autovalidates on user interaction', (tester) async {
      await _pump(
        tester,
        SDGANumberFormField(
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: (value) => value == null ? 'Required' : null,
        ),
      );
      await tester.enterText(_field, '1');
      await tester.pump();
      await tester.enterText(_field, '');
      await tester.pump();
      expect(find.text('Required'), findsOneWidget);
    });
  });
}
