import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

/// [child] in a box [width] wide at the top of the screen.
Widget _box(Widget child, {double width = 400}) => Align(
  alignment: Alignment.topCenter,
  child: SizedBox(width: width, child: child),
);

Rect _row(WidgetTester tester) =>
    tester.getRect(find.byType(SDGADescriptionItem).first);

Color? _colorOf(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).text.style?.color;

void main() {
  group('detectTextDirection', () {
    TextDirection detect(String text) =>
        SDGADescriptionItem.detectTextDirection(text);

    test('numbers, phone numbers, IBANs and e-mails are LTR', () {
      expect(detect('+966 55 123 4567'), TextDirection.ltr);
      expect(detect('SA03 8000 0000 6080 1016 7519'), TextDirection.ltr);
      expect(detect('n.alotaibi@example.sa'), TextDirection.ltr);
      expect(detect('12/05/2025'), TextDirection.ltr);
      expect(detect('1,250.00'), TextDirection.ltr);
      expect(detect(''), TextDirection.ltr);
    });

    test('Arabic text and Arabic-Indic digits are RTL', () {
      expect(detect('الرياض'), TextDirection.rtl);
      expect(detect('5 أيام عمل'), TextDirection.rtl);
      expect(detect('1,250.00 ر.س'), TextDirection.rtl);
      expect(detect('١٢٣٤'), TextDirection.rtl);
      expect(detect('۱۲۳'), TextDirection.rtl);
    });

    test('the first letter decides mixed text', () {
      expect(detect('Riyadh الرياض'), TextDirection.ltr);
      expect(detect('الرياض Riyadh'), TextDirection.rtl);
      expect(detect('٣ Riyadh'), TextDirection.ltr);
    });
  });

  group('side by side', () {
    testWidgets('RTL: an LTR value sits at the left (end) edge', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _box(
          SDGADescriptionItem.text(
            label: 'رقم الجوال',
            value: '+966 55 123 4567',
          ),
        ),
        textDirection: TextDirection.rtl,
      );
      final Rect row = _row(tester);
      final Rect label = tester.getRect(find.text('رقم الجوال'));
      final Rect value = tester.getRect(find.text('+966 55 123 4567'));

      expect(label.right, row.right);
      expect(value.left, row.left);
      expect(value.right, lessThan(label.left));
      // The value keeps its own direction, so the digits stay in order.
      expect(
        tester.widget<Text>(find.text('+966 55 123 4567')).textDirection,
        TextDirection.ltr,
      );
      expect(
        tester
            .renderObject<RenderParagraph>(find.text('رقم الجوال'))
            .textDirection,
        TextDirection.rtl,
      );
    });

    testWidgets('LTR: an RTL value sits at the right (end) edge', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _box(SDGADescriptionItem.text(label: 'City', value: 'الرياض')),
      );
      final Rect row = _row(tester);
      expect(tester.getRect(find.text('City')).left, row.left);
      expect(tester.getRect(find.text('الرياض')).right, row.right);
      expect(
        tester.widget<Text>(find.text('الرياض')).textDirection,
        TextDirection.rtl,
      );
    });

    testWidgets('an explicit value direction wins over detection', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _box(
          SDGADescriptionItem.text(
            label: 'الرمز',
            value: 'ABC',
            valueTextDirection: TextDirection.rtl,
          ),
        ),
        textDirection: TextDirection.rtl,
      );
      expect(
        tester.widget<Text>(find.text('ABC')).textDirection,
        TextDirection.rtl,
      );
      expect(tester.getRect(find.text('ABC')).left, _row(tester).left);
    });

    testWidgets('a wrapped LTR value hugs the end edge in RTL', (tester) async {
      const iban = 'SA03 8000 0000 6080 1016 7519 0000 1111';
      await pumpSDGA(
        tester,
        _box(
          SDGADescriptionItem.text(
            label: 'رقم الآيبان',
            value: iban,
            layout: SDGADescriptionLayout.horizontal,
          ),
          width: 300,
        ),
        textDirection: TextDirection.rtl,
      );
      final Rect row = _row(tester);
      final Rect value = tester.getRect(find.text(iban));
      // It wraps…
      expect(value.height, greaterThan(30));
      // …and its box hugs the longest line at the left (end) edge.
      expect(value.left, row.left);
      expect(
        tester.renderObject<RenderParagraph>(find.text(iban)).textWidthBasis,
        TextWidthBasis.longestLine,
      );
      expect(
        value.right,
        lessThanOrEqualTo(tester.getRect(find.text('رقم الآيبان')).left),
      );
    });

    testWidgets('a long label gets at most 40% when both overflow', (
      tester,
    ) async {
      final String long = List.filled(20, 'word').join(' ');
      await pumpSDGA(
        tester,
        _box(
          SDGADescriptionItem.text(
            label: long,
            value: long.toUpperCase(),
            layout: SDGADescriptionLayout.horizontal,
          ),
        ),
      );
      final double labelWidth = tester.getSize(find.text(long)).width;
      expect(labelWidth, lessThanOrEqualTo((400 - 16) * 0.4 + 0.01));
      expect(labelWidth, greaterThan(100));
    });

    for (final direction in TextDirection.values) {
      testWidgets('a widget value sits at the end edge (${direction.name})', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          _box(
            SDGADescriptionItem(
              label: const Text('Status'),
              value: SDGATag.status(
                key: const Key('tag'),
                status: SDGATagStatus.success,
                label: const Text('Paid'),
              ),
            ),
          ),
          textDirection: direction,
        );
        final Rect row = _row(tester);
        final Rect tag = tester.getRect(find.byKey(const Key('tag')));
        if (direction == TextDirection.rtl) {
          expect(tag.left, row.left);
        } else {
          expect(tag.right, row.right);
        }
      });
    }

    testWidgets('the label lines up with a widget value by baseline', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _box(
          SDGADescriptionItem(
            label: const Text('Status'),
            value: SDGATag(label: const Text('Paid')),
          ),
        ),
      );
      double baseline(String text) {
        final RenderParagraph box = tester.renderObject(find.text(text));
        // Nullable before Flutter 3.50.
        // ignore: invalid_use_of_protected_member, unnecessary_nullable_for_final_variable_declarations
        final double? distance = box.computeDistanceToActualBaseline(
          TextBaseline.alphabetic,
        );
        return box.localToGlobal(Offset.zero).dy + distance!;
      }

      expect(baseline('Status'), moreOrLessEquals(baseline('Paid')));
      // The tag is taller than the text, so the label moves down.
      expect(
        tester.getRect(find.text('Status')).top,
        greaterThan(_row(tester).top),
      );
    });
  });

  group('stacked', () {
    for (final direction in TextDirection.values) {
      testWidgets('vertical: label above value at the start edge '
          '(${direction.name})', (tester) async {
        await pumpSDGA(
          tester,
          _box(
            SDGADescriptionItem.text(
              label: 'Mobile',
              value: '+966 55 123 4567',
              layout: SDGADescriptionLayout.vertical,
            ),
          ),
          textDirection: direction,
        );
        final Rect row = _row(tester);
        final Rect label = tester.getRect(find.text('Mobile'));
        final Rect value = tester.getRect(find.text('+966 55 123 4567'));
        expect(value.top, greaterThanOrEqualTo(label.bottom));
        if (direction == TextDirection.rtl) {
          expect(label.right, row.right);
          expect(value.right, row.right);
        } else {
          expect(label.left, row.left);
          expect(value.left, row.left);
        }
      });
    }

    testWidgets('auto stacks when narrow', (tester) async {
      await pumpSDGA(
        tester,
        _box(SDGADescriptionItem.text(label: 'A', value: 'B'), width: 200),
      );
      expect(
        tester.getRect(find.text('B')).top,
        greaterThanOrEqualTo(tester.getRect(find.text('A')).bottom),
      );
    });

    testWidgets('auto is side by side when wide', (tester) async {
      await pumpSDGA(
        tester,
        _box(SDGADescriptionItem.text(label: 'A', value: 'B'), width: 300),
      );
      expect(
        tester.getRect(find.text('B')).top,
        tester.getRect(find.text('A')).top,
      );
    });

    testWidgets('auto stacks with large text', (tester) async {
      await pumpSDGA(
        tester,
        _box(SDGADescriptionItem.text(label: 'A', value: 'B')),
        mediaQuery: (data) =>
            data.copyWith(textScaler: const TextScaler.linear(2)),
      );
      expect(
        tester.getRect(find.text('B')).top,
        greaterThanOrEqualTo(tester.getRect(find.text('A')).bottom),
      );
    });

    testWidgets('a list gives its layout to its items', (tester) async {
      await pumpSDGA(
        tester,
        _box(
          SDGADescriptionList(
            layout: SDGADescriptionLayout.vertical,
            children: [
              SDGADescriptionItem.text(label: 'A', value: 'B'),
              SDGADescriptionItem.text(
                label: 'C',
                value: 'D',
                layout: SDGADescriptionLayout.horizontal,
              ),
            ],
          ),
        ),
      );
      expect(
        tester.getRect(find.text('B')).top,
        greaterThanOrEqualTo(tester.getRect(find.text('A')).bottom),
      );
      // An item's own layout wins.
      expect(
        tester.getRect(find.text('D')).top,
        tester.getRect(find.text('C')).top,
      );
    });
  });

  group('list', () {
    testWidgets('dividers go between rows only', (tester) async {
      await pumpSDGA(
        tester,
        _box(
          SDGADescriptionList(
            children: [
              for (final s in ['1', '2', '3'])
                SDGADescriptionItem.text(label: 'L$s', value: 'V$s'),
            ],
          ),
        ),
      );
      expect(find.byType(SDGADivider), findsNWidgets(2));
      final Rect first = tester.getRect(find.byType(SDGADescriptionItem).first);
      final Rect list = tester.getRect(find.byType(SDGADescriptionList));
      expect(first.top, list.top);
    });

    testWidgets('without dividers', (tester) async {
      await pumpSDGA(
        tester,
        _box(
          SDGADescriptionList(
            dividers: false,
            children: [
              SDGADescriptionItem.text(label: 'L1', value: 'V1'),
              SDGADescriptionItem.text(label: 'L2', value: 'V2'),
            ],
          ),
        ),
      );
      expect(find.byType(SDGADivider), findsNothing);
      expect(
        tester.getRect(find.text('L2')).top -
            tester.getRect(find.text('L1')).bottom,
        SDGANumbers.spacingXL,
      );
    });
  });

  group('semantics', () {
    testWidgets('label and value are read together', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        _box(
          SDGADescriptionItem.text(
            icon: const Icon(Icons.phone),
            label: 'رقم الجوال',
            value: '+966 55 123 4567',
          ),
        ),
        textDirection: TextDirection.rtl,
      );
      final SemanticsNode node = tester.getSemantics(find.text('رقم الجوال'));
      expect(node, same(tester.getSemantics(find.text('+966 55 123 4567'))));
      expect(node.label, contains('رقم الجوال'));
      expect(node.label, contains('+966 55 123 4567'));
      expect(
        node.label.indexOf('رقم الجوال'),
        lessThan(node.label.indexOf('+966')),
      );
      handle.dispose();
    });
  });

  group('style', () {
    for (final config in SDGATestConfig.all) {
      testWidgets('colours and no errors ($config)', (tester) async {
        await pumpSDGA(
          tester,
          _box(
            SDGADescriptionList(
              children: [
                SDGADescriptionItem.text(
                  icon: const Icon(Icons.phone, key: Key('icon')),
                  label: 'Label',
                  value: 'Value',
                ),
                SDGADescriptionItem(
                  label: const Text('Tag'),
                  value: SDGATag(label: const Text('Neutral')),
                ),
              ],
            ),
          ),
          brightness: config.brightness,
          textDirection: config.textDirection,
        );
        expect(tester.takeException(), isNull);
        final SDGAColorScheme colors = colorsOf(tester);
        expect(_colorOf(tester, 'Label'), colors.texts.secondaryParagraph);
        expect(_colorOf(tester, 'Value'), colors.texts.defaultColor);
        final IconTheme icon = tester.widget(
          find
              .ancestor(
                of: find.byKey(const Key('icon')),
                matching: find.byType(IconTheme),
              )
              .first,
        );
        expect(icon.data.size, 20);
        expect(icon.data.color, colors.icons.neutral);
        // The icon sits at the start edge.
        final Rect iconRect = tester.getRect(find.byKey(const Key('icon')));
        final Rect row = _row(tester);
        if (config.textDirection == TextDirection.rtl) {
          expect(iconRect.right, row.right);
        } else {
          expect(iconRect.left, row.left);
        }
      });
    }
  });

  group('intrinsics', () {
    testWidgets('works under IntrinsicHeight and IntrinsicWidth', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        Center(
          child: IntrinsicWidth(
            child: IntrinsicHeight(
              child: SDGADescriptionList(
                children: [
                  SDGADescriptionItem.text(label: 'Label', value: 'Value'),
                  SDGADescriptionItem.text(
                    label: 'Other',
                    value: 'Value',
                    layout: SDGADescriptionLayout.vertical,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Value'), findsNWidgets(2));
    });

    testWidgets('works in an alert dialog', (tester) async {
      await pumpSDGA(
        tester,
        SDGAAlertDialog(
          title: const Text('Confirm'),
          content: SDGADescriptionList(
            children: [
              SDGADescriptionItem.text(label: 'Amount', value: '100 SAR'),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('100 SAR'), findsOneWidget);
    });
  });

  group('dry baseline', () {
    RenderBox layoutBox(WidgetTester tester) => tester.renderObject<RenderBox>(
      find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == '_DescriptionLayout',
      ),
    );

    final Map<String, Widget> items = {
      'side by side, tag value': SDGADescriptionItem(
        label: const Text('Status'),
        value: SDGATag(label: const Text('Paid')),
        icon: const Icon(Icons.info_outline),
      ),
      'side by side, wrapping': SDGADescriptionItem.text(
        label: 'A label long enough to wrap onto a second line',
        value: 'And a value long enough to wrap onto more lines too',
        layout: SDGADescriptionLayout.horizontal,
      ),
      'stacked': SDGADescriptionItem.text(
        label: 'Address',
        value: 'King Fahd Road, Riyadh',
        layout: SDGADescriptionLayout.vertical,
        icon: const Icon(Icons.home_outlined),
      ),
    };
    for (final MapEntry<String, Widget> item in items.entries) {
      for (final TextDirection direction in TextDirection.values) {
        testWidgets('matches the laid-out baseline (${item.key}, '
            '${direction.name})', (tester) async {
          await pumpSDGA(
            tester,
            _box(item.value, width: 300),
            textDirection: direction,
          );
          final RenderBox box = layoutBox(tester);
          final BoxConstraints constraints = box.constraints;
          expect(box.getDryLayout(constraints), box.size);
          final double? dry = box.getDryBaseline(
            constraints,
            TextBaseline.alphabetic,
          );
          // Measured outside layout, which only intrinsics checks may do.
          RenderObject.debugCheckingIntrinsics = true;
          final double? real;
          try {
            real = box.getDistanceToBaseline(TextBaseline.alphabetic);
          } finally {
            RenderObject.debugCheckingIntrinsics = false;
          }
          expect(dry, isNotNull);
          expect(dry, moreOrLessEquals(real!));
        });
      }
    }

    testWidgets('works in a baseline-aligned Row measured dry', (tester) async {
      await pumpSDGA(
        tester,
        Center(
          child: Wrap(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  const Text('Before'),
                  SizedBox(
                    width: 300,
                    child: SDGADescriptionItem(
                      label: const Text('Status'),
                      value: SDGATag(label: const Text('Paid')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      final RenderBox row = tester.renderObject(find.byType(Row).last);
      expect(
        row.getDryLayout(const BoxConstraints(maxWidth: 400)).height,
        row.size.height,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('icon', () {
    for (final TextDirection direction in TextDirection.values) {
      testWidgets('is centred on the label line when a tag moves the label '
          'down (${direction.name})', (tester) async {
        await pumpSDGA(
          tester,
          _box(
            SDGADescriptionItem(
              icon: const Icon(Icons.info_outline),
              label: const Text('Status'),
              value: SDGATag.status(
                status: SDGATagStatus.success,
                label: const Text('Completed'),
              ),
            ),
          ),
          textDirection: direction,
        );
        final Rect row = _row(tester);
        final Rect label = tester.getRect(find.text('Status'));
        final Rect icon = tester.getRect(find.byIcon(Icons.info_outline));
        // The tag moved the label down.
        expect(label.top, greaterThan(row.top));
        final double lineHeight =
            SDGATextStyles.textMediumRegular.fontSize! *
            SDGATextStyles.textMediumRegular.height!;
        expect(icon.center.dy, moreOrLessEquals(label.top + lineHeight / 2));
        expect(icon.size, const Size(20, 20));
        // At the start edge, 12 before the label.
        if (direction == TextDirection.ltr) {
          expect(icon.left, row.left);
          expect(label.left, icon.right + SDGANumbers.spacingLG);
        } else {
          expect(icon.right, row.right);
          expect(label.right, icon.left - SDGANumbers.spacingLG);
        }
      });
    }
  });

  group('padding', () {
    Widget column(List<Widget> children) =>
        _box(Column(mainAxisSize: MainAxisSize.min, children: children));

    testWidgets('a standalone row has 12 above and below', (tester) async {
      await pumpSDGA(
        tester,
        column([
          SDGADescriptionItem.text(
            key: const Key('row'),
            label: 'City',
            value: 'Riyadh',
          ),
        ]),
      );
      final Rect row = tester.getRect(find.byKey(const Key('row')));
      final Rect label = tester.getRect(find.text('City'));
      expect(label.top - row.top, 12);
      expect(row.bottom - tester.getRect(find.text('Riyadh')).bottom, 12);
    });

    testWidgets('a row in a list has none; the list spaces it', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _box(
          SDGADescriptionList(
            children: [
              SDGADescriptionItem.text(
                key: const Key('row'),
                label: 'City',
                value: 'Riyadh',
              ),
            ],
          ),
        ),
      );
      final Rect row = tester.getRect(find.byKey(const Key('row')));
      expect(tester.getRect(find.text('City')).top, row.top);
    });

    testWidgets('padding overrides the default', (tester) async {
      await pumpSDGA(
        tester,
        column([
          SDGADescriptionItem.text(
            key: const Key('row'),
            label: 'City',
            value: 'Riyadh',
            padding: EdgeInsets.zero,
          ),
        ]),
      );
      final Rect row = tester.getRect(find.byKey(const Key('row')));
      expect(tester.getRect(find.text('City')).top, row.top);
    });
  });
}
