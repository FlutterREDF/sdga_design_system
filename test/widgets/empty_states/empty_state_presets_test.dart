import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../../helpers/helpers.dart';

void main() {
  group('SDGAEmptyState.error', () {
    testWidgets('English defaults and a retry button', (tester) async {
      var retries = 0;
      await pumpSDGA(
        tester,
        SingleChildScrollView(
          child: SDGAEmptyState.error(onRetry: () => retries++),
        ),
      );
      expect(find.text("We couldn't load this content"), findsOneWidget);
      expect(
        find.text('Check your internet connection and try again.'),
        findsOneWidget,
      );
      expect(find.byIcon(SDGAIconsStroke.alertCircle), findsOneWidget);
      final SDGAButton button = tester.widget(find.byType(SDGAButton));
      expect(button.style, SDGAButtonStyle.secondary);
      await tester.tap(find.text('Try again'));
      expect(retries, 1);
    });

    testWidgets('Arabic defaults', (tester) async {
      await pumpSDGA(
        tester,
        SingleChildScrollView(child: SDGAEmptyState.error(onRetry: () {})),
        locale: const Locale('ar'),
        textDirection: TextDirection.rtl,
      );
      expect(find.text('تعذّر تحميل المحتوى'), findsOneWidget);
      expect(
        find.text('تحقق من اتصالك بالإنترنت وحاول مرة أخرى.'),
        findsOneWidget,
      );
      expect(find.text('إعادة المحاولة'), findsOneWidget);
    });

    testWidgets('custom texts, extra actions, and no retry without onRetry', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        SingleChildScrollView(
          child: Column(
            children: [
              SDGAEmptyState.error(
                onRetry: () {},
                icon: const Icon(SDGAIconsStroke.wifiDisconnected01),
                title: const Text("We couldn't load your requests"),
                description: const Text('Pull to refresh.'),
                retryLabel: const Text('Reload'),
                actions: const [Text('Contact us')],
              ),
              const SDGAEmptyState.error(),
            ],
          ),
        ),
      );
      expect(find.text("We couldn't load your requests"), findsOneWidget);
      expect(find.text('Pull to refresh.'), findsOneWidget);
      expect(find.text('Reload'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.byType(SDGAButton), findsOneWidget);
      // The retry button comes first.
      expect(
        tester.getRect(find.text('Reload')).center.dx,
        lessThan(tester.getRect(find.text('Contact us')).center.dx),
      );
    });

    testWidgets('is a live region with a heading', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SingleChildScrollView(child: SDGAEmptyState.error(onRetry: () {})),
      );
      expect(
        tester
            .getSemantics(find.text("We couldn't load this content"))
            .getSemanticsData()
            .hasFlag(SemanticsFlag.isHeader),
        isTrue,
      );
      final bool live = allSemanticsNodes(tester)
          .any((n) => n.getSemanticsData().hasFlag(SemanticsFlag.isLiveRegion));
      expect(live, isTrue);
      handle.dispose();
    });
  });

  group('SDGAEmptyState.compact', () {
    Widget compact({List<Widget> actions = const []}) => Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: 700,
        child: SDGAEmptyState.compact(
          icon: const Icon(SDGAIconsStroke.file01),
          title: const Text('No documents attached yet.'),
          actions: actions,
        ),
      ),
    );

    for (final config in SDGATestConfig.all) {
      testWidgets('a row at the start edge ($config)', (tester) async {
        await pumpSDGA(
          tester,
          compact(
            actions: [SDGALink(onPressed: () {}, child: const Text('Attach'))],
          ),
          brightness: config.brightness,
          textDirection: config.textDirection,
        );
        expect(tester.takeException(), isNull);
        final SDGAFeaturedIcon icon = tester.widget(
          find.byType(SDGAFeaturedIcon),
        );
        expect(icon.size, SDGAFeaturedIconSizes.small);
        expect(icon.color, SDGAWidgetColor.neutral);
        expect(icon.circular, isTrue);

        final Rect box = tester.getRect(find.byType(SDGAEmptyState));
        final Rect iconRect = tester.getRect(find.byType(SDGAFeaturedIcon));
        final Rect text = tester.getRect(
          find.text('No documents attached yet.'),
        );
        final Rect link = tester.getRect(find.byType(SDGALink));
        expect(iconRect.top, box.top + SDGANumbers.spacingLG);
        expect(text.center.dy, closeTo(iconRect.center.dy, 0.5));
        expect(link.top, greaterThan(text.bottom));
        if (config.textDirection == TextDirection.ltr) {
          expect(iconRect.left, box.left);
          expect(text.left, iconRect.right + SDGANumbers.spacingLG);
          expect(link.left, text.left);
        } else {
          expect(iconRect.right, box.right);
          expect(text.right, iconRect.left - SDGANumbers.spacingLG);
          expect(link.right, text.right);
        }

        final colors = colorsOf(tester);
        final style = DefaultTextStyle.of(
          tester.element(find.text('No documents attached yet.')),
        ).style;
        expect(style.color, colors.texts.secondaryParagraph);
        expect(style.fontSize, SDGATextStyles.textMediumRegular.fontSize);
      });
    }

    testWidgets('the sentence is not a heading', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(tester, compact());
      expect(
        tester
            .getSemantics(find.text('No documents attached yet.'))
            .getSemanticsData()
            .hasFlag(SemanticsFlag.isHeader),
        isFalse,
      );
      handle.dispose();
    });

    testWidgets('wraps at 2x text without overflow', (tester) async {
      await pumpSDGA(
        tester,
        compact(
          actions: [SDGALink(onPressed: () {}, child: const Text('Attach'))],
        ),
        mediaQuery: (m) => m.copyWith(textScaler: const TextScaler.linear(2)),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
