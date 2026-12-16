import 'package:example/example.dart';
import 'package:example/foundations/text_style_tokens.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

enum _Category { display, text }

enum _Weight { all, regular, medium, semiBold, bold }

/// The SDGATextStyles scale with sample text in the app's language.
class TypographyPage extends BaseComponentsPage {
  const TypographyPage({super.key});

  @override
  State<TypographyPage> createState() => _TypographyPageState();
}

class _TypographyPageState extends BaseComponentsPageState<TypographyPage> {
  _Category _category = _Category.text;
  _Weight _weight = _Weight.regular;
  bool _paragraph = false;

  @override
  bool get wrapWithFill => false;

  bool _matches(String name) {
    final bool display = name.startsWith('display');
    if (display != (_category == _Category.display)) return false;
    return switch (_weight) {
      _Weight.all => true,
      _Weight.regular => name.endsWith('Regular'),
      _Weight.medium => name.endsWith('Medium'),
      _Weight.semiBold => name.endsWith('SemiBold'),
      _Weight.bold => name.endsWith('Bold') && !name.endsWith('SemiBold'),
    };
  }

  static String _number(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(1);

  @override
  Widget buildContent() {
    final colors = SDGAColorScheme.of(context);
    final String sample = _paragraph
        ? l10n.typographySampleTextParagraph
        : l10n.typographySampleTextShort;
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final token in textStyleTokens.where((t) => _matches(t.name)))
            Padding(
              padding: const EdgeInsets.only(bottom: SDGANumbers.spacing3XL),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: SDGANumbers.spacingMD,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        token.name,
                        textDirection: TextDirection.ltr,
                        style: SDGATextStyles.textExtraSmallSemiBold.copyWith(
                          color: colors.texts.primary,
                        ),
                      ),
                      Text(
                        l10n.typographyMetrics(
                          _number(token.style.fontSize!),
                          _number(
                            token.style.fontSize! * (token.style.height ?? 1),
                          ),
                        ),
                        style: SDGATextStyles.textExtraSmallRegular.copyWith(
                          color: colors.texts.secondaryParagraph,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: SDGANumbers.spacingXS),
                  Text(
                    sample,
                    style: token.style.copyWith(
                      color: colors.texts.defaultColor,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildSelectionProperty(
        title: l10n.typographyCategory,
        value: _categoryLabel(_category),
        values: _Category.values,
        getText: _categoryLabel,
        onSelected: (value) => setState(() => _category = value),
      ),
      buildSelectionProperty(
        title: l10n.typographyWeight,
        value: _weightLabel(_weight),
        values: _Weight.values,
        getText: _weightLabel,
        onSelected: (value) => setState(() => _weight = value),
      ),
      buildSelectionProperty(
        title: l10n.typographySample,
        value: _paragraph
            ? l10n.typographySampleParagraph
            : l10n.typographySampleShort,
        values: const [false, true],
        getText: (paragraph) => paragraph
            ? l10n.typographySampleParagraph
            : l10n.typographySampleShort,
        onSelected: (value) => setState(() => _paragraph = value),
      ),
    ];
  }

  String _categoryLabel(_Category category) => switch (category) {
    _Category.display => l10n.typographyDisplay,
    _Category.text => l10n.typographyText,
  };

  String _weightLabel(_Weight weight) => switch (weight) {
    _Weight.all => l10n.typographyAll,
    _Weight.regular => l10n.typographyRegular,
    _Weight.medium => l10n.typographyMedium,
    _Weight.semiBold => l10n.typographySemiBold,
    _Weight.bold => l10n.typographyBold,
  };
}
