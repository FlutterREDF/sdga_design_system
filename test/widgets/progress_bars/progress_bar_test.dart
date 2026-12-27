import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../../helpers/helpers.dart';

final Finder _indicator = find.byType(LinearProgressIndicator);

LinearProgressIndicator _bar(WidgetTester tester) =>
    tester.widget<LinearProgressIndicator>(_indicator);

/// The visible track: the indicator is drawn wider than this and clipped to
/// it (see the corner fix in SDGAProgressBar).
final Finder _track = find
    .ancestor(of: _indicator, matching: find.byType(ClipRRect))
    .first;

/// The visible fill as a fraction of the track, undoing the indicator's
/// widening.
double? _fill(WidgetTester tester) {
  final double? value = _bar(tester).value;
  if (value == null) return null;
  final double track = tester.getSize(_track).width;
  final double drawn = tester.getSize(_indicator).width;
  return (value * drawn - (drawn - track)) / track;
}

Color? _textColor(WidgetTester tester, String text) => tester
    .widget<RichText>(
      find.descendant(of: find.text(text), matching: find.byType(RichText)),
    )
    .text
    .style
    ?.color;

Future<void> _pump(
  WidgetTester tester,
  Widget bar, {
  Brightness brightness = Brightness.light,
  TextDirection? textDirection,
  MediaQueryData Function(MediaQueryData)? mediaQuery,
}) => pumpSDGA(
  tester,
  Center(child: SizedBox(width: 320, child: bar)),
  brightness: brightness,
  textDirection: textDirection,
  mediaQuery: mediaQuery,
);

