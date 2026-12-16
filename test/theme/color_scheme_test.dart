import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../helpers/helpers.dart';

const _shades = [25, 50, 100, 200, 300, 400, 500, 600, 700, 800, 900, 950];

/// Whether [c] is one of the shades of [swatch].
bool inSwatch(Color c, ColorSwatch<int> swatch) =>
    c.toARGB32() == swatch.toARGB32() ||
    _shades.any(
      (s) => swatch[s] != null && swatch[s]!.toARGB32() == c.toARGB32(),
    );

Matcher isInSwatch(ColorSwatch<int> swatch, String name) =>
    predicate<Color>((c) => inSwatch(c, swatch), 'a shade of SDGAColors.$name');

double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (([la, lb]..sort()).last + 0.05) / (([la, lb]..sort()).first + 0.05);
}

void main() {
  final light = SDGAColorScheme.light();
  final dark = SDGAColorScheme.dark();

  test('disabled primary is clearly dimmer than enabled primary', () {
    for (final scheme in [light, dark]) {
      final disabled = scheme.globals.backgroundDisabledPrimary;
      final enabled = scheme.backgrounds.primary;
      final background = scheme.backgrounds.body;
      // The disabled shade sits closer to the page background than the
      // enabled one, in both modes.
      expect(
        contrast(disabled, background),
        lessThan(contrast(enabled, background) / 1.5),
        reason: 'isDark: ${scheme.isDark}',
      );
    }
    expect(dark.globals.backgroundDisabledPrimary, SDGAColors.primary.shade900);
  });

  test('light and dark schemes report isDark', () {
    expect(light.isDark, isFalse);
    expect(dark.isDark, isTrue);
  });

  test('light tag tokens keep their hue', () {
    expect(light.tags.borderWarning, isInSwatch(SDGAColors.yellow, 'yellow'));
    expect(
      light.tags.backgroundNeutral,
      isInSwatch(SDGAColors.neutral, 'neutral'),
    );
  });

  reviewTest('Foundations F1: dark tags.borderWarning is yellow, not red', () {
    expect(dark.tags.borderWarning, isInSwatch(SDGAColors.yellow, 'yellow'));
  });

  reviewTest(
    'Foundations F2: dark tags.backgroundNeutral is neutral, not brand green',
    () {
      expect(
        dark.tags.backgroundNeutral,
        isInSwatch(SDGAColors.neutral, 'neutral'),
      );
    },
  );

  reviewTest(
    'Foundations F3: dark links.disabled is less prominent than an enabled link',
    () {
      final bg = dark.backgrounds.white;
      expect(
        dark.links.disabled.toARGB32(),
        isNot(SDGAColors.white.toARGB32()),
      );
      expect(
        contrast(dark.links.disabled, bg),
        lessThan(contrast(dark.links.neutral, bg)),
      );
    },
  );

  reviewTest(
    'Foundations F8: dark globals.iconDefaultOnColorDisabled is translucent',
    () {
      expect(dark.globals.iconDefaultOnColorDisabled.a, lessThan(1.0));
      expect(
        dark.globals.iconDefaultOnColorDisabled.toARGB32(),
        dark.globals.textDefaultOnColorDisabled.toARGB32(),
      );
    },
  );

  reviewTest(
    'Foundations F9: dark table rows are readable with tables.textBody',
    () {
      final t = dark.tables;
      for (final (name, row) in [
        ('backgroundRowAlt', t.backgroundRowAlt),
        ('backgroundRowHovered', t.backgroundRowHovered),
        ('backgroundRowSelect', t.backgroundRowSelect),
        ('backgroundRowSelectedHovered', t.backgroundRowSelectedHovered),
      ]) {
        expect(
          contrast(row, t.textBody),
          greaterThanOrEqualTo(4.5),
          reason: name,
        );
      }
    },
  );

  reviewTest(
    'Foundations F10: dark alphas.black0 / white0 are fully transparent',
    () {
      expect(dark.alphas.black0.a, 0);
      expect(dark.alphas.white0.a, 0);
      expect(light.alphas.black0.a, 0);
      expect(light.alphas.white0.a, 0);
    },
  );

  reviewTest(
    'Foundations F11: dark stepper and borders.primaryLight use the brand palette',
    () {
      expect(
        dark.steppers.buttonCompleted,
        isInSwatch(SDGAColors.primary, 'primary'),
      );
      expect(
        dark.steppers.buttonCurrent,
        isInSwatch(SDGAColors.primary, 'primary'),
      );
      expect(
        dark.borders.primaryLight,
        isInSwatch(SDGAColors.primary, 'primary'),
      );
    },
  );

  test('dark tables.boarderRowSelectedHovered is a dark neutral, like its row '
      'siblings', () {
    final border = dark.tables.boarderRowSelectedHovered;
    expect(border, isInSwatch(SDGAColors.neutral, 'neutral'));
    expect(
      border.toARGB32(),
      isNot(light.tables.boarderRowSelectedHovered.toARGB32()),
    );
    expect(border.computeLuminance(), lessThan(0.2));
  });

  test('dark buttons.backgroundBlack* is a visible neutral ramp, not the '
      'light one', () {
    final b = dark.buttons;
    // The page colour is backgrounds.white (Neutral 950 in dark).
    expect(
      contrast(b.backgroundBlackDefault, dark.backgrounds.white),
      greaterThanOrEqualTo(3.0),
    );
    expect(
      contrast(dark.texts.onColorPrimary, b.backgroundBlackDefault),
      greaterThanOrEqualTo(4.5),
    );
    for (final c in [
      b.backgroundBlackDefault,
      b.backgroundBlackFocused,
      b.backgroundBlackHovered,
      b.backgroundBlackPressed,
      b.backgroundBlackSelected,
    ]) {
      expect(c, isInSwatch(SDGAColors.neutral, 'neutral'));
    }
    expect(b.backgroundBlackHovered, isNot(b.backgroundBlackDefault));
    expect(b.backgroundBlackPressed, isNot(b.backgroundBlackHovered));
    // Light mode keeps Figma's ramp.
    expect(light.buttons.backgroundBlackDefault, SDGAColors.neutral.shade950);
  });
}
