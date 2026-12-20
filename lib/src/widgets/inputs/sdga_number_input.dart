import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:sdga_design_system/src/shared/digits.dart';
import 'package:sdga_design_system/src/src.dart';
import 'package:sdga_design_system/src/widgets/inputs/input_size_metrics.dart';
import 'package:sdga_design_system/src/widgets/inputs/sdga_input_decorator.dart';
import 'package:sdga_icons/sdga_icons.dart';

const Radius _affixRadius = Radius.circular(SDGANumbers.radiusSmall);

// How often a held step button repeats, once the long press is recognized.
const Duration _kRepeatInterval = Duration(milliseconds: 100);

/// A SDGA Design number input: a text field for a number, with a button on
/// each side that steps the value up or down.
///
/// The increase (+) button is the field's prefix and the decrease (-) button
/// its suffix, as in the DGA design. Both follow the reading direction, so in
/// a right-to-left layout the + button is on the right.
///
/// ## Value
///
/// The field keeps its own value, which starts as [value]. Whenever the user
/// types a number or presses a button, [onChanged] is called with the new
/// value; `null` means the field is empty. When the parent passes a
/// different [value], the field shows it. So the widget works both with and
/// without a parent that stores the value.
///
/// When [decimalPlaces] is 0 (the default) the field accepts whole numbers
/// only and reports [int]s. Otherwise it accepts up to [decimalPlaces]
/// digits after the decimal separator and reports [double]s rounded to that
/// many places.
///
/// ## Bounds
///
/// The buttons and the arrow keys never step outside [min] and [max], and the
/// button that would is disabled. A typed number is reported as it is while
/// the user types (so a [Form] validator can explain the bounds), and is
/// clamped to [min] and [max] when the field loses focus or is submitted.
///
/// ## Input
///
/// The field shows a numeric keyboard and only accepts digits, a decimal
/// separator when [decimalPlaces] is positive and a leading minus sign when
/// negative numbers are allowed (when [min] is null or negative). Eastern
/// Arabic (٠-٩) and Persian (۰-۹) digits are accepted and shown as Western
/// digits, and the Arabic decimal separator `٫` is read as the decimal
/// point. A typed `,` is read as the decimal point too, as on Arabic and
/// European keyboards. Commas are dropped as thousands separators instead
/// when the number also has a decimal point ("1,234.5") or when a pasted
/// number has three digits after each comma ("1,234"), and the Arabic
/// thousands separator `٬` is always dropped.
///
/// The number is always laid out left to right, so a minus sign stays
/// before the digits in a right-to-left layout.
///
/// While the field has the focus, the up and down arrow keys step the value.
/// Holding a button down repeats its step.
///
/// With [groupDigits], the whole part of the number is grouped in thousands
/// with commas as the user types ("1,234,567.5"); the commas are not part of
/// the value.
///
/// ## Amounts
///
/// [SDGANumberInput.amount] is a field for an amount of money in Saudi
/// riyals: the Riyal sign ([SDGARiyalAffix]) on the left of the field in
/// both directions, thousands grouped, two decimals and no step buttons.
///
/// See also:
///
///  * [SDGANumberFormField], which integrates this field with a [Form].
///  * [SDGATextField], the text field this widget is built on.
class SDGANumberInput extends StatefulWidget {
  /// Creates a SDGA number input.
  ///
  /// The [decoration] must not have a prefix or a suffix while [showButtons]
  /// is true, since the step buttons take those places.
  const SDGANumberInput({
    super.key,
    this.value,
    this.onChanged,
    this.onSubmitted,
    this.min,
    this.max,
    this.clampOnBlur = true,
    this.step = 1,
    this.decimalPlaces = 0,
    this.decoration = const SDGAInputDecoration(),
    this.enabled,
    this.readOnly = false,
    this.focusNode,
    this.autofocus = false,
    this.textInputAction,
    this.textAlign = TextAlign.start,
    this.showButtons = true,
    this.buttonStyle,
    this.increaseButtonLabel,
    this.decreaseButtonLabel,
    this.groupDigits = false,
    this.scrollPadding = const EdgeInsets.all(20.0),
  }) : _riyal = false,
       assert(step > 0, 'step must be positive.'),
       assert(
         decimalPlaces >= 0 && decimalPlaces <= 20,
         'decimalPlaces must be between 0 and 20.',
       ),
       assert(
         min == null || max == null || min <= max,
         'min must not be greater than max.',
       ),
       assert(
         decimalPlaces > 0 || step % 1 == 0,
         'step must be a whole number when decimalPlaces is 0.',
       );

