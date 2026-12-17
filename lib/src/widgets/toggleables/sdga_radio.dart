// Derived from Flutter 3.50.3: `Radio` and `RawRadio`
// (packages/flutter/lib/src/material/radio.dart and
// packages/flutter/lib/src/widgets/raw_radio.dart).

import 'package:flutter/foundation.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

import 'sdga_radio_group_enabled.dart';
import 'toggleables.dart';

const double _kRippleRadius = 24.0;
const double _kOuterRadius = 12.0;
const double _kInnerRadius = 7.5;

/// A widget that displays a customizable radio button following SDGA design guidelines.
///
/// Used to select between a number of mutually exclusive values. When one radio
/// button in a group is selected, the other radio buttons in the group cease to
/// be selected. The values are of type `T`, the type parameter of the
/// [SDGARadio] class. Enums are commonly used for this purpose.
///
/// This widget typically has a [RadioGroup] ancestor, which takes in a
/// [RadioGroup.groupValue], and the [SDGARadio] under it with matching [value]
/// will be selected. The [RadioGroup] also provides keyboard navigation (arrow
/// keys move the selection, Tab moves focus into and out of the group) and
/// the radio group semantics.
///
/// ```dart
/// RadioGroup<String>(
///   groupValue: selectedValue,
///   onChanged: (value) => setState(() => selectedValue = value),
///   child: const Column(
///     children: <Widget>[
///       SDGARadio<String>(value: 'option1'),
///       SDGARadio<String>(value: 'option2'),
///     ],
///   ),
/// )
/// ```
class SDGARadio<T> extends StatefulWidget {
  /// Creates a basic SDGA Design radio button without label or additional messages.
  ///
  /// {@template sdga.radio}
  /// This widget typically has a [RadioGroup] ancestor, which takes in a
  /// [RadioGroup.groupValue], and the [SDGARadio] under it with matching
  /// [value] will be selected.
  ///
  /// The radio button itself does not maintain any state. Instead, when the
  /// radio button is selected, the widget calls [RadioGroup.onChanged]. Most
  /// widgets that use a radio button will listen for that callback and rebuild
  /// the [RadioGroup] with a new [RadioGroup.groupValue] to update the visual
  /// appearance of the radio button.
  /// {@endtemplate}
  const SDGARadio({
    super.key,
    required this.value,
    @Deprecated(
      'Use a RadioGroup ancestor to manage group value instead. '
      'This feature was deprecated after v1.2.0.',
    )
    this.groupValue,
    @Deprecated(
      'Use RadioGroup to handle value change instead. '
      'This feature was deprecated after v1.2.0.',
    )
    this.onChanged,
    this.readonly = false,
    this.toggleable = false,
    this.focusNode,
    this.autofocus = false,
    this.style = SDGAToggleableStyle.brand,
    this.disableFocusBorder = false,
    this.groupRegistry,
    this.enabled,
  }) : label = null,
       labelText = null,
       alertMessage = null,
       helperText = null,
       alertType = SDGAAlertType.error;

  /// Creates a SDGA Design radio button with additional layout options.
  ///
  /// This constructor allows for a more complex layout including a label,
  /// helper text, and alert messages. Either [label] or [labelText] must
  /// be provided.
  ///
  /// {@macro sdga.radio}
  const SDGARadio.layout({
    super.key,
    required this.value,
    @Deprecated(
      'Use a RadioGroup ancestor to manage group value instead. '
      'This feature was deprecated after v1.2.0.',
    )
    this.groupValue,
    @Deprecated(
      'Use RadioGroup to handle value change instead. '
      'This feature was deprecated after v1.2.0.',
    )
    this.onChanged,
    this.readonly = false,
    this.toggleable = false,
    this.focusNode,
    this.autofocus = false,
    this.style = SDGAToggleableStyle.brand,
    this.disableFocusBorder = false,
    this.groupRegistry,
    this.enabled,
    this.label,
    this.labelText,
    this.helperText,
    this.alertMessage,
    this.alertType = SDGAAlertType.error,
  }) : assert(
         label != null || labelText != null,
         'You need to provide either label or labelText',
       );

  /// The value represented by this radio button.
  ///
  /// This radio button is selected when this value matches the group value of
  /// its [RadioGroup] ancestor (or of [groupRegistry]).
  final T value;

  /// The currently selected value for a group of radio buttons.
  ///
  /// This radio button is considered selected if its [value] matches the
  /// [groupValue].
  ///
  /// Ignored when this radio has a [groupRegistry] or a [RadioGroup] ancestor
  /// of the same type `T`.
  ///
  /// This is deprecated, use [RadioGroup] to manage group value instead.
  @Deprecated(
    'Use a RadioGroup ancestor to manage group value instead. '
    'This feature was deprecated after v1.2.0.',
  )
  final T? groupValue;

