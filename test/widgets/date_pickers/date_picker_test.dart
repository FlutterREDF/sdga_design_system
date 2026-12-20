import 'package:material_ui/material_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

String _h(DateTime? d) {
  final h = d! as HijriDateTime;
  return '${h.hYear}/${h.hMonth}/${h.hDay}';
}

/// The enabled SDGA button that appears last in the tree (the "next month"
/// arrow of a calendar picker).
Finder _nextMonth() =>
    find.byWidgetPredicate((w) => w is SDGAButton && w.onPressed != null).last;

List<String> _liveRegionLabels(WidgetTester tester) => [
  for (final n in allSemanticsNodes(tester))
    if (n.getSemanticsData().flagsCollection.isLiveRegion) n.label,
];

MediaQueryData Function(MediaQueryData) _announce(bool supported) =>
    (m) => m.copyWith(supportsAnnounce: supported);

/// A delegate that only lets digits and slashes be typed.
class _DigitsOnlyDelegate extends SDGAGregorianCalendarDelegate {
  const _DigitsOnlyDelegate();

  @override
  List<TextInputFormatter>? keyboardInputFormatters(
    MaterialLocalizations localizations,
  ) => [FilteringTextInputFormatter.allow(RegExp('[0-9/]'))];
}

final _hFirst = HijriDateTime.fromHijri(1440, 1, 1);
final _hLast = HijriDateTime.fromHijri(1450, 12, 1);

