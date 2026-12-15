import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

void main() {
  testWidgets('banner link, button and dismiss callbacks fire', (tester) async {
    final calls = <String>[];
    await pumpSDGA(
      tester,
      SDGABanner(
        title: 'Title',
        content: 'Content',
        linkChild: const Text('Link'),
        buttonChild: const Text('Button'),
        onLinkPressed: () => calls.add('link'),
        onButtonPressed: () => calls.add('button'),
        onDismissPressed: () => calls.add('dismiss'),
      ),
    );
    await tester.tap(find.text('Link'));
    await tester.tap(find.text('Button'));
    await tester.tap(find.byType(SDGAButton).last);
    expect(calls, containsAll(['link', 'button', 'dismiss']));
  });

  reviewTestWidgets(
    'Actions L11: a banner without actions has symmetric padding',
    (tester) async {
      await pumpSDGA(
        tester,
        const SDGABanner(title: 'Title', content: 'Content'),
      );
      final banner = tester.getRect(find.byType(SDGABanner));
      final top = tester.getRect(find.text('Title')).top - banner.top;
      final bottom =
          banner.bottom - tester.getRect(find.text('Content')).bottom;
      expect(bottom, moreOrLessEquals(top, epsilon: 4));
    },
    skip: 'REVIEW Actions L11',
  );
}
