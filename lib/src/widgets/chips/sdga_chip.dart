// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

const double _kGap = SDGANumbers.spacingXS;
const double _kHorizontalPadding = SDGANumbers.spacingLG;
const double _kFocusRingWidth = 3.0;
// The focus ring is drawn 1px outside the chip, so its stroke centre sits
// 1px + half its width away from the chip's edge.
const double _kFocusRingOffset = 1.0 + _kFocusRingWidth / 2;
const Duration _kAnimationDuration = Duration(milliseconds: 100);

/// A compact element that shows a short label and can be selected, pressed
/// or removed.
///
/// Use chips for filters, multi-select values, suggestions and small actions.
/// To show a status or category that can't be tapped, use [SDGATag].
///
/// What a chip does depends on its callbacks:
///
/// * [onSelected]: a filter chip. A tap calls `onSelected(!selected)`, and
///   the parent rebuilds the chip with the new [selected] value.
/// * [onPressed]: an action chip. A tap calls [onPressed].
/// * [onDeleted]: shows a delete button after the label (the
///   [deleteIcon], an "X" by default). The delete button can be focused and
///   activated with the keyboard. It can be combined with either of the
///   above, or used alone so that only the delete button reacts (an input
///   chip, where toggling would make no sense).
///
/// With none of them, the chip just displays its label: it isn't tappable or
/// focusable, but keeps its normal colors. To show the chip as disabled, set
/// [enabled] to false.
///
/// {@tool snippet}
///
/// A filter chip:
///
/// ```dart
/// SDGAChip(
///   label: const Text('Open now'),
///   selected: openNow,
///   onSelected: (value) => setState(() => openNow = value),
/// )
/// ```
/// {@end-tool}
///
/// {@tool snippet}
///
/// A removable chip with a leading icon. Only the delete button reacts to
/// taps:
///
/// ```dart
/// SDGAChip(
///   style: SDGAWidgetStyle.neutral,
///   leadingIcon: const Icon(SDGAIconsStroke.location01),
///   label: const Text('Riyadh'),
///   onDeleted: () => removeCity('Riyadh'),
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [SDGATag], for non-interactive labels.
///  * [SDGAContentSwitcher], for choosing exactly one of a few options.
class SDGAChip extends StatefulWidget {
  /// Creates an SDGA chip.
  ///
  /// [onSelected] and [onPressed] can't both be set. [trailingIcon] can't be
  /// set together with [onDeleted], because the delete button takes the
  /// trailing slot (use [deleteIcon] to change it).
  const SDGAChip({
    super.key,
    required this.label,
    this.leadingIcon,
    this.trailingIcon,
    this.selected = false,
    this.onSelected,
    this.onPressed,
    this.onDeleted,
    this.deleteIcon,
    this.deleteButtonTooltipMessage,
    this.style = SDGAWidgetStyle.brand,
    this.size = SDGAWidgetSize.large,
    this.rounded = true,
    this.enabled = true,
    this.focusNode,
    this.autofocus = false,
  }) : assert(
         onSelected == null || onPressed == null,
         'A chip is either selectable (onSelected) or an action (onPressed), '
         'not both.',
       ),
       assert(
         onDeleted == null || trailingIcon == null,
         'The delete button uses the trailing slot. Use deleteIcon to change '
         'its icon instead of trailingIcon.',
       );

  /// The chip's label, usually a [Text].
  ///
  /// It is limited to one line and ends with an ellipsis if there isn't
  /// enough room.
  final Widget label;

  /// An optional icon before the label, usually an [Icon].
  ///
  /// It is sized for the chip's [size] and takes the label's color.
  final Widget? leadingIcon;

  /// An optional icon after the label, usually an [Icon].
  ///
  /// It is sized for the chip's [size] and takes the label's color. It can't
  /// be used together with [onDeleted].
  final Widget? trailingIcon;

  /// Whether the chip is selected.
  ///
  /// The parent owns this value: [onSelected] reports the new value, and the
  /// parent rebuilds the chip with it.
  final bool selected;

