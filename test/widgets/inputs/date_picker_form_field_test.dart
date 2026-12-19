import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../../helpers/helpers.dart';

final _hFirst = HijriDateTime.fromHijri(1440, 1, 1);
final _hLast = HijriDateTime.fromHijri(1450, 12, 1);

Finder get _field => find.byWidgetPredicate(
  (w) => w is FormField && w.runtimeType.toString().startsWith('SDGADate'),
);

Future<void> _openPicker(WidgetTester tester) async {
  await tester.tap(find.byType(SDGAAction).first);
  await tester.pumpAndSettle();
}

/// The field text of [date]: the locale's compact date with Western digits.
String _fmt(WidgetTester tester, DateTime date) =>
    const SDGAGregorianCalendarDelegate().formatCompactDate(
      date,
      MaterialLocalizations.of(tester.element(_field)),
    );

Future<void> _confirm(WidgetTester tester) async {
  final String ok = MaterialLocalizations.of(
    tester.element(find.byType(SDGADatePickerDialog)),
  ).okButtonLabel;
  await tester.tap(find.text(ok));
  await tester.pumpAndSettle();
}

void main() {
  group('SDGADatePickerFormField (Gregorian)', () {
    testWidgets('shows the hint, picks a date and shows it', (tester) async {
      DateTime? changed;
      await pumpSDGA(
        tester,
        SDGADatePickerFormField(
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          currentDate: DateTime(2025, 1, 15),
          decoration: const SDGAInputDecoration(labelText: 'Date'),
          onChanged: (DateTime d) => changed = d,
        ),
      );
      expect(find.text('Select date'), findsOneWidget);
      expect(find.byIcon(SDGAIconsStroke.calendar01), findsOneWidget);

      await _openPicker(tester);
      expect(find.byType(SDGADatePickerDialog), findsOneWidget);
      await tester.tap(find.text('20'));
      await tester.pump();
      await _confirm(tester);

      expect(changed, DateTime(2025, 1, 20));
      expect(find.text('20/01/2025'), findsOneWidget);
    });

    testWidgets('cancel keeps the value and does not call onChanged', (
      tester,
    ) async {
      int calls = 0;
      await pumpSDGA(
        tester,
        SDGADatePickerFormField(
          initialDate: DateTime(2025, 3, 4),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          onChanged: (_) => calls++,
        ),
      );
      expect(find.text('04/03/2025'), findsOneWidget);
      await _openPicker(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(calls, 0);
      expect(find.text('04/03/2025'), findsOneWidget);
    });

    testWidgets('validates, saves and resets through a Form', (tester) async {
      final formKey = GlobalKey<FormState>();
      DateTime? saved;
      await pumpSDGA(
        tester,
        Form(
          key: formKey,
          child: SDGADatePickerFormField(
            firstDate: DateTime(2020),
            lastDate: DateTime(2030),
            currentDate: DateTime(2025, 1, 15),
            validator: (DateTime? d) => d == null ? 'Pick a date' : null,
            onSaved: (DateTime? d) => saved = d,
          ),
        ),
      );
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Pick a date'), findsOneWidget);

      await _openPicker(tester);
      await tester.tap(find.text('20'));
      await tester.pump();
      await _confirm(tester);

      expect(formKey.currentState!.validate(), isTrue);
      await tester.pump();
      expect(find.text('Pick a date'), findsNothing);
      formKey.currentState!.save();
      expect(saved, DateTime(2025, 1, 20));

      formKey.currentState!.reset();
      await tester.pump();
      expect(find.text('Select date'), findsOneWidget);
    });

    testWidgets('selectableDayPredicate and formatDate are applied', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        SDGADatePickerFormField(
          initialDate: DateTime(2025, 1, 15),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          selectableDayPredicate: (DateTime d) => d.day != 20,
          formatDate: (DateTime d) => 'day ${d.day}',
        ),
      );
      expect(find.text('day 15'), findsOneWidget);
      await _openPicker(tester);
      await tester.tap(find.text('20'));
      await tester.pump();
      await _confirm(tester);
      expect(find.text('day 15'), findsOneWidget);
    });

    testWidgets('disabled: does not open the picker', (tester) async {
      await pumpSDGA(
        tester,
        SDGADatePickerFormField(
          enabled: false,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        ),
      );
      await tester.tap(_field, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byType(SDGADatePickerDialog), findsNothing);
    });

    testWidgets('opens from the keyboard', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await pumpSDGA(
        tester,
        SDGADatePickerFormField(
          focusNode: focusNode,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        ),
      );
      focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(SDGADatePickerDialog), findsOneWidget);
    });

    testWidgets('semantics: one button with the label and value', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SDGADatePickerFormField(
          initialDate: DateTime(2025, 1, 15),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          decoration: const SDGAInputDecoration(labelText: 'Birth date'),
        ),
      );
      final SemanticsNode node = tester.getSemantics(
        find.byType(SDGAInputDecorator),
      );
      final SemanticsData data = node.getSemanticsData();
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.label, contains('Birth date'));
      expect(data.label, contains('15/01/2025'));
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      tester.semantics.tap(find.semantics.byLabel(RegExp('Birth date')));
      await tester.pumpAndSettle();
      expect(find.byType(SDGADatePickerDialog), findsOneWidget);
      handle.dispose();
    });
  });

  group('SDGADatePickerFormField (Hijri)', () {
    testWidgets('typed HijriDateTime values with HijriCalendarDelegate', (
      tester,
    ) async {
      final formKey = GlobalKey<FormState>();
      HijriDateTime? saved;
      HijriDateTime? changed;
      await pumpSDGA(
        tester,
        Form(
          key: formKey,
          child: SDGADatePickerFormField(
            initialDate: HijriDateTime.fromHijri(1446, 8, 15),
            firstDate: _hFirst,
            lastDate: _hLast,
            calendarDelegate: const HijriCalendarDelegate(),
            onChanged: (HijriDateTime d) => changed = d,
            onSaved: (HijriDateTime? d) => saved = d,
          ),
        ),
      );
      expect(find.text('15/08/1446'), findsOneWidget);
      await _openPicker(tester);
      expect(find.text("Sha'aban 1446"), findsOneWidget);
      await tester.tap(find.text('20'));
      await tester.pump();
      await _confirm(tester);

      expect(changed!.hYear, 1446);
      expect(changed!.hMonth, 8);
      expect(changed!.hDay, 20);
      expect(find.text('20/08/1446'), findsOneWidget);
      formKey.currentState!.save();
      expect(saved, changed);
      expect(saved!.toDateTime(), DateTime(2025, 2, 19));
    });

    testWidgets('a Hijri predicate gets HijriDateTime days', (tester) async {
      final seen = <Type>{};
      await pumpSDGA(
        tester,
        SDGADatePickerFormField(
          initialDate: HijriDateTime.fromHijri(1446, 8, 15),
          firstDate: _hFirst,
          lastDate: _hLast,
          calendarDelegate: const HijriCalendarDelegate(),
          selectableDayPredicate: (HijriDateTime d) {
            seen.add(d.runtimeType);
            return d.hDay != 20;
          },
        ),
      );
      await _openPicker(tester);
      expect(seen, {HijriDateTime});
    });

    testWidgets('.hijri follows the app locale: Arabic names in RTL', (
      tester,
    ) async {
      HijriDateTime? changed;
      await pumpSDGA(
        tester,
        SDGADatePickerFormField.hijri(
          initialDate: HijriDateTime.fromHijri(1446, 9, 1),
          firstDate: _hFirst,
          lastDate: _hLast,
          useArabicNumerals: true,
          onChanged: (HijriDateTime d) => changed = d,
        ),
        textDirection: TextDirection.rtl,
      );
      expect(find.text('٠١/٠٩/١٤٤٦'), findsOneWidget);
      await _openPicker(tester);
      expect(find.text('رمضان ١٤٤٦'), findsOneWidget);
      await _confirm(tester);
      expect(changed!.hMonth, 9);
      expect(changed!.hDay, 1);
    });

    testWidgets('.hijri with an explicit locale and a hint in Arabic', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        SDGADatePickerFormField.hijri(
          firstDate: _hFirst,
          lastDate: _hLast,
          currentDate: HijriDateTime.fromHijri(1446, 9, 10),
          locale: 'en',
        ),
        textDirection: TextDirection.rtl,
      );
      final String hint = MaterialLocalizations.of(tester.element(_field))
          .datePickerHelpText;
      expect(find.text(hint), findsOneWidget);
      await _openPicker(tester);
      expect(find.text('Ramadan 1446'), findsOneWidget);
    });

    test('a Gregorian delegate is required for non-DateTime types', () {
      expect(
        () => SDGADatePickerFormField<HijriDateTime>(
          firstDate: _hFirst,
          lastDate: _hLast,
        ),
        throwsA(anything),
      );
    });
  });

  group('value (a date held by a parent)', () {
    Future<StateSetter> pumpWithValue(
      WidgetTester tester, {
      required DateTime? Function() value,
      ValueChanged<DateTime>? onChanged,
      GlobalKey<FormState>? formKey,
      AutovalidateMode? autovalidateMode,
      FormFieldValidator<DateTime>? validator,
      TextDirection textDirection = TextDirection.ltr,
    }) async {
      late StateSetter setOuter;
      await pumpSDGA(
        tester,
        Form(
          key: formKey,
          child: StatefulBuilder(
            builder: (context, setState) {
              setOuter = setState;
              return SDGADatePickerFormField(
                value: value(),
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
                onChanged: onChanged,
                autovalidateMode: autovalidateMode,
                validator: validator,
              );
            },
          ),
        ),
        textDirection: textDirection,
      );
      return setOuter;
    }

    for (final dir in TextDirection.values) {
      testWidgets('follows value when it changes ($dir)', (tester) async {
        DateTime? parent = DateTime(2025, 3, 4);
        int calls = 0;
        final setOuter = await pumpWithValue(
          tester,
          value: () => parent,
          onChanged: (_) => calls++,
          textDirection: dir,
        );
        expect(find.text(_fmt(tester, DateTime(2025, 3, 4))), findsOneWidget);

        setOuter(() => parent = DateTime(2025, 6, 7, 13, 45));
        await tester.pump();
        expect(find.text(_fmt(tester, DateTime(2025, 6, 7))), findsOneWidget);
        final state = tester.state<FormFieldState<DateTime>>(_field);
        expect(state.value, DateTime(2025, 6, 7));
        expect(state.hasInteractedByUser, isFalse);
        expect(calls, 0);

        setOuter(() => parent = null);
        await tester.pump();
        expect(
          find.text(
            MaterialLocalizations.of(tester.element(_field)).datePickerHelpText,
          ),
          findsOneWidget,
        );
        expect(state.value, isNull);
        expect(calls, 0);
      });
    }

    testWidgets('a pick calls onChanged and stays until value changes', (
      tester,
    ) async {
      final DateTime parent = DateTime(2025, 1, 15);
      DateTime? changed;
      final formKey = GlobalKey<FormState>();
      final setOuter = await pumpWithValue(
        tester,
        value: () => parent,
        formKey: formKey,
        onChanged: (d) => changed = d,
      );
      await _openPicker(tester);
      await tester.tap(find.text('20'));
      await tester.pump();
      await _confirm(tester);
      expect(changed, DateTime(2025, 1, 20));

      // The parent rebuilds without taking the pick: the field keeps it.
      setOuter(() {});
      await tester.pump();
      expect(find.text('20/01/2025'), findsOneWidget);

      // Reset returns to the parent's value.
      formKey.currentState!.reset();
      await tester.pump();
      expect(find.text('15/01/2025'), findsOneWidget);
    });

    testWidgets('reset returns to the current value, not the first one', (
      tester,
    ) async {
      DateTime? parent = DateTime(2025, 1, 15);
      final formKey = GlobalKey<FormState>();
      final setOuter = await pumpWithValue(
        tester,
        value: () => parent,
        formKey: formKey,
      );
      setOuter(() => parent = DateTime(2026, 2, 2));
      await tester.pump();
      tester
          .state<FormFieldState<DateTime>>(_field)
          .didChange(DateTime(2027, 3, 3));
      await tester.pump();
      expect(find.text('03/03/2027'), findsOneWidget);
      formKey.currentState!.reset();
      await tester.pump();
      expect(find.text('02/02/2026'), findsOneWidget);
    });

    testWidgets('a parent update is not a user interaction', (tester) async {
      DateTime? parent;
      final setOuter = await pumpWithValue(
        tester,
        value: () => parent,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: (d) => d != null && d.year > 2025 ? 'Too late' : null,
      );
      setOuter(() => parent = DateTime(2026, 1, 1));
      await tester.pump();
      expect(find.text('01/01/2026'), findsOneWidget);
      expect(find.text('Too late'), findsNothing);
    });

    test('initialDate and value cannot both be given', () {
      expect(
        () => SDGADatePickerFormField(
          initialDate: DateTime(2025),
          value: DateTime(2025),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        ),
        throwsAssertionError,
      );
    });

    testWidgets('.hijri follows value', (tester) async {
      HijriDateTime? parent = HijriDateTime.fromHijri(1446, 9, 1);
      late StateSetter setOuter;
      await pumpSDGA(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            setOuter = setState;
            return SDGADatePickerFormField.hijri(
              value: parent,
              firstDate: _hFirst,
              lastDate: _hLast,
              locale: 'en',
            );
          },
        ),
        textDirection: TextDirection.rtl,
      );
      expect(find.text('01/09/1446'), findsOneWidget);
      setOuter(() => parent = HijriDateTime.fromHijri(1447, 2, 10));
      await tester.pump();
      expect(find.text('10/02/1447'), findsOneWidget);
    });
  });

  group('values outside firstDate and lastDate', () {
    testWidgets('an old value is shown, validated and opens in range', (
      tester,
    ) async {
      final formKey = GlobalKey<FormState>();
      await pumpSDGA(
        tester,
        Form(
          key: formKey,
          child: SDGADatePickerFormField(
            initialDate: DateTime(2010, 5, 6),
            firstDate: DateTime(2020),
            lastDate: DateTime(2030),
            validator: (DateTime? d) =>
                d != null && d.isBefore(DateTime(2020)) ? 'Too old' : null,
          ),
        ),
      );
      expect(find.text('06/05/2010'), findsOneWidget);
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Too old'), findsOneWidget);

      await _openPicker(tester);
      expect(tester.takeException(), isNull);
      expect(find.byType(SDGADatePickerDialog), findsOneWidget);
      expect(find.text('January 2020'), findsOneWidget);
      await _confirm(tester);
      expect(find.text('01/01/2020'), findsOneWidget);
      expect(formKey.currentState!.validate(), isTrue);
    });

    testWidgets('a value after lastDate opens on lastDate', (tester) async {
      DateTime? changed;
      await pumpSDGA(
        tester,
        SDGADatePickerFormField(
          value: DateTime(2040, 1, 1),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030, 6, 15),
          onChanged: (d) => changed = d,
        ),
        textDirection: TextDirection.rtl,
      );
      expect(find.text(_fmt(tester, DateTime(2040))), findsOneWidget);
      await _openPicker(tester);
      expect(tester.takeException(), isNull);
      await _confirm(tester);
      expect(changed, DateTime(2030, 6, 15));
    });

    testWidgets('a value the predicate refuses opens on the closest day', (
      tester,
    ) async {
      DateTime? changed;
      await pumpSDGA(
        tester,
        SDGADatePickerFormField(
          initialDate: DateTime(2025, 1, 18), // a Saturday
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          selectableDayPredicate: (DateTime d) =>
              d.weekday != DateTime.saturday && d.weekday != DateTime.sunday,
          onChanged: (d) => changed = d,
        ),
      );
      await _openPicker(tester);
      expect(tester.takeException(), isNull);
      await _confirm(tester);
      expect(changed, DateTime(2025, 1, 17));
    });

    testWidgets('a value the predicate refuses everywhere opens empty', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        SDGADatePickerFormField(
          initialDate: DateTime(2025, 1, 18),
          firstDate: DateTime(2025, 1, 10),
          lastDate: DateTime(2025, 1, 20),
          currentDate: DateTime(2025, 1, 15),
          selectableDayPredicate: (DateTime d) => false,
        ),
      );
      await _openPicker(tester);
      expect(tester.takeException(), isNull);
      expect(find.byType(SDGADatePickerDialog), findsOneWidget);
    });

    testWidgets('.hijri: an old Hijri value is shown and opens in range', (
      tester,
    ) async {
      HijriDateTime? changed;
      await pumpSDGA(
        tester,
        SDGADatePickerFormField.hijri(
          initialDate: HijriDateTime.fromHijri(1430, 3, 3),
          firstDate: _hFirst,
          lastDate: _hLast,
          locale: 'en',
          onChanged: (d) => changed = d,
        ),
        textDirection: TextDirection.rtl,
      );
      expect(find.text('03/03/1430'), findsOneWidget);
      await _openPicker(tester);
      expect(tester.takeException(), isNull);
      await _confirm(tester);
      expect(changed!.hYear, 1440);
      expect(changed!.hMonth, 1);
      expect(changed!.hDay, 1);
    });
  });

  group('readOnly', () {
    for (final dir in TextDirection.values) {
      testWidgets('shows the value and does not open the picker ($dir)', (
        tester,
      ) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        final formKey = GlobalKey<FormState>();
        DateTime? saved;
        await pumpSDGA(
          tester,
          Form(
            key: formKey,
            child: SDGADatePickerFormField(
              readOnly: true,
              focusNode: focusNode,
              initialDate: DateTime(2025, 3, 4),
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
              validator: (d) => d == null ? 'Required' : null,
              onSaved: (d) => saved = d,
            ),
          ),
          textDirection: dir,
        );
        expect(find.text(_fmt(tester, DateTime(2025, 3, 4))), findsOneWidget);

        await tester.tap(_field);
        await tester.pumpAndSettle();
        expect(find.byType(SDGADatePickerDialog), findsNothing);
        // A tap focuses it, like a read-only text field.
        expect(focusNode.hasFocus, isTrue);

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pumpAndSettle();
        expect(find.byType(SDGADatePickerDialog), findsNothing);

        expect(formKey.currentState!.validate(), isTrue);
        formKey.currentState!.save();
        expect(saved, DateTime(2025, 3, 4));
      });
    }

    testWidgets('is focusable with the keyboard', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await pumpSDGA(
        tester,
        SDGADatePickerFormField(
          readOnly: true,
          focusNode: focusNode,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);
    });

    testWidgets('semantics: read-only, not a button, no tap', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SDGADatePickerFormField(
          readOnly: true,
          initialDate: DateTime(2025, 1, 15),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          decoration: const SDGAInputDecoration(labelText: 'Birth date'),
        ),
      );
      final SemanticsData data = tester
          .getSemantics(find.byType(SDGAInputDecorator))
          .getSemanticsData();
      expect(data.flagsCollection.isButton, isFalse);
      expect(data.flagsCollection.isReadOnly, isTrue);
      expect(data.label, contains('Birth date'));
      expect(data.label, contains('15/01/2025'));
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      expect(data.hasAction(SemanticsAction.focus), isTrue);
      handle.dispose();
    });

    testWidgets('.hijri readOnly does not open the picker', (tester) async {
      await pumpSDGA(
        tester,
        SDGADatePickerFormField.hijri(
          readOnly: true,
          initialDate: HijriDateTime.fromHijri(1446, 9, 1),
          firstDate: _hFirst,
          lastDate: _hLast,
          locale: 'en',
        ),
        textDirection: TextDirection.rtl,
      );
      expect(find.text('01/09/1446'), findsOneWidget);
      await tester.tap(_field);
      await tester.pumpAndSettle();
      expect(find.byType(SDGADatePickerDialog), findsNothing);
    });
  });

  testWidgets('builds in every theme and direction', (tester) async {
    for (final c in SDGATestConfig.all) {
      await pumpSDGA(
        tester,
        Column(
          children: [
            SDGADatePickerFormField(
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
              decoration: const SDGAInputDecoration(
                labelText: 'Date',
                helperText: 'Helper',
              ),
            ),
            SDGADatePickerFormField.hijri(
              initialDate: HijriDateTime.fromHijri(1446, 9, 1),
              firstDate: _hFirst,
              lastDate: _hLast,
              forceErrorText: 'Error',
            ),
            SDGADatePickerFormField(
              readOnly: true,
              initialDate: DateTime(2010),
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
            ),
          ],
        ),
        brightness: c.brightness,
        textDirection: c.textDirection,
      );
      expect(tester.takeException(), isNull);
    }
  });

  group('SDGADatePickerFormField day builders', () {
    testWidgets('passes dayBuilder and weekdayBuilder to the picker', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        SDGADatePickerFormField(
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          currentDate: DateTime(2025, 1, 15),
          dayBuilder: (context, d) =>
              d.day.day == 20 ? const Text('x') : d.child,
          weekdayBuilder: (context, d) => Text('w${d.weekday}'),
        ),
      );
      await _openPicker(tester);
      expect(find.text('x'), findsOneWidget);
      expect(find.text('w1'), findsOneWidget);
    });

    testWidgets('a Hijri field passes HijriDateTime days', (tester) async {
      final days = <DateTime>[];
      await pumpSDGA(
        tester,
        SDGADatePickerFormField.hijri(
          firstDate: _hFirst,
          lastDate: _hLast,
          currentDate: HijriDateTime.fromHijri(1446, 7, 15),
          dayBuilder: (context, d) {
            days.add(d.day);
            return d.child;
          },
        ),
      );
      await _openPicker(tester);
      expect(days, isNotEmpty);
      expect(days, everyElement(isA<HijriDateTime>()));
    });
  });
}
