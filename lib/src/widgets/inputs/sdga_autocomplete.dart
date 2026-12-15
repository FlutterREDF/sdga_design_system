// Derived from Flutter 3.50.3: `Autocomplete`
// (packages/flutter/lib/src/material/autocomplete.dart).

// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// A styled autocomplete widget that conforms to the SDGA design system.
///
/// Under the hood, this uses Flutter's [RawAutocomplete] to manage state,
/// focus, and suggestions while styling the text field and options view to
/// match SDGA widgets.
class SDGAAutocomplete<T extends Object> extends StatelessWidget {
  /// Creates an instance of [SDGAAutocomplete].
  const SDGAAutocomplete({
    super.key,
    required this.optionsBuilder,
    this.displayStringForOption = RawAutocomplete.defaultStringForOption,
    this.onSelected,
    this.optionsMaxHeight = 254.0,
    this.textEditingController,
    this.focusNode,
    this.initialValue,
    this.decoration = const SDGAInputDecoration(),
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofocus = false,
    this.readOnly = false,
    this.enabled,
    this.onChanged,
    this.onEditingComplete,
    this.onSubmitted,
    this.onFocusChanged,
  });

  /// Called to build the options view.
  final AutocompleteOptionsBuilder<T> optionsBuilder;

  /// Translates an option to a display string.
  final AutocompleteOptionToString<T> displayStringForOption;

  /// Called when an option is selected.
  final AutocompleteOnSelected<T>? onSelected;

  /// The maximum height of the options dropdown.
  final double optionsMaxHeight;

  /// Controller for the text field.
  final TextEditingController? textEditingController;

  /// Focus node for the text field.
  final FocusNode? focusNode;

  /// The initial value of the text field.
  final TextEditingValue? initialValue;

  /// The input decoration.
  final SDGAInputDecoration decoration;

  /// The type of keyboard to use.
  final TextInputType? keyboardType;

  /// The text input action.
  final TextInputAction? textInputAction;

  /// The text capitalization.
  final TextCapitalization textCapitalization;

  /// Whether the field is autofocused.
  final bool autofocus;

  /// Whether the field is read-only.
  final bool readOnly;

  /// Whether the field is enabled.
  final bool? enabled;

  /// Called when the text field's value changes.
  final ValueChanged<String>? onChanged;

  /// Called when editing is complete.
  final VoidCallback? onEditingComplete;

  /// Called when the text field is submitted.
  final ValueChanged<String>? onSubmitted;

  /// Called when the focus state of the text field changes.
  final ValueChanged<bool>? onFocusChanged;

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<T>(
      optionsBuilder: optionsBuilder,
      displayStringForOption: displayStringForOption,
      onSelected: onSelected,
      textEditingController: textEditingController,
      focusNode: focusNode,
      initialValue: initialValue,
      optionsViewBuilder:
          (
            BuildContext context,
            AutocompleteOnSelected<T> onSelected,
            Iterable<T> options,
          ) {
            return _SDGAAutocompleteOptions<T>(
              displayStringForOption: displayStringForOption,
              onSelected: onSelected,
              options: options,
              optionsMaxHeight: optionsMaxHeight,
            );
          },
      fieldViewBuilder:
          (
            BuildContext context,
            TextEditingController controller,
            FocusNode node,
            VoidCallback onFieldSubmittedCallback,
          ) {
            return SDGATextField(
              controller: controller,
              focusNode: node,
              decoration: decoration,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              textCapitalization: textCapitalization,
              autofocus: autofocus,
              readOnly: readOnly,
              enabled: enabled,
              onChanged: onChanged,
              onEditingComplete: onEditingComplete,
              onFocusChanged: onFocusChanged,
              onSubmitted: (String value) {
                onFieldSubmittedCallback();
                onSubmitted?.call(value);
              },
            );
          },
    );
  }
}

class _SDGAAutocompleteOptions<T extends Object> extends StatelessWidget {
  const _SDGAAutocompleteOptions({
    super.key,
    required this.displayStringForOption,
    required this.onSelected,
    required this.options,
    required this.optionsMaxHeight,
  });

  final AutocompleteOptionToString<T> displayStringForOption;
  final AutocompleteOnSelected<T> onSelected;
  final Iterable<T> options;
  final double optionsMaxHeight;