  /// Called when the user selects this radio button.
  ///
  /// The radio button passes [value] as a parameter to this callback. The radio
  /// button does not actually change state until the parent widget rebuilds the
  /// radio button with the new [groupValue].
  ///
  /// If null, and there is no [RadioGroup] ancestor or [groupRegistry], the
  /// radio button will be displayed as disabled.
  ///
  /// The provided callback will not be invoked if this radio button is already
  /// selected and [toggleable] is not set to true.
  ///
  /// If the [toggleable] is set to true, tapping a already selected radio will
  /// invoke this callback with `null` as value.
  ///
  /// Ignored when this radio has a [groupRegistry] or a [RadioGroup] ancestor
  /// of the same type `T`.
  ///
  /// This is deprecated, use [RadioGroup] to handle value change instead.
  @Deprecated(
    'Use RadioGroup to handle value change instead. '
    'This feature was deprecated after v1.2.0.',
  )
  final ValueChanged<T?>? onChanged;

  /// Set to true if this radio button is allowed to be returned to an
  /// indeterminate state by selecting it again when selected.
  ///
  /// To indicate returning to an indeterminate state, [RadioGroup.onChanged]
  /// will be called with null.
  ///
  /// If true, [RadioGroup.onChanged] is called with [value] when selected while
  /// [RadioGroup.groupValue] != [value], and with null when selected again
  /// while [RadioGroup.groupValue] == [value].
  ///
  /// If false, [RadioGroup.onChanged] will be called with [value] when it is
  /// selected while [RadioGroup.groupValue] != [value], and only by selecting
  /// another radio button in the group (i.e. changing the value of
  /// [RadioGroup.groupValue]) can this radio button be unselected.
  ///
  /// The default is false.
  final bool toggleable;

  /// {@macro flutter.widgets.Focus.focusNode}
  final FocusNode? focusNode;

  /// {@macro flutter.widgets.Focus.autofocus}
  final bool autofocus;

  /// Whether this is a read only radio or not, this is only reflected
  /// when the [style] is set to [SDGAToggleableStyle.brand] it will draw
  /// the inner circle as green instead of the disabled color
  ///
  /// A read-only radio cannot be selected, and the [RadioGroup] keyboard
  /// navigation skips it.
  ///
  /// The default is false.
  final bool readonly;

  /// The style for this radio button, whether to use brand colors or neutral colors
  ///
  /// The default is [SDGAToggleableStyle.brand]
  final SDGAToggleableStyle style;

  /// A custom widget to be used as the label.
  ///
  /// {@macro sdga.text_style}
  ///
  /// If both [label] and [labelText] are provided, [label] takes precedence.
  /// This allows for more complex label layouts when needed.
  final Widget? label;

  /// The text to be displayed as the label.
  ///
  /// This text provides context or describes the option being selected or deselected.
  /// Ignored if [label] is provided.
  final String? labelText;

  /// Additional information provided to assist users in understanding the
  /// purpose or implications of selecting the radio.
  final String? helperText;

  /// A notification that appears when a user interacts with the radio
  /// in a way that triggers a specific condition or action.
  final String? alertMessage;

  /// The type of alert associated with the radio, which determines the
  /// color and style of the alert.
  final SDGAAlertType alertType;

  /// Whether to disable the focus border around the radio button.
  ///
  /// When set to true, the focus border will not be drawn even when
  /// the radio button is focused. This is useful when the radio is
  /// used within a layout that provides its own focus indication.
  ///
  /// The default is false.
  final bool disableFocusBorder;

  /// {@macro flutter.widget.RawRadio.groupRegistry}
  ///
  /// Unless provided, the [BuildContext] will be used to look up the ancestor
  /// [RadioGroupRegistry].
  final RadioGroupRegistry<T>? groupRegistry;

  /// Whether this widget is interactive.
  ///
  /// If not provided, this widget will be interactable if one of the following
  /// is true:
  ///
  /// * A [onChanged] is provided.
  /// * Having a [RadioGroup] with the same type T above this widget.
  /// * A [groupRegistry] is provided.
  ///
  /// If this is set to true, one of the above condition must also be true.
  /// Otherwise, an assertion error is thrown.
  ///
  /// A [readonly] radio is never interactive.
  final bool? enabled;

  @override
  State<SDGARadio<T>> createState() => _SDGARadioState<T>();
}

