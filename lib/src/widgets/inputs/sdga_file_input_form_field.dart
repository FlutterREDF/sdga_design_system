import 'dart:async';

// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// A [FormField] that contains a [SDGAFileInput].
///
/// This is a convenience widget that wraps a [SDGAFileInput] in a
/// [FormField], so a file upload joins the validation of a [Form]. Its value
/// is the list of files in the input: empty or one file for
/// [SDGAFileInputFormField.single].
///
/// Unlike [SDGAFileInput], the form field keeps the files itself:
///
/// * the browse button calls [SDGAFileInputFormField.single]'s `pickFile`
///   or [SDGAFileInputFormField.multiple]'s `pickFiles`, which open the
///   app's file picker and return the picked files (or null when the user
///   cancels). A single input replaces its file, a multiple input adds the
///   files after the ones it has.
/// * the reupload ("Upload again") button of a file that failed (see
///   [SDGAFile.showReuploadButton]) opens the same picker, and the picked
///   files replace that file in place. See [onReuploadFile].
/// * the remove button (and the cancel button of an uploading file) removes
///   the file, then calls [onRemoveFile] (or [onCancelUpload]).
///
/// [onChanged] is called with the new list after any of these. To change the files
/// in other ways, call [FormFieldState.didChange] through a
/// `GlobalKey<FormFieldState<List<SDGAFile<T>>>>`. To show an upload's
/// progress or error on a file, use [SDGAFile.advanced], whose state can
/// change without replacing the file.
///
/// The [validator] sees the files, so it can require a file, limit how many
/// there are or check their size or type through [SDGAFile.file]. Its error
/// is shown below the input with the error style of
/// [SDGAInputDecoration.errorText] (see [SDGAFileInput.errorText]). To show
/// a custom widget instead, provide [errorBuilder].
///
/// ```dart
/// SDGAFileInputFormField<Uint8List>.multiple(
///   label: const Text('Attachments'),
///   helperText: const Text('Up to 3 files, 5 MB each'),
///   pickFiles: () async {
///     // Open the app's file picker and return the picked files.
///     return null;
///   },
///   validator: (List<SDGAFile<Uint8List>>? files) {
///     if (files == null || files.isEmpty) return 'Please attach a file';
///     if (files.length > 3) return 'Attach up to 3 files';
///     if (files.any((f) => f.file.lengthInBytes > 5 * 1024 * 1024)) {
///       return 'Each file must be 5 MB or smaller';
///     }
///     return null;
///   },
///   onSaved: (List<SDGAFile<Uint8List>>? files) {},
/// )
/// ```
///
/// A [Form] ancestor is not required. The [Form] allows one to save, reset,
/// or validate multiple fields at once. To use without a [Form], pass a
/// `GlobalKey<FormFieldState<List<SDGAFile<T>>>>` to the constructor and use
/// [GlobalKey.currentState] to save or reset the form field.
///
/// When [enabled] is false, the input is disabled (the browse and remove
/// buttons are not shown or do nothing) and the form field is not
/// autovalidated (see [FormField.enabled]).
///
/// While the app's picker is open, the browse and reupload buttons do not
/// open it again. Files picked after the form field was disabled, reset or removed
/// are ignored.
///
/// For a documentation about the various parameters, see [SDGAFileInput].
class SDGAFileInputFormField<T> extends FormField<List<SDGAFile<T>>> {
  /// Creates a [FormField] that contains a [SDGAFileInput.single].
  ///
  /// The browse button calls [pickFile], and the picked file replaces the
  /// current one. The input is disabled when [pickFile] is null.
  SDGAFileInputFormField.single({
    super.key,
    SDGAFile<T>? initialValue,
    required Widget label,
    Widget? helperText,
    String? browseText,
    FutureOr<SDGAFile<T>?> Function()? pickFile,
    this.onChanged,
    this.onFilePressed,
    this.onRemoveFile,
    this.onCancelUpload,
    this.onReuploadFile,
    this.fileWrapperBuilder,
    this.removeButtonTooltip,
    this.cancelUploadButtonTooltip,
    this.reuploadButtonTooltip,
    super.onSaved,
    super.validator,
    super.errorBuilder,
    super.forceErrorText,
    super.enabled,
    AutovalidateMode? autovalidateMode,
    super.restorationId,
  }) : _multiple = false,
       _label = label,
       _icon = null,
       _helperText = helperText,
       _browseText = browseText,
       _pick = pickFile == null
           ? null
           : (() async {
               final SDGAFile<T>? file = await pickFile();
               return file == null ? null : <SDGAFile<T>>[file];
             }),
       super(
         initialValue: List<SDGAFile<T>>.unmodifiable(<SDGAFile<T>>[
           ?initialValue,
         ]),
         autovalidateMode: autovalidateMode ?? AutovalidateMode.disabled,
         builder: (FormFieldState<List<SDGAFile<T>>> field) =>
             (field as _SDGAFileInputFormFieldState<T>)._buildInput(),
       );

