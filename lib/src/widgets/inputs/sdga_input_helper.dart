// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/src/src.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// A widget that displays helper text below an input field.
///
/// This widget is typically used to provide additional information or guidance
/// to users about an input field. It can also display error messages when
/// validation fails.
///
/// ```dart
/// SDGAInputHelper(
///   'Help Text',
///   error: false,
/// )
/// ```
class SDGAInputHelper extends StatelessWidget {
  /// Creates a [SDGAInputHelper] widget.
  const SDGAInputHelper(this.text, {super.key, this.error, this.textAlign});

  /// The text content of the helper.
  final String text;

  /// Determines whether the help text should be displayed as an error or not.
  ///
  /// If this is `null` (default), the helper will read the error state
  /// from the nearest [SDGAInputDecorator] in the tree.
  final bool? error;

  /// How the icon and the text line up across the width.
  ///
  /// If null (the default), the text fills the width after the icon and
  /// follows the ambient [DefaultTextStyle.textAlign]. [TextAlign.start] and
  /// [TextAlign.justify] also fill the width. Otherwise the icon and the text
  /// are placed together, for example centered under a centered field.
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final SDGAInputDecoratorWrapper? decoratorWrapper =
        SDGAInputDecoratorWrapper.maybeOf(context);
    final bool effectiveError = error ?? decoratorWrapper?.error ?? false;
    final Color color = effectiveError
        ? colors.texts.error
        : colors.texts.primaryParagraph;
    final TextAlign? textAlign = this.textAlign;
    final bool fill =
        textAlign == null ||
        textAlign == TextAlign.start ||
        textAlign == TextAlign.justify;
    final TextDirection direction = Directionality.of(context);
    final MainAxisAlignment alignment = switch (textAlign) {
      TextAlign.center => MainAxisAlignment.center,
      TextAlign.end => MainAxisAlignment.end,
      TextAlign.left =>
        direction == TextDirection.ltr
            ? MainAxisAlignment.start
            : MainAxisAlignment.end,
      TextAlign.right =>
        direction == TextDirection.ltr
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
      TextAlign.start || TextAlign.justify || null => MainAxisAlignment.start,
    };
    final Widget label = Text(
      text,
      overflow: TextOverflow.ellipsis,
      maxLines: decoratorWrapper?.maxLines,
      textAlign: textAlign,
      // Hug the text, so the row can line the icon and the text up together.
      textWidthBasis: fill ? TextWidthBasis.parent : TextWidthBasis.longestLine,
      style: SDGATextStyles.textSmallRegular.copyWith(color: color),
    );
    return Row(
      mainAxisAlignment: alignment,
      children: [
        // DGA's helper text uses the "?" (help) icon, also in the error
        // state.
        Icon(SDGAIconsStroke.helpCircle, size: 20, color: color),
        const SizedBox(width: SDGANumbers.spacingMD),
        if (fill) Expanded(child: label) else Flexible(child: label),
      ],
    );
  }
}
