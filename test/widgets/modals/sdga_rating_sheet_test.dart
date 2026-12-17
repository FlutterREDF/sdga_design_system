import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

const _surface = Size(390, 700);

/// Opens [showSDGARatingSheet] and lets it settle.
Future<void> _open(
  WidgetTester tester, {
  bool commentEnabled = true,
  int? maxCommentLength,
  bool showSkipButton = true,
  Widget? title,
  Widget? description,
}) async {
  showSDGARatingSheet(
    context: scaffoldContext(tester),
    commentEnabled: commentEnabled,
    maxCommentLength: maxCommentLength,
    showSkipButton: showSkipButton,
    title: title,
    description: description,
  );
  await tester.pumpAndSettle();
}

/// Taps the [star]th star (1-based), counted from the start side.
Future<void> _tapStar(WidgetTester tester, int star) async {
  final Finder bar = find.byType(SDGARatingBar);
  final Rect rect = tester.getRect(bar);
  final bool rtl = Directionality.of(tester.element(bar)) == TextDirection.rtl;
  final double fromStart = rect.width * (star - 0.5) / 5;
  await tester.tapAt(
    Offset(
      rtl ? rect.right - fromStart : rect.left + fromStart,
      rect.center.dy,
    ),
  );
  await tester.pumpAndSettle();
}

/// The header close button, found by its [tooltip].
Finder _closeButton(String tooltip) => find.byWidgetPredicate(
  (widget) => widget is SDGAButton && widget.tooltip == tooltip,
);

SDGAButton _button(WidgetTester tester, String label) =>
    tester.widget<SDGAButton>(find.widgetWithText(SDGAButton, label));

