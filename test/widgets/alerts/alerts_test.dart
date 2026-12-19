import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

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

const Map<TextDirection, String> _closeLabels = {
  TextDirection.ltr: 'Close',
  TextDirection.rtl: 'إغلاق',
};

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

  for (final bool coloredBackground in [false, true]) {
    testWidgets('SDGAInlineAlert sits flat in the page, with no shadow '
        '(coloredBackground: $coloredBackground)', (tester) async {
      await pumpSDGA(
        tester,
        SDGAInlineAlert(
          type: SDGAAlertType.warning,
          coloredBackground: coloredBackground,
          title: const Text('Title'),
          icon: const Icon(Icons.info),
        ),
      );
      final Iterable<BoxDecoration> decorations = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.byType(SDGAInlineAlert),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => box.decoration)
          .whereType<BoxDecoration>();
      // The alert's own box: the one with the coloured start border.
      final BoxDecoration alert = decorations.firstWhere(
        (d) => d.border is SDGADoubleBorder,
      );
      expect(alert.boxShadow, isNull);
      expect(decorations.where((d) => d.boxShadow != null), isEmpty);
    });
  }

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

  for (final MapEntry(key: direction, value: close) in _closeLabels.entries) {
    testWidgets('SDGAInlineAlert dismiss button is announced as "$close" '
        '(${direction.name})', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SDGAInlineAlert(
          title: const Text('Title'),
          icon: const Icon(Icons.info),
          onDismissPressed: () {},
        ),
        textDirection: direction,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(close)),
        containsSemantics(isButton: true, label: close, hasTapAction: true),
      );
      handle.dispose();
    });
  }

  group('default icon (2.0.0)', () {
    const Map<SDGAAlertType, IconData> expected = {
      SDGAAlertType.success: SDGAIconsStroke.checkmarkCircle02,
      SDGAAlertType.error: SDGAIconsStroke.alertCircle,
      SDGAAlertType.warning: SDGAIconsStroke.alert02,
      SDGAAlertType.info: SDGAIconsStroke.informationCircle,
      SDGAAlertType.neutral: SDGAIconsStroke.informationCircle,
    };

    for (final SDGAAlertType type in SDGAAlertType.values) {
      testWidgets('an inline alert and a toast without an icon show the '
          '${type.name} icon', (tester) async {
        expect(type.defaultIcon, expected[type]);
        await pumpSDGA(
          tester,
          Column(
            children: [
              SDGAInlineAlert(type: type, title: const Text('Alert')),
              SDGANotificationToast(type: type, title: const Text('Toast')),
            ],
          ),
        );
        expect(find.byIcon(expected[type]!), findsNWidgets(2));
      });
    }

    testWidgets('an icon given still wins', (tester) async {
      await pumpSDGA(
        tester,
        const SDGAInlineAlert(
          type: SDGAAlertType.error,
          title: Text('Alert'),
          icon: Icon(SDGAIconsStroke.cancelCircle),
        ),
      );
      expect(find.byIcon(SDGAIconsStroke.cancelCircle), findsOneWidget);
      expect(find.byIcon(SDGAIconsStroke.alertCircle), findsNothing);
    });
  });
}
