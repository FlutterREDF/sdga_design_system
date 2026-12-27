import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import '../../helpers/helpers.dart';

void _noop1(SDGAFile<String> _) {}

Widget _single(SDGAFile<String> file, {bool removable = true}) =>
    SDGAFileInput<String>.single(
      label: const Text('Upload files'),
      file: file,
      onRemoveFile: removable ? _noop1 : null,
    );

SDGAProgressBar _bar(WidgetTester tester) =>
    tester.widget<SDGAProgressBar>(find.byType(SDGAProgressBar));

SemanticsNode _closeButton(WidgetTester tester) =>
    tester.getSemantics(find.byType(SDGAButton));

void main() {
  group('upload progress', () {
    testWidgets('isUploading without a progress shows the spinner only', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _single(
          const SDGAFile(file: 'a', filename: 'a.pdf', isUploading: true),
        ),
      );
      expect(find.byType(SDGASpinner), findsOneWidget);
      expect(find.byType(SDGAProgressBar), findsNothing);
      expect(find.textContaining('%'), findsNothing);
    });

    testWidgets('a progress shows the bar and percentage, and updates', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _single(
          const SDGAFile(
            file: 'a',
            filename: 'a.pdf',
            isUploading: true,
            uploadProgress: 0.25,
          ),
        ),
      );
      expect(find.byType(SDGASpinner), findsOneWidget);
      expect(_bar(tester).value, 0.25);
      expect(_bar(tester).success, isFalse);
      expect(_bar(tester).error, isFalse);
      expect(find.text('25%'), findsOneWidget);

      await pumpSDGA(
        tester,
        _single(
          const SDGAFile(
            file: 'a',
            filename: 'a.pdf',
            isUploading: true,
            uploadProgress: 0.6,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(_bar(tester).value, 0.6);
      expect(find.text('60%'), findsOneWidget);
      expect(find.text('25%'), findsNothing);
    });

    testWidgets('the progress is clamped', (tester) async {
      await pumpSDGA(
        tester,
        _single(
          const SDGAFile(
            file: 'a',
            filename: 'a.pdf',
            isUploading: true,
            uploadProgress: 1.5,
          ),
        ),
      );
      expect(_bar(tester).value, 1.0);
      expect(find.text('100%'), findsOneWidget);
    });

    testWidgets('the bar starts where the file name starts', (tester) async {
      for (final dir in TextDirection.values) {
        await pumpSDGA(
          tester,
          _single(
            const SDGAFile(
              file: 'a',
              filename: 'a.pdf',
              isUploading: true,
              uploadProgress: 0.5,
            ),
          ),
          textDirection: dir,
        );
        final Rect name = tester.getRect(find.text('a.pdf'));
        final Rect bar = tester.getRect(find.byType(SDGAProgressBar));
        final Rect percent = tester.getRect(find.text('50%'));
        if (dir == TextDirection.ltr) {
          expect(bar.left, name.left);
          expect(percent.left, greaterThan(bar.right));
        } else {
          expect(bar.right, name.right);
          expect(percent.right, lessThan(bar.left));
        }
        expect(bar.top, greaterThan(name.bottom));
      }
    });

    testWidgets('a finished upload with a progress shows a success bar', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _single(
          const SDGAFile(file: 'a', filename: 'a.pdf', uploadProgress: 1),
        ),
      );
      expect(find.byType(SDGASpinner), findsNothing);
      expect(_bar(tester).success, isTrue);
      expect(find.textContaining('%'), findsNothing);
      final icon = tester.widget<SDGAFeedbackIcon>(
        find.byType(SDGAFeedbackIcon),
      );
      expect(icon.type, SDGAFeedbackIconType.success);
    });

    testWidgets('a failed upload with a progress shows an error bar', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _single(
          const SDGAFile(
            file: 'a',
            filename: 'a.pdf',
            uploadProgress: 0.4,
            errorMessage: 'Connection lost',
          ),
        ),
      );
      expect(_bar(tester).error, isTrue);
      expect(_bar(tester).value, 0.4);
      expect(find.text('Connection lost'), findsOneWidget);
      expect(find.textContaining('%'), findsNothing);
      // Bar above the error message.
      expect(
        tester.getRect(find.byType(SDGAProgressBar)).bottom,
        lessThan(tester.getRect(find.text('Connection lost')).top),
      );
    });

    testWidgets('SDGAFile.advanced passes the progress through its state', (
      tester,
    ) async {
      await pumpSDGA(
        tester,
        _single(
          SDGAFile.advanced(
            file: 'a',
            filename: 'a.pdf',
            getFileState: (_) =>
                const SDGAFileState(isUploading: true, uploadProgress: 0.3),
          ),
        ),
      );
      expect(_bar(tester).value, 0.3);
      expect(find.text('30%'), findsOneWidget);
    });

    testWidgets('files without a progress look as before', (tester) async {
      await pumpSDGA(
        tester,
        SDGAFileInput<String>.multiple(
          label: const Text('Upload'),
          onBrowseFile: () {},
          onRemoveFile: _noop1,
          files: const [
            SDGAFile(file: 'a', filename: 'done.pdf'),
            SDGAFile(file: 'b', filename: 'up.pdf', isUploading: true),
            SDGAFile(file: 'c', filename: 'err.pdf', errorMessage: 'Too big'),
          ],
        ),
      );
      expect(find.byType(SDGAProgressBar), findsNothing);
      // Figma's _File: 36px rows, 72px with an error message.
      double cardHeight(String name) => tester
          .getSize(
            find
                .ancestor(
                  of: find.text(name),
                  matching: find.byType(DecoratedBox),
                )
                .first,
          )
          .height;
      expect(cardHeight('done.pdf'), 36);
      expect(cardHeight('up.pdf'), 36);
    });
  });

  group('themes and layout', () {
    for (final config in SDGATestConfig.all) {
      testWidgets('renders all states ($config)', (tester) async {
        await pumpSDGA(
          tester,
          SDGAFileInput<String>.multiple(
            label: const Text('Upload'),
            onBrowseFile: () {},
            onRemoveFile: _noop1,
            files: const [
              SDGAFile(
                file: 'a',
                filename: 'a.pdf',
                isUploading: true,
                uploadProgress: 0.5,
              ),
              SDGAFile(file: 'b', filename: 'b.pdf', uploadProgress: 1),
              SDGAFile(
                file: 'c',
                filename: 'c.pdf',
                uploadProgress: 0.2,
                errorMessage: 'Failed',
              ),
            ],
          ),
          brightness: config.brightness,
          textDirection: config.textDirection,
        );
        expect(tester.takeException(), isNull);
        expect(find.byType(SDGAProgressBar), findsNWidgets(3));
      });
    }

    testWidgets('2x text on a phone does not overflow', (tester) async {
      await pumpSDGA(
        tester,
        // Single inputs: the multiple input's drop zone has its own
        // (button) behavior at 2x, out of this test's scope.
        SingleChildScrollView(
          child: Column(
            children: [
              _single(
                const SDGAFile(
                  file: 'a',
                  filename: 'a-really-long-file-name-for-testing.pdf',
                  isUploading: true,
                  uploadProgress: 1,
                ),
              ),
              _single(
                const SDGAFile(
                  file: 'c',
                  filename: 'c.pdf',
                  uploadProgress: 0.2,
                  errorMessage: 'The connection was lost while uploading',
                ),
              ),
            ],
          ),
        ),
        surfaceSize: const Size(390, 844),
        mediaQuery: (m) => m.copyWith(textScaler: const TextScaler.linear(2)),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('100%'), findsOneWidget);
    });

    testWidgets('works under IntrinsicHeight', (tester) async {
      await pumpSDGA(
        tester,
        CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: IntrinsicHeight(
                child: _single(
                  const SDGAFile(
                    file: 'a',
                    filename: 'a.pdf',
                    isUploading: true,
                    uploadProgress: 0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('semantics', () {
    testWidgets('the bar announces the file name and percentage', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        _single(
          const SDGAFile(
            file: 'a',
            filename: 'a.pdf',
            isUploading: true,
            uploadProgress: 0.42,
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(LinearProgressIndicator)),
        matchesSemantics(label: 'a.pdf', value: '42'),
      );
      // The visible percentage isn't read a second time.
      expect(find.bySemanticsLabel('42%'), findsNothing);
      handle.dispose();
    });

    testWidgets('the remove button is labeled, and says cancel while '
        'uploading', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        _single(
          const SDGAFile(
            file: 'a',
            filename: 'a.pdf',
            isUploading: true,
            uploadProgress: 0.5,
          ),
        ),
      );
      expect(_closeButton(tester), containsSemantics(tooltip: 'Cancel'));

      await pumpSDGA(
        tester,
        _single(const SDGAFile(file: 'a', filename: 'a.pdf')),
      );
      expect(_closeButton(tester), containsSemantics(tooltip: 'Delete'));
      handle.dispose();
    });

    testWidgets('custom and localized button labels', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSDGA(
        tester,
        SDGAFileInput<String>.multiple(
          label: const Text('Upload'),
          onBrowseFile: () {},
          onRemoveFile: _noop1,
          onReuploadFile: _noop1,
          removeButtonTooltip: 'Remove file',
          cancelUploadButtonTooltip: 'Stop upload',
          reuploadButtonTooltip: 'Try again',
          files: const [
            SDGAFile(file: 'a', filename: 'a.pdf'),
            SDGAFile(file: 'b', filename: 'b.pdf', isUploading: true),
            SDGAFile(file: 'c', filename: 'c.pdf', errorMessage: 'Failed'),
          ],
        ),
      );
      final tooltips = [
        for (final node in allSemanticsNodes(tester)) node.tooltip,
      ];
      expect(
        tooltips,
        containsAll(['Remove file', 'Stop upload', 'Try again']),
      );

      await pumpSDGA(
        tester,
        _single(const SDGAFile(file: 'a', filename: 'a.pdf')),
        textDirection: TextDirection.rtl,
      );
      expect(_closeButton(tester), containsSemantics(tooltip: 'حذف'));
      handle.dispose();
    });

    testWidgets('the reupload button defaults to a localized label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final (locale, label) in [
        (const Locale('en'), 'Upload again'),
        (const Locale('ar'), 'إعادة الرفع'),
      ]) {
        await pumpSDGA(
          tester,
          SDGAFileInput<String>.multiple(
            label: const Text('Upload'),
            onBrowseFile: () {},
            onRemoveFile: _noop1,
            onReuploadFile: _noop1,
            files: const [
              SDGAFile(file: 'c', filename: 'c.pdf', errorMessage: 'Failed'),
            ],
          ),
          locale: locale,
        );
        final tooltips = [
          for (final node in allSemanticsNodes(tester)) node.tooltip,
        ];
        expect(tooltips, contains(label));
      }
      handle.dispose();
    });

    testWidgets('remove still calls onRemoveFile while uploading', (
      tester,
    ) async {
      SDGAFile<String>? removed;
      await pumpSDGA(
        tester,
        SDGAFileInput<String>.single(
          label: const Text('Upload'),
          file: const SDGAFile(
            file: 'a',
            filename: 'a.pdf',
            isUploading: true,
            uploadProgress: 0.5,
          ),
          onRemoveFile: (f) => removed = f,
        ),
      );
      await tester.tap(find.byType(SDGAButton));
      expect(removed?.filename, 'a.pdf');
    });

    testWidgets('a retried upload with an old error shows cancel, not '
        'reupload', (tester) async {
      final handle = tester.ensureSemantics();
      final canceled = <String>[];
      final reuploaded = <String>[];
      await pumpSDGA(
        tester,
        SDGAFileInput<String>.single(
          label: const Text('Upload'),
          file: const SDGAFile(
            file: 'a',
            filename: 'a.pdf',
            errorMessage: 'Failed',
            isUploading: true,
            uploadProgress: 0.5,
          ),
          onRemoveFile: _noop1,
          onCancelUpload: (f) => canceled.add(f.filename),
          onReuploadFile: (f) => reuploaded.add(f.filename),
        ),
      );
      expect(_closeButton(tester), containsSemantics(tooltip: 'Cancel'));
      await tester.tap(find.byType(SDGAButton));
      expect(canceled, ['a.pdf']);
      expect(reuploaded, isEmpty);
      // The bar is neutral while uploading, not red.
      expect(_bar(tester).error, isFalse);
      expect(_bar(tester).success, isFalse);
      handle.dispose();
    });
  });

  group('onCancelUpload', () {
    const uploading = SDGAFile(
      file: 'a',
      filename: 'a.pdf',
      isUploading: true,
      uploadProgress: 0.5,
    );
    const done = SDGAFile(file: 'b', filename: 'b.pdf');

    for (final multiple in [false, true]) {
      final String type = multiple ? 'multiple' : 'single';
      // The multiple input's browse button comes first.
      final Finder x = find.byType(SDGAButton).at(multiple ? 1 : 0);
      final int browseButtons = multiple ? 1 : 0;

      Widget input(
        SDGAFile<String> file, {
        void Function(SDGAFile<String>)? onRemoveFile,
        void Function(SDGAFile<String>)? onCancelUpload,
      }) => multiple
          ? SDGAFileInput<String>.multiple(
              label: const Text('Upload'),
              files: [file],
              onRemoveFile: onRemoveFile,
              onCancelUpload: onCancelUpload,
            )
          : SDGAFileInput<String>.single(
              label: const Text('Upload'),
              file: file,
              onRemoveFile: onRemoveFile,
              onCancelUpload: onCancelUpload,
            );

      testWidgets('the X calls onCancelUpload while uploading, onRemoveFile '
          'after ($type)', (tester) async {
        final handle = tester.ensureSemantics();
        final removed = <String>[];
        final canceled = <String>[];
        await pumpSDGA(
          tester,
          input(
            uploading,
            onRemoveFile: (f) => removed.add(f.filename),
            onCancelUpload: (f) => canceled.add(f.filename),
          ),
        );
        expect(tester.getSemantics(x), containsSemantics(tooltip: 'Cancel'));
        await tester.tap(x);
        expect(canceled, ['a.pdf']);
        expect(removed, isEmpty);

        await pumpSDGA(
          tester,
          input(
            done,
            onRemoveFile: (f) => removed.add(f.filename),
            onCancelUpload: (f) => canceled.add(f.filename),
          ),
        );
        expect(tester.getSemantics(x), containsSemantics(tooltip: 'Delete'));
        await tester.tap(x);
        expect(removed, ['b.pdf']);
        expect(canceled, ['a.pdf']);
        handle.dispose();
      });

      testWidgets('without onCancelUpload, the X calls onRemoveFile while '
          'uploading ($type)', (tester) async {
        final handle = tester.ensureSemantics();
        final removed = <String>[];
        await pumpSDGA(
          tester,
          input(uploading, onRemoveFile: (f) => removed.add(f.filename)),
        );
        expect(tester.getSemantics(x), containsSemantics(tooltip: 'Cancel'));
        await tester.tap(x);
        expect(removed, ['a.pdf']);
        handle.dispose();
      });

      testWidgets('onCancelUpload alone shows the X only while uploading '
          '($type)', (tester) async {
        final canceled = <String>[];
        await pumpSDGA(
          tester,
          input(uploading, onCancelUpload: (f) => canceled.add(f.filename)),
        );
        await tester.tap(x);
        expect(canceled, ['a.pdf']);

        await pumpSDGA(
          tester,
          input(done, onCancelUpload: (f) => canceled.add(f.filename)),
        );
        expect(find.byType(SDGAButton), findsNWidgets(browseButtons));

        // canDelete: false hides it, like the remove button.
        await pumpSDGA(
          tester,
          input(
            const SDGAFile(
              file: 'a',
              filename: 'a.pdf',
              isUploading: true,
              canDelete: false,
            ),
            onCancelUpload: (f) => canceled.add(f.filename),
          ),
        );
        expect(find.byType(SDGAButton), findsNWidgets(browseButtons));
      });
    }
  });

  for (final brightness in Brightness.values) {
    testWidgets('the error of a file is readable on its row '
        '(${brightness.name})', (tester) async {
      await pumpSDGA(
        tester,
        SDGAFileInput.multiple(
          label: const Text('Files'),
          files: const [
            SDGAFile(file: 'c', filename: 'c.pdf', errorMessage: 'Failed'),
          ],
          onBrowseFile: () {},
        ),
        brightness: brightness,
      );
      final row = tester
          .widgetList<DecoratedBox>(
            find.ancestor(
              of: find.text('Failed'),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((box) => (box.decoration as BoxDecoration).color)
          .nonNulls
          .first;
      final text = tester.widget<Text>(find.text('Failed')).style!.color!;
      final double a = row.computeLuminance() + 0.05;
      final double b = text.computeLuminance() + 0.05;
      expect(a > b ? a / b : b / a, greaterThanOrEqualTo(4.5));
    });
  }
}
