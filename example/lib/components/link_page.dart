import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

class LinkPage extends BaseComponentsPage {
  const LinkPage({super.key});

  @override
  State<LinkPage> createState() => _LinkPageState();
}

class _LinkPageState extends BaseComponentsPageState<LinkPage> {
  SDGALinkSize _size = SDGALinkSize.medium;
  SDGAWidgetStyle _style = SDGAWidgetStyle.brand;
  bool _showIcon = true;
  bool _inline = false;
  bool _inSentence = false;
  bool _visited = false;
  bool _disabled = false;
  bool _longLabel = false;

  @override
  Color? get backgroundColor => _style == SDGAWidgetStyle.onColor
      ? SDGAColorScheme.of(context).backgrounds.saFlag
      : null;

  @override
  Widget buildContent() {
    final colors = SDGAColorScheme.of(context);
    final Widget link = SDGALink(
      size: _size,
      style: _style,
      icon: _showIcon ? const Icon(SDGAIconsStroke.link02) : null,
      inline: _inline || _inSentence,
      visited: _visited,
      onPressed: _disabled ? null : () {},
      focusNode: focusNode,
      child: Text(_longLabel ? l10n.linkLongText : l10n.linkText),
    );
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: !_inSentence
          ? link
          : Text.rich(
              TextSpan(
                style:
                    (_size == SDGALinkSize.small
                            ? SDGATextStyles.textSmallRegular
                            : SDGATextStyles.textMediumRegular)
                        .copyWith(
                          color: _style == SDGAWidgetStyle.onColor
                              ? colors.texts.onColorPrimary
                              : colors.texts.primaryParagraph,
                        ),
                children: [
                  TextSpan(text: l10n.linkSentenceBefore),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    child: link,
                  ),
                  TextSpan(text: l10n.linkSentenceAfter),
                ],
              ),
              textAlign: TextAlign.center,
            ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildFocusProperty(),
      buildSelectionProperty(
        title: l10n.propStyle,
        value: _style.label(l10n),
        values: SDGAWidgetStyle.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _style = item),
      ),
      buildSelectionProperty(
        title: l10n.propSize,
        value: _sizeLabel(_size),
        values: SDGALinkSize.values,
        getText: _sizeLabel,
        onSelected: (item) => setState(() => _size = item),
      ),
      buildSwitchProperty(
        title: l10n.propIcon,
        value: _showIcon,
        onChanged: (v) => setState(() => _showIcon = v),
      ),
      buildSwitchProperty(
        title: l10n.linkInSentence,
        value: _inSentence,
        onChanged: (v) => setState(() => _inSentence = v),
      ),
      if (!_inSentence)
        buildSwitchProperty(
          title: l10n.linkInline,
          value: _inline,
          onChanged: (v) => setState(() => _inline = v),
        ),
      buildSwitchProperty(
        title: l10n.linkVisited,
        value: _visited,
        onChanged: (v) => setState(() => _visited = v),
      ),
      buildSwitchProperty(
        title: l10n.propDisabled,
        value: _disabled,
        onChanged: (v) => setState(() => _disabled = v),
      ),
      buildSwitchProperty(
        title: l10n.controlsLongLabel,
        value: _longLabel,
        onChanged: (v) => setState(() => _longLabel = v),
      ),
    ];
  }

  String _sizeLabel(SDGALinkSize size) => switch (size) {
    SDGALinkSize.small => l10n.optSmall,
    SDGALinkSize.medium => l10n.optMedium,
  };
}
