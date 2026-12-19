import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

Widget _bounded(Widget child) => Align(
  alignment: Alignment.topCenter,
  child: SizedBox(width: 360, child: child),
);

void main() {
  group('SDGASkeleton.form', () {
    for (final config in SDGATestConfig.all) {
      testWidgets('draws a label and an input per field ($config)', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          _bounded(SDGASkeleton.form(fields: 3)),
          brightness: config.brightness,
          textDirection: config.textDirection,
        );
        expect(tester.takeException(), isNull);
        expect(find.byType(SDGASkeletonLine), findsNWidgets(3));
        final boxes = find.byType(SDGASkeletonBox);
        expect(boxes, findsNWidgets(3));
        final List<Rect> fields = [
          for (var i = 0; i < 3; i++) tester.getRect(boxes.at(i)),
        ];
        final List<Rect> labels = [
          for (var i = 0; i < 3; i++)
            tester.getRect(find.byType(SDGASkeletonLine).at(i)),
        ];
        for (var i = 0; i < 3; i++) {
          expect(fields[i].height, 40);
          expect(fields[i].width, 360);
          expect(fields[i].top, labels[i].bottom + SDGANumbers.spacingMD);
          if (i > 0) {
            expect(labels[i].top, fields[i - 1].bottom + SDGANumbers.spacingXL);
          }
        }
      });
    }

    testWidgets('heading: true starts with a page heading, 24 above the '
        'fields', (tester) async {
      await pumpSDGA(
        tester,
        _bounded(SDGASkeleton.form(fields: 2, heading: true)),
      );
      expect(tester.takeException(), isNull);
      // Heading title and description, then a label per field.
      final lines = find.byType(SDGASkeletonLine);
      expect(lines, findsNWidgets(4));
      expect(find.byType(SDGASkeletonBox), findsNWidgets(2));
      final Rect title = tester.getRect(lines.at(0));
      final Rect description = tester.getRect(lines.at(1));
      final Rect firstLabel = tester.getRect(lines.at(2));
      expect(title.height, greaterThan(firstLabel.height));
      expect(description.top, greaterThan(title.bottom));
      expect(firstLabel.top - description.bottom, 24);
    });

    testWidgets('keeps the skeleton options', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        _bounded(
          SDGASkeleton.form(
            semanticLabel: 'Loading',
            animation: SDGASkeletonAnimation.sweep,
            enabled: false,
          ),
        ),
      );
      final SDGASkeleton skeleton = tester.widget(find.byType(SDGASkeleton));
      expect(skeleton.animation, SDGASkeletonAnimation.sweep);
      expect(skeleton.enabled, isFalse);
      expect(find.byType(SDGASkeletonBox), findsNWidgets(4));
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('label lines grow with the text size', (tester) async {
      await pumpSDGA(tester, _bounded(SDGASkeleton.form(fields: 1)));
      final double normal = tester
          .getSize(find.byType(SDGASkeletonLine))
          .height;
      await pumpSDGA(
        tester,
        _bounded(SDGASkeleton.form(fields: 1)),
        mediaQuery: (m) => m.copyWith(textScaler: const TextScaler.linear(2)),
      );
      expect(tester.getSize(find.byType(SDGASkeletonLine)).height, 2 * normal);
    });
  });

  group('SDGASkeleton.card', () {
    testWidgets('a card with a title line and a paragraph', (tester) async {
      await pumpSDGA(tester, _bounded(SDGASkeleton.card(lines: 2)));
      expect(tester.takeException(), isNull);
      final SDGACard card = tester.widget(find.byType(SDGACard));
      expect(card.effect, SDGACardEffect.shadow);
      final lines = tester
          .widgetList<SDGASkeletonLine>(find.byType(SDGASkeletonLine))
          .toList();
      expect(lines, hasLength(2));
      expect(lines[0].widthFactor, 0.5);
      expect(lines[1].lines, 2);
      expect(lines[1].lastLineWidthFactor, 0.6);
      expect(tester.getSize(find.byType(SDGACard)).width, 360);
    });

    testWidgets('lines: 0 shows the title only, and effect is passed on', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _bounded(SDGASkeleton.card(lines: 0, effect: SDGACardEffect.stroke)),
      );
      expect(find.byType(SDGASkeletonLine), findsOneWidget);
      final SDGACard card = tester.widget(find.byType(SDGACard));
      expect(card.effect, SDGACardEffect.stroke);
    });

    testWidgets('a single line is full width', (tester) async {
      await pumpSDGA(tester, _bounded(SDGASkeleton.card(lines: 1)));
      final SDGASkeletonLine line = tester
          .widgetList<SDGASkeletonLine>(find.byType(SDGASkeletonLine))
          .last;
      expect(line.lastLineWidthFactor, isNull);
    });

    testWidgets('is hidden from screen readers without a label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(tester, _bounded(SDGASkeleton.card()));
      expect(find.byType(SDGACard), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(SDGACard)).getSemanticsData().label,
        isEmpty,
      );
      handle.dispose();
    });
  });
}
