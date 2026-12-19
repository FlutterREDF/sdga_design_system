import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

/// Loads a font of the package's pubspec under the name Flutter gives it in
/// an app (`packages/sdga_design_system/<family>`).
Future<void> _loadFont(String family, List<String> paths) async {
  final FontLoader loader = FontLoader('packages/sdga_design_system/$family');
  for (final String path in paths) {
    final Uint8List bytes = File(path).readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

/// The paragraph that paints [finder]'s text.
RenderParagraph _paragraph(WidgetTester tester, Finder finder) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(of: finder, matching: find.byType(RichText)).first,
    );

/// The text that [paragraph] lays out (not what screen readers hear).
String _text(RenderParagraph paragraph) =>
    paragraph.text.toPlainText(includeSemanticsLabels: false);

/// The horizontal centre of the [index]th code unit of [paragraph].
double _centerOf(RenderParagraph paragraph, int index) {
  final List<TextBox> boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: index, extentOffset: index + 1),
  );
  expect(boxes, isNotEmpty, reason: 'no box for code unit $index');
  return (boxes.first.left + boxes.first.right) / 2;
}

/// The width of [text] laid out with [style].
double _width(String text, TextStyle style) {
  final TextPainter painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  final double width = painter.width;
  painter.dispose();
  return width;
}

const List<String> _riyalStyles = [
  'Thin',
  'ExtraLight',
  'Light',
  'Regular',
  'Medium',
  'SemiBold',
  'Bold',
];