  /// Creates a [FormField] that contains a [SDGAFileInput.multiple].
  ///
  /// The browse button calls [pickFiles], and the picked files are added
  /// after the current ones. The input is disabled when [pickFiles] is null.
  SDGAFileInputFormField.multiple({
    super.key,
    List<SDGAFile<T>>? initialValue,
    required Widget label,
    Widget? icon,
    Widget? helperText,
    String? browseText,
    FutureOr<List<SDGAFile<T>>?> Function()? pickFiles,
    this.onChanged,
    this.onFilePressed,
    this.onRemoveFile,
    this.onCancelUpload,
    this.onReuploadFile,
    this.fileWrapperBuilder,
    this.removeButtonTooltip,
    this.cancelUploadButtonTooltip,
    this.reuploadButtonTooltip,
    super.onSaved,
    super.validator,
    super.errorBuilder,
    super.forceErrorText,
    super.enabled,
    AutovalidateMode? autovalidateMode,
    super.restorationId,
  }) : _multiple = true,
       _label = label,
       _icon = icon,
       _helperText = helperText,
       _browseText = browseText,
       _pick = pickFiles,
       super(
         initialValue: List<SDGAFile<T>>.unmodifiable(
           initialValue ?? <SDGAFile<T>>[],
         ),
         autovalidateMode: autovalidateMode ?? AutovalidateMode.disabled,
         builder: (FormFieldState<List<SDGAFile<T>>> field) =>
             (field as _SDGAFileInputFormFieldState<T>)._buildInput(),
       );

  final bool _multiple;
  final Widget _label;
  final Widget? _icon;
  final Widget? _helperText;
  final String? _browseText;
  final FutureOr<List<SDGAFile<T>>?> Function()? _pick;

  /// Called with the new files after the user adds or removes a file.
  final ValueChanged<List<SDGAFile<T>>>? onChanged;

  /// See [SDGAFileInput.onFilePressed].
  final void Function(SDGAFile<T> file)? onFilePressed;

  /// Called after the user removes a file from the form field with its
  /// remove button, for example to delete an uploaded file from the server.
  ///
  /// See [SDGAFileInput.onRemoveFile].
  final void Function(SDGAFile<T> file)? onRemoveFile;

  /// Called after the user removes an uploading file from the form field
  /// with its cancel button, so the app can stop the upload. When it is
  /// null, [onRemoveFile] is called instead.
  ///
  /// See [SDGAFileInput.onCancelUpload].
  final void Function(SDGAFile<T> file)? onCancelUpload;

  /// Called when the user taps the reupload ("Upload again") button of a
  /// file, instead of the form field picking a new file.
  ///
  /// When it is null and the form field has `pickFile` (or `pickFiles`), the
  /// reupload button opens that picker and the picked file replaces the
  /// failed one at the same position: [SDGAFileInputFormField.single]
  /// replaces its file, and [SDGAFileInputFormField.multiple] puts all the
  /// picked files where the failed one was. [onChanged] is then called with
  /// the new list, as for the browse button, so an app that uploads files
  /// as they are picked starts the upload the same way. A cancelled pick
  /// (null or empty) keeps the failed file.
  ///
  /// When it is not null, the form field does not open the picker or change
  /// its files: this callback gets the failed file, for example to retry
  /// the same file's upload, and can change the files with
  /// [FormFieldState.didChange].
  ///
  /// The reupload button shows only when one of the two is available. See
  /// [SDGAFileInput.onReuploadFile].
  final void Function(SDGAFile<T> file)? onReuploadFile;

  /// See [SDGAFileInput.fileWrapperBuilder].
  final Widget Function(
    BuildContext context,
    SDGAFile<T> file,
    WidgetBuilder builder,
  )?
  fileWrapperBuilder;

  /// See [SDGAFileInput.removeButtonTooltip].
  final String? removeButtonTooltip;

  /// See [SDGAFileInput.cancelUploadButtonTooltip].
  final String? cancelUploadButtonTooltip;

  /// See [SDGAFileInput.reuploadButtonTooltip].
  final String? reuploadButtonTooltip;

  @override
  FormFieldState<List<SDGAFile<T>>> createState() =>
      _SDGAFileInputFormFieldState<T>();
}

