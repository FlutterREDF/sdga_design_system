import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../../helpers/helpers.dart';

const String _text = 'Help';
final Finder _icon = find.byIcon(SDGAIconsStroke.helpCircle);

Future<void> _pump(
  WidgetTester tester,
  Widget helper, {
  TextDirection textDirection = TextDirection.rtl,
}) => pumpSDGA(
  tester,
  Align(
    alignment: Alignment.topLeft,
    child: SizedBox(width: 300, child: helper),
  ),
  textDirection: textDirection,
);

void main() {
  testWidgets('null textAlign fills the width and inherits the ambient '
      'textAlign', (tester) async {
    await _pump(
      tester,
      DefaultTextStyle.merge(
        textAlign: TextAlign.center,
        child: const SDGAInputHelper(_text),
      ),
    );
    final RenderParagraph paragraph = tester.renderObject(find.text(_text));
    expect(paragraph.textAlign, TextAlign.center);
    // The text fills the width after the icon (right, in RTL).
    expect(tester.getRect(_icon).right, 300);
    expect(tester.getRect(find.text(_text)).left, 0);
    expect(tester.widget<Text>(find.text(_text)).textAlign, isNull);
  });

  testWidgets('start fills the width', (tester) async {
    await _pump(
      tester,
      DefaultTextStyle.merge(
        textAlign: TextAlign.center,
        child: const SDGAInputHelper(_text, textAlign: TextAlign.start),
      ),
    );
    final RenderParagraph paragraph = tester.renderObject(find.text(_text));
    expect(paragraph.textAlign, TextAlign.start);
    expect(tester.getRect(_icon).right, 300);
    expect(tester.getRect(find.text(_text)).left, 0);
  });

  for (final (TextAlign align, bool atLeft) in <(TextAlign, bool)>[
    (TextAlign.end, true),
    (TextAlign.left, true),
    (TextAlign.right, false),
  ]) {
    testWidgets('${align.name} places the icon and the text together in RTL', (
      tester,
    ) async {
      await _pump(tester, SDGAInputHelper(_text, textAlign: align));
      final Rect icon = tester.getRect(_icon);
      final Rect text = tester.getRect(find.text(_text));
      // RTL: the icon comes first, on the right of the text.
      expect(icon.left, moreOrLessEquals(text.right + 8));
      final Rect both = icon.expandToInclude(text);
      if (atLeft) {
        expect(both.left, 0);
        expect(both.right, lessThan(300));
      } else {
        expect(both.right, 300);
        expect(both.left, greaterThan(0));
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('center centers the icon and the text together', (tester) async {
    await _pump(
      tester,
      const SDGAInputHelper(_text, textAlign: TextAlign.center),
      textDirection: TextDirection.ltr,
    );
    final Rect both = tester
        .getRect(_icon)
        .expandToInclude(tester.getRect(find.text(_text)));
    expect(both.center.dx, moreOrLessEquals(150));
  });
}
