// SDGARadio inside a RadioGroup: selection, keyboard navigation, semantics,
// readonly/toggleable support and the deprecated groupValue/onChanged API.
import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

/// A [RadioGroup] of three [SDGARadio]s between two buttons, holding its own
/// group value.
class _Harness extends StatefulWidget {
  const _Harness({
    required this.nodes,
    this.initial,
    this.toggleable = false,
    this.disabled = const <int>{},
    this.readonly = const <int>{},
    this.log,
  });

  final List<FocusNode> nodes;
  final int? initial;
  final bool toggleable;
  final Set<int> disabled;
  final Set<int> readonly;
  final List<int?>? log;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  late int? _value = widget.initial;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextButton(onPressed: () {}, child: const Text('Before')),
        RadioGroup<int>(
          groupValue: _value,
          onChanged: (v) {
            widget.log?.add(v);
            setState(() => _value = v);
          },
          child: Column(
            children: [
              for (var i = 0; i < widget.nodes.length; i++)
                SDGARadio<int>.layout(
                  value: i,
                  labelText: 'Radio $i',
                  focusNode: widget.nodes[i],
                  toggleable: widget.toggleable,
                  readonly: widget.readonly.contains(i),
                  enabled: widget.disabled.contains(i) ? false : null,
                ),
            ],
          ),
        ),
        TextButton(onPressed: () {}, child: const Text('After')),
      ],
    );
  }
}

List<FocusNode> _nodes(int n) =>
    List<FocusNode>.generate(n, (i) => FocusNode(debugLabel: 'radio $i'));

bool _checked(WidgetTester tester, String label) =>
    tester
        .getSemantics(find.text(label))
        .getSemanticsData()
        .flagsCollection
        .isChecked ==
    CheckedState.isTrue;

void _disposeAll(List<FocusNode> nodes) {
  for (final n in nodes) {
    n.dispose();
  }
}

