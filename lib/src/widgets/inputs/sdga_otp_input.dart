import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:sdga_design_system/src/shared/digits.dart';
import 'package:sdga_design_system/src/src.dart';

const Duration _kTransitionDuration = Duration(milliseconds: 150);
const double _kGap = SDGANumbers.spacingMD;
const Radius _kRadius = Radius.circular(SDGANumbers.radiusSmall);

/// A SDGA Design one-time code input: a row of cells, one per digit, for a
/// verification code sent by SMS or a PIN.
///
/// ## One text field
///
/// The cells are drawn over a single, invisible [EditableText] that holds the
/// whole code. So the field works like any other text field:
///
/// - the numeric keyboard opens, typed digits fill the cells one after the
///   other and backspace clears them from the last one back;
/// - the code sent by SMS can be filled in by the keyboard (the
///   [AutofillHints.oneTimeCode] hint, the default of [autofillHints]);
/// - a pasted code fills every cell at once: long-press (or right-click) the
///   cells for the paste menu, or press Ctrl/Cmd+V. Both paste the same way
///   (see Digits below);
/// - screen readers announce one text field, for example "Verification
///   code, 6 digits", not one field per digit.
///
/// The next digit always goes into the first empty cell, which shows the
/// focus state while the field has the focus. Tapping a cell doesn't move
/// the caret, and a selection made with the keyboard (Shift+arrow keys)
/// collapses to the end. Only a select-all (Ctrl/Cmd+A) is kept: every filled
/// cell then shows the focus state, and the next digit, a paste or a
/// backspace replaces the whole code.
///
/// ## Digits
///
/// Only digits are accepted, up to [length]. Eastern Arabic (٠-٩) and
/// Persian (۰-۹) digits, typed or pasted, become Western digits (0-9), and a
/// pasted text keeps only its digits, so "Your code: 123-456" fills
/// "123456". A paste goes in after the digits already in the field, up to
/// [length]; when it brings a whole code, it replaces them, and when it holds
/// no digit at all, the code stays as it was.
///
/// The cells are always laid out left to right, also in a right-to-left
/// layout, since a code is read like a number. The label and the helper and
/// error texts follow the reading direction.
///
/// ## Decoration
///
/// The [decoration] gives the field's [SDGAInputDecoration.labelText] (or
/// [SDGAInputDecoration.label]), helper and error texts, its
/// [SDGAInputDecoration.size], [SDGAInputDecoration.style] and
/// [SDGAInputDecoration.enabled] state, drawn like [SDGATextField]'s. The
/// hint, prefix, suffix and counter don't apply to a code and must not be
/// set.
///
/// Each cell is a square as high as a text field of the same size (40px for
/// [SDGAInputSize.large], 32px for [SDGAInputSize.medium]) with the text
/// field's fill, border, focus and error colors. The cells shrink to fit a
/// narrow width and grow with the text scale.
///
/// The field takes the width it is given, so showing an error never moves or
/// resizes it, and the label, helper and error texts get that whole width.
/// Like every SDGA input, the helper and error texts are one line with an
/// ellipsis unless [SDGAInputDecoration.helperMaxLines] or
/// [SDGAInputDecoration.errorMaxLines] is set. In an unbounded width it is
/// as wide as the cells or its longer text. It also works inside an
/// [AlertDialog] or an [IntrinsicWidth].
///
/// [textAlign] lines up the label, the cells and the texts (custom label,
/// helper and error widgets too): at the start, as in a form, or in the
/// center, when the screen centers its content.
///
/// ## Completing the code
///
/// [onCompleted] is called when the user fills the last cell, for example to
/// submit the code without a button tap. To show that a code was wrong, set
/// [SDGAInputDecoration.errorText] and clear it (and often the code, with
/// [TextEditingController.clear]) when the user edits the code again in
/// [onChanged].
///
/// ```dart
/// SDGAOtpInput(
///   controller: _codeController,
///   autofocus: true,
///   decoration: SDGAInputDecoration(errorText: _codeError),
///   onChanged: (_) => setState(() => _codeError = null),
///   onCompleted: _verify,
/// )
/// ```
///
/// See also:
///
///  * [SDGAOtpFormField], which integrates this field with a [Form].
///  * [SDGATextField], whose look the cells follow.
class SDGAOtpInput extends StatefulWidget {
  /// Creates a SDGA one-time code input.
  const SDGAOtpInput({
    super.key,
    this.length = 6,
    this.controller,
    this.focusNode,
    this.decoration = const SDGAInputDecoration(),
    this.enabled,
    this.readOnly = false,
    this.autofocus = false,
    this.obscureText = false,
    this.obscuringCharacter = '•',
    this.textInputAction = TextInputAction.done,
    this.autofillHints = const <String>[AutofillHints.oneTimeCode],
    this.onChanged,
    this.onCompleted,
    this.onSubmitted,
    this.semanticLabel,
    this.textAlign = TextAlign.start,
  }) : assert(length > 0, 'length must be positive.'),
       assert(textAlign != TextAlign.justify, 'textAlign cannot be justify.'),
       assert(
         obscuringCharacter.length == 1,
         'obscuringCharacter must be a single character.',
       );

