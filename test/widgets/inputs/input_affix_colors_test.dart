// The fill of the input affixes follows the scheme's button tokens, as the
// DGA "Input Prefix-Suffix" binds them, in light and dark.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../../helpers/helpers.dart';

Widget _box(Widget child) => Padding(
  padding: const EdgeInsets.all(16),
  child: Align(
    alignment: Alignment.topCenter,
    child: SizedBox(width: 320, child: child),
  ),
);

// The fill of the SDGAInputAffix around [of].
Color? _affixFill(WidgetTester tester, Finder of) {
  final Finder box = find
      .descendant(
        of: find.ancestor(of: of, matching: find.byType(SDGAInputAffix)).first,
        matching: find.byType(DecoratedBox),
      )
      .first;
  return (tester.widget<DecoratedBox>(box).decoration as BoxDecoration).color;
}

// The resting fill of the step button around [icon].
Color? _buttonFill(WidgetTester tester, IconData icon) {
  final SDGAAction action = tester.widget<SDGAAction>(
    find
        .ancestor(of: find.byIcon(icon), matching: find.byType(SDGAAction))
        .first,
  );
  return action.backgroundColor!.resolve(const <WidgetState>{});
}

void main() {
  for (final Brightness brightness in Brightness.values) {
    group(brightness.name, () {
      testWidgets('a solid text affix uses buttons.backgroundNeutralDefault', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          _box(
            const SDGATextField(
              decoration: SDGAInputDecoration(
                prefix: SDGAInputTextAffix('SAR'),
              ),
            ),
          ),
          brightness: brightness,
        );
        final colors = colorsOf(tester);
        expect(
          _affixFill(tester, find.text('SAR')),
          colors.buttons.backgroundNeutralDefault,
        );
      });

      testWidgets('a disabled solid affix uses globals.backgroundDisabled', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          _box(
            const SDGATextField(
              enabled: false,
              decoration: SDGAInputDecoration(
                prefix: SDGAInputTextAffix('SAR'),
              ),
            ),
          ),
          brightness: brightness,
        );
        expect(
          _affixFill(tester, find.text('SAR')),
          colorsOf(tester).globals.backgroundDisabled,
        );
      });

      testWidgets('a subtle text affix has no fill', (tester) async {
        await pumpSDGA(
          tester,
          _box(
            const SDGATextField(
              decoration: SDGAInputDecoration(
                prefix: SDGAInputTextAffix(
                  'SAR',
                  style: SDGAInputAffixStyle.subtle,
                ),
              ),
            ),
          ),
          brightness: brightness,
        );
        expect(_affixFill(tester, find.text('SAR')), isNull);
      });

      testWidgets('the text affix and the number buttons share the fill', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          _box(
            const Column(
              children: [
                SDGATextField(
                  decoration: SDGAInputDecoration(
                    prefix: SDGAInputTextAffix('SAR'),
                  ),
                ),
                SDGANumberInput(value: 1),
              ],
            ),
          ),
          brightness: brightness,
        );
        final Color? affix = _affixFill(tester, find.text('SAR'));
        expect(_buttonFill(tester, SDGAIconsStroke.plusSign), affix);
        expect(_buttonFill(tester, SDGAIconsStroke.minusSign), affix);
      });
    });
  }

  testWidgets('dark: the solid affix is neutral 800, not the old 700', (
    tester,
  ) async {
    await pumpSDGA(
      tester,
      _box(
        const SDGATextField(
          decoration: SDGAInputDecoration(prefix: SDGAInputTextAffix('SAR')),
        ),
      ),
      brightness: Brightness.dark,
    );
    expect(_affixFill(tester, find.text('SAR')), SDGAColors.neutral.shade800);
  });
}
