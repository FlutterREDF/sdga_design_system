import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../../helpers/helpers.dart';

const _phone = Size(390, 844);
const _long = 'Read the full terms and conditions of the service agreement';
const _iconKey = Key('icon');
const _icon = Icon(SDGAIconsStroke.link04, key: _iconKey);

MediaQueryData Function(MediaQueryData) _scale(double factor) =>
    (data) => data.copyWith(textScaler: TextScaler.linear(factor));

/// The global rect of the last word of [text] in its paragraph.
Rect _lastWordRect(WidgetTester tester, String text) {
  final RenderParagraph paragraph = tester.renderObject<RenderParagraph>(
    find
        .descendant(
          of: find.textContaining(text),
          matching: find.byType(RichText),
        )
        .first,
  );
  final TextBox box = paragraph
      .getBoxesForSelection(
        TextSelection(
          baseOffset: text.lastIndexOf(' ') + 1,
          extentOffset: text.length,
        ),
      )
      .single;
  return box.toRect().shift(paragraph.localToGlobal(Offset.zero));
}

void main() {
  group('long labels at 2x text on a phone', () {
    for (final dir in TextDirection.values) {
      for (final inline in [false, true]) {
        for (final size in SDGALinkSize.values) {
          for (final withIcon in [false, true]) {
            final name =
                '${inline ? 'inline' : 'standalone'} ${size.name}'
                '${withIcon ? ' + icon' : ''} (${dir.name})';
            testWidgets('wrap without overflowing: $name', (tester) async {
              await pumpSDGA(
                tester,
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: SDGALink(
                      inline: inline,
                      size: size,
                      icon: withIcon ? _icon : null,
                      onPressed: () {},
                      child: const Text(_long),
                    ),
                  ),
                ),
                textDirection: dir,
                surfaceSize: _phone,
                mediaQuery: _scale(2),
              );
              expect(tester.takeException(), isNull);
              final link = tester.getRect(find.byType(SDGALink));
              final label = tester.getRect(find.textContaining(_long));
              expect(link.left, greaterThanOrEqualTo(16));
              expect(link.right, lessThanOrEqualTo(390 - 16));
              expect(label.right, lessThanOrEqualTo(link.right));
              expect(label.left, greaterThanOrEqualTo(link.left));
              // Line height x 2 (text scale); the label takes several lines.
              final line = size == SDGALinkSize.small ? 40.0 : 48.0;
              expect(label.height, greaterThan(line));
              expect(link.top, label.top);
              if (withIcon && inline) {
                // The icon flows with the text: after the last word, on
                // the last line.
                final icon = tester.getRect(find.byKey(_iconKey));
                final Rect last = _lastWordRect(tester, _long);
                if (dir == TextDirection.ltr) {
                  expect(icon.left, moreOrLessEquals(last.right + 8));
                } else {
                  expect(icon.right, moreOrLessEquals(last.left - 8));
                }
                expect(
                  icon.center.dy,
                  moreOrLessEquals(label.bottom - line / 2),
                );
                expect(link.contains(icon.topLeft), isTrue);
                expect(
                  link.contains(icon.bottomRight - const Offset(1, 1)),
                  isTrue,
                );
              } else if (withIcon) {
                final icon = tester.getRect(find.byKey(_iconKey));
                // The icon follows the label and sits on its first line.
                // 8 px after the longest line of the label.
                if (dir == TextDirection.ltr) {
                  expect(icon.left, label.right + 8);
                } else {
                  expect(icon.right, label.left - 8);
                }
                expect(icon.center.dy, label.top + line / 2);
              }
              // The style still applies to the wrapped label.
              final style = DefaultTextStyle.of(
                tester.element(find.textContaining(_long)),
              ).style;
              expect(
                style.decoration,
                inline ? TextDecoration.underline : null,
              );
              expect(
                tester
                    .renderObject<RenderParagraph>(find.textContaining(_long))
                    .didExceedMaxLines,
                isFalse,
              );
            });
          }
        }
      }
    }

    testWidgets('inside a banner', (tester) async {
      await pumpSDGA(
        tester,
        SDGABanner(
          title: 'Note:',
          content: 'Short',
          linkChild: const Text(_long),
          onLinkPressed: () {},
          buttonChild: const Text('Action'),
          onButtonPressed: () {},
        ),
        surfaceSize: _phone,
        mediaQuery: _scale(2),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.byType(SDGALink)).right,
        lessThanOrEqualTo(390),
      );
    });

    testWidgets('lay out under IntrinsicHeight and SliverFillRemaining', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(
                      child: SDGALink(
                        icon: _icon,
                        onPressed: () {},
                        child: const Text(_long),
                      ),
                    ),
                  ],
                ),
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

  group('short labels render as before', () {
    // Measured on the 1.4.0 link, before labels could wrap:
    // (link size, icon offset from the start and top).
    const expected = <(SDGALinkSize, bool), (Size, Offset?)>{
      (SDGALinkSize.small, false): (Size(56, 20), null),
      (SDGALinkSize.small, true): (Size(80, 20), Offset(64, 2)),
      (SDGALinkSize.medium, false): (Size(64, 24), null),
      (SDGALinkSize.medium, true): (Size(92, 24), Offset(72, 2)),
    };
    for (final dir in TextDirection.values) {
      testWidgets('sizes and icon position (${dir.name})', (tester) async {
        for (final inline in [false, true]) {
          for (final MapEntry(key: (size, withIcon), value: (box, iconAt))
              in expected.entries) {
            await pumpSDGA(
              tester,
              Center(
                child: SDGALink(
                  size: size,
                  inline: inline,
                  icon: withIcon ? _icon : null,
                  onPressed: () {},
                  child: const Text('Link'),
                ),
              ),
              textDirection: dir,
            );
            final reason = '$size $withIcon $inline';
            final link = tester.getRect(find.byType(SDGALink));
            expect(link.size, box, reason: reason);
            final label = tester.getRect(find.textContaining('Link'));
            expect(label.top, link.top, reason: reason);
            if (iconAt != null) {
              final icon = tester.getRect(find.byKey(_iconKey));
              final start = dir == TextDirection.ltr
                  ? icon.left - link.left
                  : link.right - icon.right;
              expect(Offset(start, icon.top - link.top), iconAt);
            }
          }
        }
      });
    }

    testWidgets('icon taller than a line at small text: centred as before', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        Center(
          child: SDGALink(
            icon: _icon,
            onPressed: () {},
            child: const Text('Link'),
          ),
        ),
        mediaQuery: _scale(0.5),
      );
      final link = tester.getRect(find.byType(SDGALink));
      final label = tester.getRect(find.text('Link'));
      final icon = tester.getRect(find.byKey(_iconKey));
      expect(link.height, 20);
      expect(label.center.dy, link.center.dy);
      expect(icon.center.dy, link.center.dy);
    });

    // The inline layout (icon in a WidgetSpan) puts the icon and the text
    // exactly where the standalone layout (a Row, unchanged) does.
    for (final dir in TextDirection.values) {
      testWidgets('inline + icon matches the Row layout (${dir.name})', (
        tester,
      ) async {
        Future<List<Object>> measure(
          SDGALinkSize size,
          double scale, {
          required bool inline,
        }) async {
          await pumpSDGA(
            tester,
            Center(
              child: SDGALink(
                size: size,
                inline: inline,
                icon: _icon,
                onPressed: () {},
                child: const Text('Link'),
              ),
            ),
            textDirection: dir,
            mediaQuery: _scale(scale),
          );
          final link = tester.getRect(find.byType(SDGALink));
          final icon = tester.getRect(find.byKey(_iconKey));
          final paragraph = tester.renderObject<RenderParagraph>(
            find
                .descendant(
                  of: find.textContaining('Link'),
                  matching: find.byType(RichText),
                )
                .first,
          );
          final text = paragraph
              .getBoxesForSelection(
                const TextSelection(baseOffset: 0, extentOffset: 4),
              )
              .single
              .toRect()
              .shift(paragraph.localToGlobal(Offset.zero));
          return [
            link.size,
            icon.shift(-link.topLeft),
            text.shift(-link.topLeft),
          ];
        }

        // 0.5: the icon is taller than a line.
        for (final scale in [0.5, 1.0, 1.5, 2.0]) {
          for (final size in SDGALinkSize.values) {
            expect(
              await measure(size, scale, inline: true),
              await measure(size, scale, inline: false),
              reason: '$size at ${scale}x',
            );
          }
        }
      });
    }

    testWidgets('an inline label that is not a Text keeps the Row layout', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        Padding(
          padding: const EdgeInsets.all(16),
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: SDGALink(
              inline: true,
              icon: _icon,
              onPressed: () {},
              child: Builder(builder: (context) => const Text(_long)),
            ),
          ),
        ),
        surfaceSize: _phone,
        mediaQuery: _scale(2),
      );
      final label = tester.getRect(find.text(_long));
      final icon = tester.getRect(find.byKey(_iconKey));
      // Beside the label block, on its first line.
      expect(icon.left, label.right + 8);
      expect(icon.center.dy, label.top + 48 / 2);
    });

    testWidgets('icon-only link is just the icon', (tester) async {
      await pumpSDGA(
        tester,
        Center(
          child: SDGALink(icon: _icon, onPressed: () {}),
        ),
      );
      expect(tester.getSize(find.byType(SDGALink)), const Size(20, 20));
    });
  });

  testWidgets('visited and focused colours still apply to a wrapped label', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pumpSDGA(
      tester,
      Column(
        children: [
          SDGALink(visited: true, onPressed: () {}, child: const Text(_long)),
          SDGALink(
            focusNode: focus,
            onPressed: () {},
            child: const Text('Focus'),
          ),
        ],
      ),
      surfaceSize: _phone,
      mediaQuery: _scale(2),
      settle: true,
    );
    final colors = colorsOf(tester);
    Color? colorOf(String text) =>
        DefaultTextStyle.of(tester.element(find.text(text))).style.color;
    expect(colorOf(_long), colors.links.primaryVisited);
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    focus.requestFocus();
    await tester.pumpAndSettle();
    expect(colorOf('Focus'), colors.links.primaryFocused);
  });

  testWidgets('semantics: a wrapped label is still one link node', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpSDGA(
      tester,
      SDGALink(icon: _icon, onPressed: () {}, child: const Text(_long)),
      surfaceSize: _phone,
      mediaQuery: _scale(2),
    );
    expect(
      tester.getSemantics(find.byType(SDGALink)),
      matchesSemantics(
        label: _long,
        isLink: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('semantics: an inline link with an icon is one link node', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await pumpSDGA(
      tester,
      Padding(
        padding: const EdgeInsets.all(16),
        child: SDGALink(
          inline: true,
          icon: _icon,
          onPressed: () => taps++,
          child: const Text(_long),
        ),
      ),
      surfaceSize: _phone,
      mediaQuery: _scale(2),
    );
    expect(
      tester.getSemantics(find.byType(SDGALink)),
      matchesSemantics(
        label: _long,
        isLink: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    // The icon is part of the tap target.
    await tester.tap(find.byKey(_iconKey));
    await tester.tap(find.textContaining(_long));
    expect(taps, 2);
    handle.dispose();
  });

  testWidgets('semantics: an inline link reads its icon\'s label', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    for (final inline in [false, true]) {
      await pumpSDGA(
        tester,
        SDGALink(
          key: ValueKey(inline),
          inline: inline,
          icon: const Icon(
            SDGAIconsStroke.link02,
            semanticLabel: 'opens in new tab',
          ),
          onPressed: () {},
          child: const Text('Docs'),
        ),
      );
      expect(
        tester.getSemantics(find.byType(SDGALink)),
        matchesSemantics(
          label: 'Docs\nopens in new tab',
          isLink: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
        reason: 'inline: $inline',
      );
    }
    handle.dispose();
  });

  testWidgets('inline + icon keeps the underline and state colours', (
    tester,
  ) async {
    await pumpSDGA(
      tester,
      Column(
        children: [
          SDGALink(
            inline: true,
            visited: true,
            icon: const Icon(SDGAIconsStroke.link04, key: Key('visited')),
            onPressed: () {},
            child: const Text('Visited link'),
          ),
          const SDGALink(
            inline: true,
            icon: Icon(SDGAIconsStroke.link04, key: Key('disabled')),
            child: Text.rich(TextSpan(text: 'Disabled link')),
          ),
        ],
      ),
    );
    final colors = colorsOf(tester);
    TextStyle styleOf(String text) =>
        DefaultTextStyle.of(tester.element(find.textContaining(text))).style;
    Color? iconColor(String key) =>
        IconTheme.of(tester.element(find.byKey(Key(key)))).color;
    expect(styleOf('Visited link').decoration, TextDecoration.underline);
    expect(styleOf('Visited link').color, colors.links.primaryVisited);
    expect(iconColor('visited'), colors.links.primaryVisited);
    expect(styleOf('Disabled link').decoration, TextDecoration.underline);
    expect(styleOf('Disabled link').color, colors.links.disabled);
    expect(iconColor('disabled'), colors.links.disabled);
    // Text.rich labels flow too: the icon is a span after the label.
    expect(
      tester
          .widget<Text>(find.textContaining('Disabled link'))
          .textSpan!
          .toPlainText(),
      'Disabled link\uFFFC',
    );
  });
}
