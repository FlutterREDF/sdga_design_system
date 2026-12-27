import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

import 'sdga_form_field_error_semantics.dart';

enum _SDGAFileInputType { single, multiple }

/// What the reupload ("Upload again") button of a failed file does in a
/// [SDGAFileInputFormField], set per file with [SDGAFile.reupload] (or
/// [SDGAFileState.reupload]).
///
/// Use [retry] when the file itself is fine and only its upload failed (a
/// network error), and [pick] when the user has to choose another file (the
/// wrong type, or too large).
///
/// When a file has no mode (null), the form field does what it did before
/// modes existed: it calls its `onReuploadFile` when that is given, and
/// opens its picker otherwise.
///
/// A plain [SDGAFileInput] has no picker: its reupload button calls
/// [SDGAFileInput.onReuploadFile] whatever the mode, and the callback can
/// read the file's mode to decide what to do.
enum SDGAFileReupload {
  /// Uploads the same file again: the button calls the form field's
  /// `onReuploadFile`, and shows only when that is given.
  retry,

  /// Lets the user choose another file: the button opens the form field's
  /// picker (`pickFile` or `pickFiles`), even when `onReuploadFile` is
  /// given, and the picked file replaces the failed one. The button shows
  /// only when the form field has a picker.
  pick,
}

/// Represents the state of a file in [SDGAFileInput].
///
/// This class encapsulates the state properties of a file, such as upload status,
/// error conditions, and UI control flags. It can be used directly with [SDGAFile.advanced]
/// to provide dynamic state management.
///
/// See also:
///
/// * [SDGAFile], which uses these states either directly or through [SDGAFile.advanced]
/// * [SDGAFileInput], where these states control the file's UI representation
class SDGAFileState {
  /// Creates a file state configuration.
  const SDGAFileState({
    this.errorMessage,
    this.isUploading = false,
    this.uploadProgress,
    this.canDelete = true,
    this.showReuploadButton = true,
    this.reupload,
  });

  /// {@template sdga.file.error_message}
  /// An error message if something went wrong with the file.
  ///
  /// This could be an upload error, validation error, or any other
  /// file-related error message. `null` if there are no errors.
  /// {@endtemplate}
  final String? errorMessage;

  /// {@template sdga.file.is_uploading}
  /// Whether the file is currently being uploaded.
  ///
  /// This flag can be used to show upload progress indicators.
  /// {@endtemplate}
  final bool isUploading;

  /// {@template sdga.file.upload_progress}
  /// How much of the file has been uploaded, from 0.0 to 1.0, or null when
  /// the progress isn't known.
  ///
  /// When it is set, an [SDGAProgressBar] is shown below the file name:
  ///
  /// * while [isUploading] is true, the bar shows this value, with the
  ///   percentage next to it;
  /// * after the upload, the bar is full and green, or full and red when
  ///   [errorMessage] is set. Set it back to null to show the file without a
  ///   bar once the upload is done.
  ///
  /// When it is null, an uploading file shows only the spinner before its
  /// name, as in the DGA design. Values outside 0.0 to 1.0 are clamped.
  ///
  /// The progress bar reports the value to screen readers, labeled with
  /// the file name.
  /// {@endtemplate}
  final double? uploadProgress;

  /// {@template sdga.file.can_delete}
  /// Controls whether a delete button is shown for this file in [SDGAFileInput].
  ///
  /// When true and [SDGAFileInput.onRemoveFile] is provided, a delete button
  /// will be displayed allowing the user to remove the file. Set to false to
  /// prevent file deletion for this specific file.
  ///
  /// Defaults to `true`.
  /// {@endtemplate}
  final bool canDelete;

  /// {@template sdga.file.show_reupload_button}
  /// Controls whether a reupload button is shown for this file in [SDGAFileInput].
  ///
  /// The reupload button will only be displayed when all these conditions are met:
  /// - This property is set to true
  /// - [errorMessage] is not null
  /// - [isUploading] is false
  /// - [SDGAFileInput.onReuploadFile] callback is provided (in a
  ///   [SDGAFileInputFormField], the action that [reupload] asks for is
  ///   available)
  ///
  /// Defaults to `true`.
  /// {@endtemplate}
  final bool showReuploadButton;

