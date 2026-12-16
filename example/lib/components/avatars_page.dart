import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

class AvatarsPage extends BaseComponentsPage {
  const AvatarsPage({super.key});

  @override
  State<AvatarsPage> createState() => _AvatarsPageState();
}

class _AvatarsPageState extends BaseComponentsPageState<AvatarsPage> {
  SDGAAvatarType _type = SDGAAvatarType.initials;
  SDGAAvatarSizes _size = SDGAAvatarSizes.large;
  bool _square = false;
  bool _group = false;
  bool _stacked = true;

  @override
  Key? get contentKey => ValueKey(_type);

  @override
  Widget buildContent() {
    final Widget child;
    if (_group) {
      final initials = l10n.avatarsGroupInitials.split(',');
      child = SDGAAvatarGroup(
        size: _size,
        square: _square,
        stacked: _stacked,
        avatars: [for (final text in initials) _buildAvatar(text)],
      );
    } else {
      child = _buildAvatar(l10n.demoPersonInitials);
    }
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: child,
    );
  }

  SDGAAvatar _buildAvatar(String initials) {
    return SDGAAvatar(
      type: _type,
      size: _size,
      square: _square,
      initials: initials,
      icon: const Icon(SDGAIconsStroke.user),
      image: Image.asset('assets/sample_image.png', fit: BoxFit.cover),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildSelectionProperty(
        title: l10n.propType,
        value: _typeLabel(_type),
        values: SDGAAvatarType.values,
        getText: _typeLabel,
        onSelected: (item) => setState(() => _type = item),
      ),
      buildSelectionProperty(
        title: l10n.propSize,
        value: _sizeLabel(_size),
        values: SDGAAvatarSizes.values,
        getText: _sizeLabel,
        onSelected: (item) => setState(() => _size = item),
      ),
      buildSwitchProperty(
        title: l10n.avatarsSquare,
        value: _square,
        onChanged: (value) => setState(() => _square = value),
      ),
      buildSwitchProperty(
        title: l10n.avatarsGroup,
        value: _group,
        onChanged: (value) => setState(() => _group = value),
      ),
      if (_group)
        buildSwitchProperty(
          title: l10n.avatarsStacked,
          value: _stacked,
          onChanged: (value) => setState(() => _stacked = value),
        ),
    ];
  }

  String _typeLabel(SDGAAvatarType type) => switch (type) {
    SDGAAvatarType.initials => l10n.avatarsTypeInitials,
    SDGAAvatarType.icon => l10n.avatarsTypeIcon,
    SDGAAvatarType.image => l10n.avatarsTypeImage,
  };

  String _sizeLabel(SDGAAvatarSizes size) => switch (size) {
    SDGAAvatarSizes.tiny => l10n.avatarsSizeTiny,
    SDGAAvatarSizes.extraSmall => l10n.optExtraSmall,
    SDGAAvatarSizes.small => l10n.optSmall,
    SDGAAvatarSizes.medium => l10n.optMedium,
    SDGAAvatarSizes.large => l10n.optLarge,
    SDGAAvatarSizes.extraLarge => l10n.optExtraLarge,
    SDGAAvatarSizes.huge => l10n.avatarsSizeHuge,
  };
}
