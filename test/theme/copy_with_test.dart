import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../helpers/helpers.dart';

double _contrast(Color fg, Color bg) {
  final double a = fg.computeLuminance();
  final double b = bg.computeLuminance();
  return a > b ? (a + 0.05) / (b + 0.05) : (b + 0.05) / (a + 0.05);
}

void main() {
  const Color pink = Color(0xFFFF00FF);

  for (final scheme in [SDGAColorScheme.light(), SDGAColorScheme.dark()]) {
    group(scheme.isDark ? 'dark' : 'light', () {
      test('copyWith without arguments gives an equal scheme', () {
        expect(scheme.copyWith(), scheme);
        expect(scheme.alphas.copyWith(), scheme.alphas);
        expect(scheme.backgrounds.copyWith(), scheme.backgrounds);
        expect(scheme.borders.copyWith(), scheme.borders);
        expect(scheme.buttons.copyWith(), scheme.buttons);
        expect(scheme.chips.copyWith(), scheme.chips);
        expect(scheme.controls.copyWith(), scheme.controls);
        expect(scheme.forms.copyWith(), scheme.forms);
        expect(scheme.globals.copyWith(), scheme.globals);
        expect(scheme.icons.copyWith(), scheme.icons);
        expect(scheme.links.copyWith(), scheme.links);
        expect(scheme.progressBars.copyWith(), scheme.progressBars);
        expect(scheme.radialSteppers.copyWith(), scheme.radialSteppers);
        expect(scheme.steppers.copyWith(), scheme.steppers);
        expect(scheme.tables.copyWith(), scheme.tables);
        expect(scheme.tags.copyWith(), scheme.tags);
        expect(scheme.texts.copyWith(), scheme.texts);
        expect(scheme.tooltips.copyWith(), scheme.tooltips);
      });

      test('copyWith changes only what it is given', () {
        final changed = scheme.copyWith(
          tags: scheme.tags.copyWith(textError: pink),
          backgrounds: scheme.backgrounds.copyWith(cardHovered: pink),
        );
        expect(changed, isNot(scheme));
        expect(changed.tags.textError, pink);
        expect(changed.tags.textInfo, scheme.tags.textInfo);
        expect(changed.backgrounds.cardHovered, pink);
        expect(changed.backgrounds.cardPressed, scheme.backgrounds.cardPressed);
        expect(changed.links, scheme.links);
        expect(changed.isDark, scheme.isDark);
      });

      test('applySDGATheme uses a given scheme', () {
        final changed = scheme.copyWith(
          tags: scheme.tags.copyWith(textError: pink),
        );
        final theme = ThemeData(
          brightness: scheme.isDark ? Brightness.dark : Brightness.light,
        ).applySDGATheme().applySDGATheme(colorScheme: changed);
        expect(theme.extension<SDGATheme>()!.colorScheme, changed);
      });

      test('neutral fills and tags can be seen on a card', () {
        final Color card = scheme.backgrounds.card;
        final tags = scheme.tags;
        for (final (color, least) in [
          (scheme.backgrounds.neutral100, 1.1),
          (scheme.backgrounds.cardHovered, 1.1),
          (scheme.backgrounds.cardPressed, 1.2),
          (tags.backgroundNeutralLight, 1.2),
        ]) {
          expect(_contrast(color, card), greaterThanOrEqualTo(least));
        }
        // And on a card that is hovered or pressed.
        for (final fill in [
          tags.backgroundNeutralLight,
          scheme.backgrounds.neutral100,
        ]) {
          for (final state in [
            scheme.backgrounds.cardHovered,
            scheme.backgrounds.cardPressed,
          ]) {
            expect(_contrast(fill, state), greaterThanOrEqualTo(1.05));
          }
        }
        expect(
          _contrast(
            scheme.backgrounds.cardHovered,
            scheme.backgrounds.cardPressed,
          ),
          greaterThanOrEqualTo(1.1),
        );
        expect(
          _contrast(
            scheme.texts.primaryParagraph,
            scheme.backgrounds.cardPressed,
          ),
          greaterThanOrEqualTo(4.5),
        );
      });

      test('tag texts and icons are readable on their tag', () {
        final t = scheme.tags;
        for (final (background, text, icon) in [
          (t.backgroundNeutralLight, t.textNeutral, t.iconNeutral),
          (t.backgroundSuccessLight, t.textSuccess, t.iconSuccess),
          (t.backgroundErrorLight, t.textError, t.iconError),
          (t.backgroundWarningLight, t.textWarning, t.iconWarning),
          (t.backgroundInfoLight, t.textInfo, t.iconInfo),
        ]) {
          expect(_contrast(text, background), greaterThanOrEqualTo(4.5));
          expect(_contrast(icon, background), greaterThanOrEqualTo(4.5));
          if (scheme.isDark) {
            // Not the brightest thing on the page, and not lost on a card.
            expect(
              _contrast(background, scheme.backgrounds.card),
              inInclusiveRange(1.4, 2),
            );
          }
        }
      });
    });
  }

  // The fills as the widgets paint them, on the track.
  for (final brightness in Brightness.values) {
    testWidgets('fills stand out from their track (${brightness.name})', (
      tester,
    ) async {
      Future<void> check(Widget bar) async {
        await pumpSDGA(tester, bar, brightness: brightness);
        final indicator = tester.widget<LinearProgressIndicator>(
          find.byType(LinearProgressIndicator),
        );
        expect(
          _contrast(indicator.color!, indicator.backgroundColor!),
          greaterThanOrEqualTo(3),
        );
      }

      await check(const SDGAProgressBar(value: 0.5));
      await check(
        const SDGAProgressBar(value: 0.5, style: SDGAWidgetStyle.neutral),
      );
      await check(const SDGAProgressBar(value: 0.5, error: true));
      await check(const SDGAProgressBar(value: 0.5, success: true));
    });
  }
}
