import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// How an [SDGADescriptionItem] places its label and value.
enum SDGADescriptionLayout {
  /// Side by side when the row is wide enough for its text size, stacked
  /// otherwise.
  ///
  /// The row is side by side when it is at least
  /// [SDGADescriptionItem.stackBelowWidth] wide at the default text size; the
  /// width grows with the text scale, so large text stacks sooner. The choice
  /// depends only on the width, so every row of a list makes the same one.
  auto,

  /// The label at the start edge and the value at the end edge, on the same
  /// line.
  horizontal,

  /// The label above the value, both at the start edge.
  vertical,
}

/// One label and its value, as in a request's details, a profile or a
/// receipt: "رقم الطلب   REQ-2025-00123".
///
/// Side by side, the label sits at the start edge and the value at the *end*
/// edge of the row's reading direction; stacked, both sit at the start edge
/// (see [layout]). The edge comes from the row's [Directionality], not from
/// the value's own text, so a left-to-right value (an IBAN, an e-mail, a
/// phone number such as "+966 5…") in an Arabic row still sits at the left,
/// the row's end, while its characters keep their own order.
///
/// The value can be any widget: a text, an [SDGATag], an amount, an
/// [SDGALink]. Text values hug their longest line, so a value that wraps
/// stays against the edge it belongs to. [SDGADescriptionItem.text] builds
/// both from strings and picks the value's direction from its characters.
///
/// Screen readers read the label and the value together, as one item
/// ("Request number, REQ-2025-00123"). With an interactive value, such as an
/// [SDGALink] or a button, that one item is the link or button: it is
/// announced with the label and activating it activates the value. Keep to
/// one interactive widget per value; two would merge into a single item with
/// one action.
///
/// ```dart
/// SDGADescriptionList(
///   children: [
///     SDGADescriptionItem.text(label: 'رقم الطلب', value: 'REQ-2025-00123'),
///     SDGADescriptionItem.text(label: 'رقم الجوال', value: '+966 55 123 4567'),
///     SDGADescriptionItem(
///       label: const Text('الحالة'),
///       value: SDGATag.status(
///         status: SDGATagStatus.success,
///         style: SDGATagStyle.subtle,
///         label: const Text('مكتمل'),
///       ),
///     ),
///   ],
/// )
/// ```
///
/// See also:
///
///  * [SDGADescriptionList], which stacks items with dividers and gives
///    them a common [layout].
class SDGADescriptionItem extends StatelessWidget {
  /// Creates a row of [label] and [value].
  ///
  /// Text inside [value] defaults to the row's reading direction; give a
  /// `Text` its own `textDirection` when it is in another script, or use
  /// [SDGADescriptionItem.text].
  const SDGADescriptionItem({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.layout,
    this.padding,
  });

  /// Creates a row from strings.
  ///
  /// [valueTextDirection] is the direction of the value's own text. When
  /// null it is worked out from the value: right-to-left when its first
  /// letter is Arabic (or, with no letters, when it has Arabic-Indic digits),
  /// left-to-right otherwise, so numbers, dates, phone numbers, IBANs and
  /// e-mails read left to right in an Arabic row.
  ///
  /// When [value] is null, empty or only spaces, the row shows [emptyText]
  /// instead, or the enclosing [SDGADescriptionList.emptyText], or the
  /// localized "Not available" ([SDGALocalizations.descriptionEmptyValue]).
  /// An empty text with no letters or digits, such as "—", is read by
  /// screen readers as that localized text.
  SDGADescriptionItem.text({
    super.key,
    required String label,
    required String? value,
    TextDirection? valueTextDirection,
    String? emptyText,
    this.icon,
    this.layout,
    this.padding,
  }) : label = Text(label),
       value = value == null || value.trim().isEmpty
           ? _SDGADescriptionEmptyValue(emptyText: emptyText)
           : Text(
               value,
               textDirection: valueTextDirection ?? detectTextDirection(value),
             );

  /// The width below which [SDGADescriptionLayout.auto] stacks the label
  /// above the value, at the default text size.
  static const double stackBelowWidth = 240;

  /// What the value describes, at the start edge. Usually a [Text]; it gets
  /// the label style (Text Medium, regular, secondary paragraph colour).
  final Widget label;

  /// The value. Any widget; text in it gets the value style (Text Medium,
  /// medium weight, default text colour).
  final Widget value;

  /// An optional icon before the label, 20 px in the neutral icon colour.
  final Widget? icon;

