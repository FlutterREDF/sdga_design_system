import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../../helpers/helpers.dart';

const _phone = Size(390, 844);
const _desktop = Size(1280, 800);

Widget _state({List<Widget>? actions, Widget? description}) => SDGAEmptyState(
  icon: const Icon(SDGAIconsStroke.folderOpen),
  title: const Text('No requests yet'),
  description:
      description ?? const Text('The requests you submit appear here.'),
  actions:
      actions ??
      [
        SDGAButton(
          style: SDGAButtonStyle.secondary,
          onPressed: () {},
          child: const Text('Browse services'),
        ),
      ],
);

void main() {
  group('SDGAEmptyState', () {
    for (final config in SDGATestConfig.all) {
      testWidgets('builds a neutral icon, centred text and the action '
          '($config)', (tester) async {
        await pumpSDGA(
          tester,
          SingleChildScrollView(child: _state()),
          brightness: config.brightness,
          textDirection: config.textDirection,
          surfaceSize: _phone,
        );
        expect(tester.takeException(), isNull);
        final SDGAFeaturedIcon icon = tester.widget(
          find.byType(SDGAFeaturedIcon),
        );
        expect(icon.color, SDGAWidgetColor.neutral);
        expect(icon.style, SDGAFeaturedIconStyle.light);
        expect(icon.size, SDGAFeaturedIconSizes.extraLarge);
        expect(icon.circular, isTrue);

        final SDGAColorScheme colors = colorsOf(tester);
        final RenderParagraph title = tester.renderObject(
          find.text('No requests yet'),
        );
        expect(title.textAlign, TextAlign.center);
        expect(title.text.style!.color, colors.texts.display);
        final RenderParagraph description = tester.renderObject(
          find.text('The requests you submit appear here.'),
        );
        expect(description.text.style!.color, colors.texts.secondaryParagraph);

        // Centred horizontally, in either direction.
        final double centre = tester
            .getCenter(find.byType(SDGAFeaturedIcon))
            .dx;
        expect(centre, _phone.width / 2);
        expect(
          tester.getCenter(find.text('Browse services')).dx,
          moreOrLessEquals(_phone.width / 2),
        );
      });
    }

    testWidgets('the title is a heading; the icon is hidden', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SDGAEmptyState(
          icon: const Icon(SDGAIconsStroke.folderOpen, semanticLabel: 'Folder'),
          title: const Text('No requests yet'),
        ),
      );
      expect(
        tester.getSemantics(find.text('No requests yet')),
        matchesSemantics(label: 'No requests yet', isHeader: true),
      );
      expect(
        allSemanticsNodes(tester).where((n) => n.label.contains('Folder')),
        isEmpty,
      );
      handle.dispose();
    });

    testWidgets('reads the description apart from the heading', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSDGA(tester, _state());
      expect(
        tester.getSemantics(find.text('No requests yet')),
        matchesSemantics(label: 'No requests yet', isHeader: true),
      );
      expect(
        tester.getSemantics(find.text('The requests you submit appear here.')),
        matchesSemantics(label: 'The requests you submit appear here.'),
      );
      handle.dispose();
    });

    testWidgets('is not a live region by default', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSDGA(tester, _state());
      expect(
        allSemanticsNodes(
          tester,
        ).where((n) => n.hasFlag(SemanticsFlag.isLiveRegion)),
        isEmpty,
      );
      handle.dispose();
    });

    testWidgets('liveRegion announces the title and description', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SDGAEmptyState(
          liveRegion: true,
          icon: const Icon(SDGAIconsStroke.wifiDisconnected01),
          title: const Text("We couldn't load your requests"),
          description: const Text('Check your connection and try again.'),
          actions: [
            SDGAButton(onPressed: () {}, child: const Text('Try again')),
          ],
        ),
      );
      final List<SemanticsNode> live = allSemanticsNodes(
        tester,
      ).where((n) => n.hasFlag(SemanticsFlag.isLiveRegion)).toList();
      expect(live, hasLength(1));
      // The live region holds the title (still a heading) and the
      // description, not the action.
      final List<String> labels = <String>[];
      final List<SemanticsNode> headers = <SemanticsNode>[];
      void collect(SemanticsNode node) {
        if (node.label.isNotEmpty) labels.add(node.label);
        if (node.hasFlag(SemanticsFlag.isHeader)) headers.add(node);
        node.visitChildren((child) {
          collect(child);
          return true;
        });
      }

      collect(live.single);
      expect(labels.join(' '), contains("We couldn't load your requests"));
      expect(labels.join(' '), contains('Check your connection'));
      expect(labels.join(' '), isNot(contains('Try again')));
      expect(headers, isNotEmpty);
      handle.dispose();
    });

    testWidgets('is at most 480 wide on a desktop', (tester) async {
      await pumpSDGA(
        tester,
        _state(
          description: const Text(
            'A long line of help that would run across the whole window of a '
            'desktop if nothing kept it to a readable width.',
          ),
        ),
        surfaceSize: _desktop,
      );
      final Rect description = tester.getRect(
        find.textContaining('A long line of help'),
      );
      expect(description.width, lessThanOrEqualTo(480));
      expect(description.center.dx, _desktop.width / 2);
    });

    testWidgets('wraps several actions and survives large text', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        SingleChildScrollView(
          child: _state(
            actions: [
              SDGAButton(onPressed: () {}, child: const Text('Try again')),
              SDGAButton(
                style: SDGAButtonStyle.secondaryOutline,
                onPressed: () {},
                child: const Text('Contact support'),
              ),
            ],
          ),
        ),
        surfaceSize: const Size(320, 800),
        mediaQuery: (data) =>
            data.copyWith(textScaler: const TextScaler.linear(2)),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getTopLeft(find.text('Contact support')).dy,
        greaterThan(tester.getBottomLeft(find.text('Try again')).dy),
      );
    });

    testWidgets('without a description or actions it is just icon and title', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        const SDGAEmptyState(
          icon: Icon(SDGAIconsStroke.search01),
          title: Text('No results'),
          padding: EdgeInsets.zero,
        ),
      );
      expect(find.byType(SDGAButton), findsNothing);
      expect(find.byType(Wrap), findsNothing);
      final Rect box = tester.getRect(find.byType(SDGAEmptyState));
      expect(
        box.height,
        SDGAFeaturedIconSizes.extraLarge.size +
            SDGANumbers.spacingXL +
            tester.getSize(find.text('No results')).height,
      );
    });
  });
}
