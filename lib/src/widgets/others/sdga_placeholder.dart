// Derived from Flutter 3.50.3: `Placeholder`
// (packages/flutter/lib/src/widgets/placeholder.dart).

// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// A widget that displays a placeholder with customizable dimensions and message.
///
/// This widget provides a standard placeholder that can be used during development
/// or when content is loading. It allows specifying custom dimensions and a
/// message to display.
///
/// ```dart
/// SDGAPlaceholder(
///   message: 'Loading...',
///   fallbackWidth: 300.0,
///   fallbackHeight: 200.0,
/// )
/// ```
class SDGAPlaceholder extends StatelessWidget {
  /// Creates an SDGAPlaceholder.
  const SDGAPlaceholder({
    super.key,
    this.message = 'CONTENT',
    this.fallbackWidth = 280.0,
    this.fallbackHeight = 280.0,
    this.dense = false,
  });

  /// The message to display in the placeholder.
  ///
  /// Defaults to 'CONTENT' if not specified.
  final String message;

  /// The width to use when the placeholder is in a situation with an unbounded
  /// width.
  ///
  /// See also:
  ///
  ///  * [fallbackHeight], the same but vertically.
  final double fallbackWidth;

  /// The height to use when the placeholder is in a situation with an unbounded
  /// height.
  ///
  /// See also:
  ///
  ///  * [fallbackWidth], the same but horizontally.
  final double fallbackHeight;

  /// Whether to use the smaller message text of the DGA library's
  /// `Size=Small` variant (10 px regular instead of 14 px semi-bold).
  ///
  /// Defaults to `false`.
  final bool dense;

  // Figma: spacing-xl.
  static const double _padding = SDGANumbers.spacingXL;

  // Figma: a 1 px border with 2 px dashes and 2 px gaps.
  static const List<double> _dashPattern = [2.0, 2.0];

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);

    // Like Flutter's Placeholder: fill the incoming constraints, and fall back
    // to [fallbackWidth]/[fallbackHeight] only where they are unbounded.
    return LimitedBox(
      maxWidth: fallbackWidth,
      maxHeight: fallbackHeight,
      child: SizedBox.expand(
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: SDGADashedBorder(
              border: BorderSide(color: colors.borders.primary),
              circularInterval: _dashPattern,
            ),
            borderRadius: const BorderRadius.all(
              Radius.circular(SDGANumbers.radiusSmall),
            ),
            color: colors.backgrounds.primary50,
          ),
          child: Padding(
            padding: const EdgeInsets.all(_padding),
            child: Center(
              child: Text(
                message,
                textAlign: TextAlign.center,
                style:
                    (dense
                            ? SDGATextStyles.textExtraExtraSmallRegular
                            : SDGATextStyles.textSmallSemiBold)
                        .copyWith(color: colors.texts.primary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
