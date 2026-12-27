import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

RenderParagraph _paragraph(WidgetTester tester) =>
    tester.renderObject<RenderParagraph>(find.byType(RichText).first);

double _centerOf(RenderParagraph paragraph, int index) {
  final List<TextBox> boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: index, extentOffset: index + 1),
  );
  return (boxes.first.left + boxes.first.right) / 2;
}

void main() {
  setUpAll(loadSDGAFonts);

  group('SDGALtrText', () {
    testWidgets('lays a phone number out left to right in RTL', (tester) async {
      await pumpSDGA(
        tester,
        const Center(child: SDGALtrText('+966 50 123 4567')),
        textDirection: TextDirection.rtl,
      );
      final RenderParagraph paragraph = _paragraph(tester);
      expect(paragraph.textDirection, TextDirection.ltr);
      // "+" is on the left of the last digit.
      expect(_centerOf(paragraph, 0), lessThan(_centerOf(paragraph, 15)));
    });

    for (final TextDirection direction in TextDirection.values) {
      testWidgets('start alignment follows the ambient direction '
          '(${direction.name})', (tester) async {
        await pumpSDGA(
          tester,
          const SizedBox(width: 400, child: SDGALtrText('a@b.sa')),
          textDirection: direction,
        );
        expect(
          _paragraph(tester).textAlign,
          direction == TextDirection.rtl ? TextAlign.right : TextAlign.left,
        );
      });
    }

    testWidgets('end alignment follows the ambient direction', (tester) async {
      await pumpSDGA(
        tester,
        const SDGALtrText('x', textAlign: TextAlign.end),
        textDirection: TextDirection.rtl,
      );
      expect(_paragraph(tester).textAlign, TextAlign.left);
    });

    testWidgets('is read left to right, or as semanticsLabel', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        const Column(
          children: [
            SDGALtrText('SA03 8000'),
            SDGALtrText('0501234567', semanticsLabel: '050 123 4567'),
          ],
        ),
        textDirection: TextDirection.rtl,
      );
      expect(
        tester.getSemantics(find.text('SA03 8000')),
        matchesSemantics(label: 'SA03 8000', textDirection: TextDirection.ltr),
      );
      expect(find.bySemanticsLabel('050 123 4567'), findsOneWidget);
      handle.dispose();
    });

    test('isolate wraps the text in a left-to-right isolate', () {
      expect(SDGALtrText.isolate('+966'), '\u2066+966\u2069');
    });

    testWidgets('span keeps the value in order inside Arabic text', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        Center(
          child: Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'أرسلنا الرمز إلى '),
                SDGALtrText.span('+966 50'),
                const TextSpan(text: '.'),
              ],
            ),
          ),
        ),
        textDirection: TextDirection.rtl,
      );
      final RenderParagraph paragraph = _paragraph(tester);
      final String text = paragraph.text.toPlainText(
        includeSemanticsLabels: false,
      );
      final int plus = text.indexOf('+');
      // "+966 50" reads left to right, left of the Arabic words.
      expect(
        _centerOf(paragraph, plus),
        lessThan(_centerOf(paragraph, text.indexOf('50'))),
      );
      expect(_centerOf(paragraph, plus), lessThan(_centerOf(paragraph, 0)));
      // Screen readers don't get the isolate characters.
      expect(
        find.bySemanticsLabel('أرسلنا الرمز إلى +966 50.'),
        findsOneWidget,
      );
      handle.dispose();
    });

    group('join', () {
      test('isolates every part and leaves out the empty ones', () {
        expect(
          SDGALtrText.join(['Sara', '', '10:30']),
          '\u2068Sara\u2069 · \u206810:30\u2069',
        );
        expect(
          SDGALtrText.join(['a', 'b'], separator: ', '),
          '\u2068a\u2069, \u2068b\u2069',
        );
        expect(SDGALtrText.join(['', '']), '');
        expect(SDGALtrText.join([]), '');
      });

      testWidgets('the parts follow each other in the direction of the text', (
        tester,
      ) async {
        const parts = ['سارة', 'Sara Ahmed', '10:30', '+966 50'];
        final String line = SDGALtrText.join(parts);
        for (final direction in TextDirection.values) {
          await tester.pumpWidget(
            Directionality(
              textDirection: direction,
              child: Center(child: Text(line)),
            ),
          );
          final paragraph = tester.renderObject<RenderParagraph>(
            find.byType(RichText),
          );
          double middle(String part) {
            final int start = line.indexOf(part);
            final boxes = paragraph.getBoxesForSelection(
              TextSelection(
                baseOffset: start,
                extentOffset: start + part.length,
              ),
            );
            return (boxes.first.left + boxes.last.right) / 2;
          }

          final List<double> places = parts.map(middle).toList();
          final List<double> sorted = [...places]..sort();
          expect(
            places,
            direction == TextDirection.ltr ? sorted : sorted.reversed.toList(),
          );
          // A phone number keeps its plus on the left.
          final int plus = line.indexOf('+');
          double left(int offset) => paragraph
              .getBoxesForSelection(
                TextSelection(baseOffset: offset, extentOffset: offset + 1),
              )
              .single
              .left;
          expect(left(plus), lessThan(left(plus + 1)));
        }
      });
    });
  });
}