FocusNode? get _focus => FocusManager.instance.primaryFocus;

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('SDGARadio selects through its RadioGroup ancestor', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    final nodes = _nodes(3);
    addTearDown(() => _disposeAll(nodes));
    final log = <int?>[];
    await pumpSDGA(tester, _Harness(nodes: nodes, initial: 0, log: log));
    expect(_checked(tester, 'Radio 0'), isTrue);
    expect(_checked(tester, 'Radio 1'), isFalse);

    await tester.tap(find.text('Radio 1'));
    await tester.pumpAndSettle();
    expect(log, [1]);
    expect(_checked(tester, 'Radio 0'), isFalse);
    expect(_checked(tester, 'Radio 1'), isTrue);

    // Tapping the selected, non-toggleable radio does nothing.
    await tester.tap(find.text('Radio 1'));
    await tester.pumpAndSettle();
    expect(log, [1]);
    h.dispose();
  });

  testWidgets('arrow keys move selection and focus, and wrap around', (
    tester,
  ) async {
    final nodes = _nodes(3);
    addTearDown(() => _disposeAll(nodes));
    final log = <int?>[];
    await pumpSDGA(tester, _Harness(nodes: nodes, initial: 0, log: log));
    nodes[0].requestFocus();
    await tester.pumpAndSettle();

    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(log, [1]);
    expect(_focus, nodes[1]);

    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(log, [1, 2]);
    expect(_focus, nodes[2]);

    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(log, [1, 2, 0], reason: 'wraps to the first radio');
    expect(_focus, nodes[0]);

    await _key(tester, LogicalKeyboardKey.arrowUp);
    expect(log, [1, 2, 0, 2], reason: 'wraps to the last radio');
    expect(_focus, nodes[2]);

    await _key(tester, LogicalKeyboardKey.arrowLeft);
    expect(log, [1, 2, 0, 2, 1]);
    expect(_focus, nodes[1]);
  });

  testWidgets('arrow keys skip disabled and read-only radios', (tester) async {
    final nodes = _nodes(4);
    addTearDown(() => _disposeAll(nodes));
    final log = <int?>[];
    await pumpSDGA(
      tester,
      _Harness(
        nodes: nodes,
        initial: 0,
        disabled: const {1},
        readonly: const {2},
        log: log,
      ),
    );
    nodes[0].requestFocus();
    await tester.pumpAndSettle();

    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(log, [3]);
    expect(_focus, nodes[3]);
  });

  testWidgets('Tab enters the group on the selected radio and leaves it', (
    tester,
  ) async {
    final nodes = _nodes(3);
    addTearDown(() => _disposeAll(nodes));
    await pumpSDGA(tester, _Harness(nodes: nodes, initial: 1));

    await _key(tester, LogicalKeyboardKey.tab);
    expect(_focus?.context?.widget, isNot(isA<SDGARadio<int>>()));
    expect(nodes.any((n) => n.hasFocus), isFalse, reason: 'on "Before"');

    await _key(tester, LogicalKeyboardKey.tab);
    expect(_focus, nodes[1], reason: 'enters on the selected radio');

    await _key(tester, LogicalKeyboardKey.tab);
    expect(
      nodes.any((n) => n.hasFocus),
      isFalse,
      reason: 'leaves the group on the next Tab',
    );

    await _key(tester, LogicalKeyboardKey.tab);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
    await _key(tester, LogicalKeyboardKey.tab);
    await _key(tester, LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
    await tester.pumpAndSettle();
    expect(_focus, nodes[1], reason: 'Shift+Tab enters on the selected radio');
  });

  testWidgets('Tab enters a group with no selection on the first radio', (
    tester,
  ) async {
    final nodes = _nodes(3);
    addTearDown(() => _disposeAll(nodes));
    await pumpSDGA(tester, _Harness(nodes: nodes));

    await _key(tester, LogicalKeyboardKey.tab);
    await _key(tester, LogicalKeyboardKey.tab);
    expect(_focus, nodes[0]);
  });

  testWidgets(
    'Space selects the focused radio and unselects a toggleable one',
    (tester) async {
      final h = tester.ensureSemantics();
      final nodes = _nodes(3);
      addTearDown(() => _disposeAll(nodes));
      final log = <int?>[];
      await pumpSDGA(
        tester,
        _Harness(nodes: nodes, toggleable: true, log: log),
      );
      nodes[2].requestFocus();
      await tester.pumpAndSettle();

      await _key(tester, LogicalKeyboardKey.space);
      expect(log, [2]);
      expect(_checked(tester, 'Radio 2'), isTrue);

      await _key(tester, LogicalKeyboardKey.space);
      expect(log, [2, null]);
      expect(_checked(tester, 'Radio 2'), isFalse);

      // Tapping works the same way.
      await tester.tap(find.text('Radio 0'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Radio 0'));
      await tester.pumpAndSettle();
      expect(log, [2, null, 0, null]);
      h.dispose();
    },
  );

  testWidgets('read-only radio in a group is not changed by a tap', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    final nodes = _nodes(2);
    addTearDown(() => _disposeAll(nodes));
    final log = <int?>[];
    await pumpSDGA(
      tester,
      _Harness(nodes: nodes, initial: 0, readonly: const {0, 1}, log: log),
    );
    await tester.tap(find.text('Radio 1'));
    await tester.pumpAndSettle();
    expect(log, isEmpty);
    expect(_checked(tester, 'Radio 0'), isTrue);
    final data = tester.getSemantics(find.text('Radio 0')).getSemanticsData();
    expect(data.flagsCollection.isReadOnly, isTrue);
    expect(data.flagsCollection.isEnabled, Tristate.isTrue);
    h.dispose();
  });

  testWidgets('enabled: false disables a radio inside a group', (tester) async {
    final nodes = _nodes(2);
    addTearDown(() => _disposeAll(nodes));
    final log = <int?>[];
    await pumpSDGA(
      tester,
      _Harness(nodes: nodes, initial: 0, disabled: const {1}, log: log),
    );
    await tester.tap(find.text('Radio 1'));
    await tester.pumpAndSettle();
    expect(log, isEmpty);
  });

  testWidgets('the group is announced with the radio group role', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    final nodes = _nodes(2);
    addTearDown(() => _disposeAll(nodes));
    await pumpSDGA(tester, _Harness(nodes: nodes, initial: 0));
    final groups = allSemanticsNodes(tester)
        .where((n) => n.getSemanticsData().role == SemanticsRole.radioGroup)
        .toList();
    expect(groups, hasLength(1));
    final radio = tester.getSemantics(find.text('Radio 0'));
    SemanticsNode? parent = radio.parent;
    while (parent != null && parent != groups.single) {
      parent = parent.parent;
    }
    expect(parent, groups.single, reason: 'radios are inside the group');
    final data = radio.getSemanticsData();
    expect(data.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
    h.dispose();
  });

  testWidgets('unselected radio has the "not selected" hint on iOS', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    final nodes = _nodes(2);
    addTearDown(() => _disposeAll(nodes));
    await pumpSDGA(tester, _Harness(nodes: nodes, initial: 0));
    expect(
      tester.getSemantics(find.text('Radio 1')).getSemanticsData().hint,
      'Not selected',
    );
    expect(
      tester.getSemantics(find.text('Radio 0')).getSemanticsData().hint,
      isEmpty,
    );
    h.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('groupRegistry takes the place of a RadioGroup ancestor', (
    tester,
  ) async {
    final log = <int?>[];
    final registry = _TestRegistry(1, log.add);
    await pumpSDGA(
      tester,
      RadioGroup<int>(
        groupValue: 0,
        onChanged: (_) => fail('ancestor group must not be used'),
        child: SDGARadio<int>(value: 2, groupRegistry: registry),
      ),
    );
    expect(registry.clients, hasLength(1));
    await tester.tap(find.byType(SDGARadio<int>));
    await tester.pumpAndSettle();
    expect(log, [2]);
  });

  group('deprecated groupValue/onChanged', () {
    testWidgets('still select a radio without a RadioGroup', (tester) async {
      final h = tester.ensureSemantics();
      int? value = 1;
      await pumpSDGA(
        tester,
        StatefulBuilder(
          builder: (context, setState) => Column(
            children: [
              for (final i in [1, 2])
                SDGARadio<int>.layout(
                  value: i,
                  labelText: 'Radio $i',
                  // ignore: deprecated_member_use_from_same_package
                  groupValue: value,
                  // ignore: deprecated_member_use_from_same_package
                  onChanged: (v) => setState(() => value = v),
                ),
            ],
          ),
        ),
      );
      expect(_checked(tester, 'Radio 1'), isTrue);
      await tester.tap(find.text('Radio 2'));
      await tester.pumpAndSettle();
      expect(value, 2);
      expect(_checked(tester, 'Radio 2'), isTrue);
      expect(_checked(tester, 'Radio 1'), isFalse);
      h.dispose();
    });

    testWidgets('a null onChanged without a group disables the radio', (
      tester,
    ) async {
      final h = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        // ignore: deprecated_member_use_from_same_package
        const SDGARadio<int>.layout(value: 1, groupValue: 1, labelText: 'R'),
      );
      expect(
        tester
            .getSemantics(find.text('R'))
            .getSemanticsData()
            .flagsCollection
            .isEnabled,
        Tristate.isFalse,
      );
      h.dispose();
    });

    testWidgets('a RadioGroup ancestor takes precedence over them', (
      tester,
    ) async {
      final h = tester.ensureSemantics();
      final groupLog = <int?>[];
      final deprecatedLog = <int?>[];
      await pumpSDGA(
        tester,
        RadioGroup<int>(
          groupValue: 2,
          onChanged: groupLog.add,
          child: Column(
            children: [
              for (final i in [1, 2])
                SDGARadio<int>.layout(
                  value: i,
                  labelText: 'Radio $i',
                  // ignore: deprecated_member_use_from_same_package
                  groupValue: 1,
                  // ignore: deprecated_member_use_from_same_package
                  onChanged: deprecatedLog.add,
                ),
            ],
          ),
        ),
      );
      expect(_checked(tester, 'Radio 2'), isTrue);
      expect(_checked(tester, 'Radio 1'), isFalse);
      await tester.tap(find.text('Radio 1'));
      await tester.pumpAndSettle();
      expect(groupLog, [1]);
      expect(deprecatedLog, isEmpty);
      h.dispose();
    });
  });
}

class _TestRegistry extends RadioGroupRegistry<int> {
  _TestRegistry(this.groupValue, this.onChanged);

  @override
  final int? groupValue;

  @override
  final ValueChanged<int?> onChanged;

  final Set<RadioClient<int>> clients = <RadioClient<int>>{};

  @override
  void registerClient(RadioClient<int> radio) => clients.add(radio);

  @override
  void unregisterClient(RadioClient<int> radio) => clients.remove(radio);
}
