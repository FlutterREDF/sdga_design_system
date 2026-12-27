import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../../helpers/helpers.dart';

const _phone = Size(390, 844);
const _long =
    'Submit the application and continue to the payment and review step';
const _icon = Icon(SDGAIconsStroke.add01);

/// The test font draws every glyph as a square of the font size, so the
/// label "Button" is 6 x the font size wide.
const _minHeights = {
  SDGAWidgetSize.small: 32.0,
  SDGAWidgetSize.medium: 40.0,
  SDGAWidgetSize.large: 44.0,
};

MediaQueryData Function(MediaQueryData) _scale(double factor) =>
    (data) => data.copyWith(textScaler: TextScaler.linear(factor));

/// Every button variant that has a label, keyed by a description.
Map<String, Widget> _labelled(String label, {int? maxLines}) {
  final text = Text(label);
  return {
    for (final s in SDGAButtonStyle.values)
      for (final size in SDGAWidgetSize.values) ...{
        'button ${s.name} ${size.name}': SDGAButton(
          style: s,
          size: size,
          maxLines: maxLines,
          onPressed: () {},
          child: text,
        ),
        'button+icons ${s.name} ${size.name}': SDGAButton(
          style: s,
          size: size,
          maxLines: maxLines,
          onPressed: () {},
          leadingIcon: _icon,
          trailingIcon: _icon,
          child: text,
        ),
        'menu ${s.name} ${size.name}': SDGAButton.menu(
          style: s,
          size: size,
          maxLines: maxLines,
          onPressed: () {},
          child: text,
        ),
      },
    for (final s in SDGADestructiveButtonStyle.values)
      for (final size in SDGAWidgetSize.values)
        'destructive ${s.name} ${size.name}': SDGAButton.destructive(
          style: s,
          size: size,
          maxLines: maxLines,
          onPressed: () {},
          leadingIcon: _icon,
          child: text,
        ),
    for (final s in SDGAFabButtonStyle.values)
      'fab ${s.name}': SDGAButton.fab(
        style: s,
        maxLines: maxLines,
        onPressed: () {},
        icon: _icon,
        child: text,
      ),
  };
}

