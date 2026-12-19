import 'package:flutter/gestures.dart'
    show GestureRecognizer, TapGestureRecognizer;
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:sdga_design_system/sdga_design_system.dart';

/// An amount of money in Saudi riyals: the Riyal sign ([SDGARiyal.symbol])
/// followed by the formatted number, for example "⃁ 3,000".
///
/// It follows the Saudi Central Bank (SAMA) symbol guidelines:
///
/// - The sign is on the **left** of the number in both directions, Arabic
///   included, with a space between them. A negative amount keeps the sign
///   left of the minus: "⃁ -250".
/// - The sign is as tall as the digits: the bundled `SDGARiyal` font is
///   drawn at the IBM Plex Sans Arabic digit height, and the sign uses the
///   number's size, weight and colour.
///
/// The sign and the number are one left-to-right run joined by a no-break
/// space, so they never wrap apart and right-to-left text never reorders
/// them.
///
/// The number uses Western digits and comma grouping. By default it shows
/// two decimals only when the amount has a fraction ("3,000", "3,000.50");
/// set [decimalDigits] to always show a fixed number of them.
///
/// The text style is inherited ([DefaultTextStyle]) and merged with [style],
/// so the amount takes the look of where it's placed (a card title, a list
/// value). Pass an [SDGATextStyles] style with a token colour to set it:
///
/// ```dart
/// SDGAAmount(
///   3000,
///   style: SDGATextStyles.textLargeBold.copyWith(
///     color: SDGAColorScheme.of(context).texts.display,
///   ),
/// )
/// ```
///
/// Screen readers hear "3,000 Saudi riyals" ("3,000 ريال سعودي" in Arabic),
/// from [SDGALocalizations.amountSemanticLabel].
///
/// To put an amount inside a translated sentence, use [SDGAAmount.rich]; to
/// build the sentence yourself, [SDGAAmount.span] in a `Text.rich`, or
/// [SDGAAmount.formatWithSymbol] in a plain string.
class SDGAAmount extends StatelessWidget {
  /// Creates an amount of money in Saudi riyals.
  const SDGAAmount(
    this.amount, {
    super.key,
    this.style,
    this.decimalDigits,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.textScaler,
    this.semanticsLabel,
  }) : assert(decimalDigits == null || decimalDigits >= 0);

  /// A sentence with amounts in it, such as a translated message: each
  /// `{name}` placeholder of [template] that [amounts] has a value for is
  /// shown as that amount, like [SDGAAmount] (the Riyal sign left of the
  /// number, in a left-to-right isolate), and the rest is plain text.
  ///
  /// The translation decides where the amount goes, so the same widget
  /// serves Arabic and English:
  ///
  /// ```dart
  /// // "You will pay {amount} by {date}." / "ستدفع {amount} قبل {date}."
  /// SDGAAmount.rich(
  ///   l10n.payBy('{amount}', dueDate), // keeps the placeholder
  ///   amounts: {'amount': 1500},
  ///   style: SDGATextStyles.textMediumRegular.copyWith(color: colors.texts.defaultColor),
  ///   amountStyle: const TextStyle(fontWeight: FontWeight.w600),
  /// )
  /// ```
  ///
  /// With `gen-l10n` or `intl`, pass the placeholder itself (`'{amount}'`)
  /// as the message's argument so it stays in the text. Placeholders with no
  /// entry in [amounts], and other braces, are left as they are.
  ///
  /// [style] is merged with the inherited [DefaultTextStyle] and applies to
  /// the whole sentence; [amountStyle] is applied to the amounts on top of
  /// it. [decimalDigits] works as [SDGAAmount.decimalDigits] for every
  /// amount. Screen readers hear the sentence with each amount in words,
  /// for example "You will pay 1,500 Saudi riyals by 18/12/2026.", unless
  /// [semanticsLabel] replaces the whole sentence.
  ///
  /// [amount] is not used by this constructor and is 0.
  const factory SDGAAmount.rich(
    String template, {
    Key? key,
    required Map<String, num> amounts,
    TextStyle? style,
    TextStyle? amountStyle,
    int? decimalDigits,
    TextAlign? textAlign,
    int? maxLines,
    TextOverflow? overflow,
    bool? softWrap,
    TextScaler? textScaler,
    String? semanticsLabel,
  }) = _SDGAAmountRich;

  /// The amount, in riyals.
  final num amount;

  /// The style, merged with the inherited [DefaultTextStyle].
  ///
  /// The sign uses the same size, weight and colour; its font is always the
  /// bundled Riyal font.
  final TextStyle? style;

