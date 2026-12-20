import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../../helpers/helpers.dart';

const double _kHeight = 200;

List<Widget> _slides([int count = 4]) => [
  for (int i = 0; i < count; i++)
    ColoredBox(
      color: const Color(0xFF888888),
      child: Center(child: Text('Slide $i')),
    ),
];

SDGACarousel _carousel({
  int count = 4,
  SDGACarouselStyle style = SDGACarouselStyle.dots,
  ValueChanged<int>? onPageChanged,
  bool loop = false,
  bool autoPlay = false,
  PageController? controller,
  SDGACarouselLabelBuilder? semanticLabelBuilder,
}) => SDGACarousel(
  height: _kHeight,
  style: style,
  loop: loop,
  autoPlay: autoPlay,
  controller: controller,
  onPageChanged: onPageChanged,
  semanticLabelBuilder: semanticLabelBuilder,
  children: _slides(count),
);

Future<void> _pump(
  WidgetTester tester,
  Widget carousel, {
  TextDirection? textDirection,
  Brightness brightness = Brightness.light,
  bool disableAnimations = false,
}) => pumpSDGA(
  tester,
  Center(child: carousel),
  textDirection: textDirection,
  brightness: brightness,
  surfaceSize: const Size(800, 600),
  mediaQuery: disableAnimations
      ? (data) => data.copyWith(disableAnimations: true)
      : null,
);

Finder _arrow(SDGACarouselArrowDirection direction) => find.byWidgetPredicate(
  (w) => w is SDGACarouselArrow && w.direction == direction,
);

final Finder _previousArrow = _arrow(SDGACarouselArrowDirection.previous);
final Finder _nextArrow = _arrow(SDGACarouselArrowDirection.next);

int _currentIndex(WidgetTester tester) => tester
    .widget<SDGACarouselIndicator>(find.byType(SDGACarouselIndicator))
    .currentIndex;

Color? _dotColor(WidgetTester tester, int index) {
  final container = tester.widget<AnimatedContainer>(
    find
        .descendant(
          of: find.byType(SDGACarouselIndicator),
          matching: find.byType(AnimatedContainer),
        )
        .at(index),
  );
  return (container.decoration! as ShapeDecoration).color;
}