  /// Side by side, stacked, or chosen from the width.
  ///
  /// When null, the enclosing [SDGADescriptionList]'s layout is used, or
  /// [SDGADescriptionLayout.auto] when there is none.
  final SDGADescriptionLayout? layout;

  /// The space around the row.
  ///
  /// When null, an item in an [SDGADescriptionList] has none (the list
  /// spaces its rows), and an item on its own has 12 above and below, the
  /// padding of a row in a list with dividers. So rows in a plain `Column`
  /// with an [SDGADivider] between them look like a list.
  final EdgeInsetsGeometry? padding;

  /// The direction of [text]'s own characters: right-to-left when its first
  /// strong (letter) character is right-to-left, left-to-right when it is
  /// left-to-right. A text without letters (numbers, a phone number, a date)
  /// is left-to-right unless it has Arabic-Indic digits.
  ///
  /// This is what [SDGADescriptionItem.text] uses when no direction is
  /// given.
  static TextDirection detectTextDirection(String text) {
    var arabicDigits = false;
    for (final int rune in text.runes) {
      if (_isRtlLetter(rune)) return TextDirection.rtl;
      if (_isArabicDigit(rune)) {
        arabicDigits = true;
      } else if (_isLtrLetter(rune)) {
        return TextDirection.ltr;
      }
    }
    return arabicDigits ? TextDirection.rtl : TextDirection.ltr;
  }

  static bool _isArabicDigit(int c) =>
      (c >= 0x0660 && c <= 0x0669) || (c >= 0x06F0 && c <= 0x06F9);

  static bool _isRtlLetter(int c) =>
      !_isArabicDigit(c) &&
      ((c >= 0x0590 && c <= 0x08FF) || // Hebrew, Arabic, Syriac, Thaana…
          (c >= 0xFB1D && c <= 0xFDFF) || // Hebrew and Arabic forms A
          (c >= 0xFE70 && c <= 0xFEFF) || // Arabic forms B
          (c >= 0x10800 && c <= 0x10FFF) ||
          (c >= 0x1E800 && c <= 0x1EFFF));

  static bool _isLtrLetter(int c) =>
      (c >= 0x41 && c <= 0x5A) ||
      (c >= 0x61 && c <= 0x7A) ||
      (c >= 0xC0 && c <= 0x24F && c != 0xD7 && c != 0xF7) ||
      (c >= 0x0370 && c <= 0x058F) || // Greek, Cyrillic, Armenian
      (c >= 0x0900 && c <= 0x1FFF) || // Indic, South-East Asian, …
      (c >= 0x2C00 && c <= 0x2DFF) ||
      (c >= 0x3040 && c <= 0xD7FF) || // CJK, Hangul
      (c >= 0xF900 && c <= 0xFAFF);

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final TextScaler textScaler = MediaQuery.textScalerOf(context);
    final SDGADescriptionLayout? listLayout = _SDGADescriptionListScope.maybeOf(
      context,
    )?.layout;
    final SDGADescriptionLayout effectiveLayout =
        layout ?? listLayout ?? SDGADescriptionLayout.auto;
    final EdgeInsetsGeometry effectivePadding =
        padding ??
        (listLayout != null
            ? EdgeInsets.zero
            : const EdgeInsets.symmetric(vertical: SDGANumbers.spacingLG));

    final TextStyle labelStyle = SDGATextStyles.textMediumRegular.copyWith(
      color: colors.texts.secondaryParagraph,
    );
    final TextStyle valueStyle = SDGATextStyles.textMediumMedium.copyWith(
      color: colors.texts.defaultColor,
    );

    final Widget result = _DescriptionLayout(
      layout: effectiveLayout,
      textDirection: Directionality.of(context),
      textScaler: textScaler,
      // Centres the icon on the label's first line.
      iconLineHeight: textScaler.scale(
        labelStyle.fontSize! * labelStyle.height!,
      ),
      icon: icon == null
          ? null
          : IconTheme.merge(
              data: IconThemeData(
                size: SDGAIconSizes.small,
                color: colors.icons.neutral,
              ),
              child: ExcludeSemantics(child: icon!),
            ),
      label: DefaultTextStyle.merge(
        style: labelStyle,
        textWidthBasis: TextWidthBasis.longestLine,
        child: label,
      ),
      value: DefaultTextStyle.merge(
        style: valueStyle,
        textWidthBasis: TextWidthBasis.longestLine,
        child: value,
      ),
    );

