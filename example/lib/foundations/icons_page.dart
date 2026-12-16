import 'package:example/example.dart';
import 'package:example/foundations/icon_tokens.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

enum _IconColor { defaultColor, brand, success, warning, error, info }

/// A selection of the sdga_icons icons, in both styles.
class IconsPage extends BaseComponentsPage {
  const IconsPage({super.key});

  @override
  State<IconsPage> createState() => _IconsPageState();
}

class _IconsPageState extends BaseComponentsPageState<IconsPage> {
  final TextEditingController _filter = TextEditingController();
  bool _solid = false;
  double _size = 24;
  _IconColor _color = _IconColor.defaultColor;
  bool _showNames = true;

  @override
  bool get wrapWithFill => false;

  @override
  void initState() {
    super.initState();
    _filter.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _filter.dispose();
    super.dispose();
  }

  Color _resolve(SDGAColorScheme colors) => switch (_color) {
    _IconColor.defaultColor => colors.icons.defaultColor,
    _IconColor.brand => colors.icons.primary,
    _IconColor.success => colors.icons.success,
    _IconColor.warning => colors.icons.warning,
    _IconColor.error => colors.icons.error,
    _IconColor.info => colors.icons.info,
  };

  @override
  Widget buildContent() {
    final colors = SDGAColorScheme.of(context);
    final String query = _filter.text.trim().toLowerCase();
    final icons = iconTokens
        .where((icon) => icon.name.toLowerCase().contains(query))
        .toList();
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          buildHintText(l10n.iconsHint(iconTokens.length)),
          const SizedBox(height: SDGANumbers.spacingXL),
          SDGATextField(
            controller: _filter,
            focusNode: focusNode,
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            decoration: SDGAInputDecoration(
              size: SDGAInputSize.medium,
              label: SDGALabel(l10n.iconsSearchLabel),
              hintText: l10n.iconsSearchHint,
              prefixIcon: const Icon(SDGAIconsStroke.search01),
            ),
          ),
          const SizedBox(height: SDGANumbers.spacing3XL),
          if (icons.isEmpty) buildHintText(l10n.iconsNoResults),
          Wrap(
            spacing: SDGANumbers.spacingMD,
            runSpacing: SDGANumbers.spacingMD,
            children: [
              for (final icon in icons)
                Tooltip(
                  message: icon.name,
                  child: SizedBox(
                    width: _showNames ? 108 : _size + 24,
                    child: Column(
                      children: [
                        SizedBox(
                          height: _size + 16,
                          child: Center(
                            child: Icon(
                              _solid ? icon.solid : icon.stroke,
                              size: _size,
                              color: _resolve(colors),
                              semanticLabel: icon.name,
                            ),
                          ),
                        ),
                        if (_showNames)
                          Text(
                            icon.name,
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.ltr,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: SDGATextStyles.textExtraSmallRegular
                                .copyWith(
                                  color: colors.texts.secondaryParagraph,
                                ),
                          ),
                      ],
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
      buildFocusProperty(),
      buildSelectionProperty(
        title: l10n.iconsStyle,
        value: _solid ? l10n.iconsSolid : l10n.iconsStroke,
        values: const [false, true],
        getText: (solid) => solid ? l10n.iconsSolid : l10n.iconsStroke,
        onSelected: (solid) => setState(() => _solid = solid),
      ),
      buildSelectionProperty(
        title: l10n.propSize,
        value: '${_size.round()}',
        values: const [16.0, 20.0, 24.0, 32.0, 48.0],
        getText: (size) => '${size.round()}',
        onSelected: (size) => setState(() => _size = size),
      ),
      buildSelectionProperty(
        title: l10n.iconsColor,
        value: _colorLabel(_color),
        values: _IconColor.values,
        getText: _colorLabel,
        onSelected: (color) => setState(() => _color = color),
      ),
      buildSwitchProperty(
        title: l10n.iconsShowNames,
        value: _showNames,
        onChanged: (value) => setState(() => _showNames = value),
      ),
    ];
  }

  String _colorLabel(_IconColor color) => switch (color) {
    _IconColor.defaultColor => l10n.iconsColorDefault,
    _IconColor.brand => l10n.optBrand,
    _IconColor.success => l10n.optSuccess,
    _IconColor.warning => l10n.optWarning,
    _IconColor.error => l10n.optError,
    _IconColor.info => l10n.optInfo,
  };
}
