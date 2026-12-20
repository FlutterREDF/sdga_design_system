import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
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

  group('header', () {
    const Key headerKey = Key('header');
    const Widget header = SizedBox(key: headerKey, width: 100, height: 40);

    Widget fixed({Widget? h = header}) => SDGAScaffold(
      body: const SizedBox.expand(),
      bottomNavigationBar: SDGABottomActionBar(header: h, children: _actions()),
    );

    Widget inline({Widget? h = header}) => SDGAScaffold(
      body: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: SizedBox(height: 200)),
          SliverFillRemaining(
            hasScrollBody: false,
            child: SDGABottomActionBar.inline(header: h, children: _actions()),
          ),
        ],
      ),
    );

    for (final (String name, Widget Function({Widget? h}) screen) in [
      ('fixed', fixed),
      ('inline', inline),
    ]) {
      testWidgets('sits 16 above the actions at the start ($name)', (
        tester,
      ) async {
        await pumpSDGA(tester, screen(), scaffold: false, surfaceSize: _phone);
        final Rect h = tester.getRect(find.byKey(headerKey));
        final Rect back = _button(tester, 'Back');
        expect(back.top - h.bottom, SDGANumbers.spacingXL);
        expect(h.left, 16);
        expect(tester.takeException(), isNull);
      });

      testWidgets('starts at the right edge in RTL ($name)', (tester) async {
        await pumpSDGA(
          tester,
          screen(),
          scaffold: false,
          surfaceSize: _phone,
          textDirection: TextDirection.rtl,
        );
        expect(tester.getRect(find.byKey(headerKey)).right, _phone.width - 16);
      });

      testWidgets('stays within maxWidth on a wide screen ($name)', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          screen(h: const SizedBox(key: headerKey, height: 40, width: 5000)),
          scaffold: false,
          surfaceSize: _desktop,
        );
        final Rect h = tester.getRect(find.byKey(headerKey));
        final Rect back = _button(tester, 'Back');
        final Rect next = _button(tester, 'Next');
        expect(h.left, back.left);
        expect(h.right, next.right);
        expect(h.width, name == 'fixed' ? 720 : 480);
      });

      testWidgets('keeps the actions in place without a header ($name)', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          screen(h: null),
          scaffold: false,
          surfaceSize: _phone,
        );
        final Rect back = _button(tester, 'Back');
        final Rect next = _button(tester, 'Next');
        final Rect bar = tester.getRect(find.byType(SDGABottomActionBar));
        await pumpSDGA(tester, screen(), scaffold: false, surfaceSize: _phone);
        // Same bottom, the bar grows upwards by the header and the gap.
        expect(_button(tester, 'Back'), back);
        expect(_button(tester, 'Next'), next);
        if (name == 'fixed') {
          expect(
            tester.getRect(find.byType(SDGABottomActionBar)).height,
            bar.height + 40 + SDGANumbers.spacingXL,
          );
        }
      });
    }

    group('headerMaxHeight', () {
      const Key tallKey = Key('tall');
      const Widget tall = SizedBox(key: tallKey, width: 100, height: 600);

      Widget fixedWith(Widget h, {double? maxHeight}) => SDGAScaffold(
        body: ListView(children: const [SizedBox(height: 2000)]),
        bottomNavigationBar: SDGABottomActionBar(
          header: h,
          headerMaxHeight: maxHeight,
          children: _actions(),
        ),
      );

      testWidgets('a tall header takes at most a quarter of the screen in '
          'the fixed bar and scrolls; the actions stay visible', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          fixedWith(tall),
          scaffold: false,
          surfaceSize: _phone,
        );
        expect(tester.takeException(), isNull);
        final Rect back = _button(tester, 'Back');
        expect(back.bottom, lessThanOrEqualTo(_phone.height));
        final Rect viewport = tester.getRect(
          find.ancestor(
            of: find.byKey(tallKey),
            matching: find.byType(SingleChildScrollView),
          ),
        );
        expect(viewport.height, _phone.height / 4);
        expect(back.top - viewport.bottom, SDGANumbers.spacingXL);
        // Scrolls on its own, not with the content.
        final double top = tester.getRect(find.byKey(tallKey)).top;
        await tester.dragFrom(viewport.center, const Offset(0, -100));
        await tester.pumpAndSettle();
        expect(tester.getRect(find.byKey(tallKey)).top, top - 100);
        expect(find.byType(Scrollbar), findsOneWidget);
      });

      testWidgets('a short header does not scroll', (tester) async {
        await pumpSDGA(
          tester,
          fixedWith(const SizedBox(key: tallKey, height: 40)),
          scaffold: false,
          surfaceSize: _phone,
        );
        final Rect h = tester.getRect(find.byKey(tallKey));
        expect(h.height, 40);
        expect(_button(tester, 'Back').top - h.bottom, SDGANumbers.spacingXL);
      });

      testWidgets('can be set, or lifted with double.infinity', (tester) async {
        await pumpSDGA(
          tester,
          fixedWith(tall, maxHeight: 120),
          scaffold: false,
          surfaceSize: _phone,
        );
        expect(
          tester
              .getRect(
                find.ancestor(
                  of: find.byKey(tallKey),
                  matching: find.byType(SingleChildScrollView),
                ),
              )
              .height,
          120,
        );
        await pumpSDGA(
          tester,
          fixedWith(
            const SizedBox(key: tallKey, height: 300),
            maxHeight: double.infinity,
          ),
          scaffold: false,
          surfaceSize: _phone,
        );
        expect(find.byType(SingleChildScrollView), findsNothing);
        expect(tester.getRect(find.byKey(tallKey)).height, 300);
      });

      testWidgets('no limit by default in the inline bar', (tester) async {
        await pumpSDGA(
          tester,
          inline(h: const SizedBox(key: tallKey, width: 100, height: 300)),
          scaffold: false,
          surfaceSize: _phone,
        );
        expect(tester.getRect(find.byKey(tallKey)).height, 300);
        expect(
          find.ancestor(
            of: find.byKey(tallKey),
            matching: find.byType(SingleChildScrollView),
          ),
          findsNothing,
        );
      });
    });

    testWidgets('takes a checkbox in SliverFillRemaining', (tester) async {
      await pumpSDGA(
        tester,
        inline(h: SDGACheckboxFormField(labelText: 'I accept the terms')),
        scaffold: false,
        surfaceSize: _phone,
        textDirection: TextDirection.rtl,
      );
      expect(tester.takeException(), isNull);
      final Rect label = tester.getRect(find.text('I accept the terms'));
      expect(label.bottom, lessThan(_button(tester, 'Back').top));
      expect(_button(tester, 'Back').bottom, _phone.height - 16);
    });

    testWidgets('the fixed bar wraps it in its background and safe area', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        fixed(),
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
      expect(
        tester.getRect(find.byKey(headerKey)).top,
        bar.top + SDGANumbers.spacingLG,
      );
    });

    testWidgets('comes before the actions in focus and reading order', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SDGAScaffold(
          body: const SizedBox.expand(),
          bottomNavigationBar: SDGABottomActionBar(
            header: SDGACheckbox.layout(
              value: false,
              onChanged: (_) {},
              labelText: 'I reviewed the offer',
            ),
            children: _actions(back: 'Reject', next: 'Accept'),
          ),
        ),
        scaffold: false,
        surfaceSize: _phone,
      );
      final List<String> order = [
        for (final node in allSemanticsNodes(tester))
          if (const [
            'I reviewed the offer',
            'Reject',
            'Accept',
          ].contains(node.label))
            node.label,
      ];
      expect(order, ['I reviewed the offer', 'Reject', 'Accept']);

      // Tab goes to the checkbox, then Reject, then Accept.
      final List<Rect> focused = [];
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        focused.add(FocusManager.instance.primaryFocus!.rect);
      }
      final Rect checkbox = tester.getRect(
        find.byType(SDGACheckbox, skipOffstage: false),
      );
      expect(checkbox.overlaps(focused[0]), isTrue);
      expect(focused[1].center, _button(tester, 'Reject').center);
      expect(focused[2].center, _button(tester, 'Accept').center);
      handle.dispose();
    });

    testWidgets('validates an agreement in a Form, the error in the bar', (
      tester,
    ) async {
      final GlobalKey<FormState> formKey = GlobalKey<FormState>();
      var accepted = 0;
      await pumpSDGA(
        tester,
        Form(
          key: formKey,
          child: SDGAScaffold(
            body: const SizedBox.expand(),
            bottomNavigationBar: SDGABottomActionBar(
              header: SDGACheckboxFormField(
                labelText: 'I reviewed the offer',
                validator: (value) =>
                    value == true ? null : 'Confirm that you reviewed it',
              ),
              children: [
                SDGAButton(
                  style: SDGAButtonStyle.secondaryOutline,
                  onPressed: () {},
                  child: const Text('Reject'),
                ),
                SDGAButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) accepted++;
                  },
                  child: const Text('Accept'),
                ),
              ],
            ),
          ),
        ),
        scaffold: false,
        surfaceSize: _phone,
      );
      await tester.tap(find.text('Accept'));
      await tester.pump();
      expect(accepted, 0);
      final Finder error = find.text('Confirm that you reviewed it');
      expect(error, findsOneWidget);
      final Rect bar = tester.getRect(find.byType(SDGABottomActionBar));
      final Rect errorRect = tester.getRect(error);
      final Rect label = tester.getRect(find.text('I reviewed the offer'));
      expect(errorRect.top, greaterThanOrEqualTo(label.bottom));
      expect(errorRect.top, greaterThan(bar.top));
      expect(errorRect.bottom, lessThan(_button(tester, 'Reject').top));
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('I reviewed the offer'));
      await tester.pump();
      await tester.tap(find.text('Accept'));
      await tester.pump();
      expect(accepted, 1);
      expect(error, findsNothing);
    });
  });

  group('SDGABottomActionBar.inline header at a clamped width', () {
    testWidgets('measures a wrapping header at maxWidth', (tester) async {
      const Size window = Size(1280, 500);
      final String consent = List<String>.filled(40, 'agree').join(' ');
      await pumpSDGA(
        tester,
        SDGAScaffold(
          body: CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: SizedBox(height: 900)),
              SliverFillRemaining(
                hasScrollBody: false,
                child: SDGABottomActionBar.inline(
                  header: Text(consent),
                  children: _actions(),
                ),
              ),
            ],
          ),
        ),
        scaffold: false,
        surfaceSize: window,
      );
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -5000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getRect(find.text(consent)).width, lessThanOrEqualTo(480));
      expect(_button(tester, 'Next').bottom, window.height - 16);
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
