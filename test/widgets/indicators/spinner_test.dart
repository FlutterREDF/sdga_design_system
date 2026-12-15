import 'dart:ui' show SemanticsRole;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

void main() {
  // Migrated from the upstream-sync scratch test (spinner semantics role).
  testWidgets('spinner exposes the loadingSpinner semantics role',
      (tester) async {
    final handle = tester.ensureSemantics();
    await pumpSDGA(
        tester, const Center(child: SDGASpinner(semanticsLabel: 'Loading')));
    final node = tester.getSemantics(find.bySemanticsLabel('Loading'));
    expect(node.getSemanticsData().role, SemanticsRole.loadingSpinner);
    handle.dispose();
  });

  testWidgets('spinner sizes match SDGASpinnerSizes', (tester) async {
    for (final s in SDGASpinnerSizes.values) {
      await pumpSDGA(tester, Center(child: SDGASpinner(size: s)));
      expect(tester.getSize(find.byType(SDGASpinner)).width, s.size);
    }
  });

  reviewTestWidgets('Actions L3: spinner stroke stays inside its box',
      (tester) async {
    await pumpSDGA(
        tester, const Center(child: SDGASpinner(size: SDGASpinnerSizes.huge)));
    final box = SDGASpinnerSizes.huge.size;
    var arcs = 0;
    expect(
      find.byType(SDGASpinner),
      paints
        ..everything((Symbol method, List<dynamic> args) {
          if (method != #drawArc) return true;
          arcs++;
          final Rect rect = args[0] as Rect;
          final Paint paint = args[4] as Paint;
          if (rect.width + paint.strokeWidth > box + 0.01) {
            throw 'arc ${rect.width} + stroke ${paint.strokeWidth} exceeds $box';
          }
          return true;
        }),
    );
    expect(arcs, greaterThan(0));
  }, skip: 'REVIEW Actions L3');
}