void main() {
  group('showSDGADatePicker', () {
    testWidgets('Gregorian: pick a day and confirm', (tester) async {
      await pumpSDGA(tester, const SizedBox());
      DateTime? result;
      showSDGADatePicker(
        context: scaffoldContext(tester),
        initialDate: DateTime(2025, 1, 15),
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
      ).then((v) => result = v);
      await tester.pumpAndSettle();
      await tester.tap(find.text('20'));
      await tester.pump();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(result, DateTime(2025, 1, 20));
    });

    testWidgets('Hijri: pick a day and confirm returns a HijriDateTime', (
      tester,
    ) async {
      await pumpSDGA(tester, const SizedBox());
      DateTime? result;
      showSDGADatePicker(
        context: scaffoldContext(tester),
        initialDate: HijriDateTime.fromHijri(1446, 8, 15),
        firstDate: _hFirst,
        lastDate: _hLast,
        calendarDelegate: const HijriCalendarDelegate(),
      ).then((v) => result = v);
      await tester.pumpAndSettle();
      expect(find.text("Sha'aban 1446"), findsOneWidget);
      await tester.tap(find.text('20'));
      await tester.pump();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(result, isA<HijriDateTime>());
      expect(_h(result), '1446/8/20');
    });

    testWidgets('Hijri input mode (Western digits) can be confirmed', (
      tester,
    ) async {
      await pumpSDGA(tester, const SizedBox());
      DateTime? result;
      showSDGADatePicker(
        context: scaffoldContext(tester),
        initialDate: HijriDateTime.fromHijri(1446, 8, 15),
        firstDate: _hFirst,
        lastDate: _hLast,
        initialEntryMode: DatePickerEntryMode.input,
        calendarDelegate: const HijriCalendarDelegate(),
      ).then((v) => result = v);
      await tester.pumpAndSettle();
      expect(find.text('15/08/1446'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(_h(result), '1446/8/15');
    });

    reviewTestWidgets(
      'Dates H2: Hijri input mode with useArabicNumerals can be confirmed',
      (tester) async {
        await pumpSDGA(tester, const SizedBox());
        DateTime? result;
        var closed = false;
        showSDGADatePicker(
          context: scaffoldContext(tester),
          initialDate: HijriDateTime.fromHijri(1446, 8, 15),
          firstDate: _hFirst,
          lastDate: _hLast,
          initialEntryMode: DatePickerEntryMode.input,
          calendarDelegate: const HijriCalendarDelegate(
            locale: 'ar',
            useArabicNumerals: true,
          ),
        ).then((v) {
          closed = true;
          result = v;
        });
        await tester.pumpAndSettle();
        expect(find.text('١٥/٠٨/١٤٤٦'), findsOneWidget);
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        expect(
          closed,
          isTrue,
          reason: 'dialog rejected its own prefilled text',
        );
        expect(_h(result), '1446/8/15');
      },
    );

    reviewTestWidgets(
      'Dates L1: Hijri date picker dialog survives state restoration',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            restorationScopeId: 'app',
            theme: sdgaTheme(),
            home: const _RestorablePickerHost(),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('20'));
        await tester.pumpAndSettle();
        await tester.restartAndRestore();
        expect(tester.takeException(), isNull);
        expect(find.text("Sha'aban 1446"), findsOneWidget);
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('showSDGADateRangePicker', () {
    testWidgets('Gregorian: pick a range and save', (tester) async {
      await pumpSDGA(tester, const SizedBox());
      DateTimeRange? result;
      showSDGADateRangePicker(
        context: scaffoldContext(tester),
        firstDate: DateTime(2025, 1, 1),
        lastDate: DateTime(2025, 1, 31),
        currentDate: DateTime(2025, 1, 1),
      ).then((v) => result = v);
      await tester.pumpAndSettle();
      await tester.tap(find.text('10'));
      await tester.pump();
      await tester.tap(find.text('12'));
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(
        result,
        DateTimeRange(start: DateTime(2025, 1, 10), end: DateTime(2025, 1, 12)),
      );
    });

    testWidgets('range dialog input mode without currentDate does not crash', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        SDGADateRangePickerDialog(
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          initialEntryMode: DatePickerEntryMode.input,
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('range input fields use the delegate keyboardInputFormatters', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        SDGADateRangePickerDialog(
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          initialEntryMode: DatePickerEntryMode.input,
          calendarDelegate: const _DigitsOnlyDelegate(),
        ),
      );
      final fields = find.byType(EditableText);
      expect(fields, findsNWidgets(2));
      for (var i = 0; i < 2; i++) {
        await tester.enterText(fields.at(i), 'ab1/2c');
        expect(
          tester.widget<EditableText>(fields.at(i)).controller.text,
          '1/2',
        );
      }
    });

    reviewTestWidgets(
      'Dates M6: a Hijri range result can be passed back as initialDateRange',
      (tester) async {
        await pumpSDGA(tester, const SizedBox());
        final context = scaffoldContext(tester);
        DateTimeRange? first;
        showSDGADateRangePicker(
          context: context,
          firstDate: HijriDateTime.fromHijri(1446, 1, 1),
          lastDate: HijriDateTime.fromHijri(1446, 12, 1),
          initialDateRange: DateTimeRange<HijriDateTime>(
            start: HijriDateTime.fromHijri(1446, 9, 1),
            end: HijriDateTime.fromHijri(1446, 9, 10),
          ),
          calendarDelegate: const HijriCalendarDelegate(),
        ).then((v) => first = v);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        expect(_h(first!.start), '1446/9/1');

        Object? error;
        try {
          showSDGADateRangePicker(
            context: context,
            firstDate: HijriDateTime.fromHijri(1446, 1, 1),
            lastDate: HijriDateTime.fromHijri(1446, 12, 1),
            initialDateRange: first,
            calendarDelegate: const HijriCalendarDelegate(),
          ).catchError((Object e) {
            error = e;
            return null;
          });
        } catch (e) {
          error = e;
        }
        await tester.pumpAndSettle();
        expect(error, isNull);
        expect(tester.takeException(), isNull);
        expect(find.text('Save'), findsOneWidget);
      },
    );
  });

  group('SDGACalendarDatePicker', () {
    for (final hijri in [false, true]) {
      testWidgets(
        'live region announcement when announce unsupported (hijri=$hijri)',
        (tester) async {
          final handle = tester.ensureSemantics();
          final Widget picker = hijri
              ? SDGACalendarDatePicker.hijri(
                  initialDate: HijriDateTime.fromDatetime(
                    DateTime(2025, 1, 15),
                  ),
                  firstDate: HijriDateTime.fromDatetime(DateTime(2020)),
                  lastDate: HijriDateTime.fromDatetime(DateTime(2030)),
                  onDateChanged: (_) {},
                )
              : SDGACalendarDatePicker(
                  initialDate: DateTime(2025, 1, 15),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                  onDateChanged: (_) {},
                );
          await pumpSDGA(tester, picker, mediaQuery: _announce(false));
          expect(find.bySemanticsLabel(RegExp('2025|1446')), findsWidgets);
          await tester.tap(_nextMonth());
          await tester.pumpAndSettle();
          expect(_liveRegionLabels(tester).any((l) => l.isNotEmpty), isTrue);
          handle.dispose();
        },
      );
    }

    testWidgets('announce supported: uses sendAnnouncement', (tester) async {
      final calls = <Object?>[];
      tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<dynamic>(SystemChannels.accessibility, (
            msg,
          ) async {
            calls.add(msg);
            return null;
          });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockDecodedMessageHandler<dynamic>(
              SystemChannels.accessibility,
              null,
            ),
      );
      await pumpSDGA(
        tester,
        SDGACalendarDatePicker(
          initialDate: DateTime(2025, 1, 15),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          onDateChanged: (_) {},
        ),
        mediaQuery: _announce(true),
      );
      await tester.tap(_nextMonth());
      await tester.pumpAndSettle();
      expect(calls.length, greaterThanOrEqualTo(2));
    });

    testWidgets('Hijri: tapping a day reports a HijriDateTime', (tester) async {
      HijriDateTime? picked;
      await pumpSDGA(
        tester,
        SDGACalendarDatePicker.hijri(
          initialDate: HijriDateTime.fromHijri(1446, 9, 1),
          firstDate: _hFirst,
          lastDate: _hLast,
          onDateChanged: (d) => picked = d,
        ),
      );
      expect(find.text('Ramadan 1446'), findsOneWidget);
      await tester.tap(find.text('20'));
      expect(_h(picked), '1446/9/20');
      // Dates H1: the last day is in the grid even in DST zones
      // (Ramadan 1446 contains the US DST change on 2025-03-09).
      await tester.tap(find.text('29'));
      expect(_h(picked), '1446/9/29');
    });

    reviewTestWidgets(
      'Dates L2: initial announcement formats the date with the calendar delegate',
      (tester) async {
        final handle = tester.ensureSemantics();
        await pumpSDGA(
          tester,
          SDGACalendarDatePicker.hijri(
            initialDate: HijriDateTime.fromHijri(1446, 8, 15),
            firstDate: _hFirst,
            lastDate: _hLast,
            onDateChanged: (_) {},
          ),
          mediaQuery: _announce(false),
        );
        final labels = _liveRegionLabels(tester).join(' | ');
        expect(labels, contains("Friday, Sha'aban 15, 1446"));
        expect(labels, isNot(contains('August')));
        handle.dispose();
      },
    );

    reviewTestWidgets(
      'Dates L3: SDGACalendarDatePicker.hijri shows Arabic month names in an Arabic app',
      (tester) async {
        await pumpSDGA(
          tester,
          SDGACalendarDatePicker.hijri(
            initialDate: HijriDateTime.fromHijri(1446, 9, 1),
            firstDate: _hFirst,
            lastDate: _hLast,
            onDateChanged: (_) {},
          ),
          locale: const Locale('ar'),
        );
        expect(find.text('رمضان 1446'), findsOneWidget);
      },
    );
  });

  group('SDGACalendarDatePicker accessibility', () {
    testWidgets('a day is announced once, without repeating its number', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SDGACalendarDatePicker(
          initialDate: DateTime(2025, 1, 15),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          currentDate: DateTime(2025, 1, 1),
          onDateChanged: (_) {},
        ),
      );
      final node = tester.getSemantics(find.text('20'));
      expect(node.label, '20, Monday, January 20, 2025');
      handle.dispose();
    });

    testWidgets('the year toggle reports whether the year list is expanded', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SDGACalendarDatePicker(
          initialDate: DateTime(2025, 1, 15),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          onDateChanged: (_) {},
        ),
      );
      final toggle = find.bySemanticsLabel(RegExp('^Select year'));
      expect(
        tester.getSemantics(toggle),
        containsSemantics(hasExpandedState: true, isExpanded: false),
      );
      await tester.tap(find.text('January 2025'));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(toggle),
        containsSemantics(hasExpandedState: true, isExpanded: true),
      );
      handle.dispose();
    });
  });

  group('SDGACalendarDatePicker dayBuilder and weekdayBuilder', () {
    testWidgets('dayBuilder wraps each day and reports its states', (
      tester,
    ) async {
      final details = <int, SDGACalendarDatePickerDayDetails>{};
      DateTime? picked;
      await pumpSDGA(
        tester,
        SDGACalendarDatePicker(
          initialDate: DateTime(2025, 1, 15),
          firstDate: DateTime(2025, 1, 10),
          lastDate: DateTime(2025, 1, 31),
          onDateChanged: (d) => picked = d,
          dayBuilder: (context, d) {
            details[d.day.day] = d;
            return Stack(
              alignment: Alignment.center,
              children: [
                d.child,
                if (d.day.day == 20)
                  const Positioned(
                    bottom: 0,
                    child: SizedBox(key: Key('event'), width: 4, height: 4),
                  ),
              ],
            );
          },
        ),
      );
      expect(details, hasLength(31));
      expect(details[15]!.day, DateTime(2025, 1, 15));
      expect(details[15]!.states, contains(WidgetState.selected));
      expect(details[5]!.states, contains(WidgetState.disabled));
      expect(details[20]!.states, isNot(contains(WidgetState.disabled)));
      expect(find.byKey(const Key('event')), findsOneWidget);
      expect(
        () => details[20]!.states.add(WidgetState.focused),
        throwsUnsupportedError,
      );

      // The day keeps its tap handling.
      await tester.tap(find.text('20'));
      expect(picked, DateTime(2025, 1, 20));
    });

    testWidgets('text a dayBuilder adds gets the day text style', (
      tester,
    ) async {
      // Today (bold) and another day (regular), each with an added label.
      final DateTime now = DateUtils.dateOnly(DateTime.now());
      final DateTime other = now.day == 1
          ? now.add(const Duration(days: 1))
          : now.subtract(const Duration(days: 1));
      await pumpSDGA(
        tester,
        SDGACalendarDatePicker(
          initialDate: now,
          firstDate: DateTime(now.year - 1),
          lastDate: DateTime(now.year + 1),
          onDateChanged: (_) {},
          dayBuilder: (context, d) => Stack(
            clipBehavior: Clip.none,
            children: [
              d.child,
              if (DateUtils.isSameDay(d.day, now) ||
                  DateUtils.isSameDay(d.day, other))
                Positioned(
                  top: 0,
                  child: Text(
                    DateUtils.isSameDay(d.day, now) ? 'today' : 'other',
                  ),
                ),
            ],
          ),
        ),
      );
      TextStyle styleOf(String text) =>
          DefaultTextStyle.of(tester.element(find.text(text))).style;
      expect(styleOf('today').fontWeight, FontWeight.w700);
      expect(styleOf('other').fontWeight, isNot(FontWeight.w700));
      expect(
        styleOf('other').fontSize,
        SDGATextStyles.textMediumRegular.fontSize,
      );
    });

    testWidgets('dayBuilder is rebuilt when a day is hovered', (tester) async {
      final hovered = <int>{};
      await pumpSDGA(
        tester,
        SDGACalendarDatePicker(
          initialDate: DateTime(2025, 1, 15),
          firstDate: DateTime(2025, 1, 1),
          lastDate: DateTime(2025, 1, 31),
          onDateChanged: (_) {},
          dayBuilder: (context, d) {
            if (d.states.contains(WidgetState.hovered)) hovered.add(d.day.day);
            return d.child;
          },
        ),
      );
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(gesture.removePointer);
      await gesture.addPointer(location: Offset.zero);
      await gesture.moveTo(tester.getCenter(find.text('20')));
      await tester.pumpAndSettle();
      expect(hovered, contains(20));
    });

    testWidgets('Hijri dayBuilder gets HijriDateTime days', (tester) async {
      final days = <DateTime>[];
      await pumpSDGA(
        tester,
        SDGACalendarDatePicker.hijri(
          initialDate: HijriDateTime.fromHijri(1446, 9, 1),
          firstDate: _hFirst,
          lastDate: _hLast,
          onDateChanged: (_) {},
          dayBuilder: (context, d) {
            days.add(d.day);
            return d.child;
          },
        ),
      );
      expect(days, isNotEmpty);
      expect(days.every((d) => d is HijriDateTime), isTrue);
      expect(days.map(_h), contains('1446/9/29'));
    });

    testWidgets('weekdayBuilder gets DateTime weekdays in display order', (
      tester,
    ) async {
      final weekdays = <int>[];
      await pumpSDGA(
        tester,
        SDGACalendarDatePicker(
          initialDate: DateTime(2025, 1, 15),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          onDateChanged: (_) {},
          weekdayBuilder: (context, d) {
            weekdays.add(d.weekday);
            return Text('w${d.weekday}');
          },
        ),
      );
      // English starts the week on Sunday.
      expect(weekdays.take(7), [7, 1, 2, 3, 4, 5, 6]);
      expect(find.text('w7'), findsOneWidget);
    });

    testWidgets('showSDGADatePicker passes the builders to the calendar', (
      tester,
    ) async {
      await pumpSDGA(tester, const SizedBox());
      showSDGADatePicker(
        context: scaffoldContext(tester),
        initialDate: DateTime(2025, 1, 15),
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
        dayBuilder: (context, d) => d.day.day == 20 ? const Text('x') : d.child,
        weekdayBuilder: (context, d) => Text('w${d.weekday}'),
      );
      await tester.pumpAndSettle();
      expect(find.text('x'), findsOneWidget);
      expect(find.text('w1'), findsOneWidget);
    });
  });

  group('day grid digits follow the calendar delegate', () {
    const arEG = Locale('ar', 'EG');

    // sdgaApp's supportedLocales would resolve ar_EG to plain ar.
    Future<void> pumpLocale(
      WidgetTester tester,
      Locale locale,
      Widget child,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: sdgaTheme(),
          locale: locale,
          supportedLocales: const [Locale('en'), Locale('ar'), arEG],
          localizationsDelegates: kTestLocalizationsDelegates,
          home: Scaffold(body: child),
        ),
      );
      await tester.pump();
    }

    for (final locale in [const Locale('ar'), arEG]) {
      for (final eastern in [false, true]) {
        final delegate = HijriCalendarDelegate(
          locale: 'ar',
          useArabicNumerals: eastern,
        );
        final day = eastern ? '٢٠' : '20';
        final otherDay = eastern ? '20' : '٢٠';
        final header = eastern ? 'رمضان ١٤٤٦' : 'رمضان 1446';

        testWidgets('calendar, Hijri, $locale, useArabicNumerals: $eastern', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          await pumpLocale(
            tester,
            locale,
            SDGACalendarDatePicker(
              initialDate: HijriDateTime.fromHijri(1446, 9, 1),
              firstDate: _hFirst,
              lastDate: _hLast,
              currentDate: HijriDateTime.fromHijri(1446, 9, 1),
              onDateChanged: (_) {},
              calendarDelegate: delegate,
            ),
          );
          expect(find.text(header), findsOneWidget);
          expect(find.text(day), findsOneWidget);
          expect(find.text(otherDay), findsNothing);
          expect(find.bySemanticsLabel(RegExp('^$day, ')), findsOneWidget);
          handle.dispose();
        });

        testWidgets(
          'range dialog, Hijri, $locale, useArabicNumerals: $eastern',
          (tester) async {
            final handle = tester.ensureSemantics();
            await pumpLocale(
              tester,
              locale,
              SDGADateRangePickerDialog(
                firstDate: HijriDateTime.fromHijri(1446, 9, 1),
                lastDate: HijriDateTime.fromHijri(1446, 9, 29),
                currentDate: HijriDateTime.fromHijri(1446, 9, 1),
                calendarDelegate: delegate,
              ),
            );
            expect(find.text(header), findsOneWidget);
            expect(find.text(day), findsOneWidget);
            expect(find.text(otherDay), findsNothing);
            expect(find.bySemanticsLabel(RegExp('^$day, ')), findsOneWidget);
            handle.dispose();
          },
        );
      }

      // The default SDGAGregorianCalendarDelegate writes Western digits
      // under every Arabic locale (Material's own pickers follow
      // formatDecimal: Western under ar, Eastern under ar_EG).
      const gregorianDay = '20';

      testWidgets('calendar, Gregorian, $locale', (tester) async {
        await pumpLocale(
          tester,
          locale,
          SDGACalendarDatePicker(
            initialDate: DateTime(2025, 1, 15),
            firstDate: DateTime(2020),
            lastDate: DateTime(2030),
            currentDate: DateTime(2025, 1, 15),
            onDateChanged: (_) {},
          ),
        );
        expect(find.text(gregorianDay), findsOneWidget);
      });

      testWidgets('range dialog, Gregorian, $locale', (tester) async {
        await pumpLocale(
          tester,
          locale,
          SDGADateRangePickerDialog(
            firstDate: DateTime(2025, 1, 1),
            lastDate: DateTime(2025, 1, 31),
            currentDate: DateTime(2025, 1, 1),
          ),
        );
        expect(find.text(gregorianDay), findsOneWidget);
      });
    }
  });

  group('other pickers', () {
    testWidgets(
      'SDGAYearPicker (Hijri) reports a month start in the tapped year',
      (tester) async {
        DateTime? picked;
        await pumpSDGA(
          tester,
          SizedBox(
            height: 400,
            child: SDGAYearPicker(
              firstDate: HijriDateTime.fromHijri(1440, 1, 1),
              lastDate: HijriDateTime.fromHijri(1450, 1, 1),
              selectedDate: HijriDateTime.fromHijri(1446, 9, 10),
              calendarDelegate: const HijriCalendarDelegate(),
              onChanged: (d) => picked = d,
            ),
          ),
        );
        await tester.tap(find.text('1444'));
        expect(_h(picked), '1444/9/1');
      },
    );

    testWidgets('SDGAInputDatePickerFormField (Hijri) validates and saves', (
      tester,
    ) async {
      final formKey = GlobalKey<FormState>();
      DateTime? saved;
      await pumpSDGA(
        tester,
        Form(
          key: formKey,
          child: SDGAInputDatePickerFormField(
            firstDate: _hFirst,
            lastDate: _hLast,
            calendarDelegate: const HijriCalendarDelegate(),
            onDateSaved: (d) => saved = d,
          ),
        ),
      );
      await tester.enterText(find.byType(EditableText), '15/8/1446');
      expect(formKey.currentState!.validate(), isTrue);
      formKey.currentState!.save();
      expect(_h(saved), '1446/8/15');

      await tester.enterText(find.byType(EditableText), '15/13/1446');
      expect(formKey.currentState!.validate(), isFalse);
      await tester.enterText(find.byType(EditableText), '1/1/1300');
      expect(formKey.currentState!.validate(), isFalse);
    });
  });
}

