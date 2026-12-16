import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

List<Widget> _actions() => [
  SDGAButton(
    style: SDGAButtonStyle.subtle,
    size: SDGAWidgetSize.small,
    onPressed: () {},
    child: const Text('Retry'),
  ),
];

/// Body padding (16) + the intended 16px spacer between body and actions.
const double _expectedGap = SDGANumbers.spacingXL * 2;

void main() {
  reviewTestWidgets(
    'Overlays L10: SDGAInlineAlert leaves a 16px gap between body and actions',
    (tester) async {
      await pumpSDGA(
        tester,
        SDGAInlineAlert(
          title: const Text('Title'),
          icon: const Icon(Icons.info),
          helperText: const Text('Helper'),
          actions: _actions(),
        ),
      );
      final gap =
          tester.getRect(find.byType(SDGAButton)).top -
          tester.getRect(find.text('Helper')).bottom;
      expect(gap, moreOrLessEquals(_expectedGap, epsilon: 0.5));
    },
  );

  reviewTestWidgets(
    'Overlays L10: SDGANotificationToast leaves a 16px gap between body and actions',
    (tester) async {
      await pumpSDGA(
        tester,
        SDGANotificationToast(
          title: const Text('Title'),
          icon: const Icon(Icons.info),
          helperText: const Text('Helper'),
          actions: _actions(),
        ),
      );
      // Figma: notification-gap (16) between the body and the actions; the
      // toast's own padding is outside, not between them.
      final gap =
          tester.getRect(find.byType(SDGAButton)).top -
          tester.getRect(find.text('Helper')).bottom;
      expect(gap, moreOrLessEquals(SDGANumbers.spacingXL, epsilon: 0.5));
    },
  );

  testWidgets('SDGAInlineAlert dismiss button fires onDismissPressed', (
    tester,
  ) async {
    var dismissed = false;
    await pumpSDGA(
      tester,
      SDGAInlineAlert(
        type: SDGAAlertType.error,
        coloredBackground: true,
        title: const Text('Title'),
        icon: const Icon(Icons.info),
        onDismissPressed: () => dismissed = true,
      ),
    );
    await tester.tap(find.byType(SDGAButton));
    expect(dismissed, isTrue);
  });
}