  /// Creates a field for an amount of money in Saudi riyals.
  ///
  /// It's an [SDGANumberInput] with the Riyal sign ([SDGARiyalAffix]) on
  /// the left of the field, in Arabic too, the whole part of the number
  /// grouped in thousands as the user types ([groupDigits]), and no step
  /// buttons. By default it takes amounts from 0 with up to two decimals
  /// (halalas), reports them as [double]s and shows them with two decimals
  /// once the field loses focus: "1,500.00". Pass `decimalPlaces: 0` for
  /// whole riyals ([int]s).
  ///
  /// Eastern Arabic digits and the Arabic decimal separator are accepted,
  /// as in every [SDGANumberInput].
  ///
  /// The [decoration] must not have a prefix or a suffix: the sign takes
  /// the left one.
  ///
  /// ```dart
  /// SDGANumberInput.amount(
  ///   value: amount,
  ///   onChanged: (num? value) => setState(() => amount = value),
  ///   decoration: const SDGAInputDecoration(label: SDGALabel('المبلغ')),
  /// )
  /// ```
  const SDGANumberInput.amount({
    super.key,
    this.value,
    this.onChanged,
    this.onSubmitted,
    this.min = 0,
    this.max,
    this.clampOnBlur = true,
    this.decimalPlaces = 2,
    this.decoration = const SDGAInputDecoration(),
    this.enabled,
    this.readOnly = false,
    this.focusNode,
    this.autofocus = false,
    this.textInputAction,
    this.textAlign = TextAlign.start,
    this.scrollPadding = const EdgeInsets.all(20.0),
  }) : step = 1,
       showButtons = false,
       buttonStyle = null,
       increaseButtonLabel = null,
       decreaseButtonLabel = null,
       groupDigits = true,
       _riyal = true,
       assert(
         decimalPlaces >= 0 && decimalPlaces <= 20,
         'decimalPlaces must be between 0 and 20.',
       ),
       assert(
         min == null || max == null || min <= max,
         'min must not be greater than max.',
       );

  /// The number shown in the field, or null for an empty field.
  ///
  /// When this changes, the field shows the new value, replacing whatever
  /// the user typed.
  final num? value;

  /// Called when the user changes the value, by typing or with the buttons
  /// or the arrow keys.
  ///
  /// The value is null when the field is empty. While the user types, it can
  /// be outside [min] and [max]; it is clamped when the field loses focus or
  /// is submitted, and [onChanged] is called again if that changed it.
  ///
  /// So a button that reads the last value while the field still has focus,
  /// such as "Go" in a dialog, can get an out-of-range number: clamp it
  /// there (`value.clamp(min, max)`), or check the range in
  /// [SDGANumberFormField.validator].
  final ValueChanged<num?>? onChanged;

  /// Called when the user submits the field, for example with the keyboard's
  /// done button, with the value after clamping it to [min] and [max]
  /// (as typed when [clampOnBlur] is false).
  final ValueChanged<num?>? onSubmitted;

  /// The smallest value allowed, or null for no lower bound.
  ///
  /// The minus sign can only be typed when this is null or negative.
  final num? min;

  /// The largest value allowed, or null for no upper bound.
  ///
  /// A typed value above it is lowered to it when the field loses focus,
  /// unless [clampOnBlur] is false. When the limit is a rule the user should
  /// be told about (not more than the amount owed), set [clampOnBlur] to
  /// false, or leave this null, and check it in the form field's validator,
  /// so the number the user typed isn't changed silently.
  final num? max;

  /// Whether a typed value outside [min] and [max] is brought into range
  /// when the field loses focus or is submitted. Defaults to true.
  ///
  /// Set it to false when the bounds are rules to explain rather than
  /// enforce, such as "not more than the amount owed": the value stays as
  /// typed (only rounded to [decimalPlaces]), [onChanged] and [onSubmitted]
  /// report it, and [SDGANumberFormField.validator] can tell the user why
  /// it's wrong. The buttons and arrow keys still stop at [min] and [max].
  ///
  /// Since 2.0.2.
  final bool clampOnBlur;

  /// How much the buttons and the arrow keys change the value.
  ///
  /// Must be positive and a multiple of the smallest number the field can
  /// show (1 when [decimalPlaces] is 0, 0.1 when it is 1, and so on), so
  /// that every step changes the shown value. Defaults to 1.
  final num step;

