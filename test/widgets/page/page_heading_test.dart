import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

const _leading = Key('leading');

Widget _heading({
  TextAlign textAlign = TextAlign.start,
  bool liveRegion = false,
}) => SizedBox(
  width: 400,
  child: SDGAPageHeading(
    leading: const SizedBox(key: _leading, width: 56, height: 56),
    title: const Text('Title'),
    description: const Text('Description'),
    textAlign: textAlign,
    liveRegion: liveRegion,
  ),
);

Finder _rich(String text) =>
    find.descendant(of: find.text(text), matching: find.byType(RichText));

TextStyle _style(WidgetTester tester, String text) =>
    tester.widget<RichText>(_rich(text)).text.style!;

TextAlign _align(WidgetTester tester, String text) =>
    tester.widget<RichText>(_rich(text)).textAlign;

void main() {
  group('SDGAPageHeading', () {
    testWidgets('styles the title and the description', (tester) async {
      await pumpSDGA(tester, _heading());
      final colors = colorsOf(tester);
      final TextStyle title = _style(tester, 'Title');
      expect(title.fontSize, SDGATextStyles.displayExtraSmallSemiBold.fontSize);
      expect(title.fontWeight, FontWeight.w600);
      expect(title.color, colors.texts.display);
      final TextStyle description = _style(tester, 'Description');
      expect(description.fontSize, SDGATextStyles.textMediumRegular.fontSize);
      expect(description.color, colors.texts.secondaryParagraph);
    });

    testWidgets('spaces the icon, title and description', (tester) async {
      await pumpSDGA(tester, _heading());
      final Rect leading = tester.getRect(find.byKey(_leading));
      final Rect title = tester.getRect(find.text('Title'));
      final Rect description = tester.getRect(find.text('Description'));
      expect(title.top, leading.bottom + 24);
      expect(description.top, title.bottom + 8);
    });

    testWidgets('lines the icon up with the text', (tester) async {
      for (final (TextDirection dir, TextAlign align) in [
        (TextDirection.ltr, TextAlign.start),
        (TextDirection.rtl, TextAlign.start),
        (TextDirection.ltr, TextAlign.center),
        (TextDirection.rtl, TextAlign.end),
      ]) {
        await pumpSDGA(tester, _heading(textAlign: align), textDirection: dir);
        final Rect box = tester.getRect(find.byType(SDGAPageHeading));
        final Rect leading = tester.getRect(find.byKey(_leading));
        final String name = '$dir $align';
        expect(_align(tester, 'Title'), align, reason: name);
        expect(_align(tester, 'Description'), align, reason: name);
        switch ((dir, align)) {
          case (TextDirection.ltr, TextAlign.start):
            expect(leading.left, box.left, reason: name);
          case (TextDirection.rtl, TextAlign.start):
            expect(leading.right, box.right, reason: name);
          case (_, TextAlign.center):
            expect(leading.center.dx, box.center.dx, reason: name);
          default:
            expect(leading.left, box.left, reason: name);
        }
      }
    });

    testWidgets('makes the title a heading', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(tester, _heading());
      expect(
        tester.getSemantics(find.text('Title')),
        matchesSemantics(label: 'Title', isHeader: true),
      );
      handle.dispose();
    });

    testWidgets('announces the title and description with liveRegion', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSDGA(tester, _heading(liveRegion: true));
      final List<SemanticsNode> live = allSemanticsNodes(tester)
          .where((n) => n.hasFlag(SemanticsFlag.isLiveRegion))
          .toList();
      expect(live, hasLength(1));
      final List<String> labels = <String>[];
      void collect(SemanticsNode node) {
        if (node.label.isNotEmpty) labels.add(node.label);
        node.visitChildren((child) {
          collect(child);
          return true;
        });
      }

      collect(live.single);
      expect(labels, unorderedEquals(['Title', 'Description']));
      handle.dispose();
    });

    testWidgets('is not a live region by default', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSDGA(tester, _heading());
      expect(
        allSemanticsNodes(tester)
            .where((n) => n.hasFlag(SemanticsFlag.isLiveRegion)),
        isEmpty,
      );
      handle.dispose();
    });

    testWidgets('builds with only a title', (tester) async {
      await pumpSDGA(
        tester,
        const SDGAPageHeading(title: Text('Only a title')),
      );
      expect(find.text('Only a title'), findsOneWidget);
    });
  });
}
