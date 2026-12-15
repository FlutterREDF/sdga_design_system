import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

class _CountingPosition extends ScrollPositionWithSingleContext {
  _CountingPosition(
      {required super.physics, required super.context, super.oldPosition});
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
  ScrollPosition createScrollPosition(ScrollPhysics physics,
          ScrollContext context, ScrollPosition? oldPosition) =>
      _CountingPosition(
          physics: physics, context: context, oldPosition: oldPosition);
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
  }, skip: 'REVIEW Navigation H1');

  testWidgets('SDGAMenu.builder with a tight width renders lazily',
      (tester) async {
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
          buildItems: (ctx, ctrl) =>
              [SDGAMenuItem(label: const Text('item'), onTap: () {})],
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
  }, skip: 'REVIEW Navigation M2');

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
          buildItems: (ctx, ctrl) =>
              [SDGAMenuItem(label: const Text('item'), onTap: () {})],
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
  }, skip: 'REVIEW Navigation M2');

  testWidgets('Navigation H2: SDGAMenu removes its scroll listener on dispose',
      (tester) async {
    final sc = _CountingController();
    addTearDown(sc.dispose);
    final show = ValueNotifier(false);
    await pumpSDGA(
      tester,
      ValueListenableBuilder<bool>(
        valueListenable: show,
        builder: (c, v, _) => ListView(controller: sc, children: [
          if (v)
            for (var i = 0; i < 5; i++)
              SDGAMenu(
                buildItems: (c, _) => const [],
                builder: (c, _, _) => const SizedBox(height: 40),
              ),
          const SizedBox(height: 2000),
        ]),
      ),
    );
    final base = (sc.position as _CountingPosition).count;
    show.value = true;
    await tester.pump();
    expect((sc.position as _CountingPosition).count, greaterThan(base));
    show.value = false;
    await tester.pump();
    expect((sc.position as _CountingPosition).count, base);
  });

  testWidgets('SDGAMenu positions under the anchor and survives disposal + scroll',
      (tester) async {
    final controller = SDGAMenuController();
    final sc = ScrollController();
    addTearDown(sc.dispose);
    final show = ValueNotifier(true);
    await pumpSDGA(
      tester,
      ValueListenableBuilder<bool>(
        valueListenable: show,
        builder: (c, v, _) => ListView(controller: sc, children: [
          const SizedBox(height: 100),
          if (v)
            Align(
              alignment: Alignment.topLeft,
              child: SDGAMenu(
                controller: controller,
                buildItems: (c, ctl) =>
                    [SDGAMenuItem(label: const Text('Item'), onTap: () {})],
                builder: _anchor,
              ),
            ),
          const SizedBox(height: 2000),
        ]),
      ),
    );
    controller.open();
    await tester.pumpAndSettle();
    expect(find.text('Item'), findsOneWidget);
    final anchor = tester.getRect(find.byKey(_anchorKey));
    expect(tester.getTopLeft(find.text('Item')).dy, greaterThan(anchor.bottom));
    controller.close();
    await tester.pumpAndSettle();
    show.value = false;
    await tester.pumpAndSettle();
    sc.jumpTo(50);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('SDGAMenuController.close on an unattached controller is a no-op',
      (tester) async {
    SDGAMenuController().close();
  });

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
              SDGAMenuItem(label: Text('I$i'), onTap: () {})
          ],
          builder: _anchor,
        ),
      ),
      surfaceSize: const Size(800, 600),
      mediaQuery: (m) => m.copyWith(viewInsets: const EdgeInsets.only(bottom: 300)),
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
                    buildItems: (c, ctl) =>
                        [SDGAMenuItem(label: const Text('Item'), onTap: () {})],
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
  }, skip: 'REVIEW Navigation L2');
}
