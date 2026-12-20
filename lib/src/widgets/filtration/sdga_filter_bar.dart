import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// The DGA filter button: a menu button with a filter icon, a label and the
/// number of active filters, for example "Filter (3)".
///
/// It opens the filter panel, usually with [showSDGAFilterPanel]. Pass the
/// button's own context there, so the panel opens next to it on wide windows:
///
/// ```dart
/// Builder(
///   builder: (buttonContext) => SDGAFilterButton(
///     label: const Text('Filter'),
///     activeCount: filters.length,
///     onPressed: () => showSDGAFilterPanel<void>(
///       context: buttonContext,
///       builder: (context, setState) => SDGAFilterPanel(...),
///     ),
///   ),
/// )
/// ```
///
/// The count is part of the button's label, so screen readers read it with
/// the label, and announce it again when it changes.
///
/// See also:
///
///  * [SDGAFilterBar], which shows the applied filters below this button.
class SDGAFilterButton extends StatelessWidget {
  /// Creates a filter button.
  const SDGAFilterButton({
    super.key,
    this.label,
    required this.onPressed,
    this.activeCount = 0,
    this.icon,
    this.style = SDGAButtonStyle.primaryNeutral,
    this.size = SDGAWidgetSize.large,
    this.focusNode,
    this.autofocus = false,
  }) : assert(activeCount >= 0);

  /// The button label.
  ///
  /// Defaults to a [Text] of [SDGALocalizations.filterButtonLabel]: "Filter",
  /// or "تصفية" when the app's locale is Arabic.
  final Widget? label;

  /// Called when the button is pressed. The button is disabled when null.
  final VoidCallback? onPressed;

  /// The number of active filters, shown after the label as "(3)". Hidden
  /// when zero.
  final int activeCount;

  /// The icon before the label. Defaults to a filter icon.
  final Widget? icon;

  /// The button style. Defaults to [SDGAButtonStyle.primaryNeutral], the DGA
  /// "Neutral" menu button.
  final SDGAButtonStyle style;

  /// The button size. Defaults to [SDGAWidgetSize.large].
  final SDGAWidgetSize size;

  /// {@macro flutter.widgets.Focus.focusNode}
  final FocusNode? focusNode;

  /// {@macro flutter.widgets.Focus.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final String? count = activeCount > 0
        ? MaterialLocalizations.of(context).formatDecimal(activeCount)
        : null;
    return SDGAButton.menu(
      style: style,
      size: size,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      leadingIcon: icon ?? const Icon(SDGAIconsStroke.filter),
      // The button merges its semantics into one node, so the live region
      // flag lands on the button and the new count is announced.
      child: Semantics(
        liveRegion: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Lets a long label (or large text) wrap instead of overflowing.
            Flexible(
              child:
                  label ??
                  Text(SDGALocalizations.of(context).filterButtonLabel),
            ),
            if (count != null) Text(' ($count)'),
          ],
        ),
      ),
    );
  }
}

/// A filter that is currently applied, shown as a removable chip in an
/// [SDGAFilterBar].
@immutable
class SDGAAppliedFilter {
  /// Creates an applied filter.
  const SDGAAppliedFilter({
    this.key,
    required this.label,
    required this.onDeleted,
    this.deleteButtonTooltipMessage,
  });

  /// The key of the chip. Give each filter a key (for example a [ValueKey]
  /// of its value) so the chips keep their focus when one is removed.
  final Key? key;

  /// The chip label, usually a [Text] such as "Riyadh".
  final Widget label;

  /// Called when the chip's delete button is pressed. The parent removes the
  /// filter and rebuilds the bar.
  final VoidCallback onDeleted;

  /// The accessibility label of the delete button. Defaults to
  /// [MaterialLocalizations.deleteButtonTooltip]. Something like
  /// "Remove Riyadh" helps screen reader users.
  final String? deleteButtonTooltipMessage;
}

