import 'package:flutter/foundation.dart';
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

/// Every widget with a default text from [SDGALocalizations].
Widget _widgets() => Column(
  children: [
    const SDGANumberInput(value: 1),
    const SDGARadialStepper(currentStepIndex: 1, stepCount: 4),
    SDGACarousel(
      height: 100,
      children: [for (var i = 0; i < 5; i++) SizedBox(key: ValueKey(i))],
    ),
    const SDGACarouselIndicator(count: 4, currentIndex: 1),
    SDGAFilterButton(onPressed: () {}),
    SizedBox(
      height: 400,
      child: SDGAFilterPanel(
        onApply: () {},
        onClear: () {},
        sections: [
          SDGAFilterSection<int>.checkboxes(
            title: 'Numbers',
            options: [
              for (var i = 0; i < 5; i++)
                SDGAFilterOption(value: i, label: 'Option $i'),
            ],
            values: const {},
            onChanged: (_) {},
            collapsedCount: 2,
          ),
        ],
      ),
    ),
    SDGAFileInput<String>.single(
      label: const Text('Upload'),
      onBrowseFile: () {},
    ),
  ],
);

/// Checks that every default text of [_widgets] comes from [l].
Future<void> _expectTexts(WidgetTester tester, SDGALocalizations l) async {
  expect(find.bySemanticsLabel(l.increaseButtonLabel), findsOneWidget);
  expect(find.bySemanticsLabel(l.decreaseButtonLabel), findsOneWidget);
  expect(find.text(l.stepCount(2, 4)), findsOneWidget);
  expect(
    find.bySemanticsLabel(RegExp('^${l.stepSemanticLabel(2, 4)}')),
    findsOneWidget,
  );
  // The slide area and the carousel's selected dot.
  expect(find.bySemanticsLabel(l.carouselSlideLabel(1, 5)), findsNWidgets(2));
  expect(find.bySemanticsLabel(l.carouselPageLabel(2, 4)), findsOneWidget);
  expect(find.text(l.filterButtonLabel), findsOneWidget);
  expect(find.text(l.filterApplyButtonLabel), findsOneWidget);
  expect(find.text(l.filterClearButtonLabel), findsOneWidget);
  expect(find.text(l.fileInputBrowseButtonLabel), findsOneWidget);

  expect(find.text(l.filterShowMoreLabel(3)), findsOneWidget);
  await tester.tap(find.text(l.filterShowMoreLabel(3)));
  await tester.pump();
  expect(find.text(l.filterShowLessLabel), findsOneWidget);
}

class _CustomLocalizations extends SDGALocalizationsEn {
  const _CustomLocalizations();

  @override
  String get increaseButtonLabel => 'More';

  @override
  String get filterApplyButtonLabel => 'Show results';

  @override
  String carouselSlideLabel(int slide, int count) => 'Picture $slide/$count';
}

class _CustomDelegate extends LocalizationsDelegate<SDGALocalizations> {
  const _CustomDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'en';

  @override
  Future<SDGALocalizations> load(Locale locale) =>
      SynchronousFuture<SDGALocalizations>(const _CustomLocalizations());

  @override
  bool shouldReload(_CustomDelegate old) => false;
}

