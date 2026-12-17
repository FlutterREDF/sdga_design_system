// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../helpers/helpers.dart';

const String _label = 'A label that is longer than its helper text';
const String _helper = 'Short help';

void main() {
  final Map<String, Widget> layouts = {
    'radio': RadioGroup<int>(
      groupValue: 1,
      onChanged: (_) {},
      child: const SDGARadio<int>.layout(
        value: 1,
        labelText: _label,
        helperText: _helper,
      ),
    ),
    'checkbox': SDGACheckbox.layout(
      value: true,
      onChanged: (_) {},
      labelText: _label,
      helperText: _helper,
    ),
    'switch': SDGASwitch.layout(
      value: true,
      onChanged: (_) {},
      labelText: _label,
      helperText: _helper,
    ),
  };

  for (final MapEntry(key: name, value: layout) in layouts.entries) {
    for (final textDirection in TextDirection.values) {
      testWidgets('$name: helper text starts under the label '
          '(${textDirection.name})', (tester) async {
        await pumpSDGA(
          tester,
          Align(
            alignment: Alignment.topCenter,
            child: SizedBox(width: 600, child: layout),
          ),
          textDirection: textDirection,
          surfaceSize: const Size(800, 400),
          settle: true,
        );
        final Rect label = tester.getRect(find.text(_label));
        final Rect helper = tester.getRect(find.text(_helper));
        if (textDirection == TextDirection.rtl) {
          expect(helper.right, moreOrLessEquals(label.right));
        } else {
          expect(helper.left, moreOrLessEquals(label.left));
        }
      });
    }
  }
}
