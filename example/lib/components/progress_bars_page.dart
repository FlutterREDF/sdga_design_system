import 'dart:async';

import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

enum _Status {
  none,
  success,
  error;

  String label(AppLocalizations l10n) => switch (this) {
    _Status.none => l10n.progressStatusNone,
    _Status.success => l10n.progressStatusSuccess,
    _Status.error => l10n.progressStatusError,
  };

  String helper(AppLocalizations l10n) => switch (this) {
    _Status.none => l10n.progressHelperNone,
    _Status.success => l10n.progressHelperSuccess,
    _Status.error => l10n.progressHelperError,
  };
}

class ProgressBarsPage extends BaseComponentsPage {
  const ProgressBarsPage({super.key});

  @override
  State<ProgressBarsPage> createState() => _ProgressBarsPageState();
}

class _ProgressBarsPageState extends BaseComponentsPageState<ProgressBarsPage> {
  double _value = 0.4;
  SDGAWidgetStyle _style = SDGAWidgetStyle.brand;
  SDGAWidgetSize _size = SDGAWidgetSize.large;
  _Status _status = _Status.none;
  bool _indeterminate = false;
  bool _showLabel = true;
  bool _showHelper = true;
  bool _showPercentage = true;
  Timer? _upload;

  @override
  void dispose() {
    _upload?.cancel();
    super.dispose();
  }

  /// Fills the bar over two seconds, then marks the upload complete.
  void _simulateUpload() {
    _upload?.cancel();
    setState(() {
      _indeterminate = false;
      _status = _Status.none;
      _value = 0;
    });
    _upload = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      setState(() {
        _value = (_value + 0.05).clamp(0.0, 1.0);
        if (_value >= 1) {
          _status = _Status.success;
          timer.cancel();
        }
      });
    });
  }

  // The preview caps its width with a ConstrainedBox, whose intrinsic
  // height (used to fill the pane) is measured at the full pane width,
  // where the text wraps less: lay it out at its natural height instead.
  @override
  bool get wrapWithFill => false;

  @override
  Widget buildContent() {
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SDGAProgressBar(
              value: _indeterminate ? null : _value,
              style: _style,
              size: _size,
              success: _status == _Status.success,
              error: _status == _Status.error,
              showPercentage: _showPercentage,
              labelText: _showLabel ? l10n.progressLabel : null,
              helperText: _showHelper ? _status.helper(l10n) : null,
            ),
          ),
          const SizedBox(height: SDGANumbers.spacing3XL),
          SDGAButton(
            style: SDGAButtonStyle.secondary,
            size: SDGAWidgetSize.small,
            leadingIcon: const Icon(SDGAIconsStroke.cloudUpload),
            onPressed: _simulateUpload,
            child: Text(l10n.progressSimulate),
          ),
        ],
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildSwitchProperty(
        title: l10n.progressPropIndeterminate,
        value: _indeterminate,
        onChanged: (v) => setState(() => _indeterminate = v),
      ),
      if (!_indeterminate)
        buildSliderProperty(
          title: l10n.propValue,
          value: _value,
          divisions: 20,
          format: (v) => l10n.progressPercent((v * 100).round()),
          onChanged: (v) => setState(() {
            _upload?.cancel();
            _value = v;
          }),
        ),
      buildSelectionProperty(
        title: l10n.propStyle,
        value: _style.label(l10n),
        values: const [SDGAWidgetStyle.brand, SDGAWidgetStyle.neutral],
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _style = item),
      ),
      buildSelectionProperty(
        title: l10n.propSize,
        value: _size.label(l10n),
        values: SDGAWidgetSize.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _size = item),
      ),
      buildSelectionProperty(
        title: l10n.progressPropStatus,
        value: _status.label(l10n),
        values: _Status.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _status = item),
      ),
      buildSwitchProperty(
        title: l10n.propLabel,
        value: _showLabel,
        onChanged: (v) => setState(() => _showLabel = v),
      ),
      buildSwitchProperty(
        title: l10n.propHelperText,
        value: _showHelper,
        onChanged: (v) => setState(() => _showHelper = v),
      ),
      buildSwitchProperty(
        title: l10n.progressPropPercentage,
        value: _showPercentage,
        onChanged: (v) => setState(() => _showPercentage = v),
      ),
    ];
  }
}
