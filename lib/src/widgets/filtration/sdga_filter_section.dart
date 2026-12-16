// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sdga_design_system/src/shared/digits.dart';
import 'package:sdga_design_system/src/src.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// One choice in an [SDGAFilterSection]: a value, the label shown for it and
/// an optional result count.
///
/// ```dart
/// const SDGAFilterOption(value: 'riyadh', label: 'Riyadh', count: 22)
/// ```
@immutable
class SDGAFilterOption<T> {
  /// Creates a filter option.
  const SDGAFilterOption({
    required this.value,
    required this.label,
    this.count,
    this.enabled = true,
  });

  /// The value reported to the section's callback when this option is picked.
  ///
  /// It must be unique within its section.
  final T value;

  /// The text shown for this option. Checkbox sections with a search field
  /// also match the search text against it.
  final String label;

  /// The number of results this option leads to, shown after the label as
  /// "(22)" in the secondary text color. Hidden when null.
  final int? count;

  /// Whether the option can be picked. Disabled options keep their place but
  /// use the disabled colors.
  final bool enabled;

  @override
  bool operator ==(Object other) =>
      other is SDGAFilterOption<T> &&
      other.value == value &&
      other.label == label &&
      other.count == count &&
      other.enabled == enabled;

  @override
  int get hashCode => Object.hash(value, label, count, enabled);
}

/// A titled group of filter controls inside an [SDGAFilterPanel], matching
/// one section of the DGA "Filtration" panel.
///
/// Every section is *controlled*: it shows the values it's given and reports
/// changes through its callback, and the parent rebuilds it with the new
/// values. Pick the constructor for the kind of filter:
///
/// * [SDGAFilterSection.checkboxes]: several values from a list, with an
///   optional search field and a "show more" button.
/// * [SDGAFilterSection.radio]: one value, shown as radio buttons.
/// * [SDGAFilterSection.singleSelect]: one value, shown as a list with a check
///   mark on the selected item (the DGA "single select" and "rating text
///   based" sections).
/// * [SDGAFilterSection.chips]: several values, shown as chips.
/// * [SDGAFilterSection.rangeSlider]: a numeric range on a slider.
/// * [SDGAFilterSection.textRange]: a minimum and a maximum typed in two text
///   fields.
/// * [SDGAFilterSection.date] and [SDGAFilterSection.dateRange]: a date or a
///   date range picked from a calendar.
/// * The default constructor: any other content (the DGA "custom content"
///   slot), such as an [SDGARatingBar].
///
/// {@tool snippet}
///
/// ```dart
/// SDGAFilterSection<String>.checkboxes(
///   title: 'City',
///   summary: '(${cities.length} selected)',
///   options: const [
///     SDGAFilterOption(value: 'riyadh', label: 'Riyadh', count: 22),
///     SDGAFilterOption(value: 'jeddah', label: 'Jeddah', count: 12),
///   ],
///   values: cities,
///   onChanged: (value) => setState(() => cities = value),
/// )
/// ```
/// {@end-tool}
///
/// The section title is marked as a header for screen readers.
///
/// See also:
///
///  * [SDGAFilterPanel], which lays sections out with dividers between them.
class SDGAFilterSection<T> extends StatelessWidget {
  /// Creates a section with custom content.
  const SDGAFilterSection({
    super.key,
    required this.title,
    this.summary,
    required this.child,
  }) : _contentGap = SDGANumbers.spacing2XL;

  /// Creates a section of checkboxes, for picking several [options].
  ///
  /// [values] holds the checked values and [onChanged] reports the new set.
  ///
  /// When [searchHintText] is set, a search field is shown above the options
  /// and hides the options whose label doesn't contain the typed text.
  ///
  /// When [collapsedCount] is set and there are more options than that, only
  /// the first [collapsedCount] are shown, followed by a button labelled by
  /// [showMoreLabel] (which receives the number of hidden options) that shows
  /// the rest. Once expanded, the button shows [showLessLabel]. They default
  /// to [SDGALocalizations.filterShowMoreLabel] ("Show 3 more") and
  /// [SDGALocalizations.filterShowLessLabel] ("Show less").
  SDGAFilterSection.checkboxes({
    super.key,
    required this.title,
    this.summary,
    required List<SDGAFilterOption<T>> options,
    required Set<T> values,
    required ValueChanged<Set<T>>? onChanged,
    String? searchHintText,
    int? collapsedCount,
    Widget Function(int hiddenCount)? showMoreLabel,
    Widget? showLessLabel,
  }) : assert(collapsedCount == null || collapsedCount > 0),
       _contentGap = SDGANumbers.spacingXL,
       child = _CheckboxGroup<T>(
         options: options,
         values: values,
         onChanged: onChanged,
         searchHintText: searchHintText,
         collapsedCount: collapsedCount,
         showMoreLabel: showMoreLabel,
         showLessLabel: showLessLabel,
       );

