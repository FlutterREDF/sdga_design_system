import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_design_system/src/widgets/indicators/sdga_spinner.dart'
    show SDGAIconThemeSpinner;
import 'package:sdga_icons/sdga_icons.dart';

import '../../helpers/helpers.dart';

enum _Kind { button, destructive, icon, destructiveIcon, fab, extendedFab }

const Duration _fade = Duration(milliseconds: 200);

final Finder _spinner = find.byType(SDGAIconThemeSpinner);
final Finder _button = find.byType(SDGAButton);

Widget _build(
  _Kind kind, {
  SDGAWidgetSize size = SDGAWidgetSize.large,
  bool loading = false,
  String? loadingLabel,
  VoidCallback? onPressed,
  VoidCallback? onLongPress,
  FocusNode? focusNode,
  SDGAButtonStyle style = SDGAButtonStyle.primaryBrand,
}) {
  const icon = Icon(SDGAIconsStroke.add01);
  switch (kind) {
    case _Kind.button:
      return SDGAButton(
        size: size,
        style: style,
        loading: loading,
        loadingLabel: loadingLabel,
        onPressed: onPressed,
        onLongPress: onLongPress,
        focusNode: focusNode,
        leadingIcon: icon,
        trailingIcon: icon,
        child: const Text('Submit'),
      );
    case _Kind.destructive:
      return SDGAButton.destructive(
        size: size,
        loading: loading,
        loadingLabel: loadingLabel,
        onPressed: onPressed,
        focusNode: focusNode,
        child: const Text('Delete'),
      );
    case _Kind.icon:
      return SDGAButton.icon(
        size: size,
        loading: loading,
        loadingLabel: loadingLabel,
        onPressed: onPressed,
        focusNode: focusNode,
        tooltip: 'Add',
        icon: icon,
      );
    case _Kind.destructiveIcon:
      return SDGAButton.destructiveIcon(
        size: size,
        loading: loading,
        onPressed: onPressed,
        focusNode: focusNode,
        icon: const Icon(SDGAIconsStroke.delete02),
      );
    case _Kind.fab:
      return SDGAButton.fab(
        loading: loading,
        onPressed: onPressed,
        focusNode: focusNode,
        icon: icon,
      );
    case _Kind.extendedFab:
      return SDGAButton.fab(
        loading: loading,
        onPressed: onPressed,
        focusNode: focusNode,
        icon: icon,
        child: const Text('New request'),
      );
  }
}

Future<void> _pump(
  WidgetTester tester,
  Widget button, {
  TextDirection? textDirection,
  Locale? locale,
  MediaQueryData Function(MediaQueryData)? mediaQuery,
}) => pumpSDGA(
  tester,
  Center(child: button),
  textDirection: textDirection,
  locale: locale,
  mediaQuery: mediaQuery,
);

Color? _labelColor(WidgetTester tester, String text) =>
    DefaultTextStyle.of(tester.element(find.text(text))).style.color;

Color? _spinnerColor(WidgetTester tester) =>
    IconTheme.of(tester.element(_spinner)).color;

// The label's Opacity is the one that keeps its semantics.
double _contentOpacity(WidgetTester tester) => tester
    .renderObject<RenderAnimatedOpacity>(
      find.descendant(of: _button, matching: find.byType(AnimatedOpacity)),
    )
    .opacity
    .value;