  /// How many decimals to show.
  ///
  /// When null (the default), whole amounts have none and the others have
  /// two ("3,000", "3,000.50").
  final int? decimalDigits;

  /// How to align the amount when it's given more width than it needs.
  ///
  /// [TextAlign.start] and [TextAlign.end] follow the ambient
  /// [Directionality], as for any text, even though the amount itself is
  /// always laid out left to right. Defaults to the [DefaultTextStyle]'s
  /// alignment, then [TextAlign.start].
  final TextAlign? textAlign;

  /// The maximum number of lines, see [Text.maxLines].
  final int? maxLines;

  /// How to show an overflowing amount, see [Text.overflow].
  final TextOverflow? overflow;

  /// Whether the amount may break onto a new line, see [Text.softWrap].
  ///
  /// The sign and the number never break apart either way. Defaults to the
  /// [DefaultTextStyle]'s value.
  final bool? softWrap;

  /// How to scale the amount's font size, see [Text.textScaler].
  ///
  /// Defaults to the ambient [MediaQuery]'s text scaler. Pass
  /// [TextScaler.noScaling] only where the amount must keep its size, for
  /// example inside a fixed-size badge.
  final TextScaler? textScaler;

  /// What screen readers hear instead of the default "3,000 Saudi riyals".
  final String? semanticsLabel;

  /// [amount] formatted without the sign, for example "3,000" or
  /// "3,000.50": Western digits and comma grouping.
  ///
  /// [decimalDigits] works as [SDGAAmount.decimalDigits].
  static String format(num amount, {int? decimalDigits}) {
    assert(decimalDigits == null || decimalDigits >= 0);
    final String formatted = NumberFormat.decimalPatternDigits(
      locale: 'en',
      decimalDigits: decimalDigits ?? 2,
    ).format(amount);
    if (decimalDigits == null && formatted.endsWith('.00')) {
      return formatted.substring(0, formatted.length - 3);
    }
    return formatted;
  }

  /// [amount] with the sign as plain text, for strings such as translated
  /// messages: "⃁ 3,000" wrapped in a left-to-right isolate
  /// (U+2066 … U+2069), so the sign stays on the left in Arabic text too.
  ///
  /// The sign renders in [SDGATextStyles] styles (their font fallback has
  /// it); for other styles, or for the screen-reader text, prefer [span].
  static String formatWithSymbol(num amount, {int? decimalDigits}) =>
      '$_lri${SDGARiyal.symbol}$_nbsp'
      '${format(amount, decimalDigits: decimalDigits)}$_pdi';

  /// A range of amounts with one sign as plain text, for example
  /// "⃁ 100–500", wrapped in a left-to-right isolate so the sign stays on the
  /// left and [min] stays before [max] in Arabic text too. Use it for filter
  /// chips and price ranges; [formatWithSymbol] on each end and an en dash
  /// between would put [max] on the left in right-to-left text.
  static String formatRangeWithSymbol(num min, num max, {int? decimalDigits}) =>
      '$_lri${SDGARiyal.symbol}$_nbsp'
      '${format(min, decimalDigits: decimalDigits)}\u2013'
      '${format(max, decimalDigits: decimalDigits)}$_pdi';

  /// What screen readers should hear for [amount], for example
  /// "3,000 Saudi riyals" or "3,000 ريال سعودي", from [SDGALocalizations]
  /// at [context]. [SDGAAmount] and [span] use it already; pass it as the
  /// semantics label of text built with [formatWithSymbol] (a slider's
  /// `semanticFormatterCallback`, a chip's label) so the sign isn't read as
  /// a symbol.
  ///
  /// Not to be confused with the [semanticsLabel] parameter, which replaces
  /// this text for one amount.
  static String semanticsLabelOf(
    BuildContext context,
    num amount, {
    int? decimalDigits,
  }) => SDGALocalizations.of(
    context,
  ).amountSemanticLabel(format(amount, decimalDigits: decimalDigits), amount);

