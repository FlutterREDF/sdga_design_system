import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

const _phone = Size(390, 844);
const _desktop = Size(1280, 800);

List<Widget> _actions({String back = 'Back', String next = 'Next'}) => [
  SDGAButton(
    style: SDGAButtonStyle.secondaryOutline,
    onPressed: () {},
    child: Text(back),
  ),
  SDGAButton(onPressed: () {}, child: Text(next)),
];

Rect _button(WidgetTester tester, String label) => tester.getRect(
  find.ancestor(of: find.text(label), matching: find.byType(SDGAButton)),
);

/// A screen with the fixed bar.
Widget _fixedScreen({List<Widget>? children}) => SDGAScaffold(
  body: const SizedBox.expand(),
  bottomNavigationBar: SDGABottomActionBar(children: children ?? _actions()),
);

/// A short screen with the actions at the end of the content, as in the
/// documented recipe.
Widget _inlineScreen({double contentHeight = 200, bool field = false}) =>
    SDGAScaffold(
      appBar: SDGAAppBar(title: const Text('Sign in')),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                children: [
                  if (field) const SDGATextField(),
                  SizedBox(key: const Key('content'), height: contentHeight),
                ],
              ),
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: SDGABottomActionBar.inline(children: _actions()),
          ),
        ],
      ),
    );

