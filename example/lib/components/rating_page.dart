import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

class RatingPage extends BaseComponentsPage {
  const RatingPage({super.key});

  @override
  State<RatingPage> createState() => _RatingPageState();
}

class _RatingPageState extends BaseComponentsPageState<RatingPage> {
  SDGAWidgetSize _size = SDGAWidgetSize.large;
  bool _allowFractions = true;
  bool _useBrandColors = false;
  bool _interactive = true;
  double _rating = 3.5;

  String get _value => _rating == _rating.roundToDouble()
      ? '${_rating.round()}'
      : _rating.toStringAsFixed(1);

  @override
  Widget buildContent() {
    final colors = SDGAColorScheme.of(context);
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.ratingPrompt,
            textAlign: TextAlign.center,
            style: SDGATextStyles.textLargeSemiBold.copyWith(
              color: colors.texts.defaultColor,
            ),
          ),
          const SizedBox(height: SDGANumbers.spacingXL),
          SDGARatingBar(
            focusNode: focusNode,
            size: _size,
            value: _rating,
            allowFractions: _allowFractions,
            useBrandColors: _useBrandColors,
            onChanged: _interactive
                ? (rating) => setState(() => _rating = rating)
                : null,
          ),
          const SizedBox(height: SDGANumbers.spacingMD),
          Text(
            l10n.ratingValue(_value),
            style: SDGATextStyles.textSmallMedium.copyWith(
              color: colors.texts.primaryParagraph,
            ),
          ),
          if (_interactive) ...[
            const SizedBox(height: SDGANumbers.spacingXL),
            buildHintText(l10n.ratingKeyboardHint),
          ],
        ],
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildFocusProperty(),
      buildSelectionProperty(
        title: l10n.propSize,
        value: _size.label(l10n),
        values: SDGAWidgetSize.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _size = item),
      ),
      buildSliderProperty(
        title: l10n.propValue,
        value: _rating,
        min: 0,
        max: 5,
        divisions: 10,
        format: (v) => v.toStringAsFixed(1),
        onChanged: (v) => setState(() {
          _rating = _allowFractions ? v : v.roundToDouble();
        }),
      ),
      buildSwitchProperty(
        title: l10n.ratingFractions,
        value: _allowFractions,
        onChanged: (v) => setState(() {
          _allowFractions = v;
          if (!v) _rating = _rating.roundToDouble();
        }),
      ),
      buildSwitchProperty(
        title: l10n.ratingBrandColors,
        value: _useBrandColors,
        onChanged: (v) => setState(() => _useBrandColors = v),
      ),
      buildSwitchProperty(
        title: l10n.ratingInteractive,
        value: _interactive,
        onChanged: (v) => setState(() => _interactive = v),
      ),
    ];
  }
}
