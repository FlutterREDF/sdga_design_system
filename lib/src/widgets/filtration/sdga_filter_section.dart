import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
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
/// * [SDGAFilterSection.dateFromTo]: a "from" and a "to" date, either of
///   which may be left empty.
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
  /// [prefixText] and [suffixText] (for example a unit) are shown at the
  /// start and the end of both fields. For the Riyal sign, which stays on the
  /// left of the number, pass [SDGARiyal.symbol] as [prefixText] in
  /// left-to-right layouts and as [suffixText] in right-to-left ones.
  ///
  /// Arabic (٠-٩), Persian (۰-۹) and full-width digits, and the Arabic
  /// decimal separator `٫`, are converted to Western digits and `.` as
  /// they're typed (with [SDGAWesternDigitsFormatter], before
  /// [inputFormatters]), so the reported strings can be parsed with
  /// [num.tryParse].
  ///
  /// When [groupThousands] is true, the fields group the whole part of a
  /// number with commas as it's typed ("1,500,000") and keep the cursor
  /// beside the digit it was next to. [start], [end] and the reported
  /// strings stay without separators ("1500000"), so they still parse with
  /// [num.tryParse]. A typed `,` (or `٬`) is then read as a separator and
  /// dropped; the decimal separator is `.` (or `٫`). Use it for amounts and
  /// other large numbers, not for years or codes. Defaults to false.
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
    String? prefixText,
    String? suffixText,
    TextInputType keyboardType = const TextInputType.numberWithOptions(
      decimal: true,
    ),
    List<TextInputFormatter>? inputFormatters,
    bool groupThousands = false,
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
         prefixText: prefixText,
         suffixText: suffixText,
         keyboardType: keyboardType,
         inputFormatters: inputFormatters,
         groupThousands: groupThousands,
       );

  /// Creates a section with a date field. Tapping the field (or its calendar
  /// button) opens [showSDGADatePicker] between [firstDate] and [lastDate],
  /// and [onChanged] reports the picked date.
  ///
  /// The field shows the date as `dd/MM/yyyy` with Western digits (`0`-`9`)
  /// under any locale, like the SDGA pickers' default
  /// [SDGAGregorianCalendarDelegate].
  ///
  /// [hintText] is shown while [value] is null. It defaults to "dd/mm/yyyy"
  /// ([SDGAGregorianCalendarDelegate.dateHelpText]).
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
  /// The dates are `dd/MM/yyyy` with Western digits (`0`-`9`) under any
  /// locale, like [SDGAFilterSection.date].
  ///
  /// [hintText] is shown while [value] is null. It defaults to "dd/mm/yyyy".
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

  /// Creates a section with two date fields, one under the other: a "from"
  /// date ([start]) and a "to" date ([end]), each of which may be left
  /// empty. Use it to filter by a date range with an open end (everything
  /// since a date, or up to one), which [SDGAFilterSection.dateRange] can't
  /// hold since a [DateTimeRange] needs both.
  ///
  /// Each field opens [showSDGADatePicker]: the "from" picker between
  /// [firstDate] and [end] (or [lastDate]), the "to" picker between [start]
  /// (or [firstDate]) and [lastDate], so the two can't cross.
  /// [onStartChanged] and [onEndChanged] report a picked date; to clear one
  /// (for example from its applied chip), rebuild with null.
  ///
  /// [startLabel] and [endLabel] default to the localized
  /// [MaterialLocalizations.dateRangeStartLabel] and
  /// [MaterialLocalizations.dateRangeEndLabel] ("Start Date" / "End Date").
  /// The dates are `dd/MM/yyyy` with Western digits, like
  /// [SDGAFilterSection.date].
  ///
  /// Since 2.0.2.
  SDGAFilterSection.dateFromTo({
    super.key,
    required this.title,
    this.summary,
    required DateTime? start,
    required DateTime? end,
    required ValueChanged<DateTime>? onStartChanged,
    required ValueChanged<DateTime>? onEndChanged,
    required DateTime firstDate,
    required DateTime lastDate,
    String? startLabel,
    String? endLabel,
    String? hintText,
  }) : _contentGap = SDGANumbers.spacing2XL,
       child = _DateFromTo(
         start: start,
         end: end,
         onStartChanged: onStartChanged,
         onEndChanged: onEndChanged,
         firstDate: firstDate,
         lastDate: lastDate,
         startLabel: startLabel,
         endLabel: endLabel,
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
            container: true,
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
    final String formatted = MaterialLocalizations.of(context)
        .formatDecimal(count);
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
    required this.prefixText,
    required this.suffixText,
    required this.keyboardType,
    required this.inputFormatters,
    required this.groupThousands,
  });

  final String start;
  final String end;
  final ValueChanged<String>? onStartChanged;
  final ValueChanged<String>? onEndChanged;
  final String? startLabel;
  final String? endLabel;
  final String? startHintText;
  final String? endHintText;
  final String? prefixText;
  final String? suffixText;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool groupThousands;

  @override
  State<_TextRange> createState() => _TextRangeState();
}