void main() {
  group('showSDGARatingSheet', () {
    testWidgets('submit returns the stars and the trimmed comment', (
      tester,
    ) async {
      await pumpSDGA(tester, const SizedBox(), surfaceSize: _surface);
      SDGAServiceRating? rating;
      showSDGARatingSheet(
        context: scaffoldContext(tester),
      ).then((value) => rating = value);
      await tester.pumpAndSettle();

      await _tapStar(tester, 4);
      await tester.enterText(find.byType(EditableText), '  Quick service  ');
      await tester.tap(find.text('Submit rating'));
      await tester.pumpAndSettle();

      expect(
        rating,
        const SDGAServiceRating(stars: 4, comment: 'Quick service'),
      );
      expect(find.byType(SDGARatingSheet), findsNothing);
    });

    testWidgets('an empty comment is null', (tester) async {
      await pumpSDGA(tester, const SizedBox(), surfaceSize: _surface);
      SDGAServiceRating? rating;
      showSDGARatingSheet(
        context: scaffoldContext(tester),
      ).then((value) => rating = value);
      await tester.pumpAndSettle();
      await _tapStar(tester, 2);
      await tester.enterText(find.byType(EditableText), '   ');
      await tester.tap(find.text('Submit rating'));
      await tester.pumpAndSettle();
      expect(rating, const SDGAServiceRating(stars: 2));
    });

    for (final String how in ['barrier', 'close button', 'skip button']) {
      testWidgets('dismissing with the $how returns null', (tester) async {
        await pumpSDGA(tester, const SizedBox(), surfaceSize: _surface);
        bool done = false;
        SDGAServiceRating? rating = const SDGAServiceRating(stars: 1);
        showSDGARatingSheet(context: scaffoldContext(tester)).then((value) {
          done = true;
          rating = value;
        });
        await tester.pumpAndSettle();
        await _tapStar(tester, 5);
        switch (how) {
          case 'barrier':
            await tester.tapAt(const Offset(10, 10));
          case 'close button':
            await tester.tap(_closeButton('Close'));
          default:
            await tester.tap(find.text('Not now'));
        }
        await tester.pumpAndSettle();
        expect(done, isTrue);
        expect(rating, isNull);
      });
    }

    testWidgets('submit is disabled until a star is picked', (tester) async {
      await pumpSDGA(tester, const SizedBox(), surfaceSize: _surface);
      await _open(tester);
      expect(_button(tester, 'Submit rating').onPressed, isNull);
      await tester.tap(find.text('Submit rating'));
      await tester.pumpAndSettle();
      expect(find.byType(SDGARatingSheet), findsOneWidget);

      await _tapStar(tester, 1);
      expect(_button(tester, 'Submit rating').onPressed, isNotNull);
    });

    testWidgets('maxCommentLength limits the comment and shows a counter', (
      tester,
    ) async {
      await pumpSDGA(tester, const SizedBox(), surfaceSize: _surface);
      SDGAServiceRating? rating;
      showSDGARatingSheet(
        context: scaffoldContext(tester),
        maxCommentLength: 10,
      ).then((value) => rating = value);
      await tester.pumpAndSettle();
      await _tapStar(tester, 3);
      await tester.enterText(find.byType(EditableText), 'a' * 25);
      await tester.pump();
      expect(find.text('10/10'), findsOneWidget);
      await tester.tap(find.text('Submit rating'));
      await tester.pumpAndSettle();
      expect(rating!.comment, 'a' * 10);
    });

    testWidgets('commentEnabled: false hides the comment field', (
      tester,
    ) async {
      await pumpSDGA(tester, const SizedBox(), surfaceSize: _surface);
      SDGAServiceRating? rating;
      showSDGARatingSheet(
        context: scaffoldContext(tester),
        commentEnabled: false,
        showSkipButton: false,
      ).then((value) => rating = value);
      await tester.pumpAndSettle();
      expect(find.byType(SDGATextField), findsNothing);
      expect(find.text('Not now'), findsNothing);
      await _tapStar(tester, 5);
      await tester.tap(find.text('Submit rating'));
      await tester.pumpAndSettle();
      expect(rating, const SDGAServiceRating(stars: 5));
    });

    testWidgets('custom title and description replace the defaults', (
      tester,
    ) async {
      await pumpSDGA(tester, const SizedBox(), surfaceSize: _surface);
      await _open(
        tester,
        title: const Text('Rate your appointment'),
        description: const Text('How was your visit?'),
      );
      expect(find.text('Rate your appointment'), findsOneWidget);
      expect(find.text('How was your visit?'), findsOneWidget);
      expect(find.text('Rate the service'), findsNothing);
    });

    testWidgets('RTL: Arabic texts, and stars counted from the right', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        const SizedBox(),
        surfaceSize: _surface,
        textDirection: TextDirection.rtl,
      );
      SDGAServiceRating? rating;
      showSDGARatingSheet(
        context: scaffoldContext(tester),
      ).then((value) => rating = value);
      await tester.pumpAndSettle();
      expect(find.text('قيّم الخدمة'), findsOneWidget);
      expect(find.text('ما مدى رضاك عن هذه الخدمة؟'), findsOneWidget);
      expect(find.text('ملاحظات (اختياري)'), findsOneWidget);
      expect(find.text('ليس الآن'), findsOneWidget);
      // The close button is at the start (left) in RTL.
      expect(
        tester.getCenter(_closeButton('إغلاق')).dx,
        lessThan(_surface.width / 2),
      );
      await _tapStar(tester, 2);
      await tester.tap(find.text('إرسال التقييم'));
      await tester.pumpAndSettle();
      expect(rating, const SDGAServiceRating(stars: 2));
    });

    for (final config in SDGATestConfig.all) {
      testWidgets('renders without errors ($config)', (tester) async {
        await pumpSDGA(
          tester,
          const SizedBox(),
          surfaceSize: _surface,
          brightness: config.brightness,
          textDirection: config.textDirection,
        );
        await _open(tester);
        expect(tester.takeException(), isNull);
        final SDGAColorScheme colors = colorsOf(tester);
        final Finder description = find.text(
          config.textDirection == TextDirection.rtl
              ? 'ما مدى رضاك عن هذه الخدمة؟'
              : 'How satisfied are you with this service?',
        );
        final RenderParagraph paragraph = tester.renderObject(description);
        expect(paragraph.text.style!.color, colors.texts.defaultColor);
        expect(paragraph.textAlign, TextAlign.center);
      });
    }

    testWidgets('the stars are announced with a label and a value', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSDGA(tester, const SizedBox(), surfaceSize: _surface);
      await _open(tester);

      // What a screen reader announces: the bar merged with its label.
      SemanticsData data = tester
          .getSemantics(find.byType(SDGARatingBar))
          .getSemanticsData();
      expect(data.label, 'Rating');
      expect(data.value, 'Not rated');
      expect(data.increasedValue, '1 of 5 stars');
      expect(data.hasFlag(SemanticsFlag.isSlider), isTrue);
      expect(data.hasAction(SemanticsAction.increase), isTrue);
      expect(data.hasAction(SemanticsAction.decrease), isFalse);
      await _tapStar(tester, 3);
      data = tester.getSemantics(find.byType(SDGARatingBar)).getSemanticsData();
      expect(data.label, 'Rating');
      expect(data.value, '3 of 5 stars');
      // The ratings an increase or a decrease gives use the same wording.
      expect(data.increasedValue, '4 of 5 stars');
      expect(data.decreasedValue, '2 of 5 stars');

      // The title is a heading.
      expect(
        tester.getSemantics(find.text('Rate the service')),
        matchesSemantics(label: 'Rate the service', isHeader: true),
      );
      // The close button is announced with its tooltip.
      expect(
        tester.getSemantics(_closeButton('Close')).getSemanticsData().tooltip,
        'Close',
      );
      handle.dispose();
    });

    testWidgets('the stars can be changed with semantics actions', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSDGA(tester, const SizedBox(), surfaceSize: _surface);
      await _open(tester);
      final SemanticsNode node = tester.getSemantics(
        find.byType(SDGARatingBar),
      );
      tester.binding.pipelineOwner.semanticsOwner!.performAction(
        node.id,
        SemanticsAction.increase,
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .getSemantics(find.byType(SDGARatingBar))
            .getSemanticsData()
            .value,
        '1 of 5 stars',
      );
      expect(_button(tester, 'Submit rating').onPressed, isNotNull);
      handle.dispose();
    });

    testWidgets('large text scale: no overflow, submit stays visible', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        const SizedBox(),
        surfaceSize: _surface,
        mediaQuery: (data) =>
            data.copyWith(textScaler: const TextScaler.linear(2)),
      );
      await _open(tester, maxCommentLength: 200);
      expect(tester.takeException(), isNull);
      expect(find.text('Submit rating').hitTestable(), findsOneWidget);
      expect(
        tester.getRect(find.widgetWithText(SDGAButton, 'Not now')).bottom,
        lessThanOrEqualTo(_surface.height),
      );
    });

    testWidgets('the buttons stay above the keyboard', (tester) async {
      await pumpSDGA(tester, const SizedBox(), surfaceSize: _surface);
      await _open(tester);
      // The user taps the comment field, then the keyboard opens.
      await tester.tap(find.byType(SDGATextField));
      await tester.pump();
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.widgetWithText(SDGAButton, 'Not now')).bottom,
        lessThanOrEqualTo(_surface.height - 300),
      );
      expect(find.byType(SDGATextField).hitTestable(), findsOneWidget);
    });
  });

  group('SDGARatingSheet', () {
    testWidgets('onSubmit and onSkip replace popping', (tester) async {
      final List<Object?> calls = [];
      await pumpSDGA(
        tester,
        SingleChildScrollView(
          child: SDGARatingSheet(
            showCloseButton: false,
            commentEnabled: false,
            onSubmit: calls.add,
            onSkip: () => calls.add('skip'),
          ),
        ),
        surfaceSize: _surface,
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(SDGAButton), findsNWidgets(2)); // no close button
      await _tapStar(tester, 4);
      await tester.tap(find.text('Submit rating'));
      await tester.tap(find.text('Not now'));
      await tester.pump();
      expect(calls, [const SDGAServiceRating(stars: 4), 'skip']);
      expect(find.byType(SDGARatingSheet), findsOneWidget);
    });

    test('SDGAServiceRating equality and toString', () {
      const a = SDGAServiceRating(stars: 3, comment: 'ok');
      expect(a, const SDGAServiceRating(stars: 3, comment: 'ok'));
      expect(a, isNot(const SDGAServiceRating(stars: 3)));
      expect(
        a.hashCode,
        const SDGAServiceRating(stars: 3, comment: 'ok').hashCode,
      );
      expect(a.toString(), 'SDGAServiceRating(stars: 3, comment: ok)');
    });

    test('localized texts', () {
      const en = SDGALocalizationsEn();
      expect(en.ratingSheetTitle, 'Rate the service');
      expect(en.ratingSheetRatingValue(0), 'Not rated');
      expect(en.ratingSheetRatingValue(1), '1 of 5 stars');
      expect(en.ratingSheetRatingValue(4), '4 of 5 stars');
      expect(en.ratingSheetSubmitLabel, 'Submit rating');
      const ar = SDGALocalizationsAr();
      expect(ar.ratingSheetTitle, 'قيّم الخدمة');
      expect(ar.ratingSheetRatingValue(0), 'بدون تقييم');
      expect(ar.ratingSheetRatingValue(1), 'نجمة واحدة من 5');
      expect(ar.ratingSheetRatingValue(2), 'نجمتان من 5');
      expect(ar.ratingSheetRatingValue(4), '4 نجوم من 5');
      expect(ar.ratingSheetSubmitLabel, 'إرسال التقييم');
      expect(ar.ratingSheetSkipLabel, 'ليس الآن');
    });
  });
}
