import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

final Finder _slider = find.byType(Slider);
final Finder _rangeSlider = find.byType(RangeSlider);

/// A stateful host, so drags and key presses move the thumb as in an app.
class _Host extends StatefulWidget {
  const _Host({
    this.initial = 20,
    this.divisions,
    this.size = SDGAWidgetSize.small,
    this.enabled = true,
    this.focusNode,
    this.log,
  });

  final double initial;
  final int? divisions;
  final SDGAWidgetSize size;
  final bool enabled;
  final FocusNode? focusNode;
  final List<double>? log;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late double _value = widget.initial;

  @override
  Widget build(BuildContext context) {
    return SDGASlider(
      labelText: 'Volume',
      helperText: 'Help text',
      size: widget.size,
      min: 0,
      max: 100,
      divisions: widget.divisions,
      focusNode: widget.focusNode,
      value: _value,
      onChanged: widget.enabled
          ? (v) {
              widget.log?.add(v);
              setState(() => _value = v);
            }
          : null,
    );
  }
}

class _RangeHost extends StatefulWidget {
  const _RangeHost({
    this.initial = const RangeValues(20, 70),
    this.divisions,
    this.log,
    this.events,
  });

  final RangeValues initial;
  final int? divisions;
  final List<RangeValues>? log;

  /// 'start', 'changed' and 'end' with the values, in call order.
  final List<String>? events;

  @override
  State<_RangeHost> createState() => _RangeHostState();
}

class _RangeHostState extends State<_RangeHost> {
  late RangeValues _values = widget.initial;

  @override
  Widget build(BuildContext context) {
    return SDGARangeSlider(
      labelText: 'Price',
      min: 0,
      max: 100,
      divisions: widget.divisions,
      values: _values,
      onChanged: (v) {
        widget.log?.add(v);
        widget.events?.add('changed ${v.start}-${v.end}');
        setState(() => _values = v);
      },
      onChangeStart: widget.events == null
          ? null
          : (v) => widget.events!.add('start ${v.start}-${v.end}'),
      onChangeEnd: widget.events == null
          ? null
          : (v) => widget.events!.add('end ${v.start}-${v.end}'),
    );
  }
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection? textDirection,
  MediaQueryData Function(MediaQueryData)? mediaQuery,
}) => pumpSDGA(
  tester,
  Center(child: SizedBox(width: 340, child: child)),
  brightness: brightness,
  textDirection: textDirection,
  mediaQuery: mediaQuery,
);

/// The global x of the point that maps to [t] (0..1) on [finder]'s track,
/// for a thumb of [radius].
double _xAt(WidgetTester tester, Finder finder, double t, {double radius = 6}) {
  final Rect rect = tester.getRect(finder);
  return rect.left + radius + t * (rect.width - 2 * radius);
}

/// The style of the span that holds [text] (SDGALabel puts it in a child
/// span of a Text.rich).
TextStyle _styleOf(WidgetTester tester, String text) {
  final InlineSpan root = tester
      .widget<RichText>(
        find
            .descendant(of: find.text(text), matching: find.byType(RichText))
            .last,
      )
      .text;
  TextStyle? style;
  root.visitChildren((span) {
    if (span is TextSpan && span.text == text) {
      style = span.style;
      return false;
    }
    return true;
  });
  return root.style!.merge(style);
}

SliderThemeData _themeOf(WidgetTester tester, Finder finder) =>
    SliderTheme.of(tester.element(finder));

