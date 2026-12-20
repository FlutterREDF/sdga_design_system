import 'dart:ui' show CheckedState;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

const String _radioError = 'Please choose a delivery method';
const String _checkboxError = 'Please accept the terms and conditions';

Widget _radios() => const Column(
  children: <Widget>[
    SDGARadio<String>.layout(value: 'home', labelText: 'Home delivery'),
    SDGARadio<String>.layout(value: 'pickup', labelText: 'Pick up'),
  ],
);

String? _requiredRadio(String? value) => value == null ? _radioError : null;

String? _requiredCheckbox(bool? value) => value == true ? null : _checkboxError;

/// The colour of [text].
Color? _textColor(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color;

void main() {
  group('SDGARadioGroupFormField', () {
    testWidgets('validates, saves and resets', (tester) async {
      final formKey = GlobalKey<FormState>();
      String? saved;
      final changes = <String?>[];
      await pumpSDGA(
        tester,
        Form(
          key: formKey,
          child: SDGARadioGroupFormField<String>(
            validator: _requiredRadio,
            onSaved: (value) => saved = value,
            onChanged: changes.add,
            child: _radios(),
          ),
        ),
      );
      expect(find.text(_radioError), findsNothing);
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text(_radioError), findsOneWidget);
      expect(find.byType(SDGAFeedbackIcon), findsOneWidget);

      await tester.tap(find.text('Pick up'));
      await tester.pump();
      expect(changes, <String?>['pickup']);
      expect(formKey.currentState!.validate(), isTrue);
      await tester.pump();
      expect(find.text(_radioError), findsNothing);
      formKey.currentState!.save();
      expect(saved, 'pickup');

      formKey.currentState!.reset();
      await tester.pump();
      formKey.currentState!.save();
      expect(saved, isNull);
      final radio = tester.getSemantics(find.byType(SDGARadio<String>).last);
      expect(radio.getSemanticsData().flagsCollection.isChecked, isNot(true));
    });

    testWidgets('starts from initialValue and resets to it', (tester) async {
      final fieldKey = GlobalKey<FormFieldState<String>>();
      await pumpSDGA(
        tester,
        SDGARadioGroupFormField<String>(
          key: fieldKey,
          initialValue: 'home',
          child: _radios(),
        ),
      );
      await tester.tap(find.text('Pick up'));
      await tester.pump();
      expect(fieldKey.currentState!.value, 'pickup');
      fieldKey.currentState!.reset();
      await tester.pump();
      expect(fieldKey.currentState!.value, 'home');
    });

    testWidgets('autovalidates on user interaction', (tester) async {
      await pumpSDGA(
        tester,
        SDGARadioGroupFormField<String>(
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: (value) => value == 'pickup' ? 'Not available' : null,
          child: _radios(),
        ),
      );
      expect(find.text('Not available'), findsNothing);
      await tester.tap(find.text('Pick up'));
      await tester.pump();
      expect(find.text('Not available'), findsOneWidget);
      await tester.tap(find.text('Home delivery'));
      await tester.pump();
      expect(find.text('Not available'), findsNothing);
    });

    testWidgets('works with SDGARadioListTile', (tester) async {
      final fieldKey = GlobalKey<FormFieldState<int>>();
      await pumpSDGA(
        tester,
        SDGARadioGroupFormField<int>(
          key: fieldKey,
          validator: (value) => value == null ? 'Required' : null,
          child: const Column(
            children: <Widget>[
              SDGARadioListTile<int>(value: 1, title: Text('One')),
              SDGARadioListTile<int>(value: 2, title: Text('Two')),
            ],
          ),
        ),
      );
      expect(fieldKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Required'), findsOneWidget);
      await tester.tap(find.text('Two'));
      await tester.pump();
      expect(fieldKey.currentState!.value, 2);
      expect(fieldKey.currentState!.validate(), isTrue);
    });

    testWidgets('forceErrorText and errorBuilder', (tester) async {
      await pumpSDGA(
        tester,
        SDGARadioGroupFormField<String>(
          forceErrorText: 'From the server',
          errorBuilder: (context, error) => Text('Custom: $error'),
          child: _radios(),
        ),
      );
      expect(find.text('Custom: From the server'), findsOneWidget);
      expect(find.byType(SDGAFeedbackIcon), findsNothing);
    });

    testWidgets('a disabled form field is not autovalidated', (tester) async {
      await pumpSDGA(
        tester,
        SDGARadioGroupFormField<String>(
          enabled: false,
          autovalidateMode: AutovalidateMode.always,
          validator: _requiredRadio,
          child: _radios(),
        ),
      );
      expect(find.text(_radioError), findsNothing);
    });

    testWidgets('enabled: false disables the radios', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final fieldKey = GlobalKey<FormFieldState<String>>();
      final changes = <String?>[];
      Widget field({required bool enabled}) => SDGARadioGroupFormField<String>(
        key: fieldKey,
        enabled: enabled,
        initialValue: 'pickup',
        onChanged: changes.add,
        child: _radios(),
      );
      await pumpSDGA(tester, field(enabled: false));
      await tester.tap(find.text('Home delivery'));
      await tester.pump();
      expect(fieldKey.currentState!.value, 'pickup');
      expect(changes, isEmpty);
      for (final SemanticsNode node in <SemanticsNode>[
        tester.getSemantics(find.byType(SDGARadio<String>).first),
        tester.getSemantics(find.byType(SDGARadio<String>).last),
      ]) {
        expect(
          node,
          containsSemantics(hasEnabledState: true, isEnabled: false),
        );
      }
      // Still shows the selected radio.
      expect(
        tester.getSemantics(find.byType(SDGARadio<String>).last),
        containsSemantics(isChecked: true),
      );

      // Enabling the form field enables the radios again.
      await pumpSDGA(tester, field(enabled: true));
      expect(
        tester.getSemantics(find.byType(SDGARadio<String>).first),
        containsSemantics(hasEnabledState: true, isEnabled: true),
      );
      await tester.tap(find.text('Home delivery'));
      await tester.pump();
      expect(fieldKey.currentState!.value, 'home');
      expect(changes, <String?>['home']);
      handle.dispose();
    });

    testWidgets('enabled: false disables radio list tiles, even enabled ones', (
      tester,
    ) async {
      final fieldKey = GlobalKey<FormFieldState<int>>();
      await pumpSDGA(
        tester,
        SDGARadioGroupFormField<int>(
          key: fieldKey,
          enabled: false,
          child: const Column(
            children: <Widget>[
              SDGARadioListTile<int>(
                value: 1,
                enabled: true,
                title: Text('One'),
              ),
              SDGARadioListTile<int>(value: 2, title: Text('Two')),
            ],
          ),
        ),
      );
      await tester.tap(find.text('One'));
      await tester.pump();
      await tester.tap(find.text('Two'));
      await tester.pump();
      expect(fieldKey.currentState!.value, isNull);
      // Arrow keys do not select a radio either.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(fieldKey.currentState!.value, isNull);
    });

    testWidgets('label, helperText and semanticLabel name the group', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        Column(
          children: <Widget>[
            SDGARadioGroupFormField<String>(
              label: const SDGALabel('Delivery', required: true),
              helperText: 'Change it until approval',
              child: _radios(),
            ),
            SDGARadioGroupFormField<String>(
              labelText: 'Visible',
              semanticLabel: 'Announced',
              child: _radios(),
            ),
          ],
        ),
      );
      // Label, then helper, then the radios.
      final Rect label = tester.getRect(find.textContaining('Delivery'));
      final Rect helper = tester.getRect(find.text('Change it until approval'));
      final Rect radio = tester.getRect(find.byType(SDGARadio<String>).first);
      expect(helper.top, greaterThanOrEqualTo(label.bottom));
      expect(radio.top, greaterThan(helper.bottom));

      final SemanticsData group = tester
          .getSemantics(find.bySemanticsLabel('Delivery'))
          .getSemanticsData();
      expect(group.hint, 'Change it until approval');
      expect(find.bySemanticsLabel('Change it until approval'), findsNothing);
      expect(find.text('Visible'), findsOneWidget);
      expect(find.bySemanticsLabel('Announced'), findsOneWidget);
      expect(find.bySemanticsLabel('Visible'), findsNothing);
      handle.dispose();
    });

    testWidgets('the error is its own semantics node', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final fieldKey = GlobalKey<FormFieldState<String>>();
      await pumpSDGA(
        tester,
        SDGARadioGroupFormField<String>(
          key: fieldKey,
          validator: _requiredRadio,
          child: _radios(),
        ),
      );
      fieldKey.currentState!.validate();
      await tester.pump();
      expect(find.bySemanticsLabel(_radioError), findsOneWidget);
      handle.dispose();
    });

    for (final config in SDGATestConfig.all) {
      testWidgets('the error uses the alert style ($config)', (tester) async {
        final fieldKey = GlobalKey<FormFieldState<String>>();
        await pumpSDGA(
          tester,
          Padding(
            padding: const EdgeInsets.all(16),
            child: SDGARadioGroupFormField<String>(
              key: fieldKey,
              validator: _requiredRadio,
              child: _radios(),
            ),
          ),
          brightness: config.brightness,
          textDirection: config.textDirection,
        );
        fieldKey.currentState!.validate();
        await tester.pump();
        final colors = colorsOf(tester);
        expect(_textColor(tester, _radioError), colors.texts.error);
        // The message lines up with the radio labels.
        final Rect label = tester.getRect(find.text('Pick up'));
        final Rect error = tester.getRect(find.text(_radioError));
        if (config.textDirection == TextDirection.ltr) {
          expect(error.left, label.left);
        } else {
          expect(error.right, label.right);
        }
        expect(error.top, greaterThan(label.bottom));
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('SDGARadioGroupFormField.options', () {
    const options = <SDGARadioGroupOption<String>>[
      SDGARadioGroupOption(value: 'home', labelText: 'Home delivery'),
      SDGARadioGroupOption(
        value: 'pickup',
        labelText: 'Pick up',
        helperText: 'From the nearest branch',
      ),
      SDGARadioGroupOption(value: 'mail', label: Text('Mail')),
    ];
    SDGARadio<String> radio(WidgetTester tester, String label) =>
        tester.widget<SDGARadio<String>>(
          find.ancestor(
            of: find.text(label),
            matching: find.byType(SDGARadio<String>),
          ),
        );
    testWidgets('builds a radio layout for each option', (tester) async {
      await pumpSDGA(
        tester,
        SDGARadioGroupFormField<String>.options(
          options: options,
          style: SDGAToggleableStyle.neutral,
          toggleable: true,
        ),
      );
      expect(find.byType(SDGARadio<String>), findsNWidgets(3));
      expect(find.text('Home delivery'), findsOneWidget);
      expect(find.text('Mail'), findsOneWidget);
      expect(find.text('From the nearest branch'), findsOneWidget);
      final SDGARadio<String> pickup = radio(tester, 'Pick up');
      expect(pickup.value, 'pickup');
      expect(pickup.helperText, 'From the nearest branch');
      expect(pickup.style, SDGAToggleableStyle.neutral);
      expect(pickup.toggleable, isTrue);
      expect(pickup.readonly, isFalse);
    });

    testWidgets('validates, saves and resets', (tester) async {
      final formKey = GlobalKey<FormState>();
      String? saved;
      final changes = <String?>[];
      await pumpSDGA(
        tester,
        Form(
          key: formKey,
          child: SDGARadioGroupFormField<String>.options(
            initialValue: 'home',
            options: options,
            validator: (value) => value == 'mail' ? _radioError : null,
            onSaved: (value) => saved = value,
            onChanged: changes.add,
          ),
        ),
      );
      expect(formKey.currentState!.validate(), isTrue);
      await tester.tap(find.text('Mail'));
      await tester.pump();
      expect(changes, <String?>['mail']);
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text(_radioError), findsOneWidget);

      await tester.tap(find.text('Pick up'));
      await tester.pump();
      expect(changes, <String?>['mail', 'pickup']);
      expect(formKey.currentState!.validate(), isTrue);
      formKey.currentState!.save();
      expect(saved, 'pickup');

      formKey.currentState!.reset();
      await tester.pump();
      formKey.currentState!.save();
      expect(saved, 'home');
    });

    testWidgets('a disabled option cannot be selected', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final fieldKey = GlobalKey<FormFieldState<String>>();
      await pumpSDGA(
        tester,
        SDGARadioGroupFormField<String>.options(
          key: fieldKey,
          initialValue: 'pickup',
          options: const <SDGARadioGroupOption<String>>[
            SDGARadioGroupOption(value: 'home', labelText: 'Home delivery'),
            SDGARadioGroupOption(
              value: 'pickup',
              labelText: 'Pick up',
              enabled: false,
            ),
            SDGARadioGroupOption(
              value: 'mail',
              labelText: 'Mail',
              enabled: false,
            ),
          ],
        ),
      );
      final List<SemanticsNode> nodes = find
          .byType(SDGARadio<String>)
          .evaluate()
          .map((e) => tester.getSemantics(find.byWidget(e.widget)))
          .toList();
      expect(
        nodes[0],
        containsSemantics(hasEnabledState: true, isEnabled: true),
      );
      expect(
        nodes[1],
        containsSemantics(
          hasEnabledState: true,
          isEnabled: false,
          isChecked: true,
        ),
      );
      await tester.tap(find.text('Mail'));
      await tester.pump();
      expect(fieldKey.currentState!.value, 'pickup');
      await tester.tap(find.text('Home delivery'));
      await tester.pump();
      expect(fieldKey.currentState!.value, 'home');
      handle.dispose();
    });

    testWidgets('enabled: false disables every radio', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final fieldKey = GlobalKey<FormFieldState<String>>();
      await pumpSDGA(
        tester,
        SDGARadioGroupFormField<String>.options(
          key: fieldKey,
          enabled: false,
          autovalidateMode: AutovalidateMode.always,
          options: options,
          validator: _requiredRadio,
        ),
      );
      for (final Element e in find.byType(SDGARadio<String>).evaluate()) {
        expect(
          tester.getSemantics(find.byWidget(e.widget)),
          containsSemantics(hasEnabledState: true, isEnabled: false),
        );
      }
      await tester.tap(find.text('Home delivery'));
      await tester.pump();
      expect(fieldKey.currentState!.value, isNull);
      expect(find.text(_radioError), findsNothing);
      handle.dispose();
    });

    testWidgets('semantics: the group, each radio and the error', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final fieldKey = GlobalKey<FormFieldState<String>>();
      await pumpSDGA(
        tester,
        SDGARadioGroupFormField<String>.options(
          key: fieldKey,
          initialValue: 'mail',
          label: const SDGALabel('Delivery', required: true),
          helperText: 'Change it until approval',
          options: options,
          validator: _requiredRadio,
        ),
      );
      expect(find.bySemanticsLabel('Delivery'), findsOneWidget);
      final SemanticsNode group = tester.getSemantics(
        find.bySemanticsLabel('Delivery'),
      );
      expect(group.getSemanticsData().hint, 'Change it until approval');
      expect(group.childrenCount, greaterThan(0));

      final SemanticsData home = tester
          .getSemantics(find.byType(SDGARadio<String>).first)
          .getSemanticsData();
      expect(home.label, contains('Home delivery'));
      expect(home.flagsCollection.isChecked, isNot(CheckedState.isTrue));
      expect(home.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
      final SemanticsData mail = tester
          .getSemantics(find.byType(SDGARadio<String>).last)
          .getSemanticsData();
      expect(mail.label, contains('Mail'));
      expect(mail.flagsCollection.isChecked, CheckedState.isTrue);

      fieldKey.currentState!.didChange(null);
      fieldKey.currentState!.validate();
      await tester.pump();
      expect(find.bySemanticsLabel(_radioError), findsOneWidget);
      handle.dispose();
    });

    for (final config in SDGATestConfig.all) {
      testWidgets('the error lines up with the labels ($config)', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          Padding(
            padding: const EdgeInsets.all(16),
            child: SDGARadioGroupFormField<String>.options(
              options: options,
              forceErrorText: _radioError,
            ),
          ),
          brightness: config.brightness,
          textDirection: config.textDirection,
        );
        expect(_textColor(tester, _radioError), colorsOf(tester).texts.error);
        final Rect label = tester.getRect(find.text('Mail'));
        final Rect error = tester.getRect(find.text(_radioError));
        if (config.textDirection == TextDirection.ltr) {
          expect(error.left, label.left);
        } else {
          expect(error.right, label.right);
        }
        expect(error.top, greaterThan(label.bottom));
        expect(tester.takeException(), isNull);
      });
    }

    test('asserts the option values are unique', () {
      expect(
        () => SDGARadioGroupFormField<String>.options(
          options: const <SDGARadioGroupOption<String>>[
            SDGARadioGroupOption(value: 'home', labelText: 'Home'),
            SDGARadioGroupOption(value: 'home', labelText: 'Also home'),
          ],
        ),
        throwsAssertionError,
      );
    });

    test('an option needs a label or labelText', () {
      expect(
        () => SDGARadioGroupOption<String>(value: 'home'),
        throwsAssertionError,
      );
    });
  });

  group('SDGARadioGroupFormField.cards', () {
    const List<SDGARadioCardOption<String>> options = [
      SDGARadioCardOption<String>(
        value: 'home',
        title: Text('Home delivery'),
        description: Text('Within 3 days'),
      ),
      SDGARadioCardOption<String>(value: 'pickup', title: Text('Pick up')),
      SDGARadioCardOption<String>(
        value: 'mail',
        title: Text('Mail'),
        enabled: false,
      ),
    ];

    bool selected(WidgetTester tester, String title) => tester
        .widget<SDGACard>(find.widgetWithText(SDGACard, title))
        .isSelected;

    testWidgets('validates, selects by tap, saves and resets', (tester) async {
      final fieldKey = GlobalKey<FormFieldState<String>>();
      String? saved;
      final changes = <String?>[];
      await pumpSDGA(
        tester,
        SDGARadioGroupFormField<String>.cards(
          key: fieldKey,
          labelText: 'Delivery',
          options: options,
          validator: _requiredRadio,
          onSaved: (v) => saved = v,
          onChanged: changes.add,
        ),
      );
      expect(find.byType(SDGACard), findsNWidgets(3));
      expect(fieldKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text(_radioError), findsOneWidget);
      // The error row starts at the cards' edge.
      expect(
        tester.getRect(find.byType(SDGAFeedbackIcon)).left,
        moreOrLessEquals(tester.getRect(find.byType(SDGACard).first).left + 4),
      );

      await tester.tap(find.text('Pick up'));
      await tester.pump();
      expect(selected(tester, 'Pick up'), isTrue);
      expect(changes, ['pickup']);
      // A disabled card can't be selected.
      await tester.tap(find.text('Mail'));
      await tester.pump();
      expect(fieldKey.currentState!.value, 'pickup');
      expect(fieldKey.currentState!.validate(), isTrue);
      fieldKey.currentState!.save();
      expect(saved, 'pickup');
      fieldKey.currentState!.reset();
      await tester.pump();
      expect(selected(tester, 'Pick up'), isFalse);
    });

    testWidgets('follows value and starts from initialValue', (tester) async {
      await pumpSDGA(
        tester,
        SDGARadioGroupFormField<String>.cards(
          options: options,
          initialValue: 'mail',
        ),
      );
      expect(selected(tester, 'Mail'), isTrue);
      await pumpSDGA(
        tester,
        SDGARadioGroupFormField<String>.cards(options: options, value: 'home'),
      );
      expect(selected(tester, 'Home delivery'), isTrue);
    });

    testWidgets('Tab focuses the selected card; the arrow keys select the '
        'next enabled card, wrapping around', (tester) async {
      final fieldKey = GlobalKey<FormFieldState<String>>();
      await pumpSDGA(
        tester,
        SDGARadioGroupFormField<String>.cards(
          key: fieldKey,
          options: options,
          initialValue: 'pickup',
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        Focus.of(tester.element(find.text('Pick up'))).hasPrimaryFocus,
        isTrue,
      );
      // Mail is disabled: the next one is Home delivery, from the start.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(fieldKey.currentState!.value, 'home');
      expect(
        Focus.of(tester.element(find.text('Home delivery'))).hasPrimaryFocus,
        isTrue,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(fieldKey.currentState!.value, 'pickup');
    });

    testWidgets('enabled: false disables every card', (tester) async {
      final fieldKey = GlobalKey<FormFieldState<String>>();
      await pumpSDGA(
        tester,
        SDGARadioGroupFormField<String>.cards(
          key: fieldKey,
          enabled: false,
          options: options,
        ),
      );
      await tester.tap(find.text('Home delivery'));
      await tester.pump();
      expect(fieldKey.currentState!.value, isNull);
    });

    testWidgets('semantics: a named radio group of radio buttons', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SDGARadioGroupFormField<String>.cards(
          label: const SDGALabel('Delivery', required: true),
          options: options,
          initialValue: 'pickup',
        ),
      );
      expect(find.bySemanticsLabel('Delivery'), findsOneWidget);
      final SemanticsData home = tester
          .getSemantics(find.widgetWithText(SDGACard, 'Home delivery'))
          .getSemanticsData();
      expect(home.label, contains('Home delivery'));
      expect(home.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
      expect(home.flagsCollection.isChecked, isNot(CheckedState.isTrue));
      final SemanticsData pickup = tester
          .getSemantics(find.widgetWithText(SDGACard, 'Pick up'))
          .getSemanticsData();
      expect(pickup.flagsCollection.isChecked, CheckedState.isTrue);
      handle.dispose();
    });
    testWidgets('an option key is applied to its card', (tester) async {
      final fieldKey = GlobalKey<FormFieldState<String>>();
      await pumpSDGA(
        tester,
        SDGARadioGroupFormField<String>.cards(
          key: fieldKey,
          options: const [
            SDGARadioCardOption<String>(
              key: ValueKey('card-home'),
              value: 'home',
              title: Text('Home delivery'),
            ),
            SDGARadioCardOption<String>(
              key: ValueKey('card-pickup'),
              value: 'pickup',
              title: Text('Pick up'),
            ),
          ],
        ),
      );
      final Finder pickup = find.byKey(const ValueKey('card-pickup'));
      expect(pickup, findsOneWidget);
      expect(tester.widget(pickup), isA<SDGACard>());
      await tester.tap(pickup);
      await tester.pump();
      expect(fieldKey.currentState!.value, 'pickup');
      expect(tester.widget<SDGACard>(pickup).isSelected, isTrue);
    });

    testWidgets('an option without a title is named by its description', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final fieldKey = GlobalKey<FormFieldState<String>>();
      await pumpSDGA(
        tester,
        SDGARadioGroupFormField<String>.cards(
          key: fieldKey,
          labelText: 'Contract',
          options: const [
            SDGARadioCardOption<String>(
              value: 'a',
              title: Text('Contract 1001'),
              description: Text('Riyadh'),
            ),
            // The contract number is unknown.
            SDGARadioCardOption<String>(
              value: 'b',
              description: Text('Jeddah'),
            ),
          ],
        ),
      );
      expect(
        tester.getSemantics(find.text('Jeddah')),
        containsSemantics(
          label: 'Jeddah',
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: false,
        ),
      );
      await tester.tap(find.text('Jeddah'));
      await tester.pump();
      expect(fieldKey.currentState!.value, 'b');
      handle.dispose();
    });

    test('an option needs a title, a description or a semanticLabel', () {
      expect(
        () => SDGARadioCardOption<String>(value: 'home'),
        throwsAssertionError,
      );
      expect(
        SDGARadioCardOption<String>(value: 'home', semanticLabel: 'Home'),
        isNotNull,
      );
    });

    testWidgets('semanticLabel names the radio, with or without text', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final fieldKey = GlobalKey<FormFieldState<String>>();
      await pumpSDGA(
        tester,
        SDGARadioGroupFormField<String>.cards(
          key: fieldKey,
          labelText: 'Licence',
          options: const [
            SDGARadioCardOption<String>(
              value: 'a',
              title: Text('Licence A'),
              description: Text('Riyadh'),
              semanticLabel: 'Licence A, Riyadh branch',
            ),
            // No text at all: only an icon.
            SDGARadioCardOption<String>(
              key: ValueKey<String>('b'),
              value: 'b',
              icon: SizedBox.square(dimension: 24),
              semanticLabel: 'Option 2 of 2',
            ),
          ],
        ),
      );
      expect(find.bySemanticsLabel('Licence A, Riyadh branch'), findsOneWidget);
      expect(find.bySemanticsLabel('Licence A'), findsNothing);
      final Finder unnamed = find.bySemanticsLabel('Option 2 of 2');
      expect(unnamed, findsOneWidget);
      expect(
        tester.getSemantics(unnamed),
        containsSemantics(
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: false,
        ),
      );
      await tester.tap(find.byKey(const ValueKey<String>('b')));
      await tester.pump();
      expect(fieldKey.currentState!.value, 'b');
      handle.dispose();
    });

    test('equal option values fail with a message that names ==', () {
      expect(
        () => SDGARadioGroupFormField<String>.cards(
          options: [
            SDGARadioCardOption<String>(value: 'a', title: const Text('A')),
            SDGARadioCardOption<String>(value: 'a', title: const Text('B')),
          ],
        ),
        throwsA(
          isA<AssertionError>().having(
            (e) => e.message.toString(),
            'message',
            contains('=='),
          ),
        ),
      );
    });

    testWidgets('a header action does not select its card; Tab reaches it '
        'after the card, and it is a link node outside the radio button', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final fieldKey = GlobalKey<FormFieldState<String>>();
      final List<String> opened = [];
      await pumpSDGA(
        tester,
        SDGARadioGroupFormField<String>.cards(
          key: fieldKey,
          labelText: 'Licence',
          initialValue: 'a',
          options: [
            for (final String l in ['a', 'b'])
              SDGARadioCardOption<String>(
                value: l,
                title: Text('Licence $l'),
                description: const Text('Commercial'),
                headerAction: SDGALink(
                  onPressed: () => opened.add(l),
                  child: Text('Details $l'),
                ),
              ),
          ],
        ),
      );
      await tester.tap(find.text('Details b'));
      await tester.pump();
      expect(opened, ['b']);
      expect(fieldKey.currentState!.value, 'a');

      final SemanticsNode radio = tester.getSemantics(find.text('Licence b'));
      expect(
        radio,
        containsSemantics(
          label: 'Licence b\nCommercial',
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: false,
        ),
      );
      final SemanticsNode link = tester.getSemantics(find.text('Details b'));
      expect(link, containsSemantics(label: 'Details b', isLink: true));
      for (SemanticsNode? n = link.parent; n != null; n = n.parent) {
        expect(n.hasFlag(SemanticsFlag.hasCheckedState), isFalse);
      }

      // Tab: the selected card, then its action, then the other card's
      // action (the unselected card is skipped, as in a radio group).
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        Focus.of(tester.element(find.text('Licence a'))).hasPrimaryFocus,
        isTrue,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(Focus.of(tester.element(find.text('Details a'))).hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(opened, ['b', 'a']);
      expect(fieldKey.currentState!.value, 'a');

      // The arrow keys still select from the focused card.
      final FocusNode card = Focus.of(tester.element(find.text('Licence a')));
      card.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(fieldKey.currentState!.value, 'b');
      handle.dispose();
    });
  });

  group('SDGACheckboxFormField', () {
    testWidgets('validates, saves and resets', (tester) async {
      final formKey = GlobalKey<FormState>();
      bool? saved;
      final changes = <bool?>[];
      await pumpSDGA(
        tester,
        Form(
          key: formKey,
          child: SDGACheckboxFormField(
            labelText: 'I accept the terms and conditions',
            helperText: 'Read the terms first',
            validator: _requiredCheckbox,
            onSaved: (value) => saved = value,
            onChanged: changes.add,
          ),
        ),
      );
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text(_checkboxError), findsOneWidget);
      expect(find.text('Read the terms first'), findsOneWidget);

      await tester.tap(find.text('I accept the terms and conditions'));
      await tester.pump();
      expect(changes, <bool?>[true]);
      expect(formKey.currentState!.validate(), isTrue);
      await tester.pump();
      expect(find.text(_checkboxError), findsNothing);
      formKey.currentState!.save();
      expect(saved, isTrue);

      formKey.currentState!.reset();
      await tester.pump();
      expect(
        tester.widget<SDGACheckbox>(find.byType(SDGACheckbox)).value,
        false,
      );
      formKey.currentState!.save();
      expect(saved, isFalse);
    });

    testWidgets('autovalidates on user interaction', (tester) async {
      await pumpSDGA(
        tester,
        SDGACheckboxFormField(
          initialValue: true,
          labelText: 'Terms',
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: _requiredCheckbox,
        ),
      );
      expect(find.text(_checkboxError), findsNothing);
      await tester.tap(find.text('Terms'));
      await tester.pump();
      expect(find.text(_checkboxError), findsOneWidget);
    });

    testWidgets('the error is the checkbox alert message', (tester) async {
      final fieldKey = GlobalKey<FormFieldState<bool>>();
      await pumpSDGA(
        tester,
        SDGACheckboxFormField(
          key: fieldKey,
          labelText: 'Terms',
          validator: _requiredCheckbox,
        ),
      );
      fieldKey.currentState!.validate();
      await tester.pump();
      final checkbox = tester.widget<SDGACheckbox>(find.byType(SDGACheckbox));
      expect(checkbox.alertMessage, _checkboxError);
      expect(checkbox.alertType, SDGAAlertType.error);
    });

    testWidgets('errorBuilder shows a custom error below', (tester) async {
      await pumpSDGA(
        tester,
        SDGACheckboxFormField(
          labelText: 'Terms',
          forceErrorText: 'Server error',
          errorBuilder: (context, error) => Text('Custom: $error'),
        ),
      );
      expect(find.text('Custom: Server error'), findsOneWidget);
      final checkbox = tester.widget<SDGACheckbox>(find.byType(SDGACheckbox));
      expect(checkbox.alertMessage, isNull);
    });

    testWidgets('enabled: false disables the checkbox', (tester) async {
      await pumpSDGA(
        tester,
        SDGACheckboxFormField(
          enabled: false,
          autovalidateMode: AutovalidateMode.always,
          labelText: 'Terms',
          validator: _requiredCheckbox,
        ),
      );
      expect(
        tester.widget<SDGACheckbox>(find.byType(SDGACheckbox)).onChanged,
        isNull,
      );
      expect(find.text(_checkboxError), findsNothing);
    });

    testWidgets('tristate', (tester) async {
      final fieldKey = GlobalKey<FormFieldState<bool>>();
      await pumpSDGA(
        tester,
        SDGACheckboxFormField(
          key: fieldKey,
          tristate: true,
          initialValue: null,
          labelText: 'All',
        ),
      );
      expect(fieldKey.currentState!.value, isNull);
      await tester.tap(find.text('All'));
      await tester.pump();
      expect(fieldKey.currentState!.value, isFalse);
    });

    testWidgets('semantics include the error', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final fieldKey = GlobalKey<FormFieldState<bool>>();
      await pumpSDGA(
        tester,
        SDGACheckboxFormField(
          key: fieldKey,
          labelText: 'Terms',
          validator: _requiredCheckbox,
        ),
      );
      fieldKey.currentState!.validate();
      await tester.pump();
      final SemanticsNode node = tester.getSemantics(find.byType(SDGACheckbox));
      expect(node.getSemanticsData().flagsCollection.isChecked, isNot(true));
      expect(
        allSemanticsNodes(tester)
            .any((n) => n.getSemanticsData().label.contains(_checkboxError)),
        isTrue,
      );
      handle.dispose();
    });

    for (final config in SDGATestConfig.all) {
      testWidgets('renders the error ($config)', (tester) async {
        final fieldKey = GlobalKey<FormFieldState<bool>>();
        await pumpSDGA(
          tester,
          SDGACheckboxFormField(
            key: fieldKey,
            labelText: 'Terms',
            validator: _requiredCheckbox,
          ),
          brightness: config.brightness,
          textDirection: config.textDirection,
        );
        fieldKey.currentState!.validate();
        await tester.pump();
        expect(
          _textColor(tester, _checkboxError),
          colorsOf(tester).texts.error,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('SDGACheckboxGroupFormField', () {
    const groupError = 'Please choose at least one service';
    const options = <SDGACheckboxGroupOption<String>>[
      SDGACheckboxGroupOption(value: 'water', labelText: 'Water'),
      SDGACheckboxGroupOption(
        value: 'power',
        labelText: 'Electricity',
        helperText: 'Billed monthly',
      ),
      SDGACheckboxGroupOption(value: 'gas', labelText: 'Gas'),
    ];
    String? requiredServices(Set<String>? values) =>
        values == null || values.isEmpty ? groupError : null;
    SDGACheckbox checkbox(WidgetTester tester, String label) =>
        tester.widget<SDGACheckbox>(
          find.ancestor(
            of: find.text(label),
            matching: find.byType(SDGACheckbox),
          ),
        );

    testWidgets('validates, saves and resets', (tester) async {
      final formKey = GlobalKey<FormState>();
      Set<String>? saved;
      final changes = <Set<String>>[];
      await pumpSDGA(
        tester,
        Form(
          key: formKey,
          child: SDGACheckboxGroupFormField<String>(
            label: const SDGALabel('Services', required: true),
            options: options,
            validator: requiredServices,
            onSaved: (value) => saved = value,
            onChanged: changes.add,
          ),
        ),
      );
      expect(
        find.textContaining('Services', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Billed monthly'), findsOneWidget);
      expect(find.text(groupError), findsNothing);
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      // One error for the whole group, not one per checkbox.
      expect(find.text(groupError), findsOneWidget);
      expect(find.byType(SDGAFeedbackIcon), findsOneWidget);

      await tester.tap(find.text('Gas'));
      await tester.pump();
      await tester.tap(find.text('Water'));
      await tester.pump();
      // In the order of the options.
      expect(changes.map((c) => c.toList()), <List<String>>[
        <String>['gas'],
        <String>['water', 'gas'],
      ]);
      expect(checkbox(tester, 'Water').value, isTrue);
      expect(checkbox(tester, 'Electricity').value, isFalse);
      expect(formKey.currentState!.validate(), isTrue);
      await tester.pump();
      expect(find.text(groupError), findsNothing);
      formKey.currentState!.save();
      expect(saved, <String>{'water', 'gas'});

      await tester.tap(find.text('Gas'));
      await tester.pump();
      expect(changes.last, <String>{'water'});

      formKey.currentState!.reset();
      await tester.pump();
      expect(checkbox(tester, 'Water').value, isFalse);
      formKey.currentState!.save();
      expect(saved, isEmpty);
    });

    testWidgets('starts from initialValue and resets to it', (tester) async {
      final fieldKey = GlobalKey<FormFieldState<Set<String>>>();
      await pumpSDGA(
        tester,
        SDGACheckboxGroupFormField<String>(
          key: fieldKey,
          initialValue: const <String>{'power'},
          options: options,
        ),
      );
      expect(checkbox(tester, 'Electricity').value, isTrue);
      await tester.tap(find.text('Electricity'));
      await tester.pump();
      await tester.tap(find.text('Water'));
      await tester.pump();
      expect(fieldKey.currentState!.value, <String>{'water'});
      fieldKey.currentState!.reset();
      await tester.pump();
      expect(fieldKey.currentState!.value, <String>{'power'});
      expect(checkbox(tester, 'Electricity').value, isTrue);
      expect(checkbox(tester, 'Water').value, isFalse);
    });

    testWidgets('autovalidates on user interaction', (tester) async {
      await pumpSDGA(
        tester,
        SDGACheckboxGroupFormField<String>(
          initialValue: const <String>{'water'},
          autovalidateMode: AutovalidateMode.onUserInteraction,
          options: options,
          validator: requiredServices,
        ),
      );
      expect(find.text(groupError), findsNothing);
      await tester.tap(find.text('Water'));
      await tester.pump();
      expect(find.text(groupError), findsOneWidget);
      await tester.tap(find.text('Gas'));
      await tester.pump();
      expect(find.text(groupError), findsNothing);
    });

    testWidgets('forceErrorText and errorBuilder', (tester) async {
      await pumpSDGA(
        tester,
        SDGACheckboxGroupFormField<String>(
          options: options,
          forceErrorText: 'From the server',
          errorBuilder: (context, error) => Text('Custom: $error'),
        ),
      );
      expect(find.text('Custom: From the server'), findsOneWidget);
      expect(find.byType(SDGAFeedbackIcon), findsNothing);
    });

    testWidgets('enabled: false disables every checkbox', (tester) async {
      await pumpSDGA(
        tester,
        SDGACheckboxGroupFormField<String>(
          enabled: false,
          autovalidateMode: AutovalidateMode.always,
          options: options,
          validator: requiredServices,
        ),
      );
      for (final label in <String>['Water', 'Electricity', 'Gas']) {
        expect(checkbox(tester, label).onChanged, isNull);
      }
      expect(find.text(groupError), findsNothing);
    });

    testWidgets('a disabled option keeps its value', (tester) async {
      final fieldKey = GlobalKey<FormFieldState<Set<String>>>();
      await pumpSDGA(
        tester,
        SDGACheckboxGroupFormField<String>(
          key: fieldKey,
          initialValue: const <String>{'power'},
          options: const <SDGACheckboxGroupOption<String>>[
            SDGACheckboxGroupOption(value: 'water', labelText: 'Water'),
            SDGACheckboxGroupOption(
              value: 'power',
              labelText: 'Electricity',
              enabled: false,
            ),
          ],
        ),
      );
      expect(checkbox(tester, 'Electricity').onChanged, isNull);
      await tester.tap(find.text('Electricity'));
      await tester.pump();
      expect(fieldKey.currentState!.value, <String>{'power'});
      await tester.tap(find.text('Water'));
      await tester.pump();
      expect(fieldKey.currentState!.value, <String>{'water', 'power'});
    });

    testWidgets('the value cannot be changed in place', (tester) async {
      final fieldKey = GlobalKey<FormFieldState<Set<String>>>();
      await pumpSDGA(
        tester,
        SDGACheckboxGroupFormField<String>(key: fieldKey, options: options),
      );
      expect(
        () => fieldKey.currentState!.value!.add('x'),
        throwsUnsupportedError,
      );
    });

    testWidgets('semantics: the group, each checkbox and the error', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final fieldKey = GlobalKey<FormFieldState<Set<String>>>();
      await pumpSDGA(
        tester,
        SDGACheckboxGroupFormField<String>(
          key: fieldKey,
          initialValue: const <String>{'gas'},
          label: const SDGALabel('Services', required: true),
          options: options,
          validator: requiredServices,
        ),
      );
      // The group is named once, by its own node.
      expect(find.bySemanticsLabel('Services'), findsOneWidget);
      final SemanticsNode group = tester.getSemantics(
        find.bySemanticsLabel('Services'),
      );
      expect(group.childrenCount, greaterThan(0));

      final SemanticsData water = tester
          .getSemantics(find.byType(SDGACheckbox).first)
          .getSemanticsData();
      expect(water.label, contains('Water'));
      expect(water.flagsCollection.isChecked, isNot(CheckedState.isTrue));
      final SemanticsData gas = tester
          .getSemantics(find.byType(SDGACheckbox).last)
          .getSemanticsData();
      expect(gas.label, contains('Gas'));
      expect(gas.flagsCollection.isChecked, CheckedState.isTrue);

      fieldKey.currentState!.didChange(const <String>{});
      fieldKey.currentState!.validate();
      await tester.pump();
      expect(find.bySemanticsLabel(groupError), findsOneWidget);
      handle.dispose();
    });

    testWidgets('helperText sits below the label and is the hint', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SDGACheckboxGroupFormField<String>(
          labelText: 'Services',
          helperText: 'Choose all that apply',
          options: options,
        ),
      );
      expect(
        tester.getRect(find.text('Choose all that apply')).top,
        greaterThanOrEqualTo(tester.getRect(find.text('Services')).bottom),
      );
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Services'))
            .getSemanticsData()
            .hint,
        'Choose all that apply',
      );
      handle.dispose();
    });

    testWidgets('semanticLabel and labelText name the group', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        Column(
          children: <Widget>[
            SDGACheckboxGroupFormField<String>(
              labelText: 'Utilities',
              options: options.sublist(0, 1),
            ),
            SDGACheckboxGroupFormField<String>(
              label: const Text('Visible'),
              semanticLabel: 'Announced',
              options: options.sublist(2),
            ),
          ],
        ),
      );
      expect(find.text('Utilities'), findsOneWidget);
      expect(find.bySemanticsLabel('Utilities'), findsOneWidget);
      expect(find.text('Visible'), findsOneWidget);
      expect(find.bySemanticsLabel('Announced'), findsOneWidget);
      expect(find.bySemanticsLabel('Visible'), findsNothing);
      handle.dispose();
    });

    for (final config in SDGATestConfig.all) {
      testWidgets('the error uses the alert style ($config)', (tester) async {
        final fieldKey = GlobalKey<FormFieldState<Set<String>>>();
        await pumpSDGA(
          tester,
          Padding(
            padding: const EdgeInsets.all(16),
            child: SDGACheckboxGroupFormField<String>(
              key: fieldKey,
              label: const SDGALabel('Services'),
              options: options,
              validator: requiredServices,
            ),
          ),
          brightness: config.brightness,
          textDirection: config.textDirection,
        );
        fieldKey.currentState!.validate();
        await tester.pump();
        final colors = colorsOf(tester);
        expect(_textColor(tester, groupError), colors.texts.error);
        // The message lines up with the checkbox labels.
        final Rect label = tester.getRect(find.text('Gas'));
        final Rect error = tester.getRect(find.text(groupError));
        if (config.textDirection == TextDirection.ltr) {
          expect(error.left, label.left);
        } else {
          expect(error.right, label.right);
        }
        expect(error.top, greaterThan(label.bottom));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a small group lines the error up with its labels', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        SDGACheckboxGroupFormField<String>(
          size: SDGACheckBoxSize.small,
          options: options,
          forceErrorText: groupError,
        ),
      );
      expect(
        tester.getRect(find.text(groupError)).left,
        tester.getRect(find.text('Gas')).left,
      );
    });
  });
}
