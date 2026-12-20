import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

/// The painter of the first placeholder under [of] (or anywhere).
CustomPainter _painter(WidgetTester tester, [Finder? of]) => tester
    .widget<CustomPaint>(
      find
          .descendant(
            of: of ?? find.byType(SDGASkeleton),
            matching: find.byType(CustomPaint),
          )
          .first,
    )
    .painter!;

/// The gradient the placeholder paints right now. `gradient` is a public
/// getter on the private painter.
LinearGradient _gradient(WidgetTester tester, [Finder? of]) =>
    // ignore: avoid_dynamic_calls
    (_painter(tester, of) as dynamic).gradient as LinearGradient;

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection? textDirection,
  MediaQueryData Function(MediaQueryData)? mediaQuery,
}) => pumpSDGA(
  tester,
  Center(child: child),
  brightness: brightness,
  textDirection: textDirection,
  mediaQuery: mediaQuery,
);

const Widget _box = SDGASkeletonBox(width: 100, height: 20);

final Finder _sweepMask = find.byWidgetPredicate(
  (w) => w.runtimeType.toString() == '_SweepMask',
);

/// The gradient of the sweep mask right now. `gradient` is a public getter on
/// the private mask widget.
LinearGradient _sweepGradient(WidgetTester tester) =>
    // ignore: avoid_dynamic_calls
    (tester.widget(_sweepMask) as dynamic).gradient as LinearGradient;

/// How far the sweep band is moved, as a fraction of the width.
double _slide(WidgetTester tester) =>
    _sweepGradient(tester).transform!
        .transform(const Rect.fromLTWH(0, 0, 100, 10))!
        .getTranslation()
        .x /
    100;

const Widget _sweep = SDGASkeleton(
  animation: SDGASkeletonAnimation.sweep,
  child: _box,
);

