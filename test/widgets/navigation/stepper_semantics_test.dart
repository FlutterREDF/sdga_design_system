import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

final List<SDGAStep> _steps = [
  SDGAStep(title: 'Applicant', description: 'Your details'),
  SDGAStep(title: 'Documents'),
  SDGAStep(title: 'Review', description: 'Check and submit'),
];

final List<SDGAStep> _arabicSteps = [
  SDGAStep(title: 'مقدم الطلب'),
  SDGAStep(title: 'المستندات'),
  SDGAStep(title: 'المراجعة'),
];

List<SemanticsNode> _liveRegions(WidgetTester tester) =>
    allSemanticsNodes(tester)
        .where((n) => n.hasFlag(SemanticsFlag.isLiveRegion))
        .toList();

/// A stepper whose current step the test changes with [setStep].
late StateSetter _setState;
int _current = 0;

Widget _stepper(Axis direction, List<SDGAStep> steps, {bool readOnly = false}) {
  _current = 0;
  return StatefulBuilder(
    builder: (context, setState) {
      _setState = setState;
      return SDGAStepper(
        direction: direction,
        steps: steps,
        currentStepIndex: _current,
        onStepSelected: readOnly ? null : (_) {},
      );
    },
  );
}

Future<void> _setStep(WidgetTester tester, int step) async {
  _setState(() => _current = step);
  await tester.pumpAndSettle();
}

void main() {
  for (final direction in Axis.values) {
    group('${direction.name} stepper', () {
      testWidgets('the current step is one live region labelled "Step 1 of '
          '3" and its text', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpSDGA(tester, _stepper(direction, _steps), settle: true);
        final List<SemanticsNode> live = _liveRegions(tester);
        expect(live, hasLength(1));
        expect(
          live.single.getSemanticsData().label,
          'Step 1 of 3\nApplicant\nYour details',
        );
        expect(tester.getSemantics(find.text('Applicant')), same(live.single));
        handle.dispose();
      });

      testWidgets('the live region moves to the new current step', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpSDGA(tester, _stepper(direction, _steps), settle: true);
        await _setStep(tester, 2);
        final List<SemanticsNode> live = _liveRegions(tester);
        expect(live, hasLength(1));
        expect(
          live.single.getSemanticsData().label,
          'Step 3 of 3\nReview\nCheck and submit',
        );
        // The previous step is back to its own text, without the step
        // label or the live region.
        expect(
          tester.getSemantics(find.text('Applicant')),
          isNot(containsSemantics(isLiveRegion: true)),
        );
        expect(
          tester.getSemantics(find.text('Applicant')).getSemanticsData().label,
          'Applicant\nYour details',
        );
        handle.dispose();
      });

      testWidgets('with selectedStepIndex, the selected step is announced', (
        tester,
      ) async {
        // The furthest step reached is 2; the user goes back to step 1.
        final handle = tester.ensureSemantics();
        late StateSetter setSelected;
        int selected = 2;
        await pumpSDGA(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              setSelected = setState;
              return SDGAStepper(
                direction: direction,
                steps: _steps,
                currentStepIndex: 2,
                selectedStepIndex: selected,
                onStepSelected: (_) {},
              );
            },
          ),
          settle: true,
        );
        expect(
          _liveRegions(tester).single.getSemanticsData().label,
          startsWith('Step 3 of 3'),
        );
        setSelected(() => selected = 0);
        await tester.pumpAndSettle();
        final List<SemanticsNode> live = _liveRegions(tester);
        expect(live, hasLength(1));
        expect(
          live.single.getSemanticsData().label,
          'Step 1 of 3\nApplicant\nYour details',
        );
        handle.dispose();
      });

      testWidgets('each step text and the step label are in one node only', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpSDGA(tester, _stepper(direction, _steps), settle: true);
        await _setStep(tester, 1);
        final List<String> labels = allSemanticsNodes(tester)
            .map((n) => n.getSemanticsData().label)
            .toList();
        for (final String text in ['Applicant', 'Documents', 'Review']) {
          expect(labels.where((l) => l.contains(text)), hasLength(1));
        }
        expect(labels.where((l) => l.contains('of 3')), hasLength(1));
        expect(
          labels.where((l) => l.contains('Step 2 of 3\nDocuments')),
          hasLength(1),
        );
        handle.dispose();
      });

      testWidgets('is in Arabic for an Arabic locale', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpSDGA(
          tester,
          _stepper(direction, _arabicSteps),
          textDirection: TextDirection.rtl,
          settle: true,
        );
        await _setStep(tester, 1);
        expect(
          _liveRegions(tester).single.getSemanticsData().label,
          'الخطوة 2 من 3\nالمستندات',
        );
        handle.dispose();
      });
    });
  }

  testWidgets('a read-only vertical stepper (a timeline) has the same '
      'single live region, which only changes with the current step', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpSDGA(
      tester,
      _stepper(Axis.vertical, _steps, readOnly: true),
      settle: true,
    );
    final List<SemanticsNode> live = _liveRegions(tester);
    expect(live, hasLength(1));
    expect(
      live.single.getSemanticsData().label,
      'Step 1 of 3\nApplicant\nYour details',
    );
    expect(
      live.single.getSemanticsData().hasAction(SemanticsAction.tap),
      isFalse,
    );
    handle.dispose();
  });
}
