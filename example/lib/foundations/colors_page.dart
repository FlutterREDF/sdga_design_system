import 'package:example/example.dart';
import 'package:example/foundations/color_tokens.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

enum _View { tokens, palettes }

/// The SDGAColorScheme tokens of the current theme, and the SDGAColors
/// palettes.
class ColorsPage extends BaseComponentsPage {
  const ColorsPage({super.key});

  @override
  State<ColorsPage> createState() => _ColorsPageState();
}

class _ColorsPageState extends BaseComponentsPageState<ColorsPage> {
  _View _view = _View.tokens;
  String _group = colorTokenGroups.first.group;

  @override
  bool get wrapWithFill => false;

  List<({String name, SDGAColor color})> _palettes() => [
    (name: l10n.colorsPalettePrimary, color: SDGAColors.primary),
    (name: l10n.colorsPaletteGold, color: SDGAColors.secondaryGold),
    (name: l10n.colorsPaletteLavender, color: SDGAColors.tertiaryLavender),
    (name: l10n.colorsPaletteNeutral, color: SDGAColors.neutral),
    (name: l10n.colorsPaletteRed, color: SDGAColors.red),
    (name: l10n.colorsPaletteBlue, color: SDGAColors.blue),
    (name: l10n.colorsPaletteGreen, color: SDGAColors.green),
    (name: l10n.colorsPaletteYellow, color: SDGAColors.yellow),
  ];

  @override
  Widget buildContent() {
    final colors = SDGAColorScheme.of(context);
    final Widget body;
    if (_view == _View.tokens) {
      final group = colorTokenGroups.firstWhere((g) => g.group == _group);
      body = Wrap(
        spacing: SDGANumbers.spacingLG,
        runSpacing: SDGANumbers.spacingLG,
        children: [
          for (final token in group.tokens)
            _Swatch(name: token.name, color: token.of(colors)),
        ],
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final palette in _palettes()) ...[
            Text(
              palette.name,
              style: SDGATextStyles.textMediumSemiBold.copyWith(
                color: colors.texts.defaultColor,
              ),
            ),
            const SizedBox(height: SDGANumbers.spacingMD),
            Wrap(
              spacing: SDGANumbers.spacingSM,
              runSpacing: SDGANumbers.spacingSM,
              children: [
                for (final shade in const [
                  25,
                  50,
                  100,
                  200,
                  300,
                  400,
                  500,
                  600,
                  700,
                  800,
                  900,
                  950,
                ])
                  _Shade(shade: shade, color: palette.color[shade]!),
              ],
            ),
            const SizedBox(height: SDGANumbers.spacing3XL),
          ],
        ],
      );
    }
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          buildHintText(
            _view == _View.tokens
                ? l10n.colorsTokensHint
                : l10n.colorsPalettesHint,
          ),
          const SizedBox(height: SDGANumbers.spacingXL),
          body,
        ],
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildSelectionProperty(
        title: l10n.colorsView,
        value: _viewLabel(_view),
        values: _View.values,
        getText: _viewLabel,
        onSelected: (view) => setState(() => _view = view),
      ),
      if (_view == _View.tokens)
        buildSelectionProperty(
          title: l10n.colorsGroup,
          value: _group,
          values: [for (final g in colorTokenGroups) g.group],
          getText: (group) => group,
          onSelected: (group) => setState(() => _group = group),
        ),
    ];
  }

  String _viewLabel(_View view) => switch (view) {
    _View.tokens => l10n.colorsViewTokens,
    _View.palettes => l10n.colorsViewPalettes,
  };
}

String _hex(Color color) =>
    '#${color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';

class _Swatch extends StatelessWidget {
  const _Swatch({required this.name, required this.color});

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = SDGAColorScheme.of(context);
    return SizedBox(
      width: 156,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(SDGANumbers.radiusMedium),
              border: Border.all(color: colors.borders.neutralSecondary),
            ),
          ),
          const SizedBox(height: SDGANumbers.spacingXS),
          // Token names and hex values are code: always left to right.
          Directionality(
            textDirection: TextDirection.ltr,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  name,
                  style: SDGATextStyles.textExtraSmallMedium.copyWith(
                    color: colors.texts.defaultColor,
                  ),
                ),
                Text(
                  _hex(color),
                  style: SDGATextStyles.textExtraSmallRegular.copyWith(
                    color: colors.texts.secondaryParagraph,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Shade extends StatelessWidget {
  const _Shade({required this.shade, required this.color});

  final int shade;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final bool dark =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark;
    return Tooltip(
      message: _hex(color),
      child: Container(
        width: 64,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(SDGANumbers.radiusMedium),
          border: Border.all(
            color: SDGAColorScheme.of(context).borders.neutralSecondary,
          ),
        ),
        child: Text(
          '$shade',
          style: SDGATextStyles.textExtraSmallMedium.copyWith(
            color: dark ? SDGAColors.white : SDGAColors.black,
          ),
        ),
      ),
    );
  }
}