  /// How many digits the code has, and so how many cells the field shows.
  ///
  /// Defaults to 6.
  final int length;

  /// Controls the code being edited: its text is the digits entered so far.
  ///
  /// Call [TextEditingController.clear] to empty the cells, for example
  /// after a wrong code. Text set on the controller is cleaned up like
  /// typed text (Western digits only, at most [length]).
  ///
  /// If null, this widget creates its own controller.
  final TextEditingController? controller;

  /// {@macro flutter.widgets.Focus.focusNode}
  final FocusNode? focusNode;

  /// The label, helper and error texts, size, style and enabled state of the
  /// field. See the class documentation for what applies.
  final SDGAInputDecoration decoration;

  /// Whether the field can be used. Defaults to
  /// [SDGAInputDecoration.enabled].
  final bool? enabled;

  /// Whether the code can be changed. A read-only field can still get the
  /// focus.
  final bool readOnly;

  /// {@macro flutter.widgets.editableText.autofocus}
  ///
  /// A verification screen usually sets it, so the keyboard opens with the
  /// screen.
  final bool autofocus;

  /// Whether to hide the digits, for a PIN. The filled cells show
  /// [obscuringCharacter] instead, and screen readers don't read the digits.
  final bool obscureText;

  /// The character the filled cells show when [obscureText] is true.
  final String obscuringCharacter;

  /// The keyboard's action button. Defaults to [TextInputAction.done].
  final TextInputAction? textInputAction;

  /// The autofill hints of the field. Defaults to
  /// [AutofillHints.oneTimeCode], so the keyboard offers the code from the
  /// SMS. Pass an empty list for a PIN that must not be autofilled.
  final Iterable<String>? autofillHints;

  /// Called when the user changes the code, with the digits entered so far.
  final ValueChanged<String>? onChanged;

  /// Called when the user fills the last cell, with the whole code.
  final ValueChanged<String>? onCompleted;

  /// Called when the user presses the keyboard's action button.
  final ValueChanged<String>? onSubmitted;

  /// What screen readers call the field.
  ///
  /// Defaults to [SDGAInputDecoration.labelText], or to
  /// [SDGALocalizations.otpInputLabel] ("Verification code") when the
  /// decoration has no label text. Screen readers then hear the number of
  /// digits, [SDGALocalizations.otpInputDigitCount].
  final String? semanticLabel;

  /// How the label, the cells and the helper or error text line up across
  /// the field's width.
  ///
  /// Defaults to [TextAlign.start], like the other inputs of a form. Use
  /// [TextAlign.center] on a screen that centers its content, such as a
  /// verification step. [TextAlign.justify] isn't supported.
  final TextAlign textAlign;

  /// Turns [text] into the code the field accepts for a [length]-digit code:
  /// Eastern Arabic and Persian digits become Western digits and anything
  /// that isn't a digit is dropped, keeping the first [length] digits.
  static String normalize(String text, int length) {
    final StringBuffer buffer = StringBuffer();
    int count = 0;
    for (final int unit in text.codeUnits) {
      if (count == length) break;
      final int digit = asciiDigitOf(unit, fullwidth: true) ?? unit;
      if (digit >= 0x30 && digit <= 0x39) {
        buffer.writeCharCode(digit);
        count++;
      }
    }
    return buffer.toString();
  }

  @override
  State<SDGAOtpInput> createState() => _SDGAOtpInputState();
}

class _SDGAOtpInputState extends State<SDGAOtpInput> {
  final GlobalKey<EditableTextState> _editableTextKey =
      GlobalKey<EditableTextState>();
  final ContextMenuController _menuController = ContextMenuController();

  TextEditingController? _controller;
  TextEditingController get _effectiveController =>
      widget.controller ?? (_controller ??= TextEditingController());