void main() {
  group('colors', () {
    for (final brightness in Brightness.values) {
      testWidgets(
        'default to neutral 200/300/400 at 20% [${brightness.name}]',
        (tester) async {
          await _pump(
            tester,
            const SDGASkeleton(child: _box),
            brightness: brightness,
          );
          final bg = colorsOf(tester).backgrounds;
          expect(_gradient(tester).colors, [
            bg.neutral200.withValues(alpha: 0.2),
            bg.neutral300.withValues(alpha: 0.2),
            bg.neutral400.withValues(alpha: 0.2),
          ]);
        },
      );
    }

    testWidgets('dark mode uses the dark neutral palette', (tester) async {
      await _pump(
        tester,
        const SDGASkeleton(child: _box),
        brightness: Brightness.dark,
      );
      expect(_gradient(tester).colors.first, const Color(0x334D5761));
      expect(_gradient(tester).colors.last, const Color(0x339DA4AE));
    });

    testWidgets('a placeholder without a skeleton uses the defaults', (
      tester,
    ) async {
      await _pump(tester, _box);
      final bg = colorsOf(tester).backgrounds;
      expect(_gradient(tester, find.byType(SDGASkeletonBox)).colors, [
        bg.neutral200.withValues(alpha: 0.2),
        bg.neutral300.withValues(alpha: 0.2),
        bg.neutral400.withValues(alpha: 0.2),
      ]);
    });

    testWidgets('can be overridden', (tester) async {
      const base = Color(0xFF112233);
      const highlight = Color(0xFF445566);
      await _pump(
        tester,
        const SDGASkeleton(
          enabled: false,
          baseColor: base,
          highlightColor: highlight,
          child: _box,
        ),
      );
      expect(_gradient(tester).colors, [
        base,
        Color.lerp(base, highlight, 0.5),
        highlight,
      ]);
    });

    testWidgets('overriding one color keeps the default for the other', (
      tester,
    ) async {
      const base = Color(0xFF112233);
      await _pump(
        tester,
        const SDGASkeleton(enabled: false, baseColor: base, child: _box),
      );
      final bg = colorsOf(tester).backgrounds;
      expect(_gradient(tester).colors.first, base);
      expect(
        _gradient(tester).colors.last,
        bg.neutral400.withValues(alpha: 0.2),
      );
    });
  });

  group('animation', () {
    testWidgets('sweeps Start -> End -> Start over one period', (tester) async {
      await _pump(
        tester,
        const SDGASkeleton(period: Duration(seconds: 2), child: _box),
      );
      final start = _gradient(tester).colors;
      expect(tester.binding.transientCallbackCount, greaterThan(0));

      // Halfway through the period the outer stops have swapped (Figma's
      // "End" state).
      await tester.pump(const Duration(seconds: 1));
      final end = _gradient(tester).colors;
      expect(end.first, start.last);
      expect(end.last, start.first);
      expect(end[1], start[1]);

      // A quarter in, it's between the two.
      await tester.pump(const Duration(milliseconds: 500));
      final between = _gradient(tester).colors;
      expect(between.first, isNot(start.first));
      expect(between.first, isNot(start.last));

      // After a full period it's back at the start.
      await tester.pump(const Duration(milliseconds: 500));
      expect(_gradient(tester).colors, start);
    });

    testWidgets('all placeholders share one animation', (tester) async {
      await _pump(
        tester,
        const SDGASkeleton(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SDGASkeletonCircle(size: 48),
              SDGASkeletonLine(width: 200),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        _gradient(tester, find.byType(SDGASkeletonCircle)).colors,
        _gradient(tester, find.byType(SDGASkeletonLine)).colors,
      );
    });

    testWidgets('stops when disabled', (tester) async {
      await _pump(tester, const SDGASkeleton(enabled: false, child: _box));
      final first = _gradient(tester).colors;
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.pump(const Duration(milliseconds: 700));
      expect(_gradient(tester).colors, first);
    });

    testWidgets('stops and resets when enabled becomes false', (tester) async {
      await _pump(tester, const SDGASkeleton(child: _box));
      final start = _gradient(tester).colors;
      await tester.pump(const Duration(milliseconds: 500));
      expect(_gradient(tester).colors, isNot(start));

      await _pump(tester, const SDGASkeleton(enabled: false, child: _box));
      expect(_gradient(tester).colors, start);
      expect(tester.binding.transientCallbackCount, 0);

      await _pump(tester, const SDGASkeleton(child: _box));
      expect(tester.binding.transientCallbackCount, greaterThan(0));
    });

    testWidgets('is static when the platform asks for reduced motion', (
      tester,
    ) async {
      await _pump(
        tester,
        const SDGASkeleton(child: _box),
        mediaQuery: (data) => data.copyWith(disableAnimations: true),
      );
      final first = _gradient(tester).colors;
      expect(tester.binding.transientCallbackCount, 0);
      await tester.pump(const Duration(milliseconds: 700));
      expect(_gradient(tester).colors, first);
    });

    testWidgets('pauses while TickerMode is off', (tester) async {
      await _pump(
        tester,
        const TickerMode(enabled: false, child: SDGASkeleton(child: _box)),
      );
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('changing the period keeps animating', (tester) async {
      await _pump(tester, const SDGASkeleton(child: _box));
      await _pump(
        tester,
        const SDGASkeleton(period: Duration(seconds: 1), child: _box),
      );
      final start = _gradient(tester).colors;
      await tester.pump(const Duration(milliseconds: 500));
      expect(_gradient(tester).colors.first, start.last);
    });

    testWidgets('stops ticking once removed', (tester) async {
      await _pump(tester, const SDGASkeleton(child: _box));
      expect(tester.binding.transientCallbackCount, greaterThan(0));
      await _pump(tester, const SizedBox());
      expect(tester.binding.transientCallbackCount, 0);
    });
  });

  group('direction', () {
    testWidgets('runs left to right in LTR', (tester) async {
      await _pump(
        tester,
        const SDGASkeleton(child: _box),
        textDirection: TextDirection.ltr,
      );
      expect(_gradient(tester).begin, Alignment.centerLeft);
      expect(_gradient(tester).end, Alignment.centerRight);
    });

    testWidgets('runs right to left in RTL', (tester) async {
      await _pump(
        tester,
        const SDGASkeleton(child: _box),
        textDirection: TextDirection.rtl,
      );
      expect(_gradient(tester).begin, Alignment.centerRight);
      expect(_gradient(tester).end, Alignment.centerLeft);
    });

    testWidgets('a short line starts at the start edge in RTL', (tester) async {
      await _pump(
        tester,
        const SizedBox(width: 200, child: SDGASkeletonLine(widthFactor: 0.5)),
        textDirection: TextDirection.rtl,
      );
      final parent = tester.getRect(find.byType(SDGASkeletonLine));
      final bar = tester.getRect(find.byType(CustomPaint).last);
      expect(bar.width, 100);
      expect(bar.right, parent.right);
    });
  });

  group('sizes', () {
    for (final (size, radius) in [
      (24.0, 2.0),
      (48.0, 2.0),
      (64.0, 4.0),
      (80.0, 4.0),
      (120.0, 8.0),
      (170.0, 8.0),
      (240.0, 16.0),
    ]) {
      testWidgets('square $size has ${radius}px corners', (tester) async {
        await _pump(tester, SDGASkeletonBox.square(size: size));
        expect(tester.getSize(find.byType(SDGASkeletonBox)), Size.square(size));
        // ignore: avoid_dynamic_calls
        final BorderRadius r = (_painter(
          tester,
          find.byType(SDGASkeletonBox),
        ) as dynamic).borderRadius;
        expect(r, BorderRadius.circular(radius));
      });

      testWidgets('circle $size', (tester) async {
        await _pump(tester, SDGASkeletonCircle(size: size));
        expect(
          tester.getSize(find.byType(SDGASkeletonCircle)),
          Size.square(size),
        );
      });
    }

    for (final (size, short, expected, radius) in [
      (SDGAWidgetSize.large, false, const Size(320, 40), 4.0),
      (SDGAWidgetSize.medium, false, const Size(320, 32), 4.0),
      (SDGAWidgetSize.small, false, const Size(320, 24), 4.0),
      (SDGAWidgetSize.large, true, const Size(90, 40), 8.0),
      (SDGAWidgetSize.medium, true, const Size(75, 32), 8.0),
      (SDGAWidgetSize.small, true, const Size(59, 24), 8.0),
    ]) {
      testWidgets(
        'rectangle ${size.name} ${short ? 'short' : 'long'} is $expected',
        (tester) async {
          await _pump(
            tester,
            SDGASkeletonBox.rectangle(size: size, short: short),
          );
          final finder = find.byType(SDGASkeletonBox);
          expect(tester.getSize(finder), expected);
          // ignore: avoid_dynamic_calls
          final BorderRadius r =
              (_painter(tester, finder) as dynamic).borderRadius;
          expect(r, BorderRadius.circular(radius));
        },
      );
    }

    testWidgets('rectangle width can be overridden', (tester) async {
      await _pump(
        tester,
        const SDGASkeletonBox.rectangle(size: SDGAWidgetSize.small, width: 150),
      );
      expect(tester.getSize(find.byType(SDGASkeletonBox)), const Size(150, 24));
    });

    testWidgets('a box without a size fills its parent', (tester) async {
      await _pump(
        tester,
        const SizedBox(width: 200, height: 50, child: SDGASkeletonBox()),
      );
      expect(tester.getSize(find.byType(SDGASkeletonBox)), const Size(200, 50));
    });

    testWidgets('a box without a size falls back where unbounded', (
      tester,
    ) async {
      await _pump(
        tester,
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SDGASkeletonBox(key: Key('free'), height: 20),
            SDGASkeletonBox(key: Key('sized'), width: 400, height: 20),
          ],
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byKey(const Key('free'))),
        const Size(320, 20),
      );
      // A set width isn't limited.
      expect(
        tester.getSize(find.byKey(const Key('sized'))),
        const Size(400, 20),
      );
      await _pump(
        tester,
        const SingleChildScrollView(
          child: SizedBox(width: 100, child: SDGASkeletonBox()),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(SDGASkeletonBox)), const Size(100, 40));
    });

    testWidgets('a line without a width falls back to 320px in a row', (
      tester,
    ) async {
      await _pump(
        tester,
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SDGASkeletonLine(key: Key('line')),
            SDGASkeletonLine(
              key: Key('paragraph'),
              lines: 2,
              lastLineWidthFactor: 0.5,
            ),
            SDGASkeletonLine(key: Key('factor'), widthFactor: 0.5),
          ],
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byKey(const Key('line'))).width, 320);
      expect(tester.getSize(find.byKey(const Key('paragraph'))).width, 320);
      final bars = find.descendant(
        of: find.byKey(const Key('paragraph')),
        matching: find.byType(CustomPaint),
      );
      expect(tester.getSize(bars.at(1)).width, 160);
      expect(tester.getSize(find.byKey(const Key('factor'))).width, 160);
    });

    for (final (size, height) in [
      (SDGASkeletonLineSize.large, 22.0),
      (SDGASkeletonLineSize.small, 14.0),
    ]) {
      testWidgets('line ${size.name} is ${height}px high and fills the width', (
        tester,
      ) async {
        await _pump(
          tester,
          SizedBox(width: 277, child: SDGASkeletonLine(size: size)),
        );
        expect(
          tester.getSize(find.byType(SDGASkeletonLine)),
          Size(277, height),
        );
      });
    }

    testWidgets('a paragraph has 12px between lines and a shorter last line', (
      tester,
    ) async {
      await _pump(
        tester,
        const SizedBox(
          width: 200,
          child: SDGASkeletonLine(lines: 3, lastLineWidthFactor: 0.5),
        ),
      );
      final bars = find.descendant(
        of: find.byType(SDGASkeletonLine),
        matching: find.byType(CustomPaint),
      );
      expect(bars, findsNWidgets(3));
      expect(
        tester.getSize(find.byType(SDGASkeletonLine)).height,
        3 * 22 + 2 * 12,
      );
      expect(tester.getSize(bars.at(0)).width, 200);
      expect(tester.getSize(bars.at(2)).width, 100);
      expect(
        tester.getTopLeft(bars.at(1)).dy - tester.getBottomLeft(bars.at(0)).dy,
        12,
      );
    });

    testWidgets('line width and widthFactor', (tester) async {
      await _pump(
        tester,
        const SizedBox(
          width: 300,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SDGASkeletonLine(key: Key('w'), width: 67),
              SDGASkeletonLine(key: Key('f'), widthFactor: 0.5),
            ],
          ),
        ),
      );
      expect(tester.getSize(find.byKey(const Key('w'))).width, 67);
      expect(tester.getSize(find.byKey(const Key('f'))).width, 150);
    });

    testWidgets('a text line takes the height of the text', (tester) async {
      const style = SDGATextStyles.textMediumRegular;
      await _pump(
        tester,
        const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SDGASkeletonLine.text(key: Key('line'), style: style, lines: 2),
            Text('Text\nText', key: Key('text'), style: style),
          ],
        ),
      );
      final line = tester.getSize(find.byKey(const Key('line')));
      final text = tester.getSize(find.byKey(const Key('text')));
      expect(line.height, text.height);
      // Each bar is as high as the font size.
      final bar = find
          .descendant(
            of: find.byKey(const Key('line')),
            matching: find.byType(CustomPaint),
          )
          .first;
      expect(tester.getSize(bar).height, style.fontSize);
    });

    testWidgets('a text line with sample text is as wide as the text', (
      tester,
    ) async {
      const style = SDGATextStyles.textMediumRegular;
      await _pump(
        tester,
        const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SDGASkeletonLine.text(
              key: Key('line'),
              style: style,
              text: 'Hello world',
            ),
            Text('Hello world', key: Key('text'), style: style),
          ],
        ),
      );
      expect(
        tester.getSize(find.byKey(const Key('line'))),
        tester.getSize(find.byKey(const Key('text'))),
      );
    });

    testWidgets('a text line follows the text scale', (tester) async {
      const style = SDGATextStyles.textMediumRegular;
      await _pump(
        tester,
        const SDGASkeletonLine.text(style: style, text: 'Hello'),
        mediaQuery: (data) =>
            data.copyWith(textScaler: const TextScaler.linear(2)),
      );
      final bar = find
          .descendant(
            of: find.byType(SDGASkeletonLine),
            matching: find.byType(CustomPaint),
          )
          .first;
      expect(tester.getSize(bar).height, style.fontSize! * 2);
    });
  });

  group('sweep', () {
    testWidgets('masks the whole child with srcIn', (tester) async {
      await _pump(tester, _sweep);
      final mask = tester.widget<ShaderMask>(
        find.descendant(
          of: find.byType(SDGASkeleton),
          matching: find.byType(ShaderMask),
        ),
      );
      expect(mask.blendMode, BlendMode.srcIn);
      expect(
        find.descendant(
          of: find.byType(ShaderMask),
          matching: find.byType(SDGASkeletonBox),
        ),
        findsOneWidget,
      );
    });

    testWidgets('back-and-forth has no mask', (tester) async {
      await _pump(tester, const SDGASkeleton(child: _box));
      expect(_sweepMask, findsNothing);
      expect(find.byType(ShaderMask), findsNothing);
    });

    testWidgets('masks any widget, not only the shapes', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const SDGASkeleton(
          animation: SDGASkeletonAnimation.sweep,
          child: Text('Silhouette'),
        ),
      );
      expect(
        find.descendant(
          of: find.byType(ShaderMask),
          matching: find.text('Silhouette'),
        ),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Silhouette'), findsNothing);
      handle.dispose();
    });

    for (final brightness in Brightness.values) {
      testWidgets('defaults to neutral 100 and 25 [${brightness.name}]', (
        tester,
      ) async {
        await _pump(tester, _sweep, brightness: brightness);
        final bg = colorsOf(tester).backgrounds;
        expect(_sweepGradient(tester).colors, [
          bg.neutral100,
          bg.neutral25,
          bg.neutral100,
        ]);
        expect(_sweepGradient(tester).stops, [0.35, 0.5, 0.65]);
        // The placeholders paint a solid base under the mask.
        expect(_gradient(tester).colors, [
          bg.neutral100,
          bg.neutral100,
          bg.neutral100,
        ]);
      });
    }

    testWidgets('dark mode uses neutral 800 and 950', (tester) async {
      await _pump(tester, _sweep, brightness: Brightness.dark);
      final colors = _sweepGradient(tester).colors;
      expect(colors[0], const Color(0xFF1F2A37));
      expect(colors[1], colorsOf(tester).backgrounds.neutral25);
      expect(
        colors[1].computeLuminance(),
        lessThan(colors[0].computeLuminance()),
      );
    });

    testWidgets('colors can be overridden', (tester) async {
      const base = Color(0xFF112233);
      const highlight = Color(0xFF445566);
      await _pump(
        tester,
        const SDGASkeleton(
          animation: SDGASkeletonAnimation.sweep,
          baseColor: base,
          highlightColor: highlight,
          child: _box,
        ),
      );
      expect(_sweepGradient(tester).colors, [base, highlight, base]);
      expect(_gradient(tester).colors.first, base);
    });

    testWidgets('sweeps start to end over 1.5s by default', (tester) async {
      await _pump(tester, _sweep, textDirection: TextDirection.ltr);
      expect(_slide(tester), -1);
      await tester.pump(const Duration(milliseconds: 750));
      expect(_slide(tester), moreOrLessEquals(0));
      await tester.pump(const Duration(milliseconds: 375));
      expect(_slide(tester), moreOrLessEquals(0.5));
      expect(_sweepGradient(tester).begin, Alignment.centerLeft);
    });

    testWidgets('sweeps right to left in RTL', (tester) async {
      await _pump(tester, _sweep, textDirection: TextDirection.rtl);
      expect(_sweepGradient(tester).begin, Alignment.centerRight);
      expect(_slide(tester), 1);
      await tester.pump(const Duration(milliseconds: 1125));
      expect(_slide(tester), moreOrLessEquals(-0.5));
    });

    testWidgets('period overrides the sweep default', (tester) async {
      await _pump(
        tester,
        const SDGASkeleton(
          animation: SDGASkeletonAnimation.sweep,
          period: Duration(seconds: 1),
          child: _box,
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(_slide(tester), moreOrLessEquals(0));
    });

    testWidgets('is static when disabled', (tester) async {
      await _pump(
        tester,
        const SDGASkeleton(
          animation: SDGASkeletonAnimation.sweep,
          enabled: false,
          child: _box,
        ),
      );
      expect(tester.binding.transientCallbackCount, 0);
      final first = _sweepGradient(tester);
      await tester.pump(const Duration(milliseconds: 700));
      expect(_sweepGradient(tester), first);
      // The band is off the edge, so the placeholders show the base color.
      expect(_slide(tester), -1);
    });

    testWidgets('is static with reduced motion', (tester) async {
      await _pump(
        tester,
        _sweep,
        mediaQuery: (data) => data.copyWith(disableAnimations: true),
      );
      expect(tester.binding.transientCallbackCount, 0);
      await tester.pump(const Duration(milliseconds: 700));
      expect(_slide(tester), -1);
    });

    testWidgets('switching modes keeps one running animation', (tester) async {
      await _pump(tester, const SDGASkeleton(child: _box));
      await _pump(tester, _sweep);
      expect(tester.binding.transientCallbackCount, 1);
      await tester.pump(const Duration(milliseconds: 750));
      expect(_slide(tester), isNot(-1));
    });
  });

  group('semantics', () {
    testWidgets('hides the placeholders and their content', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const SDGASkeleton(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [_box, Text('Hidden')],
          ),
        ),
      );
      expect(find.bySemanticsLabel('Hidden'), findsNothing);
      handle.dispose();
    });

    testWidgets('announces semanticLabel as one node', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const SDGASkeleton(
          semanticLabel: 'Loading',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [_box, Text('Hidden')],
          ),
        ),
      );
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      expect(find.bySemanticsLabel('Hidden'), findsNothing);
      expect(
        tester.getSemantics(find.byType(SDGASkeleton)),
        matchesSemantics(label: 'Loading'),
      );
      handle.dispose();
    });
  });
}
