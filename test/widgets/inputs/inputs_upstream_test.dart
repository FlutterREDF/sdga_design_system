// Behaviour ported from upstream Flutter fixes (text inputs and dropdown
// rows).
import 'dart:ui' show Tristate;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

Widget _field(Widget child) =>
    Center(child: SizedBox(width: 300, child: child));

void main() {
  testWidgets('long press gives a single haptic on Android (72edaa3)', (
    tester,
  ) async {
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (c) async {
        if (c.method == 'HapticFeedback.vibrate') calls.add('${c.arguments}');
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final ctrl = TextEditingController(text: 'hello world');
    addTearDown(ctrl.dispose);
    await pumpSDGA(tester, _field(SDGATextField(controller: ctrl)));
    await tester.longPress(find.byType(EditableText));
    await tester.pumpAndSettle();
    expect(calls.length, 1, reason: '$calls');
  });

  testWidgets('error text is a live region when announce is unsupported', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    await pumpSDGA(
      tester,
      _field(
        const SDGATextField(decoration: SDGAInputDecoration(errorText: 'Bad')),
      ),
      mediaQuery: (m) => m.copyWith(supportsAnnounce: false),
    );
    expect(
      tester.getSemantics(find.text('Bad')).flagsCollection.isLiveRegion,
      isTrue,
    );
    h.dispose();
  });

  testWidgets('suffix icon is a sibling semantics node (cb44b5a)', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    await pumpSDGA(
      tester,
      _field(
        const SDGATextField(
          decoration: SDGAInputDecoration(
            labelText: 'Name',
            suffixIcon: Icon(Icons.clear, semanticLabel: 'ClearIcon'),
          ),
        ),
      ),
    );
    final field = tester.getSemantics(find.byType(EditableText));
    final icon = tester.getSemantics(find.byType(Icon));
    expect(identical(field, icon), isFalse);
    expect(field.label, isNot(contains('ClearIcon')));
    h.dispose();
  });

  testWidgets(
    'Form.reset with a controller restores the initial text (0ab063e)',
    (tester) async {
      final ctrl = TextEditingController(text: 'init');
      addTearDown(ctrl.dispose);
      final key = GlobalKey<FormState>();
      final rebuild = ValueNotifier(0);
      await pumpSDGA(
        tester,
        _field(
          Form(
            key: key,
            child: ValueListenableBuilder<int>(
              valueListenable: rebuild,
              builder: (_, _, _) => SDGATextFormField(controller: ctrl),
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(EditableText), 'changed');
      rebuild.value++;
      await tester.pump();
      key.currentState!.reset();
      await tester.pump();
      expect(ctrl.text, 'init');
    },
  );

  testWidgets('opening the dropdown affix does not scroll the page', (
    tester,
  ) async {
    final sc = ScrollController();
    addTearDown(sc.dispose);
    await pumpSDGA(
      tester,
      ListView(
        controller: sc,
        children: [
          const SizedBox(height: 520),
          SizedBox(
            width: 300,
            child: SDGATextField(
              decoration: SDGAInputDecoration(
                prefix: SDGAInputDropdownAffix<int>(
                  hint: 'x',
                  selectedItem: 29,
                  items: [
                    for (int i = 0; i < 30; i++)
                      SDGADropdownItem<int>(value: i, label: 'Item $i'),
                  ],
                  onSelected: (_) {},
                ),
              ),
            ),
          ),
          const SizedBox(height: 2000),
        ],
      ),
    );
    await tester.tap(find.text('Item 29'));
    await tester.pumpAndSettle();
    expect(find.text('Item 0'), findsOneWidget);
    expect(sc.offset, 0.0);
  });

  testWidgets('dropdown scroll-to-highlight does not scroll the outer list', (
    tester,
  ) async {
    final outer = ScrollController();
    addTearDown(outer.dispose);
    await pumpSDGA(
      tester,
      ListView(
        controller: outer,
        children: [
          SizedBox(
            height: 300,
            child: ListView(
              children: [
                const SizedBox(height: 50),
                SDGADropdownInput<int>(
                  initialSelection: 25,
                  items: [
                    for (var i = 0; i < 30; i++)
                      SDGADropdownItem(value: i, label: 'Item $i'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 2000),
        ],
      ),
    );
    await tester.tap(find.byType(SDGADropdownInput<int>));
    await tester.pumpAndSettle();
    expect(outer.offset, 0);
    expect(tester.takeException(), isNull);
  });

  group('ported from material_ui 1.14.0', () {
    // Rects of the helper, the counter and the field (the decorator).
    Future<({Rect helper, Rect counter, Rect field})> layOut(
      WidgetTester tester, {
      EdgeInsetsGeometry? padding,
      TextDirection textDirection = TextDirection.ltr,
    }) async {
      await pumpSDGA(
        tester,
        _field(
          SDGATextField(
            decoration: SDGAInputDecoration(
              labelText: 'Label',
              helperText: 'Help',
              counterText: '0/10',
              supportingTextPadding: padding,
            ),
          ),
        ),
        textDirection: textDirection,
      );
      return (
        helper: tester.getRect(find.text('Help')),
        counter: tester.getRect(find.text('0/10')),
        field: tester.getRect(find.byType(SDGAInputDecorator)),
      );
    }

    testWidgets('supportingTextPadding pads the helper and counter', (
      tester,
    ) async {
      for (final TextDirection direction in TextDirection.values) {
        final base = await layOut(tester, textDirection: direction);
        final padded = await layOut(
          tester,
          textDirection: direction,
          padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 20, 16),
        );
        final bool ltr = direction == TextDirection.ltr;
        // Start moves the helper in, end moves the counter in.
        expect(
          ltr
              ? padded.helper.left - base.helper.left
              : padded.helper.right - base.helper.right,
          ltr ? 12 : -12,
          reason: '$direction',
        );
        expect(
          ltr
              ? padded.counter.right - base.counter.right
              : padded.counter.left - base.counter.left,
          ltr ? -20 : 20,
          reason: '$direction',
        );
        // The default is 8px above and below: 4 above moves the text up by 4
        // and 16 below makes the field 4 + 8 higher overall.
        expect(
          (padded.helper.top - padded.field.top) -
              (base.helper.top - base.field.top),
          -4,
        );
        expect(padded.field.height - base.field.height, 4);
      }
    });

    testWidgets('supportingTextPadding resolves EdgeInsets in RTL', (
      tester,
    ) async {
      final base = await layOut(tester, textDirection: TextDirection.rtl);
      final padded = await layOut(
        tester,
        textDirection: TextDirection.rtl,
        padding: const EdgeInsets.only(right: 12),
      );
      // In RTL the helper starts on the right.
      expect(padded.helper.right - base.helper.right, -12);
      expect(padded.counter.left, base.counter.left);
    });

    testWidgets('the intrinsic height counts the label and helper', (
      tester,
    ) async {
      final base = await layOut(tester);
      await pumpSDGA(
        tester,
        _field(
          const IntrinsicHeight(
            child: SDGATextField(
              decoration: SDGAInputDecoration(
                labelText: 'Label',
                helperText: 'Help',
                counterText: '0/10',
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.byType(SDGAInputDecorator)).height,
        base.field.height,
      );
      expect(tester.getSize(find.text('Help')), base.helper.size);
    });

    testWidgets('labelTextDirection sets the direction of the label', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _field(
          const SDGATextField(
            decoration: SDGAInputDecoration(
              labelText: 'Name',
              labelTextDirection: TextDirection.rtl,
            ),
          ),
        ),
      );
      expect(
        tester.widget<Text>(find.text('Name')).textDirection,
        TextDirection.rtl,
      );
      const decoration = SDGAInputDecoration(labelText: 'Name');
      expect(
        decoration.copyWith(labelTextDirection: TextDirection.rtl),
        const SDGAInputDecoration(
          labelText: 'Name',
          labelTextDirection: TextDirection.rtl,
        ),
      );
    });

    testWidgets('scrollPadding reaches the EditableText', (tester) async {
      await pumpSDGA(
        tester,
        _field(
          SDGATextFormField(scrollPadding: const EdgeInsets.only(bottom: 120)),
        ),
      );
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).scrollPadding,
        const EdgeInsets.only(bottom: 120),
      );
      await pumpSDGA(tester, _field(const SDGATextField()));
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).scrollPadding,
        const EdgeInsets.all(20),
      );
    });

    testWidgets('enableInlinePrediction reaches the EditableText', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _field(SDGATextFormField(enableInlinePrediction: true)),
      );
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .enableInlinePrediction,
        isTrue,
      );
      await pumpSDGA(tester, _field(const SDGATextField()));
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .enableInlinePrediction,
        isNull,
      );
    });

    testWidgets('the date field filters typing with the calendar formatters', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _field(
          SDGAInputDatePickerFormField(
            firstDate: DateTime(2000),
            lastDate: DateTime(2030),
            calendarDelegate: const _DigitsAndSlashesDelegate(),
          ),
        ),
      );
      await tester.enterText(find.byType(EditableText), '1a2/b3');
      await tester.pump();
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        '12/3',
      );
    });

    testWidgets('the highlighted autocomplete option is selected', (
      tester,
    ) async {
      final h = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        _field(
          SDGAAutocomplete<String>(
            optionsBuilder: (TextEditingValue value) => const <String>[
              'Riyadh',
              'Jeddah',
            ],
          ),
        ),
        platform: TargetPlatform.macOS,
      );
      await tester.tap(find.byType(EditableText));
      await tester.enterText(find.byType(EditableText), 'a');
      await tester.pumpAndSettle();
      bool selected(String option) =>
          tester.getSemantics(find.text(option)).flagsCollection.isSelected ==
          Tristate.isTrue;
      expect(selected('Riyadh'), isTrue);
      expect(selected('Jeddah'), isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(selected('Riyadh'), isFalse);
      expect(selected('Jeddah'), isTrue);
      h.dispose();
    });
  });
}

// Lets only digits and slashes in, like a calendar with keyboard formatters.
class _DigitsAndSlashesDelegate extends SDGAGregorianCalendarDelegate {
  const _DigitsAndSlashesDelegate();

  @override
  List<TextInputFormatter>? keyboardInputFormatters(
    MaterialLocalizations localizations,
  ) => <TextInputFormatter>[
    FilteringTextInputFormatter.allow(RegExp('[0-9/]')),
  ];
}
