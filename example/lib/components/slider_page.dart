import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

class SliderPage extends BaseComponentsPage {
  const SliderPage({super.key});

  @override
  State<SliderPage> createState() => _SliderPageState();
}

class _SliderPageState extends BaseComponentsPageState<SliderPage> {
  double _value = 40;
  RangeValues _range = const RangeValues(200, 700);
  SDGAWidgetSize _size = SDGAWidgetSize.small;
  bool _isRange = false;
  bool _discrete = false;
  bool _showLabel = true;
  bool _showHelper = true;
  bool _showValue = true;
  bool _disabled = false;

  String _percent(double value) => l10n.sliderPercent('${value.round()}');

  /// "⃁ 200": the Riyal sign on the left of the number in both languages.
  String _price(double value) => SDGAAmount.formatWithSymbol(value.round());

  @override
  Widget buildContent() {
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: _isRange
            ? SDGARangeSlider(
                size: _size,
                labelText: _showLabel ? l10n.sliderPriceRange : null,
                helperText: _showHelper ? l10n.sliderPriceHelper : null,
                showValues: _showValue,
                min: 0,
                max: 1000,
                divisions: _discrete ? 10 : null,
                labels: RangeLabels(_price(_range.start), _price(_range.end)),
                valueFormatter: _price,
                semanticFormatterCallback: (value) =>
                    SDGAAmount.semanticsLabelOf(context, value.round()),
                values: _range,
                onChanged: _disabled
                    ? null
                    : (values) => setState(() => _range = values),
              )
            : SDGASlider(
                focusNode: focusNode,
                size: _size,
                labelText: _showLabel ? l10n.sliderVolume : null,
                helperText: _showHelper ? l10n.sliderVolumeHelper : null,
                showValue: _showValue,
                min: 0,
                max: 100,
                divisions: _discrete ? 10 : null,
                label: _percent(_value),
                valueFormatter: _percent,
                value: _value,
                onChanged: _disabled
                    ? null
                    : (value) => setState(() => _value = value),
              ),
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      if (!_isRange) buildFocusProperty(),
      buildSwitchProperty(
        title: l10n.sliderRange,
        value: _isRange,
        onChanged: (v) => setState(() => _isRange = v),
      ),
      buildSelectionProperty(
        title: l10n.propSize,
        value: _size.label(l10n),
        // The DGA slider comes in small and medium only.
        values: const [SDGAWidgetSize.small, SDGAWidgetSize.medium],
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _size = item),
      ),
      buildSwitchProperty(
        title: l10n.sliderDiscrete,
        value: _discrete,
        onChanged: (v) => setState(() => _discrete = v),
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
        title: l10n.sliderShowValue,
        value: _showValue,
        onChanged: (v) => setState(() => _showValue = v),
      ),
      buildSwitchProperty(
        title: l10n.propDisabled,
        value: _disabled,
        onChanged: (v) => setState(() => _disabled = v),
      ),
    ];
  }
}