class _SDGARadioState<T> extends State<SDGARadio<T>> {
  FocusNode? _internalFocusNode;
  FocusNode get _focusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  bool get _enabled =>
      SDGARadioGroupEnabled.of(context) &&
      (widget.enabled ??
          (widget.onChanged != null ||
              widget.groupRegistry != null ||
              RadioGroup.maybeOf<T>(context) != null));

  _RadioRegistry<T>? _internalRadioRegistry;

  /// The registry this radio registers to, in upstream's order of precedence:
  /// [SDGARadio.groupRegistry], then a [RadioGroup] ancestor, then the
  /// deprecated [SDGARadio.groupValue] and [SDGARadio.onChanged].
  RadioGroupRegistry<T> get _effectiveRegistry {
    if (widget.groupRegistry != null) {
      return widget.groupRegistry!;
    }

    final RadioGroupRegistry<T>? inheritedRegistry = RadioGroup.maybeOf<T>(
      context,
    );
    if (inheritedRegistry != null) {
      return inheritedRegistry;
    }

    // Handles deprecated API.
    return _internalRadioRegistry ??= _RadioRegistry<T>(this);
  }

  @override
  void dispose() {
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    assert(
      !(widget.enabled ?? false) ||
          widget.onChanged != null ||
          widget.groupRegistry != null ||
          RadioGroup.maybeOf<T>(context) != null,
      'SDGARadio is enabled but has no SDGARadio.onChanged or registry above',
    );
    assert(debugCheckHasMaterial(context));
    return _SDGARawRadio<T>(
      radio: widget,
      focusNode: _focusNode,
      groupRegistry: _effectiveRegistry,
      enabled: _enabled && !widget.readonly,
    );
  }
}

/// A registry for deprecated API.
// TODO: Remove this once the deprecated API is removed.
class _RadioRegistry<T> extends RadioGroupRegistry<T> {
  _RadioRegistry(this.state);
  final _SDGARadioState<T> state;

  @override
  T? get groupValue => state.widget.groupValue;

  @override
  ValueChanged<T?> get onChanged => state.widget.onChanged!;

  @override
  void registerClient(RadioClient<T> radio) {}

  @override
  void unregisterClient(RadioClient<T> radio) {}
}

/// The SDGA counterpart of [RawRadio]: the toggleable that registers to a
/// [RadioGroupRegistry] and paints the SDGA radio.
class _SDGARawRadio<T> extends StatefulWidget {
  const _SDGARawRadio({
    required this.radio,
    required this.focusNode,
    required this.groupRegistry,
    required this.enabled,
  });

  final SDGARadio<T> radio;
  final FocusNode focusNode;
  final RadioGroupRegistry<T> groupRegistry;
  final bool enabled;

  @override
  State<_SDGARawRadio<T>> createState() => _SDGARawRadioState<T>();
}

