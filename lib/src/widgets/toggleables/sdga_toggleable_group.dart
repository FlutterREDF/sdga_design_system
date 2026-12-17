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