  /// Creates a section of radio buttons, for picking one of [options].
  ///
  /// [value] is the selected value (null for none) and [onChanged] reports
  /// the new one. When [toggleable] is true, picking the selected option
  /// again clears the selection and reports null.
  SDGAFilterSection.radio({
    super.key,
    required this.title,
    this.summary,
    required List<SDGAFilterOption<T>> options,
    required T? value,
    required ValueChanged<T?>? onChanged,
    bool toggleable = false,
  }) : _contentGap = SDGANumbers.spacing2XL,
       child = _RadioGroup<T>(
         options: options,
         value: value,
         onChanged: onChanged,
         toggleable: toggleable,
       );

  /// Creates a single-select list, for picking one of [options]: the
  /// selected option has a check mark at its end.
  ///
  /// This is also the DGA "rating text based" section, for example
  /// "Highest (22)" and "Lowest (22)".
  ///
  /// [value] is the selected value (null for none) and [onChanged] reports
  /// the new one. When [toggleable] is true, picking the selected option
  /// again clears the selection and reports null.
  SDGAFilterSection.singleSelect({
    super.key,
    required this.title,
    this.summary,
    required List<SDGAFilterOption<T>> options,
    required T? value,
    required ValueChanged<T?>? onChanged,
    bool toggleable = false,
  }) : _contentGap = SDGANumbers.spacing2XL,
       child = _SingleSelectList<T>(
         options: options,
         value: value,
         onChanged: onChanged,
         toggleable: toggleable,
       );

  /// Creates a section of chips, for picking several [options].
  ///
  /// [values] holds the selected values and [onChanged] reports the new set.
  /// Unselected chips end with a "+" icon and selected ones with an "X", as
  /// in the DGA design.
  SDGAFilterSection.chips({
    super.key,
    required this.title,
    this.summary,
    required List<SDGAFilterOption<T>> options,
    required Set<T> values,
    required ValueChanged<Set<T>>? onChanged,
  }) : _contentGap = SDGANumbers.spacing2XL,
       child = _ChipGroup<T>(
         options: options,
         values: values,
         onChanged: onChanged,
       );

  /// Creates a section with an [SDGARangeSlider], for picking a numeric
  /// range between [min] and [max].
  ///
  /// The arguments are passed to the [SDGARangeSlider]. Use [onChangeEnd]
  /// to react only once the user lets go of a thumb.
  ///
  /// Screen readers announce each thumb as "[title]: value" (the value from
  /// [valueFormatter]), unless [semanticFormatterCallback] is set.
  SDGAFilterSection.rangeSlider({
    super.key,
    required this.title,
    this.summary,
    required RangeValues values,
    required ValueChanged<RangeValues>? onChanged,
    ValueChanged<RangeValues>? onChangeEnd,
    double min = 0.0,
    double max = 1.0,
    int? divisions,
    String Function(double value)? valueFormatter,
    SemanticFormatterCallback? semanticFormatterCallback,
  }) : _contentGap = SDGANumbers.spacing2XL,
       child = SDGARangeSlider(
         values: values,
         onChanged: onChanged,
         onChangeEnd: onChangeEnd,
         min: min,
         max: max,
         divisions: divisions,
         size: SDGAWidgetSize.medium,
         valueFormatter: valueFormatter,
         semanticFormatterCallback:
             semanticFormatterCallback ??
             _titledSemanticFormatter(
               title,
               valueFormatter ??
                   sdgaDefaultSliderFormatter(min, max, divisions),
             ),
       );

  static SemanticFormatterCallback _titledSemanticFormatter(
    String title,
    String Function(double value) format,
  ) =>
      (double value) => '$title: ${format(value)}';