class _RestorablePickerHost extends StatefulWidget {
  const _RestorablePickerHost();

  @override
  State<_RestorablePickerHost> createState() => _RestorablePickerHostState();
}

@pragma('vm:entry-point')
class _RestorablePickerHostState extends State<_RestorablePickerHost>
    with RestorationMixin {
  late final RestorableRouteFuture<DateTime?> _route =
      RestorableRouteFuture<DateTime?>(
        onPresent: (navigator, args) => navigator.restorablePush(_buildRoute),
      );

  @pragma('vm:entry-point')
  static Route<DateTime?> _buildRoute(BuildContext context, Object? args) {
    return DialogRoute<DateTime?>(
      context: context,
      builder: (_) => SDGADatePickerDialog(
        restorationId: 'picker',
        initialDate: HijriDateTime.fromHijri(1446, 8, 15),
        firstDate: HijriDateTime.fromHijri(1440, 1, 1),
        lastDate: HijriDateTime.fromHijri(1450, 12, 1),
        calendarDelegate: const HijriCalendarDelegate(),
      ),
    );
  }

  @override
  String get restorationId => 'host';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(_route, 'route');
  }

  @override
  void dispose() {
    _route.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: TextButton(onPressed: _route.present, child: const Text('open')),
    ),
  );
}
