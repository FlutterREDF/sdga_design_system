import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

const List<({String name, List<BoxShadow> shadow})> _shadows = [
  (name: 'shadowXS', shadow: SDGAShadows.shadowXS),
  (name: 'shadowSmall', shadow: SDGAShadows.shadowSmall),
  (name: 'shadowMedium', shadow: SDGAShadows.shadowMedium),
  (name: 'shadowLarge', shadow: SDGAShadows.shadowLarge),
  (name: 'shadowXL', shadow: SDGAShadows.shadowXL),
  (name: 'shadow2XL', shadow: SDGAShadows.shadow2XL),
  (name: 'shadow3XL', shadow: SDGAShadows.shadow3XL),
  (name: 'shadowDrawer', shadow: SDGAShadows.shadowDrawer),
];

/// The SDGAShadows levels, each on a card.
class ShadowsPage extends BaseComponentsPage {
  const ShadowsPage({super.key});

  @override
  State<ShadowsPage> createState() => _ShadowsPageState();
}

class _ShadowsPageState extends BaseComponentsPageState<ShadowsPage> {
  bool _bodySurface = true;
  double _radius = SDGANumbers.radiusLarge;

  @override
  bool get wrapWithFill => false;

  @override
  Color? get backgroundColor => _bodySurface
      ? SDGAColorScheme.of(context).backgrounds.body
      : SDGAColorScheme.of(context).backgrounds.white;

  @override
  Widget buildContent() {
    final colors = SDGAColorScheme.of(context);
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacing3XL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          buildHintText(l10n.shadowsHint),
          const SizedBox(height: SDGANumbers.spacing3XL),
          Wrap(
            spacing: SDGANumbers.spacing4XL,
            runSpacing: SDGANumbers.spacing4XL,
            alignment: WrapAlignment.center,
            children: [
              for (final level in _shadows)
                Container(
                  width: 140,
                  height: 100,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(SDGANumbers.spacingMD),
                  decoration: BoxDecoration(
                    color: colors.backgrounds.card,
                    borderRadius: BorderRadius.circular(_radius),
                    boxShadow: level.shadow,
                  ),
                  child: Text(
                    level.name,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    style: SDGATextStyles.textSmallMedium.copyWith(
                      color: colors.texts.defaultColor,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildSelectionProperty(
        title: l10n.shadowsSurface,
        value: _bodySurface
            ? l10n.shadowsSurfaceBody
            : l10n.shadowsSurfaceWhite,
        values: const [true, false],
        getText: (body) =>
            body ? l10n.shadowsSurfaceBody : l10n.shadowsSurfaceWhite,
        onSelected: (body) => setState(() => _bodySurface = body),
      ),
      buildSliderProperty(
        title: l10n.shadowsRadius,
        value: _radius,
        max: 24,
        divisions: 6,
        format: (value) => value.round().toString(),
        onChanged: (value) => setState(() => _radius = value),
      ),
    ];
  }
}