  /// Creates a section with two text fields side by side, for typing a
  /// minimum ([start]) and a maximum ([end]).
  ///
  /// The fields show [start] and [end] and report every edit through
  /// [onStartChanged] and [onEndChanged]. An empty string means "no limit".
  /// [suffixText] (for example a currency) is shown at the end of both
  /// fields. Arabic (٠-٩), Persian (۰-۹) and full-width digits, and the Arabic
  /// decimal separator `٫`, are converted to Western digits and `.` as they're
  /// typed, so the reported strings can be parsed with [num.tryParse].
  SDGAFilterSection.textRange({
    super.key,
    required this.title,
    this.summary,
    required String start,
    required String end,
    required ValueChanged<String>? onStartChanged,
    required ValueChanged<String>? onEndChanged,
    String? startLabel,
    String? endLabel,
    String? startHintText,
    String? endHintText,
    String? suffixText,
    TextInputType keyboardType = const TextInputType.numberWithOptions(
      decimal: true,
    ),
    List<TextInputFormatter>? inputFormatters,
  }) : _contentGap = SDGANumbers.spacing2XL,
       child = _TextRange(
         start: start,
         end: end,
         onStartChanged: onStartChanged,
         onEndChanged: onEndChanged,
         startLabel: startLabel,
         endLabel: endLabel,
         startHintText: startHintText,
         endHintText: endHintText,
         suffixText: suffixText,
         keyboardType: keyboardType,
         inputFormatters: inputFormatters,
       );

  /// Creates a section with a date field. Tapping the field (or its calendar
  /// button) opens [showSDGADatePicker] between [firstDate] and [lastDate],
  /// and [onChanged] reports the picked date.
  ///
  /// [hintText] is shown while [value] is null. It defaults to the date
  /// format of the current locale, for example "mm/dd/yyyy".
  SDGAFilterSection.date({
    super.key,
    required this.title,
    this.summary,
    required DateTime? value,
    required ValueChanged<DateTime>? onChanged,
    required DateTime firstDate,
    required DateTime lastDate,
    String? hintText,
  }) : _contentGap = SDGANumbers.spacing2XL,
       child = _DateField(
         date: value,
         onDateChanged: onChanged,
         firstDate: firstDate,
         lastDate: lastDate,
         hintText: hintText,
       );

  /// Creates a section with a date range field. Tapping the field (or its
  /// calendar button) opens [showSDGADateRangePicker] between [firstDate] and
  /// [lastDate], and [onChanged] reports the picked range.
  ///
  /// [hintText] is shown while [value] is null. It defaults to the date
  /// format of the current locale.
  SDGAFilterSection.dateRange({
    super.key,
    required this.title,
    this.summary,
    required DateTimeRange? value,
    required ValueChanged<DateTimeRange>? onChanged,
    required DateTime firstDate,
    required DateTime lastDate,
    String? hintText,
  }) : _contentGap = SDGANumbers.spacing2XL,
       child = _DateField(
         range: value,
         onRangeChanged: onChanged,
         isRange: true,
         firstDate: firstDate,
         lastDate: lastDate,
         hintText: hintText,
       );

  /// The section title, for example "City".
  final String title;

  /// A short note shown after the [title] in the secondary text color, for
  /// example "(2 selections)".
  final String? summary;

  /// The section content, below the title.
  final Widget child;

  final double _contentGap;

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final TextStyle titleStyle = SDGATextStyles.textSmallSemiBold;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SDGANumbers.spacingXL),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Same text styles as a semi-bold SDGALabel, with the summary in
          // the secondary color.
          Semantics(
            header: true,
            child: Text.rich(
              TextSpan(
                text: title,
                style: titleStyle.copyWith(color: colors.forms.fieldTextLabel),
                children: [
                  if (summary != null)
                    TextSpan(
                      text: ' $summary',
                      style: titleStyle.copyWith(
                        color: colors.texts.secondaryParagraph,
                      ),
                    ),
                ],
              ),
            ),
          ),
          SizedBox(height: _contentGap),
          child,
        ],
      ),
    );
  }
}

/// An option label followed by its count in the secondary color.
class _OptionLabel extends StatelessWidget {
  const _OptionLabel(this.option);

  final SDGAFilterOption<Object?> option;