/// The DGA "Filtration" trigger: a filter [button] with the applied filters
/// below it, each one a chip that can be removed (the "Result" variants).
///
/// ```dart
/// SDGAFilterBar(
///   button: SDGAFilterButton(
///     label: const Text('Filter'),
///     activeCount: cities.length,
///     onPressed: openFilters,
///   ),
///   appliedFilters: [
///     for (final city in cities)
///       SDGAAppliedFilter(
///         key: ValueKey(city),
///         label: Text(city),
///         onDeleted: () => setState(() => cities.remove(city)),
///       ),
///   ],
/// )
/// ```
///
/// Pass [resultCount] to show the number of results below the chips, for
/// example "12 results", announced by screen readers when it changes. For a
/// paged list, pass the total the server reports for the applied filters,
/// not the number of loaded items:
///
/// ```dart
/// SDGAFilterBar(
///   button: filterButton,
///   appliedFilters: chips,
///   // The total of every page, from the response.
///   resultCount: page.totalCount,
/// )
/// ```
///
/// See also:
///
///  * [SDGAFilterButton], the usual [button].
///  * [SDGAFilterPanel], the panel the button opens.
class SDGAFilterBar extends StatelessWidget {
  /// Creates a filter bar.
  const SDGAFilterBar({
    super.key,
    required this.button,
    this.appliedFilters = const <SDGAAppliedFilter>[],
    this.placement = SDGAFilterPlacement.start,
    this.resultCount,
  }) : assert(resultCount == null || resultCount >= 0);

  /// The filter button, usually an [SDGAFilterButton].
  final Widget button;

  /// The applied filters, shown as removable chips below the [button]. The
  /// chip row is hidden when the list is empty.
  final List<SDGAAppliedFilter> appliedFilters;

  /// How the button and the chips line up: at the start, centred or at the
  /// end. Use the same placement for [showSDGAFilterPanel].
  final SDGAFilterPlacement placement;

  /// The number of results for the applied filters, shown below the chips
  /// as "12 results" ([SDGALocalizations.filterResultCountLabel]), or "No
  /// results" for zero. Hidden when null, for example while the first page
  /// loads.
  ///
  /// For a list the app filters itself, pass the length of the filtered
  /// list. For a paged list, pass the total the server reports for the
  /// applied filters (every page), not the number of items loaded so far.
  ///
  /// The count is formatted with [MaterialLocalizations.formatDecimal] and
  /// is a live region, so screen readers announce the new count when the
  /// filters change.
  ///
  /// Since 2.0.0.
  final int? resultCount;

  @override
  Widget build(BuildContext context) {
    final (CrossAxisAlignment cross, WrapAlignment wrap) = switch (placement) {
      SDGAFilterPlacement.start => (
        CrossAxisAlignment.start,
        WrapAlignment.start,
      ),
      SDGAFilterPlacement.center => (
        CrossAxisAlignment.center,
        WrapAlignment.center,
      ),
      SDGAFilterPlacement.end => (CrossAxisAlignment.end, WrapAlignment.end),
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: cross,
      children: [
        button,
        if (appliedFilters.isNotEmpty) ...[
          const SizedBox(height: SDGANumbers.spacingXL),
          Wrap(
            alignment: wrap,
            spacing: SDGANumbers.spacingMD,
            runSpacing: SDGANumbers.spacingMD,
            children: [
              for (final filter in appliedFilters)
                SDGAChip(
                  key: filter.key,
                  label: filter.label,
                  selected: true,
                  rounded: false,
                  onDeleted: filter.onDeleted,
                  deleteButtonTooltipMessage: filter.deleteButtonTooltipMessage,
                ),
            ],
          ),
        ],
        if (resultCount case final int count) ...[
          const SizedBox(height: SDGANumbers.spacingXL),
          Semantics(
            liveRegion: true,
            child: Text(
              SDGALocalizations.of(context).filterResultCountLabel(
                MaterialLocalizations.of(context).formatDecimal(count),
                count,
              ),
              style: SDGATextStyles.textSmallRegular.copyWith(
                color: SDGAColorScheme.of(context).texts.secondaryParagraph,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