    // Read as "label, value"; an interactive value makes the item its link
    // or button.
    return MergeSemantics(
      child: Padding(padding: effectivePadding, child: result),
    );
  }
}

/// [SDGADescriptionItem]s in a column, with a divider between them.
///
/// [layout] applies to every item that doesn't set its own, so the rows of a
/// list are all side by side or all stacked.
///
/// ```dart
/// SDGACard(
///   effect: SDGACardEffect.stroke,
///   title: const Text('تفاصيل الطلب'),
///   child: SDGADescriptionList(
///     children: [
///       SDGADescriptionItem.text(label: 'رقم الطلب', value: 'REQ-2025-00123'),
///       SDGADescriptionItem.text(label: 'تاريخ التقديم', value: '12/05/2025'),
///     ],
///   ),
/// )
/// ```
class SDGADescriptionList extends StatelessWidget {
  /// Creates a list of description items.
  const SDGADescriptionList({
    super.key,
    required this.children,
    this.dividers = true,
    this.layout = SDGADescriptionLayout.auto,
    this.dense = false,
    this.emptyText,
  });

  /// The rows, usually [SDGADescriptionItem]s.
  final List<Widget> children;

  /// Whether a divider separates the rows. With dividers each row has
  /// 12 px above and below it (8 when [dense]); without, the rows are 16 px
  /// apart (8 when [dense]). There is no divider above the first row or
  /// below the last.
  final bool dividers;

  /// The layout of the items that don't set their own.
  final SDGADescriptionLayout layout;

  /// Whether the rows are closer together: 8 px above and below each row
  /// with [dividers], 8 px apart without. For a list inside a small card,
  /// such as one card per record in a list of results.
  ///
  /// The text and the space between a label and its value don't change.
  ///
  /// Since 2.0.0.
  final bool dense;

  /// What an [SDGADescriptionItem.text] in this list shows when its value
  /// is null or empty and it has no `emptyText` of its own, for example
  /// "—" or "غير محدد".
  ///
  /// When null, the localized "Not available"
  /// ([SDGALocalizations.descriptionEmptyValue]). An empty text with no
  /// letters or digits, such as "—", is read by screen readers as that
  /// localized text.
  ///
  /// Since 2.0.0.
  final String? emptyText;

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = [];
    final double space = dense ? SDGANumbers.spacingMD : SDGANumbers.spacingLG;
    final double gap = dense ? SDGANumbers.spacingMD : SDGANumbers.spacingXL;
    for (var i = 0; i < children.length; i++) {
      if (dividers) {
        if (i > 0) rows.add(const SDGADivider());
        rows.add(
          Padding(
            padding: EdgeInsets.only(
              top: i == 0 ? 0 : space,
              bottom: i == children.length - 1 ? 0 : space,
            ),
            child: children[i],
          ),
        );
      } else {
        if (i > 0) rows.add(SizedBox(height: gap));
        rows.add(children[i]);
      }
    }
    return _SDGADescriptionListScope(
      layout: layout,
      emptyText: emptyText,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: rows,
      ),
    );
  }
}

class _SDGADescriptionListScope extends InheritedWidget {
  const _SDGADescriptionListScope({
    required this.layout,
    required this.emptyText,
    required super.child,
  });

  final SDGADescriptionLayout layout;
  final String? emptyText;

  static _SDGADescriptionListScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SDGADescriptionListScope>();

  @override
  bool updateShouldNotify(_SDGADescriptionListScope oldWidget) =>
      layout != oldWidget.layout || emptyText != oldWidget.emptyText;
}

/// The value of an [SDGADescriptionItem.text] without a value.
class _SDGADescriptionEmptyValue extends StatelessWidget {
  const _SDGADescriptionEmptyValue({required this.emptyText});

  final String? emptyText;

  // A letter or a digit in any script.
  static final RegExp _wordCharacter = RegExp(r'[\p{L}\p{N}]', unicode: true);

  @override
  Widget build(BuildContext context) {
    final String fallback = SDGALocalizations.of(context).descriptionEmptyValue;
    final String text =
        emptyText ??
        _SDGADescriptionListScope.maybeOf(context)?.emptyText ??
        fallback;
    return Text(
      text,
      // "—" alone is read as "em dash", or not at all.
      semanticsLabel: _wordCharacter.hasMatch(text) ? null : fallback,
    );
  }
}

