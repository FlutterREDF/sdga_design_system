import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

final Finder _bar = find.byType(SDGACircularProgressBar);

CircularProgressIndicator _indicator(WidgetTester tester) =>
    tester.widget<CircularProgressIndicator>(
      find.descendant(
        of: _bar,
        matching: find.byType(CircularProgressIndicator),
      ),
    );

/// The angle of the half-cap that the widget adds at each end of the arc.
double _capAngle(SDGACircularProgressBarSize size) =>
    size.strokeWidth / 2 / ((size.diameter - size.strokeWidth) / 2);

/// The value the indicator gets for [value], after the cap compensation.
double _indicatorValue(SDGACircularProgressBarSize size, double value) =>
    value >= 1 ? 1 : math.max(0.001, value - _capAngle(size) / math.pi);

Future<void> _pump(
  WidgetTester tester,
  Widget bar, {
  Brightness brightness = Brightness.light,
  TextDirection? textDirection,
  MediaQueryData Function(MediaQueryData)? mediaQuery,
}) => pumpSDGA(
  tester,
  Center(child: bar),
  brightness: brightness,
  textDirection: textDirection,
  mediaQuery: mediaQuery,
);

/// Records the arcs painted by the bar as (rect, paint) pairs.
List<(Rect, Paint)> _arcs(WidgetTester tester) {
  final arcs = <(Rect, Paint)>[];
  expect(
    _bar,
    paints..everything((Symbol method, List<dynamic> args) {
      if (method == #drawArc) arcs.add((args[0] as Rect, args[4] as Paint));
      return true;
    }),
  );
  return arcs;
}

void main() {
  group('size', () {
    for (final (size, stroke, labelSize, iconSize) in [
      (SDGACircularProgressBarSize.extraSmall, 4.0, 14.0, 24.0),
      (SDGACircularProgressBarSize.small, 7.0, 18.0, 32.0),
      (SDGACircularProgressBarSize.medium, 10.0, 24.0, 40.0),
      (SDGACircularProgressBarSize.large, 14.0, 30.0, 48.0),
      (SDGACircularProgressBarSize.extraLarge, 20.0, 36.0, 64.0),
    ]) {
      testWidgets('${size.name} is ${size.diameter}px', (tester) async {
        expect(size.strokeWidth, stroke);
        await _pump(tester, SDGACircularProgressBar(value: 0.5, size: size));
        expect(tester.getSize(_bar), Size.square(size.diameter));
        expect(_indicator(tester).strokeWidth, stroke);
        final style = tester
            .widget<RichText>(
              find.descendant(
                of: find.text('50%'),
                matching: find.byType(RichText),
              ),
            )
            .text
            .style!;
        expect(style.fontSize, labelSize);
        expect(style.fontWeight, FontWeight.w700);

        await _pump(
          tester,
          SDGACircularProgressBar(
            value: 1,
            size: size,
            style: SDGACircularProgressBarStyle.success,
          ),
        );
        expect(
          tester.getSize(find.byType(SDGAFeedbackIcon)),
          Size.square(iconSize),
        );
      });
    }

    for (final (size, fontSize) in [
      (SDGACircularProgressBarSize.medium, 14.0),
      (SDGACircularProgressBarSize.large, 16.0),
      (SDGACircularProgressBarSize.extraLarge, 20.0),
    ]) {
      testWidgets('${size.name} caption is ${fontSize}px regular', (
        tester,
      ) async {
        await _pump(
          tester,
          SDGACircularProgressBar(
            value: 0.5,
            size: size,
            caption: const Text('Users'),
          ),
        );
        final style = tester
            .widget<RichText>(
              find.descendant(
                of: find.text('Users'),
                matching: find.byType(RichText),
              ),
            )
            .text
            .style!;
        expect(style.fontSize, fontSize);
        expect(style.fontWeight, FontWeight.w400);
      });
    }

    test('extraSmall and small sizes reject a caption', () {
      for (final size in [
        SDGACircularProgressBarSize.extraSmall,
        SDGACircularProgressBarSize.small,
      ]) {
        expect(size.supportsCaption, isFalse);
        expect(
          () => SDGACircularProgressBar(size: size, caption: const Text('x')),
          throwsAssertionError,
        );
      }
    });

    testWidgets('the ring stays inside its box', (tester) async {
      for (final size in SDGACircularProgressBarSize.values) {
        await _pump(tester, SDGACircularProgressBar(value: 0.7, size: size));
        final arcs = _arcs(tester);
        expect(arcs, hasLength(2));
        for (final (rect, paint) in arcs) {
          expect(paint.strokeWidth, size.strokeWidth);
          expect(rect.width + paint.strokeWidth, closeTo(size.diameter, 0.01));
        }
      }
    });
  });

  group('colors', () {
    for (final brightness in Brightness.values) {
      for (final style in SDGACircularProgressBarStyle.values) {
        testWidgets('${style.name} [${brightness.name}]', (tester) async {
          await _pump(
            tester,
            SDGACircularProgressBar(
              value: 0.5,
              size: SDGACircularProgressBarSize.medium,
              style: style,
              caption: const Text('Users'),
            ),
            brightness: brightness,
          );
          final colors = colorsOf(tester);
          final (Color arc, Color caption) = switch (style) {
            SDGACircularProgressBarStyle.primary => (
              colors.backgrounds.primary,
              colors.texts.primaryParagraph,
            ),
            SDGACircularProgressBarStyle.neutral => (
              colors.progressBars.fillNeutral,
              colors.texts.primaryParagraph,
            ),
            SDGACircularProgressBarStyle.success => (
              colors.backgrounds.success,
              colors.texts.success,
            ),
            SDGACircularProgressBarStyle.error => (
              colors.backgrounds.error,
              colors.texts.error,
            ),
          };
          final arcs = _arcs(tester);
          expect(
            arcs.first.$2.color,
            isSameColorAs(colors.backgrounds.neutral100),
          );
          expect(arcs.last.$2.color, isSameColorAs(arc));
          expect(arcs.last.$2.strokeCap, StrokeCap.round);
          expect(
            tester
                .widget<RichText>(
                  find.descendant(
                    of: find.text('Users'),
                    matching: find.byType(RichText),
                  ),
                )
                .text
                .style
                ?.color,
            caption,
          );
        });
      }
    }

    testWidgets('percentage uses the paragraph text color', (tester) async {
      await _pump(
        tester,
        const SDGACircularProgressBar(value: 0.5),
        brightness: Brightness.dark,
      );
      expect(
        tester
            .widget<RichText>(
              find.descendant(
                of: find.text('50%'),
                matching: find.byType(RichText),
              ),
            )
            .text
            .style
            ?.color,
        colorsOf(tester).texts.primaryParagraph,
      );
    });

    testWidgets('a full ring is drawn whole, a tiny value as a dot', (
      tester,
    ) async {
      await _pump(tester, const SDGACircularProgressBar(value: 1));
      expect(_indicator(tester).value, 1);
      await _pump(tester, const SDGACircularProgressBar(value: 0.01));
      await tester.pumpAndSettle();
      expect(_indicator(tester).value, 0.001);
      expect(_arcs(tester), hasLength(2));
    });

    testWidgets('no arc is painted at 0', (tester) async {
      await _pump(tester, const SDGACircularProgressBar(value: 0));
      expect(_indicator(tester).color, const Color(0x00000000));
      expect(find.text('0%'), findsOneWidget);
    });
  });

  group('geometry', () {
    // The painted value arc, in the bar's own frame: its start and end
    // angles including the round caps (0 is 3 o'clock, clockwise positive).
    (double, double) visibleArc(
      WidgetTester tester,
      SDGACircularProgressBarSize size,
    ) {
      final Matrix4 rotate = tester
          .widgetList<Transform>(
            find.descendant(of: _bar, matching: find.byType(Transform)),
          )
          .last
          .transform;
      final double turn = math.atan2(rotate.storage[1], rotate.storage[0]);
      final arcs = <(double, double)>[];
      expect(
        _bar,
        paints..everything((Symbol method, List<dynamic> args) {
          if (method == #drawArc) {
            arcs.add((args[1] as double, args[2] as double));
          }
          return true;
        }),
      );
      final (double start, double sweep) = arcs.last;
      final double cap = _capAngle(size);
      return (turn + start - cap, turn + start + sweep + cap);
    }

    for (final size in SDGACircularProgressBarSize.values) {
      testWidgets('${size.name}: 0%, 50% and 100% land on the right angles', (
        tester,
      ) async {
        await _pump(tester, SDGACircularProgressBar(value: 0, size: size));
        expect(_indicator(tester).color, const Color(0x00000000));

        await _pump(tester, SDGACircularProgressBar(value: 0.5, size: size));
        await tester.pumpAndSettle();
        final (double start, double end) = visibleArc(tester, size);
        // From 9 o'clock to 3 o'clock, over the top.
        expect(start, closeTo(-math.pi, 1e-6));
        expect(end, closeTo(0, 0.002));

        await _pump(tester, SDGACircularProgressBar(value: 1, size: size));
        await tester.pumpAndSettle();
        // A full ring, drawn whole: no shortened arc meeting at its caps.
        expect(_indicator(tester).value, 1);
        final (double fullStart, double fullEnd) = visibleArc(tester, size);
        expect(fullEnd - fullStart, greaterThan(2 * math.pi));
      });
    }

    testWidgets('ignores Material 3 track gap, padding and theme strokes', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        ProgressIndicatorTheme(
          data: const ProgressIndicatorThemeData(
            // ignore: deprecated_member_use
            year2023: false,
            trackGap: 8,
            circularTrackPadding: EdgeInsets.all(12),
            strokeWidth: 2,
            strokeCap: StrokeCap.butt,
          ),
          child: const Center(child: SDGACircularProgressBar(value: 0.5)),
        ),
      );
      const size = SDGACircularProgressBarSize.extraLarge;
      final arcs = _arcs(tester);
      // A track gap would split the track and flip the canvas.
      expect(arcs, hasLength(2));
      for (final (rect, paint) in arcs) {
        expect(rect, const Rect.fromLTWH(10, 10, 180, 180));
        expect(paint.strokeWidth, size.strokeWidth);
      }
      expect(arcs.last.$2.strokeCap, StrokeCap.round);
      expect(tester.getSize(_bar), Size.square(size.diameter));
    });

    for (final textDirection in TextDirection.values) {
      testWidgets(
        'starts at 9 o\'clock, mirrored in RTL [${textDirection.name}]',
        (tester) async {
          const size = SDGACircularProgressBarSize.large;
          await _pump(
            tester,
            const SDGACircularProgressBar(value: 0.5, size: size),
            textDirection: textDirection,
          );
          final transforms = tester
              .widgetList<Transform>(
                find.descendant(of: _bar, matching: find.byType(Transform)),
              )
              .toList();
          expect(transforms, hasLength(2));
          final Matrix4 flip = transforms[0].transform;
          final Matrix4 rotate = transforms[1].transform;
          expect(flip.storage[0], textDirection == TextDirection.rtl ? -1 : 1);
          final double angle = math.atan2(rotate.storage[1], rotate.storage[0]);
          expect(angle, closeTo(-math.pi / 2 + _capAngle(size), 1e-9));
          // The arc is shortened by a cap at each end, so its round ends land
          // exactly on the value.
          expect(
            _indicator(tester).value,
            closeTo(_indicatorValue(size, 0.5), 1e-9),
          );
        },
      );
    }
  });

  group('label', () {
    testWidgets('shows the rounded, clamped percentage', (tester) async {
      await _pump(tester, const SDGACircularProgressBar(value: 0.426));
      expect(find.text('43%'), findsOneWidget);
      await _pump(tester, const SDGACircularProgressBar(value: 1.3));
      await tester.pumpAndSettle();
      expect(find.text('100%'), findsOneWidget);
      await _pump(tester, const SDGACircularProgressBar(value: -1));
      await tester.pumpAndSettle();
      expect(find.text('0%'), findsOneWidget);
    });

    for (final style in [
      SDGACircularProgressBarStyle.success,
      SDGACircularProgressBarStyle.error,
    ]) {
      testWidgets('${style.name} always draws a full ring', (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, SDGACircularProgressBar(value: 0.3, style: style));
        expect(_indicator(tester).value, 1);
        // Screen readers still hear the real value.
        expect(tester.getSemantics(_bar).getSemanticsData().value, '30');
        expect(find.text('30%'), findsNothing);

        // Without a value, no number is announced (an error isn't "100%"),
        // but the label still is.
        await _pump(
          tester,
          SDGACircularProgressBar(style: style, semanticsLabel: 'Upload'),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(_indicator(tester).value, 1);
        final data = tester.getSemantics(_bar).getSemanticsData();
        expect(data.value, isEmpty);
        expect(data.label, contains('Upload'));
        expect(find.byType(SDGAFeedbackIcon), findsOneWidget);
        handle.dispose();
      });
    }

    testWidgets('success and error show a feedback icon', (tester) async {
      for (final (style, type) in [
        (SDGACircularProgressBarStyle.success, SDGAFeedbackIconType.success),
        (SDGACircularProgressBarStyle.error, SDGAFeedbackIconType.error),
      ]) {
        await _pump(tester, SDGACircularProgressBar(value: 1, style: style));
        expect(find.text('100%'), findsNothing);
        expect(
          tester.widget<SDGAFeedbackIcon>(find.byType(SDGAFeedbackIcon)).type,
          type,
        );
      }
    });

    testWidgets('a custom label replaces the default one', (tester) async {
      await _pump(
        tester,
        const SDGACircularProgressBar(
          value: 0.6,
          style: SDGACircularProgressBarStyle.success,
          label: Text('3/5'),
        ),
      );
      expect(find.text('3/5'), findsOneWidget);
      expect(find.byType(SDGAFeedbackIcon), findsNothing);
    });

    testWidgets('showLabel: false hides it but keeps the caption', (
      tester,
    ) async {
      await _pump(
        tester,
        const SDGACircularProgressBar(
          value: 0.5,
          showLabel: false,
          caption: Text('Users'),
        ),
      );
      expect(find.text('50%'), findsNothing);
      expect(find.text('Users'), findsOneWidget);
    });

    for (final textDirection in TextDirection.values) {
      testWidgets(
        'stays inside the ring at a 3x text scale [${textDirection.name}]',
        (tester) async {
          for (final size in SDGACircularProgressBarSize.values) {
            await _pump(
              tester,
              SDGACircularProgressBar(
                value: 1,
                size: size,
                caption: size.supportsCaption
                    ? const Text('A rather long caption for active users')
                    : null,
              ),
              textDirection: textDirection,
              mediaQuery: (m) =>
                  m.copyWith(textScaler: const TextScaler.linear(3)),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            final Rect ring = tester.getRect(_bar);
            final double inner = size.diameter - 2 * size.strokeWidth;
            final Rect content = tester.getRect(
              find.descendant(of: _bar, matching: find.byType(Column)),
            );
            // The content box is scaled into the inner circle.
            final Offset corner = content.topLeft - ring.center;
            expect(content.width, lessThanOrEqualTo(inner));
            expect(
              corner.distance,
              lessThanOrEqualTo(inner / 2 * 0.8 * math.sqrt2 + 0.01),
            );
          }
        },
      );
    }
  });

  group('indeterminate', () {
    testWidgets('spins without a label when value is null', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const SDGACircularProgressBar(semanticsLabel: 'Loading'),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.textContaining('%'), findsNothing);
      expect(_indicator(tester).value, isNull);
      final node = tester.getSemantics(find.bySemanticsLabel('Loading'));
      expect(node.getSemanticsData().role, SemanticsRole.loadingSpinner);
      handle.dispose();
    });

    testWidgets('pauses with reduced motion, like SDGAProgressBar', (
      tester,
    ) async {
      await _pump(
        tester,
        const SDGACircularProgressBar(),
        mediaQuery: (m) => m.copyWith(disableAnimations: true),
      );
      // A stopped controller is passed and the tickers below are muted.
      final controller = _indicator(tester).controller;
      expect(controller, isNotNull);
      expect(controller!.isAnimating, isFalse);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('spins without reduced motion', (tester) async {
      await _pump(tester, const SDGACircularProgressBar());
      expect(_indicator(tester).controller, isNull);
      expect(tester.binding.hasScheduledFrame, isTrue);
    });
  });

  group('animation', () {
    testWidgets('animates value changes', (tester) async {
      const size = SDGACircularProgressBarSize.extraLarge;
      await _pump(tester, const SDGACircularProgressBar(value: 0.2));
      // No animation on the first frame.
      expect(
        _indicator(tester).value,
        closeTo(_indicatorValue(size, 0.2), 1e-9),
      );
      await _pump(tester, const SDGACircularProgressBar(value: 0.8));
      await tester.pump(const Duration(milliseconds: 150));
      final double mid = _indicator(tester).value!;
      expect(mid, greaterThan(_indicatorValue(size, 0.2)));
      expect(mid, lessThan(_indicatorValue(size, 0.8)));
      // The label shows the new value straight away.
      expect(find.text('80%'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(
        _indicator(tester).value,
        closeTo(_indicatorValue(size, 0.8), 1e-9),
      );
    });

    testWidgets('jumps when animations are disabled', (tester) async {
      const size = SDGACircularProgressBarSize.extraLarge;
      MediaQueryData noAnimations(MediaQueryData m) =>
          m.copyWith(disableAnimations: true);
      await _pump(
        tester,
        const SDGACircularProgressBar(value: 0.2),
        mediaQuery: noAnimations,
      );
      await _pump(
        tester,
        const SDGACircularProgressBar(value: 0.8),
        mediaQuery: noAnimations,
      );
      expect(
        _indicator(tester).value,
        closeTo(_indicatorValue(size, 0.8), 1e-9),
      );
    });
  });

  group('semantics', () {
    testWidgets('is one progress bar node with the caption as its label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const SDGACircularProgressBar(
          value: 0.5,
          caption: Text('Active users'),
        ),
      );
      final data = tester.getSemantics(_bar).getSemanticsData();
      expect(data.role, SemanticsRole.progressBar);
      expect(data.value, '50');
      expect(data.label, 'Active users');
      // The visible "50%" isn't read a second time.
      expect(data.label, isNot(contains('50')));
      handle.dispose();
    });

    testWidgets('combines semanticsLabel and caption', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const SDGACircularProgressBar(
          value: 0.25,
          semanticsLabel: 'Upload',
          semanticsValue: '30',
          caption: Text('Files'),
        ),
      );
      final data = tester.getSemantics(_bar).getSemanticsData();
      expect(data.label, contains('Upload'));
      expect(data.label, contains('Files'));
      expect(data.value, '30');
      handle.dispose();
    });

    testWidgets('drops a trailing "%" from semanticsValue', (tester) async {
      // Flutter 3.41's progress-bar semantics check rejects "30%".
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const SDGACircularProgressBar(value: 0.25, semanticsValue: '30%'),
      );
      expect(tester.getSemantics(_bar).getSemanticsData().value, '30');
      handle.dispose();
    });

    testWidgets('reports the target value while animating', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, const SDGACircularProgressBar(value: 0.1));
      await _pump(tester, const SDGACircularProgressBar(value: 0.9));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getSemantics(_bar).getSemanticsData().value, '90');
      handle.dispose();
    });
  });
}
