import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

const _phone = Size(390, 844);
const _desktop = Size(1280, 800);

const _content = Key('content');

Widget _screen({
  double contentHeight = 200,
  List<Widget> actions = const <Widget>[],
  Widget? actionsHeader,
  double maxWidth = SDGAPageBody.formWidth,
  CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.stretch,
  bool appBar = true,
}) => SDGAScaffold(
  appBar: appBar ? SDGAAppBar(title: const Text('Title')) : null,
  body: SDGAPageBody(
    actions: actions,
    actionsHeader: actionsHeader,
    maxWidth: maxWidth,
    crossAxisAlignment: crossAxisAlignment,
    children: [
      SizedBox(key: _content, height: contentHeight),
      if (crossAxisAlignment != CrossAxisAlignment.stretch)
        const SizedBox(key: Key('narrow'), width: 100, height: 10),
    ],
  ),
);

List<Widget> _actions() => [
  SDGAButton(
    style: SDGAButtonStyle.secondaryOutline,
    onPressed: () {},
    child: const Text('Back'),
  ),
  SDGAButton(onPressed: () {}, child: const Text('Next')),
];

Rect _button(WidgetTester tester, String label) => tester.getRect(
  find.ancestor(of: find.text(label), matching: find.byType(SDGAButton)),
);