  @override
  Widget build(BuildContext context) {
    final int highlightedIndex = AutocompleteHighlightedOption.of(context);
    final SDGAColorScheme colors = SDGAColorScheme.of(context);

    final BoxDecoration decoration = BoxDecoration(
      color: colors.forms.fieldBackgroundDefault,
      boxShadow: SDGAShadows.shadowXL,
      border: Border.all(color: colors.borders.neutralPrimary),
      borderRadius: const BorderRadius.all(
        Radius.circular(SDGANumbers.radiusSmall),
      ),
    );

    return Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.only(top: SDGANumbers.spacingXS),
        child: DecoratedBox(
          decoration: decoration,
          // RawAutocomplete already gives the options view the field's
          // width, so the list fills it.
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: optionsMaxHeight),
            child: _SDGAAutocompleteOptionsList<T>(
              displayStringForOption: displayStringForOption,
              highlightedIndex: highlightedIndex,
              onSelected: onSelected,
              options: options,
            ),
          ),
        ),
      ),
    );
  }
}

class _SDGAAutocompleteOptionsList<T extends Object> extends StatefulWidget {
  const _SDGAAutocompleteOptionsList({
    required this.displayStringForOption,
    required this.highlightedIndex,
    required this.onSelected,
    required this.options,
  });

  final AutocompleteOptionToString<T> displayStringForOption;
  final int highlightedIndex;
  final AutocompleteOnSelected<T> onSelected;
  final Iterable<T> options;

  @override
  State<_SDGAAutocompleteOptionsList<T>> createState() =>
      _SDGAAutocompleteOptionsListState<T>();
}

class _SDGAAutocompleteOptionsListState<T extends Object>
    extends State<_SDGAAutocompleteOptionsList<T>> {
  final ScrollController _scrollController = ScrollController();

  // Keyed by index rather than by option, so that equal or identical options
  // (for example two identical string constants) never share a GlobalKey.
  final Map<int, GlobalKey> _itemKeys = <int, GlobalKey>{};

  GlobalKey _keyFor(int index) => _itemKeys.putIfAbsent(index, GlobalKey.new);

  @override
  void didUpdateWidget(_SDGAAutocompleteOptionsList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.highlightedIndex != oldWidget.highlightedIndex) {
      SchedulerBinding.instance.addPostFrameCallback((Duration timeStamp) {
        if (!mounted) {
          return;
        }
        final BuildContext? highlightedContext =
            _itemKeys[widget.highlightedIndex]?.currentContext;
        if (highlightedContext == null) {
          _scrollController.jumpTo(
            widget.highlightedIndex == 0
                ? 0.0
                : _scrollController.position.maxScrollExtent,
          );
        } else {
          Scrollable.ensureVisible(highlightedContext, alignment: 0.5);
        }
      }, debugLabel: 'SDGAAutocompleteOptions.ensureVisible');
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: SDGANumbers.spacingMD),
      shrinkWrap: true,
      controller: _scrollController,
      itemCount: widget.options.length,
      itemBuilder: (BuildContext context, int index) {
        final T option = widget.options.elementAt(index);
        final bool highlight = widget.highlightedIndex == index;
        final String label = widget.displayStringForOption(option);

        final Widget titleText = AnimatedDefaultTextStyle(
          style: SDGATextStyles.textMediumRegular.copyWith(
            color: colors.texts.defaultColor,
          ),
          duration: kThemeChangeDuration,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
        );

        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SDGANumbers.spacingMD,
          ),
          child: SDGAAction(
            key: _keyFor(index),
            borderRadius: const BorderRadius.all(
              Radius.circular(SDGANumbers.radiusSmall),
            ),
            border: WidgetStateProperty.resolveWith(
              (states) => highlight
                  ? Border.all(color: colors.controls.neutralFocused)
                  : SDGAUtils.resolveWidgetState<Border?>(
                      states,
                      fallback: null,
                      focused: Border.all(
                        color: colors.controls.neutralFocused,
                      ),
                    ),
            ),
            onTap: () {
              widget.onSelected(option);
            },
            backgroundColor: WidgetStateProperty.resolveWith(
              (states) => highlight
                  ? colors.buttons.backgroundNeutralHovered
                  : SDGAUtils.resolveWidgetState<Color?>(
                      states,
                      fallback: null,
                      focused: colors.buttons.backgroundNeutralFocused,
                      hovered: colors.buttons.backgroundNeutralHovered,
                      pressed: colors.buttons.backgroundNeutralPressed,
                    ),
            ),
            child: Semantics(
              selected: highlight,
              button: true,
              child: SafeArea(
                top: false,
                bottom: false,
                minimum: const EdgeInsets.symmetric(
                  horizontal: SDGANumbers.spacingMD,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 36),
                  child: Row(children: [Expanded(child: titleText)]),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