  @override
  Widget build(BuildContext context) {
    final int? count = option.count;
    if (count == null) return Text(option.label);
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    final String formatted = MaterialLocalizations.of(
      context,
    ).formatDecimal(count);
    return Text.rich(
      TextSpan(
        text: option.label,
        children: [
          TextSpan(
            text: ' ($formatted)',
            style: TextStyle(
              color: option.enabled
                  ? colors.texts.secondaryParagraph
                  : colors.globals.textDefaultDisabled,
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckboxGroup<T> extends StatefulWidget {
  const _CheckboxGroup({
    required this.options,
    required this.values,
    required this.onChanged,
    required this.searchHintText,
    required this.collapsedCount,
    required this.showMoreLabel,
    required this.showLessLabel,
  });

  final List<SDGAFilterOption<T>> options;
  final Set<T> values;
  final ValueChanged<Set<T>>? onChanged;
  final String? searchHintText;
  final int? collapsedCount;
  final Widget Function(int hiddenCount)? showMoreLabel;
  final Widget? showLessLabel;

  @override
  State<_CheckboxGroup<T>> createState() => _CheckboxGroupState<T>();
}

class _CheckboxGroupState<T> extends State<_CheckboxGroup<T>> {
  String _query = '';
  bool _expanded = false;

  void _toggle(T value, bool checked) {
    final Set<T> next = Set<T>.of(widget.values);
    checked ? next.add(value) : next.remove(value);
    widget.onChanged!(next);
  }

  @override
  Widget build(BuildContext context) {
    final String query = _query.trim().toLowerCase();
    final List<SDGAFilterOption<T>> matches = query.isEmpty
        ? widget.options
        : [
            for (final option in widget.options)
              if (option.label.toLowerCase().contains(query)) option,
          ];
    final int? collapsedCount = widget.collapsedCount;
    // Searching shows every match: hiding some of them would be confusing.
    final bool canCollapse =
        collapsedCount != null &&
        query.isEmpty &&
        matches.length > collapsedCount;
    final List<SDGAFilterOption<T>> visible = canCollapse && !_expanded
        ? matches.sublist(0, collapsedCount)
        : matches;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SDGANumbers.spacingXL,
      children: [
        if (widget.searchHintText != null)
          SDGATextField(
            textInputAction: TextInputAction.search,
            onChanged: (value) => setState(() => _query = value),
            decoration: SDGAInputDecoration(
              hintText: widget.searchHintText,
              prefixIcon: const Icon(SDGAIconsStroke.search01),
            ),
          ),
        if (visible.isNotEmpty)
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: SDGANumbers.spacingLG,
            children: [
              for (final option in visible)
                SDGACheckbox.layout(
                  key: ValueKey<T>(option.value),
                  value: widget.values.contains(option.value),
                  size: SDGACheckBoxSize.small,
                  style: SDGAToggleableStyle.neutral,
                  onChanged: widget.onChanged == null || !option.enabled
                      ? null
                      : (checked) => _toggle(option.value, checked ?? false),
                  label: _OptionLabel(option),
                ),
            ],
          ),
        if (canCollapse)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SDGAButton(
              style: SDGAButtonStyle.transparent,
              size: SDGAWidgetSize.medium,
              trailingIcon: Icon(
                _expanded
                    ? SDGAIconsStroke.arrowUp01
                    : SDGAIconsStroke.arrowDown01,
              ),
              onPressed: () => setState(() => _expanded = !_expanded),
              child: _expanded
                  ? widget.showLessLabel ??
                        Text(SDGALocalizations.of(context).filterShowLessLabel)
                  : widget.showMoreLabel?.call(
                          matches.length - collapsedCount,
                        ) ??
                        Text(
                          SDGALocalizations.of(context).filterShowMoreLabel(
                            matches.length - collapsedCount,
                          ),
                        ),
            ),
          ),
      ],
    );
  }
}

class _RadioGroup<T> extends StatelessWidget {
  const _RadioGroup({
    required this.options,
    required this.value,
    required this.onChanged,
    required this.toggleable,
  });

  final List<SDGAFilterOption<T>> options;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final bool toggleable;

  @override
  Widget build(BuildContext context) {
    final ValueChanged<T?>? onChanged = this.onChanged;
    return RadioGroup<T>(
      groupValue: value,
      onChanged: onChanged ?? (_) {},
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SDGANumbers.spacingLG,
        children: [
          for (final option in options)
            SDGARadio<T>.layout(
              key: ValueKey<T>(option.value),
              value: option.value,
              toggleable: toggleable,
              enabled: onChanged != null && option.enabled,
              label: _OptionLabel(option),
            ),
        ],
      ),
    );
  }
}

class _SingleSelectList<T> extends StatelessWidget {
  const _SingleSelectList({
    required this.options,
    required this.value,
    required this.onChanged,
    required this.toggleable,
  });

  final List<SDGAFilterOption<T>> options;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final bool toggleable;

  @override
  Widget build(BuildContext context) {
    final ValueChanged<T?>? onChanged = this.onChanged;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SDGANumbers.spacingXS,
      children: [
        for (final option in options)
          _SingleSelectItem(
            key: ValueKey<T>(option.value),
            option: option,
            selected: option.value == value,
            onTap: onChanged == null || !option.enabled
                ? null
                : () {
                    if (option.value != value) {
                      onChanged(option.value);
                    } else if (toggleable) {
                      onChanged(null);
                    }
                  },
          ),
      ],
    );
  }
}

class _SingleSelectItem extends StatelessWidget {
  const _SingleSelectItem({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final SDGAFilterOption<Object?> option;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // Announced like a radio button: one checked item in a group.
    return MergeSemantics(
      child: Semantics(
        checked: selected,
        inMutuallyExclusiveGroup: true,
        child: SDGAListTile(
          enabled: onTap != null,
          internalAddSemanticForOnTap: false,
          onTap: onTap,
          title: _OptionLabel(option),
          trailing: selected
              ? const Icon(
                  SDGAIconsStroke.tick02,
                  size: 20,
                  textDirection: TextDirection.ltr,
                )
              : null,
        ),
      ),
    );
  }
}

class _ChipGroup<T> extends StatelessWidget {
  const _ChipGroup({
    required this.options,
    required this.values,
    required this.onChanged,
  });

  final List<SDGAFilterOption<T>> options;
  final Set<T> values;
  final ValueChanged<Set<T>>? onChanged;

  @override
  Widget build(BuildContext context) {
    final ValueChanged<Set<T>>? onChanged = this.onChanged;
    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );
    return Wrap(
      spacing: SDGANumbers.spacingXL,
      runSpacing: SDGANumbers.spacingXL,
      children: [
        for (final option in options)
          Builder(
            key: ValueKey<T>(option.value),
            builder: (context) {
              final bool selected = values.contains(option.value);
              final int? count = option.count;
              return SDGAChip(
                size: SDGAWidgetSize.medium,
                selected: selected,
                enabled: option.enabled,
                label: Text(
                  count == null
                      ? option.label
                      : '${option.label} (${localizations.formatDecimal(count)})',
                ),
                trailingIcon: Icon(
                  selected ? SDGAIconsStroke.cancel01 : SDGAIconsStroke.add01,
                ),
                onSelected: onChanged == null
                    ? null
                    : (value) {
                        final Set<T> next = Set<T>.of(values);
                        value
                            ? next.add(option.value)
                            : next.remove(option.value);
                        onChanged(next);
                      },
              );
            },
          ),
      ],
    );
  }
}

class _TextRange extends StatefulWidget {
  const _TextRange({
    required this.start,
    required this.end,
    required this.onStartChanged,
    required this.onEndChanged,
    required this.startLabel,
    required this.endLabel,
    required this.startHintText,
    required this.endHintText,
    required this.suffixText,
    required this.keyboardType,
    required this.inputFormatters,
  });

  final String start;
  final String end;
  final ValueChanged<String>? onStartChanged;
  final ValueChanged<String>? onEndChanged;
  final String? startLabel;
  final String? endLabel;
  final String? startHintText;
  final String? endHintText;
  final String? suffixText;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  @override
  State<_TextRange> createState() => _TextRangeState();
}

class _TextRangeState extends State<_TextRange> {
  late final TextEditingController _start = TextEditingController(
    text: widget.start,
  );
  late final TextEditingController _end = TextEditingController(
    text: widget.end,
  );

  @override
  void didUpdateWidget(_TextRange oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Follow values set by the parent (for example "Clear"), but leave the
    // controller alone while it already shows the value, so typing keeps
    // its cursor position.
    if (_start.text != widget.start) _start.text = widget.start;
    if (_end.text != widget.end) _end.text = widget.end;
  }

  @override
  void dispose() {
    _start.dispose();
    _end.dispose();
    super.dispose();
  }

  Widget _field(
    TextEditingController controller,
    String? label,
    String? hint,
    ValueChanged<String>? onChanged,
  ) {
    final String? suffixText = widget.suffixText;
    return SDGATextField(
      controller: controller,
      enabled: onChanged != null,
      onChanged: onChanged,
      keyboardType: widget.keyboardType,
      inputFormatters: [
        const _WesternDigitsFormatter(),
        ...?widget.inputFormatters,
      ],
      decoration: SDGAInputDecoration(
        // The DGA filter's text range uses medium (32px) text inputs.
        size: SDGAInputSize.medium,
        label: label == null ? null : SDGALabel(label),
        hintText: hint,
        suffix: suffixText == null ? null : SDGAInputTextAffix(suffixText),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SDGAColorScheme colors = SDGAColorScheme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: _field(
            _start,
            widget.startLabel,
            widget.startHintText,
            widget.onStartChanged,
          ),
        ),
        // The dash between the fields, centred on the 32px field box.
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SDGANumbers.spacingXL,
            vertical: SDGANumbers.spacingXS,
          ),
          child: ExcludeSemantics(
            child: Icon(
              SDGAIconsStroke.remove01,
              size: 24,
              color: colors.icons.defaultColor,
            ),
          ),
        ),
        Expanded(
          child: _field(
            _end,
            widget.endLabel,
            widget.endHintText,
            widget.onEndChanged,
          ),
        ),
      ],
    );
  }
}