class _SDGARawRadioState<T> extends State<_SDGARawRadio<T>>
    with TickerProviderStateMixin, SDGAToggleableStateMixin, RadioClient<T> {
  final _RadioPainter _painter = _RadioPainter();

  @override
  FocusNode get focusNode => widget.focusNode;

  @override
  bool get enabled => isInteractive;

  @override
  T get radioValue => widget.radio.value;

  @override
  void initState() {
    // This has to be before the init state because the
    // [SDGAToggleableStateMixin] expects the [value] to be up-to-date when it
    // inits its state.
    registry = widget.groupRegistry;
    super.initState();
  }

  /// Handle selection status changed.
  ///
  /// If `selected` is false, nothing happens.
  ///
  /// If `selected` is true, select this radio, i.e. the registry's onChanged
  /// is called with [SDGARadio.value].
  ///
  /// If `selected` is null, unselect this radio, i.e. the registry's onChanged
  /// is called with null.
  void _handleChanged(bool? selected) {
    assert(registry != null);
    if (!(selected ?? true)) {
      return;
    }
    if (selected ?? false) {
      registry!.onChanged(widget.radio.value);
    } else {
      registry!.onChanged(null);
    }
  }

  @override
  void didUpdateWidget(_SDGARawRadio<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    registry = widget.groupRegistry;
    animateToValue(); // The registry's group value may have changed.
  }

  @override
  void dispose() {
    _painter.dispose();
    super.dispose();
    registry = null;
  }

  @override
  ValueChanged<bool?>? get onChanged =>
      registry != null && widget.enabled ? _handleChanged : null;

  @override
  bool get isReadonly => widget.radio.readonly;

  @override
  bool get tristate => widget.radio.toggleable;

  @override
  bool? get value => widget.radio.value == registry?.groupValue;

  @override
  Duration? get reactionAnimationDuration => kRadialReactionDuration;

  @override
  Widget build(BuildContext context) {
    final SDGARadio<T> radio = widget.radio;
    final bool selected = value!;
    final WidgetStateProperty<MouseCursor> effectiveMouseCursor =
        WidgetStateProperty.resolveWith<MouseCursor>((Set<WidgetState> states) {
          return RadioTheme.of(context).mouseCursor?.resolve(states) ??
              WidgetStateProperty.resolveAs<MouseCursor>(
                WidgetStateMouseCursor.clickable,
                states,
              );
        });
    final bool hasLabel = radio.label != null || radio.labelText != null;
    final bool? accessibilitySelected;
    String? semanticsHint;
    // Apple devices also use `selected` to annotate radio button's semantics
    // state.
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
        accessibilitySelected = null;
        semanticsHint = null;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        accessibilitySelected = selected;
        // Only provide hint for unselected radio buttons to avoid duplication
        // of the selected state announcement. Selected state is already
        // announced by iOS via the 'selected' property.
        if (!selected) {
          semanticsHint = WidgetsLocalizations.of(
            context,
          ).radioButtonUnselectedLabel;
        }
    }

    Widget child = CustomPaint(
      size: const Size.square(32),
      painter: _painter
        ..position = position
        ..reaction = reaction
        ..reactionFocusFade = reactionFocusFade
        ..reactionHoverFade = reactionHoverFade
        ..isPressed = states.contains(WidgetState.pressed)
        ..isFocused = states.contains(WidgetState.focused)
        ..isHovered = states.contains(WidgetState.hovered)
        ..isActive = states.contains(WidgetState.selected)
        ..isDisabled = states.contains(WidgetState.disabled)
        ..isReadonly = radio.readonly
        ..style = radio.style == SDGAToggleableStyle.brand
            ? _SDGARadioStyle.brand(
                colors: SDGAColorScheme.of(context),
                disableFocusBorder: radio.disableFocusBorder || hasLabel,
              )
            : _SDGARadioStyle.neutral(
                colors: SDGAColorScheme.of(context),
                disableFocusBorder: radio.disableFocusBorder || hasLabel,
              ),
    );

    if (hasLabel) {
      child = SDGAToggleableLayout(
        toggleable: child,
        label: radio.label,
        labelText: radio.labelText,
        helperText: radio.helperText,
        alertMessage: radio.alertMessage,
        alertType: radio.alertType,
        // A read-only control is not disabled, so its label keeps its colour.
        states: radio.readonly
            ? states.difference(const <WidgetState>{WidgetState.disabled})
            : states,
      );
    }
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      selected: accessibilitySelected,
      hint: semanticsHint,
      child: buildSDGAToggleable(
        focusNode: focusNode,
        autofocus: radio.autofocus,
        mouseCursor: effectiveMouseCursor,
        child: child,
      ),
    );
  }
}

class _RadioPainter extends SDGAToggleablePainter<_SDGARadioStyle> {
  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = (Offset.zero & size).center;
    Color color = Color.lerp(
      style.inactiveColor,
      style.activeColor,
      position.value,
    )!;
    if (isFocused) {
      final focusColor = Color.lerp(
        style.inactiveColor,
        style.activeFocusedColor,
        position.value,
      )!;
      color = Color.lerp(color, focusColor, reactionFocusFade.value)!;
    }
    if (isHovered) {
      final hoverColor = Color.lerp(
        style.inactiveColor,
        style.activeHoveredColor,
        position.value,
      )!;
      color = Color.lerp(color, hoverColor, reactionHoverFade.value)!;
    }
    if (isPressed) {
      final pressedColor = Color.lerp(
        style.inactiveColor,
        style.activePressedColor,
        position.value,
      )!;
      color = Color.lerp(color, pressedColor, reaction.value)!;
    }
    if (isDisabled) {
      final disabledColor = Color.lerp(
        style.inactiveDisabledColor,
        style.activeDisabledColor,
        position.value,
      )!;
      color = disabledColor;
    }

    // Ripple
    if (!reactionHoverFade.isDismissed &&
        (!style.disableFocusBorder || !isFocused)) {
      canvas.drawCircle(
        center,
        _kRippleRadius * reactionHoverFade.value,
        Paint()..color = style.rippleColor,
      );
    }