  /// {@template sdga.file.reupload}
  /// What the reupload button of this file does in a
  /// [SDGAFileInputFormField]: [SDGAFileReupload.retry] calls the form
  /// field's `onReuploadFile` to upload the same file again, and
  /// [SDGAFileReupload.pick] opens the form field's picker so the user
  /// chooses another file.
  ///
  /// Defaults to null: the form field calls `onReuploadFile` when it is
  /// given and opens its picker otherwise. A plain [SDGAFileInput] calls
  /// [SDGAFileInput.onReuploadFile] for every mode. See [SDGAFileReupload].
  /// {@endtemplate}
  final SDGAFileReupload? reupload;
}

/// A generic class that represents a file with its associated metadata
/// for [SDGAFileInput.files].
///
/// This class wraps a file of type [T] along with its filename and status information.
/// It can be used to track file uploads and handle associated errors. The class provides
/// two ways to manage file state:
///
/// 1. Static state through the default constructor
/// 2. Dynamic state through [SDGAFile.advanced] which can integrate with state management solutions
///
/// See also:
///
/// * [SDGAFileState], which encapsulates the state properties
/// * [SDGAFileInput]
class SDGAFile<T> {
  /// Creates a new SDGAFile instance.
  ///
  /// This constructor is suitable for simple use cases where the file state
  /// doesn't need to change after creation. For dynamic state management,
  /// consider using [SDGAFile.advanced].
  ///
  /// [file] represents the actual file data or reference.
  /// [filename] is the name of the file including its extension.
  const SDGAFile({
    required this.file,
    required this.filename,
    this.errorMessage,
    this.isUploading = false,
    this.uploadProgress,
    this.canDelete = true,
    this.showReuploadButton = true,
    this.reupload,
  }) : getFileState = null;

  /// Creates a new SDGAFile instance with dynamic state management.
  ///
  /// This constructor is designed for advanced use cases where the file state
  /// needs to be managed externally, typically through a state management solution
  /// like Provider or Riverpod.
  ///
  /// The [getFileState] function is called whenever the widget needs to access
  /// the current state of the file. This allows for real-time updates to the
  /// file's state without recreating the SDGAFile instance.
  ///
  /// Example usage with a Provider:
  /// ```dart
  /// SDGAFile.advanced(
  ///   file: myFile,
  ///   filename: 'document.pdf',
  ///   getFileState: (context) => context.watch<FileUploadProvider>().getState(myFile),
  /// )
  /// ```
  const SDGAFile.advanced({
    required this.file,
    required this.filename,
    required SDGAFileState Function(BuildContext context) this.getFileState,
  }) : errorMessage = null,
       isUploading = false,
       uploadProgress = null,
       canDelete = true,
       showReuploadButton = true,
       reupload = null;

  /// The actual file data or reference.
  ///
  /// The type [T] allows for flexibility in how the file is represented:
  /// - It could be a `File` from 'dart:io' (on platforms that support it)
  /// - It could be a [Uint8List] for raw bytes
  /// - It could be any other file representation needed by the application
  final T file;

  /// The name of the file, including its extension.
  ///
  /// Example: "document.pdf", "image.jpg"
  final String filename;

  /// {@macro sdga.file.error_message}
  final String? errorMessage;

  /// {@macro sdga.file.is_uploading}
  final bool isUploading;

  /// {@macro sdga.file.upload_progress}
  final double? uploadProgress;

  /// {@macro sdga.file.can_delete}
  final bool canDelete;

  /// {@macro sdga.file.show_reupload_button}
  final bool showReuploadButton;

  /// {@macro sdga.file.reupload}
  ///
  /// A file made with [SDGAFile.advanced] gives its mode in
  /// [SDGAFileState.reupload] instead.
  final SDGAFileReupload? reupload;

  /// A function that provides dynamic state for the file.
  ///
  /// This function is called to retrieve the current [SDGAFileState] whenever
  /// the file's state needs to be accessed. This allows for integration with
  /// state management solutions and dynamic updates to the file's state.
  final SDGAFileState Function(BuildContext context)? getFileState;
}

