import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

const Map<TextDirection, String> _closeLabels = {
  TextDirection.ltr: 'Close',
  TextDirection.rtl: 'إغلاق',
};

void main() {
  testWidgets(
    'dialog semantics roles and labels use defaultTargetPlatform, not Theme.platform',
    (tester) async {
      final handle = tester.ensureSemantics();
      // Theme says iOS; the test device is Android.
      await pumpSDGA(tester, const SizedBox(), platform: TargetPlatform.iOS);
      final ctx = scaffoldContext(tester);

      showSDGADialog<void>(
        context: ctx,
        builder: (_) =>
            const SDGAAlertDialog(title: Text('T'), content: Text('C')),
      );
      await tester.pumpAndSettle();
      var nodes = allSemanticsNodes(tester).map((n) => n.getSemanticsData());
      expect(nodes.map((d) => d.role), contains(SemanticsRole.alertDialog));
      expect(nodes.map((d) => d.label), contains('Alert'));
      Navigator.pop(ctx);
      await tester.pumpAndSettle();

      showSDGADialog<void>(
        context: ctx,
        builder: (_) => const SDGASimpleDialog(title: Text('S')),
      );
      await tester.pumpAndSettle();
      nodes = allSemanticsNodes(tester).map((n) => n.getSemanticsData());
      expect(nodes.map((d) => d.role), contains(SemanticsRole.dialog));
      expect(nodes.map((d) => d.label), contains('Dialog'));
      handle.dispose();
    },
  );

  reviewTestWidgets(
    'Overlays L8: SDGAContentDialog close button does not overlap the title',
    (tester) async {
      await pumpSDGA(
        tester,
        const SizedBox(),
        surfaceSize: const Size(400, 800),
      );
      showSDGADialog<void>(
        context: scaffoldContext(tester),
        builder: (_) => const SDGAContentDialog(
          showCloseButton: true,
          title: Text(
            'A fairly long confirmation title that wraps over several lines',
          ),
          child: Text('Body'),
        ),
      );
      await tester.pumpAndSettle();
      final title = tester.getRect(find.textContaining('A fairly long'));
      final close = tester.getRect(find.byType(SDGAButton));
      expect(title.right, lessThanOrEqualTo(close.left));
    },
  );

  reviewTestWidgets(
    'Overlays L9: disabled SDGASimpleDialogOption uses the disabled text colour',
    (tester) async {
      await pumpSDGA(
        tester,
        const SDGASimpleDialogOption(child: Text('Unavailable')),
      );
      final style = tester
          .widget<RichText>(
            find.descendant(
              of: find.text('Unavailable'),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style;
      expect(style?.color, colorsOf(tester).globals.textDefaultDisabled);
    },
  );

  testWidgets('enabled SDGASimpleDialogOption uses the default text colour', (
    tester,
  ) async {
    await pumpSDGA(
      tester,
      SDGASimpleDialogOption(onPressed: () {}, child: const Text('Option')),
    );
    final style = tester
        .widget<RichText>(
          find.descendant(
            of: find.text('Option'),
            matching: find.byType(RichText),
          ),
        )
        .text
        .style;
    expect(style?.color, colorsOf(tester).texts.defaultColor);
  });

  group('showSDGADialog requestFocus', () {
    Future<FocusNode> pumpFocused(WidgetTester tester) async {
      final node = FocusNode(debugLabel: 'behind');
      addTearDown(node.dispose);
      await pumpSDGA(tester, Focus(focusNode: node, child: const Text('x')));
      node.requestFocus();
      await tester.pump();
      expect(node.hasFocus, isTrue);
      return node;
    }

    testWidgets('defaults to taking focus from the page behind', (
      tester,
    ) async {
      final node = await pumpFocused(tester);
      showSDGADialog<void>(
        context: scaffoldContext(tester),
        builder: (_) => const SDGAAlertDialog(title: Text('T')),
      );
      await tester.pumpAndSettle();
      expect(node.hasFocus, isFalse);
    });

    testWidgets('false leaves focus on the page behind', (tester) async {
      final node = await pumpFocused(tester);
      showSDGADialog<void>(
        context: scaffoldContext(tester),
        requestFocus: false,
        builder: (_) => const SDGAAlertDialog(title: Text('T')),
      );
      await tester.pumpAndSettle();
      expect(find.text('T'), findsOneWidget);
      expect(node.hasFocus, isTrue);
    });
  });

  group('SDGAAlertDialog with only actions', () {
    for (final scrollable in [false, true]) {
      testWidgets('keeps just the dialog padding above the actions '
          '(scrollable: $scrollable)', (tester) async {
        await pumpSDGA(tester, const SizedBox());
        showSDGADialog<void>(
          context: scaffoldContext(tester),
          builder: (_) => SDGAAlertDialog(
            showCloseButton: false,
            scrollable: scrollable,
            actions: const [SizedBox(key: Key('action'), height: 40)],
          ),
        );
        await tester.pumpAndSettle();
        final card = find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).boxShadow ==
                  SDGAShadows.shadow3XL,
        );
        final double gap =
            tester.getTopLeft(find.byKey(const Key('action'))).dy -
            tester.getTopLeft(card).dy;
        expect(gap, SDGANumbers.spacing3XL);
      });
    }

    testWidgets('a scrollable dialog with only an icon shows the icon', (
      tester,
    ) async {
      await pumpSDGA(tester, const SizedBox());
      showSDGADialog<void>(
        context: scaffoldContext(tester),
        builder: (_) => const SDGAAlertDialog(
          showCloseButton: false,
          scrollable: true,
          icon: Icon(Icons.info, key: Key('icon')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('icon')), findsOneWidget);
    });
  });

  group('dialog constraints', () {
    // The decorated card that SDGADialog draws.
    final card = find.byWidgetPredicate(
      (w) =>
          w is DecoratedBox &&
          w.decoration is BoxDecoration &&
          (w.decoration as BoxDecoration).boxShadow == SDGAShadows.shadow3XL,
    );
    const long =
        'A long dialog body that is much wider than any dialog would '
        'ever be allowed to grow on a desktop screen, so it has to wrap.';

    Future<Size> show(WidgetTester tester, Widget dialog) async {
      await pumpSDGA(
        tester,
        const SizedBox(),
        surfaceSize: const Size(1200, 800),
      );
      showSDGADialog<void>(
        context: scaffoldContext(tester),
        builder: (_) => dialog,
      );
      await tester.pumpAndSettle();
      return tester.getSize(card);
    }

    testWidgets('SDGADialog defaults to a 280px minimum width', (tester) async {
      final size = await show(tester, const SDGADialog(child: SizedBox()));
      expect(size.width, 280);
    });

    testWidgets('SDGADialog applies constraints', (tester) async {
      final size = await show(
        tester,
        const SDGADialog(
          constraints: BoxConstraints(minWidth: 320, minHeight: 200),
          child: SizedBox(),
        ),
      );
      expect(size, const Size(320, 200));
    });

    testWidgets('SDGAAlertDialog passes constraints through', (tester) async {
      final size = await show(
        tester,
        const SDGAAlertDialog(
          showCloseButton: false,
          constraints: BoxConstraints(maxWidth: 360),
          content: Text(long),
        ),
      );
      expect(size.width, 360);
    });

    testWidgets('SDGASimpleDialog keeps its 280px minimum by default', (
      tester,
    ) async {
      final size = await show(tester, const SDGASimpleDialog(title: Text('S')));
      expect(size.width, 280);
    });

    testWidgets('SDGASimpleDialog passes constraints through', (tester) async {
      final size = await show(
        tester,
        const SDGASimpleDialog(
          title: Text('S'),
          constraints: BoxConstraints(minWidth: 400),
        ),
      );
      expect(size.width, 400);
    });

    testWidgets('SDGAContentDialog keeps its 560px maximum by default', (
      tester,
    ) async {
      final size = await show(
        tester,
        const SDGAContentDialog(child: Text(long)),
      );
      expect(size.width, 560);
    });

    testWidgets('SDGAContentDialog constraints replace the default range', (
      tester,
    ) async {
      final size = await show(
        tester,
        const SDGAContentDialog(
          constraints: BoxConstraints(maxWidth: 700),
          child: Text(long),
        ),
      );
      expect(size.width, 700);
    });
  });

  for (final MapEntry(key: direction, value: close) in _closeLabels.entries) {
    for (final (String name, Widget dialog) in [
      ('SDGAAlertDialog', const SDGAAlertDialog(title: Text('T'))),
      (
        'SDGAContentDialog',
        const SDGAContentDialog(showCloseButton: true, child: Text('C')),
      ),
    ]) {
      testWidgets('$name close button is announced as "$close" once '
          '(${direction.name})', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpSDGA(tester, const SizedBox(), textDirection: direction);
        showSDGADialog<void>(
          context: scaffoldContext(tester),
          builder: (_) => dialog,
        );
        await tester.pumpAndSettle();
        final node = tester.getSemantics(find.byType(SDGAButton));
        expect(node, containsSemantics(isButton: true, tooltip: close));
        // The tooltip names the button; no extra label repeats it.
        expect(node.label, isEmpty);
        handle.dispose();
      });
    }
  }
}