    // Outer circle
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, _kOuterRadius, paint);
    if (isReadonly && style.activeReadonlyColor != null) {
      paint.color = style.activeReadonlyColor!;
    }

    // Inner circle
    if (!position.isDismissed) {
      paint.style = PaintingStyle.fill;
      canvas.drawCircle(center, _kInnerRadius * position.value, paint);
    }

    // Press circle
    if (!reaction.isDismissed && position.isDismissed) {
      canvas.drawCircle(
        center,
        _kOuterRadius,
        Paint()..color = style.inactivePressedBackgroundColor,
      );
    }

    // Focus border
    if (isFocused && !style.disableFocusBorder) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size),
          const Radius.circular(SDGANumbers.radiusExtraSmall),
        ),
        Paint()
          ..color = style.focusBorderColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }
}

class _SDGARadioStyle {
  final bool disableFocusBorder;
  final Color focusBorderColor;
  final Color activeColor;
  final Color inactiveColor;
  final Color activeHoveredColor;
  final Color activeFocusedColor;
  final Color activePressedColor;
  final Color inactivePressedBackgroundColor;
  final Color activeDisabledColor;
  final Color activeBorderDisabledColor;
  final Color inactiveDisabledColor;
  final Color rippleColor;
  final Color? activeReadonlyColor;

  _SDGARadioStyle({
    required this.disableFocusBorder,
    required this.focusBorderColor,
    required this.activeColor,
    required this.inactiveColor,
    required this.activeHoveredColor,
    required this.activeFocusedColor,
    required this.activePressedColor,
    required this.inactivePressedBackgroundColor,
    required this.activeDisabledColor,
    required this.activeBorderDisabledColor,
    required this.inactiveDisabledColor,
    required this.rippleColor,
    this.activeReadonlyColor,
  });

  factory _SDGARadioStyle.brand({
    required SDGAColorScheme colors,
    bool disableFocusBorder = false,
  }) {
    return _SDGARadioStyle(
      disableFocusBorder: disableFocusBorder,
      focusBorderColor: colors.borders.black,
      activeColor: colors.controls.primaryChecked,
      inactiveColor: colors.controls.border,
      activeHoveredColor: colors.controls.primaryHovered,
      activeFocusedColor: colors.controls.primaryFocused,
      activePressedColor: colors.controls.primaryPressed,
      inactivePressedBackgroundColor: colors.controls.pressed,
      activeDisabledColor: colors.globals.borderDisabled,
      activeBorderDisabledColor: colors.globals.borderDisabled,
      inactiveDisabledColor: colors.globals.borderDisabled,
      rippleColor: colors.controls.rippleEffect,
      activeReadonlyColor: colors.controls.primaryChecked,
    );
  }

  factory _SDGARadioStyle.neutral({
    required SDGAColorScheme colors,
    bool disableFocusBorder = false,
  }) {
    return _SDGARadioStyle(
      disableFocusBorder: disableFocusBorder,
      focusBorderColor: colors.borders.black,
      activeColor: colors.controls.neutralChecked,
      inactiveColor: colors.controls.border,
      activeHoveredColor: colors.controls.neutralHovered,
      activeFocusedColor: colors.controls.neutralFocused,
      activePressedColor: colors.controls.neutralPressed,
      inactivePressedBackgroundColor: colors.controls.pressed,
      activeDisabledColor: colors.controls.disabled,
      activeBorderDisabledColor: colors.globals.borderDisabled,
      inactiveDisabledColor: colors.globals.borderDisabled,
      rippleColor: colors.controls.rippleEffect,
    );
  }

  @override
  int get hashCode => Object.hashAll([
    disableFocusBorder,
    focusBorderColor,
    activeColor,
    inactiveColor,
    activeHoveredColor,
    activeFocusedColor,
    activePressedColor,
    inactivePressedBackgroundColor,
    activeDisabledColor,
    activeBorderDisabledColor,
    inactiveDisabledColor,
    rippleColor,
  ]);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is _SDGARadioStyle &&
            disableFocusBorder == other.disableFocusBorder &&
            focusBorderColor == other.focusBorderColor &&
            activeColor == other.activeColor &&
            inactiveColor == other.inactiveColor &&
            activeHoveredColor == other.activeHoveredColor &&
            activeFocusedColor == other.activeFocusedColor &&
            activePressedColor == other.activePressedColor &&
            inactivePressedBackgroundColor ==
                other.inactivePressedBackgroundColor &&
            activeDisabledColor == other.activeDisabledColor &&
            activeBorderDisabledColor == other.activeBorderDisabledColor &&
            inactiveDisabledColor == other.inactiveDisabledColor &&
            rippleColor == other.rippleColor;
  }
}
