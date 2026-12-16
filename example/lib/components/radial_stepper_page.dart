import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

class RadialStepperPage extends BaseComponentsPage {
  const RadialStepperPage({super.key});

  @override
  State<RadialStepperPage> createState() => _RadialStepperPageState();
}

class _RadialStepperPageState
    extends BaseComponentsPageState<RadialStepperPage> {
  int _current = 0;
  int _count = 4;
  SDGAWidgetStyle _style = SDGAWidgetStyle.brand;
  SDGARadialStepperSize _size = SDGARadialStepperSize.medium;
  bool _showStepCount = true;
  bool _title = true;
  bool _description = true;
  bool _previous = true;
  bool _next = true;

  @override
  Color? get backgroundColor => _style == SDGAWidgetStyle.onColor
      ? SDGAColorScheme.of(context).backgrounds.saFlag
      : null;

  String _sizeLabel(SDGARadialStepperSize size) {
    final String name = switch (size) {
      SDGARadialStepperSize.extraSmall => l10n.optExtraSmall,
      SDGARadialStepperSize.small => l10n.optSmall,
      SDGARadialStepperSize.medium => l10n.optMedium,
      SDGARadialStepperSize.large => l10n.optLarge,
      SDGARadialStepperSize.extraLarge => l10n.optExtraLarge,
    };
    return l10n.radialStepperSizeOption(name, size.diameter.round());
  }

  @override
  Widget buildContent() {
    final steps = demoServiceSteps(l10n);
    final bool onColor = _style == SDGAWidgetStyle.onColor;
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SDGARadialStepper(
            currentStepIndex: _current,
            stepCount: _count,
            style: _style,
            size: _size,
            showStepCount: _showStepCount,
            title: _title ? Text(steps[_current].$1) : null,
            description: _description ? Text(steps[_current].$2) : null,
            previousStep: _previous && _current > 0
                ? Text(l10n.radialStepperPreviousLabel(steps[_current - 1].$1))
                : null,
            nextStep: _next && _current < _count - 1
                ? Text(l10n.radialStepperNextLabel(steps[_current + 1].$1))
                : null,
          ),
          const SizedBox(height: SDGANumbers.spacingXL),
          buildStepButtons(
            l10n: l10n,
            focusNode: focusNode,
            onColor: onColor,
            current: _current,
            count: _count,
            onChanged: (step) => setState(() => _current = step),
          ),
        ],
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildFocusProperty(),
      buildSelectionProperty(
        title: l10n.propSteps,
        value: '$_count',
        values: const [1, 2, 3, 4, 5, 6],
        getText: (item) => '$item',
        onSelected: (item) => setState(() {
          _count = item;
          if (_current >= _count) _current = _count - 1;
        }),
      ),
      buildSelectionProperty(
        title: l10n.propStyle,
        value: _style.label(l10n),
        values: SDGAWidgetStyle.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _style = item),
      ),
      buildSelectionProperty(
        title: l10n.propSize,
        value: _sizeLabel(_size),
        values: SDGARadialStepperSize.values,
        getText: _sizeLabel,
        onSelected: (item) => setState(() => _size = item),
      ),
      buildSwitchProperty(
        title: l10n.radialStepperShowCount,
        value: _showStepCount,
        onChanged: (v) => setState(() => _showStepCount = v),
      ),
      buildSwitchProperty(
        title: l10n.propTitle,
        value: _title,
        onChanged: (v) => setState(() => _title = v),
      ),
      buildSwitchProperty(
        title: l10n.propDescription,
        value: _description,
        onChanged: (v) => setState(() => _description = v),
      ),
      buildSwitchProperty(
        title: l10n.radialStepperPrevious,
        value: _previous,
        onChanged: (v) => setState(() => _previous = v),
      ),
      buildSwitchProperty(
        title: l10n.radialStepperNext,
        value: _next,
        onChanged: (v) => setState(() => _next = v),
      ),
    ];
  }
}
