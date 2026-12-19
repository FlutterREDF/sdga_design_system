import 'dart:ui' show SemanticsRole, Tristate;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

class _CountingPosition extends ScrollPositionWithSingleContext {
  _CountingPosition({
    required super.physics,
    required super.context,
    super.oldPosition,
  });
  int count = 0;
  @override
  void addListener(VoidCallback listener) {
    count++;
    super.addListener(listener);
  }

  @override
  void removeListener(VoidCallback listener) {
    count--;
    super.removeListener(listener);
  }
}

class _CountingController extends ScrollController {
  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _CountingPosition(
    physics: physics,
    context: context,
    oldPosition: oldPosition,
  );
}

const _anchorKey = Key('anchor');

Widget _anchor(BuildContext c, SDGAMenuController ctl, Widget? child) =>
    const SizedBox(key: _anchorKey, width: 40, height: 40);

void main() {
  reviewTestWidgets(
    'Navigation H1: SDGAMenu.builder opens with the default constraints',
    (tester) async {
      final c = SDGAMenuController();
      await pumpSDGA(
        tester,
        Center(
          child: SDGAMenu.builder(
            controller: c,
            itemCount: 3,
            itemBuilder: (ctx, i) =>
                SDGAMenuItem(label: Text('i$i'), onTap: () {}),
            child: const SizedBox(width: 40, height: 40),
          ),
        ),
      );
      c.open();
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('i0'), findsOneWidget);
    },
  );

  testWidgets('SDGAMenu.builder with a tight width renders lazily', (
    tester,
  ) async {
    final c = SDGAMenuController();
    await pumpSDGA(
      tester,
      Center(
        child: SDGAMenu.builder(
          controller: c,
          constraints: const BoxConstraints.tightFor(width: 280)
              .copyWith(maxHeight: 320),
          itemCount: 50,
          itemBuilder: (ctx, i) =>
              SDGAMenuItem(label: Text('i$i'), onTap: () {}),
          child: const SizedBox(width: 40, height: 40),
        ),
      ),
    );
    c.open();
    await tester.pump();
    expect(find.text('i0'), findsOneWidget);
    expect(find.text('i49'), findsNothing);
  });

  reviewTestWidgets(
    'Navigation M2: SDGAMenu bottomStart in RTL opens under the anchor, growing to the left',
    (tester) async {
      final c = SDGAMenuController();
      await pumpSDGA(
        tester,
        Align(
          alignment: const Alignment(0.0, -0.8),
          child: SDGAMenu(
            controller: c,
            alignment: AlignmentDirectional.bottomStart,
            buildItems: (ctx, ctrl) => [
              SDGAMenuItem(label: const Text('item'), onTap: () {}),
            ],
            builder: _anchor,
          ),
        ),
        textDirection: TextDirection.rtl,
      );
      c.open();
      await tester.pumpAndSettle();
      final anchor = tester.getRect(find.byKey(_anchorKey));
      final item = tester.getRect(find.text('item'));
      // The menu's start (right) edge is at the anchor's start (right) edge.
      expect(item.right, lessThanOrEqualTo(anchor.right));
      expect(item.top, greaterThanOrEqualTo(anchor.bottom));
    },
  );

  reviewTestWidgets(
    'Navigation M2: SDGAMenu default alignment in RTL grows toward the start (left)',
    (tester) async {
      final c = SDGAMenuController();
      await pumpSDGA(
        tester,
        Align(
          alignment: const Alignment(0.0, -0.8),
          child: SDGAMenu(
            controller: c,
            buildItems: (ctx, ctrl) => [
              SDGAMenuItem(label: const Text('item'), onTap: () {}),
            ],
            builder: _anchor,
          ),
        ),
        textDirection: TextDirection.rtl,
      );
      c.open();
      await tester.pumpAndSettle();
      final anchor = tester.getRect(find.byKey(_anchorKey));
      final item = tester.getRect(find.text('item'));
      expect(item.right, lessThanOrEqualTo(anchor.right));
      expect(item.left, lessThan(anchor.left));
    },
  );

  testWidgets(
    'Navigation H2: SDGAMenu removes its scroll listener on dispose',
    (tester) async {
      final sc = _CountingController();
      addTearDown(sc.dispose);
      final show = ValueNotifier(false);
      await pumpSDGA(
        tester,
        ValueListenableBuilder<bool>(
          valueListenable: show,
          builder: (c, v, _) => ListView(
            controller: sc,
            children: [
              if (v)
                for (var i = 0; i < 5; i++)
                  SDGAMenu(
                    buildItems: (c, _) => const [],
                    builder: (c, _, _) => const SizedBox(height: 40),
                  ),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      );
      final base = (sc.position as _CountingPosition).count;
      show.value = true;
      await tester.pump();
      expect((sc.position as _CountingPosition).count, greaterThan(base));
      show.value = false;
      await tester.pump();
      expect((sc.position as _CountingPosition).count, base);
    },
  );

  testWidgets(
    'SDGAMenu positions under the anchor and survives disposal + scroll',
    (tester) async {
      final controller = SDGAMenuController();
      final sc = ScrollController();
      addTearDown(sc.dispose);
      final show = ValueNotifier(true);
      await pumpSDGA(
        tester,
        ValueListenableBuilder<bool>(
          valueListenable: show,
          builder: (c, v, _) => ListView(
            controller: sc,
            children: [
              const SizedBox(height: 100),
              if (v)
                Align(
                  alignment: Alignment.topLeft,
                  child: SDGAMenu(
                    controller: controller,
                    buildItems: (c, ctl) => [
                      SDGAMenuItem(label: const Text('Item'), onTap: () {}),
                    ],
                    builder: _anchor,
                  ),
                ),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      );
      controller.open();
      await tester.pumpAndSettle();
      expect(find.text('Item'), findsOneWidget);
      final anchor = tester.getRect(find.byKey(_anchorKey));
      expect(
        tester.getTopLeft(find.text('Item')).dy,
        greaterThan(anchor.bottom),
      );
      controller.close();
      await tester.pumpAndSettle();
      show.value = false;
      await tester.pumpAndSettle();
      sc.jumpTo(50);
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'SDGAMenuController.close on an unattached controller is a no-op',
    (tester) async {
      SDGAMenuController().close();
    },
  );

  testWidgets('SDGAMenu avoids the keyboard inset', (tester) async {
    final controller = SDGAMenuController();
    await pumpSDGA(
      tester,
      Align(
        alignment: const Alignment(-1, 0.3),
        child: SDGAMenu(
          controller: controller,
          buildItems: (c, ctl) => [
            for (var i = 0; i < 3; i++)
              SDGAMenuItem(label: Text('I$i'), onTap: () {}),
          ],
          builder: _anchor,
        ),
      ),
      surfaceSize: const Size(800, 600),
      mediaQuery: (m) =>
          m.copyWith(viewInsets: const EdgeInsets.only(bottom: 300)),
    );
    controller.open();
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('I2')).bottom, lessThanOrEqualTo(300));
  });

  testWidgets('SDGAMenu avoids the keyboard inset from a Scaffold body', (
    tester,
  ) async {
    final controller = SDGAMenuController();
    await pumpSDGA(
      tester,
      Scaffold(
        body: Align(
          alignment: const Alignment(-1, 0.3),
          child: SDGAMenu(
            controller: controller,
            buildItems: (c, ctl) => [
              for (var i = 0; i < 3; i++)
                SDGAMenuItem(label: Text('I$i'), onTap: () {}),
            ],
            builder: _anchor,
          ),
        ),
      ),
      surfaceSize: const Size(800, 600),
      mediaQuery: (m) =>
          m.copyWith(viewInsets: const EdgeInsets.only(bottom: 300)),
    );
    controller.open();
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('I2')).bottom, lessThanOrEqualTo(300));
  });

  reviewTestWidgets(
    'Navigation L2: open SDGAMenu removed during a resize does not setState after dispose',
    (tester) async {
      final controller = SDGAMenuController();
      final show = ValueNotifier(true);
      setSurfaceSize(tester, const Size(800, 600));
      await pumpSDGA(
        tester,
        LayoutBuilder(
          builder: (context, constraints) => ValueListenableBuilder<bool>(
            valueListenable: show,
            builder: (c, v, _) => v && constraints.maxWidth > 500
                ? Center(
                    child: SDGAMenu(
                      controller: controller,
                      buildItems: (c, ctl) => [
                        SDGAMenuItem(label: const Text('Item'), onTap: () {}),
                      ],
                      builder: _anchor,
                    ),
                  )
                : const SizedBox(),
          ),
        ),
      );
      controller.open();
      await tester.pumpAndSettle();
      expect(find.text('Item'), findsOneWidget);
      // A responsive layout drops the menu in the same frame as the resize.
      tester.view.physicalSize = const Size(400, 600);
      await tester.pump();
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );

  group('SDGAMenuItem semantics', () {
    SemanticsData dataOf(WidgetTester tester, String label) =>
        tester.getSemantics(find.text(label)).getSemanticsData();

    for (final lazy in [false, true]) {
      testWidgets(
        'items in a menu are menu items with enabled and selected state'
        '${lazy ? ' (builder)' : ''}',
        (tester) async {
          final handle = tester.ensureSemantics();
          final controller = SDGAMenuController();
          final items = <Widget>[
            const SDGAMenuItem.groupTitle(Text('Group')),
            SDGAMenuItem(label: const Text('Copy'), onTap: () {}),
            SDGAMenuItem(
              label: const Text('Bold'),
              selected: true,
              onTap: () {},
            ),
            const SDGAMenuItem.divider(),
            const SDGAMenuItem(label: Text('Paste')),
          ];
          await pumpSDGA(
            tester,
            Center(
              child: lazy
                  ? SDGAMenu.builder(
                      controller: controller,
                      itemCount: items.length,
                      itemBuilder: (c, i) => items[i],
                      builder: _anchor,
                    )
                  : SDGAMenu(
                      controller: controller,
                      buildItems: (c, ctl) => items,
                      builder: _anchor,
                    ),
            ),
          );
          controller.open();
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          final copy = dataOf(tester, 'Copy');
          expect(copy.role, SemanticsRole.menuItem);
          expect(copy.label, 'Copy');
          expect(copy.flagsCollection.isButton, isTrue);
          expect(copy.flagsCollection.isEnabled, Tristate.isTrue);
          expect(copy.flagsCollection.isSelected, Tristate.none);
          expect(copy.hasAction(SemanticsAction.tap), isTrue);

          expect(
            dataOf(tester, 'Bold').flagsCollection.isSelected,
            Tristate.isTrue,
          );

          final paste = dataOf(tester, 'Paste');
          expect(paste.role, SemanticsRole.menuItem);
          expect(paste.flagsCollection.isEnabled, Tristate.isFalse);
          expect(paste.hasAction(SemanticsAction.tap), isFalse);

          expect(dataOf(tester, 'Group').role, SemanticsRole.none);
          expect(
            allSemanticsNodes(tester)
                .where((n) => n.getSemanticsData().role == SemanticsRole.menu),
            hasLength(1),
          );

          // Activating the semantics node runs onTap.
          var tapped = 0;
          await pumpSDGA(
            tester,
            Center(
              child: SDGAMenu(
                controller: controller,
                buildItems: (c, ctl) => [
                  SDGAMenuItem(
                    label: const Text('Copy'),
                    onTap: () => tapped++,
                  ),
                ],
                builder: _anchor,
              ),
            ),
          );
          controller.open();
          await tester.pumpAndSettle();
          tester.semantics.tap(find.semantics.byLabel('Copy'));
          expect(tapped, 1);
          handle.dispose();
        },
      );
    }

    testWidgets('an item outside a menu has no menu item role', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SDGAMenuItem(label: const Text('Alone'), onTap: () {}),
      );
      expect(tester.takeException(), isNull);
      final data = dataOf(tester, 'Alone');
      expect(data.role, SemanticsRole.none);
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.flagsCollection.isEnabled, Tristate.isTrue);
      handle.dispose();
    });
  });

  group('material_ui 1.14.0 ports', () {
    testWidgets('semanticLabel names the open menu', (tester) async {
      final handle = tester.ensureSemantics();
      final controller = SDGAMenuController();
      await pumpSDGA(
        tester,
        Center(
          child: SDGAMenu(
            controller: controller,
            semanticLabel: 'File actions',
            buildItems: (c, ctl) => [
              SDGAMenuItem(label: const Text('Copy'), onTap: () {}),
            ],
            builder: _anchor,
          ),
        ),
      );
      controller.open();
      await tester.pumpAndSettle();
      final SemanticsNode menu = tester.getSemantics(
        find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.role == SemanticsRole.menu,
        ),
      );
      expect(menu.label, 'File actions');
      expect(menu.role, SemanticsRole.menu);
      handle.dispose();
    });

    testWidgets('Escape closes a menu opened by a tap and focus returns', (
      tester,
    ) async {
      final outside = FocusNode();
      addTearDown(outside.dispose);
      await pumpSDGA(
        tester,
        Column(
          children: [
            Focus(focusNode: outside, child: const SizedBox(height: 20)),
            SDGAMenu(
              buildItems: (c, ctl) => [
                SDGAMenuItem(label: const Text('Copy'), onTap: () {}),
              ],
              builder: (c, ctl, _) => GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: ctl.open,
                child: const SizedBox(key: _anchorKey, width: 40, height: 40),
              ),
            ),
          ],
        ),
      );
      outside.requestFocus();
      await tester.pump();

      await tester.tap(find.byKey(_anchorKey));
      await tester.pumpAndSettle();
      expect(find.text('Copy'), findsOneWidget);
      expect(outside.hasPrimaryFocus, isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Copy'), findsNothing);
      expect(outside.hasPrimaryFocus, isTrue);
    });

    testWidgets('arrow down reaches the items of a menu opened by a tap', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        Center(
          child: SDGAMenu(
            buildItems: (c, ctl) => [
              SDGAMenuItem(label: const Text('Copy'), onTap: () {}),
              SDGAMenuItem(label: const Text('Paste'), onTap: () {}),
            ],
            builder: (c, ctl, _) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: ctl.open,
              child: const SizedBox(key: _anchorKey, width: 40, height: 40),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(_anchorKey));
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      final BuildContext? focused = FocusManager.instance.primaryFocus?.context;
      expect(focused, isNotNull);
      expect(
        find.ancestor(
          of: find.byWidgetPredicate((w) => identical(w, focused!.widget)),
          matching: find.byType(SDGAMenuItem),
        ),
        findsOneWidget,
      );
    });

    testWidgets('does not steal focus from a focused anchor', (tester) async {
      final button = FocusNode();
      addTearDown(button.dispose);
      final controller = SDGAMenuController();
      await pumpSDGA(
        tester,
        Center(
          child: SDGAMenu(
            controller: controller,
            buildItems: (c, ctl) => [
              SDGAMenuItem(label: const Text('Copy'), onTap: () {}),
            ],
            builder: (c, ctl, _) => Focus(
              focusNode: button,
              child: const SizedBox(width: 40, height: 40),
            ),
          ),
        ),
      );
      button.requestFocus();
      await tester.pump();
      controller.open();
      await tester.pumpAndSettle();
      expect(button.hasPrimaryFocus, isTrue);
    });

    testWidgets('the scrollbar ignores the safe-area padding', (tester) async {
      await pumpSDGA(
        tester,
        mediaQuery: (mq) => mq.copyWith(
          padding: const EdgeInsets.fromLTRB(30, 20, 30, 20),
          viewPadding: const EdgeInsets.fromLTRB(30, 20, 30, 20),
        ),
        Center(
          child: SDGAMenu(
            buildItems: (c, ctl) => [
              for (var i = 0; i < 3; i++)
                SDGAMenuItem(label: Text('i$i'), onTap: () {}),
            ],
            builder: (c, ctl, _) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: ctl.open,
              child: const SizedBox(key: _anchorKey, width: 40, height: 40),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(_anchorKey));
      await tester.pumpAndSettle();
      final BuildContext scrollbar = tester.element(find.byType(Scrollbar));
      expect(MediaQuery.paddingOf(scrollbar), EdgeInsets.zero);
      // The items get the ambient padding back, less the top and bottom
      // that the menu's position already accounts for.
      final MediaQuery restored = tester.widget<MediaQuery>(
        find
            .descendant(
              of: find.byType(Scrollbar),
              matching: find.byType(MediaQuery),
            )
            .first,
      );
      expect(restored.data.padding, const EdgeInsets.symmetric(horizontal: 30));
    });
  });
}
