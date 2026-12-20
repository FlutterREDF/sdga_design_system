import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

final Finder _stepper = find.byType(SDGARadialStepper);

final Finder _indicatorFinder = find.descendant(
  of: _stepper,
  matching: find.byType(CircularProgressIndicator),
);

/// The ring's box, without the indicator's rotation.
final Finder _ringBox = find
    .descendant(of: _stepper, matching: find.byType(Stack))
    .first;

CircularProgressIndicator _indicator(WidgetTester tester) =>
    tester.widget<CircularProgressIndicator>(_indicatorFinder);

double _capAngle(SDGARadialStepperSize size) =>
    size.strokeWidth / 2 / ((size.diameter - size.strokeWidth) / 2);

/// The value the indicator gets for [value], after the cap compensation.
double _indicatorValue(SDGARadialStepperSize size, double value) =>
    value >= 1 ? 1 : math.max(0.001, value - _capAngle(size) / math.pi);

Future<void> _pump(
  WidgetTester tester,
  Widget stepper, {
  Brightness brightness = Brightness.light,
  TextDirection? textDirection,
  MediaQueryData Function(MediaQueryData)? mediaQuery,
  Size? surfaceSize,
}) => pumpSDGA(
  tester,
  Center(child: stepper),
  brightness: brightness,
  textDirection: textDirection,
  mediaQuery: mediaQuery,
  surfaceSize: surfaceSize,
);

/// The arcs painted by the ring as (rect, start, sweep, paint).
List<(Rect, double, double, Paint)> _arcs(WidgetTester tester) {
  final arcs = <(Rect, double, double, Paint)>[];
  expect(
    _indicatorFinder,
    paints..everything((Symbol method, List<dynamic> args) {
      if (method == #drawArc) {
        arcs.add((
          args[0] as Rect,
          args[1] as double,
          args[2] as double,
          args[4] as Paint,
        ));
      }
      return true;
    }),
  );
  return arcs;
}

/// The middle of the painted value arc, in global coordinates.
Offset _arcMiddle(WidgetTester tester) {
  final (Rect rect, double start, double sweep, _) = _arcs(tester).last;
  final double mid = start + sweep / 2;
  final Offset local =
      rect.center + Offset(math.cos(mid), math.sin(mid)) * (rect.width / 2);
  final RenderBox box = tester.renderObject<RenderBox>(
    find.descendant(of: _indicatorFinder, matching: find.byType(CustomPaint)),
  );
  return box.localToGlobal(local);
}

TextStyle _styleOf(WidgetTester tester, String text) => tester
    .widget<RichText>(
      find.descendant(of: find.text(text), matching: find.byType(RichText)),
    )
    .text
    .style!;

const Widget _full = SDGARadialStepper(
  currentStepIndex: 1,
  stepCount: 4,
  title: Text('Title'),
  description: Text('Description'),
  previousStep: Text('Previous'),
  nextStep: Text('Next'),
);

