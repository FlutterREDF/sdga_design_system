import 'dart:async';

import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

enum _Type { single, multiple }

enum _Status { success, uploading, error }

/// How much a simulated upload advances on each tick.
const double _kUploadStep = 0.1;
const Duration _kUploadTick = Duration(milliseconds: 300);

/// The [SDGAFile.file] of the sample file controlled by the properties.
const String _kSampleId = 'sample';

/// A file whose upload is simulated by the page's timer.
class _SimulatedFile {
  _SimulatedFile(this.id, {required this.fails});

  final int id;

  /// Whether this upload fails at 60%.
  final bool fails;

  double progress = 0;
  bool uploading = true;
  bool failed = false;
}

class FileUploadPage extends BaseComponentsPage {
  const FileUploadPage({super.key});

  @override
  State<FileUploadPage> createState() => _FileUploadPageState();
}

class _FileUploadPageState extends BaseComponentsPageState<FileUploadPage> {
  _Type _type = _Type.multiple;
  _Status _status = _Status.uploading;
  bool _disabled = false;
  bool _hasSample = true;
  bool _showProgress = true;

  /// Files added with the browse button, whose upload is simulated.
  final List<_SimulatedFile> _uploads = [];
  int _nextId = 1;
  Timer? _timer;

  @override
  bool get wrapWithFill => false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startUpload() {
    final int id = _nextId++;
    // Every third simulated upload fails, to show the error state.
    final file = _SimulatedFile(id, fails: id % 3 == 0);
    setState(() {
      if (_type == _Type.single) {
        _uploads.clear();
        _hasSample = false;
      }
      _uploads.add(file);
    });
    _timer ??= Timer.periodic(_kUploadTick, (_) => _tick());
  }

