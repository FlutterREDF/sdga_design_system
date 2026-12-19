import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../helpers/helpers.dart';

void main() {
  test('text styles use the bundled font', () {
    expect(
      SDGATextStyles.textMediumRegular.fontFamily,
      contains('IBMPlexSansArabic'),
    );
    expect(SDGATextStyles.textMediumRegular.fontSize, 16);
    expect(SDGATextStyles.textMediumBold.fontWeight, FontWeight.w700);
  });

  reviewTest(
    'Foundations F14: display letter-spacing is -2% of the font size',
    () {
      for (final s in [
        SDGATextStyles.displayExtraExtraLargeBold,
        SDGATextStyles.displayExtraLargeRegular,
        SDGATextStyles.displayLargeMedium,
        SDGATextStyles.displayMediumSemiBold,
      ]) {
        expect(
          s.letterSpacing,
          closeTo(-0.02 * s.fontSize!, 0.01),
          reason: 'fontSize ${s.fontSize}',
        );
      }
    },
  );
}