  /// Called with the new selection state when the user taps the chip.
  ///
  /// Setting it makes this a selectable (filter) chip.
  final ValueChanged<bool>? onSelected;

  /// Called when the user taps the chip.
  ///
  /// Setting it makes this an action chip.
  final VoidCallback? onPressed;

  /// Called when the user taps the delete button.
  ///
  /// Setting it shows a delete button after the label.
  final VoidCallback? onDeleted;

  /// The icon of the delete button.
  ///
  /// Defaults to an "X" icon (`SDGAIconsStroke.cancel01`).
  final Widget? deleteIcon;

  /// The delete button's tooltip (shown on long press, or on hover with a
  /// mouse) and accessibility label.
  ///
  /// Defaults to [MaterialLocalizations.deleteButtonTooltip].
  final String? deleteButtonTooltipMessage;

  /// The color style of the chip.
  ///
  /// * [SDGAWidgetStyle.brand] (default): green, the DGA "Primary" chip.
  /// * [SDGAWidgetStyle.neutral]: gray.
  /// * [SDGAWidgetStyle.onColor]: for chips placed on a colored or image
  ///   background.
  final SDGAWidgetStyle style;

  /// The size of the chip: 32, 24 or 20 pixels high for large (default),
  /// medium and small.
  ///
  /// The chip grows taller if the label needs more room, for example when the
  /// system text size is increased.
  final SDGAWidgetSize size;

  /// Whether the chip is pill-shaped (default) or has slightly rounded
  /// corners.
  final bool rounded;

  /// Whether the chip is enabled.
  ///
  /// A disabled chip uses the disabled colors and ignores taps, including on
  /// its delete button.
  final bool enabled;

  /// {@macro flutter.widgets.Focus.focusNode}
  final FocusNode? focusNode;

  /// {@macro flutter.widgets.Focus.autofocus}
  final bool autofocus;

  @override
  State<SDGAChip> createState() => _SDGAChipState();
}

class _SDGAChipState extends State<SDGAChip> {
  final WidgetStatesController _states = WidgetStatesController();
  FocusNode? _internalFocusNode;

  // The chip's ring shows only when the chip itself has focus, not when its
  // delete button (a descendant) has it, so the chip needs its node.
  FocusNode get _focusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void dispose() {
    _states.dispose();
    _internalFocusNode?.dispose();
    super.dispose();
  }

  VoidCallback? get _onTap {
    if (!widget.enabled) return null;
    final ValueChanged<bool>? onSelected = widget.onSelected;
    if (onSelected != null) return () => onSelected(!widget.selected);
    return widget.onPressed;
  }

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final _ChipMetrics metrics = _ChipMetrics.of(widget.size);
    final BorderRadius borderRadius = BorderRadius.circular(
      widget.rounded ? SDGANumbers.radiusFull : SDGANumbers.radiusSmall,
    );
    final bool enabled = widget.enabled;
    final VoidCallback? onTap = _onTap;

    // The delete button sits outside the padded row so that its tap area
    // takes the gap before it, the end padding and the chip's full height,
    // not just the 10-18px icon.
    final Widget? deleteButton = widget.onDeleted != null
        ? _DeleteButton(
            onDeleted: enabled ? widget.onDeleted : null,
            ringColor: colors.icons.defaultColor,
            minHeight: metrics.height,
            tooltip:
                widget.deleteButtonTooltipMessage ??
                MaterialLocalizations.of(context).deleteButtonTooltip,
            child: widget.deleteIcon ?? const Icon(SDGAIconsStroke.cancel01),
          )
        : null;

