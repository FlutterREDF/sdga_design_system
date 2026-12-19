import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

/// A text range section that stores its values, like an app would.
class _Range extends StatefulWidget {
  const _Range({this.start = '', this.inputFormatters});

  final String start;
  final List<TextInputFormatter>? inputFormatters;

  @override
  State<_Range> createState() => _RangeState();
}

class _RangeState extends State<_Range> {
  late String start = widget.start;
  String end = '';
  final List<String> reported = [];

  void clear() => setState(() {
    start = '';
    end = '';
  });

  @override
  Widget build(BuildContext context) => SDGAFilterSection.textRange(
    title: 'Price',
    start: start,
    end: end,
    startLabel: 'Min',
    endLabel: 'Max',
    groupThousands: true,
    inputFormatters: widget.inputFormatters,
    onStartChanged: (v) => setState(() {
      reported.add(v);
      start = v;
    }),
    onEndChanged: (v) => setState(() => end = v),
  );
}

Finder get _min => find
    .descendant(
      of: find.ancestor(
        of: find.text('Min'),
        matching: find.byType(SDGATextField),
      ),
      matching: find.byType(EditableText),
    )
    .first;

TextEditingValue _value(WidgetTester tester) =>
    tester.widget<EditableText>(_min).controller.value;

_RangeState _state(WidgetTester tester) =>
    tester.state<_RangeState>(find.byType(_Range));

Future<void> _pump(WidgetTester tester, _Range range) =>
    pumpSDGA(tester, SingleChildScrollView(child: range));

/// Sends [value] as the platform's new editing value of the focused field.
Future<void> _edit(WidgetTester tester, TextEditingValue value) async {
  tester.testTextInput.updateEditingValue(value);
  await tester.pump();
}

void main() {
  group('SDGAFilterSection.textRange groupThousands', () {
    testWidgets('shows the start value grouped', (tester) async {
      await _pump(tester, const _Range(start: '1500000.25'));
      expect(_value(tester).text, '1,500,000.25');
    });

    testWidgets('groups while typing and reports the plain number', (
      tester,
    ) async {
      await _pump(tester, const _Range());
      await tester.enterText(_min, '1234567');
      await tester.pump();
      expect(_value(tester).text, '1,234,567');
      expect(_state(tester).reported.last, '1234567');
      expect(num.tryParse(_state(tester).start), 1234567);
    });

    testWidgets('Arabic digits become grouped Western digits', (tester) async {
      await _pump(tester, const _Range());
      await tester.enterText(_min, '١٥٠٠٠٫٥');
      await tester.pump();
      expect(_value(tester).text, '15,000.5');
      expect(_state(tester).start, '15000.5');
    });

    testWidgets('keeps the cursor beside the digit it was next to', (
      tester,
    ) async {
      await _pump(tester, const _Range());
      await tester.enterText(_min, '1234');
      await tester.pump();
      expect(_value(tester).text, '1,234');
      // Type 5 after "1,2".
      await _edit(
        tester,
        const TextEditingValue(
          text: '1,2534',
          selection: TextSelection.collapsed(offset: 4),
        ),
      );
      expect(_value(tester).text, '12,534');
      expect(
        _value(tester).selection,
        const TextSelection.collapsed(offset: 4),
      );
      // Type 9 at the start.
      await _edit(
        tester,
        const TextEditingValue(
          text: '912,534',
          selection: TextSelection.collapsed(offset: 1),
        ),
      );
      expect(_value(tester).text, '912,534');
      expect(
        _value(tester).selection,
        const TextSelection.collapsed(offset: 1),
      );
      // The parent's rebuild with the same value keeps the cursor.
      expect(_state(tester).start, '912534');
    });

    testWidgets('backspace on a separator deletes the digit before it', (
      tester,
    ) async {
      await _pump(tester, const _Range());
      await tester.enterText(_min, '1234');
      await tester.pump();
      await _edit(
        tester,
        const TextEditingValue(
          text: '1,234',
          selection: TextSelection.collapsed(offset: 2),
        ),
      );
      // Backspace after the comma.
      await _edit(
        tester,
        const TextEditingValue(
          text: '1234',
          selection: TextSelection.collapsed(offset: 1),
        ),
      );
      expect(_value(tester).text, '234');
      expect(
        _value(tester).selection,
        const TextSelection.collapsed(offset: 0),
      );
      expect(_state(tester).start, '234');
    });

    testWidgets('delete before a separator deletes the digit after it', (
      tester,
    ) async {
      await _pump(tester, const _Range());
      await tester.enterText(_min, '1234');
      await tester.pump();
      await _edit(
        tester,
        const TextEditingValue(
          text: '1,234',
          selection: TextSelection.collapsed(offset: 1),
        ),
      );
      await _edit(
        tester,
        const TextEditingValue(
          text: '1234',
          selection: TextSelection.collapsed(offset: 1),
        ),
      );
      expect(_value(tester).text, '134');
      expect(
        _value(tester).selection,
        const TextSelection.collapsed(offset: 1),
      );
    });

    testWidgets('a typed comma is dropped', (tester) async {
      await _pump(tester, const _Range());
      await tester.enterText(_min, '12,5');
      await tester.pump();
      expect(_value(tester).text, '125');
      expect(_state(tester).start, '125');
    });

    testWidgets("the app's formatters see the number without separators", (
      tester,
    ) async {
      await _pump(
        tester,
        _Range(
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
        ),
      );
      await tester.enterText(_min, '12345678');
      await tester.pump();
      expect(_value(tester).text, '123,456');
      expect(_state(tester).start, '123456');
    });

    testWidgets('follows the parent: a new value and Clear', (tester) async {
      await _pump(tester, const _Range());
      await tester.enterText(_min, '5000');
      await tester.pump();
      _state(tester).clear();
      await tester.pump();
      expect(_value(tester).text, isEmpty);
    });

    testWidgets('screen readers read the grouped number', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, const _Range(start: '2500000'));
      expect(tester.getSemantics(_min).getSemanticsData().value, '2,500,000');
      handle.dispose();
    });

    testWidgets('off by default: years stay as typed', (tester) async {
      await pumpSDGA(
        tester,
        SingleChildScrollView(
          child: SDGAFilterSection.textRange(
            title: 'Year',
            start: '2020',
            end: '',
            startLabel: 'Min',
            onStartChanged: (_) {},
            onEndChanged: (_) {},
          ),
        ),
      );
      expect(_value(tester).text, '2020');
    });
  });
}
