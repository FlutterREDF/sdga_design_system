import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_design_system/src/widgets/inputs/sdga_file_input.dart'
    show SDGAFileInputReuploadScope;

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
///   files replace that file in place, or calls [onReuploadFile] to upload
///   the same file again. Each file can choose with [SDGAFile.reupload].
///   See [onReuploadFile].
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
/// ## Following a value held by a parent
///
/// When the files live in a parent, for example in a cubit that restores
/// the attachments of a draft, pass them as `value` instead of
/// `initialValue`: a [SDGAFile] for [SDGAFileInputFormField.single], a list
/// for [SDGAFileInputFormField.multiple]. The field follows `value` when it
/// changes: whenever a rebuild passes a `value` that is different from the
/// previous one (compared with `==`, and with [listEquals] for a list), the
/// field takes it, as with [FormFieldState.setValue], and the input shows
/// it. A change to null clears the field. This doesn't call [onChanged] and
/// doesn't count as user interaction, so
/// [AutovalidateMode.onUserInteraction] doesn't validate because of it.
///
/// A file the user picks, replaces or removes still calls [onChanged].
/// Report it to the parent, which then passes the new `value`; if the parent
/// doesn't change `value`, the field keeps the user's files.
/// [FormFieldState.reset] puts the current `value` back in the field.
///
/// [SDGAFile] has no `==` of its own: two files are equal only when they are
/// the same object. Keep the same [SDGAFile] objects in the parent's state
/// rather than creating them in `build`, or every rebuild passes a new
/// `value` and replaces the user's files.
///
/// ```dart
/// BlocBuilder<ApplicationCubit, ApplicationState>(
///   builder: (BuildContext context, ApplicationState state) =>
///       SDGAFileInputFormField<Uint8List>.multiple(
///         label: const Text('Attachments'),
///         value: state.attachments, // followed when the cubit emits new files
///         pickFiles: _pickFiles,
///         onChanged: context.read<ApplicationCubit>().attachmentsChanged,
///       ),
/// )
/// ```
///
/// While the app's picker is open, the browse and reupload buttons do not
/// open it again. Files picked after the form field was disabled, reset or removed
/// are ignored. Files picked after the parent changed `value` are not: they
/// are added to (or, for a single field or a reupload, replace a file of)
/// the new `value`, as if the user had picked them after the change, and
/// [onChanged] is called. A reupload whose failed file is no longer in the
/// new `value` is ignored.
///
/// For a documentation about the various parameters, see [SDGAFileInput].
class SDGAFileInputFormField<T> extends FormField<List<SDGAFile<T>>> {
  /// Creates a [FormField] that contains a [SDGAFileInput.single].
  ///
  /// The browse button calls [pickFile], and the picked file replaces the
  /// current one. The input is disabled when [pickFile] is null.
  ///
  /// [value] is a file held by a parent, which the field follows when it
  /// changes. When non-null at creation, it is the field's initial value
  /// (do not also give [initialValue]). Whenever a later build passes a
  /// [value] that is different (`!=`) from the previous one, the field
  /// takes it, as with [FormFieldState.setValue]: the input shows it, a
  /// null [value] clears it, and [onChanged] is not called.
  /// [FormFieldState.reset] returns to the current [value]. The field keeps
  /// a user's change until [value] changes, so report it to the parent in
  /// [onChanged].
  SDGAFileInputFormField.single({
    super.key,
    SDGAFile<T>? value,
    SDGAFile<T>? initialValue,
    required this._label,
    this._helperText,
    this._browseText,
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
  }) : assert(
         value == null || initialValue == null,
         'Give either value or initialValue, not both.',
       ),
       _value = value == null
           ? null
           : List<SDGAFile<T>>.unmodifiable(<SDGAFile<T>>[value]),
       _multiple = false,
       _icon = null,
       _pick = pickFile == null
           ? null
           : (() async {
               final SDGAFile<T>? file = await pickFile();
               return file == null ? null : <SDGAFile<T>>[file];
             }),
       super(
         initialValue: List<SDGAFile<T>>.unmodifiable(<SDGAFile<T>>[
           ?(value ?? initialValue),
         ]),
         autovalidateMode: autovalidateMode ?? AutovalidateMode.disabled,
         builder: (FormFieldState<List<SDGAFile<T>>> field) =>
             (field as _SDGAFileInputFormFieldState<T>)._buildInput(),
       );

