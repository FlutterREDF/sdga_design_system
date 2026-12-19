import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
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

/// A translation written against 1.4.0: it implements only the members
/// that 1.4.0 had, so every newer member falls back to its English default.
class _Pre15Localizations extends SDGALocalizations {
  const _Pre15Localizations();

  @override
  String get increaseButtonLabel => 'Plus';
  @override
  String get decreaseButtonLabel => 'Moins';
  @override
  String stepCount(int step, int stepCount) => '$step sur $stepCount';
  @override
  String stepSemanticLabel(int step, int stepCount) =>
      'Étape $step sur $stepCount';
  @override
  String carouselSlideLabel(int slide, int count) => 'Diapo $slide/$count';
  @override
  String carouselPageLabel(int page, int count) => 'Page $page/$count';
  @override
  String get carouselPreviousButtonLabel => 'Précédent';
  @override
  String get carouselNextButtonLabel => 'Suivant';
  @override
  String dateRangeSemanticLabel(String start, String end) => '$start – $end';
  @override
  String get filterPanelLabel => 'Filtres';
  @override
  String get filterButtonLabel => 'Filtrer';
  @override
  String get filterApplyButtonLabel => 'Appliquer';
  @override
  String get filterClearButtonLabel => 'Effacer';
  @override
  String filterShowMoreLabel(int hiddenCount) => '$hiddenCount de plus';
  @override
  String get filterShowLessLabel => 'Moins';
  @override
  String get fileInputBrowseButtonLabel => 'Parcourir';
  @override
  String get fileInputReuploadButtonLabel => 'Renvoyer';
}

/// A translation written against 1.5.0: it implements the abstract members
/// and overrides some of the texts 1.5.0 added, so the date field errors
/// added in 2.0.0 fall back to their English defaults.
class _Pre16Localizations extends _Pre15Localizations {
  const _Pre16Localizations();

