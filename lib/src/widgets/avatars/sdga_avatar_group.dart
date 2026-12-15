// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// A widget that displays a group of avatars with customizable layout options.
///
/// This widget arranges multiple avatars either stacked or in a row, with the ability
/// to show an overflow count when there isn't enough space to display all avatars.
///
/// ```dart
/// SDGAAvatarGroup(
///   avatars: [avatar1, avatar2, avatar3],
///   size: SDGAAvatarSizes.medium,
/// )
/// ```
class SDGAAvatarGroup extends StatelessWidget {
  /// Creates an avatar group with the specified configuration.
  const SDGAAvatarGroup({
    super.key,
    required this.avatars,
    @Deprecated(
      'Has no effect; the type of each avatar comes from the SDGAAvatar itself. '
      'This feature was deprecated after v1.2.0.',
    )
    this.type,
    this.size = SDGAAvatarSizes.tiny,
    this.stacked = true,
    this.square = false,
    this.alignment = Alignment.center,
  });

  /// The list of avatars to display in the group.
  final List<SDGAAvatar> avatars;

  /// The size preset for all avatars in the group.
  ///
  /// Every avatar in [avatars] is drawn at this size, whatever size it was
  /// created with, so that the stacked overlap and the "+N" bubble line up.
  final SDGAAvatarSizes size;

  /// The type of content shown by the avatars.
  ///
  /// This does not change the avatars: each avatar in [avatars] keeps the
  /// content type it was created with. The value is not used for layout or
  /// painting.
  @Deprecated(
    'Has no effect; the type of each avatar comes from the SDGAAvatar itself. '
    'This feature was deprecated after v1.2.0.',
  )
  final SDGAAvatarType? type;

  /// Whether to display the avatars in a stacked layout.
  ///
  /// When true, avatars will overlap each other. When false, they will be
  /// displayed in a row with spacing between them.
  final bool stacked;

  /// Whether the avatars should be rendered as squares instead of circles.
  ///
  /// This applies to every avatar in [avatars] and to the "+N" bubble.
  final bool square;

  /// The alignment of the avatar group within its container.
  ///
  /// When the group is given an unbounded width (for example as a child of a
  /// [Row]), it sizes itself to fit all of its avatars and this has no effect.
  final AlignmentGeometry alignment;

  SDGAAvatar _resize(SDGAAvatar avatar) => SDGAAvatar(
        key: avatar.key,
        type: avatar.type,
        size: size,
        square: square,
        initials: avatar.initials,
        initialsWidget: avatar.initialsWidget,
        icon: avatar.icon,
        image: avatar.image,
      );

  @override
  Widget build(BuildContext context) {
    if (avatars.isEmpty) {
      return SizedBox(height: size.size);
    }
    final width = stacked ? size.size * 0.8 : size.size + SDGANumbers.spacingSM;
    final naturalWidth = (avatars.length - 1) * width + size.size;
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth =
            constraints.hasBoundedWidth ? constraints.maxWidth : naturalWidth;
        var totalShown = (totalWidth / width).floor().clamp(1, avatars.length);
        var extra = (totalWidth - ((totalShown - 1) * width + size.size));
        if (extra < 0 && totalShown > 1) {
          totalShown--;
          extra = (totalWidth - ((totalShown - 1) * width + size.size));
        }
        // `extra` is the free space. Split it by the resolved (left/right)
        // alignment, then convert the left offset to a start offset, since
        // PositionedDirectional measures `start` from the right in RTL.
        final textDirection = Directionality.of(context);
        final left = extra * (alignment.resolve(textDirection).x + 1) / 2;
        final start = textDirection == TextDirection.rtl ? extra - left : left;
        return SizedBox(
          height: size.size,
          width: totalWidth,
          child: Stack(
            children: [
              for (var i = 0; i < totalShown; i++) ...[
                if (i < totalShown - 1 || totalShown == avatars.length) ...[
                  PositionedDirectional(
                    start: start + i * width,
                    child: _resize(avatars[i]),
                  ),
                ] else ...[
                  PositionedDirectional(
                    start: start + i * width,
                    child: SDGAAvatar.initials(
                      size: size,
                      square: square,
                      initials: '+${avatars.length - totalShown + 1}',
                    ),
                  ),
                ],
              ],
            ],
          ),
        );
      },
    );
  }
}