class _SDGAFileInputFormFieldState<T>
    extends FormFieldState<List<SDGAFile<T>>> {
  SDGAFileInputFormField<T> get _field =>
      super.widget as SDGAFileInputFormField<T>;

  List<SDGAFile<T>> get _files => value ?? <SDGAFile<T>>[];

  void _change(List<SDGAFile<T>> files) {
    final List<SDGAFile<T>> next = List<SDGAFile<T>>.unmodifiable(files);
    didChange(next);
    _field.onChanged?.call(next);
  }

  /// Whether the app's picker is open, so a second tap on the browse or a
  /// reupload button does not open it again.
  bool _isPicking = false;

  /// Increased by [reset], so a pick that finishes after the field was reset
  /// is ignored.
  int _resetCount = 0;

  @override
  void reset() {
    _resetCount++;
    super.reset();
  }

  /// Opens the app's picker and returns the picked files, or null when the
  /// picker is already open, the user cancelled, or the field was removed,
  /// disabled or reset while the picker was open.
  Future<List<SDGAFile<T>>?> _pick() async {
    if (_isPicking) return null;
    _isPicking = true;
    final int resetCount = _resetCount;
    final List<SDGAFile<T>>? picked;
    try {
      picked = await _field._pick!();
    } finally {
      _isPicking = false;
    }
    if (!mounted ||
        !_field.enabled ||
        resetCount != _resetCount ||
        picked == null ||
        picked.isEmpty) {
      return null;
    }
    return picked;
  }

  Future<void> _browse() async {
    final List<SDGAFile<T>>? picked = await _pick();
    if (picked == null) return;
    _change(
      _field._multiple
          ? <SDGAFile<T>>[..._files, ...picked]
          : <SDGAFile<T>>[picked.first],
    );
  }

  /// Replaces [file] with the files the user picks.
  Future<void> _reupload(SDGAFile<T> file) async {
    final List<SDGAFile<T>>? picked = await _pick();
    if (picked == null) return;
    final List<SDGAFile<T>> files = <SDGAFile<T>>[..._files];
    final int index = files.indexOf(file);
    // The file was removed while the picker was open.
    if (index == -1) return;
    files.replaceRange(
      index,
      index + 1,
      _field._multiple ? picked : <SDGAFile<T>>[picked.first],
    );
    _change(files);
  }

  void _remove(SDGAFile<T> file) {
    _change(<SDGAFile<T>>[..._files]..remove(file));
  }

  void _onRemoveFile(SDGAFile<T> file) {
    _remove(file);
    _field.onRemoveFile?.call(file);
  }

  void _onCancelUpload(SDGAFile<T> file) {
    _remove(file);
    _field.onCancelUpload!(file);
  }

  Widget _buildInput() {
    final SDGAFileInputFormField<T> field = _field;
    final bool enabled = field.enabled;
    final String? errorText = this.errorText;
    final Widget? error = errorText != null && field.errorBuilder != null
        ? field.errorBuilder!(context, errorText)
        : null;
    final void Function()? onBrowseFile = enabled && field._pick != null
        ? _browse
        : null;
    final void Function(SDGAFile<T>)? onRemoveFile = enabled
        ? _onRemoveFile
        : null;
    final void Function(SDGAFile<T>)? onCancelUpload =
        enabled && field.onCancelUpload != null ? _onCancelUpload : null;
    final void Function(SDGAFile<T>)? onReuploadFile = !enabled
        ? null
        : field.onReuploadFile ?? (field._pick != null ? _reupload : null);
    if (field._multiple) {
      return SDGAFileInput<T>.multiple(
        label: field._label,
        icon: field._icon,
        helperText: field._helperText,
        browseText: field._browseText,
        files: _files,
        onBrowseFile: onBrowseFile,
        onFilePressed: field.onFilePressed,
        onRemoveFile: onRemoveFile,
        onCancelUpload: onCancelUpload,
        onReuploadFile: onReuploadFile,
        fileWrapperBuilder: field.fileWrapperBuilder,
        removeButtonTooltip: field.removeButtonTooltip,
        cancelUploadButtonTooltip: field.cancelUploadButtonTooltip,
        reuploadButtonTooltip: field.reuploadButtonTooltip,
        error: error,
        errorText: error == null ? errorText : null,
      );
    }
    return SDGAFileInput<T>.single(
      label: field._label,
      helperText: field._helperText,
      browseText: field._browseText,
      file: _files.firstOrNull,
      onBrowseFile: onBrowseFile,
      onFilePressed: field.onFilePressed,
      onRemoveFile: onRemoveFile,
      onCancelUpload: onCancelUpload,
      onReuploadFile: onReuploadFile,
      fileWrapperBuilder: field.fileWrapperBuilder,
      removeButtonTooltip: field.removeButtonTooltip,
      cancelUploadButtonTooltip: field.cancelUploadButtonTooltip,
      reuploadButtonTooltip: field.reuploadButtonTooltip,
      error: error,
      errorText: error == null ? errorText : null,
    );
  }
}
