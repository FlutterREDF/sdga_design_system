import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../helpers/helpers.dart';

void main() {
  group('SDGABreakpoints', () {
    test('match the DGA ranges and the widths the widgets use', () {
      expect(SDGABreakpoints.medium, 600);
      expect(SDGABreakpoints.large, 960);
      expect(SDGABreakpoints.extraLarge, 1280);
      expect(SDGABottomActionBar.compactBreakpoint, SDGABreakpoints.medium);
      expect(SDGANotificationToast.compactBreakpoint, SDGABreakpoints.medium);
      expect(SDGAPageBody.wideWidth, SDGABreakpoints.extraLarge);
    });

    test('fromWidth picks the range', () {
      expect(SDGABreakpoint.fromWidth(0), SDGABreakpoint.small);
      expect(SDGABreakpoint.fromWidth(599.9), SDGABreakpoint.small);
      expect(SDGABreakpoint.fromWidth(600), SDGABreakpoint.medium);
      expect(SDGABreakpoint.fromWidth(959), SDGABreakpoint.medium);
      expect(SDGABreakpoint.fromWidth(960), SDGABreakpoint.large);
      expect(SDGABreakpoint.fromWidth(1279), SDGABreakpoint.large);
      expect(SDGABreakpoint.fromWidth(1280), SDGABreakpoint.extraLarge);
      expect(
        SDGABreakpoint.fromWidth(double.infinity),
        SDGABreakpoint.extraLarge,
      );
      for (final b in SDGABreakpoint.values) {
        expect(SDGABreakpoint.fromWidth(b.minWidth), b);
      }
    });

    test('isAtLeast compares the ranges', () {
      expect(SDGABreakpoint.large.isAtLeast(SDGABreakpoint.medium), isTrue);
      expect(SDGABreakpoint.large.isAtLeast(SDGABreakpoint.large), isTrue);
      expect(SDGABreakpoint.small.isAtLeast(SDGABreakpoint.medium), isFalse);
    });

    testWidgets('of reads the window width', (tester) async {
      late SDGABreakpoint breakpoint;
      await pumpSDGA(
        tester,
        Builder(
          builder: (context) {
            breakpoint = SDGABreakpoint.of(context);
            return const SizedBox();
          },
        ),
        surfaceSize: const Size(800, 600),
      );
      expect(breakpoint, SDGABreakpoint.medium);
    });
  });

  group('SDGAIconSizes', () {
    test('are the DGA sizes', () {
      expect(SDGAIconSizes.extraExtraSmall, 12);
      expect(SDGAIconSizes.extraSmall, 16);
      expect(SDGAIconSizes.small, 20);
      expect(SDGAIconSizes.medium, 24);
      expect(SDGAIconSizes.large, 28);
      expect(SDGAIconSizes.extraLarge, 32);
    });
  });
}
