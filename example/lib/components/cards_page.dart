import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

enum _CardType { normal, expandable, selectable }

class CardsPage extends BaseComponentsPage {
  const CardsPage({super.key});

  @override
  State<CardsPage> createState() => _CardsPageState();
}

class _CardsPageState extends BaseComponentsPageState<CardsPage> {
  _CardType _type = _CardType.normal;
  SDGACardEffect _effect = SDGACardEffect.shadow;
  bool _showIcon = true;
  bool _showTitle = true;
  bool _showDescription = true;
  bool _showImage = false;
  bool _showCustomChild = false;
  bool _showPrimaryButton = true;
  bool _showSecondaryButton = true;
  bool _selected = false;
  bool _expanded = false;
  bool _disabled = false;

  @override
  Key? get contentKey => ValueKey(_type);

  @override
  bool get wrapWithFill => false;

  Widget _buildCustomChild() {
    final colors = SDGAColorScheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SDGANumbers.spacingXL,
          ),
          child: Wrap(
            spacing: SDGANumbers.spacingMD,
            runSpacing: SDGANumbers.spacingMD,
            children: [
              for (final label in [
                l10n.cardsTagPopular,
                l10n.cardsTagOnline,
                l10n.cardsTagFree,
              ])
                SDGATag(size: SDGATagSize.small, label: Text(label)),
            ],
          ),
        ),
        const SizedBox(height: SDGANumbers.spacing3XL),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SDGANumbers.spacingXL,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SDGARatingBar(
                size: SDGAWidgetSize.small,
                useBrandColors: false,
                value: 3.5,
              ),
              const SizedBox(height: SDGANumbers.spacingXS),
              Text(
                l10n.cardsReviews(12),
                style: SDGATextStyles.textExtraSmallRegular.copyWith(
                  color: colors.texts.secondaryParagraph,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget buildContent() {
    final Widget? title = _showTitle ? Text(l10n.cardsTitle) : null;
    final Widget? description = _showDescription
        ? Text(l10n.cardsDescription)
        : null;
    final Widget? image = _showImage
        ? Image.asset('assets/flag.jpeg', fit: BoxFit.cover)
        : null;
    final Widget? icon = _showIcon
        ? const SDGAFeaturedIcon(
            icon: Icon(SDGAIconsStroke.building03),
            circular: true,
            size: SDGAFeaturedIconSizes.large,
            color: SDGAWidgetColor.success,
            style: SDGAFeaturedIconStyle.light,
          )
        : null;
    final Widget? child = _showCustomChild || _type == _CardType.expandable
        ? _buildCustomChild()
        : null;

    final Widget result = switch (_type) {
      _CardType.normal => SDGACard(
        effect: _effect,
        icon: icon,
        image: image,
        title: title,
        enabled: !_disabled,
        description: description,
        padChildHorizontally: false,
        primaryAction: _showPrimaryButton
            ? SDGAButton(
                style: SDGAButtonStyle.primaryBrand,
                onPressed: _disabled ? null : () {},
                child: Text(l10n.cardsApply),
              )
            : null,
        secondaryAction: _showSecondaryButton
            ? SDGAButton(
                style: SDGAButtonStyle.secondaryOutline,
                onPressed: _disabled ? null : () {},
                child: Text(l10n.cardsDetails),
              )
            : null,
        child: child,
      ),
      _CardType.expandable => SDGACard.expandable(
        effect: _effect,
        icon: icon,
        image: image,
        title: title,
        description: description,
        padChildHorizontally: false,
        padExpandedChildHorizontally: false,
        expandedChild: child!,
        isExpanded: _expanded,
        onExpandedChanged: _disabled
            ? null
            : (value) => setState(() => _expanded = value),
      ),
      _CardType.selectable => SDGACard.selectable(
        focusNode: focusNode,
        effect: _effect,
        icon: icon,
        image: image,
        title: title,
        description: description,
        padChildHorizontally: false,
        isSelected: _selected,
        onSelectionChanged: _disabled
            ? null
            : (value) => setState(() => _selected = value),
        child: child,
      ),
    };
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: Padding(
        padding: const EdgeInsets.all(SDGANumbers.spacingXL),
        child: result,
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      if (_type == _CardType.selectable) buildFocusProperty(),
      buildSelectionProperty(
        title: l10n.propType,
        value: _typeLabel(_type),
        values: _CardType.values,
        getText: _typeLabel,
        onSelected: (item) => setState(() => _type = item),
      ),
      buildSelectionProperty(
        title: l10n.cardsEffect,
        value: _effectLabel(_effect),
        values: SDGACardEffect.values,
        getText: _effectLabel,
        onSelected: (item) => setState(() => _effect = item),
      ),
      _switch(l10n.propDisabled, _disabled, (v) => _disabled = v),
      if (_type == _CardType.selectable)
        _switch(l10n.propSelected, _selected, (v) => _selected = v),
      if (_type == _CardType.expandable)
        _switch(l10n.cardsExpanded, _expanded, (v) => _expanded = v),
      buildPropertySection(l10n.cardsContentSection),
      _switch(l10n.cardsShowImage, _showImage, (v) => _showImage = v),
      _switch(l10n.cardsShowIcon, _showIcon, (v) => _showIcon = v),
      _switch(l10n.cardsShowTitle, _showTitle, (v) => _showTitle = v),
      _switch(
        l10n.cardsShowDescription,
        _showDescription,
        (v) => _showDescription = v,
      ),
      if (_type != _CardType.expandable)
        _switch(
          l10n.cardsShowCustomContent,
          _showCustomChild,
          (v) => _showCustomChild = v,
        ),
      if (_type == _CardType.normal) ...[
        _switch(
          l10n.cardsPrimaryAction,
          _showPrimaryButton,
          (v) => _showPrimaryButton = v,
        ),
        _switch(
          l10n.cardsSecondaryAction,
          _showSecondaryButton,
          (v) => _showSecondaryButton = v,
        ),
      ],
    ];
  }

  Widget _switch(String title, bool value, void Function(bool) update) {
    return buildSwitchProperty(
      title: title,
      value: value,
      onChanged: (v) => setState(() => update(v)),
    );
  }

  String _typeLabel(_CardType type) => switch (type) {
    _CardType.normal => l10n.cardsTypeDefault,
    _CardType.expandable => l10n.cardsTypeExpandable,
    _CardType.selectable => l10n.cardsTypeSelectable,
  };

  String _effectLabel(SDGACardEffect effect) => switch (effect) {
    SDGACardEffect.shadow => l10n.cardsEffectShadow,
    SDGACardEffect.stroke => l10n.cardsEffectStroke,
    SDGACardEffect.noShadow => l10n.cardsEffectNone,
  };
}
