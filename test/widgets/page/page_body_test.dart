import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

const _phone = Size(390, 844);
const _desktop = Size(1280, 800);

const _content = Key('content');

Widget _screen({
  double contentHeight = 200,
  List<Widget> actions = const <Widget>[],
  double maxWidth = SDGAPageBody.formWidth,
  CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.stretch,
  bool appBar = true,
}) => SDGAScaffold(
  appBar: appBar ? SDGAAppBar(title: const Text('Title')) : null,
  body: SDGAPageBody(
    actions: actions,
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
    testWidgets('has 16 side padding and 24 on top on a phone', (
      tester,
    ) async {
      await pumpSDGA(tester, _screen(), scaffold: false, surfaceSize: _phone);
      final Rect content = tester.getRect(find.byKey(_content));
      final double bodyTop = tester.getTopLeft(find.byType(SDGAPageBody)).dy;
      expect(content.left, 16);
      expect(content.right, _phone.width - 16);
      expect(content.top, bodyTop + 24);
    });

    testWidgets('centres the content at most maxWidth wide on a desktop', (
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
}
