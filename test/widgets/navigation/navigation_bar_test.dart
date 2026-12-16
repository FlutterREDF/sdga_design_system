// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

SDGANavigationBar _bar(List<String> titles) => SDGANavigationBar(
  items: [
    for (final (index, title) in titles.indexed)
      SDGANavigationBarItem(
        title: Text(title),
        icon: const Icon(Icons.home),
        selected: index == 0,
        onPressed: () {},
      ),
  ],
);

void main() {
  // Regression: a title wider than its item wrapped to a second line and
  // overflowed the fixed-height bar ("RenderFlex overflowed by 18 pixels").
  // The example app's Navigation Bar page hit it on a 390 px wide screen.
  for (final config in SDGATestConfig.all) {
    testWidgets('long titles stay on one line, no overflow ($config)', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        Align(
          alignment: Alignment.bottomCenter,
          child: _bar([
            'Home',
            'Messages',
            'Notifications',
            'Settings',
            'More',
          ]),
        ),
        brightness: config.brightness,
        textDirection: config.textDirection,
        surfaceSize: const Size(320, 640),
      );

      expect(tester.takeException(), isNull);
      final text = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.text('Notifications'),
          matching: find.byType(RichText),
        ),
      );
      expect(text.maxLines, 1);
      expect(text.didExceedMaxLines, isTrue);
    });
  }

  testWidgets('titles do not scale with the text scaler (no overflow at 2x)', (
    tester,
  ) async {
    await pumpSDGA(
      tester,
      Align(
        alignment: Alignment.bottomCenter,
        child: _bar(['Home', 'Profile']),
      ),
      surfaceSize: const Size(390, 844),
      mediaQuery: (data) =>
          data.copyWith(textScaler: const TextScaler.linear(2)),
    );

    expect(tester.takeException(), isNull);
    final context = tester.element(find.text('Home'));
    expect(MediaQuery.textScalerOf(context).scale(10), 10);
  });

  testWidgets('a title can still opt into more lines', (tester) async {
    await pumpSDGA(
      tester,
      Align(
        alignment: Alignment.bottomCenter,
        child: SDGANavigationBar(
          items: const [
            SDGANavigationBarItem(
              title: Text('Explicit', maxLines: 2),
              icon: Icon(Icons.home),
            ),
          ],
        ),
      ),
    );
    final text = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.text('Explicit'),
        matching: find.byType(RichText),
      ),
    );
    expect(text.maxLines, 2);
  });
}
