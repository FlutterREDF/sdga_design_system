// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// Defines the available sizes for an SDGALink.
enum SDGALinkSize {
  /// A smaller variant of the link.
  ///
  /// Typically used in dense layouts or when the link needs to be more compact,
  /// such as within paragraphs or alongside other small components.
  small,

  /// The standard size variant of the link.
  ///
  /// This is the default size and is suitable for most use cases, particularly
  /// when the link stands alone or needs to maintain consistent sizing with
  /// other medium-sized components.
  medium,
}

/// A widget that displays an interactive link with customizable styling.
///
/// This widget provides a standard link component that can be styled with different
/// appearances and sizes. It supports various interactions like tap, long press,
/// hover, and focus changes, and can optionally include an icon.
///
/// ```dart
/// SDGALink(
///   child: const Text('Click me'),
///   onPressed: () {
///     print('Link pressed');
///   },
/// )
/// ```
class SDGALink extends StatelessWidget {
  /// Creates an SDGALink widget
  const SDGALink({
    super.key,
    this.style = SDGAWidgetStyle.brand,
    this.size = SDGALinkSize.medium,
    this.inline = false,
    this.visited = false,
    this.onPressed,
    this.onLongPress,
    this.onHover,
    this.onFocusChange,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.icon,
    this.child,
  });

  /// Called when the link is tapped or otherwise activated.
  ///
  /// If this callback and [onLongPress] are null, then the link will be disabled.
  final VoidCallback? onPressed;

  /// Called when the link is long-pressed.
  ///
  /// If this callback and [onPressed] are null, then the link will be disabled.
  final VoidCallback? onLongPress;

  /// Called when a pointer enters or exits the link response area.
  ///
  /// The value passed to the callback is true if a pointer has entered this
  /// part of the material and false if a pointer has exited this part of the
  /// material.
  final ValueChanged<bool>? onHover;

  /// Handler called when the focus changes.
  ///
  /// Called with true if this widget's node gains focus, and false if it loses
  /// focus.
  final ValueChanged<bool>? onFocusChange;

  /// {@macro flutter.widgets.Focus.focusNode}
  final FocusNode? focusNode;

  /// {@macro flutter.widgets.Focus.autofocus}
  final bool autofocus;

  /// {@macro flutter.material.inkwell.statesController}
  final WidgetStatesController? statesController;

  /// The label of this link.
  ///
  /// Typically a [Text] widget. The label is laid out with the width the
  /// link is given, so a [Row] label should use
  /// `mainAxisSize: MainAxisSize.min`, or it stretches the link to the full
  /// width.
  ///
  /// {@macro sdga.text_style}
  ///
  /// {@macro flutter.widgets.ProxyWidget.child}
  final Widget? child;

  /// The icon to display inside the link.
  ///
  /// {@template sdga.icon_style}
  /// The [Icon.size] and [Icon.color] of the icon is configured automatically
  /// using an [IconTheme] and therefore should not be explicitly given in the
  /// icon widget.
  /// {@endtemplate}
  ///
  /// See [Icon], [ImageIcon].
  ///
  /// In an [inline] link with a [Text] label, the icon is placed in the text
  /// as a [WidgetSpan]; its size comes from the [IconTheme] there too, so it
  /// doesn't grow with the text scale.
  final Widget? icon;

  /// Customizes this link's appearance.
  final SDGAWidgetStyle style;

  /// Defines the size of this link.
  final SDGALinkSize size;

  /// Whether to add an [TextDecoration.underline] under the link's text.
  ///
  /// An inline link with an [icon] and a [Text] label ([Text.new] or
  /// [Text.rich]) flows like a link inside a paragraph: when the label
  /// wraps, the icon follows its last word, on its last line. A single-line
  /// label looks the same as without [inline] (apart from the underline).
  /// Other labels, and links that aren't inline, keep the icon beside the
  /// label, centred on its first line.
  final bool inline;

