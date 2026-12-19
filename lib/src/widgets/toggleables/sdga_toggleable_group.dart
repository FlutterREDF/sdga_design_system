import 'package:flutter/widgets.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

/// The frame of a group of radios or checkboxes in a form field: the
/// group's label and helper text above [children], in a semantics node
/// that screen readers announce with the group's name.
///
/// Not exported: it is shared by [SDGARadioGroupFormField] and
/// [SDGACheckboxGroupFormField].
class SDGAToggleableGroup extends StatelessWidget {
  /// Creates the frame of a toggleable group.
  const SDGAToggleableGroup({
    super.key,
    this.label,
    this.labelText,
    this.semanticLabel,
    this.helperText,
    required this.children,
  });

  /// The group's label, usually an [SDGALabel].
  final Widget? label;

  /// The text of the group's label, shown in an [SDGALabel].
  final String? labelText;

  /// The group's name for screen readers. Defaults to [labelText] or the
  /// text of an [SDGALabel] [label].
  final String? semanticLabel;

  /// Help for the whole group, below the label.
  final String? helperText;

  /// The toggleables, then the group's error.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final Widget? label = this.label;
    final String? groupName =
        semanticLabel ?? labelText ?? (label is SDGALabel ? label.text : null);
    final Widget? groupLabel =
        label ?? (labelText != null ? SDGALabel(labelText!) : null);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: groupName,
      hint: helperText,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (groupLabel != null)
            // The group's semantics label already names it.
            ExcludeSemantics(excluding: groupName != null, child: groupLabel),
          if (helperText != null) ...<Widget>[
            if (groupLabel != null)
              const SizedBox(height: SDGANumbers.spacingXS),
            // Read as the group's hint.
            ExcludeSemantics(child: SDGAInputHelper(helperText!)),
          ],
          if (groupLabel != null || helperText != null)
            const SizedBox(height: SDGANumbers.spacingMD),
          ...children,
        ],
      ),
    );
  }
}

/// The gap between two options of a horizontal toggleable group.
///
/// Each `.layout` toggleable has a 4px focus-border padding on every side, so
/// 16 here shows 24 (spacing3XL) between one option's label and the next
/// option's control, the DGA gap between inline radios and checkboxes.
const double kSDGAToggleableGroupSpacing = SDGANumbers.spacingXL;

/// The gap between two lines of a horizontal toggleable group that wraps.
///
/// With the 4px focus-border padding of the options, 0 here shows 8
/// (spacingMD) between lines, the same as between stacked options.
const double kSDGAToggleableGroupRunSpacing = 0;

/// Lays out the options of a toggleable group along [direction].
///
/// Vertically, each option takes the full width, one below the other.
/// Horizontally, the options are as wide as their content, side by side from
/// the start edge (the [Directionality]'s), and wrap onto more lines when
/// there is no room. Either way, the reading, Tab and semantics order is the
/// order of [options].
///
/// Not exported: it is shared by [SDGARadioGroupFormField.options] and
/// [SDGACheckboxGroupFormField].
Widget sdgaToggleableGroupOptions({
  required Axis direction,
  required List<Widget> options,
}) {
  if (direction == Axis.vertical) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: options,
    );
  }
  return Wrap(
    spacing: kSDGAToggleableGroupSpacing,
    runSpacing: kSDGAToggleableGroupRunSpacing,
    children: <Widget>[
      // A `.layout` row fills its width (its label is Expanded); as wide as
      // its content instead, and no wider than the line, where the label
      // wraps.
      for (final Widget option in options) IntrinsicWidth(child: option),
    ],
  );
}
