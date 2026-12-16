import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

extension on SDGACircularProgressBarStyle {
  String label(AppLocalizations l10n) => switch (this) {
    SDGACircularProgressBarStyle.primary => l10n.optPrimary,
    SDGACircularProgressBarStyle.neutral => l10n.optNeutral,
    SDGACircularProgressBarStyle.success => l10n.optSuccess,
    SDGACircularProgressBarStyle.error => l10n.optError,
  };
}

extension on SDGACircularProgressBarSize {
  String label(AppLocalizations l10n) => l10n.loadingSizeWithPx(switch (this) {
    SDGACircularProgressBarSize.extraSmall => l10n.optExtraSmall,
    SDGACircularProgressBarSize.small => l10n.optSmall,
    SDGACircularProgressBarSize.medium => l10n.optMedium,
    SDGACircularProgressBarSize.large => l10n.optLarge,
    SDGACircularProgressBarSize.extraLarge => l10n.optExtraLarge,
  }, diameter.round());
}

class CircularProgressBarPage extends BaseComponentsPage {
  const CircularProgressBarPage({super.key});

  @override
  State<CircularProgressBarPage> createState() =>
      _CircularProgressBarPageState();
}

class _CircularProgressBarPageState
    extends BaseComponentsPageState<CircularProgressBarPage> {
  double _value = 0.65;
  bool _indeterminate = false;
  SDGACircularProgressBarStyle _style = SDGACircularProgressBarStyle.primary;
  SDGACircularProgressBarSize _size = SDGACircularProgressBarSize.extraLarge;
  bool _showLabel = true;
  bool _caption = true;

  @override
  Widget buildContent() {
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: SDGACircularProgressBar(
        value: _indeterminate ? null : _value,
        style: _style,
        size: _size,
        showLabel: _showLabel,
        caption: _caption && _size.supportsCaption
            ? Text(l10n.circularCaption)
            : null,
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
          onChanged: (v) => setState(() => _value = v),
        ),
      buildSelectionProperty(
        title: l10n.propStyle,
        value: _style.label(l10n),
        values: SDGACircularProgressBarStyle.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _style = item),
      ),
      buildSelectionProperty(
        title: l10n.propSize,
        value: _size.label(l10n),
        values: SDGACircularProgressBarSize.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _size = item),
      ),
      buildSwitchProperty(
        title: l10n.circularPropPercentage,
        value: _showLabel,
        onChanged: (v) => setState(() => _showLabel = v),
      ),
      buildSwitchProperty(
        title: l10n.circularPropCaption,
        value: _caption,
        onChanged: (v) => setState(() => _caption = v),
      ),
    ];
  }
}