void main() {
  group('layout', () {
    for (final direction in TextDirection.values) {
      for (final kind in _Kind.values) {
        for (final size in SDGAWidgetSize.values) {
          if ((kind == _Kind.fab || kind == _Kind.extendedFab) &&
              size != SDGAWidgetSize.large) {
            continue;
          }
          testWidgets('${kind.name} ${size.name} ${direction.name}: same size, '
              'spinner centred', (tester) async {
            await _pump(
              tester,
              _build(kind, size: size, onPressed: () {}),
              textDirection: direction,
            );
            final Rect idle = tester.getRect(_button);
            expect(_spinner, findsNothing);

            await _pump(
              tester,
              _build(kind, size: size, loading: true, onPressed: () {}),
              textDirection: direction,
            );
            await tester.pump(_fade);
            expect(tester.getRect(_button), idle);
            expect(_spinner, findsOneWidget);
            expect(tester.getCenter(_spinner), idle.center);
            expect(
              tester.getSize(_spinner),
              Size.square(size == SDGAWidgetSize.small ? 16 : 20),
            );
            expect(_contentOpacity(tester), 0);
          });
        }
      }
    }

    testWidgets('a full-width button keeps its width', (tester) async {
      Widget build(bool loading) => SizedBox(
        width: 300,
        child: SDGAButton(
          loading: loading,
          onPressed: () {},
          child: const Text('Submit'),
        ),
      );
      await _pump(tester, build(false));
      final Size idle = tester.getSize(_button);
      expect(idle.width, 300);
      await _pump(tester, build(true));
      expect(tester.getSize(_button), idle);
    });
  });

  testWidgets('the cross-fade settles both ways', (tester) async {
    await _pump(tester, _build(_Kind.button, onPressed: () {}));
    expect(_contentOpacity(tester), 1);

    await _pump(tester, _build(_Kind.button, loading: true, onPressed: () {}));
    await tester.pump(const Duration(milliseconds: 75));
    expect(_contentOpacity(tester), inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 100));
    expect(_contentOpacity(tester), 0);

    await _pump(tester, _build(_Kind.button, onPressed: () {}));
    // The spinner fades out, then leaves the tree, so nothing keeps
    // animating.
    await tester.pumpAndSettle();
    expect(_spinner, findsNothing);
    expect(_contentOpacity(tester), 1);
  });

  group('colours', () {
    for (final style in SDGAButtonStyle.values) {
      testWidgets('${style.name}: not disabled, spinner in the label colour', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          Column(
            children: [
              SDGAButton(
                style: style,
                onPressed: () {},
                child: const Text('Idle'),
              ),
              SDGAButton(
                style: style,
                loading: true,
                onPressed: () {},
                child: const Text('Busy'),
              ),
              SDGAButton(style: style, child: const Text('Off')),
            ],
          ),
        );
        await tester.pump(_fade);
        expect(_labelColor(tester, 'Busy'), _labelColor(tester, 'Idle'));
        expect(_labelColor(tester, 'Busy'), isNot(_labelColor(tester, 'Off')));
        expect(_spinnerColor(tester), _labelColor(tester, 'Idle'));
      });
    }

    for (final style in SDGADestructiveButtonStyle.values) {
      testWidgets('destructive ${style.name}: spinner in the label colour', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          Column(
            children: [
              SDGAButton.destructive(
                style: style,
                onPressed: () {},
                child: const Text('Idle'),
              ),
              SDGAButton.destructive(
                style: style,
                loading: true,
                onPressed: () {},
                child: const Text('Busy'),
              ),
            ],
          ),
        );
        await tester.pump(_fade);
        expect(_labelColor(tester, 'Busy'), _labelColor(tester, 'Idle'));
        expect(_spinnerColor(tester), _labelColor(tester, 'Idle'));
      });
    }

    testWidgets('destructive primary: white spinner', (tester) async {
      await _pump(
        tester,
        _build(_Kind.destructive, loading: true, onPressed: () {}),
      );
      await tester.pump(_fade);
      expect(_spinnerColor(tester), _labelColor(tester, 'Delete'));
      expect(_spinnerColor(tester), colorsOf(tester).texts.onColorPrimary);
    });

    testWidgets('no pressed or hovered colour while loading', (tester) async {
      Color? background() =>
          (tester
                      .widget<DecoratedBox>(
                        find
                            .descendant(
                              of: _button,
                              matching: find.byType(DecoratedBox),
                            )
                            .first,
                      )
                      .decoration
                  as BoxDecoration)
              .color;
      await _pump(
        tester,
        _build(_Kind.button, loading: true, onPressed: () {}),
      );
      await tester.pump(_fade);
      final Color? idle = background();
      final TestGesture gesture = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      addTearDown(gesture.removePointer);
      await gesture.addPointer(location: tester.getCenter(_button));
      await tester.pump(_fade);
      expect(background(), idle);
      await gesture.down(tester.getCenter(_button));
      await tester.pump(_fade);
      expect(background(), idle);
      await gesture.up();
      await tester.pump(_fade);
    });

    testWidgets('a disabled loading button shows the disabled colours', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        const Column(
          children: [
            SDGAButton(child: Text('Off')),
            SDGAButton(loading: true, child: Text('Busy')),
          ],
        ),
      );
      await tester.pump(_fade);
      expect(_spinner, findsOneWidget);
      expect(_spinnerColor(tester), _labelColor(tester, 'Off'));
    });
  });

  group('behaviour', () {
    testWidgets('taps, long presses and keys are ignored', (tester) async {
      var taps = 0;
      var longPresses = 0;
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await _pump(
        tester,
        _build(
          _Kind.button,
          loading: true,
          onPressed: () => taps++,
          onLongPress: () => longPresses++,
          focusNode: focusNode,
        ),
      );
      await tester.tap(_button);
      await tester.longPress(_button);
      focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump(_fade);
      expect(taps, 0);
      expect(longPresses, 0);

      await _pump(
        tester,
        _build(
          _Kind.button,
          onPressed: () => taps++,
          onLongPress: () => longPresses++,
          focusNode: focusNode,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(_button);
      expect(taps, 1);
    });

    testWidgets('keeps its focus when loading starts and ends', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await _pump(
        tester,
        _build(_Kind.button, onPressed: () {}, focusNode: focusNode),
      );
      focusNode.requestFocus();
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);

      await _pump(
        tester,
        _build(
          _Kind.button,
          loading: true,
          onPressed: () {},
          focusNode: focusNode,
        ),
      );
      await tester.pump(_fade);
      expect(focusNode.hasFocus, isTrue);

      await _pump(
        tester,
        _build(_Kind.button, onPressed: () {}, focusNode: focusNode),
      );
      await tester.pumpAndSettle();
      expect(focusNode.hasFocus, isTrue);
    });

    testWidgets('a loading button can be focused', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await _pump(
        tester,
        _build(
          _Kind.icon,
          loading: true,
          onPressed: () {},
          focusNode: focusNode,
        ),
      );
      focusNode.requestFocus();
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);
    });
  });

  group('semantics', () {
    testWidgets('keeps the label, adds the loading value, no tap action', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        _build(_Kind.button, loading: true, onPressed: () {}),
      );
      await tester.pump(_fade);
      expect(
        tester.getSemantics(_button),
        matchesSemantics(
          label: 'Submit',
          value: 'Loading',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasFocusAction: true,
          hasTapAction: false,
          hasLongPressAction: false,
        ),
      );

      await _pump(tester, _build(_Kind.button, onPressed: () {}));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(_button),
        matchesSemantics(
          label: 'Submit',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasFocusAction: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('Arabic, RTL', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        _build(_Kind.destructive, loading: true, onPressed: () {}),
        locale: const Locale('ar'),
        textDirection: TextDirection.rtl,
      );
      await tester.pump(_fade);
      final data = tester.getSemantics(_button).getSemanticsData();
      expect(data.label, 'Delete');
      expect(data.value, 'جارٍ التحميل');
      handle.dispose();
    });

    testWidgets('a custom loadingLabel', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        _build(
          _Kind.button,
          loading: true,
          loadingLabel: 'جارٍ الإرسال',
          onPressed: () {},
        ),
      );
      await tester.pump(_fade);
      expect(
        tester.getSemantics(_button).getSemanticsData().value,
        'جارٍ الإرسال',
      );
      handle.dispose();
    });

    testWidgets('an icon button keeps its tooltip label', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _build(_Kind.icon, loading: true, onPressed: () {}));
      await tester.pump(_fade);
      final data = tester.getSemantics(_button).getSemanticsData();
      expect(data.tooltip, 'Add');
      expect(data.value, 'Loading');
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      handle.dispose();
    });

    testWidgets('a disabled loading button is announced disabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _build(_Kind.button, loading: true));
      await tester.pump(_fade);
      final data = tester.getSemantics(_button).getSemanticsData();
      expect(data.flagsCollection.isEnabled, Tristate.isFalse);
      expect(data.value, 'Loading');
      handle.dispose();
    });
  });

  group('announcement', () {
    List<Object?> recordAnnouncements(WidgetTester tester) {
      final calls = <Object?>[];
      tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<dynamic>(SystemChannels.accessibility, (
            msg,
          ) async {
            calls.add(msg);
            return null;
          });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
            .setMockDecodedMessageHandler<dynamic>(
              SystemChannels.accessibility,
              null,
            ),
      );
      return calls;
    }

    List<String> announced(List<Object?> calls) => [
      for (final call in calls)
        if (call is Map && call['type'] == 'announce')
          (call['data'] as Map)['message'] as String,
    ];

    MediaQueryData supports(MediaQueryData data) =>
        data.copyWith(supportsAnnounce: true);

    testWidgets('announces once when loading starts', (tester) async {
      final calls = recordAnnouncements(tester);
      await _pump(
        tester,
        _build(_Kind.button, loading: true, onPressed: () {}),
        mediaQuery: supports,
      );
      // Built loading: nothing to announce.
      expect(announced(calls), isEmpty);

      await _pump(
        tester,
        _build(_Kind.button, onPressed: () {}),
        mediaQuery: supports,
      );
      await tester.pumpAndSettle();
      expect(announced(calls), isEmpty);

      await _pump(
        tester,
        _build(_Kind.button, loading: true, onPressed: () {}),
        mediaQuery: supports,
      );
      await tester.pump(_fade);
      await _pump(
        tester,
        _build(_Kind.button, loading: true, onPressed: () {}),
        mediaQuery: supports,
      );
      expect(announced(calls), ['Loading']);
      expect(find.bySemanticsLabel('Loading'), findsNothing);
    });

    testWidgets('a live region where announcements are not supported', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final calls = recordAnnouncements(tester);
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      MediaQueryData unsupported(MediaQueryData data) =>
          data.copyWith(supportsAnnounce: false);
      await _pump(
        tester,
        _build(_Kind.button, onPressed: () {}, focusNode: focusNode),
        mediaQuery: unsupported,
      );
      focusNode.requestFocus();
      await tester.pump();
      final Rect idle = tester.getRect(_button);
      await _pump(
        tester,
        _build(
          _Kind.button,
          loading: true,
          loadingLabel: 'Sending',
          onPressed: () {},
          focusNode: focusNode,
        ),
        mediaQuery: unsupported,
      );
      await tester.pump(_fade);
      expect(announced(calls), isEmpty);
      final Finder region = find.bySemanticsLabel('Sending');
      expect(region, findsOneWidget);
      expect(
        tester
            .getSemantics(region)
            .getSemanticsData()
            .flagsCollection
            .isLiveRegion,
        isTrue,
      );
      expect(tester.getRect(_button), idle);
      expect(focusNode.hasFocus, isTrue);

      await _pump(
        tester,
        _build(_Kind.button, onPressed: () {}, focusNode: focusNode),
        mediaQuery: unsupported,
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Sending'), findsNothing);
      expect(focusNode.hasFocus, isTrue);
      handle.dispose();
    });
  });
}
