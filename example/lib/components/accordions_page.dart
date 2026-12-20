import 'package:example/example.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';

class AccordionsPage extends BaseComponentsPage {
  const AccordionsPage({super.key});

  @override
  State<AccordionsPage> createState() => _AccordionsPageState();
}

class _AccordionsPageState extends BaseComponentsPageState<AccordionsPage> {
  SDGAWidgetSize _size = SDGAWidgetSize.large;
  SDGAAccordionIconAffinity _affinity = SDGAAccordionIconAffinity.trailing;
  bool _flush = false;
  bool _flushEnd = false;
  bool _disableLast = false;
  bool _allowMultipleOpen = false;

  @override
  bool get wrapWithFill => false;

  @override
  Widget buildContent() {
    final items = [
      (l10n.accordionsQ1, l10n.accordionsA1),
      (l10n.accordionsQ2, l10n.accordionsA2),
      (l10n.accordionsQ3, l10n.accordionsA3),
      (l10n.accordionsQ4, l10n.accordionsA4),
      (l10n.accordionsQ5, l10n.accordionsA5),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SDGANumbers.spacingMD),
      child: SDGAAccordionList(
        // A new list when the mode changes, so the initial values apply.
        key: ValueKey(_allowMultipleOpen),
        allowMultipleOpen: _allowMultipleOpen,
        initialOpenAccordionValues: _allowMultipleOpen
            ? const {1, 2}
            : const {},
        size: _size,
        initialOpenAccordionValue: _allowMultipleOpen ? null : 1,
        iconAffinity: _affinity,
        flushPadding: _flush,
        flushEndPadding: _flushEnd,
        children: [
          for (final (index, (title, body)) in items.indexed)
            SDGAAccordion(
              value: index + 1,
              title: Text(title),
              body: Text(body),
              disabled: _disableLast && index == items.length - 1,
            ),
        ],
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildSelectionProperty(
        title: l10n.propSize,
        value: _size.label(l10n),
        values: SDGAWidgetSize.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _size = item),
      ),
      buildSelectionProperty(
        title: l10n.accordionsIconPosition,
        value: _affinityLabel(_affinity),
        values: SDGAAccordionIconAffinity.values,
        getText: _affinityLabel,
        onSelected: (item) => setState(() => _affinity = item),
      ),
      buildSwitchProperty(
        title: l10n.accordionsFlush,
        value: _flush,
        onChanged: (value) => setState(() => _flush = value),
      ),
      buildSwitchProperty(
        title: l10n.accordionsFlushEnd,
        value: _flushEnd,
        onChanged: (value) => setState(() => _flushEnd = value),
      ),
      buildSwitchProperty(
        title: l10n.accordionsAllowMultipleOpen,
        value: _allowMultipleOpen,
        onChanged: (value) => setState(() => _allowMultipleOpen = value),
      ),
      buildSwitchProperty(
        title: l10n.accordionsDisableLast,
        value: _disableLast,
        onChanged: (value) => setState(() => _disableLast = value),
      ),
    ];
  }

  String _affinityLabel(SDGAAccordionIconAffinity affinity) =>
      switch (affinity) {
        SDGAAccordionIconAffinity.leading => l10n.accordionsIconStart,
        SDGAAccordionIconAffinity.trailing => l10n.accordionsIconEnd,
      };
}
