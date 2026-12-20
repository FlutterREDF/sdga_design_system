import 'package:example/example.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

List<SDGAFilterOption<String>> _cities(AppLocalizations l10n) => [
  SDGAFilterOption(value: 'riyadh', label: l10n.cityRiyadh, count: 22),
  SDGAFilterOption(value: 'jeddah', label: l10n.cityJeddah, count: 18),
  SDGAFilterOption(value: 'makkah', label: l10n.cityMakkah, count: 9),
  SDGAFilterOption(value: 'madinah', label: l10n.cityMadinah, count: 7),
  SDGAFilterOption(value: 'dammam', label: l10n.cityDammam, count: 5),
  SDGAFilterOption(
    value: 'abha',
    label: l10n.cityAbha,
    count: 0,
    enabled: false,
  ),
];

List<SDGAFilterOption<String>> _sorts(AppLocalizations l10n) => [
  SDGAFilterOption(value: 'newest', label: l10n.filtrationSortNewest),
  SDGAFilterOption(value: 'oldest', label: l10n.filtrationSortOldest),
  SDGAFilterOption(value: 'mostViewed', label: l10n.filtrationSortMostViewed),
];

List<SDGAFilterOption<String>> _statuses(AppLocalizations l10n) => [
  SDGAFilterOption(value: 'open', label: l10n.filtrationStatusOpen),
  SDGAFilterOption(value: 'inReview', label: l10n.filtrationStatusInReview),
  SDGAFilterOption(value: 'closed', label: l10n.filtrationStatusClosed),
];

List<SDGAFilterOption<String>> _topics(AppLocalizations l10n) => [
  SDGAFilterOption(value: 'health', label: l10n.filtrationTopicHealth),
  SDGAFilterOption(value: 'education', label: l10n.filtrationTopicEducation),
  SDGAFilterOption(value: 'transport', label: l10n.filtrationTopicTransport),
  SDGAFilterOption(value: 'housing', label: l10n.filtrationTopicHousing),
];

List<SDGAFilterOption<String>> _ratings(AppLocalizations l10n) => [
  SDGAFilterOption(
    value: 'highest',
    label: l10n.filtrationRatingHighest,
    count: 22,
  ),
  SDGAFilterOption(
    value: 'lowest',
    label: l10n.filtrationRatingLowest,
    count: 22,
  ),
];

/// The label of the option with [value] in [options].
String _labelOf(List<SDGAFilterOption<String>> options, String value) =>
    options.firstWhere((option) => option.value == value).label;

const RangeValues _fullRange = RangeValues(0, 100);

/// The applied price filter's label, or null when neither limit is a number.
///
/// "⃁ 100–500" (the limits swapped when typed the wrong way round),
/// "⃁ 100+" with only a minimum, and "Up to ⃁ 500" with only a maximum. The
/// Riyal sign stays on the left of the numbers in both languages: each amount
/// is one left-to-right isolate (U+2066 … U+2069), so an Arabic chip doesn't
/// reorder the sign and the numbers.
String? priceRangeLabel(AppLocalizations l10n, String min, String max) {
  num? minValue = num.tryParse(min);
  num? maxValue = num.tryParse(max);
  if (minValue != null && maxValue != null) {
    if (minValue > maxValue) (minValue, maxValue) = (maxValue, minValue);
    return SDGAAmount.formatRangeWithSymbol(minValue, maxValue);
  }
  if (minValue != null) {
    return SDGALtrText.isolate(
      '${SDGARiyal.symbol}\u00A0${SDGAAmount.format(minValue)}+',
    );
  }
  if (maxValue != null) {
    return l10n.filtrationPriceUpTo(SDGAAmount.formatWithSymbol(maxValue));
  }
  return null;
}

/// The filter values. The page keeps the applied ones, and the panel edits a
/// copy (the draft) until "Apply" is pressed.
class _Filters {
  Set<String> cities = {};
  String? sort;
  String? status;
  Set<String> tags = {};
  RangeValues score = _fullRange;
  String minPrice = '';
  String maxPrice = '';
  DateTime? date;
  DateTime? from;
  DateTime? to;
  String? rating;
  double stars = 0;