  void _tick() {
    setState(() {
      for (final file in _uploads.where((f) => f.uploading)) {
        file.progress = (file.progress + _kUploadStep).clamp(0.0, 1.0);
        if (file.fails && file.progress >= 0.6) {
          file
            ..uploading = false
            ..failed = true;
        } else if (file.progress >= 1.0) {
          file.uploading = false;
        }
      }
    });
    if (!_uploads.any((f) => f.uploading)) _stopTimer();
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  _SimulatedFile _find(SDGAFile<String> file) =>
      _uploads.firstWhere((u) => '${u.id}' == file.file);

  /// Removes a file that isn't uploading (the X says "Delete").
  void _onRemove(SDGAFile<String> file) {
    if (file.file == _kSampleId) {
      setState(() => _hasSample = false);
      return;
    }
    setState(() => _uploads.remove(_find(file)));
  }

  /// Cancels an upload (the X says "Cancel" while the file is uploading):
  /// drops the file and stops the timer when nothing else is uploading.
  void _onCancelUpload(SDGAFile<String> file) {
    if (file.file == _kSampleId) {
      setState(() => _hasSample = false);
      return;
    }
    setState(() => _uploads.remove(_find(file)));
    if (!_uploads.any((f) => f.uploading)) _stopTimer();
  }

  void _onReupload(SDGAFile<String> file) {
    if (file.file == _kSampleId) {
      setState(() => _status = _Status.uploading);
      return;
    }
    setState(() {
      _find(file)
        ..progress = 0
        ..uploading = true
        ..failed = false;
    });
    _timer ??= Timer.periodic(_kUploadTick, (_) => _tick());
  }

  /// The sample file, in the state chosen in the properties.
  SDGAFile<String> _sampleFile() {
    final double progress = switch (_status) {
      _Status.uploading => 0.45,
      _Status.success => 1.0,
      _Status.error => 0.7,
    };
    return SDGAFile<String>(
      file: _kSampleId,
      filename: l10n.fileUploadSampleName,
      isUploading: _status == _Status.uploading,
      uploadProgress: _showProgress ? progress : null,
      errorMessage: _status == _Status.error
          ? l10n.fileUploadSampleError
          : null,
    );
  }

  SDGAFile<String> _uploadFile(_SimulatedFile file) {
    return SDGAFile<String>(
      file: '${file.id}',
      filename: l10n.fileUploadDocumentName(file.id),
      isUploading: file.uploading,
      uploadProgress: _showProgress ? file.progress : null,
      errorMessage: file.failed ? l10n.fileUploadConnectionError : null,
    );
  }

  @override
  Widget buildContent() {
    final Widget label = Text(l10n.fileUploadLabel);
    final Widget helperText = Text(l10n.fileUploadHelper);
    final Widget input = switch (_type) {
      _Type.single => SDGAFileInput<String>.single(
        label: label,
        helperText: helperText,
        onBrowseFile: _disabled ? null : _startUpload,
        onRemoveFile: _disabled ? null : _onRemove,
        onCancelUpload: _disabled ? null : _onCancelUpload,
        onReuploadFile: _disabled ? null : _onReupload,
        file: _uploads.isNotEmpty
            ? _uploadFile(_uploads.last)
            : _hasSample
            ? _sampleFile()
            : null,
      ),
      _Type.multiple => SDGAFileInput<String>.multiple(
        label: label,
        helperText: helperText,
        onBrowseFile: _disabled ? null : _startUpload,
        onRemoveFile: _disabled ? null : _onRemove,
        onCancelUpload: _disabled ? null : _onCancelUpload,
        onReuploadFile: _disabled ? null : _onReupload,
        files: [
          if (_hasSample) _sampleFile(),
          for (final upload in _uploads) _uploadFile(upload),
        ],
      ),
    };
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SDGANumbers.spacingXL,
        children: [input, buildHintText(l10n.fileUploadSimulateHint)],
      ),
    );
  }

  String _typeLabel(_Type type) => switch (type) {
    _Type.single => l10n.fileUploadSingle,
    _Type.multiple => l10n.fileUploadMultiple,
  };

  String _statusLabel(_Status status) => switch (status) {
    _Status.success => l10n.fileUploadStatusSuccess,
    _Status.uploading => l10n.fileUploadStatusUploading,
    _Status.error => l10n.fileUploadStatusError,
  };

  @override
  List<Widget> buildProperties() {
    return [
      buildSelectionProperty(
        title: l10n.fileUploadType,
        value: _typeLabel(_type),
        values: _Type.values,
        getText: _typeLabel,
        onSelected: (item) => setState(() {
          _type = item;
          // The single input shows one file: keep the newest upload only.
          if (item == _Type.single && _uploads.length > 1) {
            _uploads.removeRange(0, _uploads.length - 1);
          }
        }),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: SDGANumbers.spacingLG,
          vertical: SDGANumbers.spacingSM,
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: SDGAButton(
            style: SDGAButtonStyle.secondary,
            size: SDGAWidgetSize.medium,
            leadingIcon: const Icon(SDGAIconsStroke.cloudUpload),
            onPressed: _disabled ? null : _startUpload,
            child: Text(l10n.fileUploadSimulate),
          ),
        ),
      ),
      buildSwitchProperty(
        title: l10n.fileUploadShowProgress,
        value: _showProgress,
        onChanged: (value) => setState(() => _showProgress = value),
      ),
      buildSwitchProperty(
        title: l10n.propDisabled,
        value: _disabled,
        onChanged: (value) => setState(() => _disabled = value),
      ),
      buildSwitchProperty(
        title: l10n.fileUploadHasFile,
        value: _hasSample,
        onChanged: (value) => setState(() {
          _hasSample = value;
          // In the single input, the sample file replaces the uploads.
          if (value && _type == _Type.single) {
            _uploads.clear();
            _stopTimer();
          }
        }),
      ),
      if (_hasSample)
        buildSelectionProperty(
          title: l10n.fileUploadStatus,
          value: _statusLabel(_status),
          values: _Status.values,
          getText: _statusLabel,
          onSelected: (item) => setState(() => _status = item),
        ),
    ];
  }
}