// The gap between the label and the value, side by side and stacked.
const double _kHorizontalGap = SDGANumbers.spacingXL;
const double _kVerticalGap = SDGANumbers.spacingXS;

// The gap between the icon and the label.
const double _kIconGap = SDGANumbers.spacingLG;

// Side by side, when the label and value don't both fit on one line, the
// label gets at most this share of the width (or what the value leaves).
const double _kLabelShare = 0.4;

enum _DescriptionSlot { icon, label, value }

class _DescriptionLayout
    extends SlottedMultiChildRenderObjectWidget<_DescriptionSlot, RenderBox> {
  const _DescriptionLayout({
    required this.layout,
    required this.textDirection,
    required this.textScaler,
    required this.iconLineHeight,
    required this.icon,
    required this.label,
    required this.value,
  });

  final SDGADescriptionLayout layout;
  final TextDirection textDirection;
  final TextScaler textScaler;
  final double iconLineHeight;
  final Widget? icon;
  final Widget label;
  final Widget value;

  @override
  Iterable<_DescriptionSlot> get slots => _DescriptionSlot.values;

  @override
  Widget? childForSlot(_DescriptionSlot slot) => switch (slot) {
    _DescriptionSlot.icon => icon,
    _DescriptionSlot.label => label,
    _DescriptionSlot.value => value,
  };

  @override
  _RenderDescriptionLayout createRenderObject(BuildContext context) =>
      _RenderDescriptionLayout(
        mode: layout,
        textDirection: textDirection,
        textScaler: textScaler,
        iconLineHeight: iconLineHeight,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderDescriptionLayout renderObject,
  ) {
    renderObject
      ..mode = layout
      ..textDirection = textDirection
      ..textScaler = textScaler
      ..iconLineHeight = iconLineHeight;
  }
}

typedef _ChildSizer = Size Function(RenderBox child, BoxConstraints c);
typedef _ChildBaseline = double? Function(
  RenderBox child,
  BoxConstraints c,
  TextBaseline b,
);

class _LayoutResult {
  const _LayoutResult({
    required this.size,
    required this.iconOffset,
    required this.labelOffset,
    required this.valueOffset,
    required this.labelConstraints,
  });

  final Size size;
  final Offset iconOffset;
  final Offset labelOffset;
  final Offset valueOffset;
  final BoxConstraints labelConstraints;
}