void main() {
  setUpAll(() async {
    await _loadFont('SDGARiyal', [
      for (final String style in _riyalStyles) 'fonts/SDGARiyal-$style.ttf',
    ]);
    await _loadFont('IBMPlexSansArabic', [
      'fonts/IBMPlexSansArabic-Regular.ttf',
    ]);
  });

  group('format', () {
    test('groups thousands with Western digits', () {
      expect(SDGAAmount.format(0), '0');
      expect(SDGAAmount.format(3000), '3,000');
      expect(SDGAAmount.format(1234567), '1,234,567');
      expect(SDGAAmount.format(-250), '-250');
    });

    test('shows two decimals only for fractions by default', () {
      expect(SDGAAmount.format(3000.0), '3,000');
      expect(SDGAAmount.format(3000.5), '3,000.50');
      expect(SDGAAmount.format(1234.567), '1,234.57');
      expect(SDGAAmount.format(99.999), '100');
    });

    test('decimalDigits fixes the number of decimals', () {
      expect(SDGAAmount.format(3000, decimalDigits: 2), '3,000.00');
      expect(SDGAAmount.format(3000.5, decimalDigits: 0), '3,001');
      expect(SDGAAmount.format(1.5, decimalDigits: 3), '1.500');
    });

    test('formatWithSymbol is one left-to-right isolate', () {
      expect(
        SDGAAmount.formatWithSymbol(3000),
        '\u2066\u20C1\u00A03,000\u2069',
      );
      expect(
        SDGAAmount.formatWithSymbol(-250.5),
        '\u2066\u20C1\u00A0-250.50\u2069',
      );
    });
  });

  group('the bundled font', () {
    test('formatRangeWithSymbol is one left-to-right isolate', () {
      expect(
        SDGAAmount.formatRangeWithSymbol(100, 2500),
        '\u2066${SDGARiyal.symbol}\u00A0100\u20132,500\u2069',
      );
      expect(
        SDGAAmount.formatRangeWithSymbol(1.5, 3, decimalDigits: 2),
        '\u2066${SDGARiyal.symbol}\u00A01.50\u20133.00\u2069',
      );
    });

    test('the symbol constants', () {
      expect(SDGARiyal.symbol, '\u20C1');
      expect(SDGARiyal.symbol.codeUnitAt(0), SDGARiyal.codePoint);
      expect(
        SDGARiyal.fontFamilyWithPackage,
        'packages/sdga_design_system/SDGARiyal',
      );
      expect(SDGARiyal.fontStyle.fontFamily, SDGARiyal.fontFamilyWithPackage);
    });

    test('SDGA text styles fall back to it', () {
      expect(SDGATextStyles.textMediumRegular.fontFamilyFallback, [
        SDGARiyal.fontFamilyWithPackage,
      ]);
      expect(
        SDGATextStyles.textMediumRegular
            .copyWith(color: const Color(0xFF000000))
            .fontFamilyFallback,
        [SDGARiyal.fontFamilyWithPackage],
      );
    });

    // The test font draws every missing glyph as a 1em square: the sign's
    // own advance (711/1000 em at regular weight) shows it came from the
    // bundled font.
    test('renders the sign from the bundled font', () {
      expect(
        _width(SDGARiyal.symbol, SDGARiyal.fontStyle.copyWith(fontSize: 100)),
        closeTo(71.1, 0.5),
      );
    });

    test('has a sign for every weight of the text', () {
      // Advances of the seven bundled weights, in 1/1000 em: a heavier
      // sign is wider, so the width shows which weight was picked.
      final Map<FontWeight, double> advances = {
        FontWeight.w100: 69.5,
        FontWeight.w200: 70.0,
        FontWeight.w300: 70.5,
        FontWeight.w400: 71.1,
        FontWeight.w500: 86.5,
        FontWeight.w600: 99.1,
        FontWeight.w700: 101.8,
      };
      advances.forEach((FontWeight weight, double advance) {
        expect(
          _width(
            SDGARiyal.symbol,
            SDGATextStyles.textMediumRegular.copyWith(
              fontSize: 100,
              fontWeight: weight,
            ),
          ),
          closeTo(advance, 0.5),
          reason: '$weight',
        );
      });
    });

    test('renders the sign through the SDGA text styles fallback', () {
      final TextStyle style = SDGATextStyles.textMediumRegular.copyWith(
        fontSize: 100,
      );
      expect(_width(SDGARiyal.symbol, style), closeTo(71.1, 0.5));
      // Without the fallback the sign isn't in the font.
      expect(
        _width(SDGARiyal.symbol, style.copyWith(fontFamilyFallback: [])),
        isNot(closeTo(71.1, 0.5)),
      );
    });
  });

  group('SDGAAmount', () {
    for (final config in SDGATestConfig.all) {
      testWidgets('puts the sign left of the number ($config)', (tester) async {
        await pumpSDGA(
          tester,
          const Center(child: SDGAAmount(-1234.5)),
          brightness: config.brightness,
          textDirection: config.textDirection,
        );
        final RenderParagraph paragraph = _paragraph(
          tester,
          find.byType(SDGAAmount),
        );
        final String text = _text(paragraph);
        expect(text, '\u20C1\u00A0-1,234.50');
        expect(paragraph.textDirection, TextDirection.ltr);
        final double sign = _centerOf(paragraph, 0);
        expect(sign, lessThan(_centerOf(paragraph, text.indexOf('-'))));
        expect(sign, lessThan(_centerOf(paragraph, text.indexOf('1'))));
        expect(sign, lessThan(_centerOf(paragraph, text.length - 1)));
        // SAMA: the sign goes left of the minus too.
        expect(
          _centerOf(paragraph, text.indexOf('-')),
          lessThan(_centerOf(paragraph, text.indexOf('1'))),
        );
      });
    }

    testWidgets('the sign takes the number style, in the bundled font', (
      tester,
    ) async {
      await pumpSDGA(tester, const SizedBox.shrink());
      final SDGAColorScheme colors = colorsOf(tester);
      await pumpSDGA(
        tester,
        SDGAAmount(
          3000,
          style: SDGATextStyles.textLargeBold.copyWith(
            color: colors.texts.display,
          ),
        ),
        brightness: Brightness.dark,
      );
      final RenderParagraph paragraph = _paragraph(
        tester,
        find.byType(SDGAAmount),
      );
      final TextSpan root = paragraph.text as TextSpan;
      final InlineSpan sign =
          (root.children!.single as TextSpan).children!.first;
      // The sign only overrides the font family.
      expect(sign.style, SDGARiyal.fontStyle);
      final TextStyle number = root.style!.merge(
        (root.children!.single as TextSpan).style,
      );
      final SDGAColorScheme dark = colorsOf(tester);
      expect(number.color, dark.texts.display);
      expect(number.fontSize, 18);
      expect(number.fontWeight, FontWeight.w700);
    });

    testWidgets('inherits the DefaultTextStyle', (tester) async {
      await pumpSDGA(
        tester,
        DefaultTextStyle(
          style: SDGATextStyles.textSmallRegular.copyWith(
            color: const Color(0xFF123456),
          ),
          child: const SDGAAmount(10),
        ),
      );
      final RenderParagraph paragraph = _paragraph(
        tester,
        find.byType(SDGAAmount),
      );
      final TextStyle style = paragraph.text.style!;
      expect(style.color, const Color(0xFF123456));
      expect(style.fontSize, 14);
    });

    for (final config in SDGATestConfig.all.take(3)) {
      testWidgets('start alignment follows the ambient direction ($config)', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          const SizedBox(width: 300, child: SDGAAmount(10)),
          textDirection: config.textDirection,
        );
        final RenderParagraph paragraph = _paragraph(
          tester,
          find.byType(SDGAAmount),
        );
        expect(
          paragraph.textAlign,
          config.textDirection == TextDirection.rtl
              ? TextAlign.right
              : TextAlign.left,
        );
      });
    }

    testWidgets('end alignment follows the ambient direction', (tester) async {
      await pumpSDGA(
        tester,
        const SDGAAmount(10, textAlign: TextAlign.end),
        textDirection: TextDirection.rtl,
      );
      expect(
        _paragraph(tester, find.byType(SDGAAmount)).textAlign,
        TextAlign.left,
      );
    });

    testWidgets('the sign renders from the bundled font in the widget', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        const Center(child: SDGAAmount(1, style: SDGATextStyle(fontSize: 100))),
      );
      final RenderParagraph paragraph = _paragraph(
        tester,
        find.byType(SDGAAmount),
      );
      final List<TextBox> boxes = paragraph.getBoxesForSelection(
        const TextSelection(baseOffset: 0, extentOffset: 1),
      );
      expect(boxes.single.right - boxes.single.left, closeTo(71.1, 0.5));
    });

    testWidgets('scales with the text scaler', (tester) async {
      Future<double> widthAt(double scale) async {
        await pumpSDGA(
          tester,
          const Center(
            child: SDGAAmount(3000, style: SDGATextStyle(fontSize: 16)),
          ),
          mediaQuery: (data) =>
              data.copyWith(textScaler: TextScaler.linear(scale)),
        );
        return tester.getSize(find.byType(SDGAAmount)).width;
      }

      final double normal = await widthAt(1);
      final double large = await widthAt(2);
      // Glyph positions are rounded per size, hence the 3%.
      expect(large, closeTo(normal * 2, normal * 0.06));
    });

    testWidgets('the sign never wraps away from the number', (tester) async {
      const TextStyle style = SDGATextStyle(fontSize: 16);
      // Room for the number but not for the sign and the space too: a
      // breakable space would put the number on a line of its own.
      final double room = _width('1,234,567', style) + 4;
      await pumpSDGA(
        tester,
        Center(
          child: SizedBox(
            width: room,
            child: const SDGAAmount(1234567, style: style),
          ),
        ),
      );
      final RenderParagraph paragraph = _paragraph(
        tester,
        find.byType(SDGAAmount),
      );
      double topOf(int index) => paragraph
          .getBoxesForSelection(
            TextSelection(baseOffset: index, extentOffset: index + 1),
          )
          .first
          .top;
      // The sign, the space and the first digit share the first line.
      expect(topOf(1), topOf(0));
      expect(topOf(2), topOf(0));
    });

    for (final config in SDGATestConfig.all.take(3)) {
      testWidgets('reads as an amount of Saudi riyals ($config)', (
        tester,
      ) async {
        final SemanticsHandle handle = tester.ensureSemantics();
        await pumpSDGA(
          tester,
          const SDGAAmount(3000),
          textDirection: config.textDirection,
        );
        final String label = config.textDirection == TextDirection.rtl
            ? '3,000 ريال سعودي'
            : '3,000 Saudi riyals';
        expect(find.bySemanticsLabel(label), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp('\u20C1')), findsNothing);
        handle.dispose();
      });
    }

    testWidgets('semanticsLabel replaces the default label', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        const SDGAAmount(1, semanticsLabel: 'One riyal due'),
      );
      expect(find.bySemanticsLabel('One riyal due'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('passes softWrap and textScaler to its text', (tester) async {
      await pumpSDGA(
        tester,
        const SDGAAmount(
          1250000,
          softWrap: false,
          textScaler: TextScaler.noScaling,
        ),
        mediaQuery: (data) =>
            data.copyWith(textScaler: const TextScaler.linear(2)),
      );
      final RichText text = tester.widget<RichText>(
        find.descendant(
          of: find.byType(SDGAAmount),
          matching: find.byType(RichText),
        ),
      );
      expect(text.softWrap, isFalse);
      expect(text.textScaler, TextScaler.noScaling);
    });

    testWidgets('uses the ambient text scaler by default', (tester) async {
      await pumpSDGA(
        tester,
        const SDGAAmount(3000),
        mediaQuery: (data) =>
            data.copyWith(textScaler: const TextScaler.linear(2)),
      );
      final RichText text = tester.widget<RichText>(
        find.descendant(
          of: find.byType(SDGAAmount),
          matching: find.byType(RichText),
        ),
      );
      expect(text.textScaler, const TextScaler.linear(2));
      expect(text.softWrap, isTrue);
    });

    test('the English label has a singular', () {
      const SDGALocalizations en = SDGALocalizationsEn();
      expect(en.amountSemanticLabel('1', 1), '1 Saudi riyal');
      expect(en.amountSemanticLabel('2', 2), '2 Saudi riyals');
    });
  });

  group('SDGAAmount.span', () {
    testWidgets('recognizer makes the sign and the number tappable', (
      tester,
    ) async {
      int taps = 0;
      final TapGestureRecognizer link = TapGestureRecognizer()
        ..onTap = () => taps++;
      addTearDown(link.dispose);
      await pumpSDGA(
        tester,
        Center(
          child: Builder(
            builder: (context) => Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: 'Fee ', recognizer: link),
                  SDGAAmount.span(context, 3000, recognizer: link),
                ],
              ),
              style: SDGATextStyles.textMediumRegular,
            ),
          ),
        ),
      );
      final RenderParagraph paragraph = _paragraph(tester, find.byType(Text));
      final String text = _text(paragraph);
      for (final int index in [text.indexOf('\u20C1'), text.indexOf('3')]) {
        final Rect box = paragraph
            .getBoxesForSelection(
              TextSelection(baseOffset: index, extentOffset: index + 1),
            )
            .first
            .toRect();
        await tester.tapAt(paragraph.localToGlobal(box.center));
      }
      expect(taps, 2);
    });

    Widget sentence(BuildContext context) => Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: Directionality.of(context) == TextDirection.rtl
                ? 'دعم يصل إلى '
                : 'Support of up to ',
          ),
          SDGAAmount.span(context, 3000),
          const TextSpan(text: '.'),
        ],
      ),
      style: SDGATextStyles.textMediumRegular,
    );

    for (final config in SDGATestConfig.all.take(3)) {
      testWidgets('keeps the sign left of the number ($config)', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          Center(child: Builder(builder: sentence)),
          textDirection: config.textDirection,
        );
        final RenderParagraph paragraph = _paragraph(tester, find.byType(Text));
        final String text = _text(paragraph);
        final int sign = text.indexOf('\u20C1');
        expect(text.substring(sign - 1), '\u2066\u20C1\u00A03,000\u2069.');
        final double signX = _centerOf(paragraph, sign);
        expect(signX, lessThan(_centerOf(paragraph, text.indexOf('3'))));
        expect(signX, lessThan(_centerOf(paragraph, text.lastIndexOf('0'))));
        if (config.textDirection == TextDirection.rtl) {
          // The amount sits left of the Arabic words that precede it.
          expect(
            _centerOf(paragraph, text.length - 3),
            lessThan(_centerOf(paragraph, 0)),
          );
        }
      });
    }

    testWidgets('the sign uses the bundled font in non-SDGA text', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        Builder(
          builder: (context) => Text.rich(
            SDGAAmount.span(context, 5),
            style: const TextStyle(fontSize: 100),
          ),
        ),
      );
      final RenderParagraph paragraph = _paragraph(tester, find.byType(Text));
      final List<TextBox> boxes = paragraph.getBoxesForSelection(
        const TextSelection(baseOffset: 1, extentOffset: 2),
      );
      expect(boxes.single.right - boxes.single.left, closeTo(71.1, 0.5));
    });

    for (final config in SDGATestConfig.all.take(3)) {
      testWidgets('reads the amount once ($config)', (tester) async {
        final SemanticsHandle handle = tester.ensureSemantics();
        await pumpSDGA(
          tester,
          Center(child: Builder(builder: sentence)),
          textDirection: config.textDirection,
        );
        final String expected = config.textDirection == TextDirection.rtl
            ? 'دعم يصل إلى 3,000 ريال سعودي.'
            : 'Support of up to 3,000 Saudi riyals.';
        expect(find.bySemanticsLabel(expected), findsOneWidget);
        handle.dispose();
      });
    }

    testWidgets('formatWithSymbol renders in SDGA text in both directions', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        await pumpSDGA(
          tester,
          Center(
            child: Text(
              'x ${SDGAAmount.formatWithSymbol(12)} y',
              style: SDGATextStyles.textMediumRegular,
            ),
          ),
          textDirection: direction,
        );
        final RenderParagraph paragraph = _paragraph(tester, find.byType(Text));
        final String text = _text(paragraph);
        expect(
          _centerOf(paragraph, text.indexOf('\u20C1')),
          lessThan(_centerOf(paragraph, text.indexOf('1'))),
          reason: '$direction',
        );
      }
    });
  });

  group('SDGAAmount.rich', () {
    final Finder rich = find.byWidgetPredicate((w) => w is SDGAAmount);

    for (final config in SDGATestConfig.all.take(3)) {
      testWidgets('puts each amount in the sentence ($config)', (tester) async {
        final bool rtl = config.textDirection == TextDirection.rtl;
        await pumpSDGA(
          tester,
          Center(
            child: SDGAAmount.rich(
              rtl
                  ? 'ستدفع {amount} قبل 18/12/2026، والباقي {rest}.'
                  : 'You will pay {amount} by 18/12/2026, then {rest}.',
              amounts: const {'amount': 1500, 'rest': 250.5},
              style: SDGATextStyles.textMediumRegular,
            ),
          ),
          textDirection: config.textDirection,
        );
        final RenderParagraph paragraph = _paragraph(tester, rich);
        final String text = _text(paragraph);
        expect(text, contains('\u2066\u20C1\u00A01,500\u2069'));
        expect(text, contains('\u2066\u20C1\u00A0250.50\u2069'));
        // Each sign is left of its number.
        final int sign = text.indexOf('\u20C1');
        expect(
          _centerOf(paragraph, sign),
          lessThan(_centerOf(paragraph, text.indexOf('1,500'))),
        );
        final int sign2 = text.lastIndexOf('\u20C1');
        expect(
          _centerOf(paragraph, sign2),
          lessThan(_centerOf(paragraph, text.indexOf('250'))),
        );
      });
    }

    for (final config in SDGATestConfig.all.take(3)) {
      testWidgets('reads each amount in words ($config)', (tester) async {
        final SemanticsHandle handle = tester.ensureSemantics();
        final bool rtl = config.textDirection == TextDirection.rtl;
        await pumpSDGA(
          tester,
          SDGAAmount.rich(
            rtl ? 'ستدفع {amount}.' : 'You will pay {amount}.',
            amounts: const {'amount': 1500},
          ),
          textDirection: config.textDirection,
        );
        expect(
          find.bySemanticsLabel(
            rtl
                ? 'ستدفع 1,500 ريال سعودي.'
                : 'You will pay 1,500 Saudi riyals.',
          ),
          findsOneWidget,
        );
        handle.dispose();
      });
    }

    testWidgets('leaves unknown placeholders and braces alone', (tester) async {
      await pumpSDGA(
        tester,
        SDGAAmount.rich(
          '{a} {b} {} {a}',
          amounts: const {'a': 5},
          decimalDigits: 2,
        ),
      );
      final String text = _text(_paragraph(tester, rich));
      expect(
        text,
        '\u2066\u20C1\u00A05.00\u2069 {b} {} \u2066\u20C1\u00A05.00\u2069',
      );
    });

    testWidgets('applies style and amountStyle', (tester) async {
      await pumpSDGA(
        tester,
        SDGAAmount.rich(
          'Pay {x}',
          amounts: const {'x': 1},
          style: const TextStyle(fontSize: 20),
          amountStyle: const TextStyle(fontWeight: FontWeight.w700),
          maxLines: 1,
          textAlign: TextAlign.center,
        ),
      );
      final Text text = tester.widget<Text>(
        find.descendant(of: rich, matching: find.byType(Text)),
      );
      expect(text.style?.fontSize, 20);
      expect(text.maxLines, 1);
      expect(text.textAlign, TextAlign.center);
      final TextSpan root = text.textSpan! as TextSpan;
      final TextSpan amount = root.children![1] as TextSpan;
      expect(amount.style?.fontWeight, FontWeight.w700);
    });

    testWidgets('semanticsLabel replaces the whole sentence', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SDGAAmount.rich(
          'Pay {x}',
          amounts: const {'x': 1},
          semanticsLabel: 'One riyal to pay',
        ),
      );
      expect(find.bySemanticsLabel('One riyal to pay'), findsOneWidget);
      handle.dispose();
    });

    test('is an SDGAAmount and can be const', () {
      const Widget widget = SDGAAmount.rich('{a}', amounts: {'a': 1});
      expect(widget, isA<SDGAAmount>());
    });
  });

  group('SDGAAmount.semanticsLabelOf', () {
    for (final String lang in ['en', 'ar']) {
      testWidgets('reads the amount in words ($lang)', (tester) async {
        late String label;
        await pumpSDGA(
          tester,
          Builder(
            builder: (context) {
              label = SDGAAmount.semanticsLabelOf(context, 2500);
              return const SizedBox();
            },
          ),
          locale: Locale(lang),
        );
        expect(label, lang == 'en' ? '2,500 Saudi riyals' : '2,500 ريال سعودي');
      });
    }
  });
}
