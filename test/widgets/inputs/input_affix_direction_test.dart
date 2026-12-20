// The prefixText and suffixText of a field follow the field's own text
// direction: '+966' on an LTR mobile number field under an Arabic locale
// reads "+966" (not "966+") and sits on the left of the number.
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

Widget _box(Widget child) => Padding(
  padding: const EdgeInsets.all(16),
  child: Align(
    alignment: Alignment.topCenter,
    child: SizedBox(width: 320, child: child),
  ),
);

Widget _field({
  TextDirection? textDirection,
  String? prefixText,
  String? suffixText,
}) => _box(
  SDGATextField(
    controller: TextEditingController(text: '512345678'),
    textDirection: textDirection,
    decoration: SDGAInputDecoration(
      labelText: 'Mobile',
      prefixText: prefixText,
      suffixText: suffixText,
    ),
  ),
);

RenderParagraph _paragraph(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(of: find.text(text), matching: find.byType(RichText)),
    );

/// The left edge of the character at [index] of the paragraph showing
/// [text], in global coordinates.
double _charLeft(WidgetTester tester, String text, int index) {
  final RenderParagraph paragraph = _paragraph(tester, text);
  final TextBox box = paragraph
      .getBoxesForSelection(
        TextSelection(baseOffset: index, extentOffset: index + 1),
      )
      .single;
  return paragraph.localToGlobal(Offset(box.left, 0)).dx;
}

Rect _affixRect(WidgetTester tester, String text) => tester.getRect(
  find.ancestor(of: find.text(text), matching: find.byType(SDGAInputAffix)),
);

Rect _editableRect(WidgetTester tester) =>
    tester.getRect(find.byType(EditableText));

/// The resolved corners of the affix box around [text].
BorderRadius _affixCorners(WidgetTester tester, String text) {
  final Finder box = find
      .descendant(
        of: find.ancestor(
          of: find.text(text),
          matching: find.byType(SDGAInputAffix),
        ),
        matching: find.byType(DecoratedBox),
      )
      .first;
  final BorderRadiusGeometry radius =
      (tester.widget<DecoratedBox>(box).decoration as BoxDecoration)
          .borderRadius!;
  return radius.resolve(Directionality.of(tester.element(box)));
}

void main() {
  group('an LTR field under Arabic', () {
    testWidgets('prefixText reads "+966" on the left of the number', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _field(textDirection: TextDirection.ltr, prefixText: '+966'),
        locale: const Locale('ar'),
      );
      expect(
        Directionality.of(tester.element(find.byType(SDGATextField))),
        TextDirection.rtl,
      );
      expect(
        tester.widget<Text>(find.text('+966')).textDirection,
        TextDirection.ltr,
      );
      expect(_paragraph(tester, '+966').textDirection, TextDirection.ltr);
      // Not reordered: the "+" is left of the "9".
      expect(
        _charLeft(tester, '+966', 0),
        lessThan(_charLeft(tester, '+966', 1)),
      );
      // On the left of the number, with its outer (left) corners rounded.
      expect(
        _affixRect(tester, '+966').right,
        lessThanOrEqualTo(_editableRect(tester).left),
      );
      final BorderRadius corners = _affixCorners(tester, '+966');
      expect(corners.topLeft, isNot(Radius.zero));
      expect(corners.bottomLeft, isNot(Radius.zero));
      expect(corners.topRight, Radius.zero);
      // The label keeps the ambient (right) side.
      expect(
        tester.getRect(find.text('Mobile')).right,
        moreOrLessEquals(tester.getRect(find.byType(SDGATextField)).right),
      );
    });

    testWidgets('suffixText sits on the right, reading left to right', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _field(textDirection: TextDirection.ltr, suffixText: 'ext.'),
        locale: const Locale('ar'),
      );
      expect(_paragraph(tester, 'ext.').textDirection, TextDirection.ltr);
      expect(
        _affixRect(tester, 'ext.').left,
        greaterThanOrEqualTo(_editableRect(tester).right),
      );
      final BorderRadius corners = _affixCorners(tester, 'ext.');
      expect(corners.topRight, isNot(Radius.zero));
      expect(corners.topLeft, Radius.zero);
    });

    testWidgets('a prefix widget alone keeps the ambient side', (tester) async {
      await pumpSDGA(
        tester,
        _box(
          SDGATextField(
            textDirection: TextDirection.ltr,
            decoration: const SDGAInputDecoration(
              prefix: SDGAInputTextAffix('Code'),
            ),
          ),
        ),
        locale: const Locale('ar'),
      );
      expect(
        _affixRect(tester, 'Code').left,
        greaterThanOrEqualTo(_editableRect(tester).right),
      );
    });

    testWidgets('SDGANumberInput keeps its text affixes on the ambient side', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _box(
          const SDGANumberInput(
            value: 5,
            showButtons: false,
            decoration: SDGAInputDecoration(prefixText: 'kg'),
          ),
        ),
        locale: const Locale('ar'),
      );
      expect(
        _affixRect(tester, 'kg').left,
        greaterThanOrEqualTo(_editableRect(tester).right),
      );
      expect(_paragraph(tester, 'kg').textDirection, TextDirection.rtl);
    });
  });

  testWidgets('an RTL field under Arabic is unchanged', (tester) async {
    await pumpSDGA(
      tester,
      _field(prefixText: '+966'),
      locale: const Locale('ar'),
    );
    // At the start (right), in the ambient direction, where bidi shows
    // "966+" as before; pass textDirection: TextDirection.ltr for a number.
    expect(_paragraph(tester, '+966').textDirection, TextDirection.rtl);
    expect(
      _affixRect(tester, '+966').left,
      greaterThanOrEqualTo(_editableRect(tester).right),
    );
    final BorderRadius corners = _affixCorners(tester, '+966');
    expect(corners.topRight, isNot(Radius.zero));
    expect(corners.topLeft, Radius.zero);
  });

  for (final TextDirection? fieldDirection in [null, TextDirection.ltr]) {
    testWidgets('English is unchanged (field direction: $fieldDirection)', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _field(
          textDirection: fieldDirection,
          prefixText: '+966',
          suffixText: 'ext.',
        ),
        locale: const Locale('en'),
      );
      expect(_paragraph(tester, '+966').textDirection, TextDirection.ltr);
      expect(
        _affixRect(tester, '+966').right,
        lessThanOrEqualTo(_editableRect(tester).left),
      );
      expect(
        _affixRect(tester, 'ext.').left,
        greaterThanOrEqualTo(_editableRect(tester).right),
      );
      expect(_affixCorners(tester, '+966').topLeft, isNot(Radius.zero));
      expect(_affixCorners(tester, 'ext.').topRight, isNot(Radius.zero));
    });
  }
}