  /// Whether the link has been visited.
  final bool visited;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);

    return MergeSemantics(
      child: Semantics(
        container: true,
        link: true,
        enabled: onPressed != null || onLongPress != null,
        child: DefaultTextStyle(
          style: _textStyle,
          // A label that wraps is only as wide as its longest line, so the
          // icon stays next to it.
          textWidthBasis: TextWidthBasis.longestLine,
          child: IconTheme.merge(
            data: IconThemeData(size: _iconSize),
            child: SDGAAction(
              onTap: onPressed,
              onLongPress: onLongPress,
              autofocus: autofocus,
              onFocusChange: onFocusChange,
              onHover: onHover,
              focusNode: focusNode,
              statesController: statesController,
              border: WidgetStateProperty.resolveWith(
                (states) => SDGAUtils.resolveWidgetState(
                  states,
                  fallback: null,
                  focused: Border.all(
                    color: style == SDGAWidgetStyle.onColor
                        ? colors.borders.white
                        : colors.borders.black,
                    width: 2,
                    strokeAlign: BorderSide.strokeAlignOutside,
                  ),
                ),
              ),
              textColor: WidgetStateProperty.resolveWith(
                (states) => _getForegroundColor(states, colors),
              ),
              borderRadius: const BorderRadius.all(
                Radius.circular(SDGANumbers.radiusExtraSmall),
              ),
              child: _buildContent(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final Widget? child = this.child;
    final Widget? icon = this.icon;
    if (icon == null) {
      // Loose, so a label that fits keeps its width and a longer one wraps.
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [if (child != null) Flexible(child: child)],
      );
    }
    if (child == null) return icon;

    if (inline && child is Text) return _buildInlineText(context, child, icon);

    final Widget spacedIcon = Padding(
      padding: const EdgeInsetsDirectional.only(start: SDGANumbers.spacingMD),
      child: icon,
    );
    // The label wraps next to the icon, and the icon stays centred on the
    // label's first line, as it is on the single line of the Figma. An
    // inline link whose label isn't a Text gets this layout too: its label
    // can't share lines with a span.
    final TextScaler textScaler = MediaQuery.textScalerOf(context);
    final TextStyle style = _textStyle;
    final double lineHeight =
        textScaler.scale(style.fontSize!) * (style.height ?? 1);
    final double rowHeight = lineHeight > _iconSize ? lineHeight : _iconSize;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          child: Padding(
            // Centres a single line on an icon taller than the line.
            padding: EdgeInsets.only(top: (rowHeight - lineHeight) / 2),
            child: child,
          ),
        ),
        SizedBox(
          height: rowHeight,
          child: Center(widthFactor: 1, child: spacedIcon),
        ),
      ],
    );
  }

  /// An inline link whose label is a plain [Text]: the icon is a
  /// [WidgetSpan] after the label's last word, so it wraps with the text,
  /// like a link inside a paragraph.
  Widget _buildInlineText(BuildContext context, Text text, Widget icon) {
    final TextScaler textScaler =
        text.textScaler ?? MediaQuery.textScalerOf(context);
    final TextStyle style = _textStyle.merge(text.style);
    final double fontSize = style.fontSize ?? kDefaultFontSize;
    final double lineHeight = textScaler.scale(fontSize) * (style.height ?? 1);
    // RichText scales a WidgetSpan's child by the text scale at the font
    // size of its enclosing span (here the Text's style). The icon and its
    // gap keep their size, as in the Row layout, so they are laid out
    // divided by that scale.
    final double scale = textScaler.scale(fontSize) / fontSize;
    if (scale <= 0) return text;
    // The icon sits in a box as tall as a line (or the icon, when taller),
    // centred, and the box shares the text's baseline: the box is the line
    // box, so the icon is where the Row layout puts it next to a single line.
    final double boxHeight = lineHeight > _iconSize ? lineHeight : _iconSize;
    final TextPainter painter = TextPainter(
      text: TextSpan(text: ' ', style: style),
      textDirection: text.textDirection ?? Directionality.of(context),
      textScaler: textScaler,
      strutStyle: text.strutStyle,
      textHeightBehavior:
          text.textHeightBehavior ?? DefaultTextHeightBehavior.maybeOf(context),
    )..layout();
    final double baseline =
        painter.computeDistanceToActualBaseline(TextBaseline.alphabetic) +
        (boxHeight - lineHeight) / 2;
    painter.dispose();
    final Widget placeholder = _InlineBaseline(
      baseline: baseline / scale,
      child: IconTheme.merge(
        data: IconThemeData(size: _iconSize / scale),
        child: SizedBox(
          height: boxHeight / scale,
          child: Center(
            widthFactor: 1,
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: SDGANumbers.spacingMD / scale,
              ),
              child: icon,
            ),
          ),
        ),
      ),
    );
    return Text.rich(
      TextSpan(
        children: [
          text.textSpan ?? TextSpan(text: text.data),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: placeholder,
          ),
        ],
      ),
      key: text.key,
      style: text.style,
      strutStyle: text.strutStyle,
      textAlign: text.textAlign,
      textDirection: text.textDirection,
      locale: text.locale,
      softWrap: text.softWrap,
      overflow: text.overflow,
      textScaler: text.textScaler,
      maxLines: text.maxLines,
      semanticsLabel: text.semanticsLabel,
      semanticsIdentifier: text.semanticsIdentifier,
      textWidthBasis: text.textWidthBasis,
      textHeightBehavior: text.textHeightBehavior,
      selectionColor: text.selectionColor,
    );
  }

  TextStyle get _textStyle {
    TextStyle style;
    switch (size) {
      case SDGALinkSize.small:
        style = SDGATextStyles.textSmallRegular;
        break;
      case SDGALinkSize.medium:
        style = SDGATextStyles.textMediumRegular;
        break;
    }
    return style.copyWith(decoration: inline ? TextDecoration.underline : null);
  }

  double get _iconSize {
    switch (size) {
      case SDGALinkSize.small:
        return 16.0;
      case SDGALinkSize.medium:
        return 20.0;
    }
  }

  Color _getForegroundColor(Set<WidgetState> states, SDGAColorScheme colors) {
    switch (style) {
      case SDGAWidgetStyle.neutral:
        return _getNeutralColors(states, colors);
      case SDGAWidgetStyle.brand:
        return _getBrandColors(states, colors);
      case SDGAWidgetStyle.onColor:
        return _getOnColorColors(states, colors);
    }
  }

  Color _getBrandColors(Set<WidgetState> states, SDGAColorScheme colors) {
    return SDGAUtils.resolveWidgetState(
      states,
      fallback: visited ? colors.links.primaryVisited : colors.links.primary,
      hovered: colors.links.primaryHovered,
      pressed: colors.links.primaryPressed,
      focused: colors.links.primaryFocused,
      selected: colors.links.primaryFocused,
      disabled: colors.links.disabled,
    );
  }

  Color _getNeutralColors(Set<WidgetState> states, SDGAColorScheme colors) {
    return SDGAUtils.resolveWidgetState(
      states,
      fallback: visited ? colors.links.neutralVisited : colors.links.neutral,
      hovered: colors.links.neutralHovered,
      pressed: colors.links.neutralPressed,
      focused: colors.links.neutralFocused,
      selected: colors.links.neutralFocused,
      disabled: colors.links.disabled,
    );
  }

  Color _getOnColorColors(Set<WidgetState> states, SDGAColorScheme colors) {
    return SDGAUtils.resolveWidgetState(
      states,
      fallback: visited ? colors.links.onColorVisited : colors.links.onColor,
      hovered: colors.links.onColorHovered,
      pressed: colors.links.onColorPressed,
      focused: colors.links.onColorFocused,
      selected: colors.links.onColorFocused,
      disabled: colors.links.onColorDisabled,
    );
  }
}

/// Reports [baseline] as its child's baseline, so a [WidgetSpan] can line up
/// a box without text with the text around it.
class _InlineBaseline extends SingleChildRenderObjectWidget {
  const _InlineBaseline({required this.baseline, super.child});

  final double baseline;

  @override
  _RenderInlineBaseline createRenderObject(BuildContext context) =>
      _RenderInlineBaseline(baseline);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderInlineBaseline renderObject,
  ) {
    renderObject.baseline = baseline;
  }
}

class _RenderInlineBaseline extends RenderProxyBox {
  _RenderInlineBaseline(this._baseline);

  double get baseline => _baseline;
  double _baseline;
  set baseline(double value) {
    if (value == _baseline) return;
    _baseline = value;
    markNeedsLayout();
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) => _baseline;

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => _baseline;
}