void main() {
  group('size', () {
    for (final (size, height, radius) in [
      (SDGAWidgetSize.small, 4.0, 4.0),
      (SDGAWidgetSize.medium, 8.0, 4.0),
      (SDGAWidgetSize.large, 16.0, 8.0),
    ]) {
      testWidgets('${size.name} is ${height}px high with ${radius}px corners', (
        tester,
      ) async {
        await _pump(tester, SDGAProgressBar(value: 0.5, size: size));
        expect(tester.getSize(_track), Size(320, height));
        expect(_bar(tester).minHeight, height);
        expect(_bar(tester).borderRadius, BorderRadius.circular(radius));
      });
    }

    testWidgets('defaults to small and brand', (tester) async {
      await _pump(tester, const SDGAProgressBar(value: 0.5));
      expect(tester.getSize(_track).height, 4);
      expect(_bar(tester).color, colorsOf(tester).backgrounds.primary);
    });

    testWidgets('a large bar grows with the text scale', (tester) async {
      await _pump(
        tester,
        const SDGAProgressBar(value: 0.5, size: SDGAWidgetSize.large),
        mediaQuery: (m) => m.copyWith(textScaler: const TextScaler.linear(2)),
      );
      expect(tester.getSize(_track).height, 28);
      expect(tester.takeException(), isNull);
    });

    for (final (size, radius) in [
      (SDGAWidgetSize.small, 4.0),
      (SDGAWidgetSize.large, 8.0),
    ]) {
      testWidgets('${size.name}: the fill keeps round corners near 0', (
        tester,
      ) async {
        // The rounded fill used to squash when narrower than two radii.
        for (final value in [0.0, 0.005, 0.02, 0.5, 1.0]) {
          await _pump(tester, SDGAProgressBar(value: value, size: size));
          await tester.pumpAndSettle();
          final double drawnFill =
              _bar(tester).value! * tester.getSize(_indicator).width;
          expect(drawnFill, greaterThanOrEqualTo(2 * radius - 1e-9));
          expect(_fill(tester), closeTo(value, 1e-9));
        }
      });
    }

    testWidgets('the indicator is widened toward the start edge in RTL', (
      tester,
    ) async {
      await _pump(
        tester,
        const SDGAProgressBar(value: 0.5),
        textDirection: TextDirection.rtl,
      );
      final track = tester.getRect(_track);
      final drawn = tester.getRect(_indicator);
      expect(drawn.left, track.left);
      expect(drawn.right, greaterThan(track.right));
    });

    testWidgets('works under parents that measure intrinsic size', (
      tester,
    ) async {
      // e.g. SliverFillRemaining(hasScrollBody: false), as in the example app.
      for (final size in SDGAWidgetSize.values) {
        await pumpSDGA(
          tester,
          CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Column(
                  children: [
                    SDGAProgressBar(value: 0.4, size: size, labelText: 'L'),
                    SDGAProgressBar(size: size),
                  ],
                ),
              ),
            ],
          ),
        );
        expect(tester.takeException(), isNull);
        await pumpSDGA(
          tester,
          Center(
            child: IntrinsicHeight(
              child: IntrinsicWidth(
                child: SDGAProgressBar(value: 0.4, size: size),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(_track).height,
          size == SDGAWidgetSize.large
              ? 16
              : size == SDGAWidgetSize.medium
              ? 8
              : 4,
        );
      }
    });

    testWidgets('label, bar and helper are 4px apart', (tester) async {
      await _pump(
        tester,
        const SDGAProgressBar(
          value: 0.5,
          labelText: 'Label',
          helperText: 'Help',
        ),
      );
      final label = tester.getRect(find.byType(SDGALabel));
      final bar = tester.getRect(_track);
      final helper = tester.getRect(find.byType(Row).last);
      expect(bar.top - label.bottom, 4);
      expect(helper.top - bar.bottom, 4);
    });
  });

  group('colors', () {
    for (final brightness in Brightness.values) {
      testWidgets('fill and track per style and state ($brightness)', (
        tester,
      ) async {
        await _pump(
          tester,
          const SDGAProgressBar(value: 0.5),
          brightness: brightness,
        );
        final colors = colorsOf(tester);
        expect(
          _bar(tester).color,
          colors.isDark
              ? colors.backgrounds.primary400
              : colors.backgrounds.primary,
        );
        expect(_bar(tester).backgroundColor, colors.backgrounds.neutral100);

        await _pump(
          tester,
          const SDGAProgressBar(value: 0.5, style: SDGAWidgetStyle.neutral),
          brightness: brightness,
        );
        expect(_bar(tester).color, colors.progressBars.fillNeutral);

        await _pump(
          tester,
          const SDGAProgressBar(value: 1, success: true),
          brightness: brightness,
        );
        expect(
          _bar(tester).color,
          colors.isDark ? colors.icons.success : colors.backgrounds.success,
        );

        await _pump(
          tester,
          const SDGAProgressBar(
            value: 0.5,
            style: SDGAWidgetStyle.neutral,
            error: true,
          ),
          brightness: brightness,
        );
        expect(
          _bar(tester).color,
          colors.isDark ? colors.icons.error : colors.backgrounds.error,
        );
      });

      testWidgets('helper text color and icon per state ($brightness)', (
        tester,
      ) async {
        await _pump(
          tester,
          const SDGAProgressBar(value: 0.5, helperText: 'Help'),
          brightness: brightness,
        );
        final colors = colorsOf(tester);
        expect(_textColor(tester, 'Help'), colors.texts.primaryParagraph);
        final icon = tester.widget<Icon>(find.byType(Icon));
        expect(icon.icon, SDGAIconsStroke.helpCircle);
        expect(icon.color, colors.texts.primaryParagraph);
        expect(icon.size, 16);

        await _pump(
          tester,
          const SDGAProgressBar(value: 1, success: true, helperText: 'Done'),
          brightness: brightness,
        );
        expect(_textColor(tester, 'Done'), colors.texts.success);
        var feedback = tester.widget<SDGAFeedbackIcon>(
          find.byType(SDGAFeedbackIcon),
        );
        expect(feedback.type, SDGAFeedbackIconType.success);
        expect(feedback.color, SDGAWidgetColor.success);
        expect(tester.getSize(find.byType(SDGAFeedbackIcon)).width, 16);

        await _pump(
          tester,
          const SDGAProgressBar(value: 0, error: true, helperText: 'Failed'),
          brightness: brightness,
        );
        expect(_textColor(tester, 'Failed'), colors.texts.error);
        feedback = tester.widget<SDGAFeedbackIcon>(
          find.byType(SDGAFeedbackIcon),
        );
        expect(feedback.type, SDGAFeedbackIconType.error);
        expect(feedback.color, SDGAWidgetColor.error);
      });
    }

    testWidgets('the percentage text is on-color', (tester) async {
      await _pump(
        tester,
        const SDGAProgressBar(value: 0.5, size: SDGAWidgetSize.large),
        brightness: Brightness.dark,
      );
      expect(_textColor(tester, '50%'), colorsOf(tester).texts.onColorPrimary);
    });
  });

  group('value', () {
    testWidgets('is passed to the indicator and clamped', (tester) async {
      await _pump(tester, const SDGAProgressBar(value: 0.25));
      expect(_fill(tester), closeTo(0.25, 1e-9));
      await _pump(tester, const SDGAProgressBar(value: 1.5));
      await tester.pumpAndSettle();
      expect(_fill(tester), closeTo(1, 1e-9));
    });

    testWidgets('success and error fill the whole bar', (tester) async {
      await _pump(tester, const SDGAProgressBar(value: 0, error: true));
      expect(_fill(tester), closeTo(1, 1e-9));
      await _pump(tester, const SDGAProgressBar(value: 0.4, success: true));
      expect(_fill(tester), closeTo(1, 1e-9));
    });

    testWidgets('null is indeterminate and animates', (tester) async {
      await _pump(tester, const SDGAProgressBar());
      expect(_fill(tester), isNull);
      expect(_bar(tester).controller, isNull);
      expect(tester.hasRunningAnimations, isTrue);
    });

    testWidgets('reduced motion pauses the indeterminate animation', (
      tester,
    ) async {
      await _pump(
        tester,
        const SDGAProgressBar(),
        mediaQuery: (m) => m.copyWith(disableAnimations: true),
      );
      expect(_fill(tester), isNull);
      expect(_bar(tester).controller, isNotNull);
      expect(_bar(tester).controller!.isAnimating, isFalse);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('animates value changes over 300ms', (tester) async {
      await _pump(tester, const SDGAProgressBar(value: 0.2));
      expect(_fill(tester), closeTo(0.2, 1e-9));

      await _pump(tester, const SDGAProgressBar(value: 0.6));
      expect(_fill(tester), closeTo(0.2, 1e-9));
      await tester.pump(const Duration(milliseconds: 150));
      // easeInOut is at its midpoint halfway through.
      expect(_fill(tester), closeTo(0.4, 0.001));
      await tester.pump(const Duration(milliseconds: 150));
      expect(_fill(tester), closeTo(0.6, 1e-9));
      // Done: settling takes no more than the frame that ends the animation.
      expect(await tester.pumpAndSettle(), lessThanOrEqualTo(2));
      expect(_fill(tester), closeTo(0.6, 1e-9));
    });

    testWidgets('jumps to the new value with reduced motion', (tester) async {
      MediaQueryData reduce(MediaQueryData m) =>
          m.copyWith(disableAnimations: true);
      await _pump(
        tester,
        const SDGAProgressBar(value: 0.2),
        mediaQuery: reduce,
      );
      await _pump(
        tester,
        const SDGAProgressBar(value: 0.6),
        mediaQuery: reduce,
      );
      expect(_fill(tester), closeTo(0.6, 1e-9));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('semantics and percentage show the target value at once', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const SDGAProgressBar(
          value: 0.2,
          size: SDGAWidgetSize.large,
          semanticsLabel: 'Upload',
        ),
      );
      await _pump(
        tester,
        const SDGAProgressBar(
          value: 0.6,
          size: SDGAWidgetSize.large,
          semanticsLabel: 'Upload',
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(_fill(tester), lessThan(0.6));
      expect(
        tester.getSemantics(_indicator),
        matchesSemantics(label: 'Upload', value: '60'),
      );
      expect(find.text('60%'), findsOneWidget);
      await tester.pumpAndSettle();
      handle.dispose();
    });

    testWidgets('switching from indeterminate does not animate', (
      tester,
    ) async {
      await _pump(tester, const SDGAProgressBar());
      await _pump(tester, const SDGAProgressBar(value: 0.6));
      expect(_fill(tester), closeTo(0.6, 1e-9));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('Material 3 (2024) track gap and stop indicator are off', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: sdgaTheme().copyWith(
            progressIndicatorTheme: const ProgressIndicatorThemeData(
              year2023: false,
              trackGap: 6,
              stopIndicatorRadius: 4,
            ),
          ),
          home: const Scaffold(
            body: SizedBox(width: 320, child: SDGAProgressBar(value: 0.5)),
          ),
        ),
      );
      expect(_bar(tester).trackGap, 0);
      expect(_bar(tester).stopIndicatorRadius, 0);
      expect(tester.takeException(), isNull);
    });
  });

  group('percentage', () {
    testWidgets('a large bar shows it at the end of the fill', (tester) async {
      await _pump(
        tester,
        const SDGAProgressBar(value: 0.5, size: SDGAWidgetSize.large),
      );
      final bar = tester.getRect(_track);
      final text = tester.getRect(find.text('50%'));
      expect(text.right, closeTo(bar.left + 160 - 8, 0.01));
      expect(text.center.dy, closeTo(bar.center.dy, 0.01));
    });

    testWidgets('follows RTL', (tester) async {
      await _pump(
        tester,
        const SDGAProgressBar(value: 0.5, size: SDGAWidgetSize.large),
        textDirection: TextDirection.rtl,
      );
      final bar = tester.getRect(_track);
      final text = tester.getRect(find.text('50%'));
      expect(text.left, closeTo(bar.right - 160 + 8, 0.01));
    });

    testWidgets('shows the real value in the error state', (tester) async {
      await _pump(
        tester,
        const SDGAProgressBar(
          value: 0,
          error: true,
          size: SDGAWidgetSize.large,
        ),
      );
      expect(find.text('0%'), findsOneWidget);
    });

    testWidgets('is hidden on small and medium bars', (tester) async {
      for (final size in [SDGAWidgetSize.small, SDGAWidgetSize.medium]) {
        await _pump(tester, SDGAProgressBar(value: 0.5, size: size));
        expect(find.text('50%'), findsNothing);
      }
    });

    testWidgets('is hidden when showPercentage is false', (tester) async {
      await _pump(
        tester,
        const SDGAProgressBar(
          value: 0.5,
          size: SDGAWidgetSize.large,
          showPercentage: false,
        ),
      );
      expect(find.text('50%'), findsNothing);
    });

    testWidgets('is hidden when the fill is too short', (tester) async {
      await _pump(
        tester,
        const SDGAProgressBar(value: 0.05, size: SDGAWidgetSize.large),
      );
      expect(find.text('5%'), findsNothing);
    });

    testWidgets('is hidden while indeterminate', (tester) async {
      await _pump(tester, const SDGAProgressBar(size: SDGAWidgetSize.large));
      expect(find.textContaining('%'), findsNothing);
    });
  });

  group('label and helper', () {
    testWidgets('labelText uses SDGALabel sized for the bar', (tester) async {
      await _pump(tester, const SDGAProgressBar(value: 0, labelText: 'Label'));
      expect(
        tester.widget<SDGALabel>(find.byType(SDGALabel)).size,
        SDGALabelSize.medium,
      );
      await _pump(
        tester,
        const SDGAProgressBar(
          value: 0,
          labelText: 'Label',
          size: SDGAWidgetSize.large,
        ),
      );
      expect(
        tester.widget<SDGALabel>(find.byType(SDGALabel)).size,
        SDGALabelSize.large,
      );
    });

    testWidgets('label and helper widgets get the DGA styles', (tester) async {
      await _pump(
        tester,
        const SDGAProgressBar(
          value: 0,
          label: Text('Label'),
          helper: Text('Help'),
        ),
      );
      final colors = colorsOf(tester);
      expect(_textColor(tester, 'Label'), colors.forms.fieldTextLabel);
      expect(_textColor(tester, 'Help'), colors.texts.primaryParagraph);
      final helperStyle = tester
          .widget<RichText>(
            find.descendant(
              of: find.text('Help'),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!;
      expect(helperStyle.fontSize, 12);
    });

    testWidgets('a long helper text wraps without overflowing', (tester) async {
      await _pump(
        tester,
        SDGAProgressBar(value: 0.5, helperText: 'A long helper text ' * 10),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(SDGAProgressBar)).width, 320);
    });
  });

  group('semantics', () {
    testWidgets('exposes the label and value', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const SDGAProgressBar(value: 0.5, labelText: 'Uploading'),
      );
      expect(
        tester.getSemantics(_indicator),
        matchesSemantics(label: 'Uploading', value: '50'),
      );
      // The visible label isn't read twice.
      expect(find.bySemanticsLabel('Uploading'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('error reports the real value, not the full bar', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const SDGAProgressBar(value: 0.3, error: true, semanticsLabel: 'Up'),
      );
      expect(
        tester.getSemantics(_indicator),
        matchesSemantics(label: 'Up', value: '30'),
      );
      handle.dispose();
    });

    testWidgets('the label is read once when semanticsLabel is also set', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const SDGAProgressBar(
          value: 0.5,
          labelText: 'Uploading',
          semanticsLabel: 'Uploading report',
        ),
      );
      // Only the bar's node carries text: the visible label is excluded.
      expect(find.bySemanticsLabel('Uploading'), findsNothing);
      expect(find.bySemanticsLabel('Uploading report'), findsOneWidget);
      expect(
        tester.getSemantics(_indicator),
        matchesSemantics(label: 'Uploading report', value: '50'),
      );
      handle.dispose();
    });

    testWidgets('semanticsValue overrides the value', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const SDGAProgressBar(
          value: 0.5,
          semanticsLabel: 'Steps',
          semanticsValue: '40',
        ),
      );
      expect(
        tester.getSemantics(_indicator),
        matchesSemantics(label: 'Steps', value: '40'),
      );

      // A percentage is passed through as it is.
      await _pump(
        tester,
        const SDGAProgressBar(
          value: 0.5,
          semanticsLabel: 'Steps',
          semanticsValue: '40%',
        ),
      );
      expect(
        tester.getSemantics(_indicator),
        matchesSemantics(label: 'Steps', value: '40%'),
      );
      handle.dispose();
    });
  });

  testWidgets('an indeterminate bar in a feedback state has no value', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      const SDGAProgressBar(error: true, labelText: 'Uploading'),
    );
    expect(find.bySemanticsLabel('Uploading'), findsOneWidget);
    final node = tester.getSemantics(find.bySemanticsLabel('Uploading'));
    expect(node.value, isEmpty);
    expect(tester.takeException(), isNull);
    handle.dispose();
  });

  group('asserts', () {
    test('success and error are exclusive', () {
      expect(
        () => SDGAProgressBar(success: true, error: !false),
        throwsAssertionError,
      );
    });

    test('onColor style is not supported', () {
      expect(
        () => SDGAProgressBar(style: SDGAWidgetStyle.values.last),
        throwsAssertionError,
      );
    });

    test('label and labelText are exclusive', () {
      expect(
        () => SDGAProgressBar(label: const Text('A'), labelText: 'A'),
        throwsAssertionError,
      );
    });
  });

  group('ProgressBarColorScheme', () {
    test('light and dark neutral fills', () {
      expect(
        SDGAColorScheme.light().progressBars.fillNeutral,
        SDGAColors.neutral.shade700,
      );
      expect(
        SDGAColorScheme.dark().progressBars.fillNeutral,
        SDGAColors.neutral.shade400,
      );
    });

    test('the unnamed constructor falls back to the default', () {
      SDGAColorScheme copy(SDGAColorScheme s) => SDGAColorScheme(
        alphas: s.alphas,
        backgrounds: s.backgrounds,
        borders: s.borders,
        buttons: s.buttons,
        controls: s.controls,
        forms: s.forms,
        globals: s.globals,
        icons: s.icons,
        links: s.links,
        steppers: s.steppers,
        tables: s.tables,
        tags: s.tags,
        texts: s.texts,
        tooltips: s.tooltips,
        isDark: s.isDark,
      );
      expect(copy(SDGAColorScheme.light()), SDGAColorScheme.light());
      expect(copy(SDGAColorScheme.dark()), SDGAColorScheme.dark());
    });

    test('lerp and equality include progressBars', () {
      final light = SDGAColorScheme.light();
      final dark = SDGAColorScheme.dark();
      expect(
        light.lerp(dark, 0.5).progressBars.fillNeutral,
        Color.lerp(
          light.progressBars.fillNeutral,
          dark.progressBars.fillNeutral,
          0.5,
        ),
      );
      expect(light.progressBars, ProgressBarColorScheme.light());
      expect(
        light.progressBars.hashCode,
        ProgressBarColorScheme.light().hashCode,
      );
      expect(light.progressBars, isNot(dark.progressBars));
      expect(light, isNot(_withNeutralFill(light, const Color(0xFF000000))));
    });
  });
}

SDGAColorScheme _withNeutralFill(SDGAColorScheme s, Color fill) =>
    SDGAColorScheme(
      alphas: s.alphas,
      backgrounds: s.backgrounds,
      borders: s.borders,
      buttons: s.buttons,
      controls: s.controls,
      forms: s.forms,
      globals: s.globals,
      icons: s.icons,
      links: s.links,
      steppers: s.steppers,
      tables: s.tables,
      tags: s.tags,
      texts: s.texts,
      tooltips: s.tooltips,
      isDark: s.isDark,
      progressBars: ProgressBarColorScheme(fillNeutral: fill),
    );
