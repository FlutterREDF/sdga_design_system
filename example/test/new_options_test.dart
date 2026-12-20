import 'package:example/example.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import 'app_tester.dart';

// The demos of the options added in 2.0.2.
Future<void> _open(
  WidgetTester tester,
  String id, {
  bool arabic = false,
}) async {
  setViewport(tester, kViewports['desktop']!);
  await pumpApp(tester, arabic: arabic);
  await openFromNavigation(tester, catalog.firstWhere((e) => e.id == id));
  await pumpFrames(tester, count: 2);
}

void main() {
  testWidgets('filtration: the page range and pagination below the chips', (
    tester,
  ) async {
    await _open(tester, 'filtration');
    // A made-up total that shrinks with each applied filter.
    expect(find.textContaining('Showing 1–20 of '), findsOneWidget);
    expect(find.byType(SDGAPagination), findsOneWidget);
    await tester.tap(find.text('2').last);
    await pumpFrames(tester, count: 2);
    expect(find.textContaining('Showing 21–40 of '), findsOneWidget);
  });

  testWidgets('description list: the mobile and a spelled-out date (ar)', (
    tester,
  ) async {
    await _open(tester, 'descriptionList', arabic: true);
    expect(find.text('+966 55 123 4567'), findsOneWidget);
    expect(find.text('الخميس، 17 ديسمبر 2026'), findsOneWidget);
  });
}
