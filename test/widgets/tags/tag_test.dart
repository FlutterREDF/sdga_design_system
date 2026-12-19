import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

BoxDecoration _decoration(WidgetTester tester, Finder tag) => tester
    .widgetList<Container>(
      find.descendant(of: tag, matching: find.byType(Container)),
    )
    .map((c) => c.decoration)
    .whereType<BoxDecoration>()
    .first;

/// WCAG 2 contrast ratio of [fg] drawn over the opaque [bg].
double _contrast(Color fg, Color bg) {
  final double a = Color.alphaBlend(fg, bg).computeLuminance();
  final double b = bg.computeLuminance();
  return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
}

/// The label's text colour against the tag's background, laid over the page
/// background (ghost and outline tags have none of their own).
Future<double> _labelContrast(
  WidgetTester tester,
  Widget tag,
  Brightness brightness,
) async {
  await pumpSDGA(tester, tag, brightness: brightness);
  final SDGAColorScheme colors = colorsOf(tester);
  final Finder text = find.text('Label');
  final Color fg = tester
      .widget<RichText>(
        find.descendant(of: text, matching: find.byType(RichText)),
      )
      .text
      .style!
      .color!;
  final Color? own = tester
      .widgetList<Container>(
        find.ancestor(of: text, matching: find.byType(Container)),
      )
      .map((c) => c.decoration)
      .whereType<BoxDecoration>()
      .first
      .color;
  final Color page = colors.backgrounds.white;
  return _contrast(fg, own == null ? page : Color.alphaBlend(own, page));
}

void main() {
  // The inverted dot is the DGA translucent white on the coloured fill, the
  // same in both themes; the fill itself carries the status there.
  group('status dot contrast is at least 3:1', () {
    for (final Brightness brightness in Brightness.values) {
      for (final SDGATagStatus status in SDGATagStatus.values) {
        for (final SDGATagStyle style in [
          SDGATagStyle.subtle,
          SDGATagStyle.ghost,
        ]) {
          testWidgets('${brightness.name} ${status.name} ${style.name}', (
            tester,
          ) async {
            await pumpSDGA(
              tester,
              SDGATag.status(
                status: status,
                style: style,
                label: const Text('Label'),
              ),
              brightness: brightness,
            );
            final Color page = colorsOf(tester).backgrounds.white;
            final Color dot =
                (tester
                            .widget<DecoratedBox>(
                              find
                                  .ancestor(
                                    of: find.byWidgetPredicate(
                                      (w) => w is SizedBox && w.width == 10,
                                    ),
                                    matching: find.byType(DecoratedBox),
                                  )
                                  .first,
                            )
                            .decoration
                        as BoxDecoration)
                    .color!;
            final Color? own = _decoration(tester, find.byType(SDGATag)).color;
            final Color bg = own == null ? page : Color.alphaBlend(own, page);
            expect(_contrast(dot, bg), greaterThanOrEqualTo(3));
          });
        }
      }
    }
  });

  group('label text contrast is at least 4.5:1', () {
    for (final Brightness brightness in Brightness.values) {
      for (final SDGATagStatus status in SDGATagStatus.values) {
        for (final SDGATagStyle style in SDGATagStyle.values) {
          testWidgets('${brightness.name} status ${status.name} '
              '${style.name}', (tester) async {
            expect(
              await _labelContrast(
                tester,
                SDGATag.status(
                  status: status,
                  style: style,
                  label: const Text('Label'),
                ),
                brightness,
              ),
              greaterThanOrEqualTo(4.5),
            );
          });
        }
      }
      // onColor tags sit on a coloured surface the app picks, so they are
      // left out: their contrast depends on that surface.
      for (final SDGATagColor color in SDGATagColor.values.where(
        (c) => c != SDGATagColor.onColor,
      )) {
        for (final bool outline in [false, true]) {
          testWidgets('${brightness.name} tag ${color.name}'
              '${outline ? ' outline' : ''}', (tester) async {
            expect(
              await _labelContrast(
                tester,
                SDGATag(
                  color: color,
                  outline: outline,
                  label: const Text('Label'),
                ),
                brightness,
              ),
              greaterThanOrEqualTo(4.5),
            );
          });
        }
        testWidgets('${brightness.name} badge ${color.name}', (tester) async {
          await pumpSDGA(
            tester,
            SDGABadge(color: color, count: 5),
            brightness: brightness,
          );
          final Color fg = tester.widget<Text>(find.text('5')).style!.color!;
          final Color bg = tester
              .widgetList<Container>(
                find.ancestor(
                  of: find.text('5'),
                  matching: find.byType(Container),
                ),
              )
              .map((c) => c.decoration)
              .whereType<BoxDecoration>()
              .first
              .color!;
          expect(_contrast(fg, bg), greaterThanOrEqualTo(4.5));
        });
      }
    }
  });

  testWidgets('status tags are pill-shaped', (tester) async {
    await pumpSDGA(tester, const SDGATag.status(label: Text('OK')));
    expect(
      _decoration(tester, find.byType(SDGATag)).borderRadius,
      const BorderRadius.all(Radius.circular(SDGANumbers.radiusFull)),
    );
  });

  testWidgets('ghost status tags have no background', (tester) async {
    await pumpSDGA(
      tester,
      const SDGATag.status(label: Text('OK'), style: SDGATagStyle.ghost),
    );
    expect(_decoration(tester, find.byType(SDGATag)).color, isNull);
  });

  reviewTestWidgets(
    'Actions L1: customStatus renders like a status tag and honours style',
    (tester) async {
      await pumpSDGA(
        tester,
        const SDGATag.customStatus(
          label: Text('Custom'),
          backgroundColor: Color(0xFF6A1B9A),
          textColor: Color(0xFFFFFFFF),
          dotColor: Color(0xFFFFFFFF),
          style: SDGATagStyle.ghost,
        ),
      );
      final d = _decoration(tester, find.byType(SDGATag));
      expect(d.color, isNull, reason: 'ghost has no background');
      expect(d.border, isNull, reason: 'status tags have no border');
      expect(
        d.borderRadius,
        const BorderRadius.all(Radius.circular(SDGANumbers.radiusFull)),
      );
    },
  );
}