/// A widget for selecting and managing files.
///
/// This widget allows the user to browse and select one or multiple files,
/// depending on the type specified.
///
/// The selected files can be accessed through the [file] or [files] property,
/// and events for removing a file or browsing for new files can be handled
/// through the [onRemoveFile] and [onBrowseFile] callbacks, respectively.
///
/// There are two types of [SDGAFileInput]:
///
/// - [SDGAFileInput.single]: Allows the user to select a single file.
/// - [SDGAFileInput.multiple]: Allows the user to select multiple files.
///
/// {@tool sample}
/// ```dart
/// SDGAFileInput.single(
///   label: Text('Select a file'),
///   helperText: Text('Allowed formats: .pdf, .doc, .docx'),
///   onBrowseFile: () {
///     // Open file picker
///   },
///   onRemoveFile: (file) {
///     // Remove the selected file
///   },
/// )
/// ```
/// {@end-tool}
class SDGAFileInput<T> extends StatelessWidget {
  /// Creates a single file input.
  ///
  /// The [SDGAFileInput] widget itself does not manage the state or perform
  /// the file picking operation. It relies on the parent widget or the containing
  /// application logic to handle the state management and file selection process.
  /// When the [onBrowseFile] callback is triggered, the parent widget should
  /// initiate the file picking process and update the [file] property accordingly.
  const SDGAFileInput.single({
    super.key,
    required this.label,
    this.helperText,
    this.browseText,
    this.file,
    this.onFilePressed,
    this.onRemoveFile,
    this.onCancelUpload,
    this.onReuploadFile,
    this.onBrowseFile,
    this.fileWrapperBuilder,
    this.removeButtonTooltip,
    this.cancelUploadButtonTooltip,
    this.reuploadButtonTooltip,
    this.error,
    this.errorText,
  }) : assert(
         error == null || errorText == null,
         'Declaring both error and errorText is not supported.',
       ),
       files = null,
       icon = null,
       _type = _SDGAFileInputType.single;

  /// The [SDGAFileInput] widget itself does not manage the state or perform
  /// the file picking operation. It relies on the parent widget or the containing
  /// application logic to handle the state management and file selection process.
  /// When the [onBrowseFile] callback is triggered, the parent widget should
  /// initiate the file picking process and update the [files] property accordingly.
  const SDGAFileInput.multiple({
    super.key,
    required this.label,
    this.icon,
    this.helperText,
    this.browseText,
    required this.files,
    this.onFilePressed,
    this.onRemoveFile,
    this.onCancelUpload,
    this.onReuploadFile,
    this.onBrowseFile,
    this.fileWrapperBuilder,
    this.removeButtonTooltip,
    this.cancelUploadButtonTooltip,
    this.reuploadButtonTooltip,
    this.error,
    this.errorText,
  }) : assert(
         error == null || errorText == null,
         'Declaring both error and errorText is not supported.',
       ),
       file = null,
       _type = _SDGAFileInputType.multiple;

  /// The selected file.
  final SDGAFile<T>? file;

  /// The list of selected files.
  final List<SDGAFile<T>>? files;

  /// Callback function called when a file is pressed.
  final void Function(SDGAFile<T> file)? onFilePressed;

  /// Callback function called when a file needs to be removed.
  ///
  /// The button is displayed only when [SDGAFile.canDelete] is set to true.
  /// While the file is uploading, the same button cancels the upload: its
  /// tooltip is then [cancelUploadButtonTooltip], and it calls
  /// [onCancelUpload] instead when that is set.
  final void Function(SDGAFile<T> file)? onRemoveFile;

  /// Callback function called when the user cancels the upload of a file.
  ///
  /// While a file is uploading ([SDGAFile.isUploading]), its remove button
  /// (labeled [cancelUploadButtonTooltip], "Cancel" by default) calls this
  /// callback, so the app can stop the upload. When it is null, the button
  /// calls [onRemoveFile].
  ///
  /// Like the remove button, the cancel button is displayed only when
  /// [SDGAFile.canDelete] is set to true. When this callback is set, an
  /// uploading file shows it even without [onRemoveFile].
  final void Function(SDGAFile<T> file)? onCancelUpload;

