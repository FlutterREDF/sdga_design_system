// Regression tests for REVIEW.md "Forms" findings in
// lib/src/widgets/toggleables.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

const _longHelper = 'A helper text that is long enough to wrap onto a second '
    'line inside a 400 pixel wide column, so it fills the width.';

void main() {
  for (final size in [SDGACheckBoxSize.small, SDGACheckBoxSize.extraSmall]) {
    reviewTestWidgets(
        'Forms H3: ${size.name} checkbox layout with an alert message lays out',
        (tester) async {
      await pumpSDGA(
        tester,
        SDGACheckbox.layout(
          size: size,
          value: false,
          labelText: 'x',
          alertMessage: 'Required',
          onChanged: (_) {},
        ),
      );
      expect(tester.takeException(), isNull);
    }, skip: 'REVIEW Forms H3');
  }

  final layouts = <String, Widget Function(String? helper, String? alert)>{
    'checkbox': (h, a) => SDGACheckbox.layout(
        value: false,
        labelText: 'Label',
        helperText: h,
        alertMessage: a,
        onChanged: (_) {}),
    'radio': (h, a) => SDGARadio<int>.layout(
        value: 1,
        groupValue: 0,
        labelText: 'Label',
        helperText: h,
        alertMessage: a,
        onChanged: (_) {}),
    'switch': (h, a) => SDGASwitch.layout(
        value: false,
        labelText: 'Label',
        helperText: h,
        alertMessage: a,
        onChanged: (_) {}),
  };
  for (final dir in TextDirection.values) {
    for (final e in layouts.entries) {
      reviewTestWidgets(
          'Forms M1 / Foundations F7: ${e.key} helper and alert text align with '
          'the label (${dir.name})', (tester) async {
        await pumpSDGA(
          tester,
          SizedBox(width: 400, child: e.value(_longHelper, 'Alert')),
          textDirection: dir,
        );
        final label = tester.getRect(find.text('Label'));
        // The helper wraps, so its box spans from its start inset to the end.
        final helper = tester.getRect(find.text(_longHelper));
        final alert = tester.getRect(find.text('Alert'));
        if (dir == TextDirection.ltr) {
          expect(helper.left, label.left, reason: 'helper x');
          expect(alert.left, label.left, reason: 'alert x');
        } else {
          expect(helper.right, label.right, reason: 'helper x');
          expect(alert.right, label.right, reason: 'alert x');
        }
      }, skip: 'REVIEW Forms M1');
    }
  }

  reviewTestWidgets(
      'Forms M2: a read-only checkbox or radio label is not greyed as disabled',
      (tester) async {
    await pumpSDGA(
      tester,
      Column(children: [
        SDGACheckbox.layout(
            value: true,
            readonly: true,
            labelText: 'Agreed',
            onChanged: (_) {}),
        SDGARadio<int>.layout(
            value: 1,
            groupValue: 1,
            readonly: true,
            labelText: 'Picked',
            onChanged: (_) {}),
      ]),
    );
    final colors = colorsOf(tester);
    for (final text in ['Agreed', 'Picked']) {
      final style = DefaultTextStyle.of(tester.element(find.text(text))).style;
      expect(style.color, isNot(colors.globals.textDefaultDisabled),
          reason: '$text label is greyed');
    }
  }, skip: 'REVIEW Forms M2');

  reviewTestWidgets(
      'Forms M6: a long alert message wraps instead of overflowing',
      (tester) async {
    await pumpSDGA(
      tester,
      Align(
        alignment: AlignmentDirectional.topStart,
        child: SizedBox(
          width: 200,
          child: SDGACheckbox.layout(
            value: false,
            labelText: 'Terms',
            alertMessage:
                'You must accept the terms and conditions before continuing',
            onChanged: (_) {},
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  }, skip: 'REVIEW Forms M6');

  reviewTestWidgets('Forms L4: checking a checkbox fades its fill in',
      (tester) async {
    final value = ValueNotifier(false);
    await pumpSDGA(
      tester,
      Center(
        child: ValueListenableBuilder<bool>(
          valueListenable: value,
          builder: (_, v, _) => SDGACheckbox(value: v, onChanged: (_) {}),
        ),
      ),
    );
    value.value = true; // no pointer, so no pressed/hover reactions
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50)); // a quarter of 200 ms
    final fills = <Color>[];
    expect(
      tester.renderObject(find.byType(SDGACheckbox)),
      paints
        ..everything((method, args) {
          if (method == #drawRRect) {
            final paint = args[1] as Paint;
            if (paint.style == PaintingStyle.fill) fills.add(paint.color);
          }
          return true;
        }),
    );
    expect(fills, isNotEmpty);
    expect(fills.last.a, lessThan(0.9),
        reason: 'fill should be mid-fade, not fully opaque');
  }, skip: 'REVIEW Forms L4');
}