class _TextRangeState extends State<_TextRange> {
  late final TextEditingController _start = TextEditingController(
    text: _display(widget.start),
  );
  late final TextEditingController _end = TextEditingController(
    text: _display(widget.end),
  );

  // The text a field shows for a value, and the value of a field's text.
  String _display(String value) =>
      widget.groupThousands ? _groupThousands(value) : value;
  String _value(String text) =>
      widget.groupThousands ? _removeGroupSeparators(text) : text;

  @override
  void didUpdateWidget(_TextRange oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Follow values set by the parent (for example "Clear"), but leave the
    // controller alone while it already shows the value, so typing keeps
    // its cursor position.
    if (widget.groupThousands != oldWidget.groupThousands) {
      _start.text = _display(_removeGroupSeparators(_start.text));
      _end.text = _display(_removeGroupSeparators(_end.text));
    }
    if (_value(_start.text) != _value(widget.start)) {
      _start.text = _display(widget.start);
    }
    if (_value(_end.text) != _value(widget.end)) {
      _end.text = _display(widget.end);
    }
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
    final String? prefixText = widget.prefixText;
    final String? suffixText = widget.suffixText;
    return SDGATextField(
      controller: controller,
      enabled: onChanged != null,
      onChanged: onChanged == null
          ? null
          : widget.groupThousands
          ? (String text) => onChanged(_removeGroupSeparators(text))
          : onChanged,
      keyboardType: widget.keyboardType,
      inputFormatters: [
        const SDGAWesternDigitsFormatter(),
        // The app's formatters see the number without separators.
        if (widget.groupThousands) const _RemoveGroupSeparatorsFormatter(),
        ...?widget.inputFormatters,
        if (widget.groupThousands) const _GroupThousandsFormatter(),
      ],
      decoration: SDGAInputDecoration(
        // The DGA filter's text range uses medium (32px) text inputs.
        size: SDGAInputSize.medium,
        label: label == null ? null : SDGALabel(label),
        hintText: hint,
        prefix: prefixText == null ? null : SDGAInputTextAffix(prefixText),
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
    this.label,
  });

  final String? label;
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
    // Western digits whatever the locale, like the pickers it opens.
    const SDGAGregorianCalendarDelegate delegate =
        SDGAGregorianCalendarDelegate();
    final String text;
    if (widget.isRange) {
      final DateTimeRange? range = widget.range;
      text = range == null
          ? ''
          : '${delegate.formatCompactDate(range.start, localizations)} – '
                '${delegate.formatCompactDate(range.end, localizations)}';
    } else {
      final DateTime? date = widget.date;
      text = date == null
          ? ''
          : delegate.formatCompactDate(date, localizations);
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
        label: widget.label == null ? null : SDGALabel(widget.label!),
        hintText:
            widget.hintText ??
            const SDGAGregorianCalendarDelegate().dateHelpText(localizations),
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

class _DateFromTo extends StatelessWidget {
  const _DateFromTo({
    required this.start,
    required this.end,
    required this.onStartChanged,
    required this.onEndChanged,
    required this.firstDate,
    required this.lastDate,
    required this.startLabel,
    required this.endLabel,
    required this.hintText,
  });

  final DateTime? start;
  final DateTime? end;
  final ValueChanged<DateTime>? onStartChanged;
  final ValueChanged<DateTime>? onEndChanged;
  final DateTime firstDate;
  final DateTime lastDate;
  final String? startLabel;
  final String? endLabel;
  final String? hintText;

  @override
  Widget build(BuildContext context) {
    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );
    // Each picker stops at the other date, so the two can't cross.
    final DateTime? start = this.start;
    final DateTime? end = this.end;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SDGANumbers.spacingLG,
      children: [
        _DateField(
          label: startLabel ?? localizations.dateRangeStartLabel,
          date: start,
          onDateChanged: onStartChanged,
          firstDate: firstDate,
          lastDate: end != null && end.isBefore(lastDate) ? end : lastDate,
          hintText: hintText,
        ),
        _DateField(
          label: endLabel ?? localizations.dateRangeEndLabel,
          date: end,
          onDateChanged: onEndChanged,
          firstDate: start != null && start.isAfter(firstDate)
              ? start
              : firstDate,
          lastDate: lastDate,
          hintText: hintText,
        ),
      ],
    );
  }
}

// Converts Arabic (٠-٩), Persian (۰-۹) and full-width digits to Western
// digits, and the Arabic decimal separator `٫` to `.`, so the min/max strings
// can be parsed with num.tryParse. Each character maps to one character, so
// the selection doesn't move.

bool _isGroupSeparator(int unit) =>
    unit == 0x2C || unit == 0x066C; // , and ARABIC THOUSANDS SEPARATOR

String _removeGroupSeparators(String text) => String.fromCharCodes(
  text.codeUnits.where((int unit) => !_isGroupSeparator(unit)),
);

// A leading minus and the digits of the whole part of a number.
final RegExp _wholePart = RegExp(r'^(-?)([0-9]+)');

// Groups the whole part of the number at the start of [text] with commas:
// "1500000.5" becomes "1,500,000.5". Other text is kept as it is.
String _groupThousands(String text) {
  text = _removeGroupSeparators(text);
  final RegExpMatch? match = _wholePart.firstMatch(text);
  if (match == null) return text;
  final String digits = match.group(2)!;
  final StringBuffer buffer = StringBuffer(match.group(1)!);
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  buffer.write(text.substring(match.end));
  return buffer.toString();
}

// Maps [offset] in [from] to the offset in [to] that has as many
// characters other than group separators before it.
int _mapOffset(String from, String to, int offset) {
  if (offset < 0) return offset;
  int kept = 0;
  for (int i = 0; i < offset && i < from.length; i++) {
    if (!_isGroupSeparator(from.codeUnitAt(i))) kept++;
  }
  int index = 0;
  while (index < to.length && kept > 0) {
    if (!_isGroupSeparator(to.codeUnitAt(index))) kept--;
    index++;
  }
  return index;
}

// Removes the group separators of a textRange field with groupThousands, so
// the app's formatters see a plain number. Deleting a separator alone (with
// backspace or delete, which would put it straight back) deletes the digit
// beyond it instead.
class _RemoveGroupSeparatorsFormatter extends TextInputFormatter {
  const _RemoveGroupSeparatorsFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String text = newValue.text;
    TextSelection selection = newValue.selection;
    final String old = oldValue.text;
    if (old.length == text.length + 1 &&
        oldValue.selection.isCollapsed &&
        selection.isCollapsed) {
      final int at = selection.baseOffset;
      final bool removedSeparator =
          at >= 0 &&
          at < old.length &&
          _isGroupSeparator(old.codeUnitAt(at)) &&
          old.substring(0, at) == text.substring(0, at) &&
          old.substring(at + 1) == text.substring(at);
      if (removedSeparator) {
        if (oldValue.selection.baseOffset == at + 1 && at > 0) {
          // Backspace after the separator: delete the digit before it.
          text = text.substring(0, at - 1) + text.substring(at);
          selection = TextSelection.collapsed(offset: at - 1);
        } else if (oldValue.selection.baseOffset == at && at < text.length) {
          // Delete before the separator: delete the digit after it.
          text = text.substring(0, at) + text.substring(at + 1);
        }
      }
    }
    final String plain = _removeGroupSeparators(text);
    if (plain == newValue.text && selection == newValue.selection) {
      return newValue;
    }
    return TextEditingValue(
      text: plain,
      selection: selection.copyWith(
        baseOffset: _mapOffset(text, plain, selection.baseOffset),
        extentOffset: _mapOffset(text, plain, selection.extentOffset),
      ),
    );
  }
}

// Groups the whole part of the number in a textRange field with commas,
// keeping the cursor beside the same digit.
class _GroupThousandsFormatter extends TextInputFormatter {
  const _GroupThousandsFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final String text = newValue.text;
    final String grouped = _groupThousands(text);
    if (grouped == text) return newValue;
    final TextSelection selection = newValue.selection;
    return TextEditingValue(
      text: grouped,
      selection: selection.copyWith(
        baseOffset: _mapOffset(text, grouped, selection.baseOffset),
        extentOffset: _mapOffset(text, grouped, selection.extentOffset),
      ),
    );
  }
}
