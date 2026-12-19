import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

const String _lead = 'Important:';
const String _message =
    'This is a very important banner message that requires attention';

Finder _messageFinder() =>
    find.textContaining(_message, findRichText: true).first;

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
      final text = tester.getRect(
        find.textContaining('Content', findRichText: true).first,
      );
      final top = text.top - banner.top;
      final bottom = banner.bottom - text.bottom;
      expect(bottom, moreOrLessEquals(top, epsilon: 4));
    },
  );

  group('matches the DGA Notification spec', () {
    for (final dismissible in [false, true]) {
      testWidgets('phones use a 24 px inset (dismissible: $dismissible)', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          SDGABanner(
            title: _lead,
            content: 'Short',
            onDismissPressed: dismissible ? () {} : null,
          ),
          surfaceSize: const Size(390, 844),
        );
        final banner = tester.getRect(find.byType(SDGABanner));
        final icon = tester.getRect(find.byType(SDGAFeedbackIcon));
        expect(icon.left - banner.left, 24);
        // The end side keeps room for the dismiss button.
        final message = tester.getRect(find.byType(Row).first);
        expect(banner.right - message.right, dismissible ? 48 : 24);
      });
    }

    testWidgets('one line is 56 px high with a 48 px content inset', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        const SDGABanner(
          type: SDGAAlertType.error,
          title: _lead,
          content: _message,
        ),
        surfaceSize: const Size(1800, 400),
      );
      final banner = tester.getRect(find.byType(SDGABanner));
      expect(banner.height, 56);
      final icon = tester.getRect(find.byType(SDGAFeedbackIcon));
      expect(icon.size, const Size.square(24));
      expect(icon.left - banner.left, 48);
      expect(icon.center.dy, banner.top + 28);
      // The lead text and the message are one paragraph after the icon.
      final text = tester.getRect(_messageFinder());
      expect(text.left, icon.right + 8);
      expect(find.text('$_lead $_message', findRichText: true), findsOneWidget);
    });

    testWidgets('lead text is bold and both texts use the type text color', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        const SDGABanner(
          type: SDGAAlertType.warning,
          title: _lead,
          content: _message,
        ),
      );
      final colors = colorsOf(tester);
      final RichText rich = tester.widget<RichText>(
        find.descendant(
          of: find.byType(SDGABanner),
          matching: find.byWidgetPredicate(
            (w) => w is RichText && w.text.toPlainText().contains(_message),
          ),
        ),
      );
      final TextSpan root = rich.text as TextSpan;
      final TextSpan outer = root.children!.single as TextSpan;
      expect(outer.style!.color, colors.texts.warning);
      expect(outer.style!.fontWeight, FontWeight.w400);
      final TextSpan lead = outer.children!.first as TextSpan;
      expect(lead.style!.fontWeight, FontWeight.w700);
    });

    testWidgets('background, bottom line and radius follow the type', (
      tester,
    ) async {
      for (final type in SDGAAlertType.values) {
        await pumpSDGA(tester, SDGABanner(type: type, content: _message));
        final colors = colorsOf(tester);
        final boxes = tester
            .widgetList<ColoredBox>(
              find.descendant(
                of: find.byType(SDGABanner),
                matching: find.byType(ColoredBox),
              ),
            )
            .map((b) => b.color)
            .toList();
        expect(boxes.first, type.color.getLightColor(colors));
        final Color expectedLine = switch (type) {
          SDGAAlertType.neutral => colors.backgrounds.black.withValues(
            alpha: 0.6,
          ),
          SDGAAlertType.info => colors.backgrounds.info.withValues(alpha: 0.6),
          SDGAAlertType.success => colors.backgrounds.success.withValues(
            alpha: 0.6,
          ),
          SDGAAlertType.warning => colors.backgrounds.warning.withValues(
            alpha: 0.6,
          ),
          SDGAAlertType.error => colors.backgrounds.error.withValues(
            alpha: 0.7,
          ),
        };
        expect(boxes, contains(expectedLine), reason: type.name);
      }
      final ClipRRect clip = tester.widget(
        find.descendant(
          of: find.byType(SDGABanner),
          matching: find.byType(ClipRRect),
        ),
      );
      expect(clip.borderRadius, BorderRadius.circular(2));
    });

    testWidgets('bottom line is 2 px and drawn over the bottom padding', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        const SDGABanner(content: _message),
        surfaceSize: const Size(1800, 400),
      );
      final banner = tester.getRect(find.byType(SDGABanner));
      final line = tester.getRect(
        find
            .descendant(
              of: find.byType(SDGABanner),
              matching: find.byType(ColoredBox),
            )
            .last,
      );
      expect(line.height, 2);
      expect(line.width, banner.width);
      expect(line.bottom, banner.bottom);
      expect(banner.height, 56);
    });

    for (final direction in TextDirection.values) {
      testWidgets('lineProgress draws part of the line from the start edge '
          '(${direction.name})', (tester) async {
        final progress = AnimationController(
          vsync: const TestVSync(),
          value: 0.25,
        );
        addTearDown(progress.dispose);
        await pumpSDGA(
          tester,
          SDGABanner(content: _message, lineProgress: progress),
          surfaceSize: const Size(1800, 400),
          textDirection: direction,
        );
        Rect line() => tester.getRect(
          find
              .descendant(
                of: find.byType(SDGABanner),
                matching: find.byType(ColoredBox),
              )
              .last,
        );
        final banner = tester.getRect(find.byType(SDGABanner));
        expect(line().width, banner.width / 4);
        expect(line().bottom, banner.bottom);
        if (direction == TextDirection.ltr) {
          expect(line().left, banner.left);
        } else {
          expect(line().right, banner.right);
        }
        progress.value = 1;
        await tester.pump();
        expect(line().width, banner.width);
        progress.value = 0;
        await tester.pump();
        expect(line().width, 0);
      });
    }

    for (final direction in TextDirection.values) {
      testWidgets('dismiss button sits 16 px from the trailing edge '
          '(${direction.name})', (tester) async {
        await pumpSDGA(
          tester,
          SDGABanner(title: _lead, content: _message, onDismissPressed: () {}),
          textDirection: direction,
          surfaceSize: const Size(1800, 400),
        );
        final banner = tester.getRect(find.byType(SDGABanner));
        final close = tester.getRect(find.byType(SDGAButton));
        final icon = tester.getRect(find.byType(SDGAFeedbackIcon));
        expect(close.size, const Size.square(32));
        expect(close.top - banner.top, 12);
        if (direction == TextDirection.ltr) {
          expect(banner.right - close.right, 16);
          expect(icon.left - banner.left, 48);
        } else {
          expect(close.left - banner.left, 16);
          expect(banner.right - icon.right, 48);
        }
        // The message never runs under the dismiss button.
        final text = tester.getRect(_messageFinder());
        if (direction == TextDirection.ltr) {
          expect(text.right, lessThanOrEqualTo(close.left));
        } else {
          expect(text.left, greaterThanOrEqualTo(close.right));
        }
      });
    }

    testWidgets('actions follow the message on the same line when they fit', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        SDGABanner(
          title: 'Note:',
          content: 'Short',
          linkChild: const Text('Learn more'),
          onLinkPressed: () {},
          buttonChild: const Text('Action'),
          onButtonPressed: () {},
        ),
        surfaceSize: const Size(1800, 400),
      );
      final banner = tester.getRect(find.byType(SDGABanner));
      final text = tester.getRect(
        find.textContaining('Short', findRichText: true).first,
      );
      final link = tester.getRect(find.byType(SDGALink));
      final button = tester.getRect(find.byType(SDGAButton));
      expect(banner.height, 56);
      expect(link.left, text.right + 8);
      expect(button.left, link.right + 8);
      expect(button.height, 32);
      expect(link.center.dy, moreOrLessEquals(text.center.dy, epsilon: 1));
    });

    testWidgets('actions wrap below a message that fills the line', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        SDGABanner(
          title: _lead,
          content: '$_message. $_message.',
          buttonChild: const Text('Action'),
          onButtonPressed: () {},
        ),
        surfaceSize: const Size(390, 844),
      );
      final text = tester.getRect(_messageFinder());
      final button = tester.getRect(find.byType(SDGAButton));
      expect(button.top, greaterThanOrEqualTo(text.bottom + 8));
      expect(button.left, text.left);
      expect(tester.takeException(), isNull);
    });

    testWidgets('custom title and content widgets flow inline', (tester) async {
      await pumpSDGA(
        tester,
        const SDGABanner(titleWidget: Text('T'), contentWidget: Text('C')),
        surfaceSize: const Size(800, 400),
      );
      final t = tester.getRect(find.text('T'));
      final c = tester.getRect(find.text('C'));
      expect(c.left, t.right + 8);
      expect(c.top, t.top);
      expect(
        DefaultTextStyle.of(tester.element(find.text('T'))).style.fontWeight,
        FontWeight.w700,
      );
    });

    testWidgets('announces as a live region container', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(tester, const SDGABanner(title: _lead, content: _message));
      expect(
        tester.getSemantics(find.byType(SDGABanner)),
        matchesSemantics(
          isLiveRegion: true,
          label: '$_lead $_message',
          textDirection: TextDirection.ltr,
        ),
      );
      handle.dispose();
    });

    testWidgets('offers a dismiss action when dismissible', (tester) async {
      final handle = tester.ensureSemantics();
      var dismissed = 0;
      await pumpSDGA(
        tester,
        SDGABanner(content: _message, onDismissPressed: () => dismissed++),
      );
      final SemanticsNode node = tester.getSemantics(find.byType(SDGABanner));
      expect(
        node.getSemanticsData().hasAction(SemanticsAction.dismiss),
        isTrue,
      );
      tester.binding.pipelineOwner.semanticsOwner!.performAction(
        node.id,
        SemanticsAction.dismiss,
      );
      expect(dismissed, 1);
      handle.dispose();
    });
  });

  group('layout robustness', () {
    testWidgets('no overflow at 2x text scale on a phone, both directions', (
      tester,
    ) async {
      for (final direction in TextDirection.values) {
        await pumpSDGA(
          tester,
          SDGABanner(
            title: _lead,
            content: _message,
            // Short labels: the test font draws every glyph as a square, so
            // at 2x one link label wider than the phone can't fit anywhere.
            linkChild: const Text('More'),
            onLinkPressed: () {},
            buttonChild: const Text('Go'),
            onButtonPressed: () {},
            onDismissPressed: () {},
          ),
          textDirection: direction,
          surfaceSize: const Size(390, 844),
          mediaQuery: (m) => m.copyWith(textScaler: const TextScaler.linear(2)),
        );
        expect(tester.takeException(), isNull, reason: direction.name);
      }
    });

    testWidgets('dark mode uses the dark tokens', (tester) async {
      await pumpSDGA(
        tester,
        const SDGABanner(type: SDGAAlertType.info, content: _message),
        brightness: Brightness.dark,
      );
      final colors = colorsOf(tester);
      final ColoredBox box = tester.widget(
        find
            .descendant(
              of: find.byType(SDGABanner),
              matching: find.byType(ColoredBox),
            )
            .first,
      );
      expect(box.color, colors.backgrounds.info50);
      expect(box.color, SDGAColorScheme.dark().backgrounds.info50);
      expect(box.color, isNot(SDGAColorScheme.light().backgrounds.info50));
    });

    for (final brightness in Brightness.values) {
      testWidgets('the action button stands out on every ${brightness.name} '
          'banner (3:1 fill, 4.5:1 label)', (tester) async {
        double contrast(Color a, Color b) {
          final la = a.computeLuminance(), lb = b.computeLuminance();
          return (([la, lb]..sort()).last + 0.05) /
              (([la, lb]..sort()).first + 0.05);
        }

        for (final type in SDGAAlertType.values) {
          await pumpSDGA(
            tester,
            SDGABanner(
              type: type,
              content: _message,
              buttonChild: const Text('Action'),
              onButtonPressed: () {},
            ),
            brightness: brightness,
          );
          final colors = colorsOf(tester);
          final SDGAAction action = tester.widget(
            find.descendant(
              of: find.byType(SDGAButton),
              matching: find.byType(SDGAAction),
            ),
          );
          final Color fill = action.backgroundColor!.resolve({})!;
          final Color label = action.textColor!.resolve({})!;
          // The dark banner tints are translucent, over the page colour.
          final Color banner = Color.alphaBlend(
            type.color.getLightColor(colors),
            colors.backgrounds.white,
          );
          expect(
            contrast(fill, banner),
            greaterThanOrEqualTo(3.0),
            reason: '${type.name} button fill $fill on banner $banner',
          );
          expect(
            contrast(label, fill),
            greaterThanOrEqualTo(4.5),
            reason: '${type.name} button label $label on $fill',
          );
        }
      });
    }

    testWidgets('works under IntrinsicHeight and SliverFillRemaining', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: IntrinsicHeight(
                child: SDGABanner(
                  title: _lead,
                  content: _message,
                  buttonChild: const Text('Action'),
                  onButtonPressed: () {},
                  onDismissPressed: () {},
                ),
              ),
            ),
          ],
        ),
        surfaceSize: const Size(390, 844),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(SDGABanner), findsOneWidget);
    });
  });
}
