import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../helpers/helpers.dart';

const _en = Locale('en');
const _ar = Locale('ar');
const _fr = Locale('fr');

/// Pumps [child] in a `MaterialApp` for [locale], with or without
/// [SDGALocalizations.delegate], after any [extra] delegates.
Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  required Locale locale,
  bool delegate = false,
  List<LocalizationsDelegate<dynamic>> extra = const [],
}) async {
  setSurfaceSize(tester, const Size(800, 2000));
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: sdgaTheme(),
      locale: locale,
      supportedLocales: const [_en, _ar, _fr],
      localizationsDelegates: [
        ...extra,
        if (delegate) SDGALocalizations.delegate,
        ...kTestLocalizationsDelegates,
      ],
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
  await tester.pump();
}

void main() {
  group('built-in texts', () {
    test('English', () {
      const l = SDGALocalizationsEn();
      expect(l.dateRangeSemanticLabel('Jan 1', 'Jan 5'), 'Jan 1 to Jan 5');
    });

    test('Arabic, with Western digits', () {
      const l = SDGALocalizationsAr();
      expect(
        l.dateRangeSemanticLabel('1 يناير', '5 يناير'),
        'من 1 يناير إلى 5 يناير',
      );
    });

    test('forLocale picks Arabic for Arabic only', () {
      expect(SDGALocalizations.forLocale(_ar), isA<SDGALocalizationsAr>());
      expect(
        SDGALocalizations.forLocale(const Locale('ar', 'SA')),
        isA<SDGALocalizationsAr>(),
      );
      expect(SDGALocalizations.forLocale(_en), isA<SDGALocalizationsEn>());
      expect(SDGALocalizations.forLocale(_fr), isA<SDGALocalizationsEn>());
      expect(SDGALocalizations.forLocale(null), isA<SDGALocalizationsEn>());
    });

    test('the delegate loads Arabic for Arabic, English otherwise', () async {
      const delegate = SDGALocalizations.delegate;
      expect(delegate.isSupported(_en), isTrue);
      expect(delegate.isSupported(const Locale('ar', 'SA')), isTrue);
      // Every locale, so apps with more languages get no warning.
      expect(delegate.isSupported(_fr), isTrue);
      expect(await delegate.load(_ar), isA<SDGALocalizationsAr>());
      expect(await delegate.load(_en), isA<SDGALocalizationsEn>());
      expect(await delegate.load(_fr), isA<SDGALocalizationsEn>());
      expect(SDGALocalizations.supportedLocales, [_en, _ar]);
    });
  });

  group('of', () {
    testWidgets('works without a Localizations ancestor', (tester) async {
      late SDGALocalizations l;
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            l = SDGALocalizations.of(context);
            return const SizedBox();
          },
        ),
      );
      expect(l, isA<SDGALocalizationsEn>());
    });

    for (final delegate in [false, true]) {
      final String setup = delegate ? 'with' : 'without';
      testWidgets('uses the locale $setup the delegate', (tester) async {
        for (final (locale, type) in [
          (_en, SDGALocalizationsEn),
          (_ar, SDGALocalizationsAr),
          (_fr, SDGALocalizationsEn),
        ]) {
          await _pump(
            tester,
            const SizedBox(),
            locale: locale,
            delegate: delegate,
          );
          final context = tester.element(find.byType(SizedBox).last);
          expect(SDGALocalizations.of(context).runtimeType, type);
          expect(
            Localizations.of<SDGALocalizations>(context, SDGALocalizations),
            delegate ? isNotNull : isNull,
          );
        }
      });
    }
  });

  group('widget defaults', () {
    for (final delegate in [false, true]) {
      final String setup = delegate ? 'with' : 'without';
      for (final (locale, l) in [
        (_en, const SDGALocalizationsEn() as SDGALocalizations),
        (_ar, const SDGALocalizationsAr()),
      ]) {
        testWidgets('date range picker header (${locale.languageCode}, $setup '
            'the delegate)', (tester) async {
          final handle = tester.ensureSemantics();
          // This year, so the header leaves the years out.
          final int year = DateTime.now().year;
          final start = DateTime(year, 1, 10);
          final end = DateTime(year, 1, 12);
          Future<void> pumpDialog(DatePickerEntryMode mode) => _pump(
            tester,
            SizedBox(
              height: 800,
              child: SDGADateRangePickerDialog(
                key: ValueKey(mode),
                firstDate: DateTime(year),
                lastDate: DateTime(year, 12, 31),
                currentDate: DateTime(year, 1, 1),
                initialDateRange: DateTimeRange(start: start, end: end),
                initialEntryMode: mode,
              ),
            ),
            locale: locale,
            delegate: delegate,
          );

          await pumpDialog(DatePickerEntryMode.calendar);
          final context = tester.element(
            find.byType(SDGADateRangePickerDialog),
          );
          final m = MaterialLocalizations.of(context);
          final String help = m.dateRangePickerHelpText;
          // The calendar header shows the short month and day this year.
          expect(
            find.bySemanticsLabel(
              '$help ${l.dateRangeSemanticLabel(m.formatShortMonthDay(start), m.formatShortMonthDay(end))}',
            ),
            findsOneWidget,
          );
          if (locale == _ar) {
            expect(find.bySemanticsLabel(RegExp(' to ')), findsNothing);
          }

          // The input mode's header (merged with the help text) announces
          // the medium dates.
          await pumpDialog(DatePickerEntryMode.input);
          expect(
            find.bySemanticsLabel(
              RegExp(
                RegExp.escape(
                  l.dateRangeSemanticLabel(
                    m.formatMediumDate(start),
                    m.formatMediumDate(end),
                  ),
                ),
              ),
            ),
            findsOneWidget,
          );
          handle.dispose();
        });
      }
    }
  });
}