    final Widget content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: metrics.height),
      child: IconTheme.merge(
        data: IconThemeData(size: metrics.iconSize),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start: _kHorizontalPadding,
                  end: deleteButton == null ? _kHorizontalPadding : 0,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.leadingIcon != null) ...[
                      widget.leadingIcon!,
                      const SizedBox(width: _kGap),
                    ],
                    Flexible(
                      child: DefaultTextStyle.merge(
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        child: widget.label,
                      ),
                    ),
                    if (widget.trailingIcon != null) ...[
                      const SizedBox(width: _kGap),
                      widget.trailingIcon!,
                    ],
                  ],
                ),
              ),
            ),
            ?deleteButton,
          ],
        ),
      ),
    );

    return Semantics(
      container: true,
      button: onTap != null,
      enabled: enabled,
      child: CustomPaint(
        foregroundPainter: _FocusRingPainter(
          states: _states,
          focusNode: _focusNode,
          color: colors.icons.defaultColor,
          borderRadius: borderRadius,
        ),
        child: SDGAAction(
          statesController: _states,
          focusNode: _focusNode,
          autofocus: widget.autofocus,
          canRequestFocus: onTap != null,
          // Only selectable chips report a selection state to accessibility.
          selected: widget.onSelected != null ? widget.selected : null,
          animationDuration: widget.style == SDGAWidgetStyle.onColor
              ? Duration.zero
              : _kAnimationDuration,
          borderRadius: borderRadius,
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => _backgroundColor(states, colors, enabled),
          ),
          textColor: WidgetStateProperty.resolveWith(
            (states) => _foregroundColor(states, colors, enabled),
          ),
          textStyle: WidgetStatePropertyAll(metrics.textStyle),
          onTap: onTap,
          child: content,
        ),
      ),
    );
  }

  // State priority: disabled, selected, pressed, hovered, focused. `enabled`
  // comes from the widget rather than WidgetState.disabled, because a chip
  // without onSelected or onPressed has no tap action but isn't disabled.
  Color _backgroundColor(
    Set<WidgetState> states,
    SDGAColorScheme colors,
    bool enabled,
  ) {
    final ChipColorScheme chips = colors.chips;
    final bool pressed = states.contains(WidgetState.pressed);
    final bool hovered = states.contains(WidgetState.hovered);
    final bool focused = states.contains(WidgetState.focused);

    switch (widget.style) {
      case SDGAWidgetStyle.brand:
        if (!enabled) return colors.globals.backgroundDisabled;
        if (widget.selected) return colors.backgrounds.primary;
        if (pressed) return colors.backgrounds.primary400;
        if (hovered) return colors.backgrounds.primary200;
        return colors.backgrounds.primary50;
      case SDGAWidgetStyle.neutral:
        if (!enabled) return colors.globals.backgroundDisabled;
        if (widget.selected) return chips.backgroundNeutralSelected;
        if (pressed) return colors.backgrounds.neutral300;
        if (hovered) return chips.backgroundNeutralHovered;
        if (focused) return chips.backgroundNeutralFocused;
        return chips.backgroundNeutralDefault;
      case SDGAWidgetStyle.onColor:
        if (!enabled) return chips.backgroundOnColorDisabled;
        if (widget.selected) return chips.backgroundOnColorSelected;
        if (pressed) return chips.backgroundOnColorPressed;
        if (hovered) return chips.backgroundOnColorHovered;
        if (focused) return chips.backgroundOnColorFocused;
        return chips.backgroundOnColorDefault;
    }
  }

  Color _foregroundColor(
    Set<WidgetState> states,
    SDGAColorScheme colors,
    bool enabled,
  ) {
    switch (widget.style) {
      case SDGAWidgetStyle.brand:
        if (!enabled) return colors.globals.textDefaultDisabled;
        if (widget.selected) return colors.texts.onColorPrimary;
        if (states.contains(WidgetState.pressed)) {
          return colors.buttons.backgroundPrimaryPressed;
        }
        return colors.texts.primarySaFlag;
      case SDGAWidgetStyle.neutral:
        if (!enabled) return colors.globals.textDefaultDisabled;
        if (widget.selected) return colors.texts.onColorPrimary;
        return colors.texts.defaultColor;
      case SDGAWidgetStyle.onColor:
        if (!enabled) return colors.globals.textDefaultOnColorDisabled;
        return colors.texts.defaultColor;
    }
  }
}

