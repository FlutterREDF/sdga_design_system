import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

class ContentSwitchersPage extends BaseComponentsPage {
  const ContentSwitchersPage({super.key});

  @override
  State<ContentSwitchersPage> createState() => _ContentSwitchersPageState();
}

class _ContentSwitchersPageState
    extends BaseComponentsPageState<ContentSwitchersPage> {
  // Indexes into the current list of items, so switching between the short
  // and the scrollable list keeps a valid selection.
  int _selected = 0;
  bool _scrollable = false;
  bool _onColor = false;
  bool _disabled = false;

  @override
  Color? get backgroundColor =>
      _onColor ? SDGAColorScheme.of(context).backgrounds.saFlag : null;

  List<String> get _items => _scrollable
      ? [
          l10n.cityRiyadh,
          l10n.cityJeddah,
          l10n.cityMakkah,
          l10n.cityMadinah,
          l10n.cityDammam,
          l10n.cityAbha,
          l10n.cityTabuk,
          l10n.cityAlUla,
        ]
      : [
          l10n.contentSwitchersDay,
          l10n.contentSwitchersWeek,
          l10n.contentSwitchersMonth,
          l10n.contentSwitchersYear,
        ];

  @override
  Widget buildContent() {
    final colors = SDGAColorScheme.of(context);
    final items = _items;
    final int selected = _selected.clamp(0, items.length - 1);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SDGAContentSwitcher<int>(
          items: List.generate(items.length, (i) => i),
          getText: (i) => items[i],
          selectedItem: selected,
          scrollable: _scrollable,
          onColor: _onColor,
          padding: const EdgeInsets.all(SDGANumbers.spacingXL),
          onChanged: _disabled ? null : (i) => setState(() => _selected = i),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SDGANumbers.spacingXL,
          ),
          child: Text(
            l10n.contentSwitchersShowing(items[selected]),
            textAlign: TextAlign.center,
            style: SDGATextStyles.textSmallRegular.copyWith(
              color: _onColor
                  ? colors.texts.onColorPrimary
                  : colors.texts.secondaryParagraph,
            ),
          ),
        ),
        const SizedBox(height: SDGANumbers.spacingXL),
      ],
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildSwitchProperty(
        title: l10n.contentSwitchersScrollable,
        value: _scrollable,
        onChanged: (value) => setState(() {
          _scrollable = value;
          _selected = 0;
        }),
      ),
      buildSwitchProperty(
        title: l10n.propOnColor,
        value: _onColor,
        onChanged: (value) => setState(() => _onColor = value),
      ),
      buildSwitchProperty(
        title: l10n.propDisabled,
        value: _disabled,
        onChanged: (value) => setState(() => _disabled = value),
      ),
    ];
  }
}