  /// How many digits the user can type after the decimal separator, from 0
  /// to 20.
  ///
  /// When 0 (the default), the field only accepts whole numbers and its
  /// values are [int]s. Otherwise its values are [double]s, rounded to this
  /// many places and shown with exactly this many places once the field
  /// loses focus.
  final int decimalPlaces;

  /// The decoration to show around the field: its label, hint, helper and
  /// error texts and its style.
  ///
  /// The [SDGAInputDecorationStyle.filledLighter] style uses subtle step
  /// buttons, as in the DGA design. See [buttonStyle].
  final SDGAInputDecoration decoration;

  /// If false, the field and its buttons are disabled.
  ///
  /// If non-null this overrides the [decoration]'s
  /// [SDGAInputDecoration.enabled].
  final bool? enabled;

  /// Whether the value can only be read.
  ///
  /// A read-only field can still be focused and its text selected, but
  /// neither typing nor the buttons change the value. The buttons keep their
  /// normal look, as in the DGA design.
  final bool readOnly;

  /// {@macro flutter.widgets.Focus.focusNode}
  final FocusNode? focusNode;

  /// {@macro flutter.widgets.editableText.autofocus}
  final bool autofocus;

  /// {@macro flutter.widgets.TextField.textInputAction}
  final TextInputAction? textInputAction;

  /// {@macro flutter.widgets.editableText.textAlign}
  ///
  /// The number itself is always laid out left to right, so that a minus
  /// sign stays before the digits in a right-to-left layout. [TextAlign.start]
  /// and [TextAlign.end] still follow the ambient [Directionality]: in a
  /// right-to-left layout the default puts the number on the right.
  final TextAlign textAlign;

  /// Whether to show the increase and decrease buttons.
  ///
  /// The arrow keys step the value either way. Defaults to true.
  final bool showButtons;

  /// The look of the step buttons.
  ///
  /// If null, the buttons are [SDGAInputAffixStyle.subtle] (no fill) when the
  /// [decoration]'s style is [SDGAInputDecorationStyle.filledLighter], and
  /// [SDGAInputAffixStyle.solid] otherwise, as in the DGA design.
  final SDGAInputAffixStyle? buttonStyle;

  /// The label assistive technologies read for the increase button.
  ///
  /// Defaults to [SDGALocalizations.increaseButtonLabel]: "Increase", or
  /// "زيادة" when the app's locale is Arabic.
  final String? increaseButtonLabel;

  /// The label assistive technologies read for the decrease button.
  ///
  /// Defaults to [SDGALocalizations.decreaseButtonLabel]: "Decrease", or
  /// "إنقاص" when the app's locale is Arabic.
  final String? decreaseButtonLabel;

  /// Whether to group the whole part of the number in thousands with
  /// commas, as the user types and once the field loses focus:
  /// "1,234,567.5".
  ///
  /// The commas only show the number: [onChanged] gets the number. While it's
  /// true, a typed `,` is still read as the decimal point, as on Arabic and
  /// European keyboards, and pasted text such as "1,234" is read as grouped.
  /// Defaults to false; [SDGANumberInput.amount] sets it.
  final bool groupDigits;

  /// {@macro flutter.widgets.editableText.scrollPadding}
  ///
  /// The default is enough above a fixed [SDGABottomActionBar] in
  /// `SDGAScaffold.bottomNavigationBar`: the body ends at the top of the bar
  /// (or of the keyboard), so a focused field never scrolls behind it. Raise
  /// the bottom only when something is drawn over the scroll view, such as
  /// a bar with `SDGAScaffold.extendBody` or one in a [Stack]: by that
  /// widget's height.
  final EdgeInsets scrollPadding;

  // Whether the field shows the Riyal sign: set by SDGANumberInput.amount.
  final bool _riyal;

  /// Whether the field accepts negative numbers: true when [min] is null or
  /// negative.
  bool get allowsNegative => min == null || min! < 0;

  @override
  State<SDGANumberInput> createState() => _SDGANumberInputState();
}

class _SDGANumberInputState extends State<SDGANumberInput> {
  late final TextEditingController _controller;
  FocusNode? _internalFocusNode;
  num? _value;
  Timer? _repeatTimer;

  FocusNode get _focusNode => widget.focusNode ?? _internalFocusNode!;

  bool get _isEnabled => widget.enabled ?? widget.decoration.enabled;

  bool get _canChange => _isEnabled && !widget.readOnly;

