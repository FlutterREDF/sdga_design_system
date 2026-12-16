import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

enum _TagType { tag, icon, status }

class TagsPage extends BaseComponentsPage {
  const TagsPage({super.key});

  @override
  State<TagsPage> createState() => _TagsPageState();
}

class _TagsPageState extends BaseComponentsPageState<TagsPage> {
  _TagType _type = _TagType.tag;
  SDGATagColor _color = SDGATagColor.neutral;
  SDGATagSize _size = SDGATagSize.medium;
  SDGATagStatus _status = SDGATagStatus.success;
  SDGATagStyle _style = SDGATagStyle.subtle;
  bool _rounded = false;
  bool _outline = false;
  bool _trailingIcon = false;
  bool _leadingIcon = true;

  @override
  Key? get contentKey => ValueKey(_type);

  @override
  Color? get backgroundColor =>
      _type != _TagType.status && _color == SDGATagColor.onColor
      ? SDGAColorScheme.of(context).backgrounds.saFlag
      : null;

  @override
  Widget buildContent() {
    final Widget tag = switch (_type) {
      _TagType.tag => SDGATag(
        label: Text(l10n.tagsLabel),
        color: _color,
        size: _size,
        outline: _outline,
        rounded: _rounded,
        leadingIcon: _leadingIcon ? const Icon(SDGAIconsStroke.star) : null,
        trailingIcon: _trailingIcon
            ? const Icon(SDGAIconsStroke.checkmarkCircle02)
            : null,
      ),
      _TagType.icon => Semantics(
        label: l10n.tagsFavorite,
        child: SDGATag.icon(
          icon: const Icon(SDGAIconsStroke.favourite),
          color: _color,
          size: _size,
          outline: _outline,
          rounded: _rounded,
        ),
      ),
      _TagType.status => SDGATag.status(
        label: Text(_statusText(_status)),
        size: _size,
        status: _status,
        style: _style,
      ),
    };
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: tag,
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildSelectionProperty(
        title: l10n.propType,
        value: _typeLabel(_type),
        values: _TagType.values,
        getText: _typeLabel,
        onSelected: (item) => setState(() => _type = item),
      ),
      buildSelectionProperty(
        title: l10n.propSize,
        value: _sizeLabel(_size),
        values: SDGATagSize.values,
        getText: _sizeLabel,
        onSelected: (item) => setState(() => _size = item),
      ),
      if (_type == _TagType.status) ...[
        buildSelectionProperty(
          title: l10n.tagsStatus,
          value: _statusLabel(_status),
          values: SDGATagStatus.values,
          getText: _statusLabel,
          onSelected: (item) => setState(() => _status = item),
        ),
        buildSelectionProperty(
          title: l10n.propStyle,
          value: _styleLabel(_style),
          values: SDGATagStyle.values,
          getText: _styleLabel,
          onSelected: (item) => setState(() => _style = item),
        ),
      ] else ...[
        buildSelectionProperty(
          title: l10n.propColor,
          value: tagColorLabel(l10n, _color),
          values: SDGATagColor.values,
          getText: (item) => tagColorLabel(l10n, item),
          onSelected: (item) => setState(() => _color = item),
        ),
        _switch(l10n.propRounded, _rounded, (v) => _rounded = v),
        _switch(l10n.tagsOutline, _outline, (v) => _outline = v),
        if (_type == _TagType.tag) ...[
          _switch(l10n.propLeadingIcon, _leadingIcon, (v) => _leadingIcon = v),
          _switch(
            l10n.propTrailingIcon,
            _trailingIcon,
            (v) => _trailingIcon = v,
          ),
        ],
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

  String _typeLabel(_TagType type) => switch (type) {
    _TagType.tag => l10n.tagsTypeTag,
    _TagType.icon => l10n.tagsTypeIcon,
    _TagType.status => l10n.tagsTypeStatus,
  };

  String _sizeLabel(SDGATagSize size) => switch (size) {
    SDGATagSize.medium => l10n.optMedium,
    SDGATagSize.small => l10n.optSmall,
    SDGATagSize.extraSmall => l10n.optExtraSmall,
  };

  /// The status option's label (its meaning).
  String _statusLabel(SDGATagStatus status) => switch (status) {
    SDGATagStatus.neutral => l10n.optNeutral,
    SDGATagStatus.error => l10n.optError,
    SDGATagStatus.success => l10n.optSuccess,
    SDGATagStatus.warning => l10n.optWarning,
    SDGATagStatus.info => l10n.optInfo,
  };

  /// A realistic text for a tag of [status].
  String _statusText(SDGATagStatus status) => switch (status) {
    SDGATagStatus.neutral => l10n.tagsStatusDraft,
    SDGATagStatus.error => l10n.tagsStatusRejected,
    SDGATagStatus.success => l10n.tagsStatusApproved,
    SDGATagStatus.warning => l10n.tagsStatusPending,
    SDGATagStatus.info => l10n.tagsStatusInReview,
  };

  String _styleLabel(SDGATagStyle style) => switch (style) {
    SDGATagStyle.inverted => l10n.tagsStyleInverted,
    SDGATagStyle.subtle => l10n.tagsStyleSubtle,
    SDGATagStyle.ghost => l10n.tagsStyleGhost,
  };
}