  @override
  String get otpInputLabel => 'Code de vérification';
  @override
  String get ratingSheetTitle => 'Évaluez le service';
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
      expect(l.otpInputLabel, 'Verification code');
      expect(l.otpInputDigitCount(6), '6 digits');
      expect(l.otpInputDigitCount(1), '1 digit');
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
      expect(l.otpInputLabel, 'رمز التحقق');
      expect(l.otpInputDigitCount(6), '6 أرقام');
      expect(l.otpInputDigitCount(2), 'رقمان');
      expect(l.otpInputDigitCount(12), '12 رقمًا');
      expect(l.carouselPreviousButtonLabel, 'الصفحة السابقة');
      expect(l.carouselNextButtonLabel, 'الصفحة التالية');
      expect(
        l.dateRangeSemanticLabel('1 يناير', '5 يناير'),
        'من 1 يناير إلى 5 يناير',
      );
      expect(l.filterPanelLabel, 'عوامل التصفية');
    });

    test('English amounts, singular by absolute value', () {
      const l = SDGALocalizationsEn();
      expect(l.amountSemanticLabel('1', 1), '1 Saudi riyal');
      expect(l.amountSemanticLabel('-1', -1), '-1 Saudi riyal');
      expect(l.amountSemanticLabel('0', 0), '0 Saudi riyals');
      expect(l.amountSemanticLabel('2', 2), '2 Saudi riyals');
      expect(l.amountSemanticLabel('1.50', 1.5), '1.50 Saudi riyals');
      expect(l.amountSemanticLabel('3,000', 3000), '3,000 Saudi riyals');
    });

    test('Arabic amounts use the plural forms', () {
      const l = SDGALocalizationsAr();
      String label(num amount) =>
          l.amountSemanticLabel(SDGAAmount.format(amount), amount);
      expect(label(0), '0 ريال سعودي');
      expect(label(1), 'ريال سعودي واحد');
      expect(label(2), 'ريالان سعوديان');
      expect(label(3), '3 ريالات سعودية');
      expect(label(10), '10 ريالات سعودية');
      expect(label(11), '11 ريالًا سعوديًا');
      expect(label(99), '99 ريالًا سعوديًا');
      expect(label(100), '100 ريال سعودي');
      expect(label(101), '101 ريال سعودي');
      expect(label(103), '103 ريالات سعودية');
      expect(label(250), '250 ريالًا سعوديًا');
      expect(label(3000), '3,000 ريال سعودي');
      expect(label(1250.5), '1,250.50 ريال سعودي');
      expect(label(5.0), '5 ريالات سعودية');
      // By the absolute value; the one and two forms have no number to
      // carry the minus.
      expect(label(-5), '-5 ريالات سعودية');
      expect(label(-1), '-1 ريال سعودي');
      expect(label(-2), '-2 ريال سعودي');
    });

    test('Arabic digit counts use the plural forms', () {
      const l = SDGALocalizationsAr();
      expect(l.otpInputDigitCount(1), 'رقم واحد');
      expect(l.otpInputDigitCount(2), 'رقمان');
      expect(l.otpInputDigitCount(4), '4 أرقام');
      expect(l.otpInputDigitCount(10), '10 أرقام');
      expect(l.otpInputDigitCount(11), '11 رقمًا');
      expect(l.otpInputDigitCount(100), '100 رقم');
    });

    test('rating sheet texts', () {
      const en = SDGALocalizationsEn();
      expect(en.ratingSheetTitle, 'Rate the service');
      expect(
        en.ratingSheetDescription,
        'How satisfied are you with this service?',
      );
      expect(en.ratingSheetRatingLabel, 'Rating');
      expect(en.ratingSheetRatingValue(0), 'Not rated');
      expect(en.ratingSheetRatingValue(1), '1 of 5 stars');
      expect(en.ratingSheetRatingValue(4), '4 of 5 stars');
      expect(en.ratingSheetCommentLabel, 'Comments (optional)');
      expect(en.ratingSheetSubmitLabel, 'Submit rating');
      expect(en.ratingSheetSkipLabel, 'Not now');

      const ar = SDGALocalizationsAr();
      expect(ar.ratingSheetTitle, 'قيّم الخدمة');
      expect(ar.ratingSheetDescription, 'ما مدى رضاك عن هذه الخدمة؟');
      expect(ar.ratingSheetRatingLabel, 'التقييم');
      expect(ar.ratingSheetRatingValue(0), 'بدون تقييم');
      expect(ar.ratingSheetRatingValue(1), 'نجمة واحدة من 5');
      expect(ar.ratingSheetRatingValue(2), 'نجمتان من 5');
      expect(ar.ratingSheetRatingValue(4), '4 نجوم من 5');
      expect(ar.ratingSheetCommentLabel, 'ملاحظات (اختياري)');
      expect(ar.ratingSheetSubmitLabel, 'إرسال التقييم');
      expect(ar.ratingSheetSkipLabel, 'ليس الآن');
    });

    test('a translation written for 1.4.0 gets English for newer texts', () {
      const SDGALocalizations l = _Pre15Localizations();
      expect(l.increaseButtonLabel, 'Plus');
      expect(l.otpInputLabel, 'Verification code');
      expect(l.otpInputDigitCount(6), '6 digits');
      expect(l.amountSemanticLabel('1', 1), '1 Saudi riyal');
      expect(l.amountSemanticLabel('3,000', 3000), '3,000 Saudi riyals');
      expect(l.ratingSheetTitle, 'Rate the service');
      expect(
        l.ratingSheetDescription,
        'How satisfied are you with this service?',
      );
      expect(l.ratingSheetRatingLabel, 'Rating');
      expect(l.ratingSheetRatingValue(3), '3 of 5 stars');
      expect(l.ratingSheetCommentLabel, 'Comments (optional)');
      expect(l.ratingSheetSubmitLabel, 'Submit rating');
      expect(l.ratingSheetSkipLabel, 'Not now');
    });

    test('date field errors', () {
      const en = SDGALocalizationsEn();
      const ar = SDGALocalizationsAr();
      expect(
        en.dateOutOfRangeErrorText('1/1/2020', '12/31/2026'),
        'Choose a date between 1/1/2020 and 12/31/2026.',
      );
      expect(
        en.dateNotSelectableErrorText,
        "This date can't be chosen. Choose another date.",
      );
      expect(
        ar.dateOutOfRangeErrorText('01/01/1440', '01/12/1450'),
        'اختر تاريخًا بين 01/01/1440 و01/12/1450.',
      );
      expect(
        ar.dateNotSelectableErrorText,
        'لا يمكن اختيار هذا التاريخ. اختر تاريخًا آخر.',
      );
      expect(
        en.dateAfterLastErrorText('12/31/2026'),
        'Choose a date on or before 12/31/2026.',
      );
      expect(
        en.dateBeforeFirstErrorText('1/1/2020'),
        'Choose a date on or after 1/1/2020.',
      );
      expect(
        ar.dateAfterLastErrorText('01/12/1450'),
        'اختر تاريخًا في 01/12/1450 أو قبله.',
      );
      expect(
        ar.dateBeforeFirstErrorText('01/01/1440'),
        'اختر تاريخًا في 01/01/1440 أو بعده.',
      );
    });

    test('button loading label', () {
      expect(const SDGALocalizationsEn().buttonLoadingLabel, 'Loading');
      expect(const SDGALocalizationsAr().buttonLoadingLabel, 'جارٍ التحميل');
    });

    test('filter result counts', () {
      const en = SDGALocalizationsEn();
      expect(en.filterResultCountLabel('0', 0), 'No results');
      expect(en.filterResultCountLabel('1', 1), '1 result');
      expect(en.filterResultCountLabel('1,250', 1250), '1,250 results');
      expect(en.filterShowResultsLabel('12', 12), 'Show results (12)');
      const ar = SDGALocalizationsAr();
      expect(ar.filterResultCountLabel('0', 0), 'لا توجد نتائج');
      expect(ar.filterResultCountLabel('1', 1), 'نتيجة واحدة');
      expect(ar.filterResultCountLabel('2', 2), 'نتيجتان');
      expect(ar.filterResultCountLabel('3', 3), '3 نتائج');
      expect(ar.filterResultCountLabel('11', 11), '11 نتيجة');
      expect(ar.filterResultCountLabel('100', 100), '100 نتيجة');
      expect(ar.filterShowResultsLabel('12', 12), 'عرض النتائج (12)');
      // A translation written for 1.5.0 gets the English default.
      expect(
        const _Pre16Localizations().filterResultCountLabel('5', 5),
        '5 results',
      );
    });

    test('riyal affix label', () {
      expect(
        const SDGALocalizationsEn().riyalAffixSemanticLabel,
        'Saudi riyal',
      );
      expect(const SDGALocalizationsAr().riyalAffixSemanticLabel, 'ريال سعودي');
    });

    test('a translation written for 1.5.0 gets English for newer texts', () {
      const SDGALocalizations l = _Pre16Localizations();
      expect(l.otpInputLabel, 'Code de vérification');
      expect(l.ratingSheetTitle, 'Évaluez le service');
      expect(
        l.dateOutOfRangeErrorText('A', 'B'),
        'Choose a date between A and B.',
      );
      expect(
        l.dateNotSelectableErrorText,
        "This date can't be chosen. Choose another date.",
      );
      expect(l.dateAfterLastErrorText('B'), 'Choose a date on or before B.');
      expect(l.dateBeforeFirstErrorText('A'), 'Choose a date on or after A.');
      expect(l.buttonLoadingLabel, 'Loading');
      expect(l.riyalAffixSemanticLabel, 'Saudi riyal');
    });

    testWidgets('a 1.5.0 translation feeds the date field error', (
      tester,
    ) async {
      final formKey = GlobalKey<FormState>();
      await _pump(
        tester,
        Form(
          key: formKey,
          child: SDGADatePickerFormField(
            initialDate: DateTime(2030),
            firstDate: DateTime(2020),
            lastDate: DateTime(2026, 12, 31),
            formatDate: (DateTime d) => '${d.year}',
            validateRange: SDGADateRangeCheck.both,
          ),
        ),
        locale: _en,
        extra: const [_Pre16Delegate()],
      );
      formKey.currentState!.validate();
      await tester.pump();
      expect(find.text('Choose a date between 2020 and 2026.'), findsOneWidget);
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
          const g = SDGAGregorianCalendarDelegate();
          final String help = m.dateRangePickerHelpText;
          // The calendar header shows the short month and day this year.
          expect(
            find.bySemanticsLabel(
              '$help ${l.dateRangeSemanticLabel(g.formatShortMonthDay(start, m), g.formatShortMonthDay(end, m))}',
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
                    g.formatMediumDate(start, m),
                    g.formatMediumDate(end, m),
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

class _Pre16Delegate extends LocalizationsDelegate<SDGALocalizations> {
  const _Pre16Delegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<SDGALocalizations> load(Locale locale) =>
      SynchronousFuture<SDGALocalizations>(const _Pre16Localizations());

  @override
  bool shouldReload(_Pre16Delegate old) => false;
}