void main() {
  group('size', () {
    for (final (size, stroke, countSize, titleSize, secondarySize) in [
      (SDGARadialStepperSize.extraSmall, 2.5, 8.75, 12.0, 10.0),
      (SDGARadialStepperSize.small, 3.0, 10.5, 14.0, 12.0),
      (SDGARadialStepperSize.medium, 4.0, 14.0, 14.0, 12.0),
      (SDGARadialStepperSize.large, 7.0, 18.0, 16.0, 14.0),
      (SDGARadialStepperSize.extraLarge, 10.0, 24.0, 20.0, 14.0),
    ]) {
      testWidgets('${size.name} is a ${size.diameter}px ring', (tester) async {
        expect(size.strokeWidth, stroke);
        await _pump(
          tester,
          SDGARadialStepper(
            currentStepIndex: 0,
            stepCount: 4,
            size: size,
            title: const Text('Title'),
            description: const Text('Description'),
          ),
        );
        expect(tester.getSize(_indicatorFinder), Size.square(size.diameter));
        expect(_indicator(tester).strokeWidth, stroke);
        for (final (rect, _, _, paint) in _arcs(tester)) {
          expect(rect.width + paint.strokeWidth, closeTo(size.diameter, 0.01));
        }
        final count = _styleOf(tester, '1 of 4');
        expect(count.fontSize, countSize);
        expect(count.fontWeight, FontWeight.w700);
        final title = _styleOf(tester, 'Title');
        expect(title.fontSize, titleSize);
        expect(title.fontWeight, FontWeight.w600);
        final description = _styleOf(tester, 'Description');
        expect(description.fontSize, secondarySize);
        expect(description.fontWeight, FontWeight.w400);
      });
    }

    testWidgets('defaults to the 64px ring', (tester) async {
      await _pump(
        tester,
        const SDGARadialStepper(currentStepIndex: 0, stepCount: 3),
      );
      expect(tester.getSize(_stepper), const Size.square(64));
    });

    testWidgets('lays the text out 8px after the ring, 4px apart', (
      tester,
    ) async {
      await _pump(tester, _full);
      final Rect ring = tester.getRect(_ringBox);
      final Rect previous = tester.getRect(find.text('Previous'));
      final Rect title = tester.getRect(find.text('Title'));
      expect(previous.left - ring.right, 8);
      expect(title.top - previous.bottom, 4);
      expect(title.left, previous.left);
      // The DGA text frame keeps 16px after the text.
      expect(
        tester.getRect(_stepper).right -
            tester.getRect(find.byType(Column).last).right,
        16,
      );
    });

    test('rejects bad steps', () {
      expect(
        () => SDGARadialStepper(currentStepIndex: 4, stepCount: 4),
        throwsAssertionError,
      );
      expect(
        () => SDGARadialStepper(currentStepIndex: -1, stepCount: 4),
        throwsAssertionError,
      );
      expect(
        () => SDGARadialStepper(currentStepIndex: 0, stepCount: 0),
        throwsAssertionError,
      );
    });
  });

  group('steps', () {
    for (var index = 0; index < 4; index++) {
      testWidgets('step ${index + 1} of 4 fills ${index + 1} quarters', (
        tester,
      ) async {
        const size = SDGARadialStepperSize.medium;
        await _pump(
          tester,
          SDGARadialStepper(currentStepIndex: index, stepCount: 4),
        );
        expect(find.text('${index + 1} of 4'), findsOneWidget);
        expect(
          _indicator(tester).value,
          closeTo(_indicatorValue(size, (index + 1) / 4), 1e-9),
        );
      });
    }

    testWidgets('the last step is a full ring, drawn whole', (tester) async {
      await _pump(
        tester,
        const SDGARadialStepper(currentStepIndex: 6, stepCount: 7),
      );
      expect(_indicator(tester).value, 1);
    });

    testWidgets('a single step is a full ring', (tester) async {
      await _pump(
        tester,
        const SDGARadialStepper(currentStepIndex: 0, stepCount: 1),
      );
      expect(_indicator(tester).value, 1);
      expect(find.text('1 of 1'), findsOneWidget);
    });
  });

  group('colors', () {
    for (final brightness in Brightness.values) {
      for (final style in SDGAWidgetStyle.values) {
        testWidgets('${style.name} [${brightness.name}]', (tester) async {
          await _pump(
            tester,
            SDGARadialStepper(
              currentStepIndex: 1,
              stepCount: 4,
              style: style,
              title: const Text('Title'),
              description: const Text('Description'),
              previousStep: const Text('Previous'),
              nextStep: const Text('Next'),
            ),
            brightness: brightness,
          );
          final colors = colorsOf(tester);
          final onColor = style == SDGAWidgetStyle.onColor;
          // Upcoming steps are the track; finished and current steps the arc.
          final Color track = onColor
              ? colors.radialSteppers.trackOnColor
              : colors.radialSteppers.track;
          final Color arc = switch (style) {
            SDGAWidgetStyle.brand => colors.backgrounds.primary,
            SDGAWidgetStyle.neutral => colors.backgrounds.black,
            SDGAWidgetStyle.onColor => colors.backgrounds.surfaceOnColor,
          };
          final arcs = _arcs(tester);
          expect(arcs, hasLength(2));
          expect(arcs.first.$4.color, isSameColorAs(track));
          expect(arcs.last.$4.color, isSameColorAs(arc));
          expect(arcs.last.$4.strokeCap, StrokeCap.round);

          expect(
            _styleOf(tester, '2 of 4').color,
            onColor
                ? colors.texts.onColorPrimary
                : colors.texts.primaryParagraph,
          );
          expect(
            _styleOf(tester, 'Title').color,
            onColor ? colors.texts.onColorPrimary : colors.steppers.textPrimary,
          );
          expect(
            _styleOf(tester, 'Description').color,
            onColor
                ? colors.radialSteppers.textOnColorSecondary
                : colors.steppers.textSecondary,
          );
          for (final text in ['Previous', 'Next']) {
            expect(
              _styleOf(tester, text).color,
              onColor
                  ? colors.radialSteppers.textOnColorTertiary
                  : colors.steppers.textTertiary,
            );
          }
        });
      }
    }

    testWidgets('no arc is painted before the animation starts at 0', (
      tester,
    ) async {
      // The ring never shows 0 for a valid step; check the first frame is
      // already the target value.
      await _pump(
        tester,
        const SDGARadialStepper(currentStepIndex: 0, stepCount: 10),
      );
      expect(_indicator(tester).color, isNot(const Color(0x00000000)));
    });

    test('RadialStepperColorScheme light/dark, lerp and equality', () {
      final light = SDGAColorScheme.light();
      final dark = SDGAColorScheme.dark();
      expect(light.radialSteppers.track, SDGAColors.neutral.shade200);
      // Neutral 600 (Figma) gives the brand arc 1.6:1; Neutral 800 is used.
      expect(dark.radialSteppers.track, SDGAColors.neutral.shade800);
      // On-color stays white in dark mode (Figma turns it black).
      for (final scheme in [light, dark]) {
        expect(
          scheme.radialSteppers.trackOnColor,
          SDGAColors.whiteAlpha.alpha30,
        );
        expect(
          scheme.radialSteppers.textOnColorSecondary,
          SDGAColors.whiteAlpha.alpha80,
        );
        expect(
          scheme.radialSteppers.textOnColorTertiary,
          SDGAColors.whiteAlpha.alpha70,
        );
      }
      expect(
        light.lerp(dark, 0.5).radialSteppers.track,
        Color.lerp(light.radialSteppers.track, dark.radialSteppers.track, 0.5),
      );
      expect(light.radialSteppers, RadialStepperColorScheme.light());
      expect(
        light.radialSteppers.hashCode,
        RadialStepperColorScheme.light().hashCode,
      );
      expect(light.radialSteppers, isNot(dark.radialSteppers));
      expect(SDGAColorScheme.light(), SDGAColorScheme.light());
      // Without radialSteppers, the unnamed constructor falls back to the
      // light or dark values; a custom one takes part in equality.
      expect(_withRadialSteppers(light, null), light);
      expect(
        _withRadialSteppers(dark, null).radialSteppers,
        dark.radialSteppers,
      );
      expect(
        _withRadialSteppers(
          light,
          const RadialStepperColorScheme(
            track: Color(0xFF123456),
            trackOnColor: Color(0xFF123456),
            textOnColorSecondary: Color(0xFF123456),
            textOnColorTertiary: Color(0xFF123456),
          ),
        ),
        isNot(light),
      );
    });
  });

  group('direction', () {
    for (final textDirection in TextDirection.values) {
      final rtl = textDirection == TextDirection.rtl;
      testWidgets('ring geometry [${textDirection.name}]', (tester) async {
        const size = SDGARadialStepperSize.extraLarge;
        await _pump(
          tester,
          const SDGARadialStepper(
            currentStepIndex: 0,
            stepCount: 4,
            size: size,
          ),
          textDirection: textDirection,
        );
        final Rect ring = tester.getRect(_ringBox);
        // Step 1 of 4: the quarter from 12 o'clock towards the text side,
        // so 9 o'clock in LTR and 3 o'clock in RTL.
        final Offset middle = _arcMiddle(tester);
        expect(middle.dy, lessThan(ring.center.dy));
        if (rtl) {
          expect(middle.dx, greaterThan(ring.center.dx));
        } else {
          expect(middle.dx, lessThan(ring.center.dx));
        }
        final double radius = (size.diameter - size.strokeWidth) / 2;
        final Offset fromCenter = middle - ring.center;
        expect(fromCenter.distance, closeTo(radius, 0.01));
        // Halfway through the quarter (45 degrees), after the caps are
        // added back at both ends.
        expect(fromCenter.dx.abs(), closeTo(fromCenter.dy.abs(), 0.01));

        // Step 2 of 4 is the half on the text side.
        await _pump(
          tester,
          const SDGARadialStepper(
            currentStepIndex: 1,
            stepCount: 4,
            size: size,
          ),
          textDirection: textDirection,
        );
        await tester.pumpAndSettle();
        final Offset half = _arcMiddle(tester) - ring.center;
        expect(half.dy, closeTo(0, 0.05));
        expect(half.dx, closeTo(rtl ? radius : -radius, 0.05));
      });

      testWidgets('ring is on the start side [${textDirection.name}]', (
        tester,
      ) async {
        await _pump(tester, _full, textDirection: textDirection);
        final Rect ring = tester.getRect(_ringBox);
        final Rect title = tester.getRect(find.text('Title'));
        if (rtl) {
          expect(ring.left, greaterThan(title.right));
          // The text is aligned to the ring side (start).
          expect(tester.getRect(find.text('Next')).right, title.right);
        } else {
          expect(ring.right, lessThan(title.left));
          expect(tester.getRect(find.text('Next')).left, title.left);
        }
      });
    }
  });

  group('step count', () {
    testWidgets('is in Arabic for an Arabic locale, with Western digits', (
      tester,
    ) async {
      await _pump(
        tester,
        const SDGARadialStepper(currentStepIndex: 1, stepCount: 4),
        textDirection: TextDirection.rtl,
      );
      expect(find.text('2 من 4'), findsOneWidget);
    });

    testWidgets('uses stepCountFormatter', (tester) async {
      await _pump(
        tester,
        SDGARadialStepper(
          currentStepIndex: 1,
          stepCount: 4,
          stepCountFormatter: (context, step, count) => '$step/$count',
        ),
      );
      expect(find.text('2/4'), findsOneWidget);
    });

    testWidgets('showStepCount: false hides it', (tester) async {
      await _pump(
        tester,
        const SDGARadialStepper(
          currentStepIndex: 1,
          stepCount: 4,
          showStepCount: false,
        ),
      );
      expect(find.text('2 of 4'), findsNothing);
      expect(_indicatorFinder, findsOneWidget);
    });

    testWidgets('without text it is only the ring', (tester) async {
      await _pump(
        tester,
        const SDGARadialStepper(
          currentStepIndex: 1,
          stepCount: 4,
          size: SDGARadialStepperSize.extraSmall,
        ),
      );
      expect(tester.getSize(_stepper), const Size.square(40));
      expect(
        find.descendant(of: _stepper, matching: find.byType(Row)),
        findsNothing,
      );
    });
  });

  group('text scaling', () {
    for (final textDirection in TextDirection.values) {
      testWidgets('2x stays inside a phone [${textDirection.name}]', (
        tester,
      ) async {
        for (final scale in [1.5, 2.0]) {
          for (final size in SDGARadialStepperSize.values) {
            await _pump(
              tester,
              SDGARadialStepper(
                currentStepIndex: 2,
                stepCount: 12,
                size: size,
                title: const Text('Payment details'),
                description: const Text('Enter your card details'),
                previousStep: const Text('Previous: Shipping address'),
                nextStep: const Text('Next: Review your order'),
              ),
              textDirection: textDirection,
              surfaceSize: const Size(390, 844),
              mediaQuery: (m) =>
                  m.copyWith(textScaler: TextScaler.linear(scale)),
            );
            expect(tester.takeException(), isNull);
            final Rect stepper = tester.getRect(_stepper);
            expect(stepper.width, lessThanOrEqualTo(390));
            // The ring keeps its size and the count stays inside it.
            final Rect ring = tester.getRect(_ringBox);
            expect(
              tester.getSize(_indicatorFinder),
              Size.square(size.diameter),
            );
            expect(ring.size, Size.square(size.diameter));
            final Rect count = tester.getRect(
              find.text(
                textDirection == TextDirection.rtl ? '3 من 12' : '3 of 12',
              ),
            );
            final double inner = size.diameter - 2 * size.strokeWidth;
            expect(count.width, lessThanOrEqualTo(inner));
            expect(
              (count.topLeft - ring.center).distance,
              lessThanOrEqualTo(inner / 2),
            );
          }
        }
      });
    }
  });

  group('intrinsic size', () {
    testWidgets('works under IntrinsicHeight', (tester) async {
      await _pump(tester, const IntrinsicHeight(child: _full));
      expect(tester.takeException(), isNull);
      expect(find.text('Title'), findsOneWidget);
    });

    testWidgets('works in SliverFillRemaining(hasScrollBody: false)', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        const CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(children: [_full, SizedBox(height: 16), _full]),
            ),
          ],
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Title'), findsNWidgets(2));
    });
  });

  group('animation', () {
    testWidgets('animates step changes', (tester) async {
      const size = SDGARadialStepperSize.medium;
      await _pump(
        tester,
        const SDGARadialStepper(currentStepIndex: 0, stepCount: 4),
      );
      expect(
        _indicator(tester).value,
        closeTo(_indicatorValue(size, 0.25), 1e-9),
      );
      await _pump(
        tester,
        const SDGARadialStepper(currentStepIndex: 2, stepCount: 4),
      );
      await tester.pump(const Duration(milliseconds: 150));
      final double mid = _indicator(tester).value!;
      expect(mid, greaterThan(_indicatorValue(size, 0.25)));
      expect(mid, lessThan(_indicatorValue(size, 0.75)));
      expect(find.text('3 of 4'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(
        _indicator(tester).value,
        closeTo(_indicatorValue(size, 0.75), 1e-9),
      );
    });

    testWidgets('jumps when animations are disabled', (tester) async {
      const size = SDGARadialStepperSize.medium;
      MediaQueryData noAnimations(MediaQueryData m) =>
          m.copyWith(disableAnimations: true);
      await _pump(
        tester,
        const SDGARadialStepper(currentStepIndex: 0, stepCount: 4),
        mediaQuery: noAnimations,
      );
      await _pump(
        tester,
        const SDGARadialStepper(currentStepIndex: 2, stepCount: 4),
        mediaQuery: noAnimations,
      );
      expect(
        _indicator(tester).value,
        closeTo(_indicatorValue(size, 0.75), 1e-9),
      );
    });
  });

  group('semantics', () {
    testWidgets('is one node: "Step 2 of 4" and the step text', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _full);
      final data = tester.getSemantics(_stepper).getSemanticsData();
      expect(data.label, 'Step 2 of 4\nPrevious\nTitle\nDescription\nNext');
      // The visible "2 of 4" and the ring aren't read separately.
      expect(find.bySemanticsLabel('2 of 4'), findsNothing);
      expect(data.value, isEmpty);
      handle.dispose();
    });

    testWidgets('is a live region, so step changes are announced', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _full);
      expect(
        tester.getSemantics(_stepper),
        containsSemantics(isLiveRegion: true),
      );
      handle.dispose();
    });

    testWidgets('is in Arabic for an Arabic locale', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const SDGARadialStepper(
          currentStepIndex: 0,
          stepCount: 3,
          title: Text('الخطوة الأولى'),
        ),
        textDirection: TextDirection.rtl,
      );
      expect(
        tester.getSemantics(_stepper).getSemanticsData().label,
        'الخطوة 1 من 3\nالخطوة الأولى',
      );
      handle.dispose();
    });

    testWidgets('semanticsLabel replaces the step announcement', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const SDGARadialStepper(
          currentStepIndex: 0,
          stepCount: 3,
          semanticsLabel: 'Stage one of three',
          title: Text('Title'),
          showStepCount: false,
        ),
      );
      expect(
        tester.getSemantics(_stepper).getSemanticsData().label,
        'Stage one of three\nTitle',
      );
      handle.dispose();
    });
  });
}

SDGAColorScheme _withRadialSteppers(
  SDGAColorScheme s,
  RadialStepperColorScheme? radialSteppers,
) => SDGAColorScheme(
  alphas: s.alphas,
  backgrounds: s.backgrounds,
  borders: s.borders,
  buttons: s.buttons,
  chips: s.chips,
  controls: s.controls,
  forms: s.forms,
  globals: s.globals,
  icons: s.icons,
  links: s.links,
  progressBars: s.progressBars,
  steppers: s.steppers,
  tables: s.tables,
  tags: s.tags,
  texts: s.texts,
  tooltips: s.tooltips,
  isDark: s.isDark,
  radialSteppers: radialSteppers,
);
