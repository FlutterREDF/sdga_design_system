// Features mirrored from upstream Flutter's TextField, TextFormField and
// InputDecoration: hintLocales, selectAllOnFocus, onTapUpOutside,
// stylusHandwritingEnabled, maintainHintSize, maintainLabelSize and
// TextFormField.errorBuilder.
import 'dart:ui' show PointerDeviceKind;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

Widget _field(Widget child) =>
    Center(child: SizedBox(width: 300, child: child));

/// Records the `TextInput.setClient` configurations sent to the engine.
List<Map<String, dynamic>> _recordSetClient(WidgetTester tester) {
  final configs = <Map<String, dynamic>>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.textInput,
    (call) async {
      if (call.method == 'TextInput.setClient') {
        final args = call.arguments as List<dynamic>;
        configs.add(
          Map<String, dynamic>.from(args[1] as Map<dynamic, dynamic>),
        );
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.textInput,
      null,
    ),
  );
  return configs;
}

/// Records the Scribe (Android stylus handwriting) channel calls.
List<String> _recordScribe(WidgetTester tester) {
  final calls = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.scribe,
    (call) async {
      calls.add(call.method);
      return switch (call.method) {
        'Scribe.isFeatureAvailable' => true,
        _ => null,
      };
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.scribe,
      null,
    ),
  );
  return calls;
}

Future<void> _stylusDown(WidgetTester tester) async {
  final gesture = await tester.createGesture(
    kind: PointerDeviceKind.stylus,
    pointer: 1,
  );
  await gesture.down(tester.getCenter(find.byType(EditableText)));
  await tester.pumpAndSettle();
  await gesture.up();
  await tester.pumpAndSettle();
}

double _intrinsicWidthOf(WidgetTester tester) =>
    tester.getSize(find.byType(SDGATextField)).width;