class _RenderDescriptionLayout extends RenderBox
    with SlottedContainerRenderObjectMixin<_DescriptionSlot, RenderBox> {
  _RenderDescriptionLayout({
    required this._mode,
    required this._textDirection,
    required this._textScaler,
    required this._iconLineHeight,
  });

  SDGADescriptionLayout get mode => _mode;
  SDGADescriptionLayout _mode;
  set mode(SDGADescriptionLayout value) {
    if (_mode == value) return;
    _mode = value;
    markNeedsLayout();
  }

  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  TextScaler get textScaler => _textScaler;
  TextScaler _textScaler;
  set textScaler(TextScaler value) {
    if (_textScaler == value) return;
    _textScaler = value;
    markNeedsLayout();
  }

  /// The height of the label's first line, which the icon is centred on.
  double get iconLineHeight => _iconLineHeight;
  double _iconLineHeight;
  set iconLineHeight(double value) {
    if (_iconLineHeight == value) return;
    _iconLineHeight = value;
    markNeedsLayout();
  }

  RenderBox? get _icon => childForSlot(_DescriptionSlot.icon);
  RenderBox? get _label => childForSlot(_DescriptionSlot.label);
  RenderBox? get _value => childForSlot(_DescriptionSlot.value);

  // In paint, hit test and semantics order: the icon, the label, then the
  // value.
  @override
  Iterable<RenderBox> get children => <RenderBox>[?_icon, ?_label, ?_value];

  bool _isHorizontal(double width) => switch (mode) {
    SDGADescriptionLayout.horizontal => true,
    SDGADescriptionLayout.vertical => false,
    SDGADescriptionLayout.auto =>
      width >= textScaler.scale(SDGADescriptionItem.stackBelowWidth),
  };

  /// The width the icon and its gap take before the label.
  double _iconExtent(double iconWidth) =>
      _icon == null ? 0 : iconWidth + _kIconGap;

  /// How far below the label's top the icon sits, centred on its first line.
  double _iconInset(double iconHeight) =>
      math.max(0, (iconLineHeight - iconHeight) / 2);

  /// The widths of the label and value columns, side by side in [width].
  (double, double) _columnWidths(double width) {
    final double available = math.max(0, width - _kHorizontalGap);
    final double labelWidth =
        _label?.getMaxIntrinsicWidth(double.infinity) ?? 0;
    final double valueWidth =
        _value?.getMaxIntrinsicWidth(double.infinity) ?? 0;
    if (labelWidth + valueWidth <= available) {
      return (labelWidth, available - labelWidth);
    }
    final double label = math.min(
      labelWidth,
      math.max(available * _kLabelShare, available - valueWidth),
    );
    return (label, available - label);
  }

  _LayoutResult _computeLayout(
    BoxConstraints constraints,
    _ChildSizer sizeChild,
    _ChildBaseline baselineOf,
  ) {
    final RenderBox? icon = _icon;
    final RenderBox? label = _label;
    final RenderBox? value = _value;
    final bool isRtl = textDirection == TextDirection.rtl;
    final double maxWidth = constraints.maxWidth;

    final Size iconSize = icon == null
        ? Size.zero
        : sizeChild(icon, BoxConstraints(maxWidth: maxWidth));
    final double iconExtent = _iconExtent(iconSize.width);
    // The width left for the label and value.
    final double contentMaxWidth = math.max(0, maxWidth - iconExtent);

    final bool horizontal = _isHorizontal(contentMaxWidth);
    final BoxConstraints labelConstraints;
    final BoxConstraints valueConstraints;
    final double naturalContentWidth;
    if (horizontal) {
      double labelColumn;
      double valueColumn;
      if (contentMaxWidth.isFinite) {
        (labelColumn, valueColumn) = _columnWidths(contentMaxWidth);
      } else {
        labelColumn = label?.getMaxIntrinsicWidth(double.infinity) ?? 0;
        valueColumn = value?.getMaxIntrinsicWidth(double.infinity) ?? 0;
      }
      labelConstraints = BoxConstraints(maxWidth: labelColumn);
      valueConstraints = BoxConstraints(maxWidth: valueColumn);
      naturalContentWidth = labelColumn + _kHorizontalGap + valueColumn;
    } else {
      labelConstraints = BoxConstraints(maxWidth: contentMaxWidth);
      valueConstraints = labelConstraints;
      naturalContentWidth = 0;
    }

    final Size labelSize = label == null
        ? Size.zero
        : sizeChild(label, labelConstraints);
    final Size valueSize = value == null
        ? Size.zero
        : sizeChild(value, valueConstraints);

    final double width = constraints.constrainWidth(
      contentMaxWidth.isFinite
          ? maxWidth
          : iconExtent +
                (horizontal
                    ? naturalContentWidth
                    : math.max(labelSize.width, valueSize.width)),
    );
    final double contentWidth = math.max(0, width - iconExtent);
    // The content's start edge: after the icon, at the right in RTL.
    final double contentLeft = isRtl ? 0 : iconExtent;

    double labelTop = 0;
    double valueTop;
    double contentHeight;
    double labelX;
    double valueX;
    if (horizontal) {
      // Line the first lines up by their baselines, or else by their tops.
      valueTop = 0;
      final double? labelBaseline = label == null
          ? null
          : baselineOf(label, labelConstraints, TextBaseline.alphabetic);
      final double? valueBaseline = value == null
          ? null
          : baselineOf(value, valueConstraints, TextBaseline.alphabetic);
      if (labelBaseline != null && valueBaseline != null) {
        final double ascent = math.max(labelBaseline, valueBaseline);
        labelTop = ascent - labelBaseline;
        valueTop = ascent - valueBaseline;
      }
      contentHeight = math.max(
        labelTop + labelSize.height,
        valueTop + valueSize.height,
      );
      // The label at the start edge, the value at the end edge.
      labelX = isRtl ? contentWidth - labelSize.width : 0;
      valueX = isRtl ? 0 : contentWidth - valueSize.width;
    } else {
      final double gap = label != null && value != null ? _kVerticalGap : 0;
      valueTop = labelSize.height + gap;
      contentHeight = valueTop + valueSize.height;
      // Both at the start edge.
      labelX = isRtl ? contentWidth - labelSize.width : 0;
      valueX = isRtl ? contentWidth - valueSize.width : 0;
    }

    // The icon follows the label's first line wherever the baselines put it.
    final double iconTop = labelTop + _iconInset(iconSize.height);
    final double height = math.max(
      contentHeight,
      icon == null ? 0 : iconTop + iconSize.height,
    );
    return _LayoutResult(
      size: constraints.constrain(Size(width, height)),
      iconOffset: Offset(isRtl ? width - iconSize.width : 0, iconTop),
      labelOffset: Offset(contentLeft + labelX, labelTop),
      valueOffset: Offset(contentLeft + valueX, valueTop),
      labelConstraints: labelConstraints,
    );
  }

  static void _place(RenderBox? child, Offset offset) {
    if (child != null) (child.parentData! as BoxParentData).offset = offset;
  }

  @override
  void performLayout() {
    final _LayoutResult result = _computeLayout(constraints, (child, c) {
      child.layout(c, parentUsesSize: true);
      return child.size;
    }, (child, c, baseline) => child.getDistanceToBaseline(baseline));
    size = result.size;
    _place(_icon, result.iconOffset);
    _place(_label, result.labelOffset);
    _place(_value, result.valueOffset);
  }

  _LayoutResult _computeDryLayoutResult(BoxConstraints constraints) =>
      _computeLayout(
        constraints,
        (child, c) => child.getDryLayout(c),
        (child, c, baseline) => child.getDryBaseline(c, baseline),
      );

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _computeDryLayoutResult(constraints).size;

  // The baseline is the label's first line.
  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final RenderBox? label = _label;
    if (label == null) return null;
    final double? distance = label.getDistanceToActualBaseline(baseline);
    if (distance == null) return null;
    return distance + (label.parentData! as BoxParentData).offset.dy;
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final RenderBox? label = _label;
    if (label == null) return null;
    final _LayoutResult result = _computeDryLayoutResult(constraints);
    final double? distance = label.getDryBaseline(
      result.labelConstraints,
      baseline,
    );
    if (distance == null) return null;
    return distance + result.labelOffset.dy;
  }

  double get _iconIntrinsicExtent =>
      _iconExtent(_icon?.getMaxIntrinsicWidth(double.infinity) ?? 0);

  @override
  double computeMinIntrinsicWidth(double height) {
    final double label = _label?.getMinIntrinsicWidth(height) ?? 0;
    final double value = _value?.getMinIntrinsicWidth(height) ?? 0;
    return _iconIntrinsicExtent +
        (mode == SDGADescriptionLayout.horizontal
            ? label + _kHorizontalGap + value
            : math.max(label, value));
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    final double label = _label?.getMaxIntrinsicWidth(height) ?? 0;
    final double value = _value?.getMaxIntrinsicWidth(height) ?? 0;
    return _iconIntrinsicExtent +
        (mode == SDGADescriptionLayout.vertical
            ? math.max(label, value)
            : label + _kHorizontalGap + value);
  }

  double _intrinsicHeight(double width, bool max) {
    double heightOf(RenderBox? child, double w) {
      if (child == null) return 0;
      return max
          ? child.getMaxIntrinsicHeight(w)
          : child.getMinIntrinsicHeight(w);
    }

    final RenderBox? icon = _icon;
    final double iconWidth = icon?.getMaxIntrinsicWidth(double.infinity) ?? 0;
    final double contentWidth = math.max(0, width - _iconExtent(iconWidth));
    final double iconHeight = icon == null
        ? 0
        : _iconInset(heightOf(icon, iconWidth)) + heightOf(icon, iconWidth);

    final double contentHeight;
    if (_isHorizontal(contentWidth)) {
      final (double labelWidth, double valueWidth) = contentWidth.isFinite
          ? _columnWidths(contentWidth)
          : (double.infinity, double.infinity);
      contentHeight = math.max(
        heightOf(_label, labelWidth),
        heightOf(_value, valueWidth),
      );
    } else {
      final double gap = _label != null && _value != null ? _kVerticalGap : 0;
      contentHeight =
          heightOf(_label, contentWidth) + gap + heightOf(_value, contentWidth);
    }
    return math.max(contentHeight, iconHeight);
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _intrinsicHeight(width, false);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _intrinsicHeight(width, true);

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final RenderBox child in children) {
      context.paintChild(
        child,
        (child.parentData! as BoxParentData).offset + offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final RenderBox child in children.toList().reversed) {
      final BoxParentData parentData = child.parentData! as BoxParentData;
      final bool hit = result.addWithPaintOffset(
        offset: parentData.offset,
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }
}