/// Matches a 2px stroked circle in [color] (the focus ring), centered at [x]
/// if given. Unlike `paints..circle`, it skips the other circles.
PaintPattern _ring(Color color, {double? x}) =>
    paints..something((method, args) {
      if (method != #drawCircle) return false;
      final Offset center = args[0] as Offset;
      final Paint paint = args[2] as Paint;
      return paint.style == PaintingStyle.stroke &&
          paint.strokeWidth == 2 &&
          // Paint.color is a plain Color; tokens may be a subclass.
          paint.color.toARGB32() == color.toARGB32() &&
          (x == null || (center.dx - x).abs() < 0.5);
    });

/// Every slider node in the semantics tree.
List<SemanticsNode> _sliderNodes(WidgetTester tester) =>
    allSemanticsNodes(tester).where((n) => n.flagsCollection.isSlider).toList();

void main() {
  tearDown(() {
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
  });

  group('size', () {
    for (final (size, track, thumb, labelFont, helperFont) in [
      (SDGAWidgetSize.small, 4.0, 12.0, 14.0, 12.0),
      (SDGAWidgetSize.medium, 8.0, 16.0, 16.0, 14.0),
    ]) {
      testWidgets('${size.name}: ${track}px track, ${thumb}px thumb', (
        tester,
      ) async {
        await _pump(tester, _Host(size: size));
        final SliderThemeData theme = _themeOf(tester, _slider);
        expect(theme.trackHeight, track);
        expect(theme.thumbShape!.getPreferredSize(true, false).width, thumb);
        expect(tester.getSize(_slider).height, 24);
        expect(_styleOf(tester, 'Volume').fontSize, labelFont);
        expect(_styleOf(tester, 'Help text').fontSize, helperFont);
        expect(_styleOf(tester, '20').fontSize, 12);
      });
    }

    testWidgets('label, slider and helper text are 4px apart', (tester) async {
      await _pump(tester, const _Host());
      final Rect label = tester.getRect(find.text('Volume'));
      final Rect slider = tester.getRect(_slider);
      final Rect helper = tester.getRect(find.text('Help text'));
      expect(slider.top - label.bottom, 4);
      expect(helper.top - slider.bottom, 4);
    });

    testWidgets('the track keeps its length while the value text changes', (
      tester,
    ) async {
      await _pump(tester, const _Host(initial: 0));
      final double width = tester.getSize(_slider).width;
      await tester.tapAt(
        Offset(_xAt(tester, _slider, 1), tester.getCenter(_slider).dy),
      );
      await tester.pump();
      expect(find.text('100'), findsWidgets);
      expect(tester.getSize(_slider).width, width);
    });

    testWidgets('grows with the text scale without overflowing', (
      tester,
    ) async {
      await _pump(
        tester,
        const _Host(size: SDGAWidgetSize.medium),
        mediaQuery: (m) => m.copyWith(textScaler: const TextScaler.linear(2)),
      );
      expect(tester.takeException(), isNull);
      expect(_styleOf(tester, 'Volume').fontSize, 16);
    });

    testWidgets('label, helper and value are optional', (tester) async {
      await _pump(
        tester,
        SDGASlider(value: 0.5, showValue: false, onChanged: (_) {}),
      );
      expect(find.byType(Text), findsNothing);
      expect(find.byType(SDGAFeedbackIcon), findsNothing);
    });
  });

  group('colors', () {
    for (final brightness in Brightness.values) {
      testWidgets('use the scheme tokens (${brightness.name})', (tester) async {
        await _pump(tester, const _Host(), brightness: brightness);
        final SDGAColorScheme colors = colorsOf(tester);
        final Color fill = colors.isDark
            ? colors.backgrounds.primary400
            : colors.backgrounds.primary;
        final SliderThemeData theme = _themeOf(tester, _slider);
        expect(theme.activeTrackColor, fill);
        expect(theme.inactiveTrackColor, colors.backgrounds.neutral100);
        expect(theme.thumbColor, fill);
        expect(_styleOf(tester, '20').color, colors.texts.primaryParagraph);
        expect(
          _styleOf(tester, 'Help text').color,
          colors.texts.primaryParagraph,
        );
        expect(
          _slider,
          paints
            ..rrect(color: colors.backgrounds.neutral100)
            ..rrect(color: fill)
            ..circle(color: fill)
            ..circle(color: colors.borders.success),
        );
      });
    }

    testWidgets('a disabled slider uses the disabled tokens', (tester) async {
      await _pump(tester, const _Host(enabled: false));
      await tester.pumpAndSettle();
      final SDGAColorScheme colors = colorsOf(tester);
      expect(
        _slider,
        paints
          ..rrect(color: colors.globals.backgroundDisabled)
          ..rrect(color: colors.globals.backgroundDisabledPrimary)
          ..circle(color: colors.globals.backgroundDisabledPrimary),
      );
      expect(_styleOf(tester, '20').color, colors.globals.textDefaultDisabled);
      expect(
        _styleOf(tester, 'Volume').color,
        colors.globals.textDefaultDisabled,
      );
    });

    testWidgets('the active track starts on the right in RTL', (tester) async {
      await _pump(
        tester,
        const _Host(initial: 20),
        textDirection: TextDirection.rtl,
      );
      final Rect box = tester.getRect(_slider);
      final SDGAColorScheme colors = colorsOf(tester);
      final double y = (box.height - 4) / 2;
      // The active part ends at the right edge and covers 20% of the values.
      final double thumbX = box.width - 6 - 0.2 * (box.width - 12);
      expect(
        _slider,
        paints
          ..rrect(color: colors.backgrounds.neutral100)
          ..rrect(
            rrect: RRect.fromLTRBR(
              thumbX,
              y,
              box.width,
              y + 4,
              const Radius.circular(4),
            ),
            color: colors.backgrounds.primary,
          ),
      );
    });

    testWidgets('looks the same with a Material 2 theme', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(useMaterial3: false).applySDGATheme(),
          home: const Scaffold(
            body: Center(child: SizedBox(width: 340, child: _Host())),
          ),
        ),
      );
      final SDGAColorScheme colors = colorsOf(tester);
      expect(tester.getSize(_slider).height, 24);
      expect(
        _slider,
        paints
          ..rrect(color: colors.backgrounds.neutral100)
          ..rrect(color: colors.backgrounds.primary)
          ..circle(color: colors.backgrounds.primary),
      );
    });
  });

  group('interaction', () {
    testWidgets('dragging the thumb changes the value', (tester) async {
      final log = <double>[];
      await _pump(tester, _Host(log: log));
      final double y = tester.getCenter(_slider).dy;
      final TestGesture gesture = await tester.startGesture(
        Offset(_xAt(tester, _slider, 0.2), y),
      );
      await gesture.moveTo(Offset(_xAt(tester, _slider, 0.6), y));
      await gesture.up();
      await tester.pump();
      expect(log.last, closeTo(60, 0.5));
      expect(find.text('60'), findsOneWidget);
    });

    testWidgets('tapping the track jumps to that value', (tester) async {
      final log = <double>[];
      await _pump(tester, _Host(log: log, divisions: 10));
      await tester.tapAt(
        Offset(_xAt(tester, _slider, 0.81), tester.getCenter(_slider).dy),
      );
      await tester.pump();
      expect(log.last, 80);
    });

    testWidgets('tapping in RTL measures from the right', (tester) async {
      final log = <double>[];
      await _pump(
        tester,
        _Host(log: log, divisions: 10),
        textDirection: TextDirection.rtl,
      );
      // 30% from the left is 70% from the right.
      await tester.tapAt(
        Offset(_xAt(tester, _slider, 0.3), tester.getCenter(_slider).dy),
      );
      await tester.pump();
      expect(log.last, 70);
    });

    for (final direction in TextDirection.values) {
      testWidgets('arrow keys move the thumb (${direction.name})', (
        tester,
      ) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        final log = <double>[];
        await _pump(
          tester,
          _Host(log: log, divisions: 10, focusNode: focusNode),
          textDirection: direction,
        );
        focusNode.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();
        expect(
          log.last,
          closeTo(direction == TextDirection.ltr ? 30 : 10, 1e-9),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pump();
        expect(
          log.last,
          closeTo(direction == TextDirection.ltr ? 40 : 20, 1e-9),
        );
      });
    }

    testWidgets('a disabled slider ignores taps and keys', (tester) async {
      final log = <double>[];
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await _pump(
        tester,
        _Host(log: log, enabled: false, focusNode: focusNode),
      );
      await tester.tapAt(
        Offset(_xAt(tester, _slider, 0.9), tester.getCenter(_slider).dy),
      );
      focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(log, isEmpty);
      expect(find.text('20'), findsOneWidget);
    });

    testWidgets('max == min disables the thumbs too', (tester) async {
      final events = <String>[];
      await _pump(
        tester,
        Column(
          children: [
            SDGASlider(
              value: 5,
              min: 5,
              max: 5,
              onChanged: (_) => events.add('changed'),
              onChangeStart: (_) => events.add('start'),
              onChangeEnd: (_) => events.add('end'),
            ),
            SDGARangeSlider(
              values: const RangeValues(5, 5),
              min: 5,
              max: 5,
              onChanged: (_) => events.add('range changed'),
              onChangeStart: (_) => events.add('range start'),
              onChangeEnd: (_) => events.add('range end'),
            ),
          ],
        ),
      );
      expect(tester.widget<Slider>(find.byType(Slider)).onChanged, isNull);
      expect(tester.widget<Slider>(find.byType(Slider)).onChangeStart, isNull);
      expect(tester.widget<Slider>(find.byType(Slider)).onChangeEnd, isNull);
      final range = tester.widget<RangeSlider>(find.byType(RangeSlider));
      expect(range.onChanged, isNull);
      expect(range.onChangeStart, isNull);
      expect(range.onChangeEnd, isNull);
      await tester.drag(find.byType(Slider), const Offset(40, 0));
      await tester.drag(find.byType(RangeSlider), const Offset(40, 0));
      expect(events, isEmpty);
    });

    testWidgets('reports drag start and end', (tester) async {
      final events = <String>[];
      await _pump(
        tester,
        SDGASlider(
          value: 0.5,
          onChanged: (_) {},
          onChangeStart: (_) => events.add('start'),
          onChangeEnd: (_) => events.add('end'),
        ),
      );
      await tester.drag(_slider, const Offset(40, 0));
      expect(events, ['start', 'end']);
    });

    testWidgets('hovering the thumb draws the ripple halo', (tester) async {
      // Flutter shows hover highlights in keyboard/mouse mode only.
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      await _pump(tester, const _Host());
      final Color ripple = colorsOf(tester).controls.rippleEffect;
      PaintPattern halo() => paints
        ..something((method, args) {
          if (method != #drawCircle) return false;
          final Paint paint = args[2] as Paint;
          return args[1] == 10.0 &&
              paint.style == PaintingStyle.fill &&
              paint.color.toARGB32() == ripple.toARGB32();
        });
      expect(_slider, isNot(halo()));

      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      final Offset thumb = Offset(
        _xAt(tester, _slider, 0.2),
        tester.getCenter(_slider).dy,
      );
      // Enter the slider first, then reach the thumb.
      await mouse.moveTo(thumb + const Offset(0, 8));
      await tester.pump();
      await mouse.moveTo(thumb);
      await tester.pumpAndSettle();
      expect(_slider, halo());
    });

    testWidgets('draws a focus ring in keyboard mode only', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await _pump(tester, _Host(focusNode: focusNode));
      final SDGAColorScheme colors = colorsOf(tester);
      PaintPattern ring() => _ring(colors.borders.black);

      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      focusNode.requestFocus();
      await tester.pumpAndSettle();
      expect(_slider, isNot(ring()));

      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      await tester.pumpAndSettle();
      expect(_slider, ring());

      focusNode.unfocus();
      await tester.pumpAndSettle();
      expect(_slider, isNot(ring()));
    });
  });

  group('semantics', () {
    testWidgets('the label and the shown value are announced', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, const _Host());
      expect(
        tester.getSemantics(_slider),
        containsSemantics(
          label: 'Volume',
          value: '20',
          increasedValue: '25',
          decreasedValue: '15',
          isSlider: true,
          isEnabled: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('a disabled slider is announced as disabled', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, const _Host(enabled: false));
      expect(
        tester.getSemantics(_slider),
        containsSemantics(
          label: 'Volume',
          isSlider: true,
          isEnabled: false,
          hasIncreaseAction: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('semanticFormatterCallback and valueFormatter win', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        SDGASlider(
          value: 0.25,
          valueFormatter: (v) => '${(v * 100).round()}%',
          semanticFormatterCallback: (v) => 'quarter',
          onChanged: (_) {},
        ),
      );
      expect(find.text('25%'), findsOneWidget);
      expect(_sliderNodes(tester).single.value, 'quarter');
      handle.dispose();
    });
  });

  group('value text', () {
    for (final (min, max, divisions, value, expected) in [
      (0.0, 100.0, null, 47.4, '47'),
      (0.0, 1.0, null, 0.47, '0.47'),
      (0.0, 10.0, null, 4.75, '4.8'),
      (0.0, 1.0, 4, 0.25, '0.25'),
      (0.0, 1.0, 10, 0.3, '0.3'),
      (0.0, 50.0, 5, 30.0, '30'),
    ]) {
      testWidgets('min $min max $max divisions $divisions shows $expected', (
        tester,
      ) async {
        await _pump(
          tester,
          SDGASlider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: (_) {},
          ),
        );
        expect(find.text(expected), findsOneWidget);
      });
    }
  });

  group('range', () {
    testWidgets('shows the start value before the track and the end after', (
      tester,
    ) async {
      await _pump(tester, const _RangeHost());
      final Rect slider = tester.getRect(_rangeSlider);
      expect(tester.getRect(find.text('20')).right, lessThan(slider.left));
      expect(tester.getRect(find.text('70')).left, greaterThan(slider.right));
    });

    testWidgets('mirrors the values in RTL', (tester) async {
      await _pump(tester, const _RangeHost(), textDirection: TextDirection.rtl);
      final Rect slider = tester.getRect(_rangeSlider);
      expect(tester.getRect(find.text('20')).left, greaterThan(slider.right));
      expect(tester.getRect(find.text('70')).right, lessThan(slider.left));
    });

    for (final brightness in Brightness.values) {
      testWidgets('paints both thumbs with the tokens (${brightness.name})', (
        tester,
      ) async {
        await _pump(tester, const _RangeHost(), brightness: brightness);
        final SDGAColorScheme colors = colorsOf(tester);
        final Color fill = colors.isDark
            ? colors.backgrounds.primary400
            : colors.backgrounds.primary;
        expect(
          _rangeSlider,
          paints
            ..rrect(color: colors.backgrounds.neutral100)
            ..rrect(color: fill)
            ..circle(color: fill)
            ..circle(color: colors.borders.success)
            ..circle(color: fill)
            ..circle(color: colors.borders.success),
        );
      });
    }

    testWidgets('dragging the start thumb past the end thumb stops there', (
      tester,
    ) async {
      final log = <RangeValues>[];
      await _pump(tester, _RangeHost(log: log));
      final double y = tester.getCenter(_rangeSlider).dy;
      final TestGesture gesture = await tester.startGesture(
        Offset(_xAt(tester, _rangeSlider, 0.2), y),
      );
      await gesture.moveTo(Offset(_xAt(tester, _rangeSlider, 0.95), y));
      await gesture.up();
      await tester.pump();
      expect(log, isNotEmpty);
      for (final v in log) {
        expect(v.start, lessThanOrEqualTo(v.end));
      }
      expect(log.last.end, 70);
    });

    testWidgets('dragging the end thumb moves the end value', (tester) async {
      final log = <RangeValues>[];
      await _pump(tester, _RangeHost(log: log));
      final double y = tester.getCenter(_rangeSlider).dy;
      final TestGesture gesture = await tester.startGesture(
        Offset(_xAt(tester, _rangeSlider, 0.7), y),
      );
      await gesture.moveTo(Offset(_xAt(tester, _rangeSlider, 0.9), y));
      await gesture.up();
      await tester.pump();
      expect(log.last.start, 20);
      expect(log.last.end, closeTo(90, 0.5));
    });

    for (final direction in TextDirection.values) {
      testWidgets('Tab focuses each thumb and arrows move it '
          '(${direction.name})', (tester) async {
        final log = <RangeValues>[];
        await _pump(
          tester,
          _RangeHost(log: log, divisions: 10),
          textDirection: direction,
        );
        final bool ltr = direction == TextDirection.ltr;

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();
        expect(log.last, RangeValues(ltr ? 30 : 10, 70));

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        expect(log.last, RangeValues(ltr ? 30 : 10, 60));
      });
    }

    testWidgets('a keyboard edit calls onChangeStart and onChangeEnd', (
      tester,
    ) async {
      final events = <String>[];
      await _pump(tester, _RangeHost(divisions: 10, events: events));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(events, ['start 20.0-70.0', 'changed 30.0-70.0', 'end 30.0-70.0']);
    });

    testWidgets('a drag calls onChangeStart and onChangeEnd once', (
      tester,
    ) async {
      final events = <String>[];
      await _pump(tester, _RangeHost(events: events));
      final double y = tester.getCenter(_rangeSlider).dy;
      final TestGesture gesture = await tester.startGesture(
        Offset(_xAt(tester, _rangeSlider, 0.7), y),
      );
      await gesture.moveTo(Offset(_xAt(tester, _rangeSlider, 0.8), y));
      await gesture.moveTo(Offset(_xAt(tester, _rangeSlider, 0.9), y));
      await gesture.up();
      await tester.pump();
      expect(events.where((e) => e.startsWith('start')), hasLength(1));
      expect(events.where((e) => e.startsWith('end')), hasLength(1));
      expect(events.first, startsWith('start'));
      expect(events.last, startsWith('end'));
    });

    testWidgets('in directional navigation, arrows move focus until Enter', (
      tester,
    ) async {
      final log = <RangeValues>[];
      await _pump(
        tester,
        _RangeHost(log: log, divisions: 10),
        mediaQuery: (m) =>
            m.copyWith(navigationMode: NavigationMode.directional),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(log, isEmpty);
    });

    testWidgets('arrow keys stop the thumbs where they meet', (tester) async {
      final log = <RangeValues>[];
      await _pump(
        tester,
        _RangeHost(log: log, divisions: 10, initial: const RangeValues(40, 50)),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();
      }
      expect(log.last, const RangeValues(50, 50));
    });

    testWidgets('draws the focus ring on the focused thumb only', (
      tester,
    ) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      await _pump(tester, const _RangeHost());
      final SDGAColorScheme colors = colorsOf(tester);
      final double x0 = tester.getRect(_rangeSlider).left;
      PaintPattern ringAt(double t) =>
          _ring(colors.borders.black, x: _xAt(tester, _rangeSlider, t) - x0);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_rangeSlider, ringAt(0.2));
      expect(_rangeSlider, isNot(ringAt(0.7)));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_rangeSlider, ringAt(0.7));
      expect(_rangeSlider, isNot(ringAt(0.2)));
    });

    testWidgets('a disabled range slider ignores drags', (tester) async {
      await _pump(
        tester,
        SDGARangeSlider(
          values: const RangeValues(0.2, 0.7),
          onChanged: null,
          labelText: 'Price',
        ),
      );
      await tester.drag(_rangeSlider, const Offset(100, 0));
      await tester.pump();
      expect(find.text('0.20'), findsOneWidget);
      expect(
        _styleOf(tester, 'Price').color,
        colorsOf(tester).globals.textDefaultDisabled,
      );
    });

    for (final (name, slider) in [
      (
        'without onChanged',
        SDGARangeSlider(values: const RangeValues(0.2, 0.7), onChanged: null),
      ),
      (
        'with max == min',
        SDGARangeSlider(
          values: const RangeValues(5, 5),
          min: 5,
          max: 5,
          onChanged: (_) {},
        ),
      ),
    ]) {
      testWidgets('a disabled range slider $name takes no focus', (
        tester,
      ) async {
        await _pump(tester, slider);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final BuildContext? focused =
            FocusManager.instance.primaryFocus?.context;
        final Finder inRange = find.descendant(
          of: find.byType(RangeSlider),
          matching: find.byElementPredicate((e) => e == focused),
        );
        expect(inRange, findsNothing);
      });
    }

    testWidgets('the label is announced for the thumbs', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, const _RangeHost());
      expect(find.bySemanticsLabel('Price'), findsOneWidget);
      final values = allSemanticsNodes(tester)
          .where((n) => n.flagsCollection.isSlider)
          .map((n) => n.value)
          .toList();
      expect(values, ['20', '70']);
      handle.dispose();
    });
  });
}
