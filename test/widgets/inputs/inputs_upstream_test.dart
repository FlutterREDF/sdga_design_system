// Behaviour ported from upstream Flutter fixes (text inputs and dropdown
// rows).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

Widget _field(Widget child) =>
    Center(child: SizedBox(width: 300, child: child));

void main() {
  testWidgets('long press gives a single haptic on Android (72edaa3)', (
    tester,
  ) async {
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (c) async {
        if (c.method == 'HapticFeedback.vibrate') calls.add('${c.arguments}');
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final ctrl = TextEditingController(text: 'hello world');
    addTearDown(ctrl.dispose);
    await pumpSDGA(tester, _field(SDGATextField(controller: ctrl)));
    await tester.longPress(find.byType(EditableText));
    await tester.pumpAndSettle();
    expect(calls.length, 1, reason: '$calls');
  });

  testWidgets('error text is a live region when announce is unsupported', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    await pumpSDGA(
      tester,
      _field(
        const SDGATextField(decoration: SDGAInputDecoration(errorText: 'Bad')),
      ),
      mediaQuery: (m) => m.copyWith(supportsAnnounce: false),
    );
    expect(
      tester.getSemantics(find.text('Bad')).flagsCollection.isLiveRegion,
      isTrue,
    );
    h.dispose();
  });

  testWidgets('suffix icon is a sibling semantics node (cb44b5a)', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    await pumpSDGA(
      tester,
      _field(
        const SDGATextField(
          decoration: SDGAInputDecoration(
            labelText: 'Name',
            suffixIcon: Icon(Icons.clear, semanticLabel: 'ClearIcon'),
          ),
        ),
      ),
    );
    final field = tester.getSemantics(find.byType(EditableText));
    final icon = tester.getSemantics(find.byType(Icon));
    expect(identical(field, icon), isFalse);
    expect(field.label, isNot(contains('ClearIcon')));
    h.dispose();
  });

  testWidgets(
    'Form.reset with a controller restores the initial text (0ab063e)',
    (tester) async {
      final ctrl = TextEditingController(text: 'init');
      addTearDown(ctrl.dispose);
      final key = GlobalKey<FormState>();
      final rebuild = ValueNotifier(0);
      await pumpSDGA(
        tester,
        _field(
          Form(
            key: key,
            child: ValueListenableBuilder<int>(
              valueListenable: rebuild,
              builder: (_, _, _) => SDGATextFormField(controller: ctrl),
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(EditableText), 'changed');
      rebuild.value++;
      await tester.pump();
      key.currentState!.reset();
      await tester.pump();
      expect(ctrl.text, 'init');
    },
  );

  testWidgets('opening the dropdown affix does not scroll the page', (
    tester,
  ) async {
    final sc = ScrollController();
    addTearDown(sc.dispose);
    await pumpSDGA(
      tester,
      ListView(
        controller: sc,
        children: [
          const SizedBox(height: 520),
          SizedBox(
            width: 300,
            child: SDGATextField(
              decoration: SDGAInputDecoration(
                prefix: SDGAInputDropdownAffix<int>(
                  hint: 'x',
                  selectedItem: 29,
                  items: [
                    for (int i = 0; i < 30; i++)
                      SDGADropdownItem<int>(value: i, label: 'Item $i'),
                  ],
                  onSelected: (_) {},
                ),
              ),
            ),
          ),
          const SizedBox(height: 2000),
        ],
      ),
    );
    await tester.tap(find.text('Item 29'));
    await tester.pumpAndSettle();
    expect(find.text('Item 0'), findsOneWidget);
    expect(sc.offset, 0.0);
  });

  testWidgets('dropdown scroll-to-highlight does not scroll the outer list', (
    tester,
  ) async {
    final outer = ScrollController();
    addTearDown(outer.dispose);
    await pumpSDGA(
      tester,
      ListView(
        controller: outer,
        children: [
          SizedBox(
            height: 300,
            child: ListView(
              children: [
                const SizedBox(height: 50),
                SDGADropdownInput<int>(
                  initialSelection: 25,
                  items: [
                    for (var i = 0; i < 30; i++)
                      SDGADropdownItem(value: i, label: 'Item $i'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 2000),
        ],
      ),
    );
    await tester.tap(find.byType(SDGADropdownInput<int>));
    await tester.pumpAndSettle();
    expect(outer.offset, 0);
    expect(tester.takeException(), isNull);
  });
}
