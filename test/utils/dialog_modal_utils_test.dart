import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../helpers/helpers.dart';

void main() {
  testWidgets('showSDGADialog resolves to the popped value', (tester) async {
    await pumpSDGA(tester, const SizedBox());
    final result = showSDGADialog<bool>(
      context: scaffoldContext(tester),
      builder: (ctx) => SDGAAlertDialog(
        title: const Text('Delete?'),
        actions: [
          SDGAButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(await result, isTrue);
  });

  testWidgets('showSDGADialog close button resolves to null', (tester) async {
    await pumpSDGA(tester, const SizedBox());
    final result = showSDGADialog<bool>(
      context: scaffoldContext(tester),
      builder: (ctx) => const SDGAAlertDialog(title: Text('Info')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(SDGAButton));
    await tester.pumpAndSettle();
    expect(find.text('Info'), findsNothing);
    expect(await result, isNull);
  });

  testWidgets('showSDGAModal resolves to the popped value', (tester) async {
    await pumpSDGA(tester, const SizedBox());
    final result = showSDGAModal<String>(
      context: scaffoldContext(tester),
      builder: (ctx, sc) => SingleChildScrollView(
        controller: sc,
        child: SDGAModal(
          title: const Text('Share'),
          actions: [
            SDGAButton(
              onPressed: () => Navigator.pop(ctx, 'copy'),
              child: const Text('Copy'),
            ),
          ],
          child: const Text('Body'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Copy'));
    await tester.pumpAndSettle();
    expect(await result, 'copy');
  });
}