  _Filters copy() => _Filters()
    ..cities = Set.of(cities)
    ..sort = sort
    ..status = status
    ..tags = Set.of(tags)
    ..score = score
    ..minPrice = minPrice
    ..maxPrice = maxPrice
    ..date = date
    ..from = from
    ..to = to
    ..rating = rating
    ..stars = stars;

  int get count =>
      cities.length +
      tags.length +
      [sort, status, date, from, to, rating].whereType<Object>().length +
      (score != _fullRange ? 1 : 0) +
      (num.tryParse(minPrice) != null || num.tryParse(maxPrice) != null
          ? 1
          : 0) +
      (stars > 0 ? 1 : 0);
}

enum _Presentation { automatic, bottomSheet, anchored }

class FiltrationPage extends BaseComponentsPage {
  const FiltrationPage({super.key});

  @override
  State<FiltrationPage> createState() => _FiltrationPageState();
}

class _FiltrationPageState extends BaseComponentsPageState<FiltrationPage> {
  _Filters _applied = _Filters()
    ..cities = {'riyadh', 'jeddah'}
    ..minPrice = '100'
    ..maxPrice = '500';
  SDGAFilterPlacement _placement = SDGAFilterPlacement.start;
  _Presentation _presentation = _Presentation.automatic;
  bool _inlinePanel = false;
  bool _search = true;
  bool _collapse = true;

  // The panel shown inline edits this draft directly.
  late _Filters _inlineDraft = _applied.copy();

  @override
  bool get wrapWithFill => false;

  Future<void> _openFilters(BuildContext buttonContext) async {
    _Filters draft = _applied.copy();
    await showSDGAFilterPanel<void>(
      context: buttonContext,
      placement: _placement,
      asBottomSheet: switch (_presentation) {
        _Presentation.automatic => null,
        _Presentation.bottomSheet => true,
        _Presentation.anchored => false,
      },
      builder: (context, setSheetState) => _buildPanel(
        draft,
        update: (change) => setSheetState(() => change(draft)),
        onApply: () {
          setState(() => _applied = draft);
          Navigator.pop(context);
        },
        onClear: () => setSheetState(() => draft = _Filters()),
      ),
    );
  }