void main() {
  group('hintLocales', () {
    testWidgets('SDGATextField sends the locales to the keyboard', (
      tester,
    ) async {
      final configs = _recordSetClient(tester);
      await pumpSDGA(
        tester,
        _field(
          const SDGATextField(
            hintLocales: [Locale('ar', 'SA'), Locale('en', 'US')],
          ),
        ),
      );
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      expect(configs, isNotEmpty);
      expect(configs.last['hintLocales'], <String>['ar-SA', 'en-US']);
    });

    testWidgets('SDGATextFormField forwards hintLocales', (tester) async {
      final configs = _recordSetClient(tester);
      await pumpSDGA(
        tester,
        _field(SDGATextFormField(hintLocales: const [Locale('ar')])),
      );
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      expect(configs.last['hintLocales'], <String>['ar']);
    });

    testWidgets('defaults to no locale hint', (tester) async {
      final configs = _recordSetClient(tester);
      await pumpSDGA(tester, _field(const SDGATextField()));
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      expect(configs.last['hintLocales'], isNull);
    });
  });

  group('selectAllOnFocus', () {
    for (final selectAll in [true, false]) {
      testWidgets('SDGATextField selectAllOnFocus: $selectAll', (tester) async {
        final ctrl = TextEditingController(text: 'hello world');
        final node = FocusNode();
        addTearDown(ctrl.dispose);
        addTearDown(node.dispose);
        await pumpSDGA(
          tester,
          _field(
            SDGATextField(
              controller: ctrl,
              focusNode: node,
              selectAllOnFocus: selectAll,
            ),
          ),
        );
        node.requestFocus();
        await tester.pump();
        expect(
          ctrl.selection,
          selectAll
              ? const TextSelection(baseOffset: 0, extentOffset: 11)
              : const TextSelection.collapsed(offset: 11),
        );
      });
    }

    testWidgets('SDGATextFormField forwards selectAllOnFocus', (tester) async {
      final ctrl = TextEditingController(text: 'abc');
      final node = FocusNode();
      addTearDown(ctrl.dispose);
      addTearDown(node.dispose);
      await pumpSDGA(
        tester,
        _field(
          SDGATextFormField(
            controller: ctrl,
            focusNode: node,
            selectAllOnFocus: true,
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();
      expect(
        ctrl.selection,
        const TextSelection(baseOffset: 0, extentOffset: 3),
      );
    });
  });

  group('onTapUpOutside', () {
    testWidgets('SDGATextField reports the pointer up outside the field', (
      tester,
    ) async {
      final ups = <PointerUpEvent>[];
      final node = FocusNode();
      addTearDown(node.dispose);
      await pumpSDGA(
        tester,
        Column(
          children: [
            const SizedBox(key: Key('outside'), width: 300, height: 100),
            SizedBox(
              width: 300,
              child: SDGATextField(focusNode: node, onTapUpOutside: ups.add),
            ),
          ],
        ),
      );
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      expect(node.hasFocus, isTrue);
      await tester.tapAt(tester.getCenter(find.byKey(const Key('outside'))));
      await tester.pump();
      expect(ups, hasLength(1));
      expect(
        ups.single.position,
        tester.getCenter(find.byKey(const Key('outside'))),
      );
    });

    testWidgets('SDGATextFormField forwards onTapUpOutside', (tester) async {
      var count = 0;
      final node = FocusNode();
      addTearDown(node.dispose);
      await pumpSDGA(
        tester,
        Column(
          children: [
            const SizedBox(key: Key('outside'), width: 300, height: 100),
            SizedBox(
              width: 300,
              child: SDGATextFormField(
                focusNode: node,
                onTapUpOutside: (_) => count++,
              ),
            ),
          ],
        ),
      );
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      expect(node.hasFocus, isTrue);
      await tester.tapAt(tester.getCenter(find.byKey(const Key('outside'))));
      await tester.pump();
      expect(count, 1);
    });
  });

  group('stylusHandwritingEnabled', () {
    testWidgets('by default a stylus tap starts Scribe handwriting', (
      tester,
    ) async {
      final calls = _recordScribe(tester);
      await pumpSDGA(tester, _field(const SDGATextField()));
      await _stylusDown(tester);
      expect(calls, contains('Scribe.startStylusHandwriting'));
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('SDGATextField with false does not start handwriting', (
      tester,
    ) async {
      final calls = _recordScribe(tester);
      await pumpSDGA(
        tester,
        _field(const SDGATextField(stylusHandwritingEnabled: false)),
      );
      await _stylusDown(tester);
      expect(calls, isEmpty);
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .stylusHandwritingEnabled,
        isFalse,
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('SDGATextFormField forwards stylusHandwritingEnabled', (
      tester,
    ) async {
      final calls = _recordScribe(tester);
      await pumpSDGA(
        tester,
        _field(SDGATextFormField(stylusHandwritingEnabled: false)),
      );
      await _stylusDown(tester);
      expect(calls, isEmpty);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  });

  group('maintainHintSize', () {
    const hint = 'A fairly long hint text that is wide';

    Future<double> widthWith(
      WidgetTester tester, {
      required bool maintainHintSize,
      required String text,
    }) async {
      final ctrl = TextEditingController(text: text);
      addTearDown(ctrl.dispose);
      await pumpSDGA(
        tester,
        Center(
          child: IntrinsicWidth(
            child: SDGATextField(
              controller: ctrl,
              decoration: SDGAInputDecoration(
                hintText: hint,
                maintainHintSize: maintainHintSize,
              ),
            ),
          ),
        ),
        settle: true,
      );
      return _intrinsicWidthOf(tester);
    }

    testWidgets('defaults to true', (tester) async {
      expect(const SDGAInputDecoration().maintainHintSize, isTrue);
      expect(
        const SDGAInputDecoration()
            .copyWith(maintainHintSize: false)
            .maintainHintSize,
        isFalse,
      );
    });

    testWidgets('true keeps the hint width once the field has text', (
      tester,
    ) async {
      final empty = await widthWith(tester, maintainHintSize: true, text: '');
      final filled = await widthWith(
        tester,
        maintainHintSize: true,
        text: 'ab',
      );
      expect(filled, empty);
    });

    testWidgets('false ignores the hidden hint in the intrinsic width', (
      tester,
    ) async {
      final empty = await widthWith(tester, maintainHintSize: false, text: '');
      final filled = await widthWith(
        tester,
        maintainHintSize: false,
        text: 'ab',
      );
      expect(filled, lessThan(empty));
      expect(find.text(hint), findsNothing);
    });

    testWidgets('false still shows the hint while the field is empty', (
      tester,
    ) async {
      await widthWith(tester, maintainHintSize: false, text: '');
      expect(find.text(hint), findsOneWidget);
    });

    testWidgets('false ignores a multi-line hint in the height', (
      tester,
    ) async {
      Future<double> heightWith(bool maintain) async {
        final ctrl = TextEditingController(text: 'x');
        addTearDown(ctrl.dispose);
        await pumpSDGA(
          tester,
          _field(
            SDGATextField(
              controller: ctrl,
              maxLines: null,
              decoration: SDGAInputDecoration(
                hintText: 'one\ntwo\nthree\nfour',
                maintainHintSize: maintain,
              ),
            ),
          ),
          settle: true,
        );
        return tester.getSize(find.byType(SDGATextField)).height;
      }

      final kept = await heightWith(true);
      final dropped = await heightWith(false);
      expect(dropped, lessThan(kept));
    });
  });

  group('maintainLabelSize', () {
    const label = 'A long label that is wider than the field';

    Future<double> widthWith(WidgetTester tester, bool maintain) async {
      await pumpSDGA(
        tester,
        Center(
          child: IntrinsicWidth(
            child: SDGATextField(
              decoration: SDGAInputDecoration(
                labelText: label,
                maintainLabelSize: maintain,
              ),
            ),
          ),
        ),
        settle: true,
      );
      return _intrinsicWidthOf(tester);
    }

    testWidgets('defaults to false', (tester) async {
      expect(const SDGAInputDecoration().maintainLabelSize, isFalse);
      expect(
        const SDGAInputDecoration()
            .copyWith(maintainLabelSize: true)
            .maintainLabelSize,
        isTrue,
      );
    });

    testWidgets('true makes the field at least as wide as its label', (
      tester,
    ) async {
      final without = await widthWith(tester, false);
      final with_ = await widthWith(tester, true);
      final labelWidth = tester.getSize(find.text(label)).width;
      expect(without, lessThan(labelWidth));
      expect(with_, greaterThanOrEqualTo(labelWidth));
    });
  });

  group('SDGATextFormField.errorBuilder', () {
    Future<GlobalKey<FormFieldState<String>>> pumpForm(
      WidgetTester tester, {
      FormFieldErrorBuilder? errorBuilder,
      MediaQueryData Function(MediaQueryData)? mediaQuery,
    }) async {
      final key = GlobalKey<FormFieldState<String>>();
      await pumpSDGA(
        tester,
        _field(
          SDGATextFormField(
            key: key,
            decoration: const SDGAInputDecoration(labelText: 'Name'),
            validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
            errorBuilder: errorBuilder,
          ),
        ),
        mediaQuery: mediaQuery,
      );
      return key;
    }

    // The SDGA error state paints the field border in the error color.
    PaintPattern paintsErrorBorder(WidgetTester tester) =>
        paints..drrect(color: colorsOf(tester).forms.fieldBorderError);

    testWidgets('without a builder shows the standard SDGA error', (
      tester,
    ) async {
      final key = await pumpForm(tester);
      key.currentState!.validate();
      await tester.pumpAndSettle();
      expect(find.widgetWithText(SDGAInputHelper, 'Required'), findsOneWidget);
    });

    testWidgets('builder replaces the error widget', (tester) async {
      final key = await pumpForm(
        tester,
        errorBuilder: (context, errorText) =>
            Text('Custom: $errorText', key: const Key('custom-error')),
      );
      expect(find.byKey(const Key('custom-error')), findsNothing);
      key.currentState!.validate();
      await tester.pumpAndSettle();
      expect(find.text('Custom: Required'), findsOneWidget);
      expect(find.byType(SDGAInputHelper), findsNothing);
    });

    testWidgets('field keeps its error state with a builder', (tester) async {
      final key = await pumpForm(
        tester,
        errorBuilder: (context, errorText) => SDGAInputHelper(errorText),
      );
      key.currentState!.validate();
      await tester.pumpAndSettle();
      expect(find.byType(SDGAInputDecorator), paintsErrorBorder(tester));
      final colors = colorsOf(tester);
      final text = tester.widget<Text>(find.text('Required'));
      expect(text.style?.color, colors.texts.error);
      final state = tester.widget<SDGAInputDecorator>(
        find.byType(SDGAInputDecorator),
      );
      expect(state.decoration.error, isNotNull);
      expect(state.decoration.errorText, isNull);
    });

    testWidgets('error clears when the field becomes valid', (tester) async {
      final key = await pumpForm(
        tester,
        errorBuilder: (context, errorText) => Text('Custom: $errorText'),
      );
      key.currentState!.validate();
      await tester.pumpAndSettle();
      key.currentState!.didChange('ok');
      key.currentState!.validate();
      await tester.pumpAndSettle();
      expect(find.text('Custom: Required'), findsNothing);
      expect(find.byType(SDGAInputDecorator), isNot(paintsErrorBorder(tester)));
    });

    testWidgets('built error is still a live region', (tester) async {
      final h = tester.ensureSemantics();
      final key = await pumpForm(
        tester,
        errorBuilder: (context, errorText) => Text('Custom: $errorText'),
        mediaQuery: (m) => m.copyWith(supportsAnnounce: false),
      );
      key.currentState!.validate();
      await tester.pumpAndSettle();
      expect(
        tester
            .getSemantics(find.text('Custom: Required'))
            .flagsCollection
            .isLiveRegion,
        isTrue,
      );
      h.dispose();
    });

    test('asserts when combined with decoration.errorText', () {
      expect(
        () => SDGATextFormField(
          decoration: const SDGAInputDecoration(errorText: 'x'),
          errorBuilder: (context, errorText) => Text(errorText),
        ),
        throwsAssertionError,
      );
    });
  });
}