  FocusNode? _focusNode;
  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_focusNode ??= FocusNode());

  bool _hovering = false;
  bool _pressed = false;

  bool get _isEnabled => widget.enabled ?? widget.decoration.enabled;
  bool get _hasError =>
      widget.decoration.errorText != null || widget.decoration.error != null;

  @override
  void initState() {
    super.initState();
    _effectiveController.addListener(_handleControllerChanged);
    _effectiveFocusNode.canRequestFocus = _isEnabled;
    _effectiveFocusNode.addListener(_handleFocusChanged);
    _cleanUpAfterBuild();
  }

  // Cleans up the controller's text once the current build is done, since
  // its listeners (like SDGAOtpFormField's) may not be notified during a
  // build.
  void _cleanUpAfterBuild() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _handleControllerChanged();
    });
  }

  @override
  void didUpdateWidget(SDGAOtpInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      (oldWidget.controller ?? _controller)?.removeListener(
        _handleControllerChanged,
      );
      if (widget.controller != null) {
        _controller?.dispose();
        _controller = null;
      } else {
        _controller = TextEditingController.fromValue(
          oldWidget.controller?.value,
        );
      }
      _effectiveController.addListener(_handleControllerChanged);
      _cleanUpAfterBuild();
    }
    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _focusNode)?.removeListener(_handleFocusChanged);
      if (widget.focusNode != null) {
        _focusNode?.dispose();
        _focusNode = null;
      }
      _effectiveFocusNode.addListener(_handleFocusChanged);
    }
    _effectiveFocusNode.canRequestFocus = _isEnabled;
    if (widget.length != oldWidget.length) _cleanUpAfterBuild();
  }

  @override
  void dispose() {
    _menuController.remove();
    _effectiveController.removeListener(_handleControllerChanged);
    _effectiveFocusNode.removeListener(_handleFocusChanged);
    _controller?.dispose();
    _focusNode?.dispose();
    super.dispose();
  }

  // Keeps the text a code (text set on the controller skips the input
  // formatters) and the caret after the last digit, so the next digit always
  // goes into the first empty cell. Any other selection (Shift+arrow keys,
  // Shift+Home) collapses to the end, since the cells can't show it; only a
  // select-all is kept, so typing or a paste replaces the whole code.
  void _handleControllerChanged() {
    final TextEditingValue value = _effectiveController.value;
    final String text = SDGAOtpInput.normalize(value.text, widget.length);
    final TextSelection selection = value.selection;
    final bool keepSelection =
        text == value.text &&
        ((selection.isCollapsed && selection.baseOffset == text.length) ||
            _isSelectAll(value));
    if (text != value.text || (!keepSelection && !value.composing.isValid)) {
      _effectiveController.value = TextEditingValue(
        text: text,
        selection: keepSelection
            ? selection
            : TextSelection.collapsed(offset: text.length),
      );
    }
  }

  void _handleFocusChanged() {
    if (!_effectiveFocusNode.hasFocus) {
      _menuController.remove();
    }
    // Rebuilt by the AnimatedBuilder below.
  }

  void _handleChanged(String value) {
    widget.onChanged?.call(value);
    if (value.length == widget.length) widget.onCompleted?.call(value);
  }

  void _handleTap() {
    _menuController.remove();
    _editableTextKey.currentState?.requestKeyboard();
  }

  // Like SDGATextField: focuses the field, or opens the keyboard again when
  // the platform thinks the field lost it.
  void _handleSemanticsFocus() {
    if (!_effectiveFocusNode.hasFocus) {
      _effectiveFocusNode.requestFocus();
    } else if (!widget.readOnly) {
      _editableTextKey.currentState?.requestKeyboard();
    }
  }

  Future<void> _showPasteMenu(Offset globalPosition) async {
    _editableTextKey.currentState?.requestKeyboard();
    if (widget.readOnly) return;
    final bool hasStrings = await Clipboard.hasStrings();
    if (!hasStrings || !mounted) return;
    _menuController.show(
      context: context,
      contextMenuBuilder: (BuildContext context) {
        return AdaptiveTextSelectionToolbar.buttonItems(
          anchors: TextSelectionToolbarAnchors(primaryAnchor: globalPosition),
          buttonItems: <ContextMenuButtonItem>[
            ContextMenuButtonItem(
              type: ContextMenuButtonType.paste,
              onPressed: () {
                _menuController.remove();
                _paste();
              },
            ),
          ],
        );
      },
    );
  }

  // Pastes like Ctrl/Cmd+V: the clipboard's text goes in at the caret (or
  // replaces a select-all) and through the field's formatter.
  void _paste() {
    _editableTextKey.currentState?.pasteText(SelectionChangedCause.toolbar);
  }

  String get _semanticLabel =>
      widget.semanticLabel ??
      widget.decoration.labelText ??
      SDGALocalizations.of(context).otpInputLabel;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final SDGAInputDecoration decoration = widget.decoration;
    assert(
      decoration.hintText == null &&
          decoration.prefix == null &&
          decoration.prefixText == null &&
          decoration.prefixIcon == null &&
          decoration.suffix == null &&
          decoration.suffixText == null &&
          decoration.suffixIcon == null &&
          decoration.counter == null &&
          decoration.counterText == null,
      'SDGAOtpInput does not support a hint, a prefix, a suffix or a counter '
      'in its decoration.',
    );
    final bool enabled = _isEnabled;
    final bool hasError = _hasError;
    final TextStyle textStyle = decoration.size.textStyle;
    final TextScaler textScaler = MediaQuery.textScalerOf(context);
    final double lineHeight = textStyle.fontSize! * (textStyle.height ?? 1);
    final double cellHeight = math.max(
      decoration.size.height,
      textScaler.scale(textStyle.fontSize!) * (textStyle.height ?? 1) +
          decoration.size.height -
          lineHeight,
    );

    final Widget editableText = EditableText(
      key: _editableTextKey,
      controller: _effectiveController,
      focusNode: _effectiveFocusNode,
      readOnly: widget.readOnly || !enabled,
      autofocus: widget.autofocus,
      obscureText: widget.obscureText,
      obscuringCharacter: widget.obscuringCharacter,
      keyboardType: TextInputType.number,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      inputFormatters: <TextInputFormatter>[_OtpInputFormatter(widget.length)],
      onChanged: _handleChanged,
      onSubmitted: widget.onSubmitted,
      autocorrect: false,
      enableSuggestions: false,
      enableIMEPersonalizedLearning: false,
      // The cells show the code: the text, the caret and the selection of
      // the field itself stay invisible.
      style: textStyle.copyWith(color: const Color(0x00000000)),
      textDirection: TextDirection.ltr,
      showCursor: false,
      cursorColor: const Color(0x00000000),
      backgroundCursorColor: const Color(0x00000000),
      cursorWidth: 0,
      showSelectionHandles: false,
      rendererIgnoresPointer: true,
      maxLines: 1,
      keyboardAppearance: Theme.of(context).brightness,
    );

    final Widget cells = AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[
        _effectiveController,
        _effectiveFocusNode,
      ]),
      builder: (BuildContext context, Widget? child) {
        final String code = SDGAOtpInput.normalize(
          _effectiveController.text,
          widget.length,
        );
        final bool focused = _effectiveFocusNode.hasFocus;
        final int active = math.min(code.length, widget.length - 1);
        // A select-all (Ctrl/Cmd+A) shows the focus on every filled cell:
        // the next digit or a backspace replaces the whole code.
        final bool allSelected =
            focused &&
            code.isNotEmpty &&
            _isSelectAll(_effectiveController.value);
        return _OtpCells(
          cellExtent: cellHeight,
          gap: _kGap,
          children: <Widget>[
            for (int i = 0; i < widget.length; i++)
              _OtpCell(
                character: i < code.length
                    ? (widget.obscureText ? widget.obscuringCharacter : code[i])
                    : '',
                textStyle: textStyle,
                decorationStyle: decoration.style,
                states: <WidgetState>{
                  if (!enabled) WidgetState.disabled,
                  if (_pressed && !focused) WidgetState.pressed,
                  if (allSelected ? i < code.length : focused && i == active)
                    WidgetState.focused,
                  if (_hovering && enabled) WidgetState.hovered,
                  if (hasError) WidgetState.error,
                },
              ),
          ],
        );
      },
    );

    // The field: the cells, with the invisible text field over them. Always
    // left to right.
    final Widget field = MouseRegion(
      cursor: enabled ? SystemMouseCursors.text : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: TextFieldTapRegion(
        child: IgnorePointer(
          ignoring: !enabled,
          child: Listener(
            onPointerDown: (_) => setState(() => _pressed = true),
            onPointerUp: (_) => setState(() => _pressed = false),
            onPointerCancel: (_) => setState(() => _pressed = false),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _handleTap,
              onLongPressStart: (LongPressStartDetails details) =>
                  _showPasteMenu(details.globalPosition),
              onSecondaryTapUp: (TapUpDetails details) =>
                  _showPasteMenu(details.globalPosition),
              child: Directionality(
                textDirection: TextDirection.ltr,
                // Only the cells size the stack: the text field is
                // positioned, so it is never asked for its size.
                child: Stack(
                  children: <Widget>[
                    ExcludeSemantics(child: cells),
                    Positioned.fill(
                      child: Semantics(
                        label: _semanticLabel,
                        hint: SDGALocalizations.of(context)
                            .otpInputDigitCount(widget.length),
                        enabled: enabled,
                        validationResult: hasError
                            ? SemanticsValidationResult.invalid
                            : SemanticsValidationResult.none,
                        onTap: enabled && !widget.readOnly ? _handleTap : null,
                        onFocus: enabled ? _handleSemanticsFocus : null,
                        child: editableText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final AlignmentGeometry alignment = switch (widget.textAlign) {
      TextAlign.left => Alignment.topLeft,
      TextAlign.right => Alignment.topRight,
      TextAlign.center => Alignment.topCenter,
      TextAlign.end => AlignmentDirectional.topEnd,
      TextAlign.start || TextAlign.justify => AlignmentDirectional.topStart,
    };

    // A custom label, helper or error widget follows textAlign too.
    Widget aligned(Widget child) => Align(
      alignment: alignment,
      child: DefaultTextStyle.merge(textAlign: widget.textAlign, child: child),
    );

    Widget? label;
    if (decoration.label != null || decoration.labelText != null) {
      label = DefaultTextStyle(
        textAlign: widget.textAlign,
        style: SDGATextStyles.textMediumRegular.copyWith(
          height: 1,
          color: enabled
              ? colors.forms.fieldTextLabel
              : colors.globals.textDefaultDisabled,
        ),
        child: decoration.label != null
            ? aligned(decoration.label!)
            // The field's semantic label already says it.
            : ExcludeSemantics(child: Text(decoration.labelText!)),
      );
    }

    Widget? subtext;
    if (hasError &&
        (decoration.error != null || decoration.errorText!.isNotEmpty)) {
      subtext = SDGAInputDecoratorWrapper(
        key: const ValueKey<String>('error'),
        error: true,
        disabled: !enabled,
        maxLines: decoration.errorMaxLines,
        child: Semantics(
          container: true,
          liveRegion: !MediaQuery.supportsAnnounceOf(context),
          child: decoration.error != null
              ? aligned(decoration.error!)
              : SDGAInputHelper(
                  decoration.errorText!,
                  textAlign: widget.textAlign,
                ),
        ),
      );
    } else if (!hasError &&
        (decoration.helper != null || decoration.helperText != null)) {
      subtext = SDGAInputDecoratorWrapper(
        key: const ValueKey<String>('helper'),
        error: false,
        disabled: !enabled,
        maxLines: decoration.helperMaxLines,
        child: Semantics(
          container: true,
          child: decoration.helper != null
              ? aligned(decoration.helper!)
              : SDGAInputHelper(
                  decoration.helperText!,
                  textAlign: widget.textAlign,
                ),
        ),
      );
    }

    return SDGAInputDecoratorWrapper(
      disabled: !enabled,
      error: hasError,
      // The whole width, so showing an error never moves the cells. In an
      // unbounded width (a horizontal scroll view, a Row without Expanded),
      // as wide as the cells or the longer label or text.
      child: _FillWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (label != null) ...<Widget>[
              label,
              const SizedBox(height: _kGap),
            ],
            // The cells keep their size, and shrink only to fit a narrow
            // width. Only taps on them focus the field.
            Align(alignment: alignment, child: field),
            AnimatedSwitcher(
              duration: _kTransitionDuration,
              layoutBuilder: (Widget? current, List<Widget> previous) => Stack(
                alignment: alignment,
                fit: StackFit.passthrough,
                children: <Widget>[...previous, ?current],
              ),
              child: subtext == null
                  ? const SizedBox.shrink()
                  : Padding(
                      key: subtext.key,
                      padding: const EdgeInsets.only(top: _kGap),
                      child: subtext,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// Whether [value] selects the whole, non-empty text.
bool _isSelectAll(TextEditingValue value) {
  final TextSelection selection = value.selection;
  return value.text.isNotEmpty &&
      selection.isValid &&
      selection.start == 0 &&
      selection.end == value.text.length;
}

// Takes the whole width it is given, or the child's widest size in an
// unbounded width. Unlike a LayoutBuilder, it answers intrinsic and dry
// layout queries, so the field works in an AlertDialog or an IntrinsicWidth.
class _FillWidth extends SingleChildRenderObjectWidget {
  const _FillWidth({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFillWidth();
}

class _RenderFillWidth extends RenderProxyBox {
  BoxConstraints _childConstraints(BoxConstraints constraints) {
    final double width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : constraints.constrainWidth(
            child!.getMaxIntrinsicWidth(constraints.maxHeight),
          );
    return BoxConstraints(
      minWidth: width,
      maxWidth: width,
      maxHeight: constraints.maxHeight,
    );
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    if (child == null) return constraints.smallest;
    return constraints.constrain(
      child!.getDryLayout(_childConstraints(constraints)),
    );
  }

  @override
  void performLayout() {
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child!.layout(_childConstraints(constraints), parentUsesSize: true);
    size = constraints.constrain(child!.size);
  }
}

// Lays out the cells left to right, [gap] apart: each one [cellExtent] high
// and as wide, or narrower when the cells don't fit the width.
class _OtpCells extends MultiChildRenderObjectWidget {
  const _OtpCells({
    required this.cellExtent,
    required this.gap,
    required super.children,
  });

  final double cellExtent;
  final double gap;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOtpCells(cellExtent: cellExtent, gap: gap);

  @override
  void updateRenderObject(BuildContext context, _RenderOtpCells renderObject) {
    renderObject
      ..cellExtent = cellExtent
      ..gap = gap;
  }
}

class _OtpCellsParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderOtpCells extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _OtpCellsParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _OtpCellsParentData> {
  _RenderOtpCells({required this._cellExtent, required this._gap});

  double get cellExtent => _cellExtent;
  double _cellExtent;
  set cellExtent(double value) {
    if (value == _cellExtent) return;
    _cellExtent = value;
    markNeedsLayout();
  }

  double get gap => _gap;
  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  double get _gaps => _gap * math.max(0, childCount - 1);

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _OtpCellsParentData) {
      child.parentData = _OtpCellsParentData();
    }
  }

  double _cellWidth(BoxConstraints constraints) {
    if (childCount == 0) return 0;
    if (constraints.hasBoundedWidth &&
        _cellExtent * childCount + _gaps > constraints.maxWidth) {
      return math.max(0, (constraints.maxWidth - _gaps) / childCount);
    }
    return _cellExtent;
  }

  Size _size(BoxConstraints constraints) => constraints.constrain(
    Size(_cellWidth(constraints) * childCount + _gaps, _cellExtent),
  );

  // The cells shrink to fit, down to their gaps.
  @override
  double computeMinIntrinsicWidth(double height) => _gaps;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _cellExtent * childCount + _gaps;

  @override
  double computeMinIntrinsicHeight(double width) => _cellExtent;

  @override
  double computeMaxIntrinsicHeight(double width) => _cellExtent;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _size(constraints);

  @override
  void performLayout() {
    final double cellWidth = _cellWidth(constraints);
    size = _size(constraints);
    final BoxConstraints cellConstraints = BoxConstraints.tightFor(
      width: cellWidth,
      height: size.height,
    );
    double x = 0;
    RenderBox? child = firstChild;
    while (child != null) {
      child.layout(cellConstraints);
      final _OtpCellsParentData parentData =
          child.parentData! as _OtpCellsParentData;
      parentData.offset = Offset(x, 0);
      x += cellWidth + _gap;
      child = parentData.nextSibling;
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

class _OtpCell extends StatelessWidget {
  const _OtpCell({
    required this.character,
    required this.textStyle,
    required this.decorationStyle,
    required this.states,
  });

  final String character;
  final TextStyle textStyle;
  final SDGAInputDecorationStyle decorationStyle;
  final Set<WidgetState> states;

  // The fill of SDGAInputDecorator's container, per state.
  Color? _fill(SDGAColorScheme colors) {
    if (states.contains(WidgetState.disabled)) return null;
    final Color fallback;
    switch (decorationStyle) {
      case SDGAInputDecorationStyle.filledDefault:
        fallback = colors.forms.fieldBackgroundDefault;
        break;
      case SDGAInputDecorationStyle.filledLighter:
        fallback = colors.forms.fieldBackgroundLighter;
        break;
      case SDGAInputDecorationStyle.filledDarker:
        fallback = colors.forms.fieldBackgroundDarker;
        break;
    }
    return SDGAUtils.resolveWidgetState(
      states,
      fallback: fallback,
      pressed: colors.forms.fieldBackgroundPressed,
      focused: colors.forms.fieldBackgroundDefault,
    );
  }

  // The border of SDGAInputDecorator's container, per state.
  Color? _border(SDGAColorScheme colors) {
    if (decorationStyle != SDGAInputDecorationStyle.filledDefault &&
        states.isEmpty) {
      return null;
    }
    if (states.contains(WidgetState.error)) {
      return colors.forms.fieldBorderError;
    }
    return SDGAUtils.resolveWidgetState(
      states,
      fallback: colors.forms.fieldBorderDefault,
      hovered: colors.forms.fieldBorderHovered,
      focused: colors.forms.fieldBorderPressed,
      pressed: colors.forms.fieldBorderPressed,
      disabled: colors.borders.disabled,
    );
  }

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final _CellLook look = _CellLook(
      fill: _fill(colors),
      border: _border(colors),
      // The text field's focus line under the container: full width when
      // focused, half while pressed.
      bar: states.contains(WidgetState.focused)
          ? 1
          : states.contains(WidgetState.pressed)
          ? 0.5
          : 0,
    );
    return TweenAnimationBuilder<_CellLook>(
      tween: _CellLookTween(end: look),
      duration: _kTransitionDuration,
      builder: (BuildContext context, _CellLook value, Widget? child) {
        return CustomPaint(painter: _CellPainter(value), child: child);
      },
      // Sized by _RenderOtpCells.
      child: Center(
        child: Text(
          character,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.visible,
          textAlign: TextAlign.center,
          style: textStyle.copyWith(
            color: states.contains(WidgetState.disabled)
                ? colors.globals.textDefaultDisabled
                : colors.forms.fieldTextFilled,
          ),
        ),
      ),
    );
  }
}

@immutable
class _CellLook {
  const _CellLook({this.fill, this.border, this.bar = 0});

  final Color? fill;
  final Color? border;
  final double bar;

  static _CellLook lerp(_CellLook a, _CellLook b, double t) => _CellLook(
    fill: Color.lerp(a.fill, b.fill, t),
    border: Color.lerp(a.border, b.border, t),
    bar: a.bar + (b.bar - a.bar) * t,
  );

  @override
  bool operator ==(Object other) =>
      other is _CellLook &&
      other.fill == fill &&
      other.border == border &&
      other.bar == bar;

  @override
  int get hashCode => Object.hash(fill, border, bar);
}

class _CellLookTween extends Tween<_CellLook> {
  _CellLookTween({super.end});

  @override
  _CellLook lerp(double t) => _CellLook.lerp(begin ?? end!, end!, t);
}

// Paints a cell like SDGAInputDecorator paints its container.
class _CellPainter extends CustomPainter {
  const _CellPainter(this.look);

  final _CellLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final RRect rrect = RRect.fromRectAndRadius(rect, _kRadius);
    if (look.fill != null) {
      canvas.drawRRect(rrect, Paint()..color = look.fill!);
    }
    final Color? border = look.border;
    if (border == null) return;
    if (look.bar > 0) {
      final double inset = size.width * (1 - look.bar) / 2;
      canvas
        ..save()
        ..clipRRect(rrect)
        ..drawLine(
          Offset(inset, size.height - 2),
          Offset(size.width - inset, size.height - 2),
          Paint()
            ..color = border
            ..strokeWidth = 2,
        )
        ..restore();
    }
    Border.fromBorderSide(BorderSide(color: border))
        .paint(canvas, rect, borderRadius: const BorderRadius.all(_kRadius));
  }

  @override
  bool shouldRepaint(_CellPainter oldDelegate) => oldDelegate.look != look;
}

// Keeps the field's text a code: Western digits only, at most [length]. When
// an edit inserts characters (a paste or an autofill) that hold a whole code,
// the code replaces the digits already in the field; when they hold no digit
// at all, the code stays as it was.
class _OtpInputFormatter extends TextInputFormatter {
  _OtpInputFormatter(this.length);

  final int length;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String text = SDGAOtpInput.normalize(newValue.text, length);
    final String oldText = oldValue.text;
    final String newText = newValue.text;
    if (newText != oldText) {
      // The inserted part: what's left between the common prefix and suffix.
      int start = 0;
      while (start < oldText.length &&
          start < newText.length &&
          oldText.codeUnitAt(start) == newText.codeUnitAt(start)) {
        start++;
      }
      int end = 0;
      while (end < oldText.length - start &&
          end < newText.length - start &&
          oldText.codeUnitAt(oldText.length - 1 - end) ==
              newText.codeUnitAt(newText.length - 1 - end)) {
        end++;
      }
      final String inserted = SDGAOtpInput.normalize(
        newText.substring(start, newText.length - end),
        length,
      );
      if (start + end < newText.length && inserted.isEmpty) {
        // Text without digits (a paste of a word, a typed letter) leaves the
        // code as it was.
        return oldValue;
      }
      if (inserted.length == length) text = inserted;
    }
    if (text == newText) return newValue;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// A [FormField] that contains a [SDGAOtpInput].
///
/// This is a convenience widget that wraps a [SDGAOtpInput] in a [FormField],
/// the way [SDGATextFormField] wraps a [SDGATextField]. Its value is the
/// digits entered so far.
///
/// A [Form] ancestor is not required. The [Form] allows one to save, reset,
/// or validate multiple fields at once. To use without a [Form], pass a
/// `GlobalKey<FormFieldState<String>>` to the constructor and use
/// [GlobalKey.currentState] to save or reset the form field.
///
/// When a [controller] is specified, its text defines the [initialValue].
///
/// By default the [validator]'s error string is shown with the standard SDGA
/// error styling (an [SDGAInputHelper] below the cells). To show a custom
/// widget instead, provide [errorBuilder]; its result is passed to
/// [SDGAInputDecoration.error].
///
/// ```dart
/// SDGAOtpFormField(
///   autofocus: true,
///   validator: (String? code) =>
///       (code?.length ?? 0) < 6 ? 'Enter the 6-digit code' : null,
///   onSaved: (String? code) => _code = code,
/// )
/// ```
///
/// For a documentation about the various parameters, see [SDGAOtpInput].
class SDGAOtpFormField extends FormField<String> {
  /// Creates a [FormField] that contains a [SDGAOtpInput].
  SDGAOtpFormField({
    super.key,
    this.controller,
    String? initialValue,
    int length = 6,
    FocusNode? focusNode,
    SDGAInputDecoration decoration = const SDGAInputDecoration(),
    bool? enabled,
    bool readOnly = false,
    bool autofocus = false,
    bool obscureText = false,
    String obscuringCharacter = '•',
    TextInputAction? textInputAction = TextInputAction.done,
    Iterable<String>? autofillHints = const <String>[AutofillHints.oneTimeCode],
    this.onChanged,
    ValueChanged<String>? onCompleted,
    ValueChanged<String>? onSubmitted,
    String? semanticLabel,
    TextAlign textAlign = TextAlign.start,
    super.onSaved,
    super.validator,
    super.errorBuilder,
    super.forceErrorText,
    AutovalidateMode? autovalidateMode,
    super.restorationId,
  }) : assert(
         initialValue == null || controller == null,
         'Declaring both initialValue and controller is not supported.',
       ),
       assert(
         errorBuilder == null || decoration.errorText == null,
         'Declaring both errorBuilder and decoration.errorText is not supported.',
       ),
       super(
         // The code the cells show, so the value, the validator and
         // onSaved get the same digits.
         initialValue: SDGAOtpInput.normalize(
           controller?.text ?? initialValue ?? '',
           length,
         ),
         enabled: enabled ?? decoration.enabled,
         autovalidateMode: autovalidateMode ?? AutovalidateMode.disabled,
         builder: (FormFieldState<String> field) {
           final _SDGAOtpFormFieldState state = field as _SDGAOtpFormFieldState;
           SDGAInputDecoration effectiveDecoration = decoration;
           final String? errorText = field.errorText;
           // A custom error widget on the decoration already puts the field
           // in its error state and cannot be combined with errorText, so it
           // wins.
           if (errorText != null && decoration.error == null) {
             effectiveDecoration = errorBuilder != null
                 ? decoration.copyWith(
                     error: errorBuilder(field.context, errorText),
                   )
                 : decoration.copyWith(errorText: errorText);
           }
           void onChangedHandler(String value) {
             field.didChange(value);
             onChanged?.call(value);
           }

           return SDGAOtpInput(
             controller: state._effectiveController,
             length: length,
             focusNode: focusNode,
             decoration: effectiveDecoration,
             enabled: enabled ?? decoration.enabled,
             readOnly: readOnly,
             autofocus: autofocus,
             obscureText: obscureText,
             obscuringCharacter: obscuringCharacter,
             textInputAction: textInputAction,
             autofillHints: autofillHints,
             onChanged: onChangedHandler,
             onCompleted: onCompleted,
             onSubmitted: onSubmitted,
             semanticLabel: semanticLabel,
             textAlign: textAlign,
           );
         },
       );

  /// Controls the code being edited. See [SDGAOtpInput.controller].
  ///
  /// If null, this widget creates its own controller.
  final TextEditingController? controller;

  /// Called when the user changes the code, and when the form is reset.
  final ValueChanged<String>? onChanged;

  @override
  FormFieldState<String> createState() => _SDGAOtpFormFieldState();
}

// Derived from material_ui 1.14.0: `_TextFormFieldState`
// (lib/src/text_form_field.dart), so the code is restored with the field's
// restorationId and a reset goes back to the code the field started with.
class _SDGAOtpFormFieldState extends FormFieldState<String> {
  RestorableTextEditingController? _controller;

  // The code the field started with. The widget's initialValue follows the
  // controller's text on every build, so reset() can't use it.
  late final String _initialValue;

  SDGAOtpFormField get _otpFormField => super.widget as SDGAOtpFormField;

  TextEditingController get _effectiveController =>
      _otpFormField.controller ?? _controller!.value;

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    super.restoreState(oldBucket, initialRestore);
    if (_controller != null) _registerController();
    // Keep the form field's value in sync with the restored text.
    setValue(_effectiveController.text);
  }

  void _registerController() {
    assert(_controller != null);
    registerForRestoration(_controller!, 'controller');
  }

  void _createLocalController([TextEditingValue? value]) {
    assert(_controller == null);
    _controller = value == null
        ? RestorableTextEditingController()
        : RestorableTextEditingController.fromValue(value);
    if (!restorePending) _registerController();
  }

  @override
  void initState() {
    super.initState();
    if (_otpFormField.controller == null) {
      _createLocalController(TextEditingValue(text: widget.initialValue ?? ''));
    } else {
      _otpFormField.controller!.addListener(_handleControllerChanged);
    }
    _initialValue = widget.initialValue ?? '';
  }

  @override
  void didUpdateWidget(SDGAOtpFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_otpFormField.controller != oldWidget.controller) {
      oldWidget.controller?.removeListener(_handleControllerChanged);
      _otpFormField.controller?.addListener(_handleControllerChanged);
      if (oldWidget.controller != null && _otpFormField.controller == null) {
        _createLocalController(oldWidget.controller!.value);
      }
      if (_otpFormField.controller != null) {
        setValue(_otpFormField.controller!.text);
        if (oldWidget.controller == null) {
          unregisterFromRestoration(_controller!);
          _controller!.dispose();
          _controller = null;
        }
      }
    }
  }

  @override
  void dispose() {
    _otpFormField.controller?.removeListener(_handleControllerChanged);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChange(String? value) {
    super.didChange(value);
    if (_effectiveController.text != value) {
      _effectiveController.value = _codeValue(value ?? '');
    }
  }

  @override
  void reset() {
    // Set the controller value before calling super.reset() to let
    // _handleControllerChanged suppress the change.
    _effectiveController.value = _codeValue(_initialValue);
    super.reset();
    // super.reset() takes the widget's initialValue, the controller's text
    // at the last build.
    setValue(_effectiveController.text);
    _otpFormField.onChanged?.call(_effectiveController.text);
  }

  // The caret goes after the last digit.
  static TextEditingValue _codeValue(String code) => TextEditingValue(
    text: code,
    selection: TextSelection.collapsed(offset: code.length),
  );

  // Changes made through the controller, for example clear() after a wrong
  // code, update the form field's value.
  void _handleControllerChanged() {
    if (_effectiveController.text != value) {
      didChange(_effectiveController.text);
    }
  }
}
