# Filtration reference (sdga_design_system)

Reference for the DGA "Filtration" family: `SDGAFilterPanel`, `SDGAFilterSection` (and its typed constructors), `SDGAFilterOption`, `SDGAFilterPlacement`, `showSDGAFilterPanel`, `SDGAFilterButton`, `SDGAFilterBar` and `SDGAAppliedFilter`. All signatures and defaults below come from `lib/src/widgets/filtration/*.dart`; the example app's `example/lib/components/filtration_page.dart` shows every section wired up.

```dart
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart'; // only if you pass your own icons
```

## Contents

1. [How the pieces fit](#1-how-the-pieces-fit)
2. [SDGAFilterOption](#2-sdgafilteroption)
3. [SDGAFilterSection](#3-sdgafiltersection)
4. [SDGAFilterPanel](#4-sdgafilterpanel)
5. [showSDGAFilterPanel and SDGAFilterPlacement](#5-showsdgafilterpanel-and-sdgafilterplacement)
6. [SDGAFilterButton](#6-sdgafilterbutton)
7. [SDGAFilterBar and SDGAAppliedFilter](#7-sdgafilterbar-and-sdgaappliedfilter)
8. [Recipe: a filterable list screen](#8-recipe-a-filterable-list-screen)
9. [Cross-cutting gotchas](#9-cross-cutting-gotchas)
10. [DGA usage](#10-dga-usage)

---

## 1. How the pieces fit

DGA describes three variants of one component: **Closed** (the filter button), **Opened** (the panel) and **Results** (the button with the applied filters as removable chips below it). In the package:

| DGA part | Widget |
|---|---|
| Filter button menu (icon, label, active count) | `SDGAFilterButton` |
| Closed / Results variant (button + applied filter chips) | `SDGAFilterBar` with `SDGAAppliedFilter`s |
| Opened variant (panel with sections, dividers, scroll bar, Apply / Clear) | `SDGAFilterPanel` |
| Each section (checkboxes, radio, single select, chips, range slider, input range, date, rating, swap placeholder) | `SDGAFilterSection` constructors |
| Opening the panel next to the button, or as a sheet on phones | `showSDGAFilterPanel` |
| Placement (left / centre / right) | `SDGAFilterPlacement` |

Everything is **controlled**. None of these widgets stores filter values: the screen keeps the applied filters, the panel edits a draft copy, and "Apply" commits the draft (see the recipe in §8).

## 2. SDGAFilterOption

**Use for** one choice inside a checkbox, radio, single-select or chip section.

```dart
const SDGAFilterOption<T>({
  required T value,        // must be unique within its section; reported to onChanged
  required String label,   // shown; also what the checkbox search matches
  int? count,              // shown after the label as " (22)" in texts.secondaryParagraph; hidden when null
  bool enabled = true,     // false keeps its place with the disabled colours
})
```

- It has value equality (`value`, `label`, `count`, `enabled`), so `const` lists of options are cheap to rebuild.
- `count` is formatted with `MaterialLocalizations.formatDecimal`, so it follows the app locale. A disabled option's count uses `globals.textDefaultDisabled`.
- Use `enabled: false` for an option with no results (count 0) rather than hiding it, so the list doesn't jump as other filters change.

## 3. SDGAFilterSection

**Use for** one titled group of filter controls inside an `SDGAFilterPanel`. Pick the constructor for the kind of filter. Every constructor takes `title` (a `String`, marked as a header for screen readers) and an optional `summary` shown after it in the secondary text colour, such as "(٢ محدد)".

```dart
// Custom content: the DGA "swap placeholder" slot (e.g. an SDGARatingBar).
const SDGAFilterSection({Key? key, required String title, String? summary, required Widget child})

// Several values from a list; optional search field and "show more".
SDGAFilterSection<T>.checkboxes({Key? key, required String title, String? summary,
  required List<SDGAFilterOption<T>> options,
  required Set<T> values,
  required ValueChanged<Set<T>>? onChanged,      // null => all disabled
  String? searchHintText,                        // non-null => search field above the options
  int? collapsedCount,                           // assert > 0
  Widget Function(int hiddenCount)? showMoreLabel, // default SDGALocalizations: "Show 3 more"
  Widget? showLessLabel})                        // default SDGALocalizations: "Show less"

// One value, as radio buttons.
SDGAFilterSection<T>.radio({Key? key, required String title, String? summary,
  required List<SDGAFilterOption<T>> options,
  required T? value, required ValueChanged<T?>? onChanged,
  bool toggleable = false})                      // true => picking the selected one again reports null

// One value, as a list with a check mark on the selected item
// (also DGA's "rating text based" section: Highest (22) / Lowest (22)).
SDGAFilterSection<T>.singleSelect({Key? key, required String title, String? summary,
  required List<SDGAFilterOption<T>> options,
  required T? value, required ValueChanged<T?>? onChanged,
  bool toggleable = false})

// Several values, as chips ("+" icon when unselected, "X" when selected).
SDGAFilterSection<T>.chips({Key? key, required String title, String? summary,
  required List<SDGAFilterOption<T>> options,
  required Set<T> values, required ValueChanged<Set<T>>? onChanged})

// A numeric range on an SDGARangeSlider (always SDGAWidgetSize.medium).
SDGAFilterSection.rangeSlider({Key? key, required String title, String? summary,
  required RangeValues values, required ValueChanged<RangeValues>? onChanged,
  ValueChanged<RangeValues>? onChangeEnd,
  double min = 0.0, double max = 1.0, int? divisions,
  String Function(double value)? valueFormatter,
  SemanticFormatterCallback? semanticFormatterCallback})

// Min and max typed in two text fields with a dash between them.
SDGAFilterSection.textRange({Key? key, required String title, String? summary,
  required String start, required String end,              // '' => no limit
  required ValueChanged<String>? onStartChanged,
  required ValueChanged<String>? onEndChanged,             // null => that field is disabled
  String? startLabel, String? endLabel,
  String? startHintText, String? endHintText,
  String? prefixText,                                      // shown at the start of both fields
  String? suffixText,                                      // e.g. 'كم', shown at the end of both fields
  TextInputType keyboardType = const TextInputType.numberWithOptions(decimal: true),
  List<TextInputFormatter>? inputFormatters,
  bool groupThousands = false})                             // since 2.0.0: shows 1,500,000 while typing

// A read-only date field; tapping it (or its calendar button) opens showSDGADatePicker.
SDGAFilterSection.date({Key? key, required String title, String? summary,
  required DateTime? value, required ValueChanged<DateTime>? onChanged,
  required DateTime firstDate, required DateTime lastDate,
  String? hintText})                     // null => 'dd/mm/yyyy'

// Same, opening showSDGADateRangePicker; shows "start – end".
SDGAFilterSection.dateRange({Key? key, required String title, String? summary,
  required DateTimeRange? value, required ValueChanged<DateTimeRange>? onChanged,
  required DateTime firstDate, required DateTime lastDate, String? hintText}) // null => 'dd/mm/yyyy'

// Since 2.0.2: a "from" and a "to" date field, stacked, either may be empty
// (an open-ended range). Each picker stops at the other date.
SDGAFilterSection.dateFromTo({Key? key, required String title, String? summary,
  required DateTime? start, required DateTime? end,
  required ValueChanged<DateTime>? onStartChanged, required ValueChanged<DateTime>? onEndChanged,
  required DateTime firstDate, required DateTime lastDate,
  String? startLabel, String? endLabel,  // null => localized "Start Date" / "End Date"
  String? hintText})
```

Use `dateRange` when both ends are required, and `dateFromTo` when either may be left open (everything since a date, or up to one), for example with one applied chip per end that clears just that end (rebuild with null).

What each section is built from:

| Constructor | Built from | Notes |
|---|---|---|
| `.checkboxes` | `SDGATextField` (search, `SDGAIconsStroke.search01` prefix) + `SDGACheckbox.layout` (small, neutral style) + a transparent medium `SDGAButton` for show more/less | Search is case-insensitive `contains` on `label`. While a search is typed every match shows (no collapsing). `showMoreLabel` gets the number of hidden options. The search text and the expanded flag are the section's own state. |
| `.radio` | Flutter `RadioGroup<T>` + `SDGARadio.layout` | Needs the Flutter `RadioGroup` API (in the package minimum). |
| `.singleSelect` | `SDGAListTile` rows with a `SDGAIconsStroke.tick02` check mark at the end | Announced like a radio: checked / unchecked in a mutually exclusive group. |
| `.chips` | `SDGAChip` (medium, `onSelected`) in a `Wrap` with 16 px gaps | The count is part of the chip label: "الصحة (12)". |
| `.rangeSlider` | `SDGARangeSlider(size: SDGAWidgetSize.medium)` ([forms.md §18](forms.md#18-sdgaslider-and-sdgarangeslider)) | No `labels` (drag bubble), `labelText` or `helperText`; the section title is the visible label. `showValues` is on, so format with `valueFormatter`. Screen readers hear each thumb as "title: value" (e.g. "السعر: 500"), unless you pass `semanticFormatterCallback`. |
| `.textRange` | Two `SDGATextField`s with `SDGALabel` labels and an `SDGAInputTextAffix` suffix | Values are raw strings; the section keeps its own controllers and follows `start`/`end` when the parent changes them (so Clear empties the fields). |
| `.date` / `.dateRange` | A read-only `SDGATextField` with a transparent small `SDGAButton.icon` (`SDGAIconsStroke.calendar04`) as suffix | Dates show as `dd/MM/yyyy` (e.g. `18/12/2026`) with Western digits under any locale (`SDGAGregorianCalendarDelegate().formatCompactDate`, [dates.md §12](dates.md#12-western-vs-eastern-arabic-digits)); not configurable. The calendar button is focusable, so keyboard users can open the picker. See [dates.md §3–4](dates.md#3-showsdgadatepicker--sdgadatepickerdialog). |
| default | your `child` | DGA's "swap placeholder". |

```dart
SDGAFilterSection<String>.checkboxes(
  title: 'المدينة',
  summary: '(${draft.cities.length} محدد)',
  options: const [
    SDGAFilterOption(value: 'riyadh', label: 'الرياض', count: 22),
    SDGAFilterOption(value: 'jeddah', label: 'جدة', count: 18),
    SDGAFilterOption(value: 'makkah', label: 'مكة المكرمة', count: 9),
    SDGAFilterOption(value: 'abha', label: 'أبها', count: 0, enabled: false),
  ],
  values: draft.cities,
  onChanged: (v) => update(() => draft.cities = v),
  searchHintText: 'ابحث عن مدينة',
  collapsedCount: 5,
  showMoreLabel: (n) => Text('عرض $n أخرى'),
  showLessLabel: const Text('عرض أقل'),
)

SDGAFilterSection.rangeSlider(
  title: 'السعر',
  values: draft.price,
  min: 0, max: 1000, divisions: 20,
  valueFormatter: (v) => SDGAAmount.formatWithSymbol(v.round()),   // "⃁ 200"
  onChanged: (v) => update(() => draft.price = v),
)

SDGAFilterSection(
  title: 'التقييم الأدنى',
  child: Align(
    alignment: AlignmentDirectional.centerStart,
    child: SDGARatingBar(value: draft.stars, allowFractions: false,
        onChanged: (v) => update(() => draft.stars = v)),
  ),
)
```

**Gotchas**
- Controlled: each section shows the values it's given. Without a rebuild after `onChanged`, nothing changes on screen. Inside `showSDGAFilterPanel` that rebuild must come from the builder's `setState` (§5).
- `onChanged: null` disables the whole section; `SDGAFilterOption.enabled: false` disables one option.
- `.checkboxes`, `.radio`, `.singleSelect` and `.chips` use `ValueKey(option.value)` per option, so option values must be unique (duplicate keys throw).
- **`groupThousands: true`** (since 2.0.0) for prices and other large numbers: the fields show the whole part grouped with commas as it's typed ("1,500,000", "15,000.5", Western digits), the cursor stays beside the digit it was next to, and backspace on a comma deletes the digit before it. `start`/`end` and the reported strings stay plain ("1500000"), so `num.tryParse` still works and the applied-filter chips format them as before. A typed `,` (or `٬`) is dropped as a separator, so the decimal separator is `.` or `٫`. Your `inputFormatters` see the number without commas (`digitsOnly`, `LengthLimitingTextInputFormatter(7)` count digits only). Off by default: a year range ("2015"–"2020") or codes must not be grouped. Screen readers read the grouped number ("1,500,000" as one million five hundred thousand).
- `.textRange` does no parsing or validation. It converts Arabic (٠-٩), Persian (۰-۹) and full-width digits and the Arabic decimal separator `٫` to Western digits and `.` as they're typed, so `num.tryParse` works on the reported strings; anything else (letters, a second separator) reaches the parent as typed, so still parse defensively. Your own `inputFormatters` run after the digit conversion. Pass `startLabel`/`endLabel` ("من" / "إلى") so each field has an accessible name.
- `.date`/`.dateRange` have no clear button of their own. Clear them with the panel's Clear button or the applied-filter chip.
- The range slider gets no label of its own; screen readers hear the formatted values. Make `valueFormatter` (or `semanticFormatterCallback`) produce self-explanatory text such as "٢٠٠ كم". For amounts, pass `semanticFormatterCallback: (v) => SDGAAmount.semanticsLabelOf(context, v.round())` so it reads "200 ريال سعودي" rather than the sign.
- Amounts in `.textRange`: the Riyal sign stays on the left of the number in both languages ([actions-and-display.md §28](actions-and-display.md#28-sdgaamount-and-the-riyal-sign)). The start of a field is the left in English and the end is the left in Arabic, so pass it by direction:
  ```dart
  final bool rtl = Directionality.of(context) == TextDirection.rtl;
  SDGAFilterSection.textRange(
    title: 'الرسوم', start: f.min, end: f.max, /* … */
    prefixText: rtl ? null : SDGARiyal.symbol,
    suffixText: rtl ? SDGARiyal.symbol : null,
  )
  ```
  The applied-filter chip for the range is `SDGAAmount.formatRangeWithSymbol(min, max)` ("⃁ 100–500").
- The checkbox search field has only a hint, no label. Keep `searchHintText` descriptive ("ابحث عن مدينة").
- Sections can be any widget in `SDGAFilterPanel.sections`; the default constructor is the way to keep the DGA title style and spacing for custom content.

## 4. SDGAFilterPanel

**Use for** the opened filter panel: a list of sections separated by `SDGADivider`s, with an optional footer holding Apply (primary brand button) and Clear (secondary button). Show it with `showSDGAFilterPanel` (§5) or place it directly in a layout, for example as a 320 px side column on a tablet or desktop.

```dart
const SDGAFilterPanel({Key? key,
  required List<Widget> sections,      // usually SDGAFilterSections; a divider between each pair
  Widget? title,                        // only shown as the bottom-sheet title (§5)
  Widget? applyLabel, VoidCallback? onApply,   // label defaults to "Apply" / "تطبيق" when onApply is set
  Widget? clearLabel, VoidCallback? onClear,   // label defaults to "Clear" / "مسح" when onClear is set
  bool elevated = false,                // DGA "Overlay" variant: SDGAShadows.shadowXL
  int? resultCount})                    // since 2.0.0: default apply label "Show results (12)" / "عرض النتائج (12)"
```

| Param | Notes |
|---|---|
| `title` | The panel itself has no header, as in DGA. The title is only used by the bottom sheet on phones (`SDGAModal` header with a close button). Always pass one if the panel may be shown as a sheet. |
| `applyLabel` / `clearLabel` | A button shows when its label or its callback is set, and the footer when either button does. A label whose callback is null shows a disabled button. Without a label the text comes from `SDGALocalizations` ("Apply"/"Clear", "تطبيق"/"مسح" in Arabic). Prefer a specific label with the result count: "تطبيق الفلاتر (٩)". |
| `resultCount` | Since 2.0.0. The number of results the draft leads to; without an `applyLabel`, the apply button reads "Show results (1,250)" / "عرض النتائج (1,250)" (`SDGALocalizations.filterShowResultsLabel`, formatted with `formatDecimal`). For a paged list, pass the server's count for the draft, not the loaded items. Ignored when `applyLabel` is set. |
| `elevated` | Adds `shadowXL`. The anchored panel from `showSDGAFilterPanel` is always elevated; a panel placed in the layout usually isn't. |

Layout:
- Outside a sheet the panel has a white background (`backgrounds.white`), a 1 px `borders.neutralPrimary` border, `radiusSmall` corners and 8 px inner padding; the footer has a top border and 8 px padding.
- The sections scroll inside a `RawScrollbar` with an always-visible 8 px thumb (`forms.textareaScrollbarBar`) when the panel is shorter than its content. The footer stays visible.
- In a parent with unbounded height (a `ListView`, `SingleChildScrollView`) the panel is as tall as its content. To get the scrolling behaviour, give it a bounded height (`SizedBox(height: ...)`, `Expanded`).
- Footer buttons sit in a `Wrap(alignment: spaceBetween)`: they move to two lines with large text, and a label wider than the panel scales down instead of overflowing.
- The panel adds its own transparent `Material` and a `textMediumRegular` default text style.

```dart
// A side column on a wide screen: edits a page-level draft with the page's
// setState and applies with the button. _sections is from the recipe in §8.
SizedBox(
  width: 320,
  child: SDGAFilterPanel(
    sections: _sections(_draft, setState),
    applyLabel: Text('تطبيق الفلاتر (${_draft.count})'),
    onApply: () => setState(() => _applied = _draft.copy()),
    clearLabel: const Text('مسح الفلاتر'),
    onClear: () => setState(() => _draft = Filters()),
  ),
)
```

## 5. showSDGAFilterPanel and SDGAFilterPlacement

**Use for** opening the panel from the filter button: a bottom sheet on phones, a panel anchored to the button on wider windows.

```dart
Future<T?> showSDGAFilterPanel<T>({
  required BuildContext context,          // the filter button's context (see below)
  required StatefulWidgetBuilder builder, // (BuildContext context, StateSetter setState) => SDGAFilterPanel
  SDGAFilterPlacement placement = SDGAFilterPlacement.start,
  bool? asBottomSheet,                    // null => sheet when the window is < 600 px wide
  bool useRootNavigator = false,
  String? semanticsLabel,                 // anchored panel's screen-reader name
})

enum SDGAFilterPlacement { start, center, end }  // start = left in LTR, right in RTL
```

Presentation:
- **Bottom sheet** (`asBottomSheet: true`, or null and `MediaQuery.sizeOf(context).width < 600`): shown with `showSDGAModal` inside an `SDGAModal` whose header shows `SDGAFilterPanel.title` and a close button. The sections scroll under the header (the sheet's scroll controller is wired up for you) and the footer stays at the bottom above the safe area. Drag, barrier tap and the close button dismiss it, as for any `showSDGAModal` ([overlays-and-feedback.md §7](overlays-and-feedback.md#7-showsdgamodal)).
- **Anchored panel**: a `PopupRoute` with a transparent barrier. The panel is 320 px wide (narrower if the window is), elevated, 8 px from the button and at least 16 px from the window edges. It opens below the button, or above it when it doesn't fit below and there is more room above. Its max height is the larger of those two spaces; the sections scroll within it. `placement` lines it up with the button's start edge, centre or end edge, mirrored in RTL. Tapping outside or pressing Escape closes it. It fades in over 150 ms, and appears instantly when `MediaQuery.disableAnimations` is on. While it is open it follows the button when the window is resized or the page lays out again. It closes, as a tap outside would, when the button is removed or (unless `asBottomSheet: false`) when the window gets narrower than 600 px; the filter values belong to you, so nothing is lost, and opening it again gives the sheet. Screen readers announce it as a named route: `semanticsLabel`, defaulting to `SDGALocalizations.filterPanelLabel` ("Filters", "عوامل التصفية" in Arabic; the bottom sheet is announced by its title).
- The future completes with the value passed to `Navigator.pop`, or null when dismissed.

```dart
Builder(
  builder: (buttonContext) => SDGAFilterButton(
    label: const Text('تصفية'),
    activeCount: _applied.count,
    onPressed: () => _openFilters(buttonContext),
  ),
)
```

**Gotchas**
- **Pass the button's own context**, from a `Builder` around the button (as above). The anchored panel is positioned from `context.findRenderObject()` and re-reads it after every frame; the page's context would anchor it to the whole page.
- **The panel lives in a new route.** It doesn't rebuild when the page calls `setState`. Update values with the builder's `setState` (the `StateSetter`), and keep the draft in a variable declared *outside* the builder, so it survives the builder's rebuilds (see §8).
- Use the builder's `context` for `Navigator.pop(context)`. It is the route's context in both presentations.
- Use the same `placement` for `SDGAFilterBar` and `showSDGAFilterPanel` so the panel opens on the side where the button sits.
- Don't wrap the returned panel in your own scroll view or `SDGAModal`; the function does that for the sheet.
- The anchored panel needs an `Overlay` (any `MaterialApp`/`Navigator`). The sheet needs what `showSDGAModal` needs.

## 6. SDGAFilterButton

**Use for** the DGA filter button menu: a filter icon, a label and the active filter count, for example "تصفية (٣)". It is an `SDGAButton.menu`, so it has the automatic trailing chevron.

```dart
const SDGAFilterButton({Key? key,
  Widget? label,                         // default SDGALocalizations: Text('Filter') / Text('تصفية')
  required VoidCallback? onPressed,      // null => disabled
  int activeCount = 0,                   // assert >= 0; shown as " (3)" after the label; hidden when 0
  Widget? icon,                          // default Icon(SDGAIconsStroke.filter)
  SDGAButtonStyle style = SDGAButtonStyle.primaryNeutral,  // DGA "Neutral" menu button
  SDGAWidgetSize size = SDGAWidgetSize.large,
  FocusNode? focusNode, bool autofocus = false})
```

- The count is formatted with `MaterialLocalizations.formatDecimal` and is part of the button's label, so screen readers read "تصفية (٣)" together. The label is a live region, so a change in the count is announced.
- Count *applied* filters, not the draft. One chip in the bar usually counts as one filter, so `activeCount` should equal `appliedFilters.length`.
- There is no expanded/collapsed state (`aria-expanded` in DGA); it is not exposed by the package.

## 7. SDGAFilterBar and SDGAAppliedFilter

**Use for** the Closed and Results variants: the filter button with the applied filters below it as removable chips.

```dart
const SDGAFilterBar({Key? key,
  required Widget button,                               // usually an SDGAFilterButton
  List<SDGAAppliedFilter> appliedFilters = const [],    // chip row hidden when empty
  SDGAFilterPlacement placement = SDGAFilterPlacement.start,
  int? resultCount,                                     // since 2.0.0: "12 results" below the chips; hidden when null
  ({int first, int last, int total})? resultRange})     // since 2.0.2: "Showing 1–20 of 120"; pass one or the other

const SDGAAppliedFilter({
  Key? key,                              // give each a ValueKey, so focus survives removals
  required Widget label,                 // e.g. Text('الرياض')
  required VoidCallback onDeleted,       // parent removes the filter and rebuilds
  String? deleteButtonTooltipMessage})   // default MaterialLocalizations.deleteButtonTooltip
```

- Each applied filter is an `SDGAChip(selected: true, rounded: false, onDeleted: ...)`, brand style, large size ([actions-and-display.md §5](actions-and-display.md#5-sdgachip)). The chips sit 16 px below the button in a `Wrap` with 8 px gaps.
- `placement` aligns both the button and the chips: start, centre or end of the bar's column.
- The bar is a `Column(mainAxisSize: min)`; it doesn't add padding or a "Clear all" link. Add a separate `SDGALink`/`SDGAButton` for "مسح الكل" if you need one.
- Removing a chip should apply immediately (update the applied filters and the results), with no Apply step.
- Pass `deleteButtonTooltipMessage: 'إزالة الرياض'` so the delete button announces which filter it removes, not just "Delete".
- `resultCount` (since 2.0.0) shows the number of results 16 px below the chips (or the button), as "12 results" / "12 نتيجة" ("No results" / "لا توجد نتائج" for 0; `SDGALocalizations.filterResultCountLabel`, formatted with `formatDecimal`, `textSmallRegular` in `texts.secondaryParagraph`). It is a live region, so the new count is announced when the filters change. For a list you filter yourself pass `results.length`; for a **paged list pass the server's total** for the applied filters (every page), not the items loaded so far. Pass null to hide it (e.g. while the first page loads).
- `resultRange` (since 2.0.2) is for numbered pages (with `SDGAPagination`): `(first: 21, last: 40, total: 120)` shows "Showing 21–40 of 120" / "عرض 21–40 من 120" (`SDGALocalizations.filterResultRangeLabel`) in the same place and style, also a live region, so a page change is announced too. `first` and `last` count from 1; a `total` of 0 shows "No results". Pass `resultCount` or `resultRange`, not both, and don't add the range as text of your own.

## 8. Recipe: a filterable list screen

State ownership:
- The **screen** owns the *applied* filters (one object with a `copy()` method) and derives the results from them in `build` (or requests them from the server when they change).
- The **panel** edits a *draft*: a copy taken when it opens. The draft lives in a local variable of the open function, outside the builder, and is updated with the builder's `setState`.
- **Apply** commits the draft to the screen (`setState`) and closes the panel. **Clear** resets the draft to empty; it doesn't close or apply. Dismissing the panel without Apply discards the draft.
- **Removing a chip** in the bar changes the applied filters directly.

```dart
class RequestFilters {
  Set<String> types = {};
  String? status;
  DateTimeRange? period;
  RangeValues fee = const RangeValues(0, 500);

  static const RangeValues fullFee = RangeValues(0, 500);

  RequestFilters copy() => RequestFilters()
    ..types = Set.of(types)
    ..status = status
    ..period = period
    ..fee = fee;

  int get count =>
      types.length + (status != null ? 1 : 0) + (period != null ? 1 : 0) +
      (fee != fullFee ? 1 : 0);

  bool matches(ServiceRequest r) =>
      (types.isEmpty || types.contains(r.type)) &&
      (status == null || r.status == status) &&
      (period == null || (!r.date.isBefore(period!.start) && !r.date.isAfter(period!.end))) &&
      r.fee >= fee.start && r.fee <= fee.end;
}

class RequestsScreen extends StatefulWidget {
  const RequestsScreen({super.key, required this.requests});
  final List<ServiceRequest> requests;
  @override
  State<RequestsScreen> createState() => _RequestsScreenState();
}

class _RequestsScreenState extends State<RequestsScreen> {
  RequestFilters _applied = RequestFilters();

  static const _types = [
    SDGAFilterOption(value: 'passport', label: 'جواز السفر'),
    SDGAFilterOption(value: 'license', label: 'رخصة القيادة'),
    SDGAFilterOption(value: 'residence', label: 'الإقامة'),
  ];
  static const _statuses = [
    SDGAFilterOption(value: 'open', label: 'قيد المعالجة'),
    SDGAFilterOption(value: 'done', label: 'مكتمل'),
    SDGAFilterOption(value: 'rejected', label: 'مرفوض'),
  ];

  List<Widget> _sections(RequestFilters f, void Function(VoidCallback) update) => [
    SDGAFilterSection<String>.checkboxes(
      title: 'نوع الطلب',
      options: _types,
      values: f.types,
      onChanged: (v) => update(() => f.types = v),
    ),
    SDGAFilterSection<String>.radio(
      title: 'الحالة',
      options: _statuses,
      value: f.status,
      toggleable: true,
      onChanged: (v) => update(() => f.status = v),
    ),
    SDGAFilterSection.dateRange(
      title: 'تاريخ الطلب',
      value: f.period,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      onChanged: (v) => update(() => f.period = v),
    ),
    SDGAFilterSection.rangeSlider(
      title: 'الرسوم',
      values: f.fee,
      min: 0, max: 500, divisions: 10,
      valueFormatter: (v) => SDGAAmount.formatWithSymbol(v.round()),
      onChanged: (v) => update(() => f.fee = v),
    ),
  ];

  Future<void> _openFilters(BuildContext buttonContext) async {
    RequestFilters draft = _applied.copy();   // outside the builder
    await showSDGAFilterPanel<void>(
      context: buttonContext,
      builder: (context, setPanelState) => SDGAFilterPanel(
        title: const Text('تصفية الطلبات'),
        sections: _sections(draft, setPanelState),
        applyLabel: Text('تطبيق الفلاتر (${draft.count})'),
        onApply: () {
          setState(() => _applied = draft);
          Navigator.pop(context);
        },
        clearLabel: const Text('مسح الفلاتر'),
        onClear: () => setPanelState(() => draft = RequestFilters()),
      ),
    );
  }

  List<SDGAAppliedFilter> _chips() {
    final f = _applied;
    SDGAAppliedFilter chip(String key, String label, VoidCallback remove) =>
        SDGAAppliedFilter(
          key: ValueKey(key),
          label: Text(label),
          deleteButtonTooltipMessage: 'إزالة $label',
          onDeleted: () => setState(remove),
        );
    final loc = MaterialLocalizations.of(context);
    // dd/MM/yyyy with Western digits, like the date field of the section (dates.md §12).
    const greg = SDGAGregorianCalendarDelegate();
    return [
      for (final t in f.types)
        chip('type-$t', _types.firstWhere((o) => o.value == t).label, () => f.types.remove(t)),
      if (f.status != null)
        chip('status', _statuses.firstWhere((o) => o.value == f.status).label, () => f.status = null),
      if (f.period != null)
        chip('period',
            '${greg.formatCompactDate(f.period!.start, loc)} – ${greg.formatCompactDate(f.period!.end, loc)}',
            () => f.period = null),
      if (f.fee != RequestFilters.fullFee)
        // "⃁ 100–300": the sign left of the range, in one LTR isolate so RTL
        // text doesn't reorder the sign and the two numbers.
        chip('fee', SDGAAmount.formatRangeWithSymbol(f.fee.start.round(), f.fee.end.round()),
            () => f.fee = RequestFilters.fullFee),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final results = widget.requests.where(_applied.matches).toList();
    return Scaffold(
      appBar: SDGAAppBar(title: const Text('طلباتي')),
      body: ListView(
        padding: const EdgeInsets.all(SDGANumbers.spacingXL),
        children: [
          SDGAFilterBar(
            button: Builder(
              builder: (buttonContext) => SDGAFilterButton(
                label: const Text('تصفية'),
                activeCount: _applied.count,
                onPressed: () => _openFilters(buttonContext),
              ),
            ),
            appliedFilters: _chips(),
            // "12 نتيجة" below the chips, announced when it changes.
            resultCount: results.length,
          ),
          const SizedBox(height: SDGANumbers.spacingMD),
          if (results.isEmpty)
            // The bar's result count is already the live region that announces it.
            SDGAEmptyState(
              icon: const Icon(SDGAIconsStroke.fileSearch),
              title: const Text('لا توجد نتائج مطابقة'),
              description: const Text('جرّب إزالة بعض الفلاتر.'),
              actions: [
                SDGAButton(
                  style: SDGAButtonStyle.secondary,
                  onPressed: () => setState(() => _applied = RequestFilters()),
                  child: const Text('مسح الفلاتر'),
                ),
              ],
            )
          else
            for (final r in results) RequestTile(request: r),
        ],
      ),
    );
  }
}
```

Variations:
- **Server-side / paged results**: pass the server's total for the applied filters as `SDGAFilterBar(resultCount: page.totalCount)` (every page, not the loaded items), and `null` while the first page loads to hide it. If the backend can count a draft, pass that count as `SDGAFilterPanel(resultCount:)` for a "عرض النتائج (120)" apply button. Keep `_applied`, and on Apply / chip removal start a request and show `SDGASpinner` or skeleton rows while it loads (DGA asks for a loading indicator when results update). Debounce if you apply live.
- **Wide screens**: show `SDGAFilterPanel` directly in a 320 px side column next to the results (§4), editing a page-level draft with the page's `setState`, and keep `SDGAFilterBar` above the results for the chips. Use `showSDGAFilterPanel` only below your side-column breakpoint (see [design-guidelines.md §4.3](design-guidelines.md#43-breakpoints-and-grid)).
- **Option counts**: if the backend returns facet counts, pass them as `SDGAFilterOption.count` and disable options whose count is 0.

## 9. Cross-cutting gotchas

- Everything needs the SDGA theme, a `Material` ancestor and `MaterialLocalizations` (counts, dates and tooltips use them). A `MaterialApp` + `Scaffold` covers it.
- Nothing here keeps filter state, apart from the checkbox search text, the show more/less flag and the text-range controllers. If you rebuild the panel from scratch (a new route), those reset; the filter values don't, because you own them.
- The draft must be a copy. Passing `_applied` itself to the panel means unapplied changes leak into the screen when the panel is dismissed.
- RTL: `start`/`end` placements, the dash between min/max fields, checkbox and radio layouts, and the slider follow `Directionality`.
- Dark mode: all colours come from `SDGAColorScheme`; don't wrap sections in your own coloured containers.
- Tests: the example and `test/widgets/filtration/filter_panel_test.dart` drive the panel by tapping option text such as "Riyadh (22)", since the count is part of the label.

## 10. DGA usage

DGA "Filtration"; DGA checklist #10 (search page: let users filter results by criteria such as content type or publication date).
- Use filtration when users need to narrow a long list or search results by several criteria (category, status, date, price). For switching between a few views of the same list, use `SDGAContentSwitcher` or `SDGATabBar`; for a single quick criterion, a row of filter `SDGAChip`s above the list is lighter than a panel.
- Variants: Closed → `SDGAFilterBar` with no applied filters; Opened → `showSDGAFilterPanel`/`SDGAFilterPanel`; Results → `SDGAFilterBar` with `appliedFilters`. Overlay vs inline → `elevated` (the anchored panel is always elevated). Placement left/centre/right → `SDGAFilterPlacement` (direction-aware start/center/end).
- Pick the section type by the data: several values from a short list → `.checkboxes` or `.chips`; one value → `.radio` or `.singleSelect`; sorting by rating ("الأعلى تقييمًا (22)") → `.singleSelect`; a numeric range where approximate is fine → `.rangeSlider`; exact limits → `.textRange`; time-specific content → `.date`/`.dateRange`; anything else → the default constructor.
- Long option lists: DGA shows 5–10 options with a "Show more" button and adds a search field above a large list → `collapsedCount` with `showMoreLabel`/`showLessLabel`, and `searchHintText`.
- Show the active count on the button (`activeCount`) and the applied filters as chips with an X (`SDGAFilterBar`), so users can see and undo their choices without reopening the panel.
- Actions: Apply and Clear → `applyLabel`/`onApply` and `clearLabel`/`onClear`. Use clear, specific labels ("تطبيق الفلاتر"، "مسح الفلاتر"); including the number of matching results in the Apply label helps.
- Accessibility: section titles are headers; checkboxes, radios, chips and the single-select list announce their selected state; the button count is a live region. Announce result-count changes with a `Semantics(liveRegion: true)` near the results, label each applied-filter delete button with `deleteButtonTooltipMessage`, and give text-range fields labels. DGA's `aria-expanded` on the button is not exposed by the package.
- Keyboard: Tab moves from the button through every option to Apply and Clear; Space/Enter toggle options, the arrow keys move slider thumbs, Escape closes the anchored panel. Don't remove the built-in focus rings.
- Responsive: on phones the panel becomes a bottom sheet automatically; keep option rows and chips comfortably spaced ([design-guidelines.md §4.5](design-guidelines.md#45-touch-targets)). Animations are short fades and are skipped with reduced motion.
- Loading: when filtering triggers a network request, show a loading indicator (`SDGASpinner`, skeleton rows) while results update.
