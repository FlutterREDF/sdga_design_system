import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../../helpers/helpers.dart';

const _icon = Icon(SDGAIconsStroke.notification01);

SemanticsData _buttonSemantics(WidgetTester tester) => tester
    .getSemantics(find.byIcon(SDGAIconsStroke.notification01))
    .getSemanticsData();

void main() {
  group('SDGAButton.icon badge', () {
    for (final config in SDGATestConfig.all) {
      testWidgets('sits over the top end corner ($config)', (tester) async {
        await pumpSDGA(
          tester,
          Center(
            child: SDGAButton.icon(
              icon: _icon,
              tooltip: 'Notifications',
              badge: const SDGABadge(count: 3),
              onPressed: () {},
            ),
          ),
          brightness: config.brightness,
          textDirection: config.textDirection,
        );
        expect(tester.takeException(), isNull);
        final Rect button = tester.getRect(find.byType(SDGAAction));
        final Rect badge = tester.getRect(find.byType(SDGABadge));
        expect(badge.top, button.top - SDGANumbers.spacingXS);
        if (config.textDirection == TextDirection.ltr) {
          expect(badge.right, button.right + SDGANumbers.spacingXS);
        } else {
          expect(badge.left, button.left - SDGANumbers.spacingXS);
        }
        // The badge doesn't change the button's size.
        expect(button.size, const Size(44, 44));
      });
    }

    testWidgets('keeps the button focused when the badge goes away', (
      tester,
    ) async {
      Widget button(SDGABadge? badge) => Center(
        child: SDGAButton.icon(
          icon: _icon,
          tooltip: 'Notifications',
          badge: badge,
          onPressed: () {},
        ),
      );
      await pumpSDGA(tester, button(const SDGABadge(count: 3)));
      final FocusNode node = Focus.of(
        tester.element(find.byIcon(SDGAIconsStroke.notification01)),
      );
      node.requestFocus();
      await tester.pump();
      expect(node.hasPrimaryFocus, isTrue);
      await pumpSDGA(tester, button(null));
      expect(node.hasPrimaryFocus, isTrue);
      expect(find.byType(SDGABadge), findsNothing);
    });

    testWidgets('is read after the label, in English and Arabic', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final (Locale locale, String count, String dot) in [
        (const Locale('en'), '3 unread', 'New'),
        (const Locale('ar'), '3 غير مقروءة', 'جديد'),
      ]) {
        for (final (int? n, String expected) in [(3, count), (null, dot)]) {
          await pumpSDGA(
            tester,
            Center(
              child: SDGAButton.icon(
                icon: _icon,
                tooltip: 'Notifications',
                badge: SDGABadge(count: n),
                onPressed: () {},
              ),
            ),
            locale: locale,
          );
          final SemanticsData data = _buttonSemantics(tester);
          expect(data.tooltip, 'Notifications');
          expect(data.value, expected);
        }
      }
      handle.dispose();
    });

    testWidgets('a custom badgeLabel, and with loading', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        Center(
          child: SDGAButton.icon(
            icon: _icon,
            tooltip: 'Messages',
            badge: const SDGABadge(count: 120),
            badgeLabel: '120 new messages',
            loading: true,
            onPressed: () {},
          ),
        ),
      );
      expect(_buttonSemantics(tester).value, '120 new messages, Loading');
      expect(find.text('99+'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('without a badge there is no value', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        Center(
          child: SDGAButton.icon(
            icon: _icon,
            tooltip: 'Notifications',
            onPressed: () {},
          ),
        ),
      );
      expect(_buttonSemantics(tester).value, isEmpty);
      expect(find.byType(SDGABadge), findsNothing);
      handle.dispose();
    });

    testWidgets('taps on the badge reach the button', (tester) async {
      var taps = 0;
      await pumpSDGA(
        tester,
        Center(
          child: SDGAButton.icon(
            icon: _icon,
            badge: const SDGABadge(count: 3),
            onPressed: () => taps++,
          ),
        ),
      );
      // The badge's inner corner is over the button.
      final Rect badge = tester.getRect(find.byType(SDGABadge));
      await tester.tapAt(badge.bottomLeft + const Offset(2, -2));
      expect(taps, 1);
    });
  });

  group('SDGAAppBarAction.icon badge', () {
    testWidgets('shows the badge and reads "Notifications, 3 unread"', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SDGAScaffold(
          appBar: SDGAAppBar(
            title: const Text('Home'),
            actions: [
              SDGAAppBarAction.icon(
                icon: _icon,
                tooltip: 'Notifications',
                badge: const SDGABadge(count: 3),
                onPressed: () {},
              ),
            ],
          ),
          body: const SizedBox(),
        ),
        scaffold: false,
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(SDGABadge), findsOneWidget);
      final SemanticsData data = _buttonSemantics(tester);
      expect(data.tooltip, 'Notifications');
      expect(data.value, '3 unread');
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      handle.dispose();
    });
  });
}
