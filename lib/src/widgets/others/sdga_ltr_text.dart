import 'package:flutter/widgets.dart';

/// Text that always reads left to right, such as a phone number, an e-mail
/// address, an IBAN, a national ID or a request number, shown in a
/// right-to-left layout.
///
/// In Arabic, "+966 50 123 4567" laid out right to left shows as
/// "4567 123 50 966+", and "user@example.com." can lose its full stop to
/// the wrong end. [SDGALtrText] lays its text out left to right, so it
/// reads as written, while [textAlign]'s `start` and `end` still follow the
/// ambient [Directionality]: in an Arabic screen the value lines up on the
/// right with the text around it.
///
/// Screen readers get the text with a left-to-right direction, so they read
/// the number or address in order.
///
/// ```dart
/// SDGALtrText('+966 50 123 4567')
/// ```
///
/// For a value inside a sentence, use [span] in a `Text.rich`, or [isolate]
/// in a plain (translated) string:
///
/// ```dart
/// Text.rich(
///   TextSpan(
///     children: [
///       const TextSpan(text: 'أرسلنا الرمز إلى '),
///       SDGALtrText.span('+966 50 123 4567'),
///     ],
///   ),
/// )
///
/// Text(l10n.codeSentTo(SDGALtrText.isolate(phone)))
/// ```
///
/// [SDGADescriptionItem.text] already lays out values like these left to
/// right, and [SDGAAmount] does it for amounts.
class SDGALtrText extends StatelessWidget {
  /// Creates left-to-right text.
  const SDGALtrText(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.textScaler,
    this.semanticsLabel,
  });

  /// The text, read left to right.
  final String data;

  /// The style, merged with the inherited [DefaultTextStyle], as for [Text].
  final TextStyle? style;

  /// How to align the text when it's given more width than it needs.
  ///
  /// [TextAlign.start] and [TextAlign.end] follow the ambient
  /// [Directionality], as for any text around it, even though the text
  /// itself is laid out left to right. Defaults to the [DefaultTextStyle]'s
  /// alignment, then [TextAlign.start].
  final TextAlign? textAlign;

  /// The maximum number of lines, see [Text.maxLines].
  final int? maxLines;

  /// How to show overflowing text, see [Text.overflow].
  final TextOverflow? overflow;

  /// Whether the text may break onto a new line, see [Text.softWrap].
  final bool? softWrap;

  /// How to scale the font size, see [Text.textScaler].
  final TextScaler? textScaler;

  /// What screen readers hear instead of [data], see [Text.semanticsLabel].
  ///
  /// For example, a phone number written with spaces between the digit
  /// groups so it's read in groups, or a description of an IBAN.
  final String? semanticsLabel;

  /// [text] wrapped in a left-to-right isolate (U+2066 … U+2069), to put
  /// into a plain string such as a translated message.
  ///
  /// The isolate keeps the text in its own left-to-right order inside
  /// right-to-left text, and keeps the text around it from being reordered
  /// by it. The isolate characters are invisible.
  ///
  /// ```dart
  /// Text('رقم الآيبان: ${SDGALtrText.isolate('SA03 8000 0000 6080 1016 7519')}')
  /// ```
  static String isolate(String text) => '$_lri$text$_pdi';

  /// Short facts on one line, such as a name, a time and a status, joined by
  /// [separator]: "Sara Ahmed · 10:30 · ملغاة".
  ///
  /// Each part keeps its own direction, unlike with [isolate]: Arabic parts
  /// read right to left and the others left to right, and the parts follow
  /// each other in the direction of the [Text]. Joined as plain strings, a
  /// Latin name in an Arabic line pulls the number after it to its other side.
  ///
  /// Empty parts are left out. The isolate characters around each part
  /// (U+2068 … U+2069) are invisible.
  ///
  /// ```dart
  /// Text(SDGALtrText.join([customer.name, time, l10n.canceled]))
  /// ```
  static String join(Iterable<String> parts, {String separator = ' · '}) =>
      parts
          .where((part) => part.isNotEmpty)
          .map((part) => '$_fsi$part$_pdi')
          .join(separator);

  /// A span showing [text] left to right, to put in a `Text.rich` among
  /// other text. It's [text] in a left-to-right isolate, like [isolate].
  ///
  /// [style] is applied to the span; it otherwise inherits its parent's
  /// style. Screen readers hear [semanticsLabel], or [text] without the
  /// invisible isolate characters.
  static InlineSpan span(
    String text, {
    TextStyle? style,
    String? semanticsLabel,
  }) => TextSpan(
    text: isolate(text),
    style: style,
    semanticsLabel: semanticsLabel ?? text,
  );

  // LEFT-TO-RIGHT ISOLATE, FIRST STRONG ISOLATE and POP DIRECTIONAL ISOLATE.
  static const String _lri = '\u2066';
  static const String _fsi = '\u2068';
  static const String _pdi = '\u2069';

  @override
  Widget build(BuildContext context) {
    final TextDirection direction = Directionality.of(context);
    final bool rtl = direction == TextDirection.rtl;
    // The text is laid out left to right: resolve start/end alignment
    // against the ambient direction instead, so it lines up with the text
    // around it.
    final TextAlign align = switch (textAlign ??
        DefaultTextStyle.of(context).textAlign ??
        TextAlign.start) {
      TextAlign.start => rtl ? TextAlign.right : TextAlign.left,
      TextAlign.end => rtl ? TextAlign.left : TextAlign.right,
      final TextAlign other => other,
    };
    return Text(
      data,
      style: style,
      textDirection: TextDirection.ltr,
      textAlign: align,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      textScaler: textScaler,
      semanticsLabel: semanticsLabel,
    );
  }
}
