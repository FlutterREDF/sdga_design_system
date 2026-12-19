import 'sdga_card.dart';

/// The control a [SDGACard.selectable] shows to mark whether it is selected.
enum SDGASelectableIndicator {
  /// A checkbox, for a multiple choice: each card is selected or unselected
  /// on its own, and tapping a selected card unselects it.
  ///
  /// The card is announced by screen readers as a checkbox.
  checkbox,

  /// A radio button, for a single choice: exactly one card of the group is
  /// selected, and tapping the selected card does nothing (the parent
  /// unselects it when another card is selected).
  ///
  /// The card is announced by screen readers as a radio button in a
  /// mutually exclusive group.
  radio,
}
