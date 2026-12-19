import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

const String _error = 'Please answer the question';

const List<SDGARadioGroupOption<String>> _yesNo =
    <SDGARadioGroupOption<String>>[
      SDGARadioGroupOption<String>(value: 'yes', labelText: 'Yes'),
      SDGARadioGroupOption<String>(value: 'no', labelText: 'No'),
    ];

const List<SDGACheckboxGroupOption<String>> _services =
    <SDGACheckboxGroupOption<String>>[
      SDGACheckboxGroupOption<String>(value: 'water', labelText: 'Water'),
      SDGACheckboxGroupOption<String>(value: 'power', labelText: 'Electricity'),
      SDGACheckboxGroupOption<String>(value: 'gas', labelText: 'Gas'),
    ];

/// The gap between two horizontal options, from one layout's edge to the
/// next one's: 16, which shows 24 between a label and the next control once
/// the 4px focus-border padding of both options is added.
const double _gap = SDGANumbers.spacingXL;

/// From the end of one option's label to the start of the next option's
/// label: padding (4) + gap + padding (4) + control + 8.
double _labelToLabel(double controlWidth) =>
    4 + _gap + 4 + controlWidth + SDGANumbers.spacingMD;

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

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  TextDirection textDirection = TextDirection.ltr,
  double width = 800,
  double textScale = 1,
}) => pumpSDGA(
  tester,
  Align(alignment: AlignmentDirectional.topStart, child: child),
  textDirection: textDirection,
  surfaceSize: Size(width, 800),
  mediaQuery: textScale == 1
      ? null
      : (data) => data.copyWith(textScaler: TextScaler.linear(textScale)),
);

Rect _rect(WidgetTester tester, Finder finder) => tester.getRect(finder);

Rect _text(WidgetTester tester, String text) => _rect(tester, find.text(text));

bool _radioShows(WidgetTester tester, String? value) =>
    tester
        .widget<RadioGroup<String>>(find.byType(RadioGroup<String>))
        .groupValue ==
    value;

bool? _checkboxShows(WidgetTester tester, [int index = 0]) =>
    tester.widget<SDGACheckbox>(find.byType(SDGACheckbox).at(index)).value;

/// Checks the side-by-side layout of [labels]: one line, in order from the
/// start edge, [_gap] apart.
void _expectOneLine(
  WidgetTester tester,
  List<String> labels,
  TextDirection textDirection, {
  double controlWidth = 32,
}) {
  final bool rtl = textDirection == TextDirection.rtl;
  for (int i = 1; i < labels.length; i++) {
    final Rect previous = _text(tester, labels[i - 1]);
    final Rect next = _text(tester, labels[i]);
    expect(next.center.dy, moreOrLessEquals(previous.center.dy));
    final double distance = rtl
        ? previous.left - next.right
        : next.left - previous.right;
    expect(distance, moreOrLessEquals(_labelToLabel(controlWidth)));
  }
}

