import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

BoxDecoration _decoration(WidgetTester tester) =>
    tester
            .widget<DecoratedBox>(
              find.descendant(
                of: find.byType(SDGAPlaceholder),
                matching: find.byType(DecoratedBox),
              ),
            )
            .decoration
        as BoxDecoration;

TextStyle _messageStyle(WidgetTester tester, String text) => tester
    .widget<RichText>(
      find.descendant(of: find.text(text), matching: find.byType(RichText)),
    )
    .text
    .style!;

void main() {
  group('Figma', () {
    for (final brightness in Brightness.values) {
      testWidgets('uses the primary tokens (${brightness.name})', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          const SDGAPlaceholder(),
          brightness: brightness,
          settle: true,
        );
        final colors = colorsOf(tester);
        final decoration = _decoration(tester);
        expect(decoration.color, colors.backgrounds.primary50);
        expect(
          decoration.borderRadius,
          const BorderRadius.all(Radius.circular(4)),
        );
        final border = decoration.border! as SDGADashedBorder;
        expect(border.border.color, colors.borders.primary);
        expect(border.border.width, 1);
        expect(border.circularInterval, const [2.0, 2.0]);
        expect(_messageStyle(tester, 'CONTENT').color, colors.texts.primary);
      });
    }

    testWidgets('message is 14px semi-bold, or 10px regular when dense', (
      tester,
    ) async {
      await pumpSDGA(tester, const SDGAPlaceholder());
      var style = _messageStyle(tester, 'CONTENT');
      expect(style.fontSize, 14);
      expect(style.fontWeight, FontWeight.w600);
      await pumpSDGA(tester, const SDGAPlaceholder(dense: true));
      style = _messageStyle(tester, 'CONTENT');
      expect(style.fontSize, 10);
      expect(style.fontWeight, FontWeight.w400);
    });

    for (final direction in TextDirection.values) {
      testWidgets('centres a long message inside 16px padding '
          '(${direction.name})', (tester) async {
        const message =
            'SWAP WITH CONTENT COMPONENT\n'
            'استبدل هذا العنصر بأي عنصر آخر';
        await pumpSDGA(
          tester,
          const Center(
            child: SizedBox(
              width: 200,
              height: 200,
              child: SDGAPlaceholder(message: message),
            ),
          ),
          textDirection: direction,
        );
        final box = tester.getRect(find.byType(SDGAPlaceholder));
        final text = tester.getRect(find.text(message));
        expect(text.left - box.left, greaterThanOrEqualTo(16));
        expect(box.right - text.right, greaterThanOrEqualTo(16));
        expect(text.center.dx, moreOrLessEquals(box.center.dx, epsilon: 0.5));
        expect(
          tester.widget<Text>(find.text(message)).textAlign,
          TextAlign.center,
        );
      });
    }

    testWidgets('does not overflow at 2x text', (tester) async {
      await pumpSDGA(
        tester,
        ListView(children: const [SDGAPlaceholder(fallbackHeight: 120)]),
        mediaQuery: (m) => m.copyWith(textScaler: const TextScaler.linear(2)),
      );
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('placeholder shows its message', (tester) async {
    await pumpSDGA(tester, const SDGAPlaceholder(message: 'MAP'));
    expect(find.text('MAP'), findsOneWidget);
  });

  reviewTestWidgets(
    'Actions L9: fallbackHeight above 280 is used when unbounded',
    (tester) async {
      await pumpSDGA(
        tester,
        ListView(children: const [SDGAPlaceholder(fallbackHeight: 400)]),
      );
      expect(tester.getSize(find.byType(SDGAPlaceholder)).height, 400);
    },
  );

  testWidgets('Actions L9: placeholder fills a bounded slot', (tester) async {
    await pumpSDGA(
      tester,
      const Center(
        child: SizedBox(width: 300, height: 500, child: SDGAPlaceholder()),
      ),
    );
    expect(tester.getSize(find.byType(SDGAPlaceholder)), const Size(300, 500));
  });

  testWidgets('Actions L9: placeholder colours follow the dark theme', (
    tester,
  ) async {
    Color? fill() =>
        (tester
                    .widget<DecoratedBox>(
                      find.descendant(
                        of: find.byType(SDGAPlaceholder),
                        matching: find.byType(DecoratedBox),
                      ),
                    )
                    .decoration
                as BoxDecoration)
            .color;
    await pumpSDGA(tester, const SDGAPlaceholder());
    final light = fill();
    await pumpSDGA(
      tester,
      const SDGAPlaceholder(),
      brightness: Brightness.dark,
      settle: true,
    );
    expect(fill(), isNot(light));
  });
}
