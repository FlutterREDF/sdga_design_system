import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

final _first = DateTime(2020);
final _last = DateTime(2026, 12, 31);

/// Pumps [field] in a [Form] and returns the form's key.
Future<GlobalKey<FormState>> _pumpForm(
  WidgetTester tester,
  Widget field, {
  Locale? locale,
  TextDirection? textDirection,
}) async {
  final formKey = GlobalKey<FormState>();
  await pumpSDGA(
    tester,
    Form(key: formKey, child: field),
    locale: locale,
    textDirection: textDirection,
  );
  return formKey;
}

/// Validates the form and returns whether it passed.
Future<bool> _validate(WidgetTester tester, GlobalKey<FormState> key) async {
  final bool valid = key.currentState!.validate();
  await tester.pump();
  return valid;
}

void main() {
  group('SDGADatePickerFormField.validateRange', () {
    testWidgets('off by default: an out-of-range value is valid', (
      tester,
    ) async {
      DateTime? validated;
      final key = await _pumpForm(
        tester,
        SDGADatePickerFormField(
          initialDate: DateTime(2010, 5, 1),
          firstDate: _first,
          lastDate: _last,
          validator: (DateTime? d) {
            validated = d;
            return null;
          },
        ),
      );
      expect(await _validate(tester, key), isTrue);
      expect(validated, DateTime(2010, 5, 1));
    });

    for (final (String name, DateTime date) in [
      ('below', DateTime(2019, 12, 31)),
      ('above', DateTime(2027)),
    ]) {
      testWidgets('$name the range fails with the English text', (
        tester,
      ) async {
        var validatorCalls = 0;
        final key = await _pumpForm(
          tester,
          SDGADatePickerFormField(
            initialDate: date,
            firstDate: _first,
            lastDate: _last,
            validateRange: SDGADateRangeCheck.both,
            validator: (DateTime? d) {
              validatorCalls++;
              return 'app error';
            },
          ),
        );
        expect(await _validate(tester, key), isFalse);
        expect(
          find.text('Choose a date between 01/01/2020 and 31/12/2026.'),
          findsOneWidget,
        );
        // The range check runs first; the app's validator is not called.
        expect(validatorCalls, 0);
        expect(find.text('app error'), findsNothing);
      });
    }

    testWidgets('Arabic text with the bounds formatted like the field', (
      tester,
    ) async {
      final key = await _pumpForm(
        tester,
        SDGADatePickerFormField(
          initialDate: DateTime(2030),
          firstDate: _first,
          lastDate: _last,
          validateRange: SDGADateRangeCheck.both,
        ),
        locale: const Locale('ar'),
        textDirection: TextDirection.rtl,
      );
      expect(await _validate(tester, key), isFalse);
      final MaterialLocalizations l = MaterialLocalizations.of(
        tester.element(find.byType(Form)),
      );
      // Western digits, like the field text.
      const delegate = SDGAGregorianCalendarDelegate();
      final String first = delegate.formatCompactDate(_first, l);
      final String last = delegate.formatCompactDate(_last, l);
      expect(find.text('اختر تاريخًا بين $first و$last.'), findsOneWidget);
    });

    testWidgets('formatDate formats the bounds too', (tester) async {
      final key = await _pumpForm(
        tester,
        SDGADatePickerFormField(
          initialDate: DateTime(2030),
          firstDate: _first,
          lastDate: _last,
          formatDate: (DateTime d) => '${d.year}-${d.month}-${d.day}',
          validateRange: SDGADateRangeCheck.both,
        ),
      );
      expect(await _validate(tester, key), isFalse);
      expect(
        find.text('Choose a date between 2020-1-1 and 2026-12-31.'),
        findsOneWidget,
      );
    });

    testWidgets('Hijri bounds in Arabic numerals', (tester) async {
      HijriDateTime? validated;
      final key = await _pumpForm(
        tester,
        SDGADatePickerFormField.hijri(
          initialDate: HijriDateTime.fromHijri(1439, 12, 29),
          firstDate: HijriDateTime.fromHijri(1440),
          lastDate: HijriDateTime.fromHijri(1450, 12, 1),
          useArabicNumerals: true,
          validateRange: SDGADateRangeCheck.both,
          validator: (HijriDateTime? d) {
            validated = d;
            return null;
          },
        ),
        locale: const Locale('ar'),
        textDirection: TextDirection.rtl,
      );
      expect(await _validate(tester, key), isFalse);
      expect(
        find.text('اختر تاريخًا بين ٠١/٠١/١٤٤٠ و٠١/١٢/١٤٥٠.'),
        findsOneWidget,
      );
      expect(validated, isNull);
    });

    testWidgets('Hijri bounds in English', (tester) async {
      final key = await _pumpForm(
        tester,
        SDGADatePickerFormField.hijri(
          initialDate: HijriDateTime.fromHijri(1451),
          firstDate: HijriDateTime.fromHijri(1440),
          lastDate: HijriDateTime.fromHijri(1450, 12, 1),
          locale: 'en',
          validateRange: SDGADateRangeCheck.both,
        ),
      );
      expect(await _validate(tester, key), isFalse);
      expect(
        find.text('Choose a date between 01/01/1440 and 01/12/1450.'),
        findsOneWidget,
      );
    });

    testWidgets('errorInvalidText replaces the default text', (tester) async {
      final key = await _pumpForm(
        tester,
        SDGADatePickerFormField(
          initialDate: DateTime(2030),
          firstDate: _first,
          lastDate: _last,
          validateRange: SDGADateRangeCheck.both,
          errorInvalidText: 'Out of the program period',
        ),
      );
      expect(await _validate(tester, key), isFalse);
      expect(find.text('Out of the program period'), findsOneWidget);
    });

    testWidgets('in range passes the check and runs the app validator', (
      tester,
    ) async {
      DateTime? validated;
      final key = await _pumpForm(
        tester,
        SDGADatePickerFormField(
          initialDate: DateTime(2026, 12, 31),
          firstDate: _first,
          lastDate: _last,
          validateRange: SDGADateRangeCheck.both,
          validator: (DateTime? d) {
            validated = d;
            return 'app error';
          },
        ),
      );
      expect(await _validate(tester, key), isFalse);
      expect(validated, DateTime(2026, 12, 31));
      expect(find.text('app error'), findsOneWidget);
    });

    testWidgets('null is not a range error; the app validator decides', (
      tester,
    ) async {
      var validatorCalls = 0;
      final key = await _pumpForm(
        tester,
        SDGADatePickerFormField(
          firstDate: _first,
          lastDate: _last,
          validateRange: SDGADateRangeCheck.both,
          validator: (DateTime? d) {
            validatorCalls++;
            return null;
          },
        ),
      );
      expect(await _validate(tester, key), isTrue);
      expect(validatorCalls, 1);

      final key2 = await _pumpForm(
        tester,
        SDGADatePickerFormField(
          key: UniqueKey(),
          firstDate: _first,
          lastDate: _last,
          validateRange: SDGADateRangeCheck.both,
        ),
      );
      expect(await _validate(tester, key2), isTrue);
    });

    testWidgets('a day the predicate rejects fails', (tester) async {
      final key = await _pumpForm(
        tester,
        SDGADatePickerFormField(
          // A Saturday.
          initialDate: DateTime(2025, 1, 4),
          firstDate: _first,
          lastDate: _last,
          selectableDayPredicate: (DateTime d) =>
              d.weekday != DateTime.saturday,
          validateRange: SDGADateRangeCheck.both,
        ),
      );
      expect(await _validate(tester, key), isFalse);
      expect(
        find.text("This date can't be chosen. Choose another date."),
        findsOneWidget,
      );
    });

    testWidgets('a rejected day in Arabic, and errorInvalidText', (
      tester,
    ) async {
      final key = await _pumpForm(
        tester,
        SDGADatePickerFormField(
          initialDate: DateTime(2025, 1, 4),
          firstDate: _first,
          lastDate: _last,
          selectableDayPredicate: (DateTime d) =>
              d.weekday != DateTime.saturday,
          validateRange: SDGADateRangeCheck.both,
        ),
        locale: const Locale('ar'),
        textDirection: TextDirection.rtl,
      );
      expect(await _validate(tester, key), isFalse);
      expect(
        find.text('لا يمكن اختيار هذا التاريخ. اختر تاريخًا آخر.'),
        findsOneWidget,
      );

      final key2 = await _pumpForm(
        tester,
        SDGADatePickerFormField(
          key: UniqueKey(),
          initialDate: DateTime(2025, 1, 4),
          firstDate: _first,
          lastDate: _last,
          selectableDayPredicate: (DateTime d) =>
              d.weekday != DateTime.saturday,
          validateRange: SDGADateRangeCheck.both,
          errorInvalidText: 'Not on Saturdays',
        ),
      );
      expect(await _validate(tester, key2), isFalse);
      expect(find.text('Not on Saturdays'), findsOneWidget);
    });

    testWidgets('autovalidate and a parent value use the check', (
      tester,
    ) async {
      Widget field(DateTime value) => SDGADatePickerFormField(
        value: value,
        firstDate: _first,
        lastDate: _last,
        validateRange: SDGADateRangeCheck.both,
        autovalidateMode: AutovalidateMode.always,
      );
      await pumpSDGA(tester, field(DateTime(2025)));
      expect(find.textContaining('Choose a date between'), findsNothing);
      await pumpSDGA(tester, field(DateTime(2031)));
      await tester.pump();
      expect(
        find.text('Choose a date between 01/01/2020 and 31/12/2026.'),
        findsOneWidget,
      );
    });

    testWidgets('isValid uses the check', (tester) async {
      final fieldKey = GlobalKey<FormFieldState<DateTime>>();
      await pumpSDGA(
        tester,
        SDGADatePickerFormField(
          key: fieldKey,
          initialDate: DateTime(2031),
          firstDate: _first,
          lastDate: _last,
          validateRange: SDGADateRangeCheck.both,
        ),
      );
      expect(fieldKey.currentState!.isValid, isFalse);
      fieldKey.currentState!.didChange(DateTime(2025, 6, 1));
      expect(fieldKey.currentState!.isValid, isTrue);
    });

    group('one end', () {
      for (final (
            SDGADateRangeCheck check,
            DateTime date,
            bool valid,
            String? text,
          )
          in [
            (
              SDGADateRangeCheck.first,
              DateTime(2019, 12, 31),
              false,
              'Choose a date on or after 01/01/2020.',
            ),
            (SDGADateRangeCheck.first, DateTime(2027), true, null),
            (
              SDGADateRangeCheck.last,
              DateTime(2027),
              false,
              'Choose a date on or before 31/12/2026.',
            ),
            (SDGADateRangeCheck.last, DateTime(2019, 12, 31), true, null),
          ]) {
        testWidgets('${check.name}: $date is ${valid ? 'valid' : 'invalid'}', (
          tester,
        ) async {
          var validatorCalls = 0;
          final key = await _pumpForm(
            tester,
            SDGADatePickerFormField(
              initialDate: date,
              firstDate: _first,
              lastDate: _last,
              validateRange: check,
              validator: (DateTime? d) {
                validatorCalls++;
                return null;
              },
            ),
          );
          expect(await _validate(tester, key), valid);
          expect(validatorCalls, valid ? 1 : 0);
          if (text != null) expect(find.text(text), findsOneWidget);
        });
      }

      testWidgets('last in Arabic', (tester) async {
        final key = await _pumpForm(
          tester,
          SDGADatePickerFormField(
            initialDate: DateTime(2030),
            firstDate: _first,
            lastDate: _last,
            validateRange: SDGADateRangeCheck.last,
          ),
          locale: const Locale('ar'),
          textDirection: TextDirection.rtl,
        );
        expect(await _validate(tester, key), isFalse);
        final String last = const SDGAGregorianCalendarDelegate()
            .formatCompactDate(
              _last,
              MaterialLocalizations.of(tester.element(find.byType(Form))),
            );
        expect(find.text('اختر تاريخًا في $last أو قبله.'), findsOneWidget);
      });

      testWidgets('Hijri last: before firstDate passes, after lastDate fails', (
        tester,
      ) async {
        Widget field(HijriDateTime date) => SDGADatePickerFormField.hijri(
          key: UniqueKey(),
          initialDate: date,
          firstDate: HijriDateTime.fromHijri(1440),
          lastDate: HijriDateTime.fromHijri(1450, 12, 1),
          useArabicNumerals: true,
          validateRange: SDGADateRangeCheck.last,
        );
        final ar = const Locale('ar');
        var key = await _pumpForm(
          tester,
          field(HijriDateTime.fromHijri(1439, 12, 29)),
          locale: ar,
          textDirection: TextDirection.rtl,
        );
        expect(await _validate(tester, key), isTrue);
        key = await _pumpForm(
          tester,
          field(HijriDateTime.fromHijri(1451)),
          locale: ar,
          textDirection: TextDirection.rtl,
        );
        expect(await _validate(tester, key), isFalse);
        expect(
          find.text('اختر تاريخًا في ٠١/١٢/١٤٥٠ أو قبله.'),
          findsOneWidget,
        );
      });

      testWidgets('Hijri first in English', (tester) async {
        final key = await _pumpForm(
          tester,
          SDGADatePickerFormField.hijri(
            initialDate: HijriDateTime.fromHijri(1439, 12, 29),
            firstDate: HijriDateTime.fromHijri(1440),
            lastDate: HijriDateTime.fromHijri(1450, 12, 1),
            locale: 'en',
            validateRange: SDGADateRangeCheck.first,
          ),
        );
        expect(await _validate(tester, key), isFalse);
        expect(
          find.text('Choose a date on or after 01/01/1440.'),
          findsOneWidget,
        );
      });

      testWidgets('the predicate still applies under last', (tester) async {
        final key = await _pumpForm(
          tester,
          SDGADatePickerFormField(
            // A Saturday, and before firstDate, which last does not check.
            initialDate: DateTime(2019, 1, 5),
            firstDate: _first,
            lastDate: _last,
            selectableDayPredicate: (DateTime d) =>
                d.weekday != DateTime.saturday,
            validateRange: SDGADateRangeCheck.last,
          ),
        );
        expect(await _validate(tester, key), isFalse);
        expect(
          find.text("This date can't be chosen. Choose another date."),
          findsOneWidget,
        );
      });
    });
  });

  testWidgets('one widget placed twice keeps checking after one is removed', (
    tester,
  ) async {
    final field = SDGADatePickerFormField(
      value: DateTime(2030),
      firstDate: _first,
      lastDate: _last,
      validateRange: SDGADateRangeCheck.both,
    );
    Future<GlobalKey<FormState>> pump(bool both) =>
        _pumpForm(tester, Column(children: [field, if (both) field]));
    expect(await _validate(tester, await pump(true)), isFalse);
    expect(await _validate(tester, await pump(false)), isFalse);
  });
}
