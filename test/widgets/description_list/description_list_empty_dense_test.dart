import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

Widget _bounded(Widget child) => Align(
  alignment: Alignment.topCenter,
  child: SizedBox(width: 500, child: child),
);

void main() {
  group('empty values', () {
    testWidgets('null, empty and blank values show the localized text', (
      tester,
    ) async {
      for (final (Locale locale, String text) in [
        (const Locale('en'), 'Not available'),
        (const Locale('ar'), 'غير متوفر'),
      ]) {
        await pumpSDGA(
          tester,
          _bounded(
            SDGADescriptionList(
              children: [
                SDGADescriptionItem.text(label: 'A', value: null),
                SDGADescriptionItem.text(label: 'B', value: ''),
                SDGADescriptionItem.text(label: 'C', value: '  '),
                SDGADescriptionItem.text(label: 'D', value: 'x'),
              ],
            ),
          ),
          locale: locale,
        );
        expect(find.text(text), findsNWidgets(3));
        expect(find.text('x'), findsOneWidget);
      }
    });

    testWidgets('the item text wins over the list text', (tester) async {
      await pumpSDGA(
        tester,
        _bounded(
          SDGADescriptionList(
            emptyText: '—',
            children: [
              SDGADescriptionItem.text(label: 'A', value: null),
              SDGADescriptionItem.text(
                label: 'B',
                value: null,
                emptyText: 'Not set',
              ),
            ],
          ),
        ),
      );
      expect(find.text('—'), findsOneWidget);
      expect(find.text('Not set'), findsOneWidget);
    });

    testWidgets('a dash is read as the localized text', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        _bounded(
          SDGADescriptionList(
            emptyText: '—',
            children: [
              SDGADescriptionItem.text(label: 'IBAN', value: null),
              SDGADescriptionItem.text(
                label: 'Notes',
                value: null,
                emptyText: 'Not set',
              ),
            ],
          ),
        ),
        locale: const Locale('ar'),
        textDirection: TextDirection.rtl,
      );
      final String iban = tester.getSemantics(find.text('IBAN')).label;
      expect(iban, contains('غير متوفر'));
      expect(iban, isNot(contains('—')));
      expect(
        tester.getSemantics(find.text('Notes')).label,
        contains('Not set'),
      );
      handle.dispose();
    });

    testWidgets('an item on its own uses the localized text', (tester) async {
      await pumpSDGA(
        tester,
        _bounded(SDGADescriptionItem.text(label: 'A', value: null)),
      );
      expect(find.text('Not available'), findsOneWidget);
    });

    testWidgets('the empty text gets the value style', (tester) async {
      await pumpSDGA(
        tester,
        _bounded(SDGADescriptionItem.text(label: 'A', value: null)),
      );
      final style = DefaultTextStyle.of(
        tester.element(find.text('Not available')),
      ).style;
      expect(style.color, colorsOf(tester).texts.defaultColor);
      expect(style.fontWeight, SDGATextStyles.textMediumMedium.fontWeight);
    });
  });

  group('dense', () {
    Future<double> gapBetweenRows(
      WidgetTester tester, {
      required bool dense,
      required bool dividers,
    }) async {
      await pumpSDGA(
        tester,
        _bounded(
          SDGADescriptionList(
            dense: dense,
            dividers: dividers,
            children: [
              SDGADescriptionItem.text(label: 'A', value: '1'),
              SDGADescriptionItem.text(label: 'B', value: '2'),
            ],
          ),
        ),
      );
      return tester.getRect(find.text('B')).top -
          tester.getRect(find.text('A')).bottom;
    }

    testWidgets('brings the rows closer', (tester) async {
      final double normalDividers = await gapBetweenRows(
        tester,
        dense: false,
        dividers: true,
      );
      final double denseDividers = await gapBetweenRows(
        tester,
        dense: true,
        dividers: true,
      );
      // 12 + divider + 12 vs 8 + divider + 8.
      expect(normalDividers - denseDividers, 8);
      expect(
        await gapBetweenRows(tester, dense: false, dividers: false),
        SDGANumbers.spacingXL,
      );
      expect(
        await gapBetweenRows(tester, dense: true, dividers: false),
        SDGANumbers.spacingMD,
      );
    });
  });
}