  /// Callback function called when a file needs to be reuploaded.
  ///
  /// The button is displayed only when [SDGAFile.errorMessage] is not null,
  /// the [SDGAFile.showReuploadButton] is set to true and the file isn't
  /// uploading ([SDGAFile.isUploading]), when the cancel button shows
  /// instead.
  ///
  /// It is called for every [SDGAFile.reupload] mode: this input has no
  /// picker, so read the file's mode (or, for [SDGAFile.advanced], your own
  /// state) to choose between uploading the same file again and asking the
  /// user for another one. [SDGAFileInputFormField] acts on the mode itself.
  final void Function(SDGAFile<T> file)? onReuploadFile;

  /// Callback function called when the browse button is pressed.
  final void Function()? onBrowseFile;

  /// The label of this input.
  ///
  /// {@macro sdga.text_style}
  final Widget label;

  /// The icon to be displayed above the label.
  ///
  /// {@macro sdga.icon_style}
  final Widget? icon;

  /// Additional information or context about the input.
  ///
  /// This can be used to provide more details or explanations to the user;
  /// like allowed file formats and maximum file size.
  ///
  /// {@macro sdga.text_style}
  final Widget? helperText;

  /// The text for the browse button.
  ///
  /// Defaults to [SDGALocalizations.fileInputBrowseButtonLabel]:
  /// "Browse Files", or "تصفح الملفات" when the app's locale is Arabic.
  final String? browseText;

  /// A function that wraps each file widget to provide additional functionality.
  ///
  /// This wrapper is intended for adding logical functionality to the file widget,
  /// such as provider contexts or state management, rather than styling or visual
  /// modifications.
  ///
  /// Example usage:
  /// ```dart
  /// SDGAFileInput.multiple(
  ///   fileWrapperBuilder: (context, file, builder) {
  ///     return Provider<FileUploadState>(
  ///       create: (_) => FileUploadState(),
  ///       child: Builder(builder: builder),
  ///     );
  ///   },
  ///   // ... other properties
  /// )
  /// ```
  ///
  /// If null, the file widget will be used without any additional context or state management.
  final Widget Function(
    BuildContext context,
    SDGAFile<T> file,
    WidgetBuilder builder,
  )?
  fileWrapperBuilder;

  /// The tooltip and accessibility label of the button that removes a file.
  ///
  /// Defaults to [MaterialLocalizations.deleteButtonTooltip] ("Delete").
  final String? removeButtonTooltip;

  /// The tooltip and accessibility label of the remove button while the file
  /// is uploading ([SDGAFile.isUploading]), when the button cancels the
  /// upload.
  ///
  /// Defaults to [MaterialLocalizations.cancelButtonLabel] ("Cancel").
  final String? cancelUploadButtonTooltip;

  /// The tooltip and accessibility label of the button that uploads a failed
  /// file again (see [onReuploadFile]).
  ///
  /// Defaults to [SDGALocalizations.fileInputReuploadButtonLabel] ("Upload
  /// again", or "إعادة الرفع" in Arabic).
  final String? reuploadButtonTooltip;

  /// Text that appears below the input, for an error with the input as a
  /// whole (for example a required file that is missing, or too many
  /// files), rather than with one file (see [SDGAFile.errorMessage]).
  ///
  /// It is shown with the error style of [SDGAInputDecoration.errorText],
  /// and the dashed border of [SDGAFileInput.multiple] turns red.
  ///
  /// In a [SDGAFileInputFormField], this is the [FormField.validator]'s
  /// error.
  ///
  /// If a more elaborate error is required, consider using [error] instead.
  /// Only one of [error] and [errorText] can be specified.
  final String? errorText;

  /// A widget that appears below the input in place of [errorText].
  ///
  /// Preferably a [SDGAInputHelper] with `error: true`.
  ///
  /// Only one of [error] and [errorText] can be specified.
  final Widget? error;

  bool get _hasError => error != null || errorText != null;

