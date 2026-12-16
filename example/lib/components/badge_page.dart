import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

class BadgePage extends BaseComponentsPage {
  const BadgePage({super.key});

  @override
  State<BadgePage> createState() => _BadgePageState();
}

class _BadgePageState extends BaseComponentsPageState<BadgePage> {
  int? _count = 5;
  SDGATagColor _color = SDGATagColor.error;

  @override
  Color? get backgroundColor => _color == SDGATagColor.onColor
      ? SDGAColorScheme.of(context).backgrounds.saFlag
      : null;

  @override
  Widget buildContent() {
    final colors = SDGAColorScheme.of(context);
    final Color captionColor = _color == SDGATagColor.onColor
        ? colors.texts.onColorPrimary
        : colors.texts.secondaryParagraph;
    Widget caption(String text) => Text(
      text,
      textAlign: TextAlign.center,
      style: SDGATextStyles.textSmallRegular.copyWith(color: captionColor),
    );

    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: SDGANumbers.spacing4XL,
        runSpacing: SDGANumbers.spacing3XL,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SDGABadge(count: _count, color: _color),
              const SizedBox(height: SDGANumbers.spacingMD),
              caption(l10n.badgeAlone),
            ],
          ),
          for (final (icon, label) in [
            (SDGAIconsStroke.notification01, l10n.badgeNotifications),
            (SDGAIconsStroke.mail01, l10n.badgeMessages),
          ])
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  label: label,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        icon,
                        size: 32,
                        color: _color == SDGATagColor.onColor
                            ? colors.icons.onColor
                            : colors.icons.defaultColor,
                      ),
                      PositionedDirectional(
                        top: -4,
                        end: -6,
                        child: SDGABadge(count: _count, color: _color),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: SDGANumbers.spacingMD),
                caption(label),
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
        title: l10n.propCount,
        value: _countLabel(_count),
        values: const [null, 1, 9, 10, 99, 120],
        getText: _countLabel,
        onSelected: (item) => setState(() => _count = item),
      ),
      buildSelectionProperty(
        title: l10n.propColor,
        value: tagColorLabel(l10n, _color),
        values: SDGATagColor.values,
        getText: (item) => tagColorLabel(l10n, item),
        onSelected: (item) => setState(() => _color = item),
      ),
    ];
  }

  String _countLabel(int? count) => count?.toString() ?? l10n.badgeDot;
}

/// The label of an [SDGATagColor], shared by the badge and tags pages.
String tagColorLabel(AppLocalizations l10n, SDGATagColor color) =>
    switch (color) {
      SDGATagColor.neutral => l10n.optNeutral,
      SDGATagColor.success => l10n.optSuccess,
      SDGATagColor.error => l10n.optError,
      SDGATagColor.warning => l10n.optWarning,
      SDGATagColor.onColor => l10n.optOnColor,
      SDGATagColor.info => l10n.optInfo,
    };
