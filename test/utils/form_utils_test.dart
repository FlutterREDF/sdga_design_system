import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../helpers/helpers.dart';

final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

FormState get _form => _formKey.currentState!;

List<Object?> _recordAnnouncements(WidgetTester tester) {
  final calls = <Object?>[];
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<dynamic>(
    SystemChannels.accessibility,
    (msg) async {
      calls.add(msg);
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger
        .setMockDecodedMessageHandler<dynamic>(
          SystemChannels.accessibility,
          null,
        ),
  );
  return calls;
}

List<String> _announced(List<Object?> calls) => [
  for (final call in calls)
    if (call is Map && call['type'] == 'announce')
      (call['data'] as Map)['message'] as String,
];

Widget _textField(String label, {String? Function(String?)? validator}) =>
    SDGATextFormField(
      key: ValueKey(label),
      decoration: SDGAInputDecoration(label: SDGALabel(label)),
      validator: validator,
    );

String? _required(String? v) => (v == null || v.isEmpty) ? 'Enter it' : null;

/// A long form: filler, then the fields with [validators] by label.
Widget _longForm({
  Map<String, String? Function(String?)?> fields = const {},
  ScrollController? controller,
  double filler = 1500,
  Widget? after,
}) => Form(
  key: _formKey,
  child: SingleChildScrollView(
    controller: controller,
    child: Column(
      children: [
        for (final MapEntry<String, String? Function(String?)?> e
            in fields.entries)
          if (e.key.startsWith('top')) _textField(e.key, validator: e.value),
        SizedBox(height: filler),
        for (final MapEntry<String, String? Function(String?)?> e
            in fields.entries)
          if (!e.key.startsWith('top')) _textField(e.key, validator: e.value),
        ?after,
      ],
    ),
  ),
);

Rect _rectOf(WidgetTester tester, String label) =>
    tester.getRect(find.byKey(ValueKey(label)));

void main() {
  const Size surface = Size(400, 600);

  testWidgets('returns true and does nothing when the form is valid', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pumpSDGA(
      tester,
      _longForm(fields: {'name': (_) => null}, controller: controller),
      surfaceSize: surface,
    );
    expect(_form.validateAndReveal(), isTrue);
    await tester.pumpAndSettle();
    expect(controller.offset, 0);
    expect(
      FocusManager.instance.primaryFocus?.context?.widget,
      isNot(isA<EditableText>()),
    );
  });

  testWidgets('scrolls down to the first invalid field and focuses it', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pumpSDGA(
      tester,
      _longForm(
        fields: {'name': _required, 'email': _required},
        controller: controller,
      ),
      surfaceSize: surface,
    );
    expect(_form.validateAndReveal(), isFalse);
    await tester.pump();
    // Not instantly: it animates.
    expect(controller.offset, lessThan(1000));
    await tester.pumpAndSettle();
    final Rect name = _rectOf(tester, 'name');
    final Rect view = tester.getRect(find.byType(SingleChildScrollView));
    // The whole field, error included, with room below it.
    expect(name.bottom, lessThanOrEqualTo(view.bottom - 24 + 0.5));
    expect(name.top, greaterThan(view.top));
    expect(find.text('Enter it'), findsNWidgets(2));
    final Finder nameInput = find.descendant(
      of: find.byKey(const ValueKey('name')),
      matching: find.byType(EditableText),
    );
    expect(tester.widget<EditableText>(nameInput).focusNode.hasFocus, isTrue);
  });

  testWidgets('scrolls up to a field above the view', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pumpSDGA(
      tester,
      _longForm(
        fields: {'top': _required, 'bottom': (_) => null},
        controller: controller,
      ),
      surfaceSize: surface,
    );
    controller.jumpTo(controller.position.maxScrollExtent);
    await tester.pump();
    expect(_form.validateAndReveal(focus: false), isFalse);
    await tester.pumpAndSettle();
    final Rect top = _rectOf(tester, 'top');
    // 24 px above the field, clamped at the start of the scroll view.
    expect(controller.offset, 0);
    expect(top.top, greaterThanOrEqualTo(0));
    expect(
      FocusManager.instance.primaryFocus?.context?.widget,
      isNot(isA<EditableText>()),
    );
  });

  testWidgets('a field already in view does not move', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pumpSDGA(
      tester,
      _longForm(
        fields: {'top': _required},
        controller: controller,
        filler: 100,
      ),
      surfaceSize: surface,
    );
    _form.validateAndReveal();
    await tester.pumpAndSettle();
    expect(controller.offset, 0);
  });

  testWidgets('duration zero jumps at once', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pumpSDGA(
      tester,
      _longForm(fields: {'name': _required}, controller: controller),
      surfaceSize: surface,
    );
    _form.validateAndReveal(duration: Duration.zero);
    await tester.pump();
    expect(controller.offset, greaterThan(1000));
  });

  testWidgets('reveals the first invalid field in build order', (tester) async {
    await pumpSDGA(
      tester,
      _longForm(fields: {'a': (_) => null, 'b': _required, 'c': _required}),
      surfaceSize: surface,
    );
    _form.validateAndReveal();
    await tester.pumpAndSettle();
    final Finder b = find.descendant(
      of: find.byKey(const ValueKey('b')),
      matching: find.byType(EditableText),
    );
    expect(tester.widget<EditableText>(b).focusNode.hasFocus, isTrue);
  });

  testWidgets('prefers a field that scrolls over one in the fixed bottom bar', (
    tester,
  ) async {
    await pumpSDGA(
      tester,
      Form(
        key: _formKey,
        child: SDGAScaffold(
          body: SDGAPageBody(
            children: [
              const SizedBox(height: 1500),
              _textField('name', validator: _required),
            ],
          ),
          bottomNavigationBar: SDGABottomActionBar(
            header: SDGACheckboxFormField(
              key: const ValueKey('consent'),
              labelText: 'I agree',
              validator: (v) => v == true ? null : 'Agree first',
            ),
            children: [SDGAButton(onPressed: () {}, child: const Text('Go'))],
          ),
        ),
      ),
      scaffold: false,
      surfaceSize: surface,
    );
    expect(_form.validateAndReveal(), isFalse);
    await tester.pumpAndSettle();
    final Rect name = _rectOf(tester, 'name');
    final Rect bar = tester.getRect(find.byType(SDGABottomActionBar));
    expect(name.bottom, lessThanOrEqualTo(bar.top));
    expect(name.top, greaterThanOrEqualTo(0));
    expect(find.text('Agree first'), findsOneWidget);
  });

  testWidgets('a field under a pinned SDGAPageBody header is not hidden', (
    tester,
  ) async {
    await pumpSDGA(
      tester,
      Form(
        key: _formKey,
        child: SDGAPageBody(
          header: const SizedBox(height: 100, child: Text('Header')),
          children: [
            _textField('top', validator: _required),
            const SizedBox(height: 1500),
          ],
        ),
      ),
      surfaceSize: surface,
    );
    final ScrollableState scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    scrollable.position.jumpTo(600);
    await tester.pump();
    _form.validateAndReveal(focus: false);
    await tester.pumpAndSettle();
    final Rect header = tester.getRect(find.text('Header'));
    expect(_rectOf(tester, 'top').top, greaterThanOrEqualTo(header.bottom));
  });

  testWidgets('a pinned sliver app bar does not cover the field', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pumpSDGA(
      tester,
      Form(
        key: _formKey,
        child: CustomScrollView(
          controller: controller,
          slivers: [
            const SliverAppBar(pinned: true, toolbarHeight: 80),
            SliverToBoxAdapter(child: _textField('top', validator: _required)),
            const SliverToBoxAdapter(child: SizedBox(height: 1500)),
          ],
        ),
      ),
      surfaceSize: surface,
    );
    controller.jumpTo(800);
    await tester.pump();
    _form.validateAndReveal(focus: false);
    await tester.pumpAndSettle();
    final Rect appBar = tester.getRect(find.byType(AppBar));
    expect(_rectOf(tester, 'top').top, greaterThanOrEqualTo(appBar.bottom));
  });

  testWidgets('focuses the first control of a field without text input', (
    tester,
  ) async {
    await pumpSDGA(
      tester,
      Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 1500),
              SDGARadioGroupFormField<int>(
                validator: (v) => v == null ? 'Choose one' : null,
                child: Column(
                  children: [
                    for (int i = 0; i < 2; i++)
                      SDGARadio<int>.layout(
                        key: ValueKey('radio$i'),
                        value: i,
                        labelText: 'Option $i',
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      surfaceSize: surface,
    );
    _form.validateAndReveal();
    await tester.pumpAndSettle();
    final FocusNode? focused = FocusManager.instance.primaryFocus;
    expect(focused, isNotNull);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('radio0')),
        matching: find.byWidget(focused!.context!.widget),
      ),
      findsWidgets,
    );
    expect(tester.getRect(find.text('Choose one')).bottom, lessThan(600));
  });

  Future<FocusNode?> revealIn(WidgetTester tester, Widget field) async {
    await pumpSDGA(
      tester,
      Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(children: [const SizedBox(height: 1500), field]),
        ),
      ),
      surfaceSize: surface,
    );
    expect(_form.validateAndReveal(), isFalse);
    await tester.pumpAndSettle();
    return FocusManager.instance.primaryFocus;
  }

  bool isInside(WidgetTester tester, FocusNode? node, Type type) =>
      node?.context != null &&
      find
          .ancestor(
            of: find.byWidget(node!.context!.widget),
            matching: find.byType(type),
          )
          .evaluate()
          .isNotEmpty;

  testWidgets('focuses an OTP field', (tester) async {
    final FocusNode? node = await revealIn(
      tester,
      SDGAOtpFormField(validator: (v) => 'Enter the code'),
    );
    expect(isInside(tester, node, SDGAOtpFormField), isTrue);
  });

  testWidgets('focuses a dropdown', (tester) async {
    final FocusNode? node = await revealIn(
      tester,
      SDGADropdownFormField<int>(
        items: const [SDGADropdownItem(value: 1, label: 'One')],
        validator: (v) => v == null ? 'Choose' : null,
      ),
    );
    expect(isInside(tester, node, SDGADropdownFormField<int>), isTrue);
  });

  testWidgets('focuses the browse button of a file input', (tester) async {
    final FocusNode? node = await revealIn(
      tester,
      SDGAFileInputFormField<String>.multiple(
        label: const SDGALabel('Files'),
        pickFiles: () async => null,
        validator: (files) =>
            files == null || files.isEmpty ? 'Attach a file' : null,
      ),
    );
    expect(isInside(tester, node, SDGAFileInputFormField<String>), isTrue);
    expect(
      tester.getRect(find.text('Attach a file')).bottom,
      lessThanOrEqualTo(600),
    );
  });

  testWidgets('the first error is announced once, by the Form', (tester) async {
    final calls = _recordAnnouncements(tester);
    await pumpSDGA(
      tester,
      _longForm(
        fields: {'a': (_) => 'First error', 'b': (_) => 'Second error'},
      ),
      surfaceSize: surface,
      mediaQuery: (m) => m.copyWith(supportsAnnounce: true),
    );
    _form.validateAndReveal();
    await tester.pumpAndSettle();
    expect(_announced(calls), ['First error']);
  });
}
