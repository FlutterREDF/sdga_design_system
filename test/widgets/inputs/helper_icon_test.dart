import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../../helpers/helpers.dart';

// DGA helper text uses the "?" (help) icon: text input, textarea, number
// input, date field, search box, slider and progress bar in Figma.
void main() {
  final Finder help = find.byIcon(SDGAIconsStroke.helpCircle);

  testWidgets('text field helper and error text use the help icon', (
    tester,
  ) async {
    await pumpSDGA(
      tester,
      const SDGATextField(decoration: SDGAInputDecoration(helperText: 'Help')),
    );
    expect(help, findsOneWidget);
    expect(find.byType(SDGAFeedbackIcon), findsNothing);

    await pumpSDGA(
      tester,
      const SDGATextField(
        decoration: SDGAInputDecoration(errorText: 'Required'),
      ),
      settle: true,
    );
    expect(help, findsOneWidget);
  });

  testWidgets('number input helper uses the help icon', (tester) async {
    await pumpSDGA(
      tester,
      const SDGANumberInput(
        decoration: SDGAInputDecoration(helperText: 'Between 0 and 10'),
      ),
    );
    expect(help, findsOneWidget);
  });

  testWidgets('slider helper uses the help icon', (tester) async {
    await pumpSDGA(
      tester,
      SDGASlider(value: 0.5, onChanged: (_) {}, helperText: 'Help'),
    );
    expect(help, findsOneWidget);
  });

  testWidgets('progress bar helper uses the help icon', (tester) async {
    await pumpSDGA(
      tester,
      const SDGAProgressBar(value: 0.5, helperText: 'Help'),
    );
    expect(help, findsOneWidget);
  });
}