  /// A span showing [amount] like [SDGAAmount], to put in a `Text.rich`
  /// among other text:
  ///
  /// ```dart
  /// Text.rich(
  ///   TextSpan(
  ///     children: [
  ///       const TextSpan(text: 'Monthly support of up to '),
  ///       SDGAAmount.span(context, 3000),
  ///     ],
  ///   ),
  ///   style: SDGATextStyles.textMediumRegular,
  /// )
  /// ```
  ///
  /// The sign uses the bundled font whatever the surrounding font is. The
  /// amount is a left-to-right isolate, so it reads "⃁ 3,000" in Arabic
  /// sentences too, and screen readers hear [semanticsLabel] (by default
  /// "3,000 Saudi riyals", from [SDGALocalizations] at [context]).
  ///
  /// [recognizer] makes the amount part of a link: pass the same
  /// [TapGestureRecognizer] as the link's other spans, and the sign and the
  /// number respond to taps too (since 2.0.0). The recognizer is yours to
  /// dispose.
  static InlineSpan span(
    BuildContext context,
    num amount, {
    TextStyle? style,
    int? decimalDigits,
    String? semanticsLabel,
    GestureRecognizer? recognizer,
  }) {
    final String number = format(amount, decimalDigits: decimalDigits);
    return TextSpan(
      style: style,
      // The isolate's start carries the label of the whole amount; the
      // sign and the number are silent so it's read once.
      text: _lri,
      recognizer: recognizer,
      semanticsLabel:
          semanticsLabel ??
          SDGALocalizations.of(context).amountSemanticLabel(number, amount),
      children: [
        TextSpan(
          text: SDGARiyal.symbol,
          style: SDGARiyal.fontStyle,
          semanticsLabel: '',
          recognizer: recognizer,
        ),
        TextSpan(
          text: '$_nbsp$number$_pdi',
          semanticsLabel: '',
          recognizer: recognizer,
        ),
      ],
    );
  }

  // LEFT-TO-RIGHT ISOLATE and POP DIRECTIONAL ISOLATE.
  static const String _lri = '\u2066';
  static const String _pdi = '\u2069';
  static const String _nbsp = '\u00A0';

  @override
  Widget build(BuildContext context) {
    final String number = format(amount, decimalDigits: decimalDigits);
    final TextDirection direction = Directionality.of(context);
    return Semantics(
      label:
          semanticsLabel ??
          SDGALocalizations.of(context).amountSemanticLabel(number, amount),
      textDirection: direction,
      child: ExcludeSemantics(
        child: Text.rich(
          TextSpan(
            children: [
              SDGARiyal.symbolSpan(),
              TextSpan(text: '$_nbsp$number'),
            ],
          ),
          style: style,
          // The sign is always on the left: lay the amount out left to
          // right, and resolve start/end alignment against the ambient
          // direction instead.
          textDirection: TextDirection.ltr,
          textAlign: _resolveAlign(
            textAlign ?? DefaultTextStyle.of(context).textAlign,
            direction,
          ),
          maxLines: maxLines,
          overflow: overflow,
          softWrap: softWrap,
          textScaler: textScaler,
        ),
      ),
    );
  }

  static TextAlign _resolveAlign(TextAlign? align, TextDirection direction) {
    final bool rtl = direction == TextDirection.rtl;
    switch (align ?? TextAlign.start) {
      case TextAlign.start:
        return rtl ? TextAlign.right : TextAlign.left;
      case TextAlign.end:
        return rtl ? TextAlign.left : TextAlign.right;
      case final TextAlign other:
        return other;
    }
  }
}

// SDGAAmount.rich: a template with amounts in it.
class _SDGAAmountRich extends SDGAAmount {
  const _SDGAAmountRich(
    this.template, {
    super.key,
    required this.amounts,
    super.style,
    this.amountStyle,
    super.decimalDigits,
    super.textAlign,
    super.maxLines,
    super.overflow,
    super.softWrap,
    super.textScaler,
    super.semanticsLabel,
  }) : super(0);

  final String template;
  final Map<String, num> amounts;
  final TextStyle? amountStyle;

  // A `{name}` placeholder: letters, digits and underscores.
  static final RegExp _placeholder = RegExp(r'\{(\w+)\}');

  @override
  Widget build(BuildContext context) {
    final List<InlineSpan> children = <InlineSpan>[];
    int start = 0;
    for (final RegExpMatch match in _placeholder.allMatches(template)) {
      final num? value = amounts[match[1]];
      if (value == null) continue;
      if (match.start > start) {
        children.add(TextSpan(text: template.substring(start, match.start)));
      }
      children.add(
        SDGAAmount.span(
          context,
          value,
          style: amountStyle,
          decimalDigits: decimalDigits,
        ),
      );
      start = match.end;
    }
    if (start < template.length) {
      children.add(TextSpan(text: template.substring(start)));
    }
    return Text.rich(
      TextSpan(children: children),
      style: style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      textScaler: textScaler,
      semanticsLabel: semanticsLabel,
    );
  }
}
