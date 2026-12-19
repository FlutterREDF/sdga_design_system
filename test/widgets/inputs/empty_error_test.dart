// An empty error string marks a form field invalid without showing a
// message or leaving space for one, for a field whose message is shown
// elsewhere (a file row with its own error, a summary above the form).

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_design_system/src/src.dart' show SDGAInputDecoratorWrapper;
import 'package:sdga_design_system/src/widgets/toggleables/sdga_toggleable_alert.dart';

import '../../helpers/helpers.dart';

/// Pumps [build] twice, valid and then with an empty error, and checks that
/// the form is invalid, no message is shown and the field keeps its height.
Future<void> _expectSilentError(
  WidgetTester tester,
  Widget Function(FormFieldValidator<Object?> validator) build,
) async {
  final formKey = GlobalKey<FormState>();
  const fieldKey = Key('field');

  Future<double> pump(String? error) async {
    await pumpSDGA(
      tester,
      Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: 360,
          child: Form(
            key: formKey,
            child: KeyedSubtree(key: fieldKey, child: build((_) => error)),
          ),
        ),
      ),
    );
    final bool valid = formKey.currentState!.validate();
    await tester.pumpAndSettle();
    expect(valid, error == null);
    return tester.getSize(find.byKey(fieldKey)).height;
  }

  final double validHeight = await pump(null);
  final double invalidHeight = await pump('');
  expect(invalidHeight, validHeight, reason: 'no space for a message');
  expect(find.byType(SDGAInputHelper), findsNothing);
  expect(find.byType(SDGAToggleableAlert), findsNothing);
}

const _items = <SDGADropdownItem<String>>[
  SDGADropdownItem(value: 'a', label: 'A'),
  SDGADropdownItem(value: 'b', label: 'B'),
];

void main() {
  group('an empty error marks the field invalid without a message', () {
    testWidgets('SDGATextFormField', (tester) async {
      await _expectSilentError(
        tester,
        (validator) => SDGATextFormField(
          validator: validator,
          decoration: const SDGAInputDecoration(labelText: 'Name'),
        ),
      );
    });

    testWidgets('SDGATextFormField shows the error border', (tester) async {
      final formKey = GlobalKey<FormState>();
      await pumpSDGA(
        tester,
        Form(
          key: formKey,
          child: SDGATextFormField(
            validator: (_) => '',
            decoration: const SDGAInputDecoration(
              labelText: 'Name',
              helperText: 'Help',
            ),
          ),
        ),
      );
      expect(find.text('Help'), findsOneWidget);
      formKey.currentState!.validate();
      await tester.pumpAndSettle();
      // The error replaces the helper, like any error.
      expect(find.text('Help'), findsNothing);
      final SDGAInputDecoratorWrapper wrapper = tester.widget(
        find.byType(SDGAInputDecoratorWrapper).first,
      );
      expect(wrapper.error, isTrue);
    });

    testWidgets('SDGADropdownFormField', (tester) async {
      await _expectSilentError(
        tester,
        (validator) => SDGADropdownFormField<String>(
          items: _items,
          labelText: 'City',
          validator: validator,
        ),
      );
    });

    testWidgets('SDGAOtpFormField', (tester) async {
      await _expectSilentError(
        tester,
        (validator) => SDGAOtpFormField(validator: validator),
      );
    });

    testWidgets('SDGAFileInputFormField', (tester) async {
      await _expectSilentError(
        tester,
        (validator) => SDGAFileInputFormField<String>.single(
          label: const Text('ID'),
          pickFile: () => null,
          validator: validator,
        ),
      );
    });

    testWidgets('SDGACheckboxFormField', (tester) async {
      await _expectSilentError(
        tester,
        (validator) =>
            SDGACheckboxFormField(labelText: 'I agree', validator: validator),
      );
    });

    testWidgets('SDGARadioGroupFormField', (tester) async {
      await _expectSilentError(
        tester,
        (validator) => SDGARadioGroupFormField<String>(
          labelText: 'Delivery',
          validator: validator,
          child: const SDGARadio<String>.layout(value: 'a', labelText: 'A'),
        ),
      );
    });

    testWidgets('SDGACheckboxGroupFormField', (tester) async {
      await _expectSilentError(
        tester,
        (validator) => SDGACheckboxGroupFormField<String>(
          labelText: 'Services',
          options: const [SDGACheckboxGroupOption(value: 'a', labelText: 'A')],
          validator: validator,
        ),
      );
    });

    testWidgets('errorBuilder still gets the empty error', (tester) async {
      final formKey = GlobalKey<FormState>();
      await pumpSDGA(
        tester,
        Form(
          key: formKey,
          child: SDGARadioGroupFormField<String>(
            validator: (_) => '',
            errorBuilder: (context, error) => const Text('custom'),
            child: const SDGARadio<String>.layout(value: 'a', labelText: 'A'),
          ),
        ),
      );
      formKey.currentState!.validate();
      await tester.pump();
      expect(find.text('custom'), findsOneWidget);
    });
  });
}
