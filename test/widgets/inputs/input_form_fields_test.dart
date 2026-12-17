import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import '../../helpers/helpers.dart';

const _cities = <SDGADropdownItem<String>>[
  SDGADropdownItem(value: 'RUH', label: 'Riyadh'),
  SDGADropdownItem(value: 'JED', label: 'Jeddah'),
];

const String _cityError = 'Please select a city';

String? _requiredCity(String? value) => value == null ? _cityError : null;

Future<void> _select(WidgetTester tester, String label) async {
  await tester.tap(find.byType(SDGADropdownInput<String>));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

/// The text shown in the dropdown field (the selection or the hint).
bool _shows(WidgetTester tester, String text) => find
    .descendant(
      of: find.byType(SDGADropdownInput<String>),
      matching: find.text(text),
    )
    .evaluate()
    .isNotEmpty;

SDGAFile<String> _file(String name) => SDGAFile(file: name, filename: name);

/// A file whose upload failed, so it shows the reupload button.
SDGAFile<String> _failed(String name) =>
    SDGAFile(file: name, filename: name, errorMessage: 'Upload failed');

/// The file input's button with [tooltip].
Finder _button(String tooltip) => find.byWidgetPredicate(
  (widget) => widget is SDGAButton && widget.tooltip == tooltip,
);

const String _fileError = 'Please attach a file';

String? _requiredFiles(List<SDGAFile<String>>? files) =>
    files == null || files.isEmpty ? _fileError : null;

Future<void> _pumpForm(WidgetTester tester, Widget child) => pumpSDGA(
  tester,
  SingleChildScrollView(padding: const EdgeInsets.all(16), child: child),
);

void main() {
  group('SDGADropdownFormField', () {
    testWidgets('validates, saves and resets', (tester) async {
      final formKey = GlobalKey<FormState>();
      String? saved;
      final changes = <String?>[];
      await _pumpForm(
        tester,
        Form(
          key: formKey,
          child: SDGADropdownFormField<String>(
            labelText: 'City',
            hintText: 'Select',
            helperText: 'Where you live',
            items: _cities,
            validator: _requiredCity,
            onSaved: (value) => saved = value,
            onSelected: changes.add,
          ),
        ),
      );
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pumpAndSettle();
      expect(find.text(_cityError), findsOneWidget);
      // The error replaces the helper text.
      expect(find.text('Where you live'), findsNothing);
      expect(
        tester
            .widget<SDGADropdownInput<String>>(
              find.byType(SDGADropdownInput<String>),
            )
            .errorText,
        _cityError,
      );

      await _select(tester, 'Jeddah');
      expect(changes, <String?>['JED']);
      expect(_shows(tester, 'Jeddah'), isTrue);
      expect(formKey.currentState!.validate(), isTrue);
      await tester.pumpAndSettle();
      expect(find.text(_cityError), findsNothing);
      formKey.currentState!.save();
      expect(saved, 'JED');

      formKey.currentState!.reset();
      await tester.pumpAndSettle();
      expect(_shows(tester, 'Jeddah'), isFalse);
      expect(_shows(tester, 'Select'), isTrue);
      formKey.currentState!.save();
      expect(saved, isNull);
    });

    testWidgets('starts from initialValue and resets to it', (tester) async {
      final fieldKey = GlobalKey<FormFieldState<String>>();
      await _pumpForm(
        tester,
        SDGADropdownFormField<String>(
          key: fieldKey,
          initialValue: 'RUH',
          items: _cities,
        ),
      );
      expect(_shows(tester, 'Riyadh'), isTrue);
      await _select(tester, 'Jeddah');
      expect(fieldKey.currentState!.value, 'JED');
      fieldKey.currentState!.reset();
      await tester.pumpAndSettle();
      expect(fieldKey.currentState!.value, 'RUH');
      expect(_shows(tester, 'Riyadh'), isTrue);
    });

    testWidgets('autovalidates on user interaction and clears', (tester) async {
      await _pumpForm(
        tester,
        SDGADropdownFormField<String>(
          initialValue: 'RUH',
          addClearButton: true,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          items: _cities,
          validator: _requiredCity,
        ),
      );
      expect(find.text(_cityError), findsNothing);
      await _select(tester, 'Jeddah');
      expect(find.text(_cityError), findsNothing);
      await tester.tap(find.byIcon(SDGAIconsStroke.cancel01));
      await tester.pumpAndSettle();
      expect(find.text(_cityError), findsOneWidget);
    });

    testWidgets('forceErrorText and errorBuilder', (tester) async {
      await _pumpForm(
        tester,
        SDGADropdownFormField<String>(
          items: _cities,
          forceErrorText: 'From the server',
          errorBuilder: (context, error) => Text('Custom: $error'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Custom: From the server'), findsOneWidget);
      final dropdown = tester.widget<SDGADropdownInput<String>>(
        find.byType(SDGADropdownInput<String>),
      );
      expect(dropdown.errorText, isNull);
      expect(dropdown.error, isNotNull);
    });

    testWidgets('enabled: false disables the dropdown', (tester) async {
      await _pumpForm(
        tester,
        SDGADropdownFormField<String>(
          enabled: false,
          autovalidateMode: AutovalidateMode.always,
          items: _cities,
          validator: _requiredCity,
        ),
      );
      expect(
        tester
            .widget<SDGADropdownInput<String>>(
              find.byType(SDGADropdownInput<String>),
            )
            .enabled,
        isFalse,
      );
      expect(find.text(_cityError), findsNothing);
    });

    testWidgets('the error is announced as its own node', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final fieldKey = GlobalKey<FormFieldState<String>>();
      await _pumpForm(
        tester,
        SDGADropdownFormField<String>(
          key: fieldKey,
          labelText: 'City',
          items: _cities,
          validator: _requiredCity,
        ),
      );
      fieldKey.currentState!.validate();
      await tester.pumpAndSettle();
      expect(
        allSemanticsNodes(
          tester,
        ).any((n) => n.getSemanticsData().label.contains(_cityError)),
        isTrue,
      );
      handle.dispose();
    });

    for (final config in SDGATestConfig.all) {
      testWidgets('renders the error ($config)', (tester) async {
        final fieldKey = GlobalKey<FormFieldState<String>>();
        await pumpSDGA(
          tester,
          Padding(
            padding: const EdgeInsets.all(16),
            child: SDGADropdownFormField<String>(
              key: fieldKey,
              labelText: 'City',
              items: _cities,
              validator: _requiredCity,
            ),
          ),
          brightness: config.brightness,
          textDirection: config.textDirection,
        );
        fieldKey.currentState!.validate();
        await tester.pumpAndSettle();
        expect(
          tester.widget<Text>(find.text(_cityError)).style?.color,
          colorsOf(tester).texts.error,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('SDGAMultiselectDropdownFormField', () {
    const languages = <SDGADropdownItem<String>>[
      SDGADropdownItem(value: 'ar', label: 'Arabic'),
      SDGADropdownItem(value: 'en', label: 'English'),
      SDGADropdownItem(value: 'fr', label: 'French'),
    ];
    const languageError = 'Please select a language';
    String? requiredLanguages(List<String>? values) =>
        values == null || values.isEmpty ? languageError : null;
    final dropdown = find.byType(SDGADropdownInput<String>);
    SDGADropdownInput<String> input(WidgetTester tester) =>
        tester.widget<SDGADropdownInput<String>>(dropdown);

    /// Opens the menu, toggles [labels] and closes the menu.
    Future<void> toggle(WidgetTester tester, List<String> labels) async {
      await tester.tap(dropdown);
      await tester.pumpAndSettle();
      for (final label in labels) {
        await tester.tap(find.text(label).last);
        await tester.pumpAndSettle();
      }
      // Tapping the field again closes the menu.
      await tester.tap(dropdown, warnIfMissed: false);
      await tester.pumpAndSettle();
    }

    bool shows(WidgetTester tester, String text) => find
        .descendant(of: dropdown, matching: find.text(text))
        .evaluate()
        .isNotEmpty;

    testWidgets('validates, saves and resets', (tester) async {
      final formKey = GlobalKey<FormState>();
      List<String>? saved;
      final changes = <List<String>>[];
      await _pumpForm(
        tester,
        Form(
          key: formKey,
          child: SDGAMultiselectDropdownFormField<String>(
            labelText: 'Languages',
            hintText: 'Select',
            helperText: 'All that you speak',
            items: languages,
            validator: requiredLanguages,
            onSaved: (values) => saved = values,
            onMultiSelected: changes.add,
          ),
        ),
      );
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pumpAndSettle();
      expect(find.text(languageError), findsOneWidget);
      // The error replaces the helper text.
      expect(find.text('All that you speak'), findsNothing);
      expect(input(tester).errorText, languageError);

      // Kept in the order of the items.
      await toggle(tester, <String>['French', 'Arabic']);
      expect(changes, <List<String>>[
        <String>['fr'],
        <String>['ar', 'fr'],
      ]);
      expect(shows(tester, 'Arabic, French'), isTrue);
      expect(formKey.currentState!.validate(), isTrue);
      await tester.pumpAndSettle();
      expect(find.text(languageError), findsNothing);
      formKey.currentState!.save();
      expect(saved, <String>['ar', 'fr']);

      formKey.currentState!.reset();
      await tester.pumpAndSettle();
      expect(shows(tester, 'Arabic, French'), isFalse);
      expect(shows(tester, 'Select'), isTrue);
      formKey.currentState!.save();
      expect(saved, isEmpty);
    });

    testWidgets('starts from initialValue and resets to it', (tester) async {
      final fieldKey = GlobalKey<FormFieldState<List<String>>>();
      await _pumpForm(
        tester,
        SDGAMultiselectDropdownFormField<String>(
          key: fieldKey,
          initialValue: const <String>['en'],
          items: languages,
        ),
      );
      expect(shows(tester, 'English'), isTrue);
      await toggle(tester, <String>['English', 'French']);
      expect(fieldKey.currentState!.value, <String>['fr']);
      fieldKey.currentState!.reset();
      await tester.pumpAndSettle();
      expect(fieldKey.currentState!.value, <String>['en']);
      expect(shows(tester, 'English'), isTrue);
    });

    testWidgets('autovalidates on user interaction and clears', (tester) async {
      await _pumpForm(
        tester,
        SDGAMultiselectDropdownFormField<String>(
          initialValue: const <String>['ar'],
          addClearButton: true,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          items: languages,
          validator: requiredLanguages,
        ),
      );
      expect(find.text(languageError), findsNothing);
      await toggle(tester, <String>['English']);
      expect(find.text(languageError), findsNothing);
      await tester.tap(find.byIcon(SDGAIconsStroke.cancel01));
      await tester.pumpAndSettle();
      expect(find.text(languageError), findsOneWidget);
    });

    testWidgets('forceErrorText and errorBuilder', (tester) async {
      await _pumpForm(
        tester,
        SDGAMultiselectDropdownFormField<String>(
          items: languages,
          forceErrorText: 'From the server',
          errorBuilder: (context, error) => Text('Custom: $error'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Custom: From the server'), findsOneWidget);
      expect(input(tester).errorText, isNull);
      expect(input(tester).error, isNotNull);
    });

    testWidgets('enabled: false disables the dropdown', (tester) async {
      await _pumpForm(
        tester,
        SDGAMultiselectDropdownFormField<String>(
          enabled: false,
          autovalidateMode: AutovalidateMode.always,
          items: languages,
          validator: requiredLanguages,
        ),
      );
      expect(input(tester).enabled, isFalse);
      expect(find.text(languageError), findsNothing);
    });

    testWidgets('the error is announced as its own node', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final fieldKey = GlobalKey<FormFieldState<List<String>>>();
      await _pumpForm(
        tester,
        SDGAMultiselectDropdownFormField<String>(
          key: fieldKey,
          labelText: 'Languages',
          items: languages,
          validator: requiredLanguages,
        ),
      );
      fieldKey.currentState!.validate();
      await tester.pumpAndSettle();
      expect(
        allSemanticsNodes(
          tester,
        ).any((n) => n.getSemanticsData().label.contains(languageError)),
        isTrue,
      );
      handle.dispose();
    });

    for (final config in SDGATestConfig.all) {
      testWidgets('renders the error ($config)', (tester) async {
        final fieldKey = GlobalKey<FormFieldState<List<String>>>();
        await pumpSDGA(
          tester,
          Padding(
            padding: const EdgeInsets.all(16),
            child: SDGAMultiselectDropdownFormField<String>(
              key: fieldKey,
              labelText: 'Languages',
              items: languages,
              validator: requiredLanguages,
            ),
          ),
          brightness: config.brightness,
          textDirection: config.textDirection,
        );
        fieldKey.currentState!.validate();
        await tester.pumpAndSettle();
        expect(
          tester.widget<Text>(find.text(languageError)).style?.color,
          colorsOf(tester).texts.error,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('SDGAFileInputFormField', () {
    testWidgets('multiple: picks, validates, saves, removes and resets', (
      tester,
    ) async {
      final formKey = GlobalKey<FormState>();
      List<SDGAFile<String>>? saved;
      final changes = <List<SDGAFile<String>>>[];
      final removed = <SDGAFile<String>>[];
      var picks = 0;
      final initial = _file('initial.pdf');
      await _pumpForm(
        tester,
        Form(
          key: formKey,
          child: SDGAFileInputFormField<String>.multiple(
            initialValue: [initial],
            label: const Text('Attachments'),
            pickFiles: () async {
              picks++;
              return [_file('a$picks.pdf'), _file('b$picks.pdf')];
            },
            validator: (files) =>
                files!.length > 2 ? 'Attach up to 2 files' : null,
            onSaved: (files) => saved = files,
            onChanged: changes.add,
            onRemoveFile: removed.add,
          ),
        ),
      );
      expect(find.text('initial.pdf'), findsOneWidget);
      expect(formKey.currentState!.validate(), isTrue);

      await tester.tap(find.byType(SDGAButton).first);
      await tester.pumpAndSettle();
      expect(find.text('a1.pdf'), findsOneWidget);
      expect(find.text('b1.pdf'), findsOneWidget);
      expect(changes.single.map((f) => f.filename), [
        'initial.pdf',
        'a1.pdf',
        'b1.pdf',
      ]);
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Attach up to 2 files'), findsOneWidget);

      // Remove the first file.
      await tester.tap(_button('Delete').first);
      await tester.pumpAndSettle();
      expect(removed, [initial]);
      expect(find.text('initial.pdf'), findsNothing);
      expect(formKey.currentState!.validate(), isTrue);
      formKey.currentState!.save();
      expect(saved!.map((f) => f.filename), ['a1.pdf', 'b1.pdf']);

      formKey.currentState!.reset();
      await tester.pump();
      expect(find.text('initial.pdf'), findsOneWidget);
      expect(find.text('a1.pdf'), findsNothing);
    });

    testWidgets('single: requires a file and replaces it', (tester) async {
      final fieldKey = GlobalKey<FormFieldState<List<SDGAFile<String>>>>();
      var picks = 0;
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.single(
          key: fieldKey,
          label: const Text('National ID'),
          pickFile: () => _file('id${++picks}.png'),
          validator: _requiredFiles,
        ),
      );
      expect(fieldKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text(_fileError), findsOneWidget);

      await tester.tap(find.byType(SDGAButton));
      await tester.pumpAndSettle();
      expect(fieldKey.currentState!.value!.single.filename, 'id1.png');
      expect(fieldKey.currentState!.validate(), isTrue);
      await tester.pump();
      expect(find.text(_fileError), findsNothing);

      // Remove, then pick again: the single input shows the browse button.
      await tester.tap(_button('Delete'));
      await tester.pumpAndSettle();
      expect(fieldKey.currentState!.value, isEmpty);
      await tester.tap(find.byType(SDGAButton));
      await tester.pumpAndSettle();
      expect(fieldKey.currentState!.value!.single.filename, 'id2.png');
    });

    testWidgets('a cancelled pick changes nothing', (tester) async {
      final changes = <List<SDGAFile<String>>>[];
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.multiple(
          label: const Text('Attachments'),
          pickFiles: () async => null,
          onChanged: changes.add,
        ),
      );
      await tester.tap(find.byType(SDGAButton));
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
    });

    testWidgets('does not open the picker again while it is open', (
      tester,
    ) async {
      final fieldKey = GlobalKey<FormFieldState<List<SDGAFile<String>>>>();
      var picks = 0;
      final pick = Completer<List<SDGAFile<String>>?>();
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.multiple(
          key: fieldKey,
          label: const Text('Attachments'),
          pickFiles: () {
            picks++;
            return pick.future;
          },
        ),
      );
      final input = tester.widget<SDGAFileInput<String>>(
        find.byType(SDGAFileInput<String>),
      );
      input.onBrowseFile!();
      input.onBrowseFile!();
      expect(picks, 1);

      pick.complete([_file('a.pdf')]);
      await tester.pumpAndSettle();
      expect(fieldKey.currentState!.value!.single.filename, 'a.pdf');

      // The picker can be opened again once it closed.
      tester
          .widget<SDGAFileInput<String>>(find.byType(SDGAFileInput<String>))
          .onBrowseFile!();
      expect(picks, 2);
    });

    testWidgets('ignores a pick that finishes after a reset', (tester) async {
      final fieldKey = GlobalKey<FormFieldState<List<SDGAFile<String>>>>();
      final changes = <List<SDGAFile<String>>>[];
      final pick = Completer<List<SDGAFile<String>>?>();
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.multiple(
          key: fieldKey,
          label: const Text('Attachments'),
          pickFiles: () => pick.future,
          onChanged: changes.add,
        ),
      );
      await tester.tap(find.byType(SDGAButton));
      fieldKey.currentState!.reset();
      pick.complete([_file('a.pdf')]);
      await tester.pumpAndSettle();
      expect(fieldKey.currentState!.value, isEmpty);
      expect(changes, isEmpty);
    });

    testWidgets('ignores a pick that finishes after it was disabled', (
      tester,
    ) async {
      final fieldKey = GlobalKey<FormFieldState<List<SDGAFile<String>>>>();
      final changes = <List<SDGAFile<String>>>[];
      final pick = Completer<List<SDGAFile<String>>?>();
      Widget field({required bool enabled}) =>
          SDGAFileInputFormField<String>.multiple(
            key: fieldKey,
            enabled: enabled,
            label: const Text('Attachments'),
            pickFiles: () => pick.future,
            onChanged: changes.add,
          );
      await _pumpForm(tester, field(enabled: true));
      await tester.tap(find.byType(SDGAButton));
      await _pumpForm(tester, field(enabled: false));
      pick.complete([_file('a.pdf')]);
      await tester.pumpAndSettle();
      expect(fieldKey.currentState!.value, isEmpty);
      expect(changes, isEmpty);
    });

    testWidgets('ignores a pick that finishes after it was removed', (
      tester,
    ) async {
      final changes = <List<SDGAFile<String>>>[];
      final pick = Completer<List<SDGAFile<String>>?>();
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.multiple(
          label: const Text('Attachments'),
          pickFiles: () => pick.future,
          onChanged: changes.add,
        ),
      );
      await tester.tap(find.byType(SDGAButton));
      await _pumpForm(tester, const SizedBox());
      pick.complete([_file('a.pdf')]);
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
    });

    testWidgets('cancelling an upload removes the file', (tester) async {
      final fieldKey = GlobalKey<FormFieldState<List<SDGAFile<String>>>>();
      final cancelled = <SDGAFile<String>>[];
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.multiple(
          key: fieldKey,
          initialValue: const [
            SDGAFile(file: 'u', filename: 'u.pdf', isUploading: true),
          ],
          label: const Text('Attachments'),
          pickFiles: () => null,
          onCancelUpload: cancelled.add,
        ),
      );
      await tester.tap(_button('Cancel'));
      await tester.pump();
      expect(cancelled.single.filename, 'u.pdf');
      expect(fieldKey.currentState!.value, isEmpty);
    });

    testWidgets('single: reupload replaces the failed file', (tester) async {
      final fieldKey = GlobalKey<FormFieldState<List<SDGAFile<String>>>>();
      final changes = <List<SDGAFile<String>>>[];
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.single(
          key: fieldKey,
          initialValue: _failed('id.png'),
          label: const Text('National ID'),
          pickFile: () => _file('id2.png'),
          onChanged: changes.add,
        ),
      );
      await tester.tap(_button('Upload again'));
      await tester.pumpAndSettle();
      expect(fieldKey.currentState!.value!.single.filename, 'id2.png');
      expect(changes.single.single.filename, 'id2.png');
      expect(find.text('id.png'), findsNothing);
      expect(_button('Upload again'), findsNothing);
    });

    testWidgets('multiple: reupload replaces the file in place', (
      tester,
    ) async {
      final fieldKey = GlobalKey<FormFieldState<List<SDGAFile<String>>>>();
      final changes = <List<SDGAFile<String>>>[];
      var picked = <SDGAFile<String>>[_file('b2.pdf')];
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.multiple(
          key: fieldKey,
          initialValue: [_file('a.pdf'), _failed('b.pdf'), _file('c.pdf')],
          label: const Text('Attachments'),
          pickFiles: () => picked,
          onChanged: changes.add,
        ),
      );
      await tester.tap(_button('Upload again'));
      await tester.pumpAndSettle();
      List<String> names() =>
          fieldKey.currentState!.value!.map((f) => f.filename).toList();
      expect(names(), ['a.pdf', 'b2.pdf', 'c.pdf']);
      expect(changes.single.map((f) => f.filename), names());

      // Several picked files all take the failed file's place.
      fieldKey.currentState!.didChange([
        _file('a.pdf'),
        _failed('b.pdf'),
        _file('c.pdf'),
      ]);
      await tester.pump();
      picked = [_file('x.pdf'), _file('y.pdf')];
      await tester.tap(_button('Upload again'));
      await tester.pumpAndSettle();
      expect(names(), ['a.pdf', 'x.pdf', 'y.pdf', 'c.pdf']);
    });

    testWidgets('a cancelled reupload changes nothing', (tester) async {
      final fieldKey = GlobalKey<FormFieldState<List<SDGAFile<String>>>>();
      final changes = <List<SDGAFile<String>>>[];
      final failed = _failed('b.pdf');
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.multiple(
          key: fieldKey,
          initialValue: [failed],
          label: const Text('Attachments'),
          pickFiles: () async => null,
          onChanged: changes.add,
        ),
      );
      await tester.tap(_button('Upload again'));
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
      expect(fieldKey.currentState!.value, [failed]);
    });

    testWidgets('onReuploadFile replaces the built-in reupload', (
      tester,
    ) async {
      final fieldKey = GlobalKey<FormFieldState<List<SDGAFile<String>>>>();
      final reuploaded = <SDGAFile<String>>[];
      var picks = 0;
      final failed = _failed('b.pdf');
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.multiple(
          key: fieldKey,
          initialValue: [failed],
          label: const Text('Attachments'),
          pickFiles: () {
            picks++;
            return null;
          },
          onReuploadFile: reuploaded.add,
        ),
      );
      await tester.tap(_button('Upload again'));
      await tester.pumpAndSettle();
      expect(reuploaded, [failed]);
      expect(picks, 0);
      expect(fieldKey.currentState!.value, [failed]);
    });

    testWidgets('no reupload button without a picker or onReuploadFile', (
      tester,
    ) async {
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.single(
          initialValue: _failed('id.png'),
          label: const Text('National ID'),
        ),
      );
      expect(
        tester
            .widget<SDGAFileInput<String>>(find.byType(SDGAFileInput<String>))
            .onReuploadFile,
        isNull,
      );
      expect(_button('Upload again'), findsNothing);
    });

    testWidgets('reupload revalidates on user interaction', (tester) async {
      String? noFailed(List<SDGAFile<String>>? files) =>
          files!.any((f) => f.errorMessage != null) ? 'Upload failed' : null;
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.multiple(
          initialValue: [_failed('b.pdf')],
          label: const Text('Attachments'),
          pickFiles: () => [_failed('c.pdf')],
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: noFailed,
        ),
      );
      // The failed file's own message shows, but not the validator's yet.
      expect(find.text('Upload failed'), findsOneWidget);
      await tester.tap(_button('Upload again'));
      await tester.pumpAndSettle();
      expect(find.text('Upload failed'), findsNWidgets(2));
    });

    testWidgets('reupload does not open the picker while it is open', (
      tester,
    ) async {
      final fieldKey = GlobalKey<FormFieldState<List<SDGAFile<String>>>>();
      var picks = 0;
      final pick = Completer<List<SDGAFile<String>>?>();
      final failed = _failed('b.pdf');
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.multiple(
          key: fieldKey,
          initialValue: [failed],
          label: const Text('Attachments'),
          pickFiles: () {
            picks++;
            return pick.future;
          },
        ),
      );
      final input = tester.widget<SDGAFileInput<String>>(
        find.byType(SDGAFileInput<String>),
      );
      input.onReuploadFile!(failed);
      input.onReuploadFile!(failed);
      input.onBrowseFile!();
      expect(picks, 1);

      pick.complete([_file('b2.pdf')]);
      await tester.pumpAndSettle();
      expect(fieldKey.currentState!.value!.single.filename, 'b2.pdf');
    });

    testWidgets('ignores a reupload that finishes after a reset', (
      tester,
    ) async {
      final fieldKey = GlobalKey<FormFieldState<List<SDGAFile<String>>>>();
      final changes = <List<SDGAFile<String>>>[];
      final pick = Completer<List<SDGAFile<String>>?>();
      final failed = _failed('b.pdf');
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.multiple(
          key: fieldKey,
          initialValue: [failed],
          label: const Text('Attachments'),
          pickFiles: () => pick.future,
          onChanged: changes.add,
        ),
      );
      await tester.tap(_button('Upload again'));
      fieldKey.currentState!.reset();
      pick.complete([_file('b2.pdf')]);
      await tester.pumpAndSettle();
      expect(fieldKey.currentState!.value, [failed]);
      expect(changes, isEmpty);
    });

    testWidgets('ignores a reupload of a file removed meanwhile', (
      tester,
    ) async {
      final fieldKey = GlobalKey<FormFieldState<List<SDGAFile<String>>>>();
      final pick = Completer<List<SDGAFile<String>>?>();
      final failed = _failed('b.pdf');
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.multiple(
          key: fieldKey,
          initialValue: [_file('a.pdf'), failed],
          label: const Text('Attachments'),
          pickFiles: () => pick.future,
        ),
      );
      await tester.tap(_button('Upload again'));
      fieldKey.currentState!.didChange([_file('a.pdf')]);
      pick.complete([_file('b2.pdf')]);
      await tester.pumpAndSettle();
      expect(fieldKey.currentState!.value!.single.filename, 'a.pdf');
    });

    testWidgets('autovalidates on user interaction', (tester) async {
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.multiple(
          initialValue: [_file('a.pdf')],
          label: const Text('Attachments'),
          pickFiles: () => null,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: _requiredFiles,
        ),
      );
      expect(find.text(_fileError), findsNothing);
      await tester.tap(_button('Delete'));
      await tester.pump();
      expect(find.text(_fileError), findsOneWidget);
    });

    testWidgets('enabled: false disables the input', (tester) async {
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.multiple(
          enabled: false,
          initialValue: [_file('a.pdf')],
          label: const Text('Attachments'),
          pickFiles: () => null,
        ),
      );
      final input = tester.widget<SDGAFileInput<String>>(
        find.byType(SDGAFileInput<String>),
      );
      expect(input.onBrowseFile, isNull);
      expect(input.onRemoveFile, isNull);
      expect(_button('Delete'), findsNothing);
    });

    testWidgets('forceErrorText and errorBuilder', (tester) async {
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.single(
          label: const Text('National ID'),
          forceErrorText: 'From the server',
          errorBuilder: (context, error) => Text('Custom: $error'),
        ),
      );
      expect(find.text('Custom: From the server'), findsOneWidget);
      expect(find.byType(SDGAInputHelper), findsNothing);
    });

    testWidgets('the error is its own semantics node', (tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.single(
          label: const Text('National ID'),
          forceErrorText: _fileError,
        ),
      );
      expect(find.bySemanticsLabel(_fileError), findsOneWidget);
      handle.dispose();
    });

    for (final config in SDGATestConfig.all) {
      testWidgets('renders the error in the input style ($config)', (
        tester,
      ) async {
        await pumpSDGA(
          tester,
          Padding(
            padding: const EdgeInsets.all(16),
            child: SDGAFileInputFormField<String>.multiple(
              label: const Text('Attachments'),
              pickFiles: () => null,
              forceErrorText: _fileError,
            ),
          ),
          brightness: config.brightness,
          textDirection: config.textDirection,
        );
        final colors = colorsOf(tester);
        final helper = tester.widget<SDGAInputHelper>(
          find.byType(SDGAInputHelper),
        );
        expect(helper.error, isTrue);
        expect(
          tester.widget<Text>(find.text(_fileError)).style?.color,
          colors.texts.error,
        );
        // The dashed border turns red.
        final DecoratedBox box = tester.widget<DecoratedBox>(
          find
              .ancestor(
                of: find.text('Attachments'),
                matching: find.byType(DecoratedBox),
              )
              .last,
        );
        final border = (box.decoration as BoxDecoration).border!;
        expect((border as SDGADashedBorder).border.color, colors.borders.error);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