void main() {
  group('long labels at 2x text on a phone', () {
    for (final dir in TextDirection.values) {
      testWidgets('wrap without overflowing (${dir.name})', (tester) async {
        for (final MapEntry(:key, :value) in _labelled(_long).entries) {
          await pumpSDGA(
            tester,
            Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: KeyedSubtree(key: const ValueKey('b'), child: value),
              ),
            ),
            textDirection: dir,
            surfaceSize: _phone,
            mediaQuery: _scale(2),
          );
          expect(tester.takeException(), isNull, reason: key);
          final button = tester.getRect(find.byKey(const ValueKey('b')));
          final label = tester.getRect(find.text(_long));
          expect(button.width, lessThanOrEqualTo(358), reason: key);
          // The label wraps inside the button, which grows taller.
          expect(label.left, greaterThanOrEqualTo(button.left), reason: key);
          expect(label.right, lessThanOrEqualTo(button.right), reason: key);
          expect(label.top, greaterThanOrEqualTo(button.top), reason: key);
          expect(label.bottom, lessThanOrEqualTo(button.bottom), reason: key);
          final para = tester.renderObject<RenderParagraph>(find.text(_long));
          expect(para.didExceedMaxLines, isFalse, reason: key);
          expect(label.height, greaterThan(48), reason: '$key: >1 line');
        }
      });
    }

    testWidgets('keep the icons in line, centered on the label', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        SDGAButton(
          onPressed: () {},
          leadingIcon: const Icon(SDGAIconsStroke.add01, key: Key('lead')),
          trailingIcon: const Icon(SDGAIconsStroke.add01, key: Key('trail')),
          child: const Text(_long),
        ),
        surfaceSize: _phone,
        mediaQuery: _scale(2),
      );
      final button = tester.getRect(find.byType(SDGAButton));
      final label = tester.getRect(find.text(_long));
      final lead = tester.getRect(find.byKey(const Key('lead')));
      final trail = tester.getRect(find.byKey(const Key('trail')));
      // The wrapped label is only as wide as its longest line, so the button
      // can end up a little narrower than the screen.
      expect(button.width, lessThanOrEqualTo(390));
      expect(button.width, greaterThan(390 - 48));
      // Padding 16 + icon 24 + gap 4 on each side.
      expect(lead.left, button.left + 16);
      expect(label.left, lead.right + 4);
      expect(trail.left, label.right + 4);
      expect(trail.right, button.right - 16);
      expect(lead.center.dy, moreOrLessEquals(label.center.dy));
      expect(trail.center.dy, moreOrLessEquals(label.center.dy));
      // 10 px vertical padding around the wrapped label.
      expect(button.height, label.height + 20);
    });

    testWidgets('a wrapped label is centered', (tester) async {
      await pumpSDGA(
        tester,
        SDGAButton(onPressed: () {}, child: const Text(_long)),
        surfaceSize: _phone,
        mediaQuery: _scale(2),
      );
      final text = tester.widget<RichText>(
        find.descendant(
          of: find.byType(SDGAButton),
          matching: find.byType(RichText),
        ),
      );
      expect(text.textAlign, TextAlign.center);
    });

    testWidgets('work in a horizontal scroll view (unbounded width)', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              SDGAButton(
                onPressed: () {},
                leadingIcon: _icon,
                child: const Text(_long),
              ),
            ],
          ),
        ),
        surfaceSize: _phone,
        mediaQuery: _scale(2),
      );
      expect(tester.takeException(), isNull);
      // Nothing to shrink to: one line, as before.
      expect(tester.getSize(find.byType(SDGAButton)).height, 68);
    });

    testWidgets('lay out under IntrinsicHeight / IntrinsicWidth', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        IntrinsicWidth(
          child: IntrinsicHeight(
            child: SDGAButton(
              onPressed: () {},
              trailingIcon: _icon,
              child: const Text(_long),
            ),
          ),
        ),
        surfaceSize: _phone,
        mediaQuery: _scale(2),
      );
      expect(tester.takeException(), isNull);
      await pumpSDGA(
        tester,
        CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SDGAButton(onPressed: () {}, child: const Text(_long)),
                ],
              ),
            ),
          ],
        ),
        surfaceSize: _phone,
        mediaQuery: _scale(2),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('maxLines', () {
    for (final dir in TextDirection.values) {
      testWidgets('1 keeps every button one line high, with an ellipsis '
          '(${dir.name})', (tester) async {
        for (final MapEntry(:key, :value) in _labelled(
          _long,
          maxLines: 1,
        ).entries) {
          await pumpSDGA(
            tester,
            Align(
              alignment: AlignmentDirectional.topStart,
              child: KeyedSubtree(key: const ValueKey('b'), child: value),
            ),
            textDirection: dir,
            surfaceSize: _phone,
          );
          expect(tester.takeException(), isNull, reason: key);
          final para = tester.renderObject<RenderParagraph>(find.text(_long));
          expect(para.didExceedMaxLines, isTrue, reason: key);
          expect(para.overflow, TextOverflow.ellipsis, reason: key);
          final size = tester.getSize(find.byKey(const ValueKey('b')));
          expect(size.width, lessThanOrEqualTo(390), reason: key);
          expect(size.width, greaterThan(390 - 32), reason: key);
          if (key.startsWith('button ') || key.startsWith('destructive')) {
            final h = _minHeights.entries
                .firstWhere((e) => key.endsWith(' ${e.key.name}'))
                .value;
            expect(size.height, h, reason: key);
          }
        }
      });
    }

    testWidgets('a Text with its own maxLines wins', (tester) async {
      await pumpSDGA(
        tester,
        SDGAButton(
          maxLines: 1,
          onPressed: () {},
          child: const Text(_long, maxLines: 2),
        ),
        surfaceSize: _phone,
      );
      expect(tester.getSize(find.text(_long)).height, 48);
    });
  });

  group('short labels render as before', () {
    // Measured on the 1.4.0 buttons, before labels could wrap.
    const expected = <String, (Size, Offset)>{
      'button primaryBrand small': (Size(88, 32), Offset(8, 7)),
      'button primaryBrand medium': (Size(100, 40), Offset(8, 10)),
      'button primaryBrand large': (Size(128, 44), Offset(16, 10)),
      'button+icons primaryBrand small': (Size(128, 32), Offset(28, 7)),
      'button+icons primaryBrand medium': (Size(148, 40), Offset(32, 10)),
      'button+icons primaryBrand large': (Size(184, 44), Offset(44, 10)),
      'menu primaryBrand small': (Size(104, 24), Offset(8, 3)),
      'menu primaryBrand medium': (Size(120, 32), Offset(8, 6)),
      'menu primaryBrand large': (Size(152, 40), Offset(16, 8)),
      'destructive primary large': (Size(156, 44), Offset(44, 10)),
      'fab primaryBrand': (Size(156, 44), Offset(44, 10)),
    };
    for (final dir in TextDirection.values) {
      testWidgets('sizes and padding (${dir.name})', (tester) async {
        final all = _labelled('Button');
        for (final MapEntry(:key, value: (size, offset)) in expected.entries) {
          await pumpSDGA(
            tester,
            Center(
              child: KeyedSubtree(key: const ValueKey('b'), child: all[key]!),
            ),
            textDirection: dir,
          );
          final button = tester.getRect(find.byKey(const ValueKey('b')));
          final label = tester.getRect(find.text('Button'));
          expect(button.size, size, reason: key);
          final start = dir == TextDirection.ltr
              ? label.left - button.left
              : button.right - label.right;
          expect(Offset(start, label.top - button.top), offset, reason: key);
          final para = tester.renderObject<RenderParagraph>(
            find.text('Button'),
          );
          expect(para.didExceedMaxLines, isFalse, reason: key);
        }
      });
    }

    testWidgets('icon-only, fab and close buttons keep their size', (
      tester,
    ) async {
      final cases = <Widget, Size>{
        SDGAButton.icon(onPressed: () {}, icon: _icon): const Size(44, 44),
        SDGAButton.icon(
          size: SDGAWidgetSize.small,
          onPressed: () {},
          icon: _icon,
        ): const Size(
          24,
          24,
        ),
        SDGAButton.destructiveIcon(onPressed: () {}, icon: _icon): const Size(
          44,
          44,
        ),
        SDGAButton.fab(onPressed: () {}, icon: _icon): const Size(44, 44),
        for (final (s, d) in [
          (SDGACloseButtonSize.xSmall, 20.0),
          (SDGACloseButtonSize.small, 24.0),
          (SDGACloseButtonSize.medium, 32.0),
          (SDGACloseButtonSize.large, 40.0),
        ])
          SDGAButton.close(size: s, onPressed: () {}): Size.square(d),
      };
      for (final MapEntry(:key, :value) in cases.entries) {
        await pumpSDGA(tester, Center(child: key), mediaQuery: _scale(2));
        expect(tester.getSize(find.byWidget(key)), value);
      }
    });
  });

  testWidgets('semantics: a wrapped label is still one button node', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpSDGA(
      tester,
      SDGAButton(
        onPressed: () {},
        trailingIcon: _icon,
        child: const Text(_long),
      ),
      surfaceSize: _phone,
      mediaQuery: _scale(2),
    );
    expect(
      tester.getSemantics(find.byType(SDGAButton)),
      matchesSemantics(
        label: _long,
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });
}