void main() {
  group('built-in texts', () {
    test('English', () {
      const l = SDGALocalizationsEn();
      expect(l.increaseButtonLabel, 'Increase');
      expect(l.decreaseButtonLabel, 'Decrease');
      expect(l.stepCount(2, 4), '2 of 4');
      expect(l.stepSemanticLabel(2, 4), 'Step 2 of 4');
      expect(l.carouselSlideLabel(2, 5), 'Slide 2 of 5');
      expect(l.carouselPageLabel(2, 4), 'Page 2 of 4');
      expect(l.filterButtonLabel, 'Filter');
      expect(l.filterApplyButtonLabel, 'Apply');
      expect(l.filterClearButtonLabel, 'Clear');
      expect(l.filterShowMoreLabel(3), 'Show 3 more');
      expect(l.filterShowLessLabel, 'Show less');
      expect(l.fileInputBrowseButtonLabel, 'Browse Files');
      expect(l.fileInputReuploadButtonLabel, 'Upload again');
      expect(l.carouselPreviousButtonLabel, 'Previous page');
      expect(l.carouselNextButtonLabel, 'Next page');
      expect(l.dateRangeSemanticLabel('Jan 1', 'Jan 5'), 'Jan 1 to Jan 5');
      expect(l.filterPanelLabel, 'Filters');
    });

    test('Arabic, with Western digits', () {
      const l = SDGALocalizationsAr();
      expect(l.increaseButtonLabel, 'زيادة');
      expect(l.decreaseButtonLabel, 'إنقاص');
      expect(l.stepCount(2, 4), '2 من 4');
      expect(l.stepSemanticLabel(2, 4), 'الخطوة 2 من 4');
      expect(l.carouselSlideLabel(2, 5), 'الشريحة 2 من 5');
      expect(l.carouselPageLabel(2, 4), 'الصفحة 2 من 4');
      expect(l.filterButtonLabel, 'تصفية');
      expect(l.filterApplyButtonLabel, 'تطبيق');
      expect(l.filterClearButtonLabel, 'مسح');
      expect(l.filterShowMoreLabel(12), 'عرض المزيد (12)');
      expect(l.filterShowLessLabel, 'عرض أقل');
      expect(l.fileInputBrowseButtonLabel, 'تصفح الملفات');
      expect(l.fileInputReuploadButtonLabel, 'إعادة الرفع');
      expect(l.carouselPreviousButtonLabel, 'الصفحة السابقة');
      expect(l.carouselNextButtonLabel, 'الصفحة التالية');
      expect(
        l.dateRangeSemanticLabel('1 يناير', '5 يناير'),
        'من 1 يناير إلى 5 يناير',
      );
      expect(l.filterPanelLabel, 'عوامل التصفية');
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
      testWidgets('English $setup the delegate', (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, _widgets(), locale: _en, delegate: delegate);
        await _expectTexts(tester, const SDGALocalizationsEn());
        handle.dispose();
      });

      testWidgets('Arabic $setup the delegate', (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, _widgets(), locale: _ar, delegate: delegate);
        await _expectTexts(tester, const SDGALocalizationsAr());
        expect(find.text('Apply'), findsNothing);
        handle.dispose();
      });

      testWidgets('an unsupported locale falls back to English $setup the '
          'delegate', (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, _widgets(), locale: _fr, delegate: delegate);
        await _expectTexts(tester, const SDGALocalizationsEn());
        handle.dispose();
      });
    }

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

    testWidgets('an app-provided delegate overrides the texts', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        _widgets(),
        locale: _en,
        delegate: true,
        extra: const [_CustomDelegate()],
      );
      await _expectTexts(tester, const _CustomLocalizations());
      expect(find.bySemanticsLabel('More'), findsOneWidget);
      expect(find.bySemanticsLabel('Increase'), findsNothing);
      expect(find.text('Show results'), findsOneWidget);
      expect(find.bySemanticsLabel('Picture 1/5'), findsNWidgets(2));
      // Texts the override doesn't change stay English.
      expect(find.text('Clear'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('widget parameters still win over the localizations', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        Column(
          children: [
            const SDGANumberInput(value: 1, increaseButtonLabel: 'Up'),
            SDGARadialStepper(
              currentStepIndex: 0,
              stepCount: 2,
              stepCountFormatter: (context, step, count) => '$step/$count',
              semanticsLabel: 'First',
            ),
            SDGAFilterButton(label: const Text('Refine'), onPressed: () {}),
            SDGAFileInput<String>.single(
              label: const Text('Upload'),
              browseText: 'Pick',
            ),
          ],
        ),
        locale: _ar,
        delegate: true,
        extra: const [_CustomDelegate()],
      );
      expect(find.bySemanticsLabel('Up'), findsOneWidget);
      expect(find.text('1/2'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^First')), findsOneWidget);
      expect(find.text('Refine'), findsOneWidget);
      expect(find.text('Pick'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a panel without callbacks or labels has no footer', (
      tester,
    ) async {
      await _pump(
        tester,
        SDGAFilterPanel(
          applyLabel: const Text('Go'),
          sections: const [SizedBox(height: 20)],
        ),
        locale: _en,
      );
      expect(find.byType(SDGAButton), findsOneWidget);
      expect(find.text('Go'), findsOneWidget);
      expect(find.text('Clear'), findsNothing);

      await _pump(
        tester,
        const SDGAFilterPanel(sections: [SizedBox(height: 20)]),
        locale: _en,
      );
      expect(find.byType(SDGAButton), findsNothing);
    });
  });
}