void main() {
  group('SDGABottomActionBar', () {
    testWidgets('shares a row, the primary action at the end', (tester) async {
      await pumpSDGA(
        tester,
        _fixedScreen(),
        scaffold: false,
        surfaceSize: _phone,
      );
      final Rect back = _button(tester, 'Back');
      final Rect next = _button(tester, 'Next');
      expect(back.top, next.top);
      expect(back.width, moreOrLessEquals(next.width));
      expect(back.right, lessThan(next.left));
      // 16 side padding on a phone, 12 between the buttons.
      expect(back.left, 16);
      expect(next.right, _phone.width - 16);
      expect(next.left - back.right, SDGANumbers.spacingLG);
      expect(tester.takeException(), isNull);
    });

    testWidgets('puts the primary action on the left in RTL', (tester) async {
      await pumpSDGA(
        tester,
        _fixedScreen(),
        scaffold: false,
        surfaceSize: _phone,
        textDirection: TextDirection.rtl,
      );
      expect(
        _button(tester, 'Next').right,
        lessThan(_button(tester, 'Back').left),
      );
    });

    testWidgets('one action takes the full width', (tester) async {
      await pumpSDGA(
        tester,
        _fixedScreen(
          children: [SDGAButton(onPressed: () {}, child: const Text('Start'))],
        ),
        scaffold: false,
        surfaceSize: _phone,
      );
      final Rect start = _button(tester, 'Start');
      expect(start.left, 16);
      expect(start.right, _phone.width - 16);
    });

    testWidgets('stacks with the primary on top when the row does not fit', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _fixedScreen(),
        scaffold: false,
        surfaceSize: _phone,
        mediaQuery: (data) =>
            data.copyWith(textScaler: const TextScaler.linear(3)),
      );
      final Rect back = _button(tester, 'Back');
      final Rect next = _button(tester, 'Next');
      expect(next.bottom, lessThan(back.top));
      expect(back.top - next.bottom, SDGANumbers.spacingMD);
      expect(next.left, 16);
      expect(next.width, _phone.width - 32);
      expect(back.width, _phone.width - 32);
      expect(tester.takeException(), isNull);
    });

    testWidgets('stacks long labels on a phone but not on a desktop', (
      tester,
    ) async {
      final List<Widget> long = _actions(
        back: 'Previous step',
        next: 'Submit now',
      );
      await pumpSDGA(
        tester,
        _fixedScreen(children: long),
        scaffold: false,
        surfaceSize: _phone,
      );
      expect(
        _button(tester, 'Submit now').bottom,
        lessThan(_button(tester, 'Previous step').top),
      );

      setSurfaceSize(tester, _desktop);
      await tester.pump();
      expect(
        _button(tester, 'Submit now').top,
        _button(tester, 'Previous step').top,
      );
    });

    testWidgets('is at most 720 wide on a desktop, with 32 side padding', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _fixedScreen(),
        scaffold: false,
        surfaceSize: _desktop,
      );
      final Rect back = _button(tester, 'Back');
      final Rect next = _button(tester, 'Next');
      expect(next.right - back.left, 720);
      expect(back.left, (_desktop.width - 720) / 2);

      setSurfaceSize(tester, const Size(700, 800));
      await tester.pump();
      expect(_button(tester, 'Back').left, 32);
      expect(_button(tester, 'Next').right, 700 - 32);
    });

    testWidgets('clears the home indicator and has a top border', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _fixedScreen(),
        scaffold: false,
        surfaceSize: _phone,
        mediaQuery: (data) =>
            data.copyWith(padding: const EdgeInsets.only(bottom: 34)),
      );
      final Rect bar = tester.getRect(find.byType(SDGABottomActionBar));
      expect(bar.bottom, _phone.height);
      expect(
        _button(tester, 'Next').bottom,
        _phone.height - 34 - SDGANumbers.spacingLG,
      );
      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: find.byType(SDGABottomActionBar),
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as BoxDecoration;
      final SDGAColorScheme colors = colorsOf(tester);
      expect(decoration.color, colors.backgrounds.white);
      expect(
        (decoration.border! as Border).top.color,
        colors.borders.neutralSecondary,
      );
    });

    testWidgets('follows dark mode', (tester) async {
      await pumpSDGA(
        tester,
        _fixedScreen(),
        scaffold: false,
        surfaceSize: _phone,
        brightness: Brightness.dark,
      );
      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: find.byType(SDGABottomActionBar),
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as BoxDecoration;
      final SDGAColorScheme dark = SDGAColorScheme.dark();
      expect(decoration.color, dark.backgrounds.white);
      expect(
        (decoration.border! as Border).top.color,
        dark.borders.neutralSecondary,
      );
    });

    testWidgets('exposes each action as a button, primary last in a row', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        _fixedScreen(),
        scaffold: false,
        surfaceSize: _phone,
      );
      expect(
        tester.getSemantics(find.text('Next')),
        matchesSemantics(
          label: 'Next',
          isButton: true,
          isEnabled: true,
          hasEnabledState: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      final List<String> order = [
        for (final node in allSemanticsNodes(tester))
          if (node.label == 'Back' || node.label == 'Next') node.label,
      ];
      expect(order, ['Back', 'Next']);
      handle.dispose();
    });

    testWidgets('works in an unbounded Column and with no actions', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        SingleChildScrollView(
          child: Column(
            children: [
              SDGABottomActionBar.inline(children: _actions()),
              const SDGABottomActionBar.inline(children: []),
              IntrinsicHeight(
                child: SDGABottomActionBar.inline(children: _actions()),
              ),
            ],
          ),
        ),
        surfaceSize: _phone,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Next'), findsNWidgets(2));
    });
  });

  group('SDGABottomActionBar.inline in SliverFillRemaining', () {
    testWidgets('sits at the bottom of a phone screen', (tester) async {
      await pumpSDGA(
        tester,
        _inlineScreen(),
        scaffold: false,
        surfaceSize: _phone,
        mediaQuery: (data) =>
            data.copyWith(padding: const EdgeInsets.only(bottom: 34)),
      );
      final Rect next = _button(tester, 'Next');
      expect(next.bottom, _phone.height - 34 - 16);
      expect(next.left, greaterThan(_button(tester, 'Back').right));
      // No border or background of its own.
      expect(
        find.ancestor(
          of: find.byType(SDGAButton).first,
          matching: find.descendant(
            of: find.byType(SDGABottomActionBar),
            matching: find.byType(DecoratedBox),
          ),
        ),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('sits right under the content from 600 wide, 480 wide', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _inlineScreen(),
        scaffold: false,
        surfaceSize: _desktop,
      );
      final Rect content = tester.getRect(find.byKey(const Key('content')));
      final Rect back = _button(tester, 'Back');
      final Rect next = _button(tester, 'Next');
      expect(back.top, content.bottom + 24);
      expect(next.right - back.left, 480);
      expect(back.left, (_desktop.width - 480) / 2);
    });

    testWidgets('scrolls after long content instead of overflowing', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _inlineScreen(contentHeight: 1200),
        scaffold: false,
        surfaceSize: _phone,
      );
      expect(tester.takeException(), isNull);
      // Below the fold at first, then reachable by scrolling.
      expect(find.text('Next').hitTestable(), findsNothing);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      final Rect content = tester.getRect(find.byKey(const Key('content')));
      final Rect next = _button(tester, 'Next');
      expect(next.top, content.bottom + 24);
      expect(next.bottom, _phone.height - 16);
    });

    testWidgets('rides above the keyboard', (tester) async {
      await pumpSDGA(
        tester,
        _inlineScreen(field: true),
        scaffold: false,
        surfaceSize: _phone,
        mediaQuery: (data) => data.copyWith(
          viewInsets: const EdgeInsets.only(bottom: 300),
          viewPadding: const EdgeInsets.only(bottom: 34),
        ),
      );
      expect(tester.takeException(), isNull);
      // The keyboard covers the home indicator, so only the 16 padding.
      expect(_button(tester, 'Next').bottom, _phone.height - 300 - 16);
    });

    testWidgets('scrolls above the keyboard when there is no room', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _inlineScreen(contentHeight: 500),
        scaffold: false,
        surfaceSize: _phone,
        mediaQuery: (data) =>
            data.copyWith(viewInsets: const EdgeInsets.only(bottom: 300)),
      );
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(_button(tester, 'Next').bottom, _phone.height - 300 - 16);
    });

    testWidgets('stacks in RTL at large text with the primary on top', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _inlineScreen(),
        scaffold: false,
        surfaceSize: _phone,
        textDirection: TextDirection.rtl,
        mediaQuery: (data) =>
            data.copyWith(textScaler: const TextScaler.linear(3)),
      );
      expect(tester.takeException(), isNull);
      final Rect back = _button(tester, 'Back');
      final Rect next = _button(tester, 'Next');
      expect(next.bottom, lessThan(back.top));
      expect(back.bottom, _phone.height - 16);
    });
  });

  group('dry baseline', () {
    for (final (String name, Size surface) in [
      ('in a row', _desktop),
      ('stacked', const Size(200, 844)),
    ]) {
      testWidgets('matches the laid-out baseline ($name)', (tester) async {
        await pumpSDGA(tester, _fixedScreen(), surfaceSize: surface);
        final RenderBox box = tester.renderObject(
          find.byWidgetPredicate(
            (w) => w.runtimeType.toString() == '_SDGAActionLayout',
          ),
        );
        final BoxConstraints constraints = box.constraints;
        expect(box.getDryLayout(constraints), box.size);
        final double? dry = box.getDryBaseline(
          constraints,
          TextBaseline.alphabetic,
        );
        // Measured outside layout, which only intrinsics checks may do.
        RenderObject.debugCheckingIntrinsics = true;
        final double? real;
        try {
          real = box.getDistanceToBaseline(TextBaseline.alphabetic);
        } finally {
          RenderObject.debugCheckingIntrinsics = false;
        }
        expect(dry, isNotNull);
        expect(dry, moreOrLessEquals(real!));
      });
    }
  });
}