  // The value the buttons step from: what the user typed, if it is a number,
  // or else the last value.
  num? get _currentValue => _parse(_controller.text) ?? _value;

  bool get _canIncrease => _nextValue(1) != null;

  bool get _canDecrease => _nextValue(-1) != null;

  // The generation of the enclosing SDGANumberInputResync, if any.
  int? _resyncGeneration;

  late _NumberTextInputFormatter _formatter = _createFormatter();

  _NumberTextInputFormatter _createFormatter() => _NumberTextInputFormatter(
    allowNegative: widget.allowsNegative,
    decimalPlaces: widget.decimalPlaces,
    groupDigits: widget.groupDigits,
  );

  @override
  void initState() {
    super.initState();
    _value = widget.value == null ? null : _round(widget.value!);
    _controller = TextEditingController(text: _format(_value));
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode(debugLabel: 'SDGANumberInput');
    }
    _focusNode.addListener(_handleFocusChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final int? generation = context
        .dependOnInheritedWidgetOfExactType<SDGANumberInputResync>()
        ?.generation;
    if (_resyncGeneration != null && generation != _resyncGeneration) {
      // The form field was reset: show its value even if it didn't change,
      // replacing text like a lone "-" that isn't a number yet.
      _stopRepeat();
      _value = widget.value == null ? null : _round(widget.value!);
      _setText(_format(_value));
    }
    _resyncGeneration = generation;
  }

