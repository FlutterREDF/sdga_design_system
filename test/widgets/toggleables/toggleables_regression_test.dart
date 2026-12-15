// Regression tests for "Forms" issues in
// lib/src/widgets/toggleables.
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

const _longHelper =
    'A helper text that is long enough to wrap onto a second '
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
      },
    );
  }

  final layouts = <String, Widget Function(String? helper, String? alert)>{
    'checkbox': (h, a) => SDGACheckbox.layout(
      value: false,
      labelText: 'Label',
      helperText: h,
      alertMessage: a,
      onChanged: (_) {},
    ),
    'radio': (h, a) => RadioGroup<int>(
      groupValue: 0,
      onChanged: (_) {},
      child: SDGARadio<int>.layout(
        value: 1,
        labelText: 'Label',
        helperText: h,
        alertMessage: a,
      ),
    ),
    'switch': (h, a) => SDGASwitch.layout(
      value: false,
      labelText: 'Label',
      helperText: h,
      alertMessage: a,
      onChanged: (_) {},
    ),
  };
  for (final dir in TextDirection.values) {
    for (final e in layouts.entries) {
      reviewTestWidgets(
        'Forms M1 / Foundations F7: ${e.key} helper and alert text align with '
        'the label (${dir.name})',
        (tester) async {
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
        },
      );
    }
  }

  reviewTestWidgets(
    'Forms M2: a read-only checkbox or radio label is not greyed as disabled',
    (tester) async {
      await pumpSDGA(
        tester,
        Column(
          children: [
            SDGACheckbox.layout(
              value: true,
              readonly: true,
              labelText: 'Agreed',
              onChanged: (_) {},
            ),
            RadioGroup<int>(
              groupValue: 1,
              onChanged: (_) {},
              child: const SDGARadio<int>.layout(
                value: 1,
                readonly: true,
                labelText: 'Picked',
              ),
            ),
          ],
        ),
      );
      final colors = colorsOf(tester);
      for (final text in ['Agreed', 'Picked']) {
        final style = DefaultTextStyle.of(
          tester.element(find.text(text)),
        ).style;
        expect(
          style.color,
          isNot(colors.globals.textDefaultDisabled),
          reason: '$text label is greyed',
        );
      }
    },
  );

  reviewTestWidgets(
    'Forms M2: a read-only checkbox is announced as read-only, not disabled',
    (tester) async {
      await pumpSDGA(
        tester,
        Column(
          children: [
            SDGACheckbox.layout(
              value: true,
              readonly: true,
              labelText: 'Agreed',
              onChanged: (_) {},
            ),
            SDGACheckbox.layout(
              value: true,
              labelText: 'Disabled',
              onChanged: null,
            ),
          ],
        ),
      );
      final readonly = tester
          .getSemantics(find.text('Agreed'))
          .getSemanticsData();
      expect(readonly.hasFlag(SemanticsFlag.isReadOnly), isTrue);
      expect(readonly.hasFlag(SemanticsFlag.hasEnabledState), isTrue);
      expect(readonly.hasFlag(SemanticsFlag.isEnabled), isTrue);
      expect(readonly.hasAction(SemanticsAction.tap), isFalse);

      final disabled = tester
          .getSemantics(find.text('Disabled'))
          .getSemanticsData();
      expect(disabled.hasFlag(SemanticsFlag.isReadOnly), isFalse);
      expect(disabled.hasFlag(SemanticsFlag.isEnabled), isFalse);
      final colors = colorsOf(tester);
      expect(
        DefaultTextStyle.of(tester.element(find.text('Disabled'))).style.color,
        colors.globals.textDefaultDisabled,
      );
    },
  );

  reviewTestWidgets(
    'Forms M1: a trailing switch keeps its alert text 8px after the icon',
    (tester) async {
      await pumpSDGA(
        tester,
        SizedBox(
          width: 400,
          child: SDGASwitch.layout(
            value: false,
            labelText: 'Label',
            alertMessage: 'Alert',
            trailSwitch: true,
            onChanged: (_) {},
          ),
        ),
      );
      final icon = tester.getRect(find.byType(SDGAFeedbackIcon));
      final alert = tester.getRect(find.text('Alert'));
      expect(alert.left - icon.right, 8);
    },
  );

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
    },
  );

  reviewTestWidgets('Forms L4: checking a checkbox fades its fill in', (
    tester,
  ) async {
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
      paints..everything((method, args) {
        if (method == #drawRRect) {
          final paint = args[1] as Paint;
          if (paint.style == PaintingStyle.fill) fills.add(paint.color);
        }
        return true;
      }),
    );
    expect(fills, isNotEmpty);
    expect(
      fills.last.a,
      lessThan(0.9),
      reason: 'fill should be mid-fade, not fully opaque',
    );
  });

  testWidgets(
    'Forms: after a drag, a later switch value change animates with the '
    'normal curve',
    (tester) async {
      final value = ValueNotifier(false);
      addTearDown(value.dispose);
      await pumpSDGA(
        tester,
        Center(
          child: ValueListenableBuilder<bool>(
            valueListenable: value,
            builder: (_, v, _) =>
                SDGASwitch(value: v, onChanged: (v) => value.value = v),
          ),
        ),
      );
      // The switch's painter is a (library-private) SDGAToggleablePainter.
      CurvedAnimation position() =>
          (tester
                          .widget<CustomPaint>(
                            find.descendant(
                              of: find.byType(SDGASwitch),
                              matching: find.byWidgetPredicate(
                                (w) =>
                                    w is CustomPaint &&
                                    w.size == const Size(52, 32),
                              ),
                            ),
                          )
                          .painter
                      as dynamic)
                  .position
              as CurvedAnimation;

      // Drag part of the way, so the drag switches the curve to linear.
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(SDGASwitch)),
      );
      for (var i = 0; i < 9; i++) {
        await gesture.moveBy(const Offset(4, 0));
        await tester.pump();
      }
      expect(position().value, inExclusiveRange(0.5, 1.0));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(value.value, isTrue);

      value.value = false; // a later change, not a drag
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final pos = position();
      final t = pos.parent.value;
      expect(t, inExclusiveRange(0.0, 1.0));
      expect(
        pos.value,
        closeTo(Curves.easeOut.transform(t), 1e-9),
        reason: 'expected the easeIn/easeOut curve, not linear',
      );
      expect(pos.value, isNot(closeTo(t, 1e-3)));
    },
  );
}
