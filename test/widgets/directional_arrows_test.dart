// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../helpers/helpers.dart';

void main() {
  for (final textDirection in TextDirection.values) {
    final bool rtl = textDirection == TextDirection.rtl;

    group(textDirection.name, () {
      testWidgets('the app bar back button points to the start edge', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SDGAScaffold(
                    appBar: SDGAAppBar(title: const Text('Details')),
                  ),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
          textDirection: textDirection,
          settle: true,
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        final Finder back = find.byIcon(SDGAIconsStroke.arrowLeft01);
        expect(back, findsOneWidget);
        expect(isMirrored(tester, back), rtl);
        final Rect bar = tester.getRect(find.byType(SDGAAppBar));
        final Rect icon = tester.getRect(back);
        expect(
          rtl ? icon.center.dx > bar.center.dx : icon.center.dx < bar.center.dx,
          isTrue,
        );

        await tester.tap(back);
        await tester.pumpAndSettle();
        expect(find.text('Details'), findsNothing);
      });

      testWidgets('pagination: previous at the start, next at the end', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          Center(
            child: SDGAPagination(
              currentPage: 2,
              totalPageCount: 3,
              onPageChange: (_) {},
            ),
          ),
          textDirection: textDirection,
          settle: true,
        );
        final Finder previous = find.byIcon(SDGAIconsStroke.arrowLeft01);
        final Finder next = find.byIcon(SDGAIconsStroke.arrowRight01);
        expect(isMirrored(tester, previous), rtl);
        expect(isMirrored(tester, next), rtl);
        final double previousLeft = tester.getRect(previous).left;
        final double nextLeft = tester.getRect(next).left;
        expect(rtl ? previousLeft > nextLeft : previousLeft < nextLeft, isTrue);
      });

      testWidgets('calendar: previous month at the start, next at the end', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          SDGACalendarDatePicker(
            initialDate: DateTime(2026, 6, 15),
            firstDate: DateTime(2026),
            lastDate: DateTime(2026, 12, 31),
            onDateChanged: (_) {},
          ),
          textDirection: textDirection,
          surfaceSize: const Size(400, 600),
          settle: true,
        );
        final Finder previous = find.byIcon(SDGAIconsStroke.arrowLeft02);
        final Finder next = find.byIcon(SDGAIconsStroke.arrowRight02);
        expect(isMirrored(tester, previous), rtl);
        expect(isMirrored(tester, next), rtl);
        final double previousLeft = tester.getRect(previous).left;
        final double nextLeft = tester.getRect(next).left;
        expect(rtl ? previousLeft > nextLeft : previousLeft < nextLeft, isTrue);
      });
    });
  }
}