  @override
  void didUpdateWidget(SDGANumberInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _internalFocusNode)?.removeListener(
        _handleFocusChanged,
      );
      if (widget.focusNode == null) {
        _internalFocusNode ??= FocusNode(debugLabel: 'SDGANumberInput');
      } else {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      }
      _focusNode.addListener(_handleFocusChanged);
    }
    if (widget.min != oldWidget.min ||
        widget.decimalPlaces != oldWidget.decimalPlaces ||
        widget.groupDigits != oldWidget.groupDigits) {
      _formatter = _createFormatter();
      if (widget.groupDigits != oldWidget.groupDigits) {
        _setText(_format(_parse(_controller.text) ?? _value));
      }
    }
    if (widget.value != oldWidget.value && widget.value != _value) {
      _value = widget.value == null ? null : _round(widget.value!);
      _setText(_format(_value));
    } else if (widget.decimalPlaces != oldWidget.decimalPlaces &&
        _value != null) {
      // Show and report the value with the new number of places. While the
      // user types, the text is left alone until the field loses focus.
      final num rounded = _round(_value!);
      if (!_focusNode.hasFocus) _setText(_format(rounded));
      if (rounded != _value) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _report(rounded);
        });
      } else {
        _value = rounded;
      }
    }
    if (!_canChange) _stopRepeat();
  }

  @override
  void dispose() {
    _stopRepeat();
    _focusNode.removeListener(_handleFocusChanged);
    _internalFocusNode?.dispose();
    _controller.dispose();
    super.dispose();
  }

  // Rounds [value] to [SDGANumberInput.decimalPlaces], so the field reports
  // an int when that is 0, and a double without float noise otherwise.
  num _round(num value) {
    if (widget.decimalPlaces == 0) return value.round();
    final double rounded = double.parse(
      value.toStringAsFixed(widget.decimalPlaces),
    );
    // -0.0 would show as "-0.00".
    return rounded == 0 ? 0.0 : rounded;
  }

  num _clamp(num value) {
    num result = value;
    if (widget.min != null && result < widget.min!) result = widget.min!;
    if (widget.max != null && result > widget.max!) result = widget.max!;
    return _round(result);
  }

  String _format(num? value) {
    if (value == null) return '';
    final String text = widget.decimalPlaces == 0
        ? value.round().toString()
        : value.toStringAsFixed(widget.decimalPlaces);
    return widget.groupDigits ? _groupThousands(text) : text;
  }

  num? _parse(String rawText) {
    final String text = widget.groupDigits
        ? rawText.replaceAll(',', '')
        : rawText;
    if (widget.decimalPlaces == 0) return int.tryParse(text);
    final double? parsed = double.tryParse(text);
    return parsed == null || !parsed.isFinite ? null : parsed;
  }

  void _setText(String text) {
    if (_controller.text == text) return;
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _report(num? value) {
    if (value == _value) return;
    _value = value;
    widget.onChanged?.call(value);
  }

  void _handleTextChanged(String text) {
    // Rebuild for the buttons' enabled state, which follows the typed text.
    setState(() {});
    _report(_parse(text));
  }

  // Clamps (unless clampOnBlur is false) and rounds what the user typed, and
  // shows it in the canonical format.
  void _commit() {
    final num? parsed = _parse(_controller.text);
    final num? committed = parsed == null
        ? null
        : widget.clampOnBlur
        ? _clamp(parsed)
        : _round(parsed);
    _setText(_format(committed));
    if (mounted) setState(() {});
    _report(committed);
  }

  void _handleFocusChanged() {
    if (_focusNode.hasFocus) return;
    if (_canChange) {
      _commit();
    } else {
      // A read-only or disabled field never reports a change: it only shows
      // its value in the canonical format.
      _setText(_format(_value));
      if (mounted) setState(() {});
    }
  }

  void _handleSubmitted(String _) {
    _commit();
    widget.onSubmitted?.call(_value);
  }

  // The value one step in [direction] would give, or null if the value
  // cannot step that way: at the bound, or when the step is too small to
  // change the value shown with [SDGANumberInput.decimalPlaces].
  num? _nextValue(int direction) {
    if (!_canChange) return null;
    final num? current = _currentValue;
    if (current != null) {
      if (direction > 0 && widget.max != null && current >= widget.max!) {
        return null;
      }
      if (direction < 0 && widget.min != null && current <= widget.min!) {
        return null;
      }
    }
    final num next = _clamp((current ?? 0) + direction * widget.step);
    if (current != null && next == _round(current)) return null;
    return next;
  }

  // Whether [SDGANumberInput.step] is a multiple of the smallest number the
  // field can show, 10^-decimalPlaces.
  bool _debugStepIsRepresentable() {
    final double units =
        widget.step * math.pow(10, widget.decimalPlaces).toDouble();
    return (units - units.round()).abs() <= 1e-9 * math.max(1.0, units.abs());
  }

  // Steps the value by [direction] steps and returns whether another step in
  // the same direction is possible.
  bool _step(int direction) {
    final num? next = _nextValue(direction);
    if (next == null) return false;
    _setText(_format(next));
    setState(() {});
    _report(next);
    return _nextValue(direction) != null;
  }

  void _startRepeat(int direction) {
    _stopRepeat();
    if (!_step(direction)) return;
    _repeatTimer = Timer.periodic(_kRepeatInterval, (Timer timer) {
      if (!mounted || !_step(direction)) _stopRepeat();
    });
  }

  void _stopRepeat() {
    _repeatTimer?.cancel();
    _repeatTimer = null;
  }

  String _defaultLabel(bool increase) {
    final SDGALocalizations localizations = SDGALocalizations.of(context);
    return increase
        ? localizations.increaseButtonLabel
        : localizations.decreaseButtonLabel;
  }

  Widget _buildButton({
    required bool increase,
    required SDGAInputAffixStyle style,
  }) {
    final int direction = increase ? 1 : -1;
    final bool canStep = increase ? _canIncrease : _canDecrease;
    return _StepButton(
      icon: increase ? SDGAIconsStroke.plusSign : SDGAIconsStroke.minusSign,
      label:
          (increase
              ? widget.increaseButtonLabel
              : widget.decreaseButtonLabel) ??
          _defaultLabel(increase),
      style: style,
      // A read-only field keeps the buttons' normal look.
      showDisabled: !_isEnabled || (!widget.readOnly && !canStep),
      onPressed: canStep ? () => _step(direction) : null,
      onRepeatStart: canStep ? () => _startRepeat(direction) : null,
      onRepeatEnd: _stopRepeat,
    );
  }

  // [SDGANumberInput.textAlign], with start and end turned into left and
  // right for the ambient direction, since the text itself is always
  // laid out left to right.
  TextAlign _physicalTextAlign(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    switch (widget.textAlign) {
      case TextAlign.start:
        return rtl ? TextAlign.right : TextAlign.left;
      case TextAlign.end:
        return rtl ? TextAlign.left : TextAlign.right;
      case TextAlign.left:
      case TextAlign.right:
      case TextAlign.center:
      case TextAlign.justify:
        return widget.textAlign;
    }
  }

  @override
  Widget build(BuildContext context) {
    assert(
      _debugStepIsRepresentable(),
      'step (${widget.step}) must be a multiple of 10^-decimalPlaces '
      '(${widget.decimalPlaces} decimal places), or a step could round back '
      'to the same value.',
    );
    final SDGAInputAffixStyle buttonStyle =
        widget.buttonStyle ??
        (widget.decoration.style == SDGAInputDecorationStyle.filledLighter
            ? SDGAInputAffixStyle.subtle
            : SDGAInputAffixStyle.solid);
    SDGAInputDecoration decoration = widget.decoration;
    if (widget._riyal) {
      assert(
        decoration.prefix == null &&
            decoration.prefixText == null &&
            decoration.suffix == null &&
            decoration.suffixText == null,
        'The Riyal sign takes the prefix or suffix place, so the decoration '
        'of SDGANumberInput.amount cannot have a prefix or a suffix.',
      );
      decoration = decoration.copyWith(
        prefix: SDGARiyalAffix(style: buttonStyle),
      );
    }
    assert(
      !widget.showButtons ||
          (decoration.prefix == null &&
              decoration.prefixText == null &&
              decoration.suffix == null &&
              decoration.suffixText == null),
      'The step buttons take the prefix and suffix places, so the '
      'decoration cannot have a prefix or a suffix while showButtons is '
      'true.',
    );
    if (widget.showButtons) {
      decoration = decoration.copyWith(
        prefix: _buildButton(increase: true, style: buttonStyle),
        suffix: _buildButton(increase: false, style: buttonStyle),
      );
    }

    final num? increased = _nextValue(1);
    final num? decreased = _nextValue(-1);
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => _step(1),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () => _step(-1),
      },
      // These merge into the text field's semantics node, so assistive
      // technologies can adjust the value like a slider's (for example with
      // a swipe up or down on Android).
      child: Semantics(
        onIncrease: increased == null ? null : () => _step(1),
        onDecrease: decreased == null ? null : () => _step(-1),
        // The framework wants these only next to a value, so an empty
        // field offers the actions without them.
        increasedValue: increased == null || _controller.text.isEmpty
            ? null
            : _format(increased),
        decreasedValue: decreased == null || _controller.text.isEmpty
            ? null
            : _format(decreased),
        // The prefix and suffix text stay in the ambient direction, like the
        // buttons and the alignment, not in the field's LTR direction.
        child: SDGAInputAmbientAffixes(
          child: SDGATextField(
            controller: _controller,
            focusNode: _focusNode,
            decoration: decoration,
            enabled: widget.enabled,
            readOnly: widget.readOnly,
            autofocus: widget.autofocus,
            // Numbers read left to right even in Arabic, so "-5" doesn't show
            // as "5-". The prefix and suffix keep the ambient direction
            // (SDGAInputAmbientAffixes above).
            textDirection: TextDirection.ltr,
            textAlign: _physicalTextAlign(context),
            textInputAction: widget.textInputAction,
            keyboardType: TextInputType.numberWithOptions(
              signed: widget.allowsNegative,
              decimal: widget.decimalPlaces > 0,
            ),
            autocorrect: false,
            enableSuggestions: false,
            smartDashesType: SmartDashesType.disabled,
            smartQuotesType: SmartQuotesType.disabled,
            inputFormatters: <TextInputFormatter>[_formatter],
            scrollPadding: widget.scrollPadding,
            onChanged: _handleTextChanged,
            onSubmitted: _handleSubmitted,
          ),
        ),
      ),
    );
  }
}

