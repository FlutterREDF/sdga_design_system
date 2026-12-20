import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

// The SDGA Gregorian compact date is dd/MM/yyyy, day first and zero-padded,
// in every locale, like the Hijri one.

const _en = Locale('en');
const _ar = Locale('ar');
const _arEG = Locale('ar', 'EG');
const _rlm = '‏';
const _western = SDGAGregorianCalendarDelegate();
const _eastern = SDGAGregorianCalendarDelegate(useArabicNumerals: true);

/// The left edges of the first [first] and the last [last] characters of
/// [text], laid out right to left.
(double, double) _rtlEdges(String text, {int first = 2, int last = 4}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: const TextStyle(fontSize: 10)),
    textDirection: TextDirection.rtl,
  )..layout();
  double leftOf(int start, int end) => painter
      .getBoxesForSelection(TextSelection(baseOffset: start, extentOffset: end))
      .map((box) => box.left)
      .reduce((a, b) => a < b ? a : b);
  final edges = (leftOf(0, first), leftOf(text.length - last, text.length));
  painter.dispose();
  return edges;
}

void main() {
  late MaterialLocalizations en;
  late MaterialLocalizations ar;
  late MaterialLocalizations arEG;

  setUpAll(() async {
    en = await GlobalMaterialLocalizations.delegate.load(_en);
    ar = await GlobalMaterialLocalizations.delegate.load(_ar);
    arEG = await GlobalMaterialLocalizations.delegate.load(_arEG);
  });

  group('formatCompactDate', () {
    test('dd/MM/yyyy, zero-padded, in every locale', () {
      final date = DateTime(1990, 5, 4);
      for (final l10n in [en, ar, arEG]) {
        expect(_western.formatCompactDate(date, l10n), '04/05/1990');
        expect(_eastern.formatCompactDate(date, l10n), '٠٤/٠٥/١٩٩٠');
        expect(
          _western.formatCompactDate(DateTime(2026, 12, 18), l10n),
          '18/12/2026',
        );
      }
      expect(_western.formatCompactDate(DateTime(987, 1, 2), en), '02/01/0987');
    });

    test('no bidi marks, like the Hijri compact date', () {
      final date = DateTime(1990, 5, 14);
      for (final l10n in [en, ar, arEG]) {
        expect(_western.formatCompactDate(date, l10n), isNot(contains(_rlm)));
        expect(_eastern.formatCompactDate(date, l10n), isNot(contains(_rlm)));
      }
      final hijri = HijriDateTime.fromHijri(1446, 9, 15);
      expect(
        const HijriCalendarDelegate(locale: 'ar').formatCompactDate(hijri, ar),
        '15/09/1446',
      );
    });

    test('drawn in the same order as the Hijri date under RTL', () {
      final hijriText = const HijriCalendarDelegate(locale: 'ar')
          .formatCompactDate(HijriDateTime.fromHijri(1446, 9, 15), ar);
      for (final delegate in [_western, _eastern]) {
        final text = delegate.formatCompactDate(DateTime(1990, 5, 14), ar);
        final (day, year) = _rtlEdges(text);
        final (hijriDay, hijriYear) = _rtlEdges(hijriText);
        // One left-to-right run: the day on the left, as in the Hijri field.
        expect(day < year, isTrue, reason: text);
        expect(hijriDay < hijriYear, isTrue);
      }
      // The locale's own text, with right-to-left marks, puts the day on
      // the right instead.
      final (day, year) = _rtlEdges(
        ar.formatCompactDate(DateTime(1990, 5, 14)),
      );
      expect(day > year, isTrue);
    });

    test('other formats still follow the locale', () {
      final date = DateTime(2026, 12, 18);
      expect(_western.formatMediumDate(date, en), 'Fri, Dec 18');
      expect(_western.formatShortDate(date, en), 'Dec 18, 2026');
      expect(_western.formatMonthYear(date, en), 'December 2026');
      expect(_western.formatShortDate(date, ar), '18 ديسمبر 2026');
    });
  });

  group('parseCompactDate', () {
    test('round-trips every day of a year in en and ar', () {
      for (final l10n in [en, ar, arEG]) {
        for (final delegate in [_western, _eastern]) {
          for (
            var date = DateTime(2024, 1, 1);
            date.year == 2024;
            date = DateTime(date.year, date.month, date.day + 1)
          ) {
            final text = delegate.formatCompactDate(date, l10n);
            expect(delegate.parseCompactDate(text, l10n), date, reason: text);
          }
        }
      }
    });

    test('reads day-first text in every locale', () {
      final date = DateTime(1990, 5, 14);
      for (final l10n in [en, ar, arEG]) {
        for (final input in [
          '14/05/1990',
          '14/5/1990',
          '14-05-1990',
          '14.05.1990',
          ' 14 / 05 / 1990 ',
          '١٤/٠٥/١٩٩٠',
          '۱۴/۰۵/۱۹۹۰',
          '14$_rlm/5$_rlm/1990',
          '١٤$_rlm/٥$_rlm/١٩٩٠',
        ]) {
          expect(_western.parseCompactDate(input, l10n), date, reason: input);
        }
      }
      // What flutter_localizations writes under Arabic reads back too.
      expect(_western.parseCompactDate(ar.formatCompactDate(date), ar), date);
      // 01/02 is 1 February, not 2 January.
      expect(_western.parseCompactDate('01/02/2026', en), DateTime(2026, 2));
    });

    test('rejects month-first and impossible dates', () {
      for (final l10n in [en, ar]) {
        // Month first: 14 is not a month.
        expect(_western.parseCompactDate('5/14/1990', l10n), isNull);
        expect(_western.parseCompactDate('05/14/1990', l10n), isNull);
        expect(_western.parseCompactDate('12/31/2026', l10n), isNull);
        expect(_western.parseCompactDate('31/04/2026', l10n), isNull);
        expect(_western.parseCompactDate('29/02/2025', l10n), isNull);
        expect(_western.parseCompactDate('0/1/2026', l10n), isNull);
        expect(_western.parseCompactDate('1/1/0', l10n), isNull);
        expect(_western.parseCompactDate('1990/05/14', l10n), isNull);
        expect(_western.parseCompactDate('14/05', l10n), isNull);
        expect(_western.parseCompactDate('14/05/1990x', l10n), isNull);
      }
      expect(
        _western.parseCompactDate('29/02/2024', en),
        DateTime(2024, 2, 29),
      );
    });
  });

  group('hints', () {
    test('dateHelpText is dd/mm/yyyy in every locale', () {
      for (final l10n in [en, ar, arEG]) {
        expect(_western.dateHelpText(l10n), 'dd/mm/yyyy');
        expect(_eastern.dateHelpText(l10n), 'dd/mm/yyyy');
      }
    });

    for (final locale in [_en, _ar]) {
      testWidgets('SDGAInputDatePickerFormField hint under $locale', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          SDGAInputDatePickerFormField(
            firstDate: DateTime(1900),
            lastDate: DateTime(2030),
          ),
          locale: locale,
        );
        expect(find.text('dd/mm/yyyy'), findsOneWidget);
      });

      testWidgets('Flutter\'s GregorianCalendarDelegate gets the hint too '
          'under $locale', (tester) async {
        await pumpSDGA(
          tester,
          SDGAInputDatePickerFormField(
            firstDate: DateTime(1900),
            lastDate: DateTime(2030),
            calendarDelegate: const GregorianCalendarDelegate(),
          ),
          locale: locale,
        );
        expect(find.text('dd/mm/yyyy'), findsOneWidget);
      });

      testWidgets('range picker input hints under $locale', (tester) async {
        await pumpSDGA(
          tester,
          const SizedBox(),
          locale: locale,
          surfaceSize: const Size(800, 1000),
        );
        showSDGADateRangePicker(
          context: scaffoldContext(tester),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          initialEntryMode: DatePickerEntryMode.input,
        );
        await tester.pumpAndSettle();
        expect(find.text('dd/mm/yyyy'), findsNWidgets(2));
      });

      testWidgets('filter section date hints under $locale', (tester) async {
        await pumpSDGA(
          tester,
          SingleChildScrollView(
            child: Column(
              children: [
                SDGAFilterSection.date(
                  title: 'Date',
                  value: null,
                  onChanged: (_) {},
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                ),
                SDGAFilterSection.dateRange(
                  title: 'Range',
                  value: null,
                  onChanged: (_) {},
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                ),
              ],
            ),
          ),
          locale: locale,
        );
        expect(find.text('dd/mm/yyyy'), findsNWidgets(2));
      });
    }
  });

  group('typing under English', () {
    testWidgets('SDGAInputDatePickerFormField reads 14/05/1990', (
      tester,
    ) async {
      final formKey = GlobalKey<FormState>();
      DateTime? saved;
      await pumpSDGA(
        tester,
        Form(
          key: formKey,
          child: SDGAInputDatePickerFormField(
            firstDate: DateTime(1900),
            lastDate: DateTime(2030),
            onDateSaved: (d) => saved = d,
          ),
        ),
        locale: _en,
      );
      await tester.enterText(find.byType(EditableText), '14/05/1990');
      expect(formKey.currentState!.validate(), isTrue);
      formKey.currentState!.save();
      expect(saved, DateTime(1990, 5, 14));

      await tester.enterText(find.byType(EditableText), '5/14/1990');
      expect(formKey.currentState!.validate(), isFalse);
    });

    testWidgets('the date picker dialog input mode reads 14/05/1990', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        const SizedBox(),
        locale: _en,
        surfaceSize: const Size(800, 1000),
      );
      DateTime? picked;
      showSDGADatePicker(
        context: scaffoldContext(tester),
        initialDate: DateTime(2000, 1, 2),
        firstDate: DateTime(1900),
        lastDate: DateTime(2030),
        initialEntryMode: DatePickerEntryMode.input,
      ).then((d) => picked = d);
      await tester.pumpAndSettle();
      expect(find.text('02/01/2000'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), '14/05/1990');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(picked, DateTime(1990, 5, 14));
    });

    testWidgets('the range picker input mode reads day-first dates', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        const SizedBox(),
        locale: _en,
        surfaceSize: const Size(800, 1000),
      );
      DateTimeRange? picked;
      showSDGADateRangePicker(
        context: scaffoldContext(tester),
        initialDateRange: DateTimeRange(
          start: DateTime(2026, 1, 2),
          end: DateTime(2026, 1, 5),
        ),
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
        initialEntryMode: DatePickerEntryMode.input,
      ).then((r) => picked = r);
      await tester.pumpAndSettle();
      expect(find.text('02/01/2026'), findsOneWidget);
      expect(find.text('05/01/2026'), findsOneWidget);
      await tester.enterText(find.byType(EditableText).first, '14/05/2026');
      await tester.enterText(find.byType(EditableText).last, '20/05/2026');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(
        picked,
        DateTimeRange(start: DateTime(2026, 5, 14), end: DateTime(2026, 5, 20)),
      );
    });
  });
}