  /// Creates a [FormField] that contains a [SDGAFileInput.multiple].
  ///
  /// The browse button calls [pickFiles], and the picked files are added
  /// after the current ones. The input is disabled when [pickFiles] is null.
  ///
  /// [value] is a list of files held by a parent, which the field follows
  /// when it changes. When non-null at creation, it is the field's initial
  /// value (do not also give [initialValue]). Whenever a later build passes
  /// a [value] that is different from the previous one (compared with
  /// [listEquals], so the same files in a new list are not a change), the
  /// field takes it, as with [FormFieldState.setValue]: the input shows it,
  /// a null [value] clears it, and [onChanged] is not called.
  /// [FormFieldState.reset] returns to the current [value]. The field keeps
  /// a user's change until [value] changes, so report it to the parent in
  /// [onChanged].
  SDGAFileInputFormField.multiple({
    super.key,
    List<SDGAFile<T>>? value,
    List<SDGAFile<T>>? initialValue,
    required this._label,
    this._icon,
    this._helperText,
    this._browseText,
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
  }) : assert(
         value == null || initialValue == null,
         'Give either value or initialValue, not both.',
       ),
       // A copy, so a list changed in place by the parent and passed again
       // is still seen as a change.
       _value = value == null ? null : List<SDGAFile<T>>.unmodifiable(value),
       _multiple = true,
       _pick = pickFiles,
       super(
         initialValue: List<SDGAFile<T>>.unmodifiable(
           value ?? initialValue ?? <SDGAFile<T>>[],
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

  /// The `value` given to the constructor, as a list, or null.
  final List<SDGAFile<T>>? _value;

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
  /// Each file can choose what its button does with [SDGAFile.reupload] (or
  /// [SDGAFileState.reupload] for [SDGAFile.advanced]):
  ///
  /// * [SDGAFileReupload.retry] calls this callback, for example to upload
  ///   the same file again after a network error. The button shows only
  ///   when this callback is given.
  /// * [SDGAFileReupload.pick] opens the picker as described below, even
  ///   when this callback is given, for example when the file is too large
  ///   or of the wrong type. The button shows only when the form field has
  ///   `pickFile` (or `pickFiles`).
  /// * null (the default) works as below: this callback when it is given,
  ///   the picker otherwise.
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
  /// For a file without a mode, the reupload button shows only when one of
  /// the two is available. See [SDGAFileInput.onReuploadFile].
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

  /// Whether the field has been given a `value`, so that [reset] returns to
  /// it.
  bool _followsValue = false;

  @override
  void initState() {
    super.initState();
    _followsValue = _field._value != null;
  }

  @override
  void didUpdateWidget(SDGAFileInputFormField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(_field._value, oldWidget._value)) {
      // The parent changed the files: take them like FormFieldState.setValue,
      // without onChanged and without counting a user interaction. The build
      // that follows didUpdateWidget shows them. A pick in flight is not
      // cancelled: its files apply to the new value when it finishes.
      _followsValue = true;
      setValue(
        _field._value ?? List<SDGAFile<T>>.unmodifiable(<SDGAFile<T>>[]),
      );
    }
  }

  @override
  void reset() {
    _resetCount++;
    super.reset();
    // FormFieldState.reset puts back initialValue, which is the value of the
    // widget the field was created with or rebuilt with; set the current one
    // explicitly so a parent-held value always wins.
    if (_followsValue) {
      setValue(
        _field._value ?? List<SDGAFile<T>>.unmodifiable(<SDGAFile<T>>[]),
      );
    }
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
    final void Function(SDGAFile<T>)? retry = enabled
        ? field.onReuploadFile
        : null;
    final void Function(SDGAFile<T>)? pick = enabled && field._pick != null
        ? _reupload
        : null;
    // Files without a SDGAFileReupload mode use this; the scope gives the
    // others the action of their mode.
    final void Function(SDGAFile<T>)? onReuploadFile = retry ?? pick;
    return SDGAFileInputReuploadScope<T>(
      retry: retry,
      pick: pick,
      child: _buildFileInput(
        field: field,
        error: error,
        errorText: errorText,
        onBrowseFile: onBrowseFile,
        onRemoveFile: onRemoveFile,
        onCancelUpload: onCancelUpload,
        onReuploadFile: onReuploadFile,
      ),
    );
  }

  Widget _buildFileInput({
    required SDGAFileInputFormField<T> field,
    required Widget? error,
    required String? errorText,
    required void Function()? onBrowseFile,
    required void Function(SDGAFile<T>)? onRemoveFile,
    required void Function(SDGAFile<T>)? onCancelUpload,
    required void Function(SDGAFile<T>)? onReuploadFile,
  }) {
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
