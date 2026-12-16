import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

extension on SDGASpinnerSizes {
  String label(AppLocalizations l10n) => l10n.loadingSizeWithPx(switch (this) {
    SDGASpinnerSizes.tiny => l10n.loadingSizeTiny,
    SDGASpinnerSizes.extraSmall => l10n.optExtraSmall,
    SDGASpinnerSizes.small => l10n.optSmall,
    SDGASpinnerSizes.medium => l10n.optMedium,
    SDGASpinnerSizes.large => l10n.optLarge,
    SDGASpinnerSizes.extraLarge => l10n.optExtraLarge,
    SDGASpinnerSizes.huge => l10n.loadingSizeHuge,
  }, size.round());
}

class SpinnersPage extends BaseComponentsPage {
  const SpinnersPage({super.key});

  @override
  State<SpinnersPage> createState() => _SpinnersPageState();
}

class _SpinnersPageState extends BaseComponentsPageState<SpinnersPage> {
  SDGAWidgetStyle _style = SDGAWidgetStyle.brand;
  SDGASpinnerSizes _size = SDGASpinnerSizes.huge;
  bool _showLabel = true;

  @override
  Key? get contentKey => ValueKey(_style);

  @override
  Color? get backgroundColor => _style == SDGAWidgetStyle.onColor
      ? SDGAColorScheme.of(context).backgrounds.saFlag
      : null;

  @override
  Widget buildContent() {
    final colors = SDGAColorScheme.of(context);
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SDGASpinner(style: _style, size: _size),
          if (_showLabel) ...[
            const SizedBox(height: SDGANumbers.spacingLG),
            Text(
              l10n.loadingLabel,
              textAlign: TextAlign.center,
              style: SDGATextStyles.textSmallMedium.copyWith(
                color: _style == SDGAWidgetStyle.onColor
                    ? colors.texts.onColorPrimary
                    : colors.texts.secondaryParagraph,
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildSelectionProperty(
        title: l10n.propStyle,
        value: _style.label(l10n),
        values: SDGAWidgetStyle.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _style = item),
      ),
      buildSelectionProperty(
        title: l10n.propSize,
        value: _size.label(l10n),
        values: SDGASpinnerSizes.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _size = item),
      ),
      buildSwitchProperty(
        title: l10n.propLabel,
        value: _showLabel,
        onChanged: (v) => setState(() => _showLabel = v),
      ),
    ];
  }
}