class _ChipMetrics {
  const _ChipMetrics(this.height, this.iconSize, this.textStyle);

  final double height;
  final double iconSize;
  final TextStyle textStyle;

  static _ChipMetrics of(SDGAWidgetSize size) {
    switch (size) {
      case SDGAWidgetSize.large:
        return const _ChipMetrics(32, 18, SDGATextStyles.textMediumMedium);
      case SDGAWidgetSize.medium:
        return const _ChipMetrics(24, 14, SDGATextStyles.textExtraSmallMedium);
      case SDGAWidgetSize.small:
        return const _ChipMetrics(
          20,
          10,
          SDGATextStyles.textExtraExtraSmallSemiBold,
        );
    }
  }
}

class _DeleteButton extends StatefulWidget {
  const _DeleteButton({
    required this.onDeleted,
    required this.ringColor,
    required this.minHeight,
    required this.tooltip,
    required this.child,
  });

  /// Null when the chip is disabled.
  final VoidCallback? onDeleted;
  final Color ringColor;

  /// The chip's height, so the tap area covers it fully.
  final double minHeight;

  /// Shown as a tooltip and used as the button's accessibility label.
  final String tooltip;
  final Widget child;

  @override
  State<_DeleteButton> createState() => _DeleteButtonState();
}

class _DeleteButtonState extends State<_DeleteButton> {
  final WidgetStatesController _states = WidgetStatesController();

  @override
  void dispose() {
    _states.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // SDGAAction makes the button focusable and lets Enter/Space activate
    // it. It sets no colors, so the icon keeps the chip's label color. Its
    // tap area is the gap, the icon, the chip's end padding and the full
    // chip height; the focus ring is drawn around the icon only.
    Widget button = SDGAAction(
      statesController: _states,
      onTap: widget.onDeleted,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: widget.minHeight),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: _kGap,
            end: _kHorizontalPadding,
          ),
          child: Center(
            widthFactor: 1,
            child: CustomPaint(
              foregroundPainter: _FocusRingPainter(
                states: _states,
                color: widget.ringColor,
                borderRadius: BorderRadius.circular(SDGANumbers.radiusFull),
              ),
              child: ExcludeSemantics(child: widget.child),
            ),
          ),
        ),
      ),
    );
    if (widget.onDeleted != null) {
      // The label is already the button's semantics label below, so the
      // tooltip adds no semantics of its own.
      button = SDGATooltip(body: Text(widget.tooltip), child: button);
    }
    return Semantics(
      container: true,
      button: true,
      enabled: widget.onDeleted != null,
      label: widget.tooltip,
      child: button,
    );
  }
}

/// Paints the keyboard focus ring outside a chip or its delete button, as in
/// the DGA design: a 3px ring 1px away from the edge, in the default icon
/// color.
class _FocusRingPainter extends CustomPainter {
  _FocusRingPainter({
    required this.states,
    required this.color,
    required this.borderRadius,
    this.focusNode,
  }) : super(
         repaint: focusNode == null
             ? states
             : Listenable.merge([states, focusNode]),
       );

  final WidgetStatesController states;

  /// When set, the ring only shows while this node has primary focus, not
  /// while a descendant (the delete button) has focus.
  final FocusNode? focusNode;
  final Color color;
  final BorderRadius borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    if (states.value.contains(WidgetState.disabled) ||
        !states.value.contains(WidgetState.focused) ||
        (focusNode != null && !focusNode!.hasPrimaryFocus)) {
      return;
    }
    final RRect ring = borderRadius
        .toRRect(Offset.zero & size)
        .inflate(_kFocusRingOffset);
    canvas.drawRRect(
      ring,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _kFocusRingWidth
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_FocusRingPainter oldDelegate) =>
      oldDelegate.states != states ||
      oldDelegate.focusNode != focusNode ||
      oldDelegate.color != color ||
      oldDelegate.borderRadius != borderRadius;
}
