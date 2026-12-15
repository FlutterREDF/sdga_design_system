import 'dart:ui' show SemanticsRole;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

void main() {
  testWidgets(
      'dialog semantics roles and labels use defaultTargetPlatform, not Theme.platform',
      (tester) async {
    final handle = tester.ensureSemantics();
    // Theme says iOS; the test device is Android.
    await pumpSDGA(tester, const SizedBox(), platform: TargetPlatform.iOS);
    final ctx = scaffoldContext(tester);

    showSDGADialog<void>(
      context: ctx,
      builder: (_) =>
          const SDGAAlertDialog(title: Text('T'), content: Text('C')),
    );
    await tester.pumpAndSettle();
    var nodes = allSemanticsNodes(tester).map((n) => n.getSemanticsData());
    expect(nodes.map((d) => d.role), contains(SemanticsRole.alertDialog));
    expect(nodes.map((d) => d.label), contains('Alert'));
    Navigator.pop(ctx);
    await tester.pumpAndSettle();

    showSDGADialog<void>(
      context: ctx,
      builder: (_) => const SDGASimpleDialog(title: Text('S')),
    );
    await tester.pumpAndSettle();
    nodes = allSemanticsNodes(tester).map((n) => n.getSemanticsData());
    expect(nodes.map((d) => d.role), contains(SemanticsRole.dialog));
    expect(nodes.map((d) => d.label), contains('Dialog'));
    handle.dispose();
  });

  reviewTestWidgets(
      'Overlays L8: SDGAContentDialog close button does not overlap the title',
      (tester) async {
    await pumpSDGA(tester, const SizedBox(), surfaceSize: const Size(400, 800));
    showSDGADialog<void>(
      context: scaffoldContext(tester),
      builder: (_) => const SDGAContentDialog(
        showCloseButton: true,
        title: Text(
            'A fairly long confirmation title that wraps over several lines'),
        child: Text('Body'),
      ),
    );
    await tester.pumpAndSettle();
    final title = tester.getRect(find.textContaining('A fairly long'));
    final close = tester.getRect(find.byType(SDGAButton));
    expect(title.right, lessThanOrEqualTo(close.left));
  }, skip: 'REVIEW Overlays L8');

  reviewTestWidgets(
      'Overlays L9: disabled SDGASimpleDialogOption uses the disabled text colour',
      (tester) async {
    await pumpSDGA(
      tester,
      const SDGASimpleDialogOption(child: Text('Unavailable')),
    );
    final style = tester
        .widget<RichText>(find.descendant(
            of: find.text('Unavailable'), matching: find.byType(RichText)))
        .text
        .style;
    expect(style?.color, colorsOf(tester).globals.textDefaultDisabled);
  }, skip: 'REVIEW Overlays L9');

  testWidgets('enabled SDGASimpleDialogOption uses the default text colour',
      (tester) async {
    await pumpSDGA(
      tester,
      SDGASimpleDialogOption(onPressed: () {}, child: const Text('Option')),
    );
    final style = tester
        .widget<RichText>(find.descendant(
            of: find.text('Option'), matching: find.byType(RichText)))
        .text
        .style;
    expect(style?.color, colorsOf(tester).texts.defaultColor);
  });
}
