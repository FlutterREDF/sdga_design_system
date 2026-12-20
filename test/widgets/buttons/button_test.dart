import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

Color? _textColor(WidgetTester tester, String text) =>
    DefaultTextStyle.of(tester.element(find.text(text))).style.color;

void main() {
  testWidgets('SDGAButton calls onPressed and is disabled without callbacks', (
    tester,
  ) async {
    var taps = 0;
    await pumpSDGA(
      tester,
      Column(
        children: [
          SDGAButton(onPressed: () => taps++, child: const Text('On')),
          const SDGAButton(onPressed: null, child: Text('Off')),
        ],
      ),
    );
    await tester.tap(find.text('On'));
    await tester.tap(find.text('Off'), warnIfMissed: false);
    expect(taps, 1);
  });

  testWidgets('onColor changes the transparent button text colour', (
    tester,
  ) async {
    await pumpSDGA(
      tester,
      Column(
        children: [
          SDGAButton(
            style: SDGAButtonStyle.transparent,
            onPressed: () {},
            child: const Text('A'),
          ),
          SDGAButton(
            style: SDGAButtonStyle.transparent,
            onColor: true,
            onPressed: () {},
            child: const Text('B'),
          ),
        ],
      ),
      settle: true,
    );
    expect(_textColor(tester, 'A'), isNot(_textColor(tester, 'B')));
  });

  for (final style in SDGADestructiveButtonStyle.values) {
    reviewTestWidgets(
      'Actions M1: destructive ${style.name} button honours onColor',
      (tester) async {
        await pumpSDGA(
          tester,
          Column(
            children: [
              SDGAButton.destructive(
                style: style,
                onPressed: () {},
                child: const Text('A'),
              ),
              SDGAButton.destructive(
                style: style,
                onColor: true,
                onPressed: () {},
                child: const Text('B'),
              ),
            ],
          ),
          settle: true,
        );
        expect(_textColor(tester, 'B'), isNot(_textColor(tester, 'A')));
      },
    );
  }

  testWidgets(
    'Actions M1: disabled destructive onColor uses on-colour disabled text',
    (tester) async {
      await pumpSDGA(
        tester,
        const SDGAButton.destructive(
          style: SDGADestructiveButtonStyle.transparent,
          onColor: true,
          onPressed: null,
          child: Text('B'),
        ),
        settle: true,
      );
      expect(
        _textColor(tester, 'B'),
        colorsOf(tester).globals.textDefaultOnColorDisabled,
      );
    },
  );
}
