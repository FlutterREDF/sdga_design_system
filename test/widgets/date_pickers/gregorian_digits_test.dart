import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDatePickerMode;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

// Under an Arabic locale, flutter_localizations writes dates with Eastern
// Arabic digits. The SDGA Gregorian widgets write Western digits by default,
// like the Hijri ones, and Eastern digits when asked.

const _ar = Locale('ar');
const _arEG = Locale('ar', 'EG');
const _rlm = '‏';
final _date = DateTime(2026, 12, 18);
final _first = DateTime(2020);
final _last = DateTime(2030);
final _eastern = RegExp('[٠-٩]');
final _western = RegExp('[0-9]');

/// The texts with a digit in the tree: Text widgets and field text.
List<String> _digitTexts() => [
  for (final e in find.byType(Text).evaluate())
    if ((e.widget as Text).data case final String t
        when _eastern.hasMatch(t) || _western.hasMatch(t))
      t,
  for (final e in find.byType(EditableText).evaluate())
    if ((e.widget as EditableText).controller.text case final String t
        when _eastern.hasMatch(t) || _western.hasMatch(t))
      t,
];

void _expectWestern() {
  final texts = _digitTexts();
  expect(texts, isNotEmpty);
  expect(texts.where(_eastern.hasMatch), isEmpty, reason: '$texts');
}

void _expectEastern() {
  final texts = _digitTexts();
  expect(texts, isNotEmpty);
  expect(texts.where(_western.hasMatch), isEmpty, reason: '$texts');
}

Future<void> _pumpLocale(
  WidgetTester tester,
  Locale locale,
  Widget child,
) async {
  // sdgaApp's supportedLocales would resolve ar_EG to plain ar.
  await tester.pumpWidget(
    MaterialApp(
      theme: sdgaTheme(),
      locale: locale,
      supportedLocales: const [Locale('en'), _ar, _arEG],
      localizationsDelegates: kTestLocalizationsDelegates,
      home: Scaffold(body: child),
    ),
  );
  await tester.pump();
}

Future<void> _open(
  WidgetTester tester,
  void Function(BuildContext context) open, {
  Locale locale = _ar,
}) async {
  await pumpSDGA(
    tester,
    const SizedBox(),
    locale: locale,
    surfaceSize: const Size(800, 1000),
  );
  open(scaffoldContext(tester));
  await tester.pumpAndSettle();
}