/// Makes the [SDGANumberInput]s below it show their [SDGANumberInput.value]
/// again whenever [generation] changes, even when the value is the same.
///
/// [SDGANumberFormField] uses it on reset, so that text that isn't a number
/// yet, like a lone "-", is cleared when the value was and stays null.
///
/// Internal: not exported from the package.
class SDGANumberInputResync extends InheritedWidget {
  /// Creates a resync scope for the number inputs in [child].
  const SDGANumberInputResync({
    super.key,
    required this.generation,
    required super.child,
  });

  /// Changes each time the inputs should show their value again.
  final int generation;

  @override
  bool updateShouldNotify(SDGANumberInputResync oldWidget) =>
      generation != oldWidget.generation;
}

// One of the two step buttons, built like the button of
// SDGAInputDropdownAffix: an SDGAInputAffix with an SDGAAction inside.
//
// The buttons are not in the focus order: the arrow keys step the value while
// the field has the focus, as in a native spin button, and clicking a button
// leaves the focus where it was.
class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.label,
    required this.style,
    required this.showDisabled,
    required this.onPressed,
    required this.onRepeatStart,
    required this.onRepeatEnd,
  });

  final IconData icon;
  final String label;
  final SDGAInputAffixStyle style;
  final bool showDisabled;
  final VoidCallback? onPressed;
  final VoidCallback? onRepeatStart;
  final VoidCallback onRepeatEnd;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final SDGAInputAffixWrapper? wrapper = SDGAInputAffixWrapper.maybeOf(
      context,
    );
    final bool solid = style == SDGAInputAffixStyle.solid;
    final SDGAInputSize size = wrapper?.size ?? SDGAInputSize.large;
    final BorderRadiusGeometry? radius = wrapper != null
        ? BorderRadiusDirectional.only(
            topStart: wrapper.isPrefix ? _affixRadius : Radius.zero,
            topEnd: wrapper.isPrefix ? Radius.zero : _affixRadius,
            bottomStart: wrapper.isPrefix ? _affixRadius : Radius.zero,
            bottomEnd: wrapper.isPrefix ? Radius.zero : _affixRadius,
          )
        : null;

    return SDGAInputAffix(
      style: SDGAInputAffixStyle.subtle,
      padded: false,
      center: false,
      child: Semantics(
        container: true,
        button: true,
        enabled: onPressed != null,
        label: label,
        // Holding the button repeats its step. The long press wins over the
        // text field's own long press, so it doesn't select the text.
        child: GestureDetector(
          excludeFromSemantics: true,
          onLongPressStart: onRepeatStart == null
              ? null
              : (LongPressStartDetails _) => onRepeatStart!(),
          onLongPressEnd: onRepeatStart == null
              ? null
              : (LongPressEndDetails _) => onRepeatEnd(),
          onLongPressCancel: onRepeatStart == null ? null : onRepeatEnd,
          child: SDGAAction(
            canRequestFocus: false,
            onTap: onPressed,
            borderRadius: radius,
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (showDisabled) {
                return solid ? colors.globals.backgroundDisabled : null;
              }
              return SDGAUtils.resolveWidgetState<Color?>(
                states.difference(const <WidgetState>{WidgetState.disabled}),
                fallback: solid
                    ? colors.buttons.backgroundNeutralDefault
                    : null,
                hovered: colors.buttons.backgroundNeutralHovered,
                pressed: colors.buttons.backgroundNeutralPressed,
              );
            }),
            textColor: WidgetStatePropertyAll<Color>(
              showDisabled
                  ? colors.globals.iconDefaultDisabled
                  : colors.icons.defaultColor,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: size.affixHorizontalPadding,
                vertical: SDGANumbers.spacingXXS,
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Icon(icon, size: size.affixIconSize),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Accepts only what can become a number: digits, one decimal separator with
// up to [decimalPlaces] digits after it, and a leading minus sign when
// [allowNegative]. Each code unit first goes through normalizeNumberCodeUnit
// (shared/digits.dart): Eastern Arabic and Persian digits become Western
// digits, `٫` becomes `.`, and `٬`, bidi marks and spaces are dropped. A `,`
// becomes `.`, or is dropped as a thousands separator when
// numberCommasGroupDigits says so (when the number also has a `.`, or a
// paste like "1,234" has three digits after each comma).
//
// With [groupDigits], the old text's commas are the grouping this formatter
// put there, so they are dropped; only commas the edit inserted are read as
// above. Deleting a grouping comma deletes the digit before it, and the
// result is grouped again with groupThousands, keeping the caret after the
// same digit.
class _NumberTextInputFormatter extends TextInputFormatter {
  _NumberTextInputFormatter({
    required this.allowNegative,
    required this.decimalPlaces,
    this.groupDigits = false,
  }) : _pattern = RegExp(
         '^${allowNegative ? '-?' : ''}[0-9]*'
         '${decimalPlaces > 0 ? '(\\.[0-9]{0,$decimalPlaces})?' : ''}\$',
       );

  final bool allowNegative;
  final int decimalPlaces;
  final bool groupDigits;
  final RegExp _pattern;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue value,
  ) {
    TextEditingValue newValue = value;
    if (groupDigits) newValue = _deleteGroupedDigit(oldValue, newValue);
    final String text = newValue.text;
    final (int prefix, int inserted) = _insertedRange(oldValue.text, text);
    // With groupDigits, only the commas the edit inserted can be a decimal
    // point: the others are this formatter's grouping.
    final bool commaGroupsDigits = numberCommasGroupDigits(
      groupDigits ? text.substring(prefix, prefix + inserted) : text,
      inserted: inserted,
    );
    final StringBuffer buffer = StringBuffer();
    // removed[i] is how many code units before index i were dropped.
    final List<int> removed = List<int>.filled(text.length + 1, 0);
    int dropped = 0;
    for (int i = 0; i < text.length; i++) {
      removed[i] = dropped;
      final bool insertedHere = i >= prefix && i < prefix + inserted;
      final int unit = normalizeNumberCodeUnit(
        text.codeUnitAt(i),
        commaGroupsDigits: commaGroupsDigits || (groupDigits && !insertedHere),
      );
      if (unit == -1) {
        dropped++;
      } else {
        buffer.writeCharCode(unit);
      }
    }
    removed[text.length] = dropped;
    final String normalized = buffer.toString();

    if (!_pattern.hasMatch(normalized)) return oldValue;
    // Reject numbers too long to parse, like an int beyond 64 bits.
    final String digits = normalized.replaceAll(RegExp(r'[-.]'), '');
    if (digits.isNotEmpty) {
      final bool parses = decimalPlaces == 0
          ? int.tryParse(normalized) != null
          : double.tryParse(normalized)?.isFinite ?? false;
      if (!parses) return oldValue;
    }
    final String result = groupDigits
        ? _groupThousands(normalized)
        : normalized;
    if (result == text) return newValue;

    int map(int offset) {
      if (offset < 0) return offset;
      final int inNormalized = offset - removed[offset.clamp(0, text.length)];
      return groupDigits ? _groupedOffset(result, inNormalized) : inNormalized;
    }

    return TextEditingValue(
      text: result,
      selection: newValue.selection.copyWith(
        baseOffset: map(newValue.selection.baseOffset),
        extentOffset: map(newValue.selection.extentOffset),
      ),
    );
  }

  // When the edit only deleted one of the grouping commas (a backspace or
  // delete next to it), deletes the digit on the other side of it too, as
  // the comma would come straight back otherwise.
  static TextEditingValue _deleteGroupedDigit(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String oldText = oldValue.text;
    final String text = newValue.text;
    if (oldText.length != text.length + 1) return newValue;
    final (int at, int inserted) = _insertedRange(oldText, text);
    if (inserted != 0 || oldText.codeUnitAt(at) != 0x2C) return newValue;
    // A backspace leaves the caret where the comma was: delete the digit
    // before it. A forward delete: the digit after it.
    final bool backspace =
        oldValue.selection.isCollapsed && oldValue.selection.baseOffset > at;
    final int digit = backspace ? at - 1 : at;
    if (digit < 0 || digit >= text.length) return newValue;
    return TextEditingValue(
      text: text.substring(0, digit) + text.substring(digit + 1),
      selection: TextSelection.collapsed(offset: digit),
    );
  }

  // The offset in [grouped] that has [offset] characters other than commas
  // before it, before any comma that follows them.
  static int _groupedOffset(String grouped, int offset) {
    int seen = 0;
    for (int i = 0; i < grouped.length; i++) {
      if (seen == offset) return i;
      if (grouped.codeUnitAt(i) != 0x2C) seen++;
    }
    return grouped.length;
  }

  // Where the edit from [oldText] to [newText] inserted text, and how many
  // code units: what is left of [newText] once the start and end it shares
  // with [oldText] are taken away.
  static (int, int) _insertedRange(String oldText, String newText) {
    int prefix = 0;
    while (prefix < oldText.length &&
        prefix < newText.length &&
        oldText.codeUnitAt(prefix) == newText.codeUnitAt(prefix)) {
      prefix++;
    }
    int suffix = 0;
    while (suffix < oldText.length - prefix &&
        suffix < newText.length - prefix &&
        oldText.codeUnitAt(oldText.length - 1 - suffix) ==
            newText.codeUnitAt(newText.length - 1 - suffix)) {
      suffix++;
    }
    return (prefix, newText.length - prefix - suffix);
  }
}

// [number] (an optional "-", digits, and an optional "." and decimals) with
// commas between the thousands of its whole part: "-1234567.5" gives
// "-1,234,567.5".
String _groupThousands(String number) {
  final int sign = number.startsWith('-') ? 1 : 0;
  int end = number.indexOf('.');
  if (end == -1) end = number.length;
  final String whole = number.substring(sign, end);
  if (whole.length <= 3) return number;
  final StringBuffer buffer = StringBuffer(number.substring(0, sign));
  for (int i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) buffer.write(',');
    buffer.writeCharCode(whole.codeUnitAt(i));
  }
  buffer.write(number.substring(end));
  return buffer.toString();
}
