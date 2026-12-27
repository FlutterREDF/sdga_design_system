import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

/// WCAG 2 contrast ratio of [fg] drawn over the opaque [bg].
double _contrast(Color fg, Color bg) {
  final double a = Color.alphaBlend(fg, bg).computeLuminance();
  final double b = bg.computeLuminance();
  return a > b ? (a + 0.05) / (b + 0.05) : (b + 0.05) / (a + 0.05);
}

MediaQueryData Function(MediaQueryData) _scale(double scale) =>
    (data) => data.copyWith(textScaler: TextScaler.linear(scale));

/// The text of [finder] has the height it needs, on one line.
void _expectNotCut(WidgetTester tester, Finder finder) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: finder, matching: find.byType(RichText)),
  );
  expect(
    paragraph.size.height,
    greaterThanOrEqualTo(
      paragraph.getMaxIntrinsicHeight(double.infinity) - 0.01,
    ),
  );
  expect(
    paragraph.size.width,
    greaterThanOrEqualTo(
      paragraph.getMaxIntrinsicWidth(double.infinity) - 0.01,
    ),
  );
}

void main() {
  testWidgets('an app bar icon action is named by its tooltip', (tester) async {
    final handle = tester.ensureSemantics();
    for (final SDGABadge? badge in [null, const SDGABadge(count: 3)]) {
      await pumpSDGA(
        tester,
        Center(
          child: SDGAAppBarAction.icon(
            icon: const Icon(Icons.search),
            tooltip: 'Search',
            badge: badge,
            onPressed: () {},
          ),
        ),
      );
      final data = tester
          .getSemantics(find.byIcon(Icons.search))
          .getSemanticsData();
      expect(data.tooltip, 'Search', reason: 'badge: $badge');
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.hasAction(SemanticsAction.tap), isTrue);
    }
    handle.dispose();
  });

  for (final brightness in Brightness.values) {
    testWidgets('selected drawer rows are at least 4.5:1 '
        '(${brightness.name})', (tester) async {
      await pumpSDGA(
        tester,
        SDGADrawer(
          items: [
            SDGADrawerItem(label: 'Home', selected: true, onTap: () {}),
            SDGADrawerItem.expandable(
              label: 'More',
              items: [
                SDGADrawerSubItem(label: 'Sub', selected: true, onTap: () {}),
              ],
            ),
          ],
        ),
        brightness: brightness,
        settle: true,
      );
      final colors = colorsOf(tester);
      final Color row = Color.alphaBlend(
        colors.buttons.backgroundNeutralSelected,
        colors.backgrounds.white,
      );
      for (final label in ['Home', 'Sub']) {
        final Color text = tester
            .renderObject<RenderParagraph>(
              find.descendant(
                of: find.text(label),
                matching: find.byType(RichText),
              ),
            )
            .text
            .style!
            .color!;
        expect(_contrast(text, row), greaterThanOrEqualTo(4.49));
      }
    });
  }

  for (final scheme in [SDGAColorScheme.light(), SDGAColorScheme.dark()]) {
    test('links are at least 4.5:1 in every state '
        '(${scheme.isDark ? 'dark' : 'light'})', () {
      final links = scheme.links;
      for (final color in [
        links.primary,
        links.primaryFocused,
        links.primaryHovered,
        links.primaryPressed,
        links.primaryVisited,
        links.neutral,
        links.neutralFocused,
        links.neutralHovered,
        links.neutralPressed,
        links.neutralVisited,
      ]) {
        for (final surface in [
          scheme.backgrounds.white,
          scheme.backgrounds.body,
          scheme.backgrounds.card,
        ]) {
          expect(_contrast(color, surface), greaterThanOrEqualTo(4.5));
        }
      }
      expect(links.primaryHovered, isNot(links.primary));
      expect(links.primaryPressed, isNot(links.primaryHovered));
      expect(links.primaryVisited, isNot(links.primary));
      expect(links.iconPrimaryHovered, links.primaryHovered);
      expect(links.iconPrimaryPressed, links.primaryPressed);
      expect(links.neutralHovered, isNot(links.neutral));
      expect(links.neutralPressed, isNot(links.neutralHovered));
      expect(links.neutralPressed, isNot(links.neutralVisited));
      expect(links.iconNeutralHovered, links.neutralHovered);
      expect(links.iconNeutralPressed, links.neutralPressed);
    });
  }

  for (final brightness in Brightness.values) {
    testWidgets('a hovered on-color transparent button stays light green '
        '(${brightness.name})', (tester) async {
      final states = WidgetStatesController();
      addTearDown(states.dispose);
      await pumpSDGA(
        tester,
        Center(
          child: SDGAButton(
            style: SDGAButtonStyle.transparent,
            onColor: true,
            statesController: states,
            onPressed: () {},
            child: const Text('Skip'),
          ),
        ),
        brightness: brightness,
      );
      Color color() => tester
          .renderObject<RenderParagraph>(
            find.descendant(
              of: find.text('Skip'),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!
          .color!;
      states.update(WidgetState.hovered, true);
      await tester.pumpAndSettle();
      expect(color(), SDGAColors.primary.shade400);
      states.update(WidgetState.pressed, true);
      await tester.pumpAndSettle();
      expect(color(), SDGAColors.primary.shade300);
    });
  }

  for (final (brightness, rest, hovered, disabled) in [
    (
      Brightness.light,
      SDGAColors.neutral.shade600,
      SDGAColors.neutral.shade500,
      SDGAColors.neutral.shade400,
    ),
    (
      Brightness.dark,
      SDGAColors.neutral.shade300,
      SDGAColors.neutral.shade400,
      SDGAColors.neutral.shade500,
    ),
  ]) {
    testWidgets('navigation bar items show their hovered and disabled states '
        '(${brightness.name})', (tester) async {
      await pumpSDGA(
        tester,
        SDGANavigationBar(
          items: [
            SDGANavigationBarItem(
              icon: const Icon(Icons.home),
              title: const Text('Home'),
              selected: true,
              onPressed: () {},
            ),
            SDGANavigationBarItem(
              icon: const Icon(Icons.search),
              title: const Text('Search'),
              onPressed: () {},
            ),
            const SDGANavigationBarItem(
              icon: Icon(Icons.person),
              title: Text('Profile'),
              onPressed: null,
            ),
          ],
        ),
        brightness: brightness,
      );
      Color color(String label) => tester
          .renderObject<RenderParagraph>(
            find.descendant(
              of: find.text(label),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!
          .color!;
      expect(color('Search'), isSameColorAs(rest));
      expect(color('Profile'), disabled);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('Search')));
      await tester.pumpAndSettle();
      expect(color('Search'), hovered);
    });
  }

  testWidgets('navigation bar items that are not selected draw no dot', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Widths where rounding left a tiny line, and its round ends a dot.
    for (final (count, width) in [(5, 360.0), (5, 390.0), (4, 411.4)]) {
      tester.view.physicalSize = Size(width, 300);
      final key = GlobalKey();
      await pumpSDGA(
        tester,
        RepaintBoundary(
          key: key,
          child: SDGANavigationBar(
            items: [
              for (var i = 0; i < count; i++)
                SDGANavigationBarItem(
                  icon: const Icon(Icons.home),
                  title: Text('$i'),
                  selected: i == 1,
                  onPressed: () {},
                ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final Set<int> painted = {};
      await tester.runAsync(() async {
        final image = await boundary.toImage();
        final bytes = (await image.toByteData())!;
        final double itemWidth = (width - 12) / count;
        for (var y = 0; y < 5; y++) {
          for (var x = 0; x < image.width; x++) {
            final int o = (y * image.width + x) * 4;
            if (bytes.getUint8(o + 1) - bytes.getUint8(o) > 20) {
              painted.add((x - 6) ~/ itemWidth);
            }
          }
        }
        image.dispose();
      });
      expect(painted, {1}, reason: '$count items, $width wide');
    }
  });

  for (final (locale, label) in [
    (const Locale('en'), 'More tabs'),
    (const Locale('ar'), 'المزيد من التبويبات'),
  ]) {
    testWidgets('the button for the tabs that do not fit is named '
        '(${locale.languageCode})', (tester) async {
      final handle = tester.ensureSemantics();
      Future<void> pump(int count) => pumpSDGA(
        tester,
        Center(
          child: SizedBox(
            width: 300,
            child: DefaultTabController(
              length: count,
              child: SDGATabBar(
                tabs: [for (var i = 0; i < count; i++) SDGATab(text: 'Tab $i')],
              ),
            ),
          ),
        ),
        locale: locale,
      );
      // An icon button's name is its tooltip.
      final button = find.semantics.byPredicate(
        (node) =>
            !node.isMergedIntoParent &&
            node.getSemanticsData().tooltip == label,
      );
      await pump(8);
      await tester.pumpAndSettle();
      expect(button, findsOne);
      expect(
        button.evaluate().single,
        isSemantics(tooltip: label, isButton: true, hasTapAction: true),
      );
      // Every tab fits: there is no such button.
      await pump(2);
      await tester.pumpAndSettle();
      expect(button, findsNothing);
      // They no longer fit: the button that appears works.
      await pump(8);
      await tester.pumpAndSettle();
      expect(
        button.evaluate().single,
        isSemantics(tooltip: label, isEnabled: true, hasTapAction: true),
      );
      handle.dispose();
    });
  }

  for (final onColor in [false, true]) {
    testWidgets('a drawer title is a heading '
        '(${onColor ? 'on color' : 'default'})', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SDGADrawer(
          onColor: onColor,
          items: [
            const SDGADrawerItem.title(label: 'Services'),
            SDGADrawerItem(label: 'Requests', onTap: () {}),
          ],
        ),
      );
      expect(
        tester.getSemantics(find.text('Services')),
        isSemantics(label: 'Services', isHeader: true, isButton: false),
      );
      expect(
        tester.getTopLeft(find.text('Services')).dx,
        tester.getTopLeft(find.text('Requests')).dx,
      );
      final Color color = tester
          .renderObject<RenderParagraph>(
            find.descendant(
              of: find.text('Services'),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!
          .color!;
      expect(
        _contrast(
          color,
          onColor
              ? SDGAColors.primary.shade800
              : SDGAColorScheme.light().backgrounds.menu,
        ),
        greaterThanOrEqualTo(4.5),
      );
      handle.dispose();
    });
  }

  group('SDGABadge', () {
    testWidgets('keeps its size at the default text size', (tester) async {
      for (final (count, size) in [(null, 12.0), (3, 16.0)]) {
        await pumpSDGA(tester, Center(child: SDGABadge(count: count)));
        expect(tester.getSize(find.byType(SDGABadge)), Size.square(size));
      }
    });

    for (final scale in [1.0, 2.0, 3.1]) {
      testWidgets('shows its number whole at $scale', (tester) async {
        for (final count in [8, 42, 100]) {
          await pumpSDGA(
            tester,
            Center(child: SDGABadge(count: count)),
            mediaQuery: _scale(scale),
          );
          final Rect badge = tester.getRect(find.byType(SDGABadge));
          final Rect text = tester.getRect(find.byType(Text));
          // Inside the 1 px border, vertically.
          expect(text.top, greaterThanOrEqualTo(badge.top + 1));
          expect(text.bottom, lessThanOrEqualTo(badge.bottom - 1));
          final p = tester.renderObject<RenderParagraph>(find.byType(RichText));
          expect(
            p.size.height,
            moreOrLessEquals(p.getMaxIntrinsicHeight(double.infinity)),
          );
          if (count < 10) expect(badge.width, badge.height);
        }
      });
    }
  });

  testWidgets('a badge on an icon stays small at large text sizes', (
    tester,
  ) async {
    await pumpSDGA(
      tester,
      Column(
        children: [
          SDGAAppBarAction.icon(
            icon: const Icon(Icons.search),
            tooltip: 'Search',
            badge: const SDGABadge(count: 3),
            onPressed: () {},
          ),
          SDGANavigationBar(
            items: const [
              SDGANavigationBarItem(
                title: Text('Home'),
                icon: Icon(Icons.home),
                badge: SDGABadge(count: 3),
              ),
            ],
          ),
        ],
      ),
      mediaQuery: _scale(3),
    );
    expect(find.byType(SDGABadge), findsNWidgets(2));
    for (final (i, icon) in [Icons.search, Icons.home].indexed) {
      final Finder badge = find.byType(SDGABadge).at(i);
      expect(tester.getSize(badge).height, lessThan(20));
      // The middle of the icon shows.
      expect(
        tester.getRect(badge).contains(tester.getCenter(find.byIcon(icon))),
        isFalse,
      );
    }
  });

  group('SDGATabBar', () {
    Widget bar({
      SDGAWidgetSize size = SDGAWidgetSize.large,
      List<String> labels = const ['Open', 'Closed'],
      Axis direction = Axis.horizontal,
    }) => DefaultTabController(
      length: labels.length,
      child: Align(
        alignment: Alignment.topCenter,
        child: SDGATabBar(
          size: size,
          direction: direction,
          tabs: [for (final l in labels) SDGATab(text: l)],
        ),
      ),
    );

    for (final size in SDGAWidgetSize.values) {
      for (final scale in [1.0, 2.0, 3.1]) {
        testWidgets('${size.name} shows its labels whole at $scale', (
          tester,
        ) async {
          await pumpSDGA(
            tester,
            bar(size: size),
            surfaceSize: const Size(500, 800),
            mediaQuery: _scale(scale),
            settle: true,
          );
          _expectNotCut(tester, find.text('Open'));
          final Rect box = tester.getRect(find.byType(SDGATabBar));
          final Rect text = tester.getRect(find.text('Open'));
          expect(text.top, greaterThanOrEqualTo(box.top));
          // Above the indicator.
          expect(text.bottom, lessThanOrEqualTo(box.bottom - 3));
          expect(text.center.dy, moreOrLessEquals(box.center.dy));
          if (scale == 1) {
            expect(box.height, switch (size) {
              SDGAWidgetSize.small => 36,
              SDGAWidgetSize.medium => 44,
              SDGAWidgetSize.large => 52,
            });
          }
        });
      }
    }

    testWidgets('a label wider than the bar shrinks beside the more button', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        bar(labels: ['Requests waiting for your approval', 'Closed']),
        surfaceSize: const Size(320, 800),
        mediaQuery: _scale(3),
        settle: true,
      );
      expect(tester.takeException(), isNull);
      final Rect more = tester.getRect(find.byType(SDGAButton));
      final Rect label = tester.getRect(find.textContaining('Requests'));
      expect(label.overlaps(more), isFalse);
      expect(label.width, greaterThan(100));
    });

    testWidgets('a vertical bar wraps a long label', (tester) async {
      await pumpSDGA(
        tester,
        SizedBox(
          width: 200,
          child: bar(
            labels: ['Requests waiting for your approval', 'Closed'],
            direction: Axis.vertical,
          ),
        ),
        mediaQuery: _scale(2),
        settle: true,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.textContaining('Requests')).height,
        greaterThan(41),
      );
    });

    testWidgets('SDGAScaffold makes room for a taller bar', (tester) async {
      for (final scale in [1.0, 3.1]) {
        await pumpSDGA(
          tester,
          DefaultTabController(
            length: 2,
            child: SDGAScaffold(
              appBar: SDGAAppBar(
                title: const Text('Requests'),
                bottom: const SDGATabBar(
                  tabs: [
                    SDGATab(text: 'Open'),
                    SDGATab(text: 'Closed'),
                  ],
                ),
              ),
              body: const SizedBox.expand(key: Key('body')),
            ),
          ),
          scaffold: false,
          surfaceSize: const Size(500, 800),
          mediaQuery: _scale(scale),
          settle: true,
        );
        _expectNotCut(tester, find.text('Open'));
        final Rect tabs = tester.getRect(find.byType(SDGATabBar));
        // The toolbar keeps its height, and the body starts under the tabs.
        expect(tabs.top, 58);
        expect(tester.getRect(find.byKey(const Key('body'))).top, tabs.bottom);
        expect(tabs.height, scale == 1 ? 52 : greaterThan(60));
      }
    });

    const tabs = SDGATabBar(
      tabs: [
        SDGATab(text: 'Open'),
        SDGATab(text: 'Closed'),
      ],
    );

    Future<void> pumpBar(WidgetTester tester, Widget child) => pumpSDGA(
      tester,
      DefaultTabController(length: 2, child: child),
      scaffold: false,
      surfaceSize: const Size(500, 800),
      mediaQuery: _scale(3),
      settle: true,
    );

    Rect open(WidgetTester tester) => tester.getRect(find.text('Open'));

    for (final reserved in [false, true]) {
      testWidgets('fits a collapsed SliverAppBar at large text '
          '(${reserved ? 'room reserved' : 'no room'})', (tester) async {
        await pumpBar(
          tester,
          Scaffold(
            body: Builder(
              builder: (context) => NestedScrollView(
                headerSliverBuilder: (context, _) => [
                  SliverAppBar(
                    pinned: true,
                    floating: true,
                    title: const Text('Requests'),
                    bottom: reserved
                        ? PreferredSize(
                            preferredSize: Size.fromHeight(
                              tabs.preferredHeightFor(context),
                            ),
                            child: tabs,
                          )
                        : tabs,
                  ),
                ],
                body: ListView(
                  children: [for (var i = 0; i < 60; i++) Text('Row $i')],
                ),
              ),
            ),
          ),
        );
        await tester.drag(find.text('Row 3'), const Offset(0, -400));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final Rect bar = tester.getRect(find.byType(SDGATabBar));
        expect(bar.height, reserved ? greaterThan(60) : 52);
        expect(open(tester).top, greaterThanOrEqualTo(bar.top));
        expect(open(tester).bottom, lessThanOrEqualTo(bar.bottom - 3));
        expect(
          bar.bottom,
          lessThanOrEqualTo(tester.getRect(find.byType(AppBar)).bottom),
        );
      });
    }

    testWidgets('fits an app bar without a toolbar at large text', (
      tester,
    ) async {
      await pumpBar(
        tester,
        Scaffold(appBar: AppBar(toolbarHeight: 0, bottom: tabs)),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(SDGATabBar)).height, 52);
    });

    testWidgets('a custom tab gets the height of the bar', (tester) async {
      await pumpSDGA(
        tester,
        const DefaultTabController(
          length: 2,
          child: SDGATabBar(
            tabs: [
              SDGATab(
                child: Column(children: [Expanded(child: Text('Open'))]),
              ),
              SDGATab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [Text('Closed')],
                ),
              ),
            ],
          ),
        ),
        settle: true,
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(SDGATabBar)).height, 52);
    });

    testWidgets('the more button works as soon as a resize shows it', (
      tester,
    ) async {
      final width = ValueNotifier<double>(900);
      addTearDown(width.dispose);
      const labels = ['One', 'Two', 'Three', 'Four', 'Five', 'Six'];
      await pumpSDGA(
        tester,
        ValueListenableBuilder(
          valueListenable: width,
          // The same widget, so only the width changes.
          child: bar(labels: labels),
          builder: (context, value, child) => Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: value, child: child),
          ),
        ),
        surfaceSize: const Size(1000, 800),
        settle: true,
      );
      VoidCallback? onPressed() => tester
          .widget<SDGAButton>(find.byType(SDGAButton, skipOffstage: false))
          .onPressed;
      expect(onPressed(), isNull);
      width.value = 200;
      await tester.pumpAndSettle();
      expect(onPressed(), isNotNull);
      await tester.tap(find.byType(SDGAButton));
      await tester.pumpAndSettle();
      expect(find.byType(SDGAMenuItem), findsWidgets);
      await tester.tapAt(const Offset(900, 700));
      await tester.pumpAndSettle();
      width.value = 900;
      await tester.pumpAndSettle();
      expect(onPressed(), isNull);
    });
  });
}
