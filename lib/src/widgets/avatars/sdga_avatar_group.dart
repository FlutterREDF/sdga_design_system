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
///   type: SDGAAvatarType.initials,
///   size: SDGAAvatarSizes.medium,
/// )
/// ```
class SDGAAvatarGroup extends StatelessWidget {
  /// Creates an avatar group with the specified configuration.
  const SDGAAvatarGroup({
    super.key,
    required this.avatars,
    required this.type,
    this.size = SDGAAvatarSizes.tiny,
    this.stacked = true,
    this.square = false,
    this.alignment = Alignment.center,
  });

  /// The list of avatars to display in the group.
  final List<SDGAAvatar> avatars;

  /// The size preset for all avatars in the group.
  final SDGAAvatarSizes size;

  /// The type of content to display in the avatars.
  final SDGAAvatarType type;

  /// Whether to display the avatars in a stacked layout.
  ///
  /// When true, avatars will overlap each other. When false, they will be
  /// displayed in a row with spacing between them.
  final bool stacked;

  /// Whether the avatars should be rendered as squares instead of circles.
  final bool square;

  /// The alignment of the avatar group within its container.
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size.size,
      width: double.infinity,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final totalWidth = constraints.biggest.width;
          final width =
              stacked ? size.size * 0.8 : size.size + SDGANumbers.spacingSM;
          var totalShown =
              (totalWidth / width).floor().clamp(1, avatars.length);
          var extra = (totalWidth - ((totalShown - 1) * width + size.size));
          if (extra < 0 && totalShown > 1) {
            totalShown--;
            extra = (totalWidth - ((totalShown - 1) * width + size.size));
          }
          extra *= (alignment.resolve(Directionality.of(context)).x + 1) / 2;
          return Stack(
            children: [
              for (var i = 0; i < totalShown; i++) ...[
                if (i < totalShown - 1 || totalShown == avatars.length) ...[
                  PositionedDirectional(
                    start: extra + i * width,
                    child: avatars[i],
                  ),
                ] else ...[
                  PositionedDirectional(
                    start: extra + i * width,
                    child: SDGAAvatar.initials(
                      size: size,
                      square: square,
                      initials: '+${avatars.length - totalShown + 1}',
                    ),
                  ),
                ]
              ]
            ],
          );
        },
      ),
    );
  }
}