void main() {
  group('SDGAPageBody', () {
    testWidgets('has 16 side padding and 24 on top on a phone', (tester) async {
      await pumpSDGA(tester, _screen(), scaffold: false, surfaceSize: _phone);
      final Rect content = tester.getRect(find.byKey(_content));
      final double bodyTop = tester.getTopLeft(find.byType(SDGAPageBody)).dy;
      expect(content.left, 16);
      expect(content.right, _phone.width - 16);
      expect(content.top, bodyTop + 24);
    });

    testWidgets('centers the content at most maxWidth wide on a desktop', (
      tester,
    ) async {
      for (final (double maxWidth, double expected) in [
        (SDGAPageBody.compactWidth, 480),
        (SDGAPageBody.formWidth, 720),
        // 1280 minus the 32 side padding on each side.
        (SDGAPageBody.wideWidth, 1216),
      ]) {
        await pumpSDGA(
          tester,
          _screen(maxWidth: maxWidth),
          scaffold: false,
          surfaceSize: _desktop,
        );
        final Rect content = tester.getRect(find.byKey(_content));
        expect(content.width, expected, reason: 'maxWidth $maxWidth');
        expect(content.center.dx, _desktop.width / 2);
      }
    });

    testWidgets('keeps narrow children at the start edge of the content', (
      tester,
    ) async {
      for (final dir in TextDirection.values) {
        await pumpSDGA(
          tester,
          _screen(crossAxisAlignment: CrossAxisAlignment.start),
          scaffold: false,
          surfaceSize: _desktop,
          textDirection: dir,
        );
        final Rect narrow = tester.getRect(find.byKey(const Key('narrow')));
        const double left = (1280 - 720) / 2;
        if (dir == TextDirection.ltr) {
          expect(narrow.left, left);
        } else {
          expect(narrow.right, 1280 - left);
        }
      }
    });

    testWidgets('ends 24 below the content without actions', (tester) async {
      await pumpSDGA(
        tester,
        _screen(contentHeight: 2000),
        scaffold: false,
        surfaceSize: _phone,
      );
      await tester.drag(find.byType(SDGAPageBody), const Offset(0, -5000));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byKey(_content)).bottom, _phone.height - 24);
    });

    testWidgets('clears the status bar and home indicator without bars', (
      tester,
    ) async {
      const padding = EdgeInsets.only(top: 47, bottom: 34);
      await pumpSDGA(
        tester,
        _screen(contentHeight: 2000, appBar: false),
        scaffold: false,
        surfaceSize: _phone,
        mediaQuery: (data) => data.copyWith(padding: padding),
      );
      expect(tester.getRect(find.byKey(_content)).top, 47 + 24);
      await tester.drag(find.byType(SDGAPageBody), const Offset(0, -5000));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byKey(_content)).bottom,
        _phone.height - 34 - 24,
      );
    });

    testWidgets('puts the actions at the bottom of a phone screen', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _screen(actions: _actions()),
        scaffold: false,
        surfaceSize: _phone,
      );
      final Rect next = _button(tester, 'Next');
      expect(next.bottom, _phone.height - 16);
      expect(_button(tester, 'Back').left, 16);
      expect(next.right, _phone.width - 16);
    });

    testWidgets('puts the actions under the content from 600, as wide', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _screen(actions: _actions(), maxWidth: SDGAPageBody.compactWidth),
        scaffold: false,
        surfaceSize: _desktop,
      );
      final Rect content = tester.getRect(find.byKey(_content));
      final Rect back = _button(tester, 'Back');
      final Rect next = _button(tester, 'Next');
      expect(back.top, content.bottom + 24);
      expect(back.left, content.left);
      expect(next.right, content.right);
    });

    testWidgets('puts actionsHeader right above the actions', (tester) async {
      for (final Size size in [_phone, _desktop]) {
        await pumpSDGA(
          tester,
          _screen(
            actions: _actions(),
            actionsHeader: SDGACheckboxFormField(labelText: 'I agree'),
          ),
          scaffold: false,
          surfaceSize: size,
        );
        final Rect header = tester.getRect(find.byType(SDGACheckboxFormField));
        final Rect next = _button(tester, 'Next');
        expect(header.bottom, lessThan(next.top), reason: '$size');
        expect(
          next.top - header.bottom,
          lessThanOrEqualTo(24),
          reason: '$size',
        );
        if (size == _phone) expect(next.bottom, _phone.height - 16);
      }
    });

    testWidgets('ignores actionsHeader without actions', (tester) async {
      await pumpSDGA(
        tester,
        _screen(actionsHeader: const Text('Header')),
        scaffold: false,
        surfaceSize: _phone,
      );
      expect(find.text('Header'), findsNothing);
    });

    testWidgets('scrolls the actions after long content', (tester) async {
      await pumpSDGA(
        tester,
        _screen(actions: _actions(), contentHeight: 2000),
        scaffold: false,
        surfaceSize: _phone,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Next').hitTestable(), findsNothing);
      await tester.drag(find.byType(SDGAPageBody), const Offset(0, -5000));
      await tester.pumpAndSettle();
      final Rect content = tester.getRect(find.byKey(_content));
      expect(_button(tester, 'Next').top, content.bottom + 24);
      expect(_button(tester, 'Next').bottom, _phone.height - 16);
    });

    testWidgets('rides above the keyboard', (tester) async {
      await pumpSDGA(
        tester,
        _screen(actions: _actions()),
        scaffold: false,
        surfaceSize: _phone,
        mediaQuery: (data) =>
            data.copyWith(viewInsets: const EdgeInsets.only(bottom: 300)),
      );
      expect(_button(tester, 'Next').bottom, _phone.height - 300 - 16);
    });

    testWidgets('horizontalPadding is 16 below 600 wide and 32 from 600', (
      tester,
    ) async {
      for (final (Size size, double expected) in [
        (const Size(599, 800), 16.0),
        (const Size(600, 800), 32.0),
      ]) {
        late double padding;
        await pumpSDGA(
          tester,
          Builder(
            builder: (context) {
              padding = SDGAPageBody.horizontalPadding(context);
              return const SizedBox();
            },
          ),
          surfaceSize: size,
        );
        expect(padding, expected, reason: '$size');
      }
    });

    testWidgets('builds in every theme and direction at large text', (
      tester,
    ) async {
      for (final config in SDGATestConfig.all) {
        await pumpSDGA(
          tester,
          SDGAScaffold(
            appBar: SDGAAppBar(title: const Text('Title')),
            body: SDGAPageBody(
              maxWidth: SDGAPageBody.compactWidth,
              actions: _actions(),
              children: const [
                SDGAPageHeading(
                  title: Text('A heading long enough to wrap'),
                  description: Text('A description below it'),
                ),
              ],
            ),
          ),
          scaffold: false,
          surfaceSize: _phone,
          brightness: config.brightness,
          textDirection: config.textDirection,
          mediaQuery: (data) =>
              data.copyWith(textScaler: const TextScaler.linear(2)),
        );
        expect(tester.takeException(), isNull, reason: '$config');
      }
    });
  });

  group('SDGAPageBody padding', () {
    testWidgets('changes the top and keeps the DGA sides', (tester) async {
      await pumpSDGA(
        tester,
        SDGAScaffold(
          appBar: SDGAAppBar(title: const Text('Title')),
          body: Builder(
            builder: (context) => SDGAPageBody(
              padding: SDGAPageBody.defaultPadding(context).copyWith(top: 0),
              children: const [SizedBox(key: _content, height: 200)],
            ),
          ),
        ),
        scaffold: false,
        surfaceSize: _phone,
      );
      final Rect content = tester.getRect(find.byKey(_content));
      expect(content.top, tester.getTopLeft(find.byType(SDGAPageBody)).dy);
      expect(content.left, 16);
      expect(content.right, _phone.width - 16);
    });

    testWidgets('is directional and moves the actions with the sides', (
      tester,
    ) async {
      for (final dir in TextDirection.values) {
        await pumpSDGA(
          tester,
          SDGAScaffold(
            appBar: SDGAAppBar(title: const Text('Title')),
            body: SDGAPageBody(
              padding: const EdgeInsetsDirectional.only(start: 40),
              actions: _actions(),
              children: const [SizedBox(key: _content, height: 200)],
            ),
          ),
          scaffold: false,
          surfaceSize: _phone,
          textDirection: dir,
        );
        final Rect content = tester.getRect(find.byKey(_content));
        final bool ltr = dir == TextDirection.ltr;
        expect(content.left, ltr ? 40 : 0, reason: '$dir');
        expect(content.right, ltr ? _phone.width : _phone.width - 40);
        final Rect back = _button(tester, 'Back');
        final Rect next = _button(tester, 'Next');
        expect(ltr ? back.left : back.right, ltr ? 40 : _phone.width - 40);
        expect(ltr ? next.right : next.left, ltr ? _phone.width : 0);
        // The actions keep their own 16 below.
        expect(next.bottom, _phone.height - 16);
      }
    });
  });

  group('SDGAPageBody header', () {
    const header = Key('header');

    Widget headerScreen({
      List<Widget> actions = const <Widget>[],
      bool appBar = true,
      double contentHeight = 2000,
    }) => SDGAScaffold(
      appBar: appBar ? SDGAAppBar(title: const Text('Title')) : null,
      body: SDGAPageBody(
        maxWidth: SDGAPageBody.compactWidth,
        header: GestureDetector(
          key: header,
          behavior: HitTestBehavior.opaque,
          onTap: () {},
          child: const SizedBox(height: 40),
        ),
        actions: actions,
        children: [SizedBox(key: _content, height: contentHeight)],
      ),
    );

    testWidgets('stays put above the content, 24 apart', (tester) async {
      await pumpSDGA(
        tester,
        headerScreen(),
        scaffold: false,
        surfaceSize: _phone,
      );
      final double bodyTop = tester.getTopLeft(find.byType(SDGAPageBody)).dy;
      final Rect before = tester.getRect(find.byKey(header));
      expect(before.top, bodyTop + 24);
      expect(before.left, 16);
      expect(before.right, _phone.width - 16);
      expect(tester.getRect(find.byKey(_content)).top, before.bottom + 24);

      await tester.drag(find.byType(Scrollable), const Offset(0, -300));
      await tester.pump();
      expect(tester.getRect(find.byKey(header)), before);
      expect(tester.getRect(find.byKey(_content)).top, lessThan(before.bottom));
      // The content is clipped below the header, so it can't cover it.
      expect(find.byKey(header).hitTestable(), findsOneWidget);
    });

    testWidgets('is centered at the content width on a desktop', (
      tester,
    ) async {
      for (final dir in TextDirection.values) {
        await pumpSDGA(
          tester,
          headerScreen(),
          scaffold: false,
          surfaceSize: _desktop,
          textDirection: dir,
        );
        final Rect rect = tester.getRect(find.byKey(header));
        expect(rect.width, 480, reason: '$dir');
        expect(rect.center.dx, _desktop.width / 2);
        expect(rect.width, tester.getRect(find.byKey(_content)).width);
      }
    });

    testWidgets('clears the status bar without an app bar', (tester) async {
      await pumpSDGA(
        tester,
        headerScreen(appBar: false),
        scaffold: false,
        surfaceSize: _phone,
        mediaQuery: (data) =>
            data.copyWith(padding: const EdgeInsets.only(top: 47, bottom: 34)),
      );
      final Rect rect = tester.getRect(find.byKey(header));
      expect(rect.top, 47 + 24);
      expect(tester.getRect(find.byKey(_content)).top, rect.bottom + 24);
      await tester.drag(find.byType(Scrollable), const Offset(0, -5000));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byKey(_content)).bottom,
        _phone.height - 34 - 24,
      );
    });

    testWidgets('keeps the actions working above the keyboard', (tester) async {
      var pressed = 0;
      await pumpSDGA(
        tester,
        headerScreen(
          contentHeight: 100,
          actions: [
            SDGAButton(onPressed: () => pressed++, child: const Text('Next')),
          ],
        ),
        scaffold: false,
        surfaceSize: _phone,
        mediaQuery: (data) =>
            data.copyWith(viewInsets: const EdgeInsets.only(bottom: 300)),
      );
      expect(_button(tester, 'Next').bottom, _phone.height - 300 - 16);
      expect(tester.getRect(find.byKey(header)).top, greaterThan(0));
      await tester.tap(find.text('Next'));
      expect(pressed, 1);
    });
  });

  group('SDGAPageBody.builder', () {
    Widget listScreen({
      int itemCount = 1000,
      Set<int>? built,
      bool separated = false,
      double maxWidth = SDGAPageBody.wideWidth,
      bool appBar = true,
      Widget? header,
    }) => SDGAScaffold(
      appBar: appBar ? SDGAAppBar(title: const Text('Title')) : null,
      body: SDGAPageBody.builder(
        maxWidth: maxWidth,
        header: header,
        itemCount: itemCount,
        itemBuilder: (context, index) {
          built?.add(index);
          return SizedBox(key: ValueKey(index), height: 50);
        },
        separatorBuilder: separated
            ? (context, index) => const SizedBox(height: 12)
            : null,
      ),
    );

    testWidgets('builds the rows lazily', (tester) async {
      final built = <int>{};
      await pumpSDGA(
        tester,
        listScreen(built: built),
        scaffold: false,
        surfaceSize: _phone,
      );
      expect(built.length, lessThan(30));
      expect(find.byKey(const ValueKey(999)), findsNothing);
    });

    testWidgets('pads and centers the rows like the default body', (
      tester,
    ) async {
      for (final dir in TextDirection.values) {
        for (final (Size size, double left, double width) in [
          (_phone, 16, 390 - 32),
          (_desktop, (1280 - 720) / 2, 720),
        ]) {
          await pumpSDGA(
            tester,
            listScreen(maxWidth: SDGAPageBody.formWidth),
            scaffold: false,
            surfaceSize: size,
            textDirection: dir,
          );
          final Rect row = tester.getRect(find.byKey(const ValueKey(0)));
          final double bodyTop = tester
              .getTopLeft(find.byType(SDGAPageBody))
              .dy;
          expect(row.left, left, reason: '$dir $size');
          expect(row.width, width, reason: '$dir $size');
          expect(row.top, bodyTop + 24);
        }
      }
    });

    testWidgets('puts the separators between the rows', (tester) async {
      await pumpSDGA(
        tester,
        listScreen(separated: true),
        scaffold: false,
        surfaceSize: _phone,
      );
      expect(
        tester.getRect(find.byKey(const ValueKey(1))).top,
        tester.getRect(find.byKey(const ValueKey(0))).bottom + 12,
      );
    });

    testWidgets('ends 24 above the home indicator', (tester) async {
      await pumpSDGA(
        tester,
        listScreen(itemCount: 40, appBar: false),
        scaffold: false,
        surfaceSize: _phone,
        mediaQuery: (data) =>
            data.copyWith(padding: const EdgeInsets.only(top: 47, bottom: 34)),
      );
      expect(tester.getRect(find.byKey(const ValueKey(0))).top, 47 + 24);
      await tester.drag(find.byType(SDGAPageBody), const Offset(0, -5000));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byKey(const ValueKey(39))).bottom,
        _phone.height - 34 - 24,
      );
    });

    testWidgets('scrolls under a pinned header', (tester) async {
      const header = Key('header');
      await pumpSDGA(
        tester,
        listScreen(header: const SizedBox(key: header, height: 40)),
        scaffold: false,
        surfaceSize: _phone,
      );
      final Rect before = tester.getRect(find.byKey(header));
      expect(
        tester.getRect(find.byKey(const ValueKey(0))).top,
        before.bottom + 24,
      );
      await tester.drag(find.byType(Scrollable), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byKey(header)), before);
      expect(find.byKey(const ValueKey(0)), findsNothing);
    });

    testWidgets('tells screen readers the row count and scrolls', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        listScreen(itemCount: 100),
        scaffold: false,
        surfaceSize: _phone,
      );
      final SemanticsNode node = find.semantics
          .byAction(SemanticsAction.scrollUp)
          .evaluate()
          .single;
      final SemanticsData data = node.getSemanticsData();
      expect(data.scrollChildCount, 100);
      expect(data.scrollIndex, 0);
      expect(data.hasAction(SemanticsAction.scrollUp), isTrue);

      tester.binding.pipelineOwner.semanticsOwner!.performAction(
        node.id,
        SemanticsAction.scrollUp,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey(0)), findsNothing);
      handle.dispose();
    });

    testWidgets('builds in every theme and direction at large text', (
      tester,
    ) async {
      for (final config in SDGATestConfig.all) {
        await pumpSDGA(
          tester,
          SDGAScaffold(
            appBar: SDGAAppBar(title: const Text('Title')),
            body: SDGAPageBody.builder(
              header: const Text('A header long enough to wrap'),
              itemCount: 20,
              itemBuilder: (context, index) => Text('Row $index'),
            ),
          ),
          scaffold: false,
          surfaceSize: _phone,
          brightness: config.brightness,
          textDirection: config.textDirection,
          mediaQuery: (data) =>
              data.copyWith(textScaler: const TextScaler.linear(2)),
        );
        expect(tester.takeException(), isNull, reason: '$config');
      }
    });
  });

  group('SDGAPageBody.slivers', () {
    Widget slivered({
      double contentHeight = 200,
      bool appBar = true,
      Widget? actionsHeader,
    }) => SDGAScaffold(
      appBar: appBar ? SDGAAppBar(title: const Text('Title')) : null,
      body: SDGAPageBody.slivers(
        actions: _actions(),
        actionsHeader: actionsHeader,
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(key: _content, height: contentHeight),
          ),
        ],
      ),
    );

    testWidgets('puts the actions at the bottom, clear of the home indicator', (
      tester,
    ) async {
      const padding = EdgeInsets.only(top: 47, bottom: 34);
      await pumpSDGA(
        tester,
        slivered(appBar: false),
        scaffold: false,
        surfaceSize: _phone,
        mediaQuery: (data) =>
            data.copyWith(padding: padding, viewPadding: padding),
      );
      final Rect next = _button(tester, 'Next');
      expect(next.bottom, _phone.height - 34 - 16);
      expect(_button(tester, 'Back').left, 16);
      expect(next.right, _phone.width - 16);
      // Nothing is pushed below the screen, so a short screen doesn't
      // scroll.
      final ScrollableState scrollable = tester.state(
        find.byType(Scrollable).first,
      );
      expect(scrollable.position.maxScrollExtent, 0);
    });

    testWidgets('scrolls the actions 24 below long content', (tester) async {
      await pumpSDGA(
        tester,
        slivered(contentHeight: 2000),
        scaffold: false,
        surfaceSize: _phone,
      );
      await tester.drag(find.byType(SDGAPageBody), const Offset(0, -5000));
      await tester.pumpAndSettle();
      final Rect content = tester.getRect(find.byKey(_content));
      final Rect next = _button(tester, 'Next');
      expect(next.top, content.bottom + 24);
      expect(next.bottom, _phone.height - 16);
    });

    testWidgets('puts actionsHeader right above the actions', (tester) async {
      await pumpSDGA(
        tester,
        slivered(actionsHeader: const SizedBox(key: Key('agree'), height: 20)),
        scaffold: false,
        surfaceSize: _phone,
      );
      final Rect agree = tester.getRect(find.byKey(const Key('agree')));
      expect(_button(tester, 'Next').top, agree.bottom + 16);
    });

    testWidgets('pads and centers every sliver', (tester) async {
      for (final (Size size, double left, double width) in [
        (_phone, 16, 390 - 32),
        (_desktop, 32, 1216),
      ]) {
        await pumpSDGA(
          tester,
          SDGAScaffold(
            appBar: SDGAAppBar(title: const Text('Title')),
            body: SDGAPageBody.slivers(
              maxWidth: SDGAPageBody.wideWidth,
              slivers: [
                const SliverToBoxAdapter(
                  child: SDGAPageHeading(
                    key: Key('heading'),
                    title: Text('Requests'),
                  ),
                ),
                SliverList.builder(
                  itemCount: 3,
                  itemBuilder: (context, index) =>
                      SizedBox(key: ValueKey(index), height: 50),
                ),
              ],
            ),
          ),
          scaffold: false,
          surfaceSize: size,
        );
        final Rect heading = tester.getRect(find.byKey(const Key('heading')));
        final Rect row = tester.getRect(find.byKey(const ValueKey(0)));
        expect(heading.left, left, reason: '$size');
        expect(heading.width, width, reason: '$size');
        expect(row.left, left);
        expect(row.width, width);
        expect(row.top, heading.bottom);
        expect(
          heading.top,
          tester.getTopLeft(find.byType(SDGAPageBody)).dy + 24,
        );
      }
    });
  });

  group('SDGAPageBody review fixes', () {
    testWidgets('a header that comes and goes keeps the offset and state', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final text = TextEditingController();
      addTearDown(text.dispose);
      Widget screen(bool header) => SDGAScaffold(
        appBar: SDGAAppBar(title: const Text('Title')),
        body: SDGAPageBody(
          controller: controller,
          header: header ? const Text('Header') : null,
          children: [
            const SizedBox(height: 1000),
            _Counter(key: const Key('counter')),
            const SizedBox(height: 1000),
          ],
        ),
      );
      await pumpSDGA(
        tester,
        screen(false),
        scaffold: false,
        surfaceSize: _phone,
      );
      controller.jumpTo(800);
      await tester.pump();
      tester.state<_CounterState>(find.byKey(const Key('counter'))).count = 7;

      for (final header in [true, false]) {
        await pumpSDGA(
          tester,
          screen(header),
          scaffold: false,
          surfaceSize: _phone,
        );
        expect(find.text('Header'), header ? findsOneWidget : findsNothing);
        expect(controller.offset, 800, reason: 'header: $header');
        expect(
          tester.state<_CounterState>(find.byKey(const Key('counter'))).count,
          7,
          reason: 'header: $header',
        );
      }
    });

    testWidgets('.builder with no itemCount is an endless list', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        SDGAScaffold(
          body: SDGAPageBody.builder(
            itemBuilder: (context, index) => index < 500
                ? SizedBox(height: 50, child: Text('Row $index'))
                : null,
          ),
        ),
        scaffold: false,
        surfaceSize: _phone,
      );
      expect(find.text('Row 0'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Row 300'), 500);
      expect(find.text('Row 300'), findsOneWidget);
    });

    testWidgets('the centered list keeps its padding while scrolling', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        SDGAScaffold(
          body: SDGAPageBody.builder(
            itemCount: 100,
            itemBuilder: (context, index) =>
                SizedBox(key: ValueKey(index), height: 50),
          ),
        ),
        scaffold: false,
        surfaceSize: _desktop,
      );
      final Rect before = tester.getRect(find.byKey(const ValueKey(0)));
      expect(before.width, SDGAPageBody.formWidth);
      expect(before.center.dx, _desktop.width / 2);
      await tester.drag(find.byType(SDGAPageBody), const Offset(0, -500));
      await tester.pump();
      final Rect row = tester.getRect(find.byKey(const ValueKey(20)));
      expect(row.left, before.left);
      expect(row.width, before.width);
    });
  });

  group('SDGAPageBody states', () {
    testWidgets('keeps the header state and focus across constructors', (
      tester,
    ) async {
      const field = Key('field');
      var mode = 0;
      late StateSetter setMode;
      await pumpSDGA(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            setMode = setState;
            const Widget header = TextField(key: field);
            return SDGAScaffold(
              appBar: SDGAAppBar(title: const Text('Title')),
              body: switch (mode) {
                0 => const SDGAPageBody(
                  header: header,
                  children: [Text('Loading')],
                ),
                1 => SDGAPageBody.builder(
                  header: header,
                  onRefresh: () async {},
                  itemCount: 3,
                  itemBuilder: (context, index) => Text('Row $index'),
                ),
                2 => const SDGAPageBody.slivers(
                  header: header,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [SliverToBoxAdapter(child: Text('Slivers'))],
                ),
                _ => SDGAPageBody(
                  header: header,
                  mainAxisAlignment: MainAxisAlignment.center,
                  actions: [
                    SDGAButton(onPressed: () {}, child: const Text('Retry')),
                  ],
                  children: const [Text('Empty')],
                ),
              },
            );
          },
        ),
        scaffold: false,
        surfaceSize: _phone,
      );
      await tester.tap(find.byKey(field));
      await tester.enterText(find.byKey(field), 'permit');
      await tester.pump();
      final State<StatefulWidget> state = tester.state(find.byKey(field));
      for (final next in [1, 2, 3, 0, 2, 1]) {
        setMode(() => mode = next);
        await tester.pump();
        expect(tester.state(find.byKey(field)), same(state), reason: '$next');
        final EditableText editable = tester.widget<EditableText>(
          find.descendant(
            of: find.byKey(field),
            matching: find.byType(EditableText),
          ),
        );
        expect(editable.focusNode.hasFocus, isTrue, reason: '$next');
        expect(editable.controller.text, 'permit');
      }
    });
  });

  group('SDGAPageBody keyboardDismissBehavior', () {
    testWidgets('is passed to the scroll view of every constructor', (
      tester,
    ) async {
      const behavior = ScrollViewKeyboardDismissBehavior.onDrag;
      for (final body in [
        const SDGAPageBody(keyboardDismissBehavior: behavior, children: []),
        SDGAPageBody(
          keyboardDismissBehavior: behavior,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [],
        ),
        SDGAPageBody.builder(
          keyboardDismissBehavior: behavior,
          itemCount: 1,
          itemBuilder: (context, index) => const SizedBox(height: 10),
        ),
        const SDGAPageBody.slivers(
          keyboardDismissBehavior: behavior,
          slivers: [],
        ),
      ]) {
        await pumpSDGA(tester, body, scaffold: false, surfaceSize: _phone);
        expect(
          tester
              .widget<CustomScrollView>(find.byType(CustomScrollView))
              .keyboardDismissBehavior,
          behavior,
        );
      }
      await pumpSDGA(
        tester,
        const SDGAPageBody(children: []),
        scaffold: false,
        surfaceSize: _phone,
      );
      expect(
        tester
            .widget<CustomScrollView>(find.byType(CustomScrollView))
            .keyboardDismissBehavior,
        isNull,
      );
    });
  });

  group('SDGAPageBody onRefresh', () {
    const header = Key('header');

    Future<void> pull(WidgetTester tester) async {
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 300),
        1000,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
    }

    for (final builder in [false, true]) {
      testWidgets('shows the spinner under the header of short content'
          '${builder ? ' (builder)' : ''}', (tester) async {
        var calls = 0;
        final completer = Completer<void>();
        Future<void> refresh() {
          calls++;
          return completer.future;
        }

        const Widget top = SizedBox(key: header, height: 40);
        await pumpSDGA(
          tester,
          SDGAScaffold(
            appBar: SDGAAppBar(title: const Text('Title')),
            body: builder
                ? SDGAPageBody.builder(
                    header: top,
                    onRefresh: refresh,
                    itemCount: 1,
                    itemBuilder: (context, index) => const SizedBox(height: 50),
                  )
                : SDGAPageBody(
                    header: top,
                    onRefresh: refresh,
                    children: const [SizedBox(height: 50)],
                  ),
          ),
          scaffold: false,
          surfaceSize: _phone,
        );
        expect(
          tester
              .widget<CustomScrollView>(find.byType(CustomScrollView))
              .physics,
          isA<AlwaysScrollableScrollPhysics>(),
        );
        final Rect headerRect = tester.getRect(find.byKey(header));
        await pull(tester);
        expect(calls, 1);
        final Finder spinner = find.byType(RefreshProgressIndicator);
        expect(spinner, findsOneWidget);
        expect(tester.getRect(spinner).top, greaterThan(headerRect.bottom));
        // The header doesn't move with the pull.
        expect(tester.getRect(find.byKey(header)), headerRect);

        final SDGAColorScheme colors = SDGAColorScheme.of(
          tester.element(find.byType(SDGAPageBody)),
        );
        final RefreshIndicator indicator = tester.widget(
          find.byType(RefreshIndicator),
        );
        expect(indicator.color, colors.backgrounds.primary);
        expect(indicator.backgroundColor, colors.backgrounds.white);

        completer.complete();
        await tester.pumpAndSettle();
        expect(spinner, findsNothing);
      });
    }

    testWidgets('keeps the given physics as the parent', (tester) async {
      await pumpSDGA(
        tester,
        SDGAPageBody(
          physics: const BouncingScrollPhysics(),
          onRefresh: () async {},
          children: const [],
        ),
        scaffold: false,
        surfaceSize: _phone,
      );
      final ScrollPhysics? physics = tester
          .widget<CustomScrollView>(find.byType(CustomScrollView))
          .physics;
      expect(physics, isA<AlwaysScrollableScrollPhysics>());
      expect(physics!.parent, isA<BouncingScrollPhysics>());
    });

    testWidgets('starts below the status bar without an app bar', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        SDGAPageBody(onRefresh: () async {}, children: const []),
        scaffold: false,
        surfaceSize: _phone,
        mediaQuery: (data) =>
            data.copyWith(padding: const EdgeInsets.only(top: 47)),
      );
      final RefreshIndicator indicator = tester.widget(
        find.byType(RefreshIndicator),
      );
      expect(indicator.edgeOffset, 47);
    });

    testWidgets('has no pull to refresh without onRefresh', (tester) async {
      await pumpSDGA(
        tester,
        const SDGAPageBody(children: [SizedBox(height: 2000)]),
        scaffold: false,
        surfaceSize: _phone,
      );
      await pull(tester);
      expect(find.byType(RefreshProgressIndicator), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps the scroll position when onRefresh comes and goes', (
      tester,
    ) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      Future<void> reload() async {}
      for (final builder in [false, true]) {
        var first = true;
        for (final refresh in [false, true, false]) {
          await pumpSDGA(
            tester,
            builder
                ? SDGAPageBody.builder(
                    controller: controller,
                    onRefresh: refresh ? reload : null,
                    itemCount: 50,
                    itemBuilder: (context, index) =>
                        const SizedBox(height: 100),
                  )
                : SDGAPageBody(
                    controller: controller,
                    onRefresh: refresh ? reload : null,
                    children: const [SizedBox(height: 5000)],
                  ),
            scaffold: false,
            surfaceSize: _phone,
          );
          if (first) {
            controller.jumpTo(800);
            first = false;
          }
          await tester.pump();
          expect(controller.offset, 800, reason: '$builder $refresh');
        }
      }
    });

    testWidgets('keeps a NeverScrollableScrollPhysics', (tester) async {
      await pumpSDGA(
        tester,
        SDGAPageBody(
          physics: const NeverScrollableScrollPhysics(),
          onRefresh: () async {},
          children: const [],
        ),
        scaffold: false,
        surfaceSize: _phone,
      );
      expect(
        tester.widget<CustomScrollView>(find.byType(CustomScrollView)).physics,
        isA<NeverScrollableScrollPhysics>(),
      );
    });

    testWidgets('can pull short content with a controller', (tester) async {
      // A scroll view with a controller isn't always scrollable by itself.
      final controller = ScrollController();
      addTearDown(controller.dispose);
      for (final refresh in [false, true]) {
        await pumpSDGA(
          tester,
          SDGAPageBody(
            controller: controller,
            onRefresh: refresh ? () async {} : null,
            children: const [],
          ),
          scaffold: false,
          surfaceSize: _phone,
        );
        expect(
          tester
              .widget<CustomScrollView>(find.byType(CustomScrollView))
              .physics,
          refresh ? isA<AlwaysScrollableScrollPhysics>() : isNull,
        );
      }
    });
  });

  group('SDGAPageBody headerPadding', () {
    const header = Key('header');

    Widget screen(EdgeInsetsGeometry? headerPadding, {Widget? child}) =>
        SDGAScaffold(
          appBar: SDGAAppBar(title: const Text('Title')),
          body: SDGAPageBody(
            maxWidth: SDGAPageBody.wideWidth,
            headerPadding: headerPadding,
            header: child ?? const SizedBox(key: header, height: 40),
            children: const [SizedBox(key: _content, height: 100)],
          ),
        );

    testWidgets('makes a full-bleed header on a phone', (tester) async {
      await pumpSDGA(
        tester,
        screen(EdgeInsets.zero),
        scaffold: false,
        surfaceSize: _phone,
      );
      final Rect rect = tester.getRect(find.byKey(header));
      expect(rect.left, 0);
      expect(rect.right, _phone.width);
      expect(rect.top, tester.getTopLeft(find.byType(SDGAPageBody)).dy);
      // The content keeps its padding.
      expect(tester.getRect(find.byKey(_content)).left, 16);
    });

    testWidgets('is directional', (tester) async {
      for (final dir in TextDirection.values) {
        await pumpSDGA(
          tester,
          screen(const EdgeInsetsDirectional.only(start: 40)),
          scaffold: false,
          surfaceSize: _phone,
          textDirection: dir,
        );
        final Rect rect = tester.getRect(find.byKey(header));
        final bool ltr = dir == TextDirection.ltr;
        expect(rect.left, ltr ? 40 : 0, reason: '$dir');
        expect(rect.right, ltr ? _phone.width : _phone.width - 40);
      }
    });

    testWidgets('lines a chip row up with the content on a wide window', (
      tester,
    ) async {
      const wide = Size(1600, 800);
      for (final dir in TextDirection.values) {
        await pumpSDGA(
          tester,
          Builder(
            builder: (context) => screen(
              const EdgeInsets.only(top: SDGANumbers.spacing3XL),
              child: SizedBox(
                key: header,
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(
                    horizontal: SDGAPageBody.horizontalPadding(context),
                  ),
                  children: const [SizedBox(key: Key('chip'), width: 80)],
                ),
              ),
            ),
          ),
          scaffold: false,
          surfaceSize: wide,
          textDirection: dir,
        );
        final Rect rect = tester.getRect(find.byKey(header));
        final Rect content = tester.getRect(find.byKey(_content));
        final Rect chip = tester.getRect(find.byKey(const Key('chip')));
        // The content and its 32 side padding, centered.
        expect(rect.width, 1280 + 64, reason: '$dir');
        expect(rect.center.dx, wide.width / 2);
        expect(content.width, 1280);
        if (dir == TextDirection.ltr) {
          expect(chip.left, content.left);
        } else {
          expect(chip.right, content.right);
        }
      }
    });
  });

  group('SDGAPageBody mainAxisAlignment', () {
    Widget centered({
      double contentHeight = 200,
      List<Widget> actions = const <Widget>[],
    }) => SDGAScaffold(
      appBar: SDGAAppBar(title: const Text('Title')),
      body: SDGAPageBody(
        mainAxisAlignment: MainAxisAlignment.center,
        maxWidth: SDGAPageBody.compactWidth,
        actions: actions,
        children: [SizedBox(key: _content, height: contentHeight)],
      ),
    );

    testWidgets('centers short content in the screen', (tester) async {
      await pumpSDGA(tester, centered(), scaffold: false, surfaceSize: _phone);
      final Rect body = tester.getRect(find.byType(SDGAPageBody));
      final Rect content = tester.getRect(find.byKey(_content));
      expect(content.center.dy, (body.top + 24 + body.bottom - 24) / 2);
      expect(content.left, 16);
      expect(content.right, _phone.width - 16);
    });

    testWidgets('keeps the actions at the bottom of a phone', (tester) async {
      await pumpSDGA(
        tester,
        centered(actions: _actions()),
        scaffold: false,
        surfaceSize: _phone,
      );
      final Rect body = tester.getRect(find.byType(SDGAPageBody));
      final Rect content = tester.getRect(find.byKey(_content));
      final Rect back = _button(tester, 'Back');
      expect(_button(tester, 'Next').bottom, _phone.height - 16);
      expect(content.center.dy, (body.top + 24 + back.top - 24) / 2);
    });

    testWidgets('centers the content with its actions from 600', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        centered(actions: _actions()),
        scaffold: false,
        surfaceSize: _desktop,
      );
      final Rect body = tester.getRect(find.byType(SDGAPageBody));
      final Rect content = tester.getRect(find.byKey(_content));
      final Rect next = _button(tester, 'Next');
      expect(_button(tester, 'Back').top, content.bottom + 24);
      expect(content.width, 480);
      expect(
        content.top - (body.top + 24),
        moreOrLessEquals(body.bottom - (next.bottom + 16)),
      );
    });

    testWidgets('scrolls long content with the actions after it', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        centered(contentHeight: 2000, actions: _actions()),
        scaffold: false,
        surfaceSize: _phone,
      );
      expect(tester.takeException(), isNull);
      final Rect body = tester.getRect(find.byType(SDGAPageBody));
      expect(tester.getRect(find.byKey(_content)).top, body.top + 24);
      await tester.drag(find.byType(SDGAPageBody), const Offset(0, -5000));
      await tester.pumpAndSettle();
      final Rect content = tester.getRect(find.byKey(_content));
      expect(_button(tester, 'Next').top, content.bottom + 24);
      expect(_button(tester, 'Next').bottom, _phone.height - 16);
    });
  });

  group('SDGAPageBody mainAxisAlignment at a clamped width', () {
    final String long = List<String>.filled(120, 'word').join(' ');

    testWidgets('measures the content at its width on a wide window', (
      tester,
    ) async {
      const Size window = Size(1280, 500);
      await pumpSDGA(
        tester,
        SDGAScaffold(
          body: SDGAPageBody(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [Text('$long $long $long')],
          ),
        ),
        scaffold: false,
        surfaceSize: window,
      );
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(SDGAPageBody), const Offset(0, -5000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final Rect text = tester.getRect(find.text('$long $long $long'));
      expect(text.width, 720);
      expect(text.height, greaterThan(window.height), reason: 'scrolls');
      expect(text.bottom, lessThanOrEqualTo(window.height - 24));
    });

    testWidgets('measures a compact body with actions on a landscape phone', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        SDGAScaffold(
          appBar: SDGAAppBar(title: const Text('Title')),
          body: SDGAPageBody(
            mainAxisAlignment: MainAxisAlignment.center,
            maxWidth: SDGAPageBody.compactWidth,
            actions: _actions(),
            children: [
              SDGAPageHeading(
                title: const Text('Sign in'),
                description: Text(long),
              ),
            ],
          ),
        ),
        scaffold: false,
        surfaceSize: const Size(844, 390),
      );
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(SDGAPageBody), const Offset(0, -5000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(_button(tester, 'Next').bottom, lessThanOrEqualTo(390 - 16));
      expect(
        tester.getRect(find.text(long)).bottom,
        lessThanOrEqualTo(_button(tester, 'Next').top - 24),
      );
    });
  });

  group('SDGAPageWidth', () {
    const child = Key('child');

    testWidgets('pads the child like a page body', (tester) async {
      for (final (Size size, double left, double width) in [
        (_phone, 16.0, _phone.width - 32),
        (_desktop, (1280 - 720) / 2, 720.0),
      ]) {
        await pumpSDGA(
          tester,
          const SDGAPageWidth(child: SizedBox(key: child, height: 40)),
          surfaceSize: size,
        );
        final Rect rect = tester.getRect(find.byKey(child));
        expect(rect.left, left, reason: '$size');
        expect(rect.width, width);
      }
    });

    testWidgets('lines up with the content of a page body', (tester) async {
      await pumpSDGA(
        tester,
        const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SDGAPageWidth(
              maxWidth: SDGAPageBody.wideWidth,
              child: SizedBox(key: child, height: 40),
            ),
            Expanded(
              child: SDGAPageBody(
                maxWidth: SDGAPageBody.wideWidth,
                children: [SizedBox(key: _content, height: 40)],
              ),
            ),
          ],
        ),
        surfaceSize: const Size(1600, 800),
      );
      final Rect rect = tester.getRect(find.byKey(child));
      final Rect content = tester.getRect(find.byKey(_content));
      expect(rect.left, content.left);
      expect(rect.width, content.width);
    });

    testWidgets('has directional padding', (tester) async {
      for (final dir in TextDirection.values) {
        await pumpSDGA(
          tester,
          const SDGAPageWidth(
            padding: EdgeInsetsDirectional.only(start: 40),
            child: SizedBox(key: child, height: 40),
          ),
          surfaceSize: _phone,
          textDirection: dir,
        );
        final Rect rect = tester.getRect(find.byKey(child));
        final bool ltr = dir == TextDirection.ltr;
        expect(rect.left, ltr ? 40 : 0, reason: '$dir');
        expect(rect.right, ltr ? _phone.width : _phone.width - 40);
      }
    });

    testWidgets('lets a child fill a bounded height', (tester) async {
      await pumpSDGA(
        tester,
        const Column(
          children: [
            SizedBox(height: 100),
            Expanded(
              child: SDGAPageWidth(child: SizedBox.expand(key: child)),
            ),
          ],
        ),
        scaffold: false,
        surfaceSize: _phone,
      );
      final Rect rect = tester.getRect(find.byKey(child));
      expect(rect.top, 100);
      expect(rect.bottom, _phone.height);
      expect(rect.left, 16);
    });
  });
}

class _Counter extends StatefulWidget {
  const _Counter({super.key});

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int count = 0;

  @override
  Widget build(BuildContext context) => const SizedBox(height: 10);
}
