import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

void main() {
  const icon = Icon(Icons.star);

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    TextDirection? textDirection,
    MediaQueryData Function(MediaQueryData)? mediaQuery,
  }) => pumpSDGA(
    tester,
    Align(alignment: Alignment.topCenter, child: child),
    textDirection: textDirection,
    mediaQuery: mediaQuery,
    surfaceSize: const Size(390, 844),
  );

  double height(WidgetTester tester, Type type) =>
      tester.getSize(find.byType(type)).height;

  BoxDecoration tileDecoration(WidgetTester tester, Finder tile) =>
      tester
              .widget<DecoratedBox>(
                find
                    .descendant(of: tile, matching: find.byType(DecoratedBox))
                    .first,
              )
              .decoration
          as BoxDecoration;

  group('SDGAListTile height', () {
    testWidgets('one line stays 44, with icons', (tester) async {
      await pump(
        tester,
        const SDGAListTile(leading: icon, title: Text('A'), trailing: icon),
      );
      expect(height(tester, SDGAListTile), 44);
      expect(tester.getCenter(find.text('A')).dy, 22);
    });

    testWidgets('two lines have 8 above and below', (tester) async {
      await pump(
        tester,
        const SDGAListTile(title: Text('A'), subtitle: Text('B')),
      );
      final Rect tile = tester.getRect(find.byType(SDGAListTile));
      expect(tile.height, 60);
      expect(tester.getRect(find.text('A')).top - tile.top, 8);
      expect(tile.bottom - tester.getRect(find.text('B')).bottom, 8);
    });

    testWidgets('one-line toggle tiles stay 44', (tester) async {
      await pump(
        tester,
        Column(
          children: [
            SDGASwitchListTile(
              value: true,
              title: const Text('A'),
              onChanged: (_) {},
            ),
            SDGACheckboxListTile(
              value: true,
              title: const Text('B'),
              onChanged: (_) {},
            ),
            RadioGroup<int>(
              groupValue: 1,
              onChanged: (_) {},
              child: const SDGARadioListTile<int>(value: 1, title: Text('C')),
            ),
          ],
        ),
      );
      expect(height(tester, SDGASwitchListTile), 44);
      expect(height(tester, SDGACheckboxListTile), 44);
      expect(height(tester, SDGARadioListTile<int>), 44);
    });
  });

  group('SDGAListGroup', () {
    for (final direction in TextDirection.values) {
      testWidgets('tiles fill the card, in line with the dividers '
          '(${direction.name})', (tester) async {
        await pump(
          tester,
          SDGAListGroup(
            children: [
              SDGAListTile(leading: icon, title: const Text('A'), onTap: () {}),
              const SDGAListTile(leading: icon, title: Text('B')),
              const SDGAListTile(leading: icon, title: Text('C')),
            ],
          ),
          textDirection: direction,
        );
        final Rect card = tester.getRect(find.byType(SDGAListGroup));
        final Rect first = tester.getRect(find.byType(SDGAListTile).first);
        final Rect last = tester.getRect(find.byType(SDGAListTile).last);
        // Only the 1 px border is around the tiles.
        expect(first.topLeft, card.topLeft + const Offset(1, 1));
        expect(last.bottomRight, card.bottomRight - const Offset(1, 1));
        expect(card.height, 3 * 44 + 2 + 2);

        expect(find.byType(SDGADivider), findsNWidgets(2));
        final Rect line = tester.getRect(
          find
              .descendant(
                of: find.byType(SDGADivider).first,
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        final Rect leading = tester.getRect(find.byIcon(Icons.star).first);
        if (direction == TextDirection.ltr) {
          expect(leading.left - first.left, 16);
          expect(line.left, leading.left);
        } else {
          expect(first.right - leading.right, 16);
          expect(line.right, leading.right);
        }
      });
    }

    testWidgets('tiles take the corners of the card', (tester) async {
      await pump(
        tester,
        SDGAListGroup(
          children: [
            for (final t in ['A', 'B', 'C'])
              SDGAListTile(title: Text(t), onTap: () {}),
          ],
        ),
      );
      const round = Radius.circular(SDGANumbers.radiusLarge - 1);
      final tiles = find.byType(SDGAListTile);
      expect(
        tileDecoration(tester, tiles.at(0)).borderRadius,
        const BorderRadius.vertical(top: round),
      );
      expect(
        tileDecoration(tester, tiles.at(1)).borderRadius,
        BorderRadius.zero,
      );
      expect(
        tileDecoration(tester, tiles.at(2)).borderRadius,
        const BorderRadius.vertical(bottom: round),
      );

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('A')));
      await tester.pumpAndSettle();
      expect(
        tileDecoration(tester, tiles.at(0)).color,
        colorsOf(tester).buttons.backgroundNeutralHovered,
      );
    });

    testWidgets('the title is a heading', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(
        tester,
        const SDGAListGroup(
          title: Text('Queues'),
          children: [SDGAListTile(title: Text('A'))],
        ),
      );
      expect(
        tester.getSemantics(find.text('Queues')),
        isSemantics(label: 'Queues', isHeader: true),
      );
      handle.dispose();
    });

    testWidgets('each static row is a node of its own', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(
        tester,
        const SDGAListGroup(
          children: [
            SDGAListTile(title: Text('A'), subtitle: Text('1')),
            SDGAListTile(title: Text('B'), subtitle: Text('2')),
          ],
        ),
      );
      expect(tester.getSemantics(find.text('A')), isSemantics(label: 'A\n1'));
      expect(tester.getSemantics(find.text('B')), isSemantics(label: 'B\n2'));
      handle.dispose();
    });

    testWidgets('empty shows nothing', (tester) async {
      await pump(
        tester,
        const SDGAListGroup(title: Text('Queues'), children: []),
      );
      expect(find.text('Queues'), findsNothing);
      expect(tester.getSize(find.byType(SDGAListGroup)), Size.zero);
    });

    testWidgets('a notch inset is not added inside the card', (tester) async {
      await pump(
        tester,
        const SDGAListGroup(children: [SDGAListTile(title: Text('A'))]),
        textDirection: TextDirection.ltr,
        mediaQuery: (data) =>
            data.copyWith(padding: const EdgeInsets.only(left: 40)),
      );
      expect(tester.getRect(find.text('A')).left, 17);
    });

    testWidgets('a keyed row keeps its state when it moves', (tester) async {
      Widget build(List<String> names) => SDGAListGroup(
        children: [for (final n in names) _Stateful(key: ValueKey(n), name: n)],
      );
      await pump(tester, build(['A', 'B']));
      final State a = tester.state(find.byKey(const ValueKey('A')));
      await pump(tester, build(['C', 'B', 'A']));
      expect(tester.state(find.byKey(const ValueKey('A'))), same(a));
    });
  });

  group('SDGAListGroup.builder', () {
    final built = <int>{};
    setUp(built.clear);

    Widget list(int count, {Widget? title, ScrollController? controller}) =>
        SDGAListGroup.builder(
          title: title,
          controller: controller,
          itemCount: count,
          itemBuilder: (context, i) {
            built.add(i);
            return SDGAListTile(
              title: Text('Agent $i'),
              subtitle: const Text('Team'),
              onTap: () {},
            );
          },
        );

    // The bordered box of the group.
    Finder card() => find
        .descendant(
          of: find.byType(SDGAListGroup),
          matching: find.byType(DecoratedBox),
        )
        .first;

    testWidgets('builds only the rows near the screen', (tester) async {
      await pump(tester, SizedBox(height: 300, child: list(500)));
      expect(tester.getSize(card()).height, 300);
      expect(built, contains(0));
      expect(built.length, lessThan(20));
    });

    testWidgets('a short list gives a short card', (tester) async {
      await pump(tester, SizedBox(height: 300, child: list(2)));
      expect(tester.getSize(card()).height, 2 * 60 + 1 + 2);
      expect(find.byType(SDGADivider), findsOneWidget);
    });

    testWidgets('the card stays in place while the rows scroll', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await pumpSDGA(
        tester,
        SizedBox(
          height: 300,
          child: list(50, title: const Text('Agents'), controller: controller),
        ),
        // Bounces past the ends.
        platform: TargetPlatform.iOS,
        surfaceSize: const Size(390, 844),
      );
      final Rect before = tester.getRect(card());
      final Rect heading = tester.getRect(find.text('Agents'));
      expect(before.bottom, 300);

      final drag = await tester.startGesture(before.center);
      await drag.moveBy(const Offset(0, 30));
      await drag.moveBy(const Offset(0, 60));
      await tester.pump();
      expect(controller.offset, lessThan(0));
      expect(tester.getRect(card()), before);
      await drag.up();
      await tester.pumpAndSettle();

      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pumpAndSettle();
      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(tester.getRect(card()), before);
      expect(tester.getRect(find.text('Agents')), heading);
      // The last row ends inside the border.
      expect(
        tester.getRect(find.widgetWithText(SDGAListTile, 'Agent 49')).bottom,
        moreOrLessEquals(before.bottom - 1),
      );
    });

    testWidgets('rows look like those of the normal group', (tester) async {
      await pump(tester, SizedBox(height: 300, child: list(3)));
      const round = Radius.circular(SDGANumbers.radiusLarge - 1);
      final tiles = find.byType(SDGAListTile);
      expect(
        [
          for (int i = 0; i < 3; i++)
            tileDecoration(tester, tiles.at(i)).borderRadius,
        ],
        const [
          BorderRadius.vertical(top: round),
          BorderRadius.zero,
          BorderRadius.vertical(bottom: round),
        ],
      );
      expect(find.byType(SDGADivider), findsNWidgets(2));
      expect(tester.getRect(find.text('Agent 0')).left, 17);
      expect(tester.getRect(find.text('Agent 0')).top, 9);
    });

    testWidgets('no safe area insets inside the card', (tester) async {
      await pump(
        tester,
        SizedBox(height: 300, child: list(1)),
        mediaQuery: (data) =>
            data.copyWith(padding: const EdgeInsets.symmetric(vertical: 40)),
      );
      expect(tester.getSize(card()).height, 62);
    });

    testWidgets('empty shows nothing', (tester) async {
      await pump(
        tester,
        SizedBox(height: 300, child: list(0, title: const Text('Agents'))),
      );
      expect(find.text('Agents'), findsNothing);
      expect(find.byType(DecoratedBox).hitTestable(), findsNothing);
    });

    testWidgets('a keyed row keeps its state when it moves', (tester) async {
      Widget build(List<String> names) => SizedBox(
        height: 300,
        child: SDGAListGroup.builder(
          itemCount: names.length,
          findItemIndexCallback: (key) {
            final i = names.indexOf((key as ValueKey<String>).value);
            return i < 0 ? null : i;
          },
          itemBuilder: (context, i) =>
              _Stateful(key: ValueKey(names[i]), name: names[i]),
        ),
      );
      await pump(tester, build(['A', 'B']));
      final State a = tester.state(find.byKey(const ValueKey('A')));
      await pump(tester, build(['C', 'B', 'A']));
      expect(tester.state(find.byKey(const ValueKey('A'))), same(a));
    });

    testWidgets('scrolls and picks in a sheet', (tester) async {
      await pumpSDGA(
        tester,
        const SizedBox.expand(),
        surfaceSize: const Size(390, 844),
      );
      String? picked;
      showSDGAModal<String>(
        context: scaffoldContext(tester),
        builder: (context, controller) => SingleChildScrollView(
          controller: controller,
          child: SDGAModal(
            title: const Text('Pick'),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 300),
              child: SDGAListGroup.builder(
                itemCount: 300,
                itemBuilder: (context, i) {
                  built.add(i);
                  return SDGAListTile(
                    title: Text('Agent $i'),
                    onTap: () => Navigator.pop(context, '$i'),
                  );
                },
              ),
            ),
          ),
        ),
      ).then((value) => picked = value);
      await tester.pumpAndSettle();
      expect(built.length, lessThan(30));
      final Rect before = tester.getRect(card());
      await tester.drag(find.text('Agent 3'), const Offset(0, -150));
      await tester.pumpAndSettle();
      expect(find.text('Agent 0').hitTestable(), findsNothing);
      expect(tester.getRect(card()), before);
      await tester.tap(find.text('Agent 5'));
      await tester.pumpAndSettle();
      expect(picked, '5');
    });
  });

  SDGAListTile row(int i, Set<int> built) {
    built.add(i);
    return SDGAListTile(
      title: Text('Agent $i'),
      subtitle: const Text('Team'),
      onTap: () {},
    );
  }

  group('SDGAListGroup.builder height', () {
    testWidgets('maxHeight limits it in a scrolling column', (tester) async {
      final built = <int>{};
      Widget build(int count) => SingleChildScrollView(
        child: Column(
          children: [
            SDGAListGroup.builder(
              title: const Text('Agents'),
              maxHeight: 300,
              itemCount: count,
              itemBuilder: (context, i) => row(i, built),
            ),
          ],
        ),
      );
      await pump(tester, build(500));
      expect(tester.getSize(find.byType(SDGAListGroup)).height, 300);
      expect(built.length, lessThan(20));
      await pump(tester, build(1));
      expect(tester.getSize(find.byType(SDGAListGroup)).height, lessThan(110));
    });

    Widget group({double? maxHeight, Widget? title, int count = 100}) =>
        SDGAListGroup.builder(
          title: title,
          maxHeight: maxHeight,
          itemCount: count,
          itemBuilder: (context, i) => SDGAListTile(title: Text('Agent $i')),
        );
    double cardHeight(WidgetTester tester) => tester
        .getSize(
          find
              .descendant(
                of: find.byType(SDGAListGroup),
                matching: find.byType(DecoratedBox),
              )
              .first,
        )
        .height;

    for (final (name, dialog) in [
      (
        'content dialog',
        (Widget child) =>
            SDGAContentDialog(title: const Text('Agents'), child: child)
                as Widget,
      ),
      (
        'wide content dialog',
        (Widget child) => SDGAContentDialog(
          title: const Text('Agents'),
          constrainWidth: false,
          child: child,
        ),
      ),
      ('alert dialog', (Widget child) => SDGAAlertDialog(content: child)),
      ('simple dialog', (Widget child) => SDGASimpleDialog(children: [child])),
      ('IntrinsicHeight', (Widget child) => IntrinsicHeight(child: child)),
    ]) {
      testWidgets('works in a $name', (tester) async {
        await pump(tester, dialog(group(maxHeight: 300)));
        expect(tester.takeException(), isNull);
        expect(cardHeight(tester), 300);
        expect(
          tester.getSize(find.byType(SDGAListGroup)).width,
          inInclusiveRange(250, 390),
        );
        expect(find.text('Agent 0').hitTestable(), findsOneWidget);
        await tester.drag(find.text('Agent 2'), const Offset(0, -400));
        await tester.pumpAndSettle();
        expect(find.text('Agent 9').hitTestable(), findsOneWidget);
      });
    }

    testWidgets('maxHeight also limits it in a parent of a fixed height', (
      tester,
    ) async {
      await pump(tester, SizedBox(height: 600, child: group(maxHeight: 300)));
      expect(cardHeight(tester), 300);
      expect(tester.getTopLeft(find.text('Agent 0')).dy, lessThan(20));
      await pump(tester, SizedBox(height: 200, child: group(maxHeight: 300)));
      expect(cardHeight(tester), 200);
    });

    testWidgets('keeps its place when a title or maxHeight is added', (
      tester,
    ) async {
      Widget build({double? maxHeight, Widget? title}) => SizedBox(
        height: 600,
        child: group(maxHeight: maxHeight, title: title),
      );
      await pump(tester, build());
      await tester.drag(find.text('Agent 5'), const Offset(0, -200));
      await tester.pumpAndSettle();
      double offset() => tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .pixels;
      final double before = offset();
      expect(before, greaterThan(100));
      await pump(tester, build(maxHeight: 300));
      expect(offset(), before);
      await pump(tester, build(maxHeight: 300, title: const Text('Agents')));
      expect(offset(), before);
    });

    testWidgets('rows keep their state when a title is added', (tester) async {
      for (final sliver in [false, true]) {
        Widget build(Widget? title) => sliver
            ? CustomScrollView(
                slivers: [
                  SDGAListGroup.sliver(
                    title: title,
                    itemCount: 1,
                    itemBuilder: (_, _) => const SDGATextField(),
                  ),
                ],
              )
            : SDGAListGroup(title: title, children: const [SDGATextField()]);
        await pump(tester, build(null));
        await tester.enterText(find.byType(EditableText), 'typed');
        await pump(tester, build(const Text('Group')));
        expect(find.text('Group'), findsOneWidget);
        expect(find.text('typed'), findsOneWidget);
      }
    });

    testWidgets('without a limit, the error says what to do', (tester) async {
      final errors = await collectFlutterErrors(
        () => pump(
          tester,
          SingleChildScrollView(
            child: SDGAListGroup.builder(
              itemCount: 3,
              itemBuilder: (context, i) => row(i, {}),
            ),
          ),
        ),
      );
      expect(
        errors.first.toString(),
        allOf(contains('maxHeight'), contains('SDGAListGroup.sliver')),
      );
    });
  });

  group('SDGAListGroup.sliver', () {
    testWidgets('builds only the rows near the screen and scrolls with the '
        'page', (tester) async {
      final built = <int>{};
      await pumpSDGA(
        tester,
        SDGAPageBody.slivers(
          slivers: [
            SDGAListGroup.sliver(
              title: const Text('Agents'),
              itemCount: 500,
              itemBuilder: (context, i) => row(i, built),
            ),
            const SliverToBoxAdapter(child: Text('After')),
          ],
        ),
        surfaceSize: const Size(390, 844),
      );
      expect(built.length, lessThan(30));
      final double top = tester.getTopLeft(find.text('Agents')).dy;
      await tester.drag(find.text('Agent 3'), const Offset(0, -50));
      await tester.pump();
      expect(tester.getTopLeft(find.text('Agents')).dy, lessThan(top));
      expect(built, isNot(contains(100)));
    });

    for (final direction in TextDirection.values) {
      testWidgets('looks like the normal group (${direction.name})', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          CustomScrollView(
            slivers: [
              SDGAListGroup.sliver(
                itemCount: 3,
                itemBuilder: (context, i) => row(i, {}),
              ),
              const SliverToBoxAdapter(child: Text('After')),
            ],
          ),
          textDirection: direction,
          surfaceSize: const Size(390, 844),
        );
        const round = Radius.circular(SDGANumbers.radiusLarge - 1);
        final tiles = find.byType(SDGAListTile);
        expect(
          [
            for (int i = 0; i < 3; i++)
              tileDecoration(tester, tiles.at(i)).borderRadius,
          ],
          const [
            BorderRadius.vertical(top: round),
            BorderRadius.zero,
            BorderRadius.vertical(bottom: round),
          ],
        );
        expect(find.byType(SDGADivider), findsNWidgets(2));
        expect(tester.getRect(tiles.first), const Rect.fromLTWH(1, 1, 388, 60));
        final Rect text = tester.getRect(find.text('Agent 0'));
        expect(
          direction == TextDirection.ltr ? text.left : 390 - text.right,
          17,
        );
        // Three rows, two dividers and the border.
        expect(tester.getRect(find.text('After')).top, 3 * 60 + 2 + 2);
        final decoration =
            tester
                    .widget<DecoratedSliver>(find.byType(DecoratedSliver))
                    .decoration
                as BoxDecoration;
        expect(decoration.color, colorsOf(tester).backgrounds.card);
        expect(decoration.border, isNotNull);
      });
    }

    testWidgets('empty shows nothing', (tester) async {
      await pumpSDGA(
        tester,
        CustomScrollView(
          slivers: [
            SDGAListGroup.sliver(
              title: const Text('Agents'),
              itemCount: 0,
              itemBuilder: (context, i) => row(i, {}),
            ),
          ],
        ),
      );
      expect(find.text('Agents'), findsNothing);
    });

    testWidgets('a keyed row keeps its state when it moves', (tester) async {
      Widget build(List<String> names) => CustomScrollView(
        slivers: [
          SDGAListGroup.sliver(
            itemCount: names.length,
            findItemIndexCallback: (key) {
              final i = names.indexOf((key as ValueKey<String>).value);
              return i < 0 ? null : i;
            },
            itemBuilder: (context, i) =>
                _Stateful(key: ValueKey(names[i]), name: names[i]),
          ),
        ],
      );
      await pumpSDGA(tester, build(['A', 'B']));
      final State a = tester.state(find.byKey(const ValueKey('A')));
      await pumpSDGA(tester, build(['C', 'B', 'A']));
      expect(tester.state(find.byKey(const ValueKey('A'))), same(a));
    });

    testWidgets('scrolls with a whole sheet', (tester) async {
      final built = <int>{};
      await pumpSDGA(
        tester,
        const SizedBox.expand(),
        surfaceSize: const Size(390, 844),
      );
      String? picked;
      showSDGAModal<String>(
        context: scaffoldContext(tester),
        builder: (context, controller) => CustomScrollView(
          controller: controller,
          slivers: [
            const SliverToBoxAdapter(
              child: SDGAModal(title: Text('Pick'), child: Text('Search')),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(SDGANumbers.spacingXL),
              sliver: SDGAListGroup.sliver(
                itemCount: 300,
                itemBuilder: (context, i) {
                  built.add(i);
                  return SDGAListTile(
                    title: Text('Agent $i'),
                    onTap: () => Navigator.pop(context, '$i'),
                  );
                },
              ),
            ),
          ],
        ),
      ).then((value) => picked = value);
      await tester.pumpAndSettle();
      expect(built.length, lessThan(40));
      await tester.drag(find.text('Agent 1'), const Offset(0, -700));
      await tester.pumpAndSettle();
      expect(find.text('Agent 0').hitTestable(), findsNothing);
      final Finder visible = find.textContaining('Agent ').hitTestable().first;
      final String name = tester.widget<Text>(visible).data!;
      await tester.tap(visible);
      await tester.pumpAndSettle();
      expect(name, 'Agent $picked');
    });
  });
}

class _Stateful extends StatefulWidget {
  const _Stateful({super.key, required this.name});

  final String name;

  @override
  State<_Stateful> createState() => _StatefulState();
}

class _StatefulState extends State<_Stateful> {
  @override
  Widget build(BuildContext context) => SDGAListTile(title: Text(widget.name));
}