void main() {
  group('horizontal direction', () {
    for (final TextDirection textDirection in TextDirection.values) {
      final bool rtl = textDirection == TextDirection.rtl;

      testWidgets(
        'radios side by side from the start edge (${textDirection.name})',
        (tester) async {
          await _pump(
            tester,
            SDGARadioGroupFormField<String>.options(
              labelText: 'Is the applicant the owner?',
              direction: Axis.horizontal,
              options: _yesNo,
            ),
            textDirection: textDirection,
          );
          _expectOneLine(tester, <String>['Yes', 'No'], textDirection);
          // The first option starts at the field's start edge: the 4px focus
          // padding, the 32px radio and 8px.
          final Rect yes = _text(tester, 'Yes');
          expect(
            rtl ? 800 - yes.right : yes.left,
            moreOrLessEquals(4 + 32 + SDGANumbers.spacingMD),
          );
          // Each option is as wide as its label, not the whole line.
          final Rect firstOption = _rect(
            tester,
            find.byType(SDGAToggleableLayout).first,
          );
          expect(firstOption.width, lessThan(200));
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets(
        'the error lines up with the first label (${textDirection.name})',
        (tester) async {
          final fieldKey = GlobalKey<FormFieldState<String>>();
          await _pump(
            tester,
            SDGARadioGroupFormField<String>.options(
              key: fieldKey,
              labelText: 'Is the applicant the owner?',
              direction: Axis.horizontal,
              options: _yesNo,
              validator: (value) => value == null ? _error : null,
            ),
            textDirection: textDirection,
          );
          fieldKey.currentState!.validate();
          await tester.pump();
          final Rect error = _text(tester, _error);
          final Rect yes = _text(tester, 'Yes');
          if (rtl) {
            expect(error.right, moreOrLessEquals(yes.right));
          } else {
            expect(error.left, moreOrLessEquals(yes.left));
          }
          expect(error.top, greaterThan(yes.bottom));
        },
      );

      testWidgets(
        'checkboxes side by side, error lined up (${textDirection.name})',
        (tester) async {
          final fieldKey = GlobalKey<FormFieldState<Set<String>>>();
          await _pump(
            tester,
            SDGACheckboxGroupFormField<String>(
              key: fieldKey,
              labelText: 'Services',
              direction: Axis.horizontal,
              options: _services,
              validator: (value) =>
                  value == null || value.isEmpty ? _error : null,
            ),
            textDirection: textDirection,
          );
          _expectOneLine(
            tester,
            <String>['Water', 'Electricity', 'Gas'],
            textDirection,
            controlWidth: SDGACheckBoxSize.medium.size,
          );
          fieldKey.currentState!.validate();
          await tester.pump();
          final Rect error = _text(tester, _error);
          final Rect water = _text(tester, 'Water');
          if (rtl) {
            expect(error.right, moreOrLessEquals(water.right));
          } else {
            expect(error.left, moreOrLessEquals(water.left));
          }

          // Tapping still toggles each option.
          await tester.tap(find.text('Electricity'));
          await tester.pump();
          expect(fieldKey.currentState!.value, <String>{'power'});
        },
      );
    }

    testWidgets('wraps onto more lines at a narrow width', (tester) async {
      await _pump(
        tester,
        SDGACheckboxGroupFormField<String>(
          labelText: 'Services',
          direction: Axis.horizontal,
          options: _services,
        ),
        width: 200,
      );
      final Rect water = _text(tester, 'Water');
      final Rect power = _text(tester, 'Electricity');
      final Rect gas = _text(tester, 'Gas');
      // Water and Electricity don't fit side by side in 200px.
      expect(power.top, greaterThan(water.bottom));
      // Each line starts at the start edge.
      expect(power.left, moreOrLessEquals(water.left));
      // 8 between lines, as between stacked options: 4px padding + 4px.
      final Rect waterOption = _rect(
        tester,
        find.byType(SDGAToggleableLayout).at(0),
      );
      final Rect powerOption = _rect(
        tester,
        find.byType(SDGAToggleableLayout).at(1),
      );
      expect(powerOption.top - waterOption.bottom, moreOrLessEquals(0));
      expect(gas.top, greaterThanOrEqualTo(power.top));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a long label wraps inside its option', (tester) async {
      await _pump(
        tester,
        SDGARadioGroupFormField<String>.options(
          labelText: 'Question',
          direction: Axis.horizontal,
          options: const <SDGARadioGroupOption<String>>[
            SDGARadioGroupOption<String>(
              value: 'long',
              labelText: 'A very long answer that cannot fit on one line of the screen',
            ),
            SDGARadioGroupOption<String>(value: 'no', labelText: 'No'),
          ],
        ),
        width: 240,
      );
      expect(tester.takeException(), isNull);
      final Rect option = _rect(
        tester,
        find.byType(SDGAToggleableLayout).first,
      );
      expect(option.width, lessThanOrEqualTo(240));
      expect(_text(tester, 'No').top, greaterThan(option.top));
    });

    testWidgets('2x text scale wraps without overflow, error lined up', (
      tester,
    ) async {
      final fieldKey = GlobalKey<FormFieldState<String>>();
      await _pump(
        tester,
        SDGARadioGroupFormField<String>.options(
          key: fieldKey,
          labelText: 'Delivery',
          direction: Axis.horizontal,
          options: const <SDGARadioGroupOption<String>>[
            SDGARadioGroupOption<String>(value: 'home', labelText: 'Home'),
            SDGARadioGroupOption<String>(value: 'pickup', labelText: 'Pickup'),
            SDGARadioGroupOption<String>(value: 'mail', labelText: 'Mail'),
          ],
          validator: (value) => value == null ? _error : null,
        ),
        width: 320,
        textScale: 2,
      );
      fieldKey.currentState!.validate();
      await tester.pump();
      expect(tester.takeException(), isNull);
      final Rect home = _text(tester, 'Home');
      final Rect mail = _text(tester, 'Mail');
      expect(mail.top, greaterThan(home.bottom));
      expect(_text(tester, _error).left, moreOrLessEquals(home.left));
    });

    testWidgets('Tab follows the order of the options in RTL', (tester) async {
      await _pump(
        tester,
        SDGACheckboxGroupFormField<String>(
          labelText: 'Services',
          direction: Axis.horizontal,
          options: _services,
        ),
        textDirection: TextDirection.rtl,
      );
      final focused = <String>[];
      for (int i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final BuildContext? context =
            FocusManager.instance.primaryFocus?.context;
        final Element checkbox = find
            .byType(SDGACheckbox)
            .evaluate()
            .firstWhere((element) {
              bool contains = false;
              context?.visitAncestorElements((ancestor) {
                if (ancestor == element) contains = true;
                return !contains;
              });
              return contains;
            });
        final String label = find
            .descendant(
              of: find.byWidget(checkbox.widget),
              matching: find.byType(Text),
            )
            .evaluate()
            .map((e) => (e.widget as Text).data)
            .firstWhere((data) => data != null && data.isNotEmpty)!;
        focused.add(label);
      }
      expect(focused, <String>['Water', 'Electricity', 'Gas']);
    });

    testWidgets('vertical stays the default', (tester) async {
      await _pump(
        tester,
        SDGARadioGroupFormField<String>.options(
          labelText: 'Question',
          options: _yesNo,
        ),
      );
      expect(_text(tester, 'No').top, greaterThan(_text(tester, 'Yes').bottom));
      expect(find.byType(Wrap), findsNothing);
    });
  });

  group('SDGARadioGroupFormField value', () {
    for (final bool useOptions in <bool>[true, false]) {
      final String constructor = useOptions ? '.options' : 'child';

      Widget field(
        String? value, {
        Key? key,
        ValueChanged<String?>? onChanged,
        FormFieldValidator<String>? validator,
      }) => useOptions
          ? SDGARadioGroupFormField<String>.options(
              key: key,
              value: value,
              onChanged: onChanged,
              validator: validator,
              options: _yesNo,
            )
          : SDGARadioGroupFormField<String>(
              key: key,
              value: value,
              onChanged: onChanged,
              validator: validator,
              child: const Column(
                children: <Widget>[
                  SDGARadio<String>.layout(value: 'yes', labelText: 'Yes'),
                  SDGARadio<String>.layout(value: 'no', labelText: 'No'),
                ],
              ),
            );

      testWidgets('follows the parent without onChanged ($constructor)', (
        tester,
      ) async {
        final parentKey = GlobalKey<_ParentState<String?>>();
        final fieldKey = GlobalKey<FormFieldState<String>>();
        final changes = <String?>[];
        await _pump(
          tester,
          _Parent<String?>(
            key: parentKey,
            initial: 'yes',
            builder: (value) =>
                field(value, key: fieldKey, onChanged: changes.add),
          ),
        );
        expect(fieldKey.currentState!.value, 'yes');
        expect(_radioShows(tester, 'yes'), isTrue);

        parentKey.currentState!.emit('no');
        await tester.pump();
        expect(fieldKey.currentState!.value, 'no');
        expect(_radioShows(tester, 'no'), isTrue);

        // Cleared by a toggle elsewhere.
        parentKey.currentState!.emit(null);
        await tester.pump();
        expect(fieldKey.currentState!.value, isNull);
        expect(_radioShows(tester, null), isTrue);

        expect(changes, isEmpty);
        expect(fieldKey.currentState!.hasInteractedByUser, isFalse);
      });

      testWidgets(
        'a user selection calls onChanged and is kept ($constructor)',
        (tester) async {
          final parentKey = GlobalKey<_ParentState<String?>>();
          final fieldKey = GlobalKey<FormFieldState<String>>();
          final changes = <String?>[];
          await _pump(
            tester,
            _Parent<String?>(
              key: parentKey,
              initial: 'yes',
              builder: (value) =>
                  field(value, key: fieldKey, onChanged: changes.add),
            ),
          );
          await tester.tap(find.text('No'));
          await tester.pump();
          expect(changes, <String?>['no']);
          expect(fieldKey.currentState!.value, 'no');

          // A rebuild with the same value keeps the selection.
          parentKey.currentState!.emit('yes');
          await tester.pump();
          expect(fieldKey.currentState!.value, 'no');
          expect(_radioShows(tester, 'no'), isTrue);
        },
      );

      testWidgets('reset returns to the current value ($constructor)', (
        tester,
      ) async {
        final parentKey = GlobalKey<_ParentState<String?>>();
        final fieldKey = GlobalKey<FormFieldState<String>>();
        await _pump(
          tester,
          _Parent<String?>(
            key: parentKey,
            initial: null,
            builder: (value) => field(value, key: fieldKey),
          ),
        );
        parentKey.currentState!.emit('yes');
        await tester.pump();
        await tester.tap(find.text('No'));
        await tester.pump();
        fieldKey.currentState!.reset();
        await tester.pump();
        expect(fieldKey.currentState!.value, 'yes');
        expect(_radioShows(tester, 'yes'), isTrue);

        parentKey.currentState!.emit(null);
        await tester.pump();
        await tester.tap(find.text('No'));
        await tester.pump();
        fieldKey.currentState!.reset();
        await tester.pump();
        expect(fieldKey.currentState!.value, isNull);
      });
    }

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
            builder: (value) => SDGARadioGroupFormField<String>.options(
              value: value,
              options: _yesNo,
              validator: (value) => value == null ? _error : null,
            ),
          ),
        ),
      );
      expect(formKey.currentState!.validate(), isFalse);
      parentKey.currentState!.emit('yes');
      await tester.pump();
      expect(formKey.currentState!.validate(), isTrue);
    });

    test('asserts when both value and initialValue are given', () {
      expect(
        () => SDGARadioGroupFormField<String>.options(
          value: 'yes',
          initialValue: 'no',
          options: _yesNo,
        ),
        throwsAssertionError,
      );
      expect(
        () => SDGARadioGroupFormField<String>(
          value: 'yes',
          initialValue: 'no',
          child: const SizedBox(),
        ),
        throwsAssertionError,
      );
    });
  });

  group('SDGACheckboxFormField value', () {
    Widget field(
      bool? value, {
      Key? key,
      bool tristate = false,
      ValueChanged<bool?>? onChanged,
    }) => SDGACheckboxFormField(
      key: key,
      value: value,
      tristate: tristate,
      onChanged: onChanged,
      labelText: 'I confirm the amount',
    );

    testWidgets('follows the parent without onChanged', (tester) async {
      final parentKey = GlobalKey<_ParentState<bool?>>();
      final fieldKey = GlobalKey<FormFieldState<bool>>();
      final changes = <bool?>[];
      await _pump(
        tester,
        _Parent<bool?>(
          key: parentKey,
          initial: true,
          builder: (value) =>
              field(value, key: fieldKey, onChanged: changes.add),
        ),
      );
      expect(fieldKey.currentState!.value, isTrue);
      expect(_checkboxShows(tester), isTrue);

      // Unchecked again when another field changes.
      parentKey.currentState!.emit(false);
      await tester.pump();
      expect(fieldKey.currentState!.value, isFalse);
      expect(_checkboxShows(tester), isFalse);

      parentKey.currentState!.emit(true);
      await tester.pump();
      expect(_checkboxShows(tester), isTrue);

      // Null unchecks a two-state checkbox.
      parentKey.currentState!.emit(null);
      await tester.pump();
      expect(fieldKey.currentState!.value, isFalse);
      expect(_checkboxShows(tester), isFalse);

      expect(changes, isEmpty);
      expect(fieldKey.currentState!.hasInteractedByUser, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a user check calls onChanged and is kept', (tester) async {
      final parentKey = GlobalKey<_ParentState<bool?>>();
      final fieldKey = GlobalKey<FormFieldState<bool>>();
      final changes = <bool?>[];
      await _pump(
        tester,
        _Parent<bool?>(
          key: parentKey,
          initial: false,
          builder: (value) =>
              field(value, key: fieldKey, onChanged: changes.add),
        ),
      );
      await tester.tap(find.text('I confirm the amount'));
      await tester.pump();
      expect(changes, <bool?>[true]);
      expect(fieldKey.currentState!.value, isTrue);

      parentKey.currentState!.emit(false);
      await tester.pump();
      expect(fieldKey.currentState!.value, isTrue);
      expect(_checkboxShows(tester), isTrue);
    });

    testWidgets('reset returns to the current value', (tester) async {
      final parentKey = GlobalKey<_ParentState<bool?>>();
      final fieldKey = GlobalKey<FormFieldState<bool>>();
      await _pump(
        tester,
        _Parent<bool?>(
          key: parentKey,
          initial: null,
          builder: (value) => field(value, key: fieldKey),
        ),
      );
      expect(fieldKey.currentState!.value, isFalse);
      parentKey.currentState!.emit(true);
      await tester.pump();
      await tester.tap(find.text('I confirm the amount'));
      await tester.pump();
      expect(fieldKey.currentState!.value, isFalse);
      fieldKey.currentState!.reset();
      await tester.pump();
      expect(fieldKey.currentState!.value, isTrue);
      expect(_checkboxShows(tester), isTrue);
    });

    testWidgets('null makes a tristate checkbox indeterminate, reset too', (
      tester,
    ) async {
      final parentKey = GlobalKey<_ParentState<bool?>>();
      final fieldKey = GlobalKey<FormFieldState<bool>>();
      await _pump(
        tester,
        _Parent<bool?>(
          key: parentKey,
          initial: true,
          builder: (value) => field(value, key: fieldKey, tristate: true),
        ),
      );
      parentKey.currentState!.emit(null);
      await tester.pump();
      expect(fieldKey.currentState!.value, isNull);
      expect(_checkboxShows(tester), isNull);
      fieldKey.currentState!.didChange(true);
      fieldKey.currentState!.reset();
      await tester.pump();
      expect(fieldKey.currentState!.value, isNull);
    });

    test('asserts when both value and initialValue are given', () {
      expect(
        () => SDGACheckboxFormField(
          value: true,
          initialValue: true,
          labelText: 'Agree',
        ),
        throwsAssertionError,
      );
    });
  });

  group('SDGACheckboxGroupFormField value', () {
    Widget field(
      Set<String>? value, {
      Key? key,
      ValueChanged<Set<String>>? onChanged,
    }) => SDGACheckboxGroupFormField<String>(
      key: key,
      value: value,
      onChanged: onChanged,
      options: _services,
    );

    testWidgets('follows the parent without onChanged', (tester) async {
      final parentKey = GlobalKey<_ParentState<Set<String>?>>();
      final fieldKey = GlobalKey<FormFieldState<Set<String>>>();
      final changes = <Set<String>>[];
      await _pump(
        tester,
        _Parent<Set<String>?>(
          key: parentKey,
          initial: <String>{'water'},
          builder: (value) =>
              field(value, key: fieldKey, onChanged: changes.add),
        ),
      );
      expect(fieldKey.currentState!.value, <String>{'water'});
      expect(_checkboxShows(tester, 0), isTrue);

      parentKey.currentState!.emit(<String>{'power', 'gas'});
      await tester.pump();
      expect(fieldKey.currentState!.value, <String>{'power', 'gas'});
      expect(_checkboxShows(tester, 0), isFalse);
      expect(_checkboxShows(tester, 1), isTrue);
      expect(_checkboxShows(tester, 2), isTrue);

      parentKey.currentState!.emit(<String>{});
      await tester.pump();
      expect(fieldKey.currentState!.value, isEmpty);

      parentKey.currentState!.emit(<String>{'gas'});
      await tester.pump();
      parentKey.currentState!.emit(null);
      await tester.pump();
      expect(fieldKey.currentState!.value, isEmpty);
      expect(_checkboxShows(tester, 2), isFalse);

      expect(changes, isEmpty);
      expect(fieldKey.currentState!.hasInteractedByUser, isFalse);
      expect(
        () => fieldKey.currentState!.value!.add('x'),
        throwsUnsupportedError,
      );
    });

    testWidgets('an equal set is not a change', (tester) async {
      final parentKey = GlobalKey<_ParentState<Set<String>?>>();
      final fieldKey = GlobalKey<FormFieldState<Set<String>>>();
      await _pump(
        tester,
        _Parent<Set<String>?>(
          key: parentKey,
          initial: <String>{'water'},
          builder: (value) => field(value, key: fieldKey),
        ),
      );
      await tester.tap(find.text('Gas'));
      await tester.pump();
      expect(fieldKey.currentState!.value, <String>{'water', 'gas'});

      // A new set with the same elements keeps the user's choice.
      parentKey.currentState!.emit(<String>{'water'});
      await tester.pump();
      expect(fieldKey.currentState!.value, <String>{'water', 'gas'});
    });

    testWidgets('a user check calls onChanged; reset returns to value', (
      tester,
    ) async {
      final parentKey = GlobalKey<_ParentState<Set<String>?>>();
      final fieldKey = GlobalKey<FormFieldState<Set<String>>>();
      final changes = <Set<String>>[];
      await _pump(
        tester,
        _Parent<Set<String>?>(
          key: parentKey,
          initial: null,
          builder: (value) =>
              field(value, key: fieldKey, onChanged: changes.add),
        ),
      );
      parentKey.currentState!.emit(<String>{'power'});
      await tester.pump();
      await tester.tap(find.text('Water'));
      await tester.pump();
      expect(changes, <Set<String>>[
        <String>{'water', 'power'},
      ]);
      fieldKey.currentState!.reset();
      await tester.pump();
      expect(fieldKey.currentState!.value, <String>{'power'});
      expect(_checkboxShows(tester, 0), isFalse);
    });

    test('asserts when both value and initialValue are given', () {
      expect(
        () => SDGACheckboxGroupFormField<String>(
          value: <String>{'water'},
          initialValue: <String>{'gas'},
          options: _services,
        ),
        throwsAssertionError,
      );
    });
  });

  testWidgets('a checkbox group follows a set changed in place', (
    tester,
  ) async {
    final fieldKey = GlobalKey<FormFieldState<Set<String>>>();
    final selected = <String>{'water'};
    Widget build() => SDGACheckboxGroupFormField<String>(
      key: fieldKey,
      value: selected,
      options: _services,
    );
    await pumpSDGA(tester, build());
    expect(fieldKey.currentState!.value, {'water'});
    selected.add('gas');
    await pumpSDGA(tester, build());
    expect(fieldKey.currentState!.value, {'water', 'gas'});
  });

  testWidgets('a tristate checkbox can start indeterminate and follow value', (
    tester,
  ) async {
    final fieldKey = GlobalKey<FormFieldState<bool>>();
    Widget build(bool? value) => SDGACheckboxFormField(
      key: fieldKey,
      tristate: true,
      initialValue: null,
      value: value,
      labelText: 'Agree',
    );
    await pumpSDGA(tester, build(null));
    expect(fieldKey.currentState!.value, isNull);
    await pumpSDGA(tester, build(true));
    expect(fieldKey.currentState!.value, isTrue);
    await pumpSDGA(tester, build(null));
    expect(fieldKey.currentState!.value, isNull);
  });
}