  final _SDGAFileInputType _type;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final Widget input = switch (_type) {
      _SDGAFileInputType.single => _buildSingle(context, colors),
      _SDGAFileInputType.multiple => _buildMultiple(context),
    };
    // An empty errorText marks the input invalid without a message.
    if (!_hasError || (error == null && errorText!.isEmpty)) return input;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        input,
        const SizedBox(height: SDGANumbers.spacingMD),
        SDGAFormFieldErrorSemantics(
          child: error ?? SDGAInputHelper(errorText!, error: true),
        ),
      ],
    );
  }

  Widget _buildSingle(BuildContext context, SDGAColorScheme colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        DefaultTextStyle(
          style: SDGATextStyles.textMediumRegular.copyWith(
            color: onBrowseFile != null
                ? colors.forms.fieldTextLabel
                : colors.globals.textDefaultDisabled,
          ),
          child: label,
        ),
        if (helperText != null) ...[
          const SizedBox(height: SDGANumbers.spacingMD),
          DefaultTextStyle(
            style: SDGATextStyles.textMediumRegular.copyWith(
              color: onBrowseFile != null
                  ? colors.texts.primaryParagraph
                  : colors.globals.textDefaultDisabled,
            ),
            child: helperText!,
          ),
        ],
        const SizedBox(height: SDGANumbers.spacingXL),
        if (file == null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SDGAButton(
              size: SDGAWidgetSize.small,
              style: Theme.of(context).brightness == Brightness.light
                  ? SDGAButtonStyle.primaryNeutral
                  : SDGAButtonStyle.secondary,
              onPressed: onBrowseFile,
              child: Text(
                browseText ??
                    SDGALocalizations.of(context).fileInputBrowseButtonLabel,
              ),
            ),
          )
        else
          _buildFileParent(context, file!),
      ],
    );
  }

  Widget _buildMultiple(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildMultipleContainer(SDGAColorScheme.of(context)),
        if (files != null && files!.isNotEmpty) ...[
          const SizedBox(height: SDGANumbers.spacingMD),
          for (final file in files!) ...[
            const SizedBox(height: SDGANumbers.spacingMD),
            _buildFileParent(context, file),
          ],
        ],
      ],
    );
  }

  // In dark mode the color of a card: the error text has only 3.7:1 on
  // neutral100 there, and the track of the upload is neutral100 too.
  Color _rowColor(SDGAColorScheme colors) =>
      colors.isDark ? colors.backgrounds.card : colors.backgrounds.neutral100;

  Widget _buildMultipleContainer(SDGAColorScheme colors) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: onBrowseFile != null ? _rowColor(colors) : null,
        border: SDGADashedBorder(
          border: BorderSide(
            width: 1.0,
            color: onBrowseFile == null
                ? colors.globals.borderDisabled
                : _hasError
                ? colors.borders.error
                : colors.borders.neutralPrimary,
          ),
        ),
        borderRadius: const BorderRadius.all(
          Radius.circular(SDGANumbers.radiusSmall),
        ),
      ),
      child: IconTheme.merge(
        data: IconThemeData(
          size: 32.0,
          color: onBrowseFile == null
              ? colors.globals.iconDefaultDisabled
              : colors.icons.defaultColor,
        ),
        child: Padding(
          padding: const EdgeInsets.all(SDGANumbers.spacing3XL),
          child: Column(
            children: [
              if (icon != null)
                icon!
              else
                const Icon(
                  SDGAIconsStroke.fileUpload,
                  textDirection: TextDirection.ltr,
                ),
              const SizedBox(height: SDGANumbers.spacingXL),
              DefaultTextStyle(
                style: SDGATextStyles.textMediumRegular.copyWith(
                  color: onBrowseFile != null
                      ? colors.forms.fieldTextLabel
                      : colors.globals.textDefaultDisabled,
                ),
                child: label,
              ),
              if (helperText != null) ...[
                const SizedBox(height: SDGANumbers.spacingMD),
                DefaultTextStyle(
                  style: SDGATextStyles.textMediumRegular.copyWith(
                    color: onBrowseFile != null
                        ? colors.texts.primaryParagraph
                        : colors.globals.textDefaultDisabled,
                  ),
                  child: helperText!,
                ),
              ],
              const SizedBox(height: SDGANumbers.spacingXL),
              SDGAButton(
                style: SDGAButtonStyle.secondary,
                size: SDGAWidgetSize.medium,
                onPressed: onBrowseFile,
                child: Builder(
                  builder: (context) => Text(
                    browseText ??
                        SDGALocalizations.of(context)
                            .fileInputBrowseButtonLabel,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFileParent(BuildContext context, SDGAFile<T> file) {
    if (fileWrapperBuilder != null) {
      return fileWrapperBuilder!(
        context,
        file,
        (context) => _buildFile(context, file),
      );
    } else {
      return _buildFile(context, file);
    }
  }

  Widget _buildFile(BuildContext context, SDGAFile<T> file) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    SDGAFileState state;
    if (file.getFileState != null) {
      state = file.getFileState!(context);
    } else {
      state = SDGAFileState(
        errorMessage: file.errorMessage,
        isUploading: file.isUploading,
        uploadProgress: file.uploadProgress,
        canDelete: file.canDelete,
        showReuploadButton: file.showReuploadButton,
        reupload: file.reupload,
      );
    }
    final void Function(SDGAFile<T> file)? onReupload = _reuploadAction(
      context,
      state.reupload,
    );
    // While uploading, the X cancels the upload: onCancelUpload when set,
    // onRemoveFile otherwise.
    final void Function(SDGAFile<T> file)? onRemove = state.isUploading
        ? onCancelUpload ?? onRemoveFile
        : onRemoveFile;
    Widget child = Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(SDGANumbers.spacingMD),
            child: Row(
              children: [
                if (state.isUploading)
                  const SDGASpinner(
                    size: SDGASpinnerSizes.tiny,
                    style: SDGAWidgetStyle.neutral,
                  )
                else if (state.errorMessage != null)
                  const SDGAFeedbackIcon(
                    size: SDGAWidgetSize.medium,
                    type: SDGAFeedbackIconType.error,
                    color: SDGAWidgetColor.error,
                  )
                else if (!state.isUploading && state.errorMessage == null)
                  const SDGAFeedbackIcon(
                    size: SDGAWidgetSize.medium,
                    type: SDGAFeedbackIconType.success,
                    color: SDGAWidgetColor.success,
                  ),
                const SizedBox(width: SDGANumbers.spacingMD),
                Expanded(
                  child: Text(
                    file.filename,
                    style: SDGATextStyles.textSmallMedium.copyWith(
                      color: colors.texts.defaultColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // An uploading file shows the cancel button, even with an error
        // message left from a previous attempt.
        if (onReupload != null &&
            !state.isUploading &&
            state.errorMessage != null &&
            state.showReuploadButton) ...[
          const SizedBox(width: SDGANumbers.spacingMD),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SDGANumbers.spacingXS,
              vertical: SDGANumbers.spacingXXS,
            ),
            child: SDGAButton.close(
              size: SDGACloseButtonSize.medium,
              icon: const Icon(SDGAIconsStroke.uploadCircle01),
              removeBackground: true,
              tooltip:
                  reuploadButtonTooltip ??
                  SDGALocalizations.of(context).fileInputReuploadButtonLabel,
              onPressed: () => onReupload(file),
            ),
          ),
        ] else if (onRemove != null && state.canDelete) ...[
          const SizedBox(width: SDGANumbers.spacingMD),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SDGANumbers.spacingMD,
              vertical: SDGANumbers.spacingXS,
            ),
            child: SDGAButton.close(
              size: SDGACloseButtonSize.small,
              removeBackground: true,
              tooltip: state.isUploading
                  ? cancelUploadButtonTooltip ??
                        MaterialLocalizations.of(context).cancelButtonLabel
                  : removeButtonTooltip ??
                        MaterialLocalizations.of(context).deleteButtonTooltip,
              onPressed: () => onRemove(file),
            ),
          ),
        ],
      ],
    );
    final double? progress = state.uploadProgress?.clamp(0.0, 1.0);
    if (progress != null) {
      child = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [child, _buildProgress(colors, file, state, progress)],
      );
    }
    if (state.errorMessage != null) {
      child = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          child,
          const SDGADivider(indent: 1, endIndent: 1),
          Padding(
            padding: const EdgeInsets.all(SDGANumbers.spacingMD),
            child: Text(
              state.errorMessage!,
              style: SDGATextStyles.textSmallRegular.copyWith(
                color: colors.texts.error,
              ),
            ),
          ),
        ],
      );
    }
    if (onFilePressed != null) {
      return SDGAAction(
        border: WidgetStateProperty.all(
          Border.all(
            color: state.errorMessage != null
                ? colors.borders.error
                : colors.borders.neutralPrimary,
            width: 1,
          ),
        ),
        borderRadius: const BorderRadius.all(
          Radius.circular(SDGANumbers.radiusSmall),
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => SDGAUtils.resolveWidgetState(
            states,
            fallback: _rowColor(colors),
            pressed: colors.backgrounds.neutral200,
            hovered: colors.backgrounds.neutral50,
          ),
        ),
        onTap: () => onFilePressed?.call(file),
        child: child,
      );
    } else {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: _rowColor(colors),
          borderRadius: const BorderRadius.all(
            Radius.circular(SDGANumbers.radiusSmall),
          ),
          border: Border.all(
            color: state.errorMessage != null
                ? colors.borders.error
                : colors.borders.neutralPrimary,
            width: 1,
          ),
        ),
        child: child,
      );
    }
  }

  /// The action of a file's reupload button: [onReuploadFile], or inside a
  /// [SDGAFileInputFormField] the action its [SDGAFileReupload] mode asks
  /// for.
  void Function(SDGAFile<T> file)? _reuploadAction(
    BuildContext context,
    SDGAFileReupload? mode,
  ) {
    if (mode == null) return onReuploadFile;
    final SDGAFileInputReuploadScope<T>? scope = context
        .dependOnInheritedWidgetOfExactType<SDGAFileInputReuploadScope<T>>();
    if (scope == null) return onReuploadFile;
    return switch (mode) {
      SDGAFileReupload.retry => scope.retry,
      SDGAFileReupload.pick => scope.pick,
    };
  }

  /// The progress bar below the file name, aligned with the name, with the
  /// percentage after it while the file is uploading.
  Widget _buildProgress(
    SDGAColorScheme colors,
    SDGAFile<T> file,
    SDGAFileState state,
    double progress,
  ) {
    final bool error = !state.isUploading && state.errorMessage != null;
    final bool success = !state.isUploading && state.errorMessage == null;
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: _kProgressStartInset,
        end: SDGANumbers.spacingMD,
        bottom: SDGANumbers.spacingMD,
      ),
      child: Row(
        children: [
          Expanded(
            child: SDGAProgressBar(
              value: progress,
              success: success,
              error: error,
              semanticsLabel: file.filename,
            ),
          ),
          if (state.isUploading) ...[
            const SizedBox(width: SDGANumbers.spacingMD),
            // The progress bar announces the value.
            ExcludeSemantics(
              child: Text(
                '${(progress * 100).round()}%',
                style: SDGATextStyles.textExtraSmallMedium.copyWith(
                  color: colors.texts.primaryParagraph,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// The file name starts after the row padding, the 20px status icon and the
// gap after it.
const double _kProgressStartInset =
    SDGANumbers.spacingMD + 20.0 + SDGANumbers.spacingMD;

/// Gives the [SDGAFileInput]s below it the action of each
/// [SDGAFileReupload] mode, so the reupload button of a file does what its
/// mode asks for.
///
/// [SDGAFileInputFormField] uses it: [retry] is its `onReuploadFile`, and
/// [pick] opens its picker. A file without a mode keeps using
/// [SDGAFileInput.onReuploadFile].
///
/// Internal: not exported from the package.
class SDGAFileInputReuploadScope<T> extends InheritedWidget {
  /// Creates a scope with the reupload actions for the inputs in [child].
  const SDGAFileInputReuploadScope({
    super.key,
    required this.retry,
    required this.pick,
    required super.child,
  });

  /// The action of [SDGAFileReupload.retry], or null to hide the button.
  final void Function(SDGAFile<T> file)? retry;

  /// The action of [SDGAFileReupload.pick], or null to hide the button.
  final void Function(SDGAFile<T> file)? pick;

  @override
  bool updateShouldNotify(SDGAFileInputReuploadScope<T> oldWidget) =>
      retry != oldWidget.retry || pick != oldWidget.pick;
}
