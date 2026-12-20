import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

/// Records every canvas call made while painting the render object of
/// [finder].
List<(Symbol, List<dynamic>)> _paintCalls(Finder finder) {
  final calls = <(Symbol, List<dynamic>)>[];
  expect(
    finder,
    paints..everything((method, args) {
      calls.add((method, args));
      return true;
    }),
  );
  return calls;
}

void main() {
  reviewTestWidgets(
    'Navigation M1: SDGATabBar asserts when controller.length != tabs.length',
    (tester) async {
      final tc = TabController(length: 2, vsync: const TestVSync());
      addTearDown(tc.dispose);
      await pumpSDGA(
        tester,
        SDGATabBar(
          controller: tc,
          tabs: List.generate(3, (i) => SDGATab(text: 'T$i')),
        ),
      );
      // Like Material's TabBar, the mismatch must be reported at build time,
      // not only when the user taps the extra tab.
      expect(tester.takeException(), isNotNull);
    },
  );

  testWidgets('SDGATabBar: more button opens a menu of hidden tabs', (
    tester,
  ) async {
    final tc = TabController(length: 6, vsync: const TestVSync());
    addTearDown(tc.dispose);
    final width = ValueNotifier<double>(1200);
    await pumpSDGA(
      tester,
      ValueListenableBuilder<double>(
        valueListenable: width,
        builder: (ctx, w, _) => Center(
          child: SizedBox(
            width: w,
            child: SDGATabBar(
              controller: tc,
              tabs: List.generate(6, (i) => SDGATab(text: 'Tab number $i')),
            ),
          ),
        ),
      ),
      settle: true,
    );
    width.value = 300;
    await tester.pumpAndSettle();
    final more = find.byType(SDGAButton);
    expect(more, findsOneWidget);
    expect(tester.widget<SDGAButton>(more).onPressed, isNotNull);
    await tester.tap(more);
    await tester.pumpAndSettle();
    expect(find.byType(SDGAMenuItem), findsWidgets);
  });

  reviewTestWidgets(
    'Navigation M4: SDGAAppBar status-bar style follows backgroundColor',
    (tester) async {
      await pumpSDGA(
        tester,
        SDGAScaffold(
          appBar: SDGAAppBar(
            backgroundColor: const Color(0xFF000000),
            title: const Text('t'),
          ),
        ),
        scaffold: false,
      );
      final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
        find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
      );
      // A black bar needs light status-bar icons and must not paint a white strip.
      expect(region.value.statusBarIconBrightness, Brightness.light);
      expect(region.value.statusBarColor, isNot(const Color(0xFFFFFFFF)));
    },
  );

  reviewTestWidgets(
    'Navigation M5: SDGADrawer without header clears the status bar',
    (tester) async {
      await pumpSDGA(
        tester,
        SDGAScaffold(
          drawer: SDGADrawer(
            items: [SDGADrawerItem(label: 'Home', onTap: () {})],
          ),
          body: const SizedBox(),
        ),
        scaffold: false,
        surfaceSize: const Size(400, 800),
        mediaQuery: (m) => m.copyWith(
          padding: const EdgeInsets.only(top: 47),
          viewPadding: const EdgeInsets.only(top: 47),
        ),
      );
      final ScaffoldState s = tester.state(find.byType(Scaffold));
      s.openDrawer();
      await tester.pumpAndSettle();
      expect(tester.getRect(find.text('Home')).top, greaterThanOrEqualTo(47));
    },
  );

  reviewTestWidgets(
    'Navigation M6: dot-style stepper draws the completed tick inside the dot',
    (tester) async {
      await pumpSDGA(
        tester,
        Center(
          child: SDGAStepper(
            style: SDGAStepperStyle.dot,
            currentStepIndex: 1,
            steps: [SDGAStep(), SDGAStep()],
          ),
        ),
        settle: true,
      );
      final calls = _paintCalls(find.byType(SDGAStepper));
      final dotCenters = [
        for (final (m, a) in calls)
          if (m == #drawCircle && (a[1] as double) >= 7) a[0] as Offset,
      ];
      expect(dotCenters, isNotEmpty);
      for (final (m, a) in calls) {
        if (m != #drawParagraph) continue;
        final p = a[0] as ui.Paragraph;
        final o = a[1] as Offset;
        // Measure the glyph's actual extent, not the 32px layout box.
        final glyphCenter =
            o + Offset(p.longestLine / 2 + _lineLeft(p), p.height / 2);
        final nearest = dotCenters
            .map((c) => (c - glyphCenter).distance)
            .reduce((x, y) => x < y ? x : y);
        expect(
          nearest,
          lessThan(2.0),
          reason: 'tick at $glyphCenter, dots at $dotCenters',
        );
      }
    },
  );

  reviewTestWidgets(
    'Navigation L1: const drawer divider follows SDGADrawer.onColor changes',
    (tester) async {
      final on = ValueNotifier(false);
      await pumpSDGA(
        tester,
        ValueListenableBuilder<bool>(
          valueListenable: on,
          builder: (c, v, _) => SDGADrawer(
            onColor: v,
            items: [
              SDGADrawerItem(label: 'a', onTap: () {}),
              const SDGADrawerItem.divider(),
            ],
          ),
        ),
      );
      Color? dividerColor() => tester
          .widget<Container>(
            find.descendant(
              of: find.byType(SDGADrawerItem).last,
              matching: find.byType(Container),
            ),
          )
          .color;
      final colors = colorsOf(tester);
      expect(dividerColor(), colors.borders.backgroundNeutral);
      on.value = true;
      await tester.pump();
      expect(dividerColor(), colors.alphas.white30);
    },
  );

  reviewTestWidgets(
    'Navigation L3: adding a step does not repaint the current step as completed',
    (tester) async {
      final count = ValueNotifier(4);
      await pumpSDGA(
        tester,
        ValueListenableBuilder<int>(
          valueListenable: count,
          builder: (c, n, _) => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SDGAStepper(
              currentStepIndex: 1,
              steps: [for (var i = 0; i < n; i++) SDGAStep()],
            ),
          ),
        ),
        settle: true,
      );
      int circles() =>
          _paintCalls(find.byType(SDGAStepper))
              .where((c) => c.$1 == #drawCircle)
              .length;
      // At rest every step paints exactly one indicator circle.
      expect(circles(), 4);
      count.value = 5;
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        // Step 1 stays "current": no current/completed transition is painted.
        expect(circles(), 5, reason: 'frame $i after adding a step');
      }
      await tester.pumpAndSettle();
    },
  );

  testWidgets('SDGAScaffold drawer: open, select item, close', (tester) async {
    var selected = 'Home';
    await pumpSDGA(
      tester,
      StatefulBuilder(
        builder: (context, setState) => SDGAScaffold(
          appBar: SDGAAppBar(title: Text(selected)),
          drawer: Builder(
            builder: (ctx) => SDGADrawer(
              header: SDGADrawerHeader(
                title: const Text('User'),
                onClosePressed: (c) => Scaffold.of(c).closeDrawer(),
              ),
              items: [
                for (final t in ['Home', 'Services'])
                  SDGADrawerItem(
                    label: t,
                    selected: t == selected,
                    onTap: () {
                      Scaffold.of(ctx).closeDrawer();
                      setState(() => selected = t);
                    },
                  ),
              ],
            ),
          ),
          body: const SizedBox(),
        ),
      ),
      scaffold: false,
    );
    final ScaffoldState s = tester.state(find.byType(Scaffold));
    s.openDrawer();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Services').last);
    await tester.pumpAndSettle();
    expect(s.isDrawerOpen, isFalse);
    expect(find.text('Services'), findsOneWidget); // app bar title
  });
}

double _lineLeft(ui.Paragraph p) {
  final metrics = p.computeLineMetrics();
  return metrics.isEmpty ? 0 : metrics.first.left;
}
