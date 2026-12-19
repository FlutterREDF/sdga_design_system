import 'package:example/example.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import 'app_tester.dart';

/// The pages that show amounts put the Riyal sign on the left of the number
/// in Arabic too (SAMA's guidelines), never "SAR" or "ر.س".
void main() {
  group('priceRangeLabel', () {
    final AppLocalizations l10n = lookupAppLocalizations(const Locale('en'));
    const String lri = '\u2066', pdi = '\u2069', nbsp = '\u00A0';
    const String sign = SDGARiyal.symbol;

    test('both limits', () {
      expect(
        priceRangeLabel(l10n, '100', '500'),
        '$lri$sign${nbsp}100\u2013500$pdi',
      );
    });

    test('swaps reversed limits', () {
      expect(
        priceRangeLabel(l10n, '500', '100'),
        priceRangeLabel(l10n, '100', '500'),
      );
    });

    test('only a minimum', () {
      expect(priceRangeLabel(l10n, '100', ''), '$lri$sign${nbsp}100+$pdi');
    });

    test('only a maximum', () {
      expect(
        priceRangeLabel(l10n, '', '500'),
        l10n.filtrationPriceUpTo('$lri$sign${nbsp}500$pdi'),
      );
    });

    test('ignores a limit that is not a number', () {
      expect(priceRangeLabel(l10n, '100', 'abc'), '$lri$sign${nbsp}100+$pdi');
      expect(priceRangeLabel(l10n, '1.2.3', ''), isNull);
      expect(priceRangeLabel(l10n, '', ''), isNull);
    });
  });

  for (final arabic in [true, false]) {
    final String language = arabic ? 'ar' : 'en';

    testWidgets('filtration: the price chip reads "⃁ 100–500" ($language)', (
      tester,
    ) async {
      await openPage(tester, 'filtration', arabic: arabic);
      final RenderParagraph chip = paragraphWith(tester, SDGARiyal.symbol);
      expectSignLeftOf(chip, ['100', '500']);
      expect(textOf(chip), isNot(contains('SAR')));
    });

    testWidgets('description list: the amount has the sign on its left '
        '($language)', (tester) async {
      await openPage(tester, 'descriptionList', arabic: arabic);
      final Finder amount = find.byType(SDGAAmount);
      expect(amount, findsOneWidget);
      final RenderParagraph paragraph = tester.renderObject(
        find.descendant(of: amount, matching: find.byType(RichText)),
      );
      expect(textOf(paragraph), '${SDGARiyal.symbol} 1,250.00');
      expectSignLeftOf(paragraph, ['1,250.00']);
    });

    testWidgets('slider: the price values have the sign on their left '
        '($language)', (tester) async {
      await openPage(tester, 'slider', arabic: arabic);
      await tester.tap(find.text(l10nOf(tester).sliderRange));
      await pumpFrames(tester, count: 2);
      final RenderParagraph start = paragraphWith(tester, '200');
      final RenderParagraph end = paragraphWith(tester, '700');
      expectSignLeftOf(start, ['200']);
      expectSignLeftOf(end, ['700']);
    });

    testWidgets('text input: the amount field shows the sign on its left '
        '($language)', (tester) async {
      await openPage(tester, 'textInput', arabic: arabic);
      await tester.tap(find.text(l10nOf(tester).textInputExampleKeyboard));
      await pumpFrames(tester, count: 2);
      final Finder sign = find.text(SDGARiyal.symbol);
      expect(sign, findsOneWidget);
      final Finder field = find.ancestor(
        of: sign,
        matching: find.byType(SDGATextField),
      );
      final Finder input = find.descendant(
        of: field,
        matching: find.byType(EditableText),
      );
      expect(
        tester.getRect(sign).right,
        lessThanOrEqualTo(tester.getRect(input).left),
      );

      // Only digits and one decimal point with two places get in, and
      // Arabic-Indic digits become 0-9.
      await tester.enterText(input, 'qdf');
      expect(tester.widget<EditableText>(input).controller.text, '');
      await tester.enterText(input, '1500.00qdf');
      expect(tester.widget<EditableText>(input).controller.text, '1500.00');
      await tester.enterText(input, '١٥٠٠٫٥');
      expect(tester.widget<EditableText>(input).controller.text, '1500.5');
      await tester.enterText(input, '12.345');
      expect(tester.widget<EditableText>(input).controller.text, '12.34');
    });
  }
}

/// Opens the catalog page [id] in a desktop window, where the properties
/// panel is shown beside the page.
Future<void> openPage(
  WidgetTester tester,
  String id, {
  required bool arabic,
}) async {
  setViewport(tester, kViewports['desktop']!);
  await pumpApp(tester, arabic: arabic);
  await openFromNavigation(tester, catalog.firstWhere((e) => e.id == id));
  await pumpFrames(tester, count: 2);
}

/// The text a paragraph lays out.
String textOf(RenderParagraph paragraph) =>
    paragraph.text.toPlainText(includeSemanticsLabels: false);

/// The only paragraph on screen whose text contains [text] and the sign.
RenderParagraph paragraphWith(WidgetTester tester, String text) {
  final List<RenderParagraph> paragraphs = [
    for (final element in find.byType(RichText).evaluate())
      if (element.renderObject case final RenderParagraph paragraph)
        if (textOf(paragraph).contains(text) &&
            textOf(paragraph).contains(SDGARiyal.symbol))
          paragraph,
  ];
  expect(paragraphs, hasLength(1), reason: 'paragraphs with "$text"');
  return paragraphs.single;
}

/// The horizontal centre of the code unit at [index] of [paragraph].
double centerOf(RenderParagraph paragraph, int index) {
  final List<TextBox> boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: index, extentOffset: index + 1),
  );
  expect(boxes, isNotEmpty, reason: 'no box for code unit $index');
  return (boxes.first.left + boxes.first.right) / 2;
}

/// Checks the sign is laid out left of [numbers], and they're left to right
/// in the order given.
void expectSignLeftOf(RenderParagraph paragraph, List<String> numbers) {
  final String text = textOf(paragraph);
  double x = centerOf(paragraph, text.indexOf(SDGARiyal.symbol));
  for (final number in numbers) {
    final int index = text.indexOf(number);
    expect(index, isNot(-1), reason: '"$number" in "$text"');
    final double next = centerOf(paragraph, index);
    expect(next, greaterThan(x), reason: '"$number" in "$text"');
    x = next;
  }
}
