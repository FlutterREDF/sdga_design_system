import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../../helpers/helpers.dart';

final Finder _field = find.byType(EditableText);
// The cells, with the invisible text field over them.
final Finder _cells = find
    .ancestor(of: _field, matching: find.byType(Stack))
    .first;

String _text(WidgetTester tester) =>
    tester.widget<EditableText>(_field).controller.text;

// The colors of the painted cells, in order.
List<CustomPaint> _cellPaints(WidgetTester tester) => tester
    .widgetList<CustomPaint>(
      find.descendant(
        of: find.byType(SDGAOtpInput),
        matching: find.byWidgetPredicate(
          (Widget w) =>
              w is CustomPaint &&
              w.painter.runtimeType.toString() == '_CellPainter',
        ),
      ),
    )
    .toList();

String _cellsText(WidgetTester tester) => tester
    .widgetList<Text>(
      find.descendant(
        of: find.byType(SDGAOtpInput),
        matching: find.byType(Text),
      ),
    )
    .map((Text t) => t.data ?? '')
    .join();

void _mockClipboard(WidgetTester tester, String? text) {
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (MethodCall call) async {
      switch (call.method) {
        case 'Clipboard.getData':
          return text == null ? null : <String, dynamic>{'text': text};
        case 'Clipboard.hasStrings':
          return <String, dynamic>{'value': text != null};
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
}

void main() {
  testWidgets('typing fills the cells and calls onChanged and onCompleted', (
    tester,
  ) async {
    final changes = <String>[];
    final completed = <String>[];
    await pumpSDGA(
      tester,
      SDGAOtpInput(onChanged: changes.add, onCompleted: completed.add),
    );
    expect(find.byType(EditableText), findsOneWidget);
    expect(_cellPaints(tester), hasLength(6));

    await tester.enterText(_field, '12');
    await tester.pump();
    expect(_cellsText(tester), '12');
    expect(completed, isEmpty);

    await tester.enterText(_field, '123456');
    await tester.pump();
    expect(_cellsText(tester), '123456');
    expect(changes, <String>['12', '123456']);
    expect(completed, <String>['123456']);

    // A seventh digit is dropped.
    await tester.enterText(_field, '1234567');
    await tester.pump();
    expect(_text(tester), '123456');
  });

  testWidgets('a custom length shows that many cells', (tester) async {
    final completed = <String>[];
    await pumpSDGA(tester, SDGAOtpInput(length: 4, onCompleted: completed.add));
    expect(_cellPaints(tester), hasLength(4));
    await tester.enterText(_field, '9876');
    expect(completed, <String>['9876']);
  });

  testWidgets('Eastern Arabic and Persian digits become Western digits and '
      'other characters are dropped', (tester) async {
    await pumpSDGA(tester, const SDGAOtpInput());
    await tester.enterText(_field, '١٢٣۴۵۶');
    expect(_text(tester), '123456');

    await tester.enterText(_field, '');
    await tester.enterText(_field, 'Your code: 12-3 4a');
    expect(_text(tester), '1234');
  });

  testWidgets('a pasted whole code replaces the digits already entered', (
    tester,
  ) async {
    final completed = <String>[];
    await pumpSDGA(tester, SDGAOtpInput(onCompleted: completed.add));
    await tester.enterText(_field, '12');
    // The platform inserts the pasted text at the caret.
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: '12٦٥٤٣٢١',
        selection: TextSelection.collapsed(offset: 8),
      ),
    );
    await tester.pump();
    expect(_text(tester), '654321');
    expect(completed, <String>['654321']);
  });

  testWidgets('long press shows a paste menu that replaces the code', (
    tester,
  ) async {
    _mockClipboard(tester, 'رمزك: ٤٤٥٥٦٦');
    final completed = <String>[];
    await pumpSDGA(tester, SDGAOtpInput(onCompleted: completed.add));
    await tester.enterText(_field, '1');
    await tester.longPress(_cells);
    await tester.pumpAndSettle();
    expect(find.text('Paste'), findsOneWidget);

    await tester.tap(find.text('Paste'));
    await tester.pumpAndSettle();
    expect(_text(tester), '445566');
    expect(completed, <String>['445566']);
    expect(find.text('Paste'), findsNothing);
  });

  group('paste', () {
    Future<void> menuPaste(WidgetTester tester) async {
      await tester.longPress(_cells);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Paste'));
      await tester.pumpAndSettle();
    }

    Future<void> keyboardPaste(WidgetTester tester) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
    }

    for (final bool menu in <bool>[true, false]) {
      final String how = menu ? 'the menu' : 'Ctrl+V';
      testWidgets('$how inserts a part of a code after the digits', (
        tester,
      ) async {
        _mockClipboard(tester, '٥6');
        await pumpSDGA(tester, const SDGAOtpInput());
        await tester.tap(_cells);
        await tester.enterText(_field, '1234');
        await tester.pump();
        menu ? await menuPaste(tester) : await keyboardPaste(tester);
        expect(_text(tester), '123456');
      });

      testWidgets('$how leaves the code as it was for text without digits', (
        tester,
      ) async {
        _mockClipboard(tester, 'hello');
        await pumpSDGA(tester, const SDGAOtpInput());
        await tester.tap(_cells);
        await tester.enterText(_field, '1234');
        await tester.pump();
        menu ? await menuPaste(tester) : await keyboardPaste(tester);
        expect(_text(tester), '1234');
      });
    }
  });

  testWidgets('no paste menu when the clipboard is empty', (tester) async {
    _mockClipboard(tester, null);
    await pumpSDGA(tester, const SDGAOtpInput());
    await tester.longPress(_cells);
    await tester.pumpAndSettle();
    expect(find.text('Paste'), findsNothing);
  });

  testWidgets('backspace clears the last digit', (tester) async {
    final changes = <String>[];
    await pumpSDGA(tester, SDGAOtpInput(onChanged: changes.add));
    await tester.tap(_cells);
    await tester.pump();
    await tester.enterText(_field, '123');
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    expect(_text(tester), '12');
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    expect(_text(tester), '1');
    expect(changes.last, '1');
  });

  testWidgets('the caret stays after the last digit', (tester) async {
    final controller = TextEditingController(text: '123');
    addTearDown(controller.dispose);
    await pumpSDGA(tester, SDGAOtpInput(controller: controller));
    controller.selection = const TextSelection.collapsed(offset: 1);
    expect(controller.selection, const TextSelection.collapsed(offset: 3));

    // A tap doesn't move it either.
    await tester.tapAt(tester.getTopLeft(_cells));
    await tester.pump();
    expect(controller.selection, const TextSelection.collapsed(offset: 3));
  });

  testWidgets('a keyboard selection collapses to the end; a select-all is '
      'kept and replaced as a whole', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await pumpSDGA(tester, SDGAOtpInput(controller: controller));
    await tester.tap(_cells);
    await tester.enterText(_field, '1234');
    await tester.pump();

    // Shift+Left would select digits the cells can't show.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    expect(controller.selection, const TextSelection.collapsed(offset: 4));
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    expect(controller.text, '123');

    // Select all shows every filled cell focused, and a backspace clears
    // the whole code.
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(
      controller.selection,
      const TextSelection(baseOffset: 0, extentOffset: 3),
    );
    final List<double> bars = _cellPaints(tester)
        .map((CustomPaint p) => (p.painter! as dynamic).look.bar as double)
        .toList();
    expect(bars, <double>[1, 1, 1, 0, 0, 0]);
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    expect(controller.text, '');
  });

  testWidgets('text set on the controller is cleaned up and clear() empties '
      'the cells', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await pumpSDGA(tester, SDGAOtpInput(length: 4, controller: controller));
    controller.text = '٠١٢٣٤٥';
    await tester.pump();
    expect(controller.text, '0123');
    expect(_cellsText(tester), '0123');

    controller.clear();
    await tester.pump();
    expect(_cellsText(tester), '');
  });

  testWidgets('tapping focuses the field and the first empty cell shows the '
      'focus', (tester) async {
    await pumpSDGA(tester, const SDGAOtpInput(length: 4));
    final colors = colorsOf(tester);
    await tester.tap(_cells);
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.enterText(_field, '12');
    await tester.pumpAndSettle();

    final List<CustomPaint> paints = _cellPaints(tester);
    Color? border(int i) =>
        (paints[i].painter! as dynamic).look.border as Color?;
    double bar(int i) => (paints[i].painter! as dynamic).look.bar as double;
    expect(border(2), colors.forms.fieldBorderPressed);
    expect(bar(2), 1);
    expect(border(0), colors.forms.fieldBorderDefault);
    expect(bar(0), 0);
  });

  testWidgets('the cells run left to right in a right-to-left layout', (
    tester,
  ) async {
    await pumpSDGA(
      tester,
      const SDGAOtpInput(
        length: 4,
        decoration: SDGAInputDecoration(labelText: 'رمز التحقق'),
      ),
      textDirection: TextDirection.rtl,
    );
    await tester.enterText(_field, '1234');
    await tester.pump();
    final double x1 = tester.getCenter(find.text('1')).dx;
    final double x2 = tester.getCenter(find.text('2')).dx;
    final double x4 = tester.getCenter(find.text('4')).dx;
    expect(x1, lessThan(x2));
    expect(x2, lessThan(x4));
    // The field sits at the start (right) of the available width, with its
    // label.
    final Rect field = tester.getRect(_cells);
    final Rect label = tester.getRect(find.text('رمز التحقق'));
    expect(label.right, moreOrLessEquals(field.right));
    expect(
      tester.widget<EditableText>(_field).textDirection,
      TextDirection.ltr,
    );
  });

  testWidgets('autofills the SMS code with a numeric keyboard', (tester) async {
    await pumpSDGA(tester, const SDGAOtpInput());
    final EditableText editable = tester.widget<EditableText>(_field);
    expect(editable.autofillHints, <String>[AutofillHints.oneTimeCode]);
    expect(editable.keyboardType, TextInputType.number);
    expect(editable.textInputAction, TextInputAction.done);

    await pumpSDGA(tester, const SDGAOtpInput(autofillHints: <String>[]));
    expect(tester.widget<EditableText>(_field).autofillHints, isEmpty);
  });

  testWidgets('obscureText shows the obscuring character', (tester) async {
    await pumpSDGA(tester, const SDGAOtpInput(length: 4, obscureText: true));
    await tester.enterText(_field, '12');
    await tester.pump();
    expect(_cellsText(tester), '••');
    expect(tester.widget<EditableText>(_field).obscureText, isTrue);
  });

  testWidgets('errorText shows the SDGA error and red cell borders', (
    tester,
  ) async {
    for (final config in SDGATestConfig.all) {
      await pumpSDGA(
        tester,
        const SDGAOtpInput(
          length: 4,
          decoration: SDGAInputDecoration(
            labelText: 'Code',
            errorText: 'The code is incorrect',
          ),
        ),
        brightness: config.brightness,
        textDirection: config.textDirection,
      );
      await tester.pumpAndSettle();
      final colors = colorsOf(tester);
      expect(
        find.text('The code is incorrect'),
        findsOneWidget,
        reason: '$config',
      );
      final Text error = tester.widget<Text>(
        find.text('The code is incorrect'),
      );
      expect(error.style?.color, colors.texts.error, reason: '$config');
      for (final CustomPaint paint in _cellPaints(tester)) {
        expect(
          (paint.painter! as dynamic).look.border,
          colors.forms.fieldBorderError,
          reason: '$config',
        );
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('helperText shows under the cells', (tester) async {
    await pumpSDGA(
      tester,
      const SDGAOtpInput(
        decoration: SDGAInputDecoration(helperText: 'Sent to 05•••0123'),
      ),
    );
    expect(find.text('Sent to 05•••0123'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Sent to 05•••0123')).dy,
      greaterThan(tester.getBottomLeft(_cells).dy),
    );
  });

  testWidgets('disabled: no input, disabled colors', (tester) async {
    final controller = TextEditingController(text: '12');
    addTearDown(controller.dispose);
    for (final brightness in Brightness.values) {
      await pumpSDGA(
        tester,
        SDGAOtpInput(
          length: 4,
          controller: controller,
          decoration: const SDGAInputDecoration(enabled: false),
        ),
        brightness: brightness,
      );
      final colors = colorsOf(tester);
      await tester.tap(_cells, warnIfMissed: false);
      await tester.pump();
      expect(tester.widget<EditableText>(_field).readOnly, isTrue);
      expect(tester.widget<EditableText>(_field).focusNode.hasFocus, isFalse);
      final dynamic look = _cellPaints(tester).first.painter! as dynamic;
      expect(look.look.border, colors.borders.disabled);
      expect(look.look.fill, isNull);
      expect(
        tester.widget<Text>(find.text('1')).style?.color,
        colors.globals.textDefaultDisabled,
      );
    }
  });

  testWidgets('dark mode uses the dark field tokens', (tester) async {
    await pumpSDGA(
      tester,
      const SDGAOtpInput(length: 4),
      brightness: Brightness.dark,
    );
    final colors = colorsOf(tester);
    final dynamic look = _cellPaints(tester).first.painter! as dynamic;
    expect(look.look.fill, colors.forms.fieldBackgroundDefault);
    expect(look.look.border, colors.forms.fieldBorderDefault);
    expect(
      colors.forms.fieldBackgroundDefault,
      isNot(SDGAColorScheme.light().forms.fieldBackgroundDefault),
    );
  });

  for (final TextDirection direction in TextDirection.values) {
    for (final TextAlign align in [TextAlign.start, TextAlign.center]) {
      testWidgets('an error does not move the cells or get cut '
          '(${direction.name}, ${align.name})', (tester) async {
        // Wider than the four cells (184px), which used to cut it.
        const String error = 'Wrong code, try again';
        Future<void> pump(String? errorText) => pumpSDGA(
          tester,
          Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 360,
              child: SDGAOtpInput(
                length: 4,
                textAlign: align,
                decoration: SDGAInputDecoration(
                  labelText: 'Code',
                  errorText: errorText,
                ),
              ),
            ),
          ),
          textDirection: direction,
        );
        await pump(null);
        final Rect cellsBefore = tester.getRect(_cells);
        await pump(error);
        await tester.pumpAndSettle();
        expect(tester.getRect(_cells), cellsBefore);
        final Rect field = tester.getRect(find.byType(SDGAOtpInput));
        expect(field.width, 360);
        final RenderParagraph paragraph = tester.renderObject(find.text(error));
        expect(paragraph.didExceedMaxLines, isFalse);
        final Rect text = tester.getRect(find.text(error));
        final Rect label = tester.getRect(find.text('Code'));
        if (align == TextAlign.center) {
          expect(cellsBefore.center.dx, moreOrLessEquals(field.center.dx));
          // The icon and the text are centered together.
          final Rect icon = tester.getRect(
            find.byIcon(SDGAIconsStroke.helpCircle),
          );
          expect(
            icon.expandToInclude(text).center.dx - field.center.dx,
            moreOrLessEquals(0, epsilon: 1),
          );
          expect(
            label.center.dx,
            moreOrLessEquals(field.center.dx, epsilon: 1),
          );
        } else if (direction == TextDirection.ltr) {
          expect(cellsBefore.left, field.left);
          expect(label.left, field.left);
        } else {
          expect(cellsBefore.right, field.right);
          expect(label.right, field.right);
        }
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('in an unbounded width the field fits its cells and texts', (
    tester,
  ) async {
    const String helper = 'Try 1234: any other complete code shows the error.';
    await pumpSDGA(
      tester,
      const SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SDGAOtpInput(
          length: 4,
          decoration: SDGAInputDecoration(helperText: helper),
        ),
      ),
    );
    final RenderParagraph paragraph = tester.renderObject(find.text(helper));
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(
      tester.getSize(find.byType(SDGAOtpInput)).width,
      greaterThan(tester.getSize(_cells).width),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a long error wraps within a narrow width', (tester) async {
    const String error =
        'The code is incorrect. Check the SMS we sent and try again later.';
    await pumpSDGA(
      tester,
      const Center(
        child: SizedBox(
          width: 220,
          child: SDGAOtpInput(
            length: 4,
            decoration: SDGAInputDecoration(errorText: error, errorMaxLines: 4),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.text(error)).width, lessThanOrEqualTo(220));
    expect(tester.getSize(find.byType(SDGAOtpInput)).width, 220);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the helper and error texts are one line by default', (
    tester,
  ) async {
    const String error =
        'The code is incorrect. Check the SMS we sent and try again later.';
    await pumpSDGA(
      tester,
      const Center(
        child: SizedBox(
          width: 220,
          child: SDGAOtpInput(
            length: 4,
            decoration: SDGAInputDecoration(errorText: error),
          ),
        ),
      ),
    );
    final RenderParagraph paragraph = tester.renderObject(find.text(error));
    // An ellipsis without maxLines keeps the text to one line.
    expect(paragraph.overflow, TextOverflow.ellipsis);
    expect(paragraph.didExceedMaxLines, isTrue);
    expect(paragraph.size.height, lessThan(2 * 20)); // 20 a line
    expect(tester.takeException(), isNull);
  });

  group('intrinsic sizes', () {
    testWidgets('works as the content of an AlertDialog', (tester) async {
      await pumpSDGA(
        tester,
        const AlertDialog(
          title: Text('Verify'),
          content: SDGAOtpInput(
            length: 4,
            decoration: SDGAInputDecoration(
              labelText: 'Code',
              helperText: 'Sent by SMS',
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_cells), const Size(4 * 40 + 3 * 8, 40));
      expect(
        tester.getSize(find.byType(SDGAOtpInput)).width,
        greaterThanOrEqualTo(4 * 40 + 3 * 8),
      );
      expect(find.text('Sent by SMS'), findsOneWidget);
    });

    testWidgets('inside IntrinsicWidth it is as wide as its cells', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        const Center(child: IntrinsicWidth(child: SDGAOtpInput(length: 4))),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(SDGAOtpInput)).width, 4 * 40 + 3 * 8);
      expect(tester.getSize(_cells), const Size(4 * 40 + 3 * 8, 40));
    });

    testWidgets('inside IntrinsicHeight it is as high as its content', (
      tester,
    ) async {
      const Key side = Key('side');
      await pumpSDGA(
        tester,
        const Align(
          alignment: Alignment.topCenter,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(
                  child: SDGAOtpInput(
                    length: 4,
                    decoration: SDGAInputDecoration(labelText: 'Code'),
                  ),
                ),
                SizedBox(key: side, width: 10),
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final double height = tester.getSize(find.byType(SDGAOtpInput)).height;
      expect(tester.getSize(_cells).height, 40);
      expect(height, greaterThan(40));
      expect(tester.getSize(find.byKey(side)).height, height);
    });
  });

  testWidgets('custom label, helper and error widgets follow textAlign', (
    tester,
  ) async {
    Future<void> pump(SDGAInputDecoration decoration) => pumpSDGA(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 360,
          child: SDGAOtpInput(
            length: 4,
            textAlign: TextAlign.center,
            decoration: decoration,
          ),
        ),
      ),
    );
    await pump(
      const SDGAInputDecoration(label: Text('Label'), helper: Text('Helper')),
    );
    await tester.pumpAndSettle();
    expect(tester.getCenter(find.text('Label')).dx, moreOrLessEquals(180));
    expect(tester.getCenter(find.text('Helper')).dx, moreOrLessEquals(180));

    await pump(const SDGAInputDecoration(error: Text('Error')));
    await tester.pumpAndSettle();
    expect(tester.getCenter(find.text('Error')).dx, moreOrLessEquals(180));
    expect(tester.takeException(), isNull);
  });

  testWidgets('cells are as high as a text field and shrink to fit', (
    tester,
  ) async {
    await pumpSDGA(tester, const Center(child: SDGAOtpInput()));
    expect(tester.getSize(_cells), const Size(6 * 40 + 5 * 8, 40));

    await pumpSDGA(
      tester,
      const Center(
        child: SDGAOtpInput(
          decoration: SDGAInputDecoration(size: SDGAInputSize.medium),
        ),
      ),
    );
    expect(tester.getSize(_cells).height, 32);

    await pumpSDGA(
      tester,
      const Center(child: SizedBox(width: 200, child: SDGAOtpInput(length: 8))),
    );
    expect(tester.getSize(_cells).width, 200);
    expect(tester.takeException(), isNull);
  });

  testWidgets('grows with the text scale', (tester) async {
    await pumpSDGA(
      tester,
      const Center(child: SDGAOtpInput(length: 4)),
      mediaQuery: (MediaQueryData data) =>
          data.copyWith(textScaler: const TextScaler.linear(2)),
    );
    expect(tester.getSize(_cells).height, greaterThan(40));
    expect(tester.takeException(), isNull);
  });

  testWidgets('screen readers hear one text field with the label and the '
      'number of digits', (tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await pumpSDGA(tester, const SDGAOtpInput());
    expect(
      tester.getSemantics(_field),
      matchesSemantics(
        label: 'Verification code',
        hint: '6 digits',
        isTextField: true,
        isEnabled: true,
        hasEnabledState: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    final int textFields = allSemanticsNodes(tester)
        .where(
          (SemanticsNode n) => n.getSemanticsData().flagsCollection.isTextField,
        )
        .length;
    expect(textFields, 1);

    // The label text, in Arabic.
    await pumpSDGA(
      tester,
      const SDGAOtpInput(
        length: 4,
        decoration: SDGAInputDecoration(labelText: 'رمز التحقق المرسل'),
      ),
      textDirection: TextDirection.rtl,
    );
    final SemanticsData data = tester.getSemantics(_field).getSemanticsData();
    expect(data.label, 'رمز التحقق المرسل');
    expect(data.hint, '4 أرقام');
    expect(find.bySemanticsLabel('رمز التحقق المرسل'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('an error marks the field invalid for screen readers', (
    tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await pumpSDGA(
      tester,
      const SDGAOtpInput(decoration: SDGAInputDecoration(errorText: 'Wrong')),
    );
    expect(
      tester.getSemantics(_field).getSemanticsData().validationResult,
      SemanticsValidationResult.invalid,
    );
    handle.dispose();
  });

  group('SDGAOtpFormField', () {
    testWidgets('validates, saves and resets', (tester) async {
      final formKey = GlobalKey<FormState>();
      String? saved;
      await pumpSDGA(
        tester,
        Form(
          key: formKey,
          child: SDGAOtpFormField(
            length: 4,
            validator: (String? code) =>
                (code?.length ?? 0) < 4 ? 'Enter the 4-digit code' : null,
            onSaved: (String? code) => saved = code,
          ),
        ),
      );
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Enter the 4-digit code'), findsOneWidget);

      await tester.enterText(_field, '٩٨٧٦');
      expect(formKey.currentState!.validate(), isTrue);
      await tester.pumpAndSettle();
      expect(find.text('Enter the 4-digit code'), findsNothing);
      formKey.currentState!.save();
      expect(saved, '9876');

      formKey.currentState!.reset();
      await tester.pump();
      expect(_text(tester), '');
    });

    testWidgets('follows its controller', (tester) async {
      final controller = TextEditingController(text: '12');
      addTearDown(controller.dispose);
      final fieldKey = GlobalKey<FormFieldState<String>>();
      await pumpSDGA(
        tester,
        SDGAOtpFormField(key: fieldKey, controller: controller),
      );
      expect(fieldKey.currentState!.value, '12');
      controller.clear();
      await tester.pump();
      expect(fieldKey.currentState!.value, '');
    });

    testWidgets('reset goes back to the starting code after a rebuild', (
      tester,
    ) async {
      final controller = TextEditingController(text: '12');
      addTearDown(controller.dispose);
      final fieldKey = GlobalKey<FormFieldState<String>>();
      final changes = <String>[];
      Widget build() => SDGAOtpFormField(
        key: fieldKey,
        length: 4,
        controller: controller,
        onChanged: changes.add,
      );
      await pumpSDGA(tester, build());
      await tester.enterText(_field, '9876');
      await tester.pump();
      // A parent rebuild passes the controller's new text as initialValue.
      await pumpSDGA(tester, build());

      fieldKey.currentState!.reset();
      await tester.pump();
      expect(controller.text, '12');
      expect(fieldKey.currentState!.value, '12');
      expect(_text(tester), '12');
      expect(changes.last, '12');
    });

    testWidgets('cleans up a controller text set before it was built', (
      tester,
    ) async {
      final controller = TextEditingController(text: '١٢x3');
      addTearDown(controller.dispose);
      final fieldKey = GlobalKey<FormFieldState<String>>();
      await pumpSDGA(
        tester,
        SDGAOtpFormField(key: fieldKey, length: 4, controller: controller),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(controller.text, '123');
      expect(fieldKey.currentState!.value, '123');
      expect(_cellsText(tester), '123');
    });

    testWidgets('the initial value is the code the cells show', (tester) async {
      final fieldKey = GlobalKey<FormFieldState<String>>();
      final validated = <String?>[];
      String? saved;
      await pumpSDGA(
        tester,
        SDGAOtpFormField(
          key: fieldKey,
          length: 4,
          initialValue: '١٢٣٤٥',
          validator: (String? code) {
            validated.add(code);
            return null;
          },
          onSaved: (String? code) => saved = code,
        ),
      );
      await tester.pump();
      expect(_cellsText(tester), '1234');
      expect(fieldKey.currentState!.value, '1234');
      fieldKey.currentState!.validate();
      fieldKey.currentState!.save();
      expect(validated, <String?>['1234']);
      expect(saved, '1234');

      await tester.enterText(_field, '9');
      await tester.pump();
      fieldKey.currentState!.reset();
      await tester.pump();
      expect(fieldKey.currentState!.value, '1234');
      expect(_text(tester), '1234');

      // The text of a controller, too.
      final controller = TextEditingController(text: '٩٨x٧');
      addTearDown(controller.dispose);
      final otherKey = GlobalKey<FormFieldState<String>>();
      await pumpSDGA(
        tester,
        SDGAOtpFormField(key: otherKey, length: 4, controller: controller),
      );
      expect(otherKey.currentState!.value, '987');
    });

    testWidgets('restorationId restores the code', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          restorationScopeId: 'app',
          theme: sdgaTheme(),
          home: Scaffold(
            body: SDGAOtpFormField(length: 4, restorationId: 'code'),
          ),
        ),
      );
      await tester.enterText(_field, '١٢٣');
      await tester.pump();
      expect(_text(tester), '123');

      await tester.restartAndRestore();
      expect(_text(tester), '123');
      expect(_cellsText(tester), '123');
      final FormFieldState<String> state = tester.state(
        find.byType(SDGAOtpFormField),
      );
      expect(state.value, '123');

      // And back to the restored code after a change.
      final TestRestorationData data = await tester.getRestorationData();
      await tester.enterText(_field, '9876');
      await tester.pump();
      await tester.restoreFrom(data);
      expect(_text(tester), '123');
    });

    testWidgets('errorBuilder', (tester) async {
      final fieldKey = GlobalKey<FormFieldState<String>>();
      await pumpSDGA(
        tester,
        SDGAOtpFormField(
          key: fieldKey,
          validator: (_) => 'bad',
          errorBuilder: (BuildContext context, String error) =>
              SDGAInputHelper('Custom: $error'),
        ),
      );
      fieldKey.currentState!.validate();
      await tester.pumpAndSettle();
      expect(find.text('Custom: bad'), findsOneWidget);
    });
  });
}
