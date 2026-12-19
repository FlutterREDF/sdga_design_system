import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

SDGAFile<String> _file(String name) => SDGAFile(file: name, filename: name);

/// A file whose upload failed, so it shows the reupload button.
SDGAFile<String> _failed(String name, [SDGAFileReupload? reupload]) => SDGAFile(
  file: name,
  filename: name,
  errorMessage: 'Upload failed',
  reupload: reupload,
);

/// The file input's button with [tooltip].
Finder _button(String tooltip) => find.byWidgetPredicate(
  (widget) => widget is SDGAButton && widget.tooltip == tooltip,
);

Future<void> _pumpForm(WidgetTester tester, Widget child) => pumpSDGA(
  tester,
  SingleChildScrollView(padding: const EdgeInsets.all(16), child: child),
);

typedef _Key = GlobalKey<FormFieldState<List<SDGAFile<String>>>>;

List<String> _names(_Key key) =>
    key.currentState!.value!.map((f) => f.filename).toList();

void main() {
  group('SDGAFileInputFormField.value', () {
    testWidgets('single: follows the parent without onChanged', (tester) async {
      final fieldKey = _Key();
      final changes = <List<SDGAFile<String>>>[];
      Widget field(SDGAFile<String>? value) =>
          SDGAFileInputFormField<String>.single(
            key: fieldKey,
            value: value,
            label: const Text('National ID'),
            pickFile: () => _file('picked.png'),
            onChanged: changes.add,
          );
      final a = _file('a.png');
      await _pumpForm(tester, field(a));
      expect(_names(fieldKey), ['a.png']);
      expect(find.text('a.png'), findsOneWidget);

      final b = _file('b.png');
      await _pumpForm(tester, field(b));
      expect(_names(fieldKey), ['b.png']);
      expect(find.text('b.png'), findsOneWidget);

      await _pumpForm(tester, field(null));
      expect(fieldKey.currentState!.value, isEmpty);
      expect(find.text('Browse Files'), findsOneWidget);
      expect(changes, isEmpty);
      expect(fieldKey.currentState!.hasInteractedByUser, isFalse);
    });

    testWidgets('multiple: keeps user changes until the value changes', (
      tester,
    ) async {
      final fieldKey = _Key();
      final changes = <List<SDGAFile<String>>>[];
      final a = _file('a.pdf');
      final b = _file('b.pdf');
      Widget field(List<SDGAFile<String>>? value) =>
          SDGAFileInputFormField<String>.multiple(
            key: fieldKey,
            value: value,
            label: const Text('Attachments'),
            pickFiles: () => [_file('picked.pdf')],
            onChanged: changes.add,
          );
      await _pumpForm(tester, field([a]));
      await tester.tap(find.text('Browse Files'));
      await tester.pumpAndSettle();
      expect(_names(fieldKey), ['a.pdf', 'picked.pdf']);
      expect(changes, hasLength(1));

      // The same files in a new list are not a change.
      await _pumpForm(tester, field([a]));
      expect(_names(fieldKey), ['a.pdf', 'picked.pdf']);

      await _pumpForm(tester, field([a, b]));
      expect(_names(fieldKey), ['a.pdf', 'b.pdf']);
      expect(changes, hasLength(1));

      // reset() returns to the current value.
      await tester.tap(_button('Delete').first);
      await tester.pump();
      expect(_names(fieldKey), ['b.pdf']);
      fieldKey.currentState!.reset();
      await tester.pump();
      expect(_names(fieldKey), ['a.pdf', 'b.pdf']);
    });

    testWidgets('a list changed in place and passed again is a change', (
      tester,
    ) async {
      final fieldKey = _Key();
      final files = <SDGAFile<String>>[_file('a.pdf')];
      Widget field() => SDGAFileInputFormField<String>.multiple(
        key: fieldKey,
        value: files,
        label: const Text('Attachments'),
      );
      await _pumpForm(tester, field());
      files.add(_file('b.pdf'));
      await _pumpForm(tester, field());
      expect(_names(fieldKey), ['a.pdf', 'b.pdf']);
    });

    testWidgets('a value change does not validate on user interaction', (
      tester,
    ) async {
      Widget field(List<SDGAFile<String>>? value) =>
          SDGAFileInputFormField<String>.multiple(
            value: value,
            label: const Text('Attachments'),
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (files) => files!.isEmpty ? 'Required' : null,
          );
      await _pumpForm(tester, field([_file('a.pdf')]));
      await _pumpForm(tester, field(const []));
      expect(find.text('Required'), findsNothing);
    });

    testWidgets('asserts when given both value and initialValue', (
      tester,
    ) async {
      expect(
        () => SDGAFileInputFormField<String>.single(
          value: _file('a.png'),
          initialValue: _file('b.png'),
          label: const Text('National ID'),
        ),
        throwsAssertionError,
      );
      expect(
        () => SDGAFileInputFormField<String>.multiple(
          value: const [],
          initialValue: const [],
          label: const Text('Attachments'),
        ),
        throwsAssertionError,
      );
    });

    testWidgets('a pick in flight applies to the new value', (tester) async {
      final fieldKey = _Key();
      final changes = <List<SDGAFile<String>>>[];
      final pick = Completer<List<SDGAFile<String>>?>();
      Widget field(List<SDGAFile<String>> value) =>
          SDGAFileInputFormField<String>.multiple(
            key: fieldKey,
            value: value,
            label: const Text('Attachments'),
            pickFiles: () => pick.future,
            onChanged: changes.add,
          );
      await _pumpForm(tester, field(const []));
      await tester.tap(find.text('Browse Files'));
      // The draft is restored while the picker is open.
      await _pumpForm(tester, field([_file('draft.pdf')]));
      pick.complete([_file('picked.pdf')]);
      await tester.pumpAndSettle();
      expect(_names(fieldKey), ['draft.pdf', 'picked.pdf']);
      expect(changes.single.map((f) => f.filename), [
        'draft.pdf',
        'picked.pdf',
      ]);
    });

    testWidgets('reset during a pick returns to the value', (tester) async {
      final fieldKey = _Key();
      final changes = <List<SDGAFile<String>>>[];
      final pick = Completer<List<SDGAFile<String>>?>();
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.multiple(
          key: fieldKey,
          value: [_file('draft.pdf')],
          label: const Text('Attachments'),
          pickFiles: () => pick.future,
          onChanged: changes.add,
        ),
      );
      await tester.tap(find.text('Browse Files'));
      fieldKey.currentState!.reset();
      pick.complete([_file('picked.pdf')]);
      await tester.pumpAndSettle();
      expect(_names(fieldKey), ['draft.pdf']);
      expect(changes, isEmpty);
    });

    testWidgets('a reupload whose file left the value is ignored', (
      tester,
    ) async {
      final fieldKey = _Key();
      final changes = <List<SDGAFile<String>>>[];
      final pick = Completer<List<SDGAFile<String>>?>();
      Widget field(List<SDGAFile<String>> value) =>
          SDGAFileInputFormField<String>.multiple(
            key: fieldKey,
            value: value,
            label: const Text('Attachments'),
            pickFiles: () => pick.future,
            onChanged: changes.add,
          );
      await _pumpForm(tester, field([_failed('b.pdf')]));
      await tester.tap(_button('Upload again'));
      await _pumpForm(tester, field([_file('c.pdf')]));
      pick.complete([_file('b2.pdf')]);
      await tester.pumpAndSettle();
      expect(_names(fieldKey), ['c.pdf']);
      expect(changes, isEmpty);
    });
  });

  group('SDGAFileReupload', () {
    testWidgets('pick opens the picker even with onReuploadFile', (
      tester,
    ) async {
      final fieldKey = _Key();
      final reuploaded = <SDGAFile<String>>[];
      final changes = <List<SDGAFile<String>>>[];
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.multiple(
          key: fieldKey,
          initialValue: [
            _file('a.pdf'),
            _failed('big.pdf', SDGAFileReupload.pick),
          ],
          label: const Text('Attachments'),
          pickFiles: () => [_file('small.pdf')],
          onReuploadFile: reuploaded.add,
          onChanged: changes.add,
        ),
      );
      await tester.tap(_button('Upload again'));
      await tester.pumpAndSettle();
      expect(reuploaded, isEmpty);
      expect(_names(fieldKey), ['a.pdf', 'small.pdf']);
      expect(changes, hasLength(1));
    });

    testWidgets('retry calls onReuploadFile, not the picker', (tester) async {
      final fieldKey = _Key();
      final reuploaded = <SDGAFile<String>>[];
      var picks = 0;
      final failed = _failed('a.pdf', SDGAFileReupload.retry);
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.single(
          key: fieldKey,
          initialValue: failed,
          label: const Text('National ID'),
          pickFile: () {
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

    testWidgets('each file of a list does what its mode asks', (tester) async {
      final reuploaded = <SDGAFile<String>>[];
      var picks = 0;
      final retry = _failed('retry.pdf', SDGAFileReupload.retry);
      final none = _failed('none.pdf');
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.multiple(
          initialValue: [
            retry,
            _failed('pick.pdf', SDGAFileReupload.pick),
            none,
          ],
          label: const Text('Attachments'),
          pickFiles: () {
            picks++;
            return null;
          },
          onReuploadFile: reuploaded.add,
        ),
      );
      final buttons = _button('Upload again');
      expect(buttons, findsNWidgets(3));
      await tester.tap(buttons.at(0));
      await tester.pumpAndSettle();
      await tester.tap(buttons.at(1));
      await tester.pumpAndSettle();
      await tester.tap(buttons.at(2));
      await tester.pumpAndSettle();
      // A file without a mode keeps the 1.5.0 behaviour: onReuploadFile.
      expect(reuploaded, [retry, none]);
      expect(picks, 1);
    });

    testWidgets('retry without onReuploadFile shows no reupload button', (
      tester,
    ) async {
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.multiple(
          initialValue: [_failed('a.pdf', SDGAFileReupload.retry)],
          label: const Text('Attachments'),
          pickFiles: () => null,
        ),
      );
      expect(_button('Upload again'), findsNothing);
      expect(_button('Delete'), findsOneWidget);
    });

    testWidgets('pick without a picker shows no reupload button', (
      tester,
    ) async {
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.multiple(
          initialValue: [_failed('a.pdf', SDGAFileReupload.pick)],
          label: const Text('Attachments'),
          onReuploadFile: (_) {},
        ),
      );
      expect(_button('Upload again'), findsNothing);
      expect(_button('Delete'), findsOneWidget);
    });

    testWidgets('no reupload button when disabled', (tester) async {
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.multiple(
          enabled: false,
          initialValue: [
            _failed('a.pdf', SDGAFileReupload.pick),
            _failed('b.pdf', SDGAFileReupload.retry),
          ],
          label: const Text('Attachments'),
          pickFiles: () => null,
          onReuploadFile: (_) {},
        ),
      );
      expect(_button('Upload again'), findsNothing);
    });

    testWidgets('the mode of an advanced file comes from its state', (
      tester,
    ) async {
      final fieldKey = _Key();
      final reuploaded = <SDGAFile<String>>[];
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.single(
          key: fieldKey,
          initialValue: SDGAFile.advanced(
            file: 'a',
            filename: 'a.pdf',
            getFileState: (_) => const SDGAFileState(
              errorMessage: 'Wrong type',
              reupload: SDGAFileReupload.pick,
            ),
          ),
          label: const Text('National ID'),
          pickFile: () => _file('b.pdf'),
          onReuploadFile: reuploaded.add,
        ),
      );
      await tester.tap(_button('Upload again'));
      await tester.pumpAndSettle();
      expect(reuploaded, isEmpty);
      expect(_names(fieldKey), ['b.pdf']);
    });

    testWidgets('a second tap does not open the picker again', (tester) async {
      final fieldKey = _Key();
      final pick = Completer<SDGAFile<String>?>();
      var picks = 0;
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.single(
          key: fieldKey,
          initialValue: _failed('a.pdf', SDGAFileReupload.pick),
          label: const Text('National ID'),
          pickFile: () {
            picks++;
            return pick.future;
          },
          onReuploadFile: (_) {},
        ),
      );
      await tester.tap(_button('Upload again'));
      await tester.pump();
      await tester.tap(_button('Upload again'));
      await tester.pump();
      expect(picks, 1);
      pick.complete(_file('b.pdf'));
      await tester.pumpAndSettle();
      expect(_names(fieldKey), ['b.pdf']);
    });

    testWidgets('reset during a reupload pick ignores the picked file', (
      tester,
    ) async {
      final fieldKey = _Key();
      final pick = Completer<SDGAFile<String>?>();
      final failed = _failed('a.pdf', SDGAFileReupload.pick);
      await _pumpForm(
        tester,
        SDGAFileInputFormField<String>.single(
          key: fieldKey,
          initialValue: failed,
          label: const Text('National ID'),
          pickFile: () => pick.future,
        ),
      );
      await tester.tap(_button('Upload again'));
      fieldKey.currentState!.reset();
      pick.complete(_file('b.pdf'));
      await tester.pumpAndSettle();
      expect(fieldKey.currentState!.value, [failed]);
    });

    testWidgets('a plain SDGAFileInput calls onReuploadFile for every mode', (
      tester,
    ) async {
      final reuploaded = <SDGAFile<String>>[];
      final pick = _failed('pick.pdf', SDGAFileReupload.pick);
      final retry = _failed('retry.pdf', SDGAFileReupload.retry);
      await _pumpForm(
        tester,
        SDGAFileInput<String>.multiple(
          label: const Text('Attachments'),
          files: [pick, retry],
          onReuploadFile: reuploaded.add,
        ),
      );
      await tester.tap(_button('Upload again').at(0));
      await tester.tap(_button('Upload again').at(1));
      expect(reuploaded, [pick, retry]);
    });
  });
}
