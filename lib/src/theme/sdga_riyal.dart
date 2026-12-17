import 'package:flutter/widgets.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// The Saudi Riyal sign (U+20C1 SAUDI RIYAL SIGN, Unicode 17) and the small
/// font the package bundles for it.
///
/// Most platform fonts don't have the sign yet, so the package ships
/// `SDGARiyal`, a one-glyph font drawn from the official symbol published by
/// the Saudi Central Bank (SAMA), scaled to the height of the IBM Plex Sans
/// Arabic digits so it sits on the line next to them.
///
/// Every [SDGATextStyles] style (any [SDGATextStyle]) lists the font as its
/// [TextStyle.fontFamilyFallback], so the sign renders in any of their texts:
///
/// ```dart
/// Text('${SDGARiyal.symbol} 100', style: SDGATextStyles.textMediumRegular)
/// ```
///
/// To show an amount, prefer [SDGAAmount] (a widget) or [SDGAAmount.span] (a
/// span to put inside other text): they format the number and keep the sign
/// on the left of it in both directions, as SAMA's guidelines ask.
abstract final class SDGARiyal {
  /// The Saudi Riyal sign, U+20C1.
  static const String symbol = '\u20C1';

  /// The code point of [symbol].
  static const int codePoint = 0x20C1;

  /// The family name of the bundled font, declared by this package.
  ///
  /// Use it with [fontPackage], or [fontFamilyWithPackage] where the package
  /// can't be passed (such as `ThemeData.fontFamilyFallback`).
  static const String fontFamily = 'SDGARiyal';

  /// The package that declares [fontFamily].
  static const String fontPackage = 'sdga_design_system';

  /// [fontFamily] as Flutter resolves it from another package:
  /// `packages/sdga_design_system/SDGARiyal`.
  ///
  /// Add it to the fallback of styles that aren't [SDGATextStyle]s, for
  /// example `ThemeData(fontFamilyFallback: [SDGARiyal.fontFamilyWithPackage])`,
  /// so their texts render [symbol] too.
  static const String fontFamilyWithPackage =
      'packages/$fontPackage/$fontFamily';

  /// A style that only sets the bundled font, so a span with it inherits
  /// everything else (size, weight, colour) from its parent.
  static const TextStyle fontStyle = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
  );

  /// A span with [symbol] in the bundled font.
  ///
  /// [style] is applied to the span (it otherwise inherits its parent's
  /// style); the font always comes from the bundled one, whatever font
  /// [style] names, so the sign renders even in non-SDGA text.
  ///
  /// This is the sign alone: to show an amount, use [SDGAAmount.span], which
  /// also keeps the sign and the number together and in the right order in
  /// right-to-left text.
  static InlineSpan symbolSpan({TextStyle? style}) {
    const TextSpan sign = TextSpan(text: symbol, style: fontStyle);
    if (style == null) return sign;
    return TextSpan(style: style, children: const [sign]);
  }
}
