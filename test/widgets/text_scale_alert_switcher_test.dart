// SDGAInlineAlert actions and SDGAContentSwitcher segments grow with the
// text size (DGA asks for text to resize to 200 %, WCAG 1.4.4). Both used to
// sit in a fixed 32px row, so their labels were clipped from 1.5x.
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_design_system/testing.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// Whether the laid-out paragraph of [text] is shorter than the text it
/// paints (clipped or overlapping) or was ellipsized.
bool _squeezed(WidgetTester tester, String text) {
  final p = tester.renderObject<RenderParagraph>(find.text(text));
  final needed = p.getMaxIntrinsicHeight(p.size.width);
  return p.size.height + 0.5 < needed || p.didExceedMaxLines;
}

/// Whether [text] is painted fully inside [ancestor] (not clipped by it).
bool _inside(WidgetTester tester, String text, Finder ancestor) {
  final Rect label = tester.getRect(find.text(text));
  final Rect box = tester.getRect(ancestor);
  return box.inflate(0.5).contains(label.topLeft) &&
      box.inflate(0.5).contains(label.bottomRight);
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

SDGAButton _action(
  String label, [
  SDGAWidgetSize size = SDGAWidgetSize.small,
]) => SDGAButton(
  style: SDGAButtonStyle.subtle,
  size: size,
  onPressed: () {},
  child: Text(label),
);

void main() {
  setUpAll(loadSDGAFonts);

  for (final scale in [1.0, 1.5, 2.0]) {
    testWidgets('SDGAInlineAlert action label fits at text scale $scale', (
      tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        SDGATestApp(
          textScale: scale,
          locale: const Locale('ar'),
          child: SDGAInlineAlert(
            icon: const Icon(SDGAIconsStroke.alert02),
            title: const Text('تعذر تحميل البيانات'),
            actions: [_action('إعادة المحاولة'), _action('تجاهل')],
          ),
        ),
      );
      for (final label in ['إعادة المحاولة', 'تجاهل']) {
        expect(_squeezed(tester, label), isFalse, reason: label);
        expect(
          _inside(tester, label, find.byType(SDGAInlineAlert)),
          isTrue,
          reason: label,
        );
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('SDGAContentSwitcher label fits at text scale $scale', (
      tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        SDGATestApp(
          textScale: scale,
          locale: const Locale('ar'),
          child: SDGAContentSwitcher<String>(
            items: const ['الطلبات', 'المسودات', 'المواعيد'],
            selectedItem: 'الطلبات',
            onChanged: (_) {},
            getText: (s) => s,
            scrollable: false,
          ),
        ),
      );
      final heights = <double>{};
      for (final label in ['الطلبات', 'المسودات', 'المواعيد']) {
        expect(_squeezed(tester, label), isFalse, reason: label);
        final segment = find.ancestor(
          of: find.text(label),
          matching: find.byType(SDGAAction),
        );
        expect(_inside(tester, label, segment), isTrue, reason: label);
        heights.add(tester.getSize(segment).height);
      }
      // All segments are as tall as the tallest one.
      expect(heights, hasLength(1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('scrollable SDGAContentSwitcher label fits at text scale '
        '$scale', (tester) async {
      _phone(tester);
      await tester.pumpWidget(
        SDGATestApp(
          textScale: scale,
          locale: const Locale('ar'),
          child: SDGAContentSwitcher<String>(
            items: const ['الطلبات', 'المسودات', 'المواعيد'],
            selectedItem: 'الطلبات',
            onChanged: (_) {},
            getText: (s) => s,
          ),
        ),
      );
      for (final label in ['الطلبات', 'المسودات', 'المواعيد']) {
        expect(_squeezed(tester, label), isFalse, reason: label);
        final segment = find.ancestor(
          of: find.text(label),
          matching: find.byType(SDGAAction),
        );
        final Rect text = tester.getRect(find.text(label));
        final Rect box = tester.getRect(segment);
        expect(text.top, greaterThanOrEqualTo(box.top - 0.5), reason: label);
        expect(text.bottom, lessThanOrEqualTo(box.bottom + 0.5), reason: label);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a large SDGAInlineAlert action is not cut at 1x', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(
      SDGATestApp(
        child: SDGAInlineAlert(
          icon: const Icon(SDGAIconsStroke.alert02),
          title: const Text('Title'),
          actions: [_action('Retry', SDGAWidgetSize.large)],
        ),
      ),
    );
    final Size button = tester.getSize(find.byType(SDGAButton));
    expect(button.height, greaterThan(32));
    expect(_inside(tester, 'Retry', find.byType(SDGAInlineAlert)), isTrue);
    expect(_squeezed(tester, 'Retry'), isFalse);
  });

  testWidgets('SDGAInlineAlert actions wrap onto another row when they do not '
      'fit', (tester) async {
    _phone(tester);
    await tester.pumpWidget(
      SDGATestApp(
        textScale: 2,
        child: SDGAInlineAlert(
          icon: const Icon(SDGAIconsStroke.alert02),
          title: const Text('Title'),
          actions: [_action('Try again'), _action('Contact support')],
        ),
      ),
    );
    final Rect first = tester.getRect(find.text('Try again'));
    final Rect second = tester.getRect(find.text('Contact support'));
    expect(second.top, greaterThan(first.bottom));
    expect(tester.takeException(), isNull);
  });

  for (final scale in [1.0, 1.5, 2.0]) {
    testWidgets('a 3-segment SDGAContentSwitcher on a phone never breaks '
        'or cuts a word at text scale $scale', (tester) async {
      _phone(tester);
      const labels = ['Requests', 'Drafts', 'Appointments'];
      await tester.pumpWidget(
        SDGATestApp(
          textScale: scale,
          // The usual page padding.
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SDGANumbers.spacingXL,
            ),
            child: SDGAContentSwitcher<String>(
              items: labels,
              selectedItem: 'Requests',
              onChanged: (_) {},
              getText: (s) => s,
              scrollable: false,
            ),
          ),
        ),
      );
      for (final label in labels) {
        final p = tester.renderObject<RenderParagraph>(find.text(label));
        // The paragraph is at least as wide as its longest word, so it
        // wraps only between words.
        expect(
          p.size.width + 0.5,
          greaterThanOrEqualTo(p.getMinIntrinsicWidth(double.infinity)),
          reason: '$label at $scale',
        );
        expect(_squeezed(tester, label), isFalse, reason: '$label at $scale');
      }
      final bool scrolls =
          tester
              .state<ScrollableState>(
                find.descendant(
                  of: find.byType(SDGAContentSwitcher<String>),
                  matching: find.byType(Scrollable),
                ),
              )
              .position
              .maxScrollExtent >
          0;
      // At 1x the segments fit by their words; at 2x the words don't fit
      // the phone side by side, so the switcher scrolls.
      if (scale == 1.0) expect(scrolls, isFalse);
      if (scale == 2.0) expect(scrolls, isTrue);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a filling SDGAContentSwitcher reports intrinsic sizes '
      '(IntrinsicHeight, SliverFillRemaining) and keeps RTL order', (
    tester,
  ) async {
    _phone(tester);
    String? picked;
    await tester.pumpWidget(
      SDGATestApp(
        locale: const Locale('ar'),
        child: IntrinsicHeight(
          child: SDGAContentSwitcher<String>(
            items: const ['الطلبات', 'المسودات', 'المواعيد'],
            selectedItem: 'الطلبات',
            onChanged: (v) => picked = v,
            getText: (s) => s,
            scrollable: false,
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    // The first item is on the right in Arabic.
    expect(
      tester.getCenter(find.text('الطلبات')).dx,
      greaterThan(tester.getCenter(find.text('المواعيد')).dx),
    );
    await tester.tap(find.text('المواعيد'));
    expect(picked, 'المواعيد');
  });

  testWidgets('a filling SDGAContentSwitcher follows a width change '
      'without a rebuild, and keeps its padding', (tester) async {
    _phone(tester);
    final switcher = SDGAContentSwitcher<String>(
      items: const ['Requests', 'Drafts', 'Bookings'],
      selectedItem: 'Requests',
      onChanged: null,
      getText: _same,
      scrollable: false,
      padding: const EdgeInsets.symmetric(horizontal: 15),
    );
    await tester.pumpWidget(SDGATestApp(child: switcher));
    double width(String label) => tester
        .getSize(
          find.ancestor(
            of: find.text(label),
            matching: find.byType(SDGAAction),
          ),
        )
        .width;
    expect(width('Requests'), 120); // (390 - 30) / 3
    tester.view.physicalSize = const Size(690, 844);
    await tester.pump();
    expect(width('Requests'), 220); // (690 - 30) / 3
    expect(width('Bookings'), 220);
    expect(tester.takeException(), isNull);
  });

  testWidgets('segments that fit keep equal widths', (tester) async {
    _phone(tester);
    await tester.pumpWidget(
      SDGATestApp(
        child: SDGAContentSwitcher<String>(
          items: const ['Requests', 'Drafts', 'Bookings'],
          selectedItem: 'Requests',
          onChanged: (_) {},
          getText: (s) => s,
          scrollable: false,
        ),
      ),
    );
    final widths = {
      for (final label in ['Requests', 'Drafts', 'Bookings'])
        tester
            .getSize(
              find.ancestor(
                of: find.text(label),
                matching: find.byType(SDGAAction),
              ),
            )
            .width,
    };
    expect(widths, {130});
  });

  group('1x geometry is unchanged', () {
    for (final locale in ['en', 'ar']) {
      testWidgets('SDGAInlineAlert with small actions ($locale)', (
        tester,
      ) async {
        _phone(tester);
        await tester.pumpWidget(
          SDGATestApp(
            locale: Locale(locale),
            child: Align(
              alignment: Alignment.topCenter,
              child: SDGAInlineAlert(
                icon: const Icon(SDGAIconsStroke.alert02),
                title: const Text('Title'),
                helperText: const Text('Helper'),
                onDismissPressed: () {},
                actions: [_action('One'), _action('Two')],
              ),
            ),
          ),
        );
        // Measured on 1.5.0 before the change (fixed 32px row).
        expect(tester.getSize(find.byType(SDGAInlineAlert)).height, 148);
        final Rect one = tester.getRect(
          find.ancestor(
            of: find.text('One'),
            matching: find.byType(SDGAButton),
          ),
        );
        final Rect two = tester.getRect(
          find.ancestor(
            of: find.text('Two'),
            matching: find.byType(SDGAButton),
          ),
        );
        expect(one.top, 100);
        expect(two.top, 100);
        expect(one.height, 32);
        final bool rtl = locale == 'ar';
        // Starts under the title: 8 (start border) + 24 + 32 (icon column).
        expect(rtl ? 390 - one.right : one.left, 64);
        // 8px between actions.
        expect(rtl ? one.left - two.right : two.left - one.right, 8);
      });

      for (final scrollable in [false, true]) {
        testWidgets('SDGAContentSwitcher scrollable: $scrollable ($locale)', (
          tester,
        ) async {
          _phone(tester);
          await tester.pumpWidget(
            SDGATestApp(
              locale: Locale(locale),
              child: Align(
                alignment: Alignment.topCenter,
                child: SDGAContentSwitcher<String>(
                  items: const ['A', 'Bb', 'Ccc'],
                  selectedItem: 'A',
                  onChanged: (_) {},
                  getText: (s) => s,
                  scrollable: scrollable,
                ),
              ),
            ),
          );
          final Size size = tester.getSize(
            find.byType(SDGAContentSwitcher<String>),
          );
          expect(size.height, 32);
          if (!scrollable) expect(size.width, 390);
          for (final label in ['A', 'Bb', 'Ccc']) {
            final Rect segment = tester.getRect(
              find.ancestor(
                of: find.text(label),
                matching: find.byType(SDGAAction),
              ),
            );
            expect(segment.height, 32);
            if (!scrollable) expect(segment.width, 130);
            // Text is centered vertically: 4 + 24 + 4.
            expect(tester.getRect(find.text(label)).top - segment.top, 4);
            expect(tester.getSize(find.text(label)).height, 24);
          }
        });
      }
    }
  });

  testWidgets('SDGAInlineAlert asserts on a featured or feedback icon', (
    tester,
  ) async {
    // Variables, so the constructor call is not const (a const one would
    // fail to compile rather than assert).
    for (final Widget icon in [
      const SDGAFeaturedIcon(icon: Icon(SDGAIconsStroke.alert02)),
      const SDGAFeedbackIcon(),
    ]) {
      expect(
        () => SDGAInlineAlert(title: const Text('Title'), icon: icon),
        throwsAssertionError,
        reason: icon.runtimeType.toString(),
      );
    }
    expect(
      () => SDGAInlineAlert(
        title: const Text('Title'),
        icon: [const Icon(SDGAIconsStroke.alert02)].first,
      ),
      returnsNormally,
    );
  });
}

String _same(String s) => s;
