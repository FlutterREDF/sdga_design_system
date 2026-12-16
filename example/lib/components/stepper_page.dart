import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// The steps (title, description) of a sample government service request,
/// shared by the stepper demos.
List<(String, String)> demoServiceSteps(AppLocalizations l10n) => [
  (l10n.serviceStepPersonalTitle, l10n.serviceStepPersonalDescription),
  (l10n.serviceStepAddressTitle, l10n.serviceStepAddressDescription),
  (l10n.serviceStepDocumentsTitle, l10n.serviceStepDocumentsDescription),
  (l10n.serviceStepPaymentTitle, l10n.serviceStepPaymentDescription),
  (l10n.serviceStepReviewTitle, l10n.serviceStepReviewDescription),
  (l10n.serviceStepDoneTitle, l10n.serviceStepDoneDescription),
];

/// Back and Next buttons that move a stepper demo between its steps.
Widget buildStepButtons({
  required AppLocalizations l10n,
  required int current,
  required int count,
  required ValueChanged<int> onChanged,
  FocusNode? focusNode,
  bool onColor = false,
}) {
  return Wrap(
    spacing: SDGANumbers.spacingMD,
    runSpacing: SDGANumbers.spacingMD,
    alignment: WrapAlignment.center,
    children: [
      SDGAButton(
        focusNode: focusNode,
        style: SDGAButtonStyle.secondary,
        size: SDGAWidgetSize.small,
        onColor: onColor,
        onPressed: current > 0 ? () => onChanged(current - 1) : null,
        child: Text(l10n.stepBack),
      ),
      SDGAButton(
        style: SDGAButtonStyle.secondary,
        size: SDGAWidgetSize.small,
        onColor: onColor,
        onPressed: current < count - 1 ? () => onChanged(current + 1) : null,
        child: Text(l10n.stepNext),
      ),
    ],
  );
}

class StepperPage extends BaseComponentsPage {
  const StepperPage({super.key});

  @override
  State<StepperPage> createState() => _StepperPageState();
}

class _StepperPageState extends BaseComponentsPageState<StepperPage> {
  static const int _count = 5;

  SDGAStepperStyle _style = SDGAStepperStyle.circle;
  Axis _axis = Axis.vertical;
  bool _canPressCompletedSteps = true;
  bool _canPressUpcomingSteps = false;
  bool _showTitle = true;
  bool _interactive = true;
  bool _showDescription = true;
  bool _enableAnimations = true;
  int _currentStep = 2;
  int _selectedStep = 2;

  @override
  Widget buildContent() {
    final steps = demoServiceSteps(l10n).take(_count);
    final Widget stepper = SDGAStepper(
      style: _style,
      direction: _axis,
      enableAnimations: _enableAnimations,
      canPressCompletedSteps: _canPressCompletedSteps,
      canPressUpcomingSteps: _canPressUpcomingSteps,
      currentStepIndex: _currentStep,
      selectedStepIndex: _selectedStep,
      onStepSelected: _interactive
          ? (step) => setState(() => _selectedStep = step)
          : null,
      steps: [
        for (final (title, description) in steps)
          SDGAStep(
            title: _showTitle ? title : null,
            description: _showDescription ? description : null,
          ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SDGANumbers.spacingXL),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_axis == Axis.horizontal)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: SDGANumbers.spacingLG,
              ),
              child: stepper,
            )
          else
            stepper,
          const SizedBox(height: SDGANumbers.spacingXL),
          buildStepButtons(
            l10n: l10n,
            focusNode: focusNode,
            current: _currentStep,
            count: _count,
            onChanged: (step) => setState(() {
              _currentStep = step;
              _selectedStep = step;
            }),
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
        title: l10n.propOrientation,
        value: _axis.label(l10n),
        values: Axis.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _axis = item),
      ),
      buildSelectionProperty(
        title: l10n.propStyle,
        value: _styleLabel(_style),
        values: SDGAStepperStyle.values,
        getText: _styleLabel,
        onSelected: (item) => setState(() => _style = item),
      ),
      buildSwitchProperty(
        title: l10n.stepperShowTitle,
        value: _showTitle,
        onChanged: (v) => setState(() => _showTitle = v),
      ),
      buildSwitchProperty(
        title: l10n.stepperShowDescription,
        value: _showDescription,
        onChanged: (v) => setState(() => _showDescription = v),
      ),
      buildSwitchProperty(
        title: l10n.stepperAnimations,
        value: _enableAnimations,
        onChanged: (v) => setState(() => _enableAnimations = v),
      ),
      buildSwitchProperty(
        title: l10n.propInteractive,
        value: _interactive,
        onChanged: (v) => setState(() => _interactive = v),
      ),
      if (_interactive) ...[
        buildSwitchProperty(
          title: l10n.stepperCompletedSteps,
          value: _canPressCompletedSteps,
          onChanged: (v) => setState(() => _canPressCompletedSteps = v),
        ),
        buildSwitchProperty(
          title: l10n.stepperUpcomingSteps,
          value: _canPressUpcomingSteps,
          onChanged: (v) => setState(() => _canPressUpcomingSteps = v),
        ),
      ],
    ];
  }

  String _styleLabel(SDGAStepperStyle style) => switch (style) {
    SDGAStepperStyle.circle => l10n.stepperStyleCircle,
    SDGAStepperStyle.dot => l10n.stepperStyleDot,
  };
}