class _DateField extends StatefulWidget {
  const _DateField({
    this.date,
    this.range,
    this.onDateChanged,
    this.onRangeChanged,
    this.isRange = false,
    required this.firstDate,
    required this.lastDate,
    required this.hintText,
  });

  final DateTime? date;
  final DateTimeRange? range;
  final ValueChanged<DateTime>? onDateChanged;
  final ValueChanged<DateTimeRange>? onRangeChanged;
  final bool isRange;
  final DateTime firstDate;
  final DateTime lastDate;
  final String? hintText;

  @override
  State<_DateField> createState() => _DateFieldState();
}

class _DateFieldState extends State<_DateField> {
  final TextEditingController _controller = TextEditingController();

  bool get _enabled => widget.isRange
      ? widget.onRangeChanged != null
      : widget.onDateChanged != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncText();
  }

  @override
  void didUpdateWidget(_DateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncText();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _syncText() {
    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );
    final String text;
    if (widget.isRange) {
      final DateTimeRange? range = widget.range;
      text = range == null
          ? ''
          : '${localizations.formatCompactDate(range.start)} – '
                '${localizations.formatCompactDate(range.end)}';
    } else {
      final DateTime? date = widget.date;
      text = date == null ? '' : localizations.formatCompactDate(date);
    }
    if (_controller.text != text) _controller.text = text;
  }

  Future<void> _pick() async {
    if (widget.isRange) {
      final DateTimeRange? range = await showSDGADateRangePicker(
        context: context,
        initialDateRange: widget.range,
        firstDate: widget.firstDate,
        lastDate: widget.lastDate,
      );
      if (range != null && mounted) widget.onRangeChanged?.call(range);
    } else {
      final DateTime? date = await showSDGADatePicker(
        context: context,
        initialDate: widget.date,
        firstDate: widget.firstDate,
        lastDate: widget.lastDate,
      );
      if (date != null && mounted) widget.onDateChanged?.call(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );
    final bool enabled = _enabled;
    final String tooltip = widget.isRange
        ? localizations.dateRangePickerHelpText
        : localizations.datePickerHelpText;
    return SDGATextField(
      controller: _controller,
      readOnly: true,
      enabled: enabled,
      onTap: enabled ? _pick : null,
      decoration: SDGAInputDecoration(
        hintText: widget.hintText ?? localizations.dateHelpText,
        // A focusable button, so keyboard users can open the picker too.
        suffixIcon: SDGAButton.icon(
          style: SDGAButtonStyle.transparent,
          size: SDGAWidgetSize.small,
          tooltip: tooltip,
          onPressed: enabled ? _pick : null,
          icon: const Icon(SDGAIconsStroke.calendar04),
        ),
      ),
    );
  }
}

// Converts Arabic (٠-٩), Persian (۰-۹) and full-width digits to Western
// digits, and the Arabic decimal separator `٫` to `.`, so the min/max strings
// can be parsed with num.tryParse. Each character maps to one character, so
// the selection doesn't move.
class _WesternDigitsFormatter extends TextInputFormatter {
  const _WesternDigitsFormatter();

  static int _convert(int unit) {
    if (unit == 0x066B) return 0x2E; // ARABIC DECIMAL SEPARATOR
    return asciiDigitOf(unit, fullwidth: true) ?? unit;
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String text = String.fromCharCodes(
      newValue.text.codeUnits.map(_convert),
    );
    return text == newValue.text ? newValue : newValue.copyWith(text: text);
  }
}