void main() {
  group('SDGAGregorianCalendarDelegate', () {
    late MaterialLocalizations ar;
    late MaterialLocalizations arEG;
    late MaterialLocalizations en;

    setUpAll(() async {
      ar = await GlobalMaterialLocalizations.delegate.load(_ar);
      arEG = await GlobalMaterialLocalizations.delegate.load(_arEG);
      en = await GlobalMaterialLocalizations.delegate.load(const Locale('en'));
    });

    test('MaterialLocalizations writes Eastern digits under ar', () {
      // The reason the delegate exists: flutter_localizations' own date
      // symbols give ar Eastern digits, while its numbers stay Western.
      expect(ar.formatCompactDate(_date), '١٨$_rlm/١٢$_rlm/٢٠٢٦');
      expect(ar.formatDecimal(18), '18');
      expect(arEG.formatDecimal(18), '١٨');
    });

    test('writes Western digits by default', () {
      const delegate = SDGAGregorianCalendarDelegate();
      for (final l10n in [ar, arEG]) {
        expect(delegate.formatCompactDate(_date, l10n), '18/12/2026');
        expect(delegate.formatShortDate(_date, l10n), '18 ديسمبر 2026');
        expect(delegate.formatMediumDate(_date, l10n), 'الجمعة، 18 ديسمبر');
        expect(delegate.formatShortMonthDay(_date, l10n), '18 ديسمبر');
        expect(delegate.formatFullDate(_date, l10n), 'الجمعة، 18 ديسمبر 2026');
        expect(delegate.formatMonthYear(_date, l10n), 'ديسمبر 2026');
        expect(delegate.formatYear(2026, l10n), '2026');
        expect(delegate.formatDay(_date, l10n), '18');
      }
    });

    test('useArabicNumerals: true writes Eastern digits', () {
      const delegate = SDGAGregorianCalendarDelegate(useArabicNumerals: true);
      for (final l10n in [ar, arEG]) {
        expect(delegate.formatCompactDate(_date, l10n), '١٨/١٢/٢٠٢٦');
        expect(delegate.formatMonthYear(_date, l10n), 'ديسمبر ٢٠٢٦');
        expect(delegate.formatYear(2026, l10n), '٢٠٢٦');
        expect(delegate.formatDay(_date, l10n), '١٨');
      }
    });

    test('English: day-first compact date, other formats unchanged', () {
      const delegate = SDGAGregorianCalendarDelegate();
      const flutter = GregorianCalendarDelegate();
      expect(delegate.formatCompactDate(_date, en), '18/12/2026');
      expect(
        delegate.formatFullDate(_date, en),
        flutter.formatFullDate(_date, en),
      );
      expect(delegate.formatYear(2026, en), '2026');
    });

    test('parses Western, Eastern and Persian digits, with or without '
        'bidi marks', () {
      const delegate = SDGAGregorianCalendarDelegate();
      for (final input in [
        '18/12/2026',
        '18$_rlm/12$_rlm/2026',
        '١٨/١٢/٢٠٢٦',
        '١٨$_rlm/١٢$_rlm/٢٠٢٦',
        '۱۸/۱۲/۲۰۲۶',
      ]) {
        expect(delegate.parseCompactDate(input, ar), _date, reason: input);
      }
      expect(delegate.parseCompactDate('18/12/2026', en), _date);
      // Month first is rejected, even under English.
      expect(delegate.parseCompactDate('12/18/2026', en), isNull);
      expect(delegate.parseCompactDate('31/02/2026', ar), isNull);
      expect(delegate.parseCompactDate('18/12', ar), isNull);
      for (final input in ['x18y12z2026', '18/12/2026abc', '18 12 2026']) {
        expect(delegate.parseCompactDate(input, ar), isNull, reason: input);
      }
      expect(delegate.parseCompactDate(' 18 / 12 / 2026 ', ar), _date);
      expect(delegate.parseCompactDate('', ar), isNull);
      expect(delegate.parseCompactDate(null, ar), isNull);
    });

    test('resolve replaces only Flutter\'s own Gregorian delegate', () {
      expect(
        SDGAGregorianCalendarDelegate.resolve(
          const GregorianCalendarDelegate(),
        ),
        isA<SDGAGregorianCalendarDelegate>().having(
          (d) => d.useArabicNumerals,
          'useArabicNumerals',
          isFalse,
        ),
      );
      const eastern = SDGAGregorianCalendarDelegate(useArabicNumerals: true);
      expect(SDGAGregorianCalendarDelegate.resolve(eastern), same(eastern));
      const hijri = HijriCalendarDelegate();
      expect(SDGAGregorianCalendarDelegate.resolve(hijri), same(hijri));
    });
  });

  group('SDGADatePickerFormField', () {
    for (final locale in [_ar, _arEG]) {
      testWidgets('Western digits by default under $locale', (tester) async {
        await _pumpLocale(
          tester,
          locale,
          SDGADatePickerFormField(
            initialDate: _date,
            firstDate: _first,
            lastDate: _last,
          ),
        );
        expect(find.text('18/12/2026'), findsOneWidget);
      });
    }

    testWidgets('Flutter\'s GregorianCalendarDelegate gives Western digits', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        SDGADatePickerFormField(
          initialDate: _date,
          firstDate: _first,
          lastDate: _last,
          calendarDelegate: const GregorianCalendarDelegate(),
        ),
        locale: _ar,
      );
      expect(find.text('18/12/2026'), findsOneWidget);
    });

    testWidgets('useArabicNumerals: true gives Eastern digits', (tester) async {
      await pumpSDGA(
        tester,
        SDGADatePickerFormField(
          initialDate: _date,
          firstDate: _first,
          lastDate: _last,
          calendarDelegate: const SDGAGregorianCalendarDelegate(
            useArabicNumerals: true,
          ),
        ),
        locale: _ar,
      );
      expect(find.text('١٨/١٢/٢٠٢٦'), findsOneWidget);
    });

    testWidgets('formatDate wins', (tester) async {
      await pumpSDGA(
        tester,
        SDGADatePickerFormField(
          initialDate: _date,
          firstDate: _first,
          lastDate: _last,
          formatDate: (d) => 'day ${d.day}',
        ),
        locale: _ar,
      );
      expect(find.text('day 18'), findsOneWidget);
    });

    testWidgets('English is day first too', (tester) async {
      await pumpSDGA(
        tester,
        SDGADatePickerFormField(
          initialDate: _date,
          firstDate: _first,
          lastDate: _last,
        ),
        locale: const Locale('en'),
      );
      expect(find.text('18/12/2026'), findsOneWidget);
    });

    testWidgets('Hijri is unchanged', (tester) async {
      await pumpSDGA(
        tester,
        SDGADatePickerFormField.hijri(
          initialDate: HijriDateTime.fromHijri(1448, 6, 8),
          firstDate: HijriDateTime.fromHijri(1440, 1, 1),
          lastDate: HijriDateTime.fromHijri(1450, 1, 1),
        ),
        locale: _ar,
      );
      expect(find.text('08/06/1448'), findsOneWidget);
    });
  });

  group('SDGAInputDatePickerFormField', () {
    testWidgets('shows Western digits and reads them back', (tester) async {
      final formKey = GlobalKey<FormState>();
      DateTime? saved;
      await pumpSDGA(
        tester,
        Form(
          key: formKey,
          child: SDGAInputDatePickerFormField(
            initialDate: _date,
            firstDate: _first,
            lastDate: _last,
            onDateSaved: (d) => saved = d,
          ),
        ),
        locale: _ar,
      );
      expect(find.text('18/12/2026'), findsOneWidget);
      expect(formKey.currentState!.validate(), isTrue);

      for (final typed in ['3/1/2027', '٣/١/٢٠٢٧']) {
        await tester.enterText(find.byType(EditableText), typed);
        expect(formKey.currentState!.validate(), isTrue, reason: typed);
        formKey.currentState!.save();
        expect(saved, DateTime(2027, 1, 3), reason: typed);
      }
    });

    testWidgets('useArabicNumerals: true gives Eastern digits', (tester) async {
      await pumpSDGA(
        tester,
        SDGAInputDatePickerFormField(
          initialDate: _date,
          firstDate: _first,
          lastDate: _last,
          calendarDelegate: const SDGAGregorianCalendarDelegate(
            useArabicNumerals: true,
          ),
        ),
        locale: _ar,
      );
      expect(find.text('١٨/١٢/٢٠٢٦'), findsOneWidget);
    });
  });

  group('showSDGADatePicker', () {
    for (final eastern in [false, true]) {
      testWidgets('header, grid, year list and input, '
          'useArabicNumerals: $eastern', (tester) async {
        await _open(
          tester,
          (context) => showSDGADatePicker(
            context: context,
            initialDate: _date,
            firstDate: _first,
            lastDate: _last,
            calendarDelegate: SDGAGregorianCalendarDelegate(
              useArabicNumerals: eastern,
            ),
          ),
        );
        expect(
          find.text(eastern ? 'الجمعة، ١٨ ديسمبر' : 'الجمعة، 18 ديسمبر'),
          findsOneWidget,
        );
        expect(find.text(eastern ? '٢٥' : '25'), findsOneWidget);
        eastern ? _expectEastern() : _expectWestern();

        // The year list.
        await tester.tap(find.text(eastern ? 'ديسمبر ٢٠٢٦' : 'ديسمبر 2026'));
        await tester.pumpAndSettle();
        expect(find.text(eastern ? '٢٠٢٤' : '2024'), findsOneWidget);
        eastern ? _expectEastern() : _expectWestern();
      });
    }

    testWidgets('Western digits by default, input mode too', (tester) async {
      await _open(
        tester,
        (context) => showSDGADatePicker(
          context: context,
          initialDate: _date,
          firstDate: _first,
          lastDate: _last,
          initialEntryMode: DatePickerEntryMode.input,
        ),
      );
      expect(find.text('18/12/2026'), findsOneWidget);
      _expectWestern();
    });

    testWidgets('English is unchanged', (tester) async {
      await _open(
        tester,
        (context) => showSDGADatePicker(
          context: context,
          initialDate: _date,
          firstDate: _first,
          lastDate: _last,
        ),
        locale: const Locale('en'),
      );
      expect(find.text('Fri, Dec 18'), findsOneWidget);
    });
  });

  group('showSDGADateRangePicker', () {
    final range = DateTimeRange(
      start: _date,
      end: _date.add(const Duration(days: 3)),
    );

    for (final eastern in [false, true]) {
      for (final mode in [
        DatePickerEntryMode.calendar,
        DatePickerEntryMode.input,
      ]) {
        testWidgets('${mode.name}, useArabicNumerals: $eastern', (
          tester,
        ) async {
          await _open(
            tester,
            (context) => showSDGADateRangePicker(
              context: context,
              initialDateRange: range,
              firstDate: _first,
              lastDate: _last,
              initialEntryMode: mode,
              calendarDelegate: SDGAGregorianCalendarDelegate(
                useArabicNumerals: eastern,
              ),
            ),
          );
          eastern ? _expectEastern() : _expectWestern();
        });
      }
    }

    testWidgets('Western digits by default', (tester) async {
      await _open(
        tester,
        (context) => showSDGADateRangePicker(
          context: context,
          initialDateRange: range,
          firstDate: _first,
          lastDate: _last,
          initialEntryMode: DatePickerEntryMode.input,
        ),
      );
      expect(find.text('21/12/2026'), findsOneWidget);
      _expectWestern();
    });
  });

  group('SDGACalendarDatePicker and SDGAYearPicker', () {
    for (final eastern in [false, true]) {
      testWidgets('calendar, useArabicNumerals: $eastern', (tester) async {
        await pumpSDGA(
          tester,
          SDGACalendarDatePicker(
            initialDate: _date,
            firstDate: _first,
            lastDate: _last,
            onDateChanged: (_) {},
            calendarDelegate: SDGAGregorianCalendarDelegate(
              useArabicNumerals: eastern,
            ),
          ),
          locale: _ar,
        );
        expect(find.text(eastern ? 'ديسمبر ٢٠٢٦' : 'ديسمبر 2026'), findsOne);
        eastern ? _expectEastern() : _expectWestern();
      });

      testWidgets('year picker, useArabicNumerals: $eastern', (tester) async {
        await pumpSDGA(
          tester,
          SizedBox(
            height: 400,
            child: SDGAYearPicker(
              firstDate: _first,
              lastDate: _last,
              selectedDate: _date,
              onChanged: (_) {},
              calendarDelegate: SDGAGregorianCalendarDelegate(
                useArabicNumerals: eastern,
              ),
            ),
          ),
          locale: _ar,
        );
        expect(find.text(eastern ? '٢٠٢٦' : '2026'), findsOneWidget);
        eastern ? _expectEastern() : _expectWestern();
      });
    }

    testWidgets('year picker defaults to Western digits', (tester) async {
      await pumpSDGA(
        tester,
        SizedBox(
          height: 400,
          child: SDGAYearPicker(
            firstDate: _first,
            lastDate: _last,
            selectedDate: _date,
            onChanged: (_) {},
          ),
        ),
        locale: _ar,
      );
      expect(find.text('2026'), findsOneWidget);
    });
  });

  group('Cupertino pickers', () {
    for (final mode in CupertinoDatePickerMode.values) {
      for (final eastern in [false, true]) {
        testWidgets('SDGACupertinoDatePicker ${mode.name}, '
            'useArabicNumerals: $eastern', (tester) async {
          await pumpSDGA(
            tester,
            SizedBox(
              height: 300,
              child: SDGACupertinoDatePicker(
                mode: mode,
                initialDateTime: _date.add(
                  const Duration(hours: 9, minutes: 5),
                ),
                useArabicNumerals: eastern,
                onDateTimeChanged: (_) {},
              ),
            ),
            locale: _ar,
          );
          eastern ? _expectEastern() : _expectWestern();
        });
      }
    }

    for (final eastern in [false, true]) {
      testWidgets('SDGACupertinoTimerPicker, useArabicNumerals: $eastern', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          SizedBox(
            height: 300,
            child: SDGACupertinoTimerPicker(
              initialTimerDuration: const Duration(hours: 1, minutes: 5),
              useArabicNumerals: eastern,
              onTimerDurationChanged: (_) {},
            ),
          ),
          locale: _ar,
        );
        eastern ? _expectEastern() : _expectWestern();
      });
    }

    testWidgets('SDGACupertinoDatePicker in English is unchanged', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        SizedBox(
          height: 300,
          child: SDGACupertinoDatePicker(
            mode: CupertinoDatePickerMode.date,
            initialDateTime: _date,
            onDateTimeChanged: (_) {},
          ),
        ),
        locale: const Locale('en'),
      );
      expect(find.text('2026'), findsOneWidget);
      expect(find.text('December'), findsOneWidget);
    });
  });

  testWidgets('SDGAFilterSection date fields use Western digits', (
    tester,
  ) async {
    await pumpSDGA(
      tester,
      ListView(
        children: [
          SDGAFilterSection.date(
            title: 'Date',
            value: _date,
            onChanged: (_) {},
            firstDate: _first,
            lastDate: _last,
          ),
          SDGAFilterSection.dateRange(
            title: 'Range',
            value: DateTimeRange(
              start: _date,
              end: _date.add(const Duration(days: 3)),
            ),
            onChanged: (_) {},
            firstDate: _first,
            lastDate: _last,
          ),
        ],
      ),
      locale: _ar,
    );
    expect(find.text('18/12/2026'), findsOneWidget);
    expect(find.text('18/12/2026 – 21/12/2026'), findsOneWidget);
  });
}