void main() {
  group('styles', () {
    testWidgets('dots shows the indicator below the slides, no arrows', (
      tester,
    ) async {
      await _pump(tester, _carousel());
      expect(find.byType(SDGACarouselIndicator), findsOneWidget);
      expect(find.byType(SDGACarouselArrow), findsNothing);
      final carousel = tester.getRect(find.byType(SDGACarousel));
      final slides = tester.getRect(find.byType(PageView));
      expect(slides.top - carousel.top, 32);
      expect(slides.left - carousel.left, 24);
      expect(slides.height, _kHeight);
      final indicator = tester.getRect(find.byType(SDGACarouselIndicator));
      expect(indicator.top - slides.bottom, 24);
      // 4 dots of 12px, 8px apart, inside 12px padding.
      expect(indicator.size, const Size(4 * 12 + 3 * 8 + 24, 36));
      expect(carousel.bottom - indicator.bottom, 32);
    });

    testWidgets('arrows shows two arrows 44px from the slides, no dots', (
      tester,
    ) async {
      await _pump(tester, _carousel(style: SDGACarouselStyle.arrows));
      expect(find.byType(SDGACarouselIndicator), findsNothing);
      expect(find.byType(SDGACarouselArrow), findsNWidgets(2));
      final carousel = tester.getRect(find.byType(SDGACarousel));
      final previous = tester.getRect(_previousArrow);
      final next = tester.getRect(_nextArrow);
      final slides = tester.getRect(find.byType(PageView));
      expect(previous.left - carousel.left, 24);
      expect(slides.left - previous.right, 44);
      expect(next.left - slides.right, 44);
      expect(carousel.right - next.right, 24);
      expect(previous.center.dy, slides.center.dy);
      expect(previous.size, const Size.square(48));
    });

    testWidgets('dotsOnly has no outer padding and a compact indicator', (
      tester,
    ) async {
      await _pump(tester, _carousel(style: SDGACarouselStyle.dotsOnly));
      final carousel = tester.getRect(find.byType(SDGACarousel));
      final slides = tester.getRect(find.byType(PageView));
      expect(slides.topLeft, carousel.topLeft);
      expect(slides.width, carousel.width);
      final indicator = tester.getRect(find.byType(SDGACarouselIndicator));
      expect(indicator.height, 20);
      expect(indicator.bottom, carousel.bottom);
    });

    testWidgets('padding overrides the default', (tester) async {
      await _pump(
        tester,
        SDGACarousel(
          height: _kHeight,
          padding: EdgeInsets.zero,
          children: _slides(),
        ),
      );
      expect(
        tester.getTopLeft(find.byType(PageView)),
        tester.getTopLeft(find.byType(SDGACarousel)),
      );
    });

    testWidgets('builder builds slides on demand', (tester) async {
      final built = <int>{};
      await _pump(
        tester,
        SDGACarousel.builder(
          height: _kHeight,
          itemCount: 100,
          itemBuilder: (context, index) {
            built.add(index);
            return Text('Item $index');
          },
        ),
      );
      expect(find.text('Item 0'), findsOneWidget);
      expect(built.length, lessThan(5));
    });

    testWidgets('fills a bounded parent when height is null', (tester) async {
      await _pump(
        tester,
        SizedBox(height: 400, child: SDGACarousel(children: _slides())),
      );
      // 400 - 2 * 32 padding - 24 gap - 36 indicator.
      expect(tester.getSize(find.byType(PageView)).height, 276);
      expect(tester.takeException(), isNull);
    });
  });

  group('navigation', () {
    testWidgets('swiping moves to the next slide', (tester) async {
      final pages = <int>[];
      await _pump(tester, _carousel(onPageChanged: pages.add));
      await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
      await tester.pumpAndSettle();
      expect(pages, [1]);
      expect(_currentIndex(tester), 1);
      expect(find.text('Slide 1'), findsOneWidget);
    });

    testWidgets('arrows move between slides and disable at the ends', (
      tester,
    ) async {
      final pages = <int>[];
      await _pump(
        tester,
        _carousel(
          count: 3,
          style: SDGACarouselStyle.arrows,
          onPageChanged: pages.add,
        ),
      );
      SDGACarouselArrow arrow(Finder f) => tester.widget<SDGACarouselArrow>(f);
      expect(arrow(_previousArrow).onPressed, isNull);
      expect(arrow(_nextArrow).onPressed, isNotNull);

      await tester.tap(_nextArrow);
      await tester.pumpAndSettle();
      await tester.tap(_nextArrow);
      await tester.pumpAndSettle();
      expect(pages, [1, 2]);
      expect(find.text('Slide 2'), findsOneWidget);
      expect(arrow(_nextArrow).onPressed, isNull);
      expect(arrow(_previousArrow).onPressed, isNotNull);

      await tester.tap(_previousArrow);
      await tester.pumpAndSettle();
      expect(pages, [1, 2, 1]);
    });

    testWidgets('loop wraps the arrows around', (tester) async {
      final pages = <int>[];
      await _pump(
        tester,
        _carousel(
          count: 3,
          style: SDGACarouselStyle.arrows,
          loop: true,
          onPageChanged: pages.add,
        ),
      );
      expect(
        tester.widget<SDGACarouselArrow>(_previousArrow).onPressed,
        isNotNull,
      );
      await tester.tap(_previousArrow);
      await tester.pumpAndSettle();
      expect(pages.last, 2);
      await tester.tap(_nextArrow);
      await tester.pumpAndSettle();
      expect(pages.last, 0);
    });

    testWidgets('tapping a dot goes to that slide', (tester) async {
      await _pump(tester, _carousel());
      final dots = find.descendant(
        of: find.byType(SDGACarouselIndicator),
        matching: find.byType(AnimatedContainer),
      );
      await tester.tap(dots.at(3));
      await tester.pumpAndSettle();
      expect(_currentIndex(tester), 3);
      expect(find.text('Slide 3'), findsOneWidget);
    });

    testWidgets('a controller moves the carousel and the dots follow', (
      tester,
    ) async {
      final controller = PageController(initialPage: 2);
      addTearDown(controller.dispose);
      await _pump(tester, _carousel(controller: controller));
      expect(_currentIndex(tester), 2);
      controller.jumpToPage(0);
      await tester.pump();
      expect(_currentIndex(tester), 0);
    });

    testWidgets('the arrow keys move between slides when focused', (
      tester,
    ) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await _pump(
        tester,
        SDGACarousel(
          height: _kHeight,
          focusNode: focusNode,
          children: _slides(),
        ),
      );
      // Not focused: keys do nothing.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(_currentIndex(tester), 0);

      focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(_currentIndex(tester), 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(_currentIndex(tester), 0);
    });

    testWidgets('the carousel is a focus stop with a focus ring', (
      tester,
    ) async {
      await _pump(tester, _carousel());
      BoxBorder? ring() =>
          (tester
                      .widget<DecoratedBox>(
                        find.descendant(
                          of: find.byType(SDGACarousel),
                          matching: find.byWidgetPredicate(
                            (w) =>
                                w is DecoratedBox &&
                                w.position == DecorationPosition.foreground,
                          ),
                        ),
                      )
                      .decoration
                  as BoxDecoration)
              .border;
      expect(ring(), isNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        ring(),
        Border.all(color: colorsOf(tester).borders.black, width: 2),
      );
      // Showing the ring keeps the PageView (and its position).
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(_currentIndex(tester), 1);
      expect(find.text('Slide 1'), findsOneWidget);
    });

    testWidgets('arrows are focusable and activate with Enter', (tester) async {
      await _pump(tester, _carousel(style: SDGACarouselStyle.arrows));
      // Tab order: carousel, previous (disabled, skipped), next.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus!.context!;
      expect(
        find.ancestor(
          of: find.byElementPredicate((e) => e == focused),
          matching: _nextArrow,
        ),
        findsOneWidget,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.text('Slide 1'), findsOneWidget);
    });

    testWidgets('the arrow keys still work once an arrow has focus', (
      tester,
    ) async {
      await _pump(tester, _carousel(style: SDGACarouselStyle.arrows));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.text('Slide 1'), findsOneWidget);
    });

    testWidgets('a text field in a slide keeps the arrow keys', (tester) async {
      final textController = TextEditingController(text: 'abc');
      addTearDown(textController.dispose);
      final pages = <int>[];
      await _pump(
        tester,
        SDGACarousel(
          height: _kHeight,
          onPageChanged: pages.add,
          children: [
            Center(
              child: SizedBox(
                width: 200,
                child: TextField(controller: textController),
              ),
            ),
            ..._slides(3),
          ],
        ),
      );
      await tester.tap(find.byType(TextField));
      await tester.pump();
      textController.selection = const TextSelection.collapsed(offset: 0);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(textController.selection.baseOffset, 1);
      expect(pages, isEmpty);
      expect(_currentIndex(tester), 0);
    });

    testWidgets('the arrow keys are ignored with no slide to go to', (
      tester,
    ) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      final controller = PageController(initialPage: 3);
      addTearDown(controller.dispose);
      final keys = <LogicalKeyboardKey>[];
      await _pump(
        tester,
        Focus(
          // Records the keys the carousel lets through.
          onKeyEvent: (node, event) {
            if (event is KeyDownEvent) keys.add(event.logicalKey);
            return KeyEventResult.ignored;
          },
          child: SDGACarousel(
            height: _kHeight,
            controller: controller,
            focusNode: focusNode,
            children: _slides(),
          ),
        ),
      );
      focusNode.requestFocus();
      await tester.pump();
      expect(_currentIndex(tester), 3);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(keys, [LogicalKeyboardKey.arrowRight]);
      expect(_currentIndex(tester), 3);
      // A key that moves the carousel is handled.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(keys, [LogicalKeyboardKey.arrowRight]);
      expect(_currentIndex(tester), 2);
    });

    testWidgets('swapping in a controller keeps the dots on the page', (
      tester,
    ) async {
      await _pump(tester, _carousel());
      await tester.tap(
        find
            .descendant(
              of: find.byType(SDGACarouselIndicator),
              matching: find.byType(AnimatedContainer),
            )
            .at(1),
      );
      await tester.pumpAndSettle();
      expect(_currentIndex(tester), 1);
      final controller = PageController(initialPage: 2);
      addTearDown(controller.dispose);
      await _pump(tester, _carousel(controller: controller));
      await tester.pumpAndSettle();
      expect(_currentIndex(tester), controller.page!.round());
      expect(find.text('Slide ${controller.page!.round()}'), findsOneWidget);
      // And back to the carousel's own controller.
      await _pump(tester, _carousel());
      await tester.pumpAndSettle();
      final ownController = tester
          .widget<PageView>(find.byType(PageView))
          .controller!;
      expect(_currentIndex(tester), ownController.page!.round());
    });

    testWidgets('swapping the focus node moves the arrow keys to it', (
      tester,
    ) async {
      await _pump(tester, SDGACarousel(height: _kHeight, children: _slides()));
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await _pump(
        tester,
        SDGACarousel(
          height: _kHeight,
          focusNode: focusNode,
          children: _slides(),
        ),
      );
      focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(_currentIndex(tester), 1);
      // Back to the carousel's own node, which is a focus stop again.
      await _pump(tester, SDGACarousel(height: _kHeight, children: _slides()));
      expect(focusNode.hasFocus, isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(_currentIndex(tester), 2);
    });
  });

  group('auto-play', () {
    testWidgets('advances every interval and wraps to the first slide', (
      tester,
    ) async {
      final pages = <int>[];
      await _pump(
        tester,
        _carousel(count: 3, autoPlay: true, onPageChanged: pages.add),
      );
      await tester.pump(const Duration(seconds: 4));
      expect(pages, isEmpty);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(pages, [1]);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(pages, [1, 2]);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(pages.last, 0);
      expect(_currentIndex(tester), 0);
    });

    testWidgets('pauses while a pointer is down and resumes after', (
      tester,
    ) async {
      final pages = <int>[];
      await _pump(tester, _carousel(autoPlay: true, onPageChanged: pages.add));
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(PageView)),
      );
      await tester.pump(const Duration(seconds: 12));
      expect(pages, isEmpty);
      await gesture.up();
      await tester.pump(const Duration(seconds: 4));
      expect(pages, isEmpty);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(pages, [1]);
    });

    testWidgets('pauses while the user drags', (tester) async {
      final pages = <int>[];
      await _pump(tester, _carousel(autoPlay: true, onPageChanged: pages.add));
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(PageView)),
      );
      await gesture.moveBy(const Offset(-30, 0));
      await tester.pump();
      await gesture.moveBy(const Offset(-30, 0));
      await tester.pump(const Duration(seconds: 10));
      expect(pages, isEmpty);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(pages, isEmpty, reason: 'a short drag snaps back');
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(pages, [1]);
    });

    testWidgets('pauses while the mouse is over the carousel', (tester) async {
      final pages = <int>[];
      await _pump(tester, _carousel(autoPlay: true, onPageChanged: pages.add));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byType(PageView)));
      await tester.pump(const Duration(seconds: 10));
      expect(pages, isEmpty);
      await mouse.moveTo(Offset.zero);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(pages, [1]);
    });

    testWidgets('pauses while focus is inside the carousel', (tester) async {
      final pages = <int>[];
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await _pump(
        tester,
        SDGACarousel(
          height: _kHeight,
          autoPlay: true,
          focusNode: focusNode,
          onPageChanged: pages.add,
          children: _slides(),
        ),
      );
      focusNode.requestFocus();
      await tester.pump(const Duration(seconds: 10));
      expect(pages, isEmpty);
      focusNode.unfocus();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(pages, [1]);
    });

    testWidgets('resumes when a focused focusNode is swapped for another', (
      tester,
    ) async {
      final pages = <int>[];
      final first = FocusNode();
      final second = FocusNode();
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      Widget carousel(FocusNode node) => SDGACarousel(
        height: _kHeight,
        autoPlay: true,
        focusNode: node,
        onPageChanged: pages.add,
        children: _slides(),
      );
      await _pump(tester, carousel(first));
      first.requestFocus();
      await tester.pump(const Duration(seconds: 10));
      expect(pages, isEmpty);
      await _pump(tester, carousel(second));
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(pages, [1]);
    });

    testWidgets('a manual page change restarts the interval', (tester) async {
      final pages = <int>[];
      await _pump(
        tester,
        _carousel(
          autoPlay: true,
          style: SDGACarouselStyle.arrows,
          onPageChanged: pages.add,
        ),
      );
      await tester.pump(const Duration(seconds: 4));
      await tester.tap(_nextArrow);
      await tester.pumpAndSettle();
      expect(pages, [1]);
      await tester.pump(const Duration(seconds: 4));
      expect(pages, [1]);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(pages, [1, 2]);
    });

    testWidgets('is off when animations are disabled', (tester) async {
      final pages = <int>[];
      await _pump(
        tester,
        _carousel(autoPlay: true, onPageChanged: pages.add),
        disableAnimations: true,
      );
      await tester.pump(const Duration(seconds: 30));
      expect(pages, isEmpty);
    });

    testWidgets('leaves no timer pending once removed', (tester) async {
      await _pump(tester, _carousel(autoPlay: true));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpWidget(const SizedBox());
      // The test framework fails the test if a Timer is still pending.
    });

    testWidgets('pauses while another route covers the carousel', (
      tester,
    ) async {
      final pages = <int>[];
      await _pump(tester, _carousel(autoPlay: true, onPageChanged: pages.add));
      await tester.pump(const Duration(seconds: 3));
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.push(MaterialPageRoute<void>(builder: (_) => const SizedBox()));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 30));
      expect(pages, isEmpty);
      navigator.pop();
      await tester.pumpAndSettle();
      // The interval starts again rather than firing at once.
      await tester.pump(const Duration(seconds: 4));
      expect(pages, isEmpty);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(pages, [1]);
    });

    testWidgets('pauses while TickerMode is disabled', (tester) async {
      final pages = <int>[];
      Widget build(bool enabled) => TickerMode(
        enabled: enabled,
        child: _carousel(autoPlay: true, onPageChanged: pages.add),
      );
      await _pump(tester, build(false));
      await tester.pump(const Duration(seconds: 30));
      expect(pages, isEmpty);
      await _pump(tester, build(true));
      await tester.pump(const Duration(seconds: 4));
      expect(pages, isEmpty);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(pages, [1]);
    });

    testWidgets('turning autoPlay off stops it', (tester) async {
      final pages = <int>[];
      Widget build(bool autoPlay) =>
          _carousel(autoPlay: autoPlay, onPageChanged: pages.add);
      await _pump(tester, build(true));
      await _pump(tester, build(false));
      await tester.pump(const Duration(seconds: 30));
      expect(pages, isEmpty);
    });
  });

  group('reduced motion', () {
    testWidgets('arrows jump to the next slide without animating', (
      tester,
    ) async {
      final pages = <int>[];
      await _pump(
        tester,
        _carousel(style: SDGACarouselStyle.arrows, onPageChanged: pages.add),
        disableAnimations: true,
      );
      await tester.tap(_nextArrow);
      await tester.pump();
      // No time has passed, so only a jump can have moved the page.
      expect(pages, [1]);
      expect(
        tester.getTopLeft(find.text('Slide 1')).dx,
        lessThan(tester.getCenter(find.byType(PageView)).dx),
      );
      expect(find.text('Slide 0'), findsNothing);
    });

    testWidgets('the selected dot changes colour at once', (tester) async {
      await _pump(tester, _carousel(), disableAnimations: true);
      final container = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer).first,
      );
      expect(container.duration, Duration.zero);
    });
  });

  group('RTL', () {
    testWidgets('the next arrow is on the left and points left', (
      tester,
    ) async {
      await _pump(
        tester,
        _carousel(style: SDGACarouselStyle.arrows),
        textDirection: TextDirection.rtl,
      );
      final previous = tester.getRect(_previousArrow);
      final next = tester.getRect(_nextArrow);
      expect(next.left, lessThan(previous.left));
      final Finder nextIcon = find.descendant(
        of: _nextArrow,
        matching: find.byIcon(SDGAIconsStroke.arrowRight01),
      );
      final Finder previousIcon = find.descendant(
        of: _previousArrow,
        matching: find.byIcon(SDGAIconsStroke.arrowLeft01),
      );
      expect(nextIcon, findsOneWidget);
      expect(previousIcon, findsOneWidget);
      expect(isMirrored(tester, nextIcon), isTrue);
      expect(isMirrored(tester, previousIcon), isTrue);
    });

    testWidgets('LTR arrows point the other way', (tester) async {
      await _pump(tester, _carousel(style: SDGACarouselStyle.arrows));
      final Finder nextIcon = find.descendant(
        of: _nextArrow,
        matching: find.byIcon(SDGAIconsStroke.arrowRight01),
      );
      expect(nextIcon, findsOneWidget);
      expect(isMirrored(tester, nextIcon), isFalse);
    });

    testWidgets('swiping right moves to the next slide', (tester) async {
      final pages = <int>[];
      await _pump(
        tester,
        _carousel(onPageChanged: pages.add),
        textDirection: TextDirection.rtl,
      );
      await tester.fling(find.byType(PageView), const Offset(400, 0), 1000);
      await tester.pumpAndSettle();
      expect(pages, [1]);
    });

    testWidgets('the left arrow key moves to the next slide', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await _pump(
        tester,
        SDGACarousel(
          height: _kHeight,
          focusNode: focusNode,
          children: _slides(),
        ),
        textDirection: TextDirection.rtl,
      );
      focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(_currentIndex(tester), 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(_currentIndex(tester), 0);
    });
  });

  group('semantics', () {
    testWidgets('defaults to Arabic labels in an Arabic locale', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        Center(child: _carousel(count: 5)),
        locale: const Locale('ar'),
        surfaceSize: const Size(800, 600),
      );
      // The slide area, and the selected dot.
      expect(find.bySemanticsLabel('الشريحة 1 من 5'), findsNWidgets(2));
      expect(find.bySemanticsLabel(RegExp(r'Slide \d+ of')), findsNothing);

      await pumpSDGA(
        tester,
        const Center(child: SDGACarouselIndicator(count: 4, currentIndex: 1)),
        locale: const Locale('ar'),
      );
      expect(find.bySemanticsLabel('الصفحة 2 من 4'), findsOneWidget);

      await pumpSDGA(
        tester,
        Center(child: _carousel(count: 3, style: SDGACarouselStyle.arrows)),
        locale: const Locale('ar'),
        surfaceSize: const Size(800, 600),
      );
      expect(find.bySemanticsLabel('الصفحة السابقة'), findsOneWidget);
      expect(find.bySemanticsLabel('الصفحة التالية'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('arrows work without MaterialLocalizations', (tester) async {
      final handle = tester.ensureSemantics();
      Widget arrow(String? label) => Theme(
        data: ThemeData.light().applySDGATheme(),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Material(
            child: Center(
              child: SDGACarouselArrow(
                direction: SDGACarouselArrowDirection.previous,
                semanticLabel: label,
                onPressed: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(arrow('Back'));
      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel('Back'), findsOneWidget);

      await tester.pumpWidget(arrow(null));
      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel('Previous page'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('announces the current slide and labels arrows and dots', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _carousel(count: 5, style: SDGACarouselStyle.arrows));
      expect(
        tester.getSemantics(find.byType(PageView)),
        isNot(matchesSemantics(label: 'Slide 1 of 5')),
      );
      expect(find.bySemanticsLabel('Slide 1 of 5'), findsOneWidget);
      final slides = tester.getSemantics(find.bySemanticsLabel('Slide 1 of 5'));
      expect(slides.flagsCollection.isLiveRegion, isTrue);

      expect(
        tester.getSemantics(_previousArrow),
        matchesSemantics(
          label: 'Previous page',
          isButton: true,
          hasEnabledState: true,
          isFocusable: false,
        ),
      );
      expect(
        tester.getSemantics(_nextArrow),
        matchesSemantics(
          label: 'Next page',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );

      await tester.tap(_nextArrow);
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Slide 2 of 5'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('dots are buttons, the current one selected', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _carousel(count: 3));
      final dots = find.descendant(
        of: find.byType(SDGACarouselIndicator),
        matching: find.byType(AnimatedContainer),
      );
      expect(
        tester.getSemantics(dots.at(0)),
        matchesSemantics(
          label: 'Slide 1 of 3',
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(dots.at(2)),
        matchesSemantics(
          label: 'Slide 3 of 3',
          isButton: true,
          hasSelectedState: true,
          hasTapAction: true,
        ),
      );
      tester.semantics.tap(find.semantics.byLabel('Slide 3 of 3').at(0));
      await tester.pumpAndSettle();
      expect(_currentIndex(tester), 2);
      handle.dispose();
    });

    testWidgets('labels can be overridden', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        SDGACarousel(
          height: _kHeight,
          style: SDGACarouselStyle.arrows,
          semanticLabelBuilder: (i, n) => 'شريحة ${i + 1} من $n',
          previousSemanticLabel: 'السابق',
          nextSemanticLabel: 'التالي',
          children: _slides(2),
        ),
      );
      expect(find.bySemanticsLabel('شريحة 1 من 2'), findsOneWidget);
      expect(find.bySemanticsLabel('السابق'), findsOneWidget);
      expect(find.bySemanticsLabel('التالي'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('is not a live region while auto-playing', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        _carousel(autoPlay: true, style: SDGACarouselStyle.arrows),
      );
      final slides = tester.getSemantics(find.bySemanticsLabel('Slide 1 of 4'));
      expect(slides.flagsCollection.isLiveRegion, isFalse);
      handle.dispose();
    });

    testWidgets('is a live region while focus pauses auto-play', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await _pump(
        tester,
        SDGACarousel(
          height: _kHeight,
          autoPlay: true,
          style: SDGACarouselStyle.arrows,
          focusNode: focusNode,
          children: _slides(),
        ),
      );
      focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      final slides = tester.getSemantics(find.bySemanticsLabel('Slide 2 of 4'));
      expect(slides.flagsCollection.isLiveRegion, isTrue);
      handle.dispose();
    });
  });

  group('SDGACarouselIndicator', () {
    for (final (size, diameter) in [
      (SDGAWidgetSize.large, 16.0),
      (SDGAWidgetSize.medium, 12.0),
      (SDGAWidgetSize.small, 8.0),
    ]) {
      testWidgets('${size.name} dots are ${diameter}px, 8px apart', (
        tester,
      ) async {
        await _pump(
          tester,
          SDGACarouselIndicator(count: 3, currentIndex: 0, size: size),
        );
        final dots = find.byType(AnimatedContainer);
        expect(tester.getSize(dots.at(0)), Size.square(diameter));
        expect(
          tester.getTopLeft(dots.at(1)).dx - tester.getTopRight(dots.at(0)).dx,
          8,
        );
      });
    }

    for (final brightness in Brightness.values) {
      testWidgets('uses the stepper and neutral tokens [${brightness.name}]', (
        tester,
      ) async {
        await _pump(
          tester,
          const SDGACarouselIndicator(count: 3, currentIndex: 1),
          brightness: brightness,
        );
        final colors = colorsOf(tester);
        expect(_dotColor(tester, 0), colors.backgrounds.neutral200);
        expect(_dotColor(tester, 1), colors.steppers.buttonCompleted);
      });
    }

    testWidgets('animates the selected dot', (tester) async {
      Widget build(int index) =>
          SDGACarouselIndicator(count: 3, currentIndex: index);
      await _pump(tester, build(0));
      final colors = colorsOf(tester);
      await _pump(tester, build(1));
      await tester.pump(const Duration(milliseconds: 100));
      final mid = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer).at(1),
      );
      expect(mid.duration, const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(_dotColor(tester, 1), colors.steppers.buttonCompleted);
    });

    testWidgets('dot hit areas cover the gap and padding', (tester) async {
      final tapped = <int>[];
      await _pump(
        tester,
        SDGACarouselIndicator(
          count: 3,
          currentIndex: 0,
          onDotPressed: tapped.add,
        ),
      );
      final indicator = tester.getRect(find.byType(SDGACarouselIndicator));
      final dot1 = tester.getRect(find.byType(AnimatedContainer).at(1));
      // 3px right of the dot (in the gap) and near the top padding edge.
      await tester.tapAt(Offset(dot1.right + 3, indicator.top + 1));
      expect(tapped, [1]);
    });

    testWidgets('without onDotPressed the dots are not buttons', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const SDGACarouselIndicator(count: 2, currentIndex: 0),
      );
      expect(
        tester.getSemantics(find.byType(AnimatedContainer).first),
        matchesSemantics(
          label: 'Page 1 of 2',
          hasSelectedState: true,
          isSelected: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('wraps many dots instead of overflowing', (tester) async {
      await _pump(
        tester,
        const SizedBox(
          width: 200,
          child: SDGACarouselIndicator(count: 40, currentIndex: 0),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('SDGACarouselArrow', () {
    for (final (size, diameter, icon) in [
      (SDGAWidgetSize.large, 48.0, 24.0),
      (SDGAWidgetSize.medium, 40.0, 16.0),
      (SDGAWidgetSize.small, 32.0, 16.0),
    ]) {
      testWidgets('${size.name} is ${diameter}px with a ${icon}px icon', (
        tester,
      ) async {
        await _pump(
          tester,
          SDGACarouselArrow(
            direction: SDGACarouselArrowDirection.next,
            size: size,
            onPressed: () {},
          ),
        );
        expect(
          tester.getSize(find.byType(SDGACarouselArrow)),
          Size.square(diameter),
        );
        expect(tester.getSize(find.byType(Icon)), Size.square(icon));
      });
    }

    BoxDecoration decoration(WidgetTester tester) =>
        tester
                .widget<DecoratedBox>(
                  find
                      .descendant(
                        of: find.byType(SDGACarouselArrow),
                        matching: find.byType(DecoratedBox),
                      )
                      .first,
                )
                .decoration
            as BoxDecoration;

    Color? iconColor(WidgetTester tester) => tester
        .widget<RichText>(
          find.descendant(
            of: find.byType(Icon),
            matching: find.byType(RichText),
          ),
        )
        .text
        .style
        ?.color;

    for (final brightness in Brightness.values) {
      testWidgets('primary colours [${brightness.name}]', (tester) async {
        await _pump(
          tester,
          SDGACarouselArrow(
            direction: SDGACarouselArrowDirection.next,
            onPressed: () {},
          ),
          brightness: brightness,
        );
        final colors = colorsOf(tester);
        expect(
          decoration(tester).color,
          colors.buttons.backgroundPrimaryDefault,
        );
        expect(iconColor(tester), colors.texts.onColorPrimary);

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(
          location: tester.getCenter(find.byType(SDGACarouselArrow)),
        );
        addTearDown(mouse.removePointer);
        await tester.pumpAndSettle();
        expect(
          decoration(tester).color,
          colors.buttons.backgroundPrimaryHovered,
        );
        await mouse.down(tester.getCenter(find.byType(SDGACarouselArrow)));
        await tester.pumpAndSettle();
        expect(
          decoration(tester).color,
          colors.buttons.backgroundPrimaryPressed,
        );
        await mouse.up();
        await tester.pumpAndSettle();
      });

      testWidgets('subtle colours [${brightness.name}]', (tester) async {
        await _pump(
          tester,
          SDGACarouselArrow(
            direction: SDGACarouselArrowDirection.next,
            style: SDGACarouselArrowStyle.subtle,
            onPressed: () {},
          ),
          brightness: brightness,
        );
        final colors = colorsOf(tester);
        expect(decoration(tester).color!.a, 0);
        expect(iconColor(tester), colors.texts.defaultColor);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(
          location: tester.getCenter(find.byType(SDGACarouselArrow)),
        );
        addTearDown(mouse.removePointer);
        await tester.pumpAndSettle();
        expect(
          decoration(tester).color,
          colors.buttons.backgroundNeutralHovered,
        );
      });
    }

    testWidgets('disabled colours', (tester) async {
      await _pump(
        tester,
        const SDGACarouselArrow(
          direction: SDGACarouselArrowDirection.next,
          onPressed: null,
        ),
      );
      final colors = colorsOf(tester);
      expect(decoration(tester).color, colors.globals.backgroundDisabled);
      expect(iconColor(tester), colors.globals.textDefaultDisabled);
    });

    testWidgets('shows a focus ring when focused', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await _pump(
        tester,
        SDGACarouselArrow(
          direction: SDGACarouselArrowDirection.next,
          style: SDGACarouselArrowStyle.subtle,
          focusNode: focusNode,
          onPressed: () {},
        ),
      );
      expect(decoration(tester).border, isNull);
      focusNode.requestFocus();
      await tester.pumpAndSettle();
      expect(
        decoration(tester).border,
        Border.all(color: colorsOf(tester).borders.black, width: 2),
      );
    });
  });

  group('layout', () {
    testWidgets('works under IntrinsicHeight', (tester) async {
      for (final style in SDGACarouselStyle.values) {
        await _pump(tester, IntrinsicHeight(child: _carousel(style: style)));
        expect(tester.takeException(), isNull, reason: style.name);
      }
    });

    testWidgets('works under IntrinsicWidth', (tester) async {
      await _pump(
        tester,
        IntrinsicWidth(child: _carousel(style: SDGACarouselStyle.arrows)),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('works in SliverFillRemaining(hasScrollBody: false)', (
      tester,
    ) async {
      for (final style in SDGACarouselStyle.values) {
        await _pump(
          tester,
          CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: _carousel(style: style)),
              ),
            ],
          ),
        );
        expect(tester.takeException(), isNull, reason: style.name);
        expect(tester.getSize(find.byType(PageView)).height, _kHeight);
      }
    });

    testWidgets('fits a phone in every configuration', (tester) async {
      for (final c in SDGATestConfig.all) {
        for (final style in SDGACarouselStyle.values) {
          await pumpSDGA(
            tester,
            _carousel(style: style),
            brightness: c.brightness,
            textDirection: c.textDirection,
            surfaceSize: const Size(390, 844),
            mediaQuery: (d) => d.copyWith(textScaler: TextScaler.linear(2)),
          );
          expect(tester.takeException(), isNull, reason: '$c ${style.name}');
        }
      }
    });

    testWidgets('an empty carousel builds', (tester) async {
      await _pump(tester, const SDGACarousel(height: _kHeight, children: []));
      await _pump(
        tester,
        const SDGACarousel(
          height: _kHeight,
          style: SDGACarouselStyle.arrows,
          children: [],
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('clamps the index when slides are removed', (tester) async {
      final controller = PageController(initialPage: 3);
      addTearDown(controller.dispose);
      await _pump(tester, _carousel(controller: controller));
      expect(_currentIndex(tester), 3);
      await _pump(tester, _carousel(count: 2, controller: controller));
      await tester.pumpAndSettle();
      expect(_currentIndex(tester), lessThan(2));
      expect(tester.takeException(), isNull);
    });
  });
}