  SDGAFilterPanel _buildPanel(
    _Filters filters, {
    required void Function(void Function(_Filters filters) change) update,
    required VoidCallback onApply,
    required VoidCallback onClear,
  }) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return SDGAFilterPanel(
      title: Text(l10n.filtrationTitle),
      applyLabel: Text(l10n.filtrationApply(filters.count)),
      onApply: onApply,
      clearLabel: Text(l10n.filtrationClear),
      onClear: onClear,
      sections: [
        SDGAFilterSection<String>.checkboxes(
          title: l10n.filtrationCity,
          summary: '(${l10n.filtrationSelectedCount(filters.cities.length)})',
          options: _cities(l10n),
          values: filters.cities,
          onChanged: (value) => update((f) => f.cities = value),
          searchHintText: _search ? l10n.filtrationSearchHint : null,
          collapsedCount: _collapse ? 3 : null,
        ),
        SDGAFilterSection<String>.singleSelect(
          title: l10n.filtrationSort,
          options: _sorts(l10n),
          value: filters.sort,
          toggleable: true,
          onChanged: (value) => update((f) => f.sort = value),
        ),
        SDGAFilterSection<String>.radio(
          title: l10n.filtrationStatus,
          options: _statuses(l10n),
          value: filters.status,
          toggleable: true,
          onChanged: (value) => update((f) => f.status = value),
        ),
        SDGAFilterSection<String>.chips(
          title: l10n.filtrationTopics,
          options: _topics(l10n),
          values: filters.tags,
          onChanged: (value) => update((f) => f.tags = value),
        ),
        SDGAFilterSection.rangeSlider(
          title: l10n.filtrationScore,
          values: filters.score,
          min: _fullRange.start,
          max: _fullRange.end,
          divisions: 20,
          valueFormatter: (value) => value.round().toString(),
          onChanged: (value) => update((f) => f.score = value),
        ),
        SDGAFilterSection.textRange(
          title: l10n.filtrationPrice,
          start: filters.minPrice,
          end: filters.maxPrice,
          startLabel: l10n.filtrationPriceMin,
          endLabel: l10n.filtrationPriceMax,
          startHintText: '0',
          endHintText: '10,000',
          // 1,500,000 while typing; the values stay plain numbers.
          groupThousands: true,
          // Digits and a decimal point only (Arabic digits are converted
          // before this runs).
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          ],
          onStartChanged: (value) => update((f) => f.minPrice = value),
          onEndChanged: (value) => update((f) => f.maxPrice = value),
          // The Riyal sign stays left of the number in both languages.
          prefixText: rtl ? null : SDGARiyal.symbol,
          suffixText: rtl ? SDGARiyal.symbol : null,
        ),
        SDGAFilterSection.date(
          title: l10n.filtrationDate,
          value: filters.date,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          onChanged: (value) => update((f) => f.date = value),
        ),
        // New in 2.0.2: either end may be left open.
        SDGAFilterSection.dateFromTo(
          title: l10n.filtrationPeriod,
          start: filters.from,
          end: filters.to,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          onStartChanged: (value) => update((f) => f.from = value),
          onEndChanged: (value) => update((f) => f.to = value),
        ),
        SDGAFilterSection<String>.singleSelect(
          title: l10n.filtrationRating,
          options: _ratings(l10n),
          value: filters.rating,
          toggleable: true,
          onChanged: (value) => update((f) => f.rating = value),
        ),
        SDGAFilterSection(
          title: l10n.filtrationStars,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: SDGARatingBar(
              value: filters.stars,
              allowFractions: false,
              onChanged: (value) => update((f) => f.stars = value),
            ),
          ),
        ),
      ],
    );
  }

  // A made-up result total: fewer results with each applied filter.
  static const int _pageSize = 20;
  int _page = 1;
  int get _total => (120 - 17 * _applied.count).clamp(0, 120);
  int get _pageCount => (_total / _pageSize).ceil();
  int get _currentPage => _page.clamp(1, _pageCount < 1 ? 1 : _pageCount);

  ({int first, int last, int total}) _resultRange() {
    if (_total == 0) return (first: 0, last: 0, total: 0);
    final int first = (_currentPage - 1) * _pageSize + 1;
    final int last = (first + _pageSize - 1).clamp(first, _total);
    return (first: first, last: last, total: _total);
  }

  List<SDGAAppliedFilter> _appliedFilters() {
    final _Filters f = _applied;
    SDGAAppliedFilter chip(String label, void Function() remove) =>
        SDGAAppliedFilter(
          key: ValueKey(label),
          label: Text(label),
          deleteButtonTooltipMessage: l10n.filtrationRemove(label),
          onDeleted: () => setState(remove),
        );
    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );
    return [
      for (final city in f.cities)
        chip(_labelOf(_cities(l10n), city), () => f.cities.remove(city)),
      if (f.sort != null)
        chip(_labelOf(_sorts(l10n), f.sort!), () => f.sort = null),
      if (f.status != null)
        chip(_labelOf(_statuses(l10n), f.status!), () => f.status = null),
      for (final tag in f.tags)
        chip(_labelOf(_topics(l10n), tag), () => f.tags.remove(tag)),
      if (f.score != _fullRange)
        chip(
          l10n.filtrationScoreChip(f.score.start.round(), f.score.end.round()),
          () => f.score = _fullRange,
        ),
      if (priceRangeLabel(l10n, f.minPrice, f.maxPrice) case final price?)
        chip(price, () {
          f.minPrice = '';
          f.maxPrice = '';
        }),
      if (f.date != null)
        chip(
          // dd/MM/yyyy with Western digits, like the date field of the filter
          // section.
          const SDGAGregorianCalendarDelegate().formatCompactDate(
            f.date!,
            localizations,
          ),
          () => f.date = null,
        ),
      // One chip per end, so each can be cleared on its own.
      if (f.from != null)
        chip(
          l10n.filtrationFromChip(SDGADateFormat.compact(f.from!)),
          () => f.from = null,
        ),
      if (f.to != null)
        chip(
          l10n.filtrationToChip(SDGADateFormat.compact(f.to!)),
          () => f.to = null,
        ),
      if (f.rating != null)
        chip(_labelOf(_ratings(l10n), f.rating!), () => f.rating = null),
      if (f.stars > 0)
        chip(l10n.filtrationStarsChip(f.stars.round()), () => f.stars = 0),
    ];
  }

  @override
  Widget buildContent() {
    final CrossAxisAlignment alignment = switch (_placement) {
      SDGAFilterPlacement.start => CrossAxisAlignment.start,
      SDGAFilterPlacement.center => CrossAxisAlignment.center,
      SDGAFilterPlacement.end => CrossAxisAlignment.end,
    };
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          SDGAFilterBar(
            placement: _placement,
            button: Builder(
              builder: (buttonContext) => SDGAFilterButton(
                focusNode: focusNode,
                activeCount: _applied.count,
                onPressed: () => _openFilters(buttonContext),
              ),
            ),
            appliedFilters: _appliedFilters(),
            // New in 2.0.2: the page on screen, announced when it changes.
            resultRange: _resultRange(),
          ),
          if (_pageCount > 1) ...[
            const SizedBox(height: SDGANumbers.spacingXL),
            SDGAPagination(
              size: SDGAWidgetSize.large,
              currentPage: _currentPage,
              totalPageCount: _pageCount,
              onPageChange: (page) => setState(() => _page = page),
            ),
          ],
          if (_inlinePanel) ...[
            const SizedBox(height: SDGANumbers.spacingXL),
            // A panel placed in the layout, as a side column would be on a
            // tablet. It scrolls inside its fixed height.
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320, maxHeight: 480),
              child: _buildPanel(
                _inlineDraft,
                update: (change) => setState(() => change(_inlineDraft)),
                onApply: () => setState(() => _applied = _inlineDraft.copy()),
                onClear: () => setState(() => _inlineDraft = _Filters()),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _placementLabel(SDGAFilterPlacement placement) => switch (placement) {
    SDGAFilterPlacement.start => l10n.filtrationPlacementStart,
    SDGAFilterPlacement.center => l10n.filtrationPlacementCenter,
    SDGAFilterPlacement.end => l10n.filtrationPlacementEnd,
  };

  String _presentationLabel(_Presentation presentation) =>
      switch (presentation) {
        _Presentation.automatic => l10n.filtrationPresentationAutomatic,
        _Presentation.bottomSheet => l10n.filtrationPresentationSheet,
        _Presentation.anchored => l10n.filtrationPresentationAnchored,
      };

  @override
  List<Widget> buildProperties() {
    return [
      buildFocusProperty(),
      buildSelectionProperty(
        title: l10n.filtrationPlacement,
        value: _placementLabel(_placement),
        values: SDGAFilterPlacement.values,
        getText: _placementLabel,
        onSelected: (item) => setState(() => _placement = item),
      ),
      buildSelectionProperty(
        title: l10n.filtrationPresentation,
        value: _presentationLabel(_presentation),
        values: _Presentation.values,
        getText: _presentationLabel,
        onSelected: (item) => setState(() => _presentation = item),
      ),
      _switch(l10n.filtrationSearchField, _search, (v) => _search = v),
      _switch(l10n.filtrationCollapse, _collapse, (v) => _collapse = v),
      buildSwitchProperty(
        title: l10n.filtrationInlinePanel,
        subtitle: l10n.filtrationInlinePanelHint,
        value: _inlinePanel,
        onChanged: (v) => setState(() {
          _inlinePanel = v;
          _inlineDraft = _applied.copy();
        }),
      ),
    ];
  }

  Widget _switch(String title, bool value, void Function(bool) update) {
    return buildSwitchProperty(
      title: title,
      value: value,
      onChanged: (v) => setState(() => update(v)),
    );
  }
}
