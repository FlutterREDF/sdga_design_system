import 'package:example/example.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

class DescriptionListPage extends BaseComponentsPage {
  const DescriptionListPage({super.key});

  @override
  State<DescriptionListPage> createState() => _DescriptionListPageState();
}

class _DescriptionListPageState
    extends BaseComponentsPageState<DescriptionListPage> {
  SDGADescriptionLayout _layout = SDGADescriptionLayout.auto;
  bool _dividers = true;
  bool _icons = false;
  bool _inCard = true;
  bool _dense = false;

  // The list can be taller than the pane.
  @override
  bool get wrapWithFill => false;

  @override
  Widget buildContent() {
    Widget? icon(IconData data) => _icons ? Icon(data) : null;

    final Widget list = SDGADescriptionList(
      layout: _layout,
      dividers: _dividers,
      dense: _dense,
      children: [
        SDGADescriptionItem.text(
          icon: icon(SDGAIconsStroke.fileValidation),
          label: l10n.descListRequestNumber,
          value: 'REQ-2025-00123',
        ),
        SDGADescriptionItem(
          icon: icon(SDGAIconsStroke.checkmarkCircle02),
          label: Text(l10n.descListStatus),
          value: SDGATag.status(
            status: SDGATagStatus.success,
            style: SDGATagStyle.subtle,
            label: Text(l10n.descListStatusValue),
          ),
        ),
        SDGADescriptionItem(
          icon: icon(SDGAIconsStroke.money01),
          label: Text(l10n.descListAmount),
          // The Riyal sign stays on the left of the number in both languages.
          value: const SDGAAmount(1250, decimalDigits: 2),
        ),
        SDGADescriptionItem.text(
          icon: icon(SDGAIconsStroke.smartPhone01),
          label: l10n.descListMobile,
          // New in 2.0.2: the number as the mobile field shows it.
          value: SDGASaudiMobileFormatter.display('0551234567'),
        ),
        SDGADescriptionItem.text(
          icon: icon(SDGAIconsStroke.calendar03),
          label: l10n.descListAppointment,
          // New in 2.0.2: the month as a word, Western digits.
          value: SDGADateFormat.long(
            DateTime(2026, 12, 17),
            locale: Localizations.localeOf(context),
            withWeekday: true,
          ),
        ),
        SDGADescriptionItem.text(
          icon: icon(SDGAIconsStroke.mail01),
          label: l10n.descListEmail,
          value: 'n.alotaibi@example.sa',
        ),
        SDGADescriptionItem.text(
          icon: icon(SDGAIconsStroke.bank),
          label: l10n.descListIban,
          value: 'SA03 8000 0000 6080 1016 7519',
        ),
        SDGADescriptionItem.text(
          icon: icon(SDGAIconsStroke.location01),
          label: l10n.descListAddress,
          value: l10n.descListAddressValue,
        ),
        SDGADescriptionItem(
          icon: icon(SDGAIconsStroke.invoice01),
          label: Text(l10n.descListReceipt),
          value: SDGALink(
            onPressed: () {},
            child: Text(l10n.descListReceiptLink),
          ),
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: _inCard
            ? SDGACard(
                effect: SDGACardEffect.stroke,
                title: Text(l10n.descListCardTitle),
                child: Padding(
                  padding: const EdgeInsets.only(top: SDGANumbers.spacingMD),
                  child: list,
                ),
              )
            : list,
      ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildSelectionProperty(
        title: l10n.propLayout,
        value: _layoutLabel(_layout),
        values: SDGADescriptionLayout.values,
        getText: _layoutLabel,
        onSelected: (item) => setState(() => _layout = item),
      ),
      buildSwitchProperty(
        title: l10n.propDividers,
        value: _dividers,
        onChanged: (v) => setState(() => _dividers = v),
      ),
      buildSwitchProperty(
        title: l10n.propDense,
        value: _dense,
        onChanged: (v) => setState(() => _dense = v),
      ),
      buildSwitchProperty(
        title: l10n.propIcon,
        value: _icons,
        onChanged: (v) => setState(() => _icons = v),
      ),
      buildSwitchProperty(
        title: l10n.descListInCard,
        value: _inCard,
        onChanged: (v) => setState(() => _inCard = v),
      ),
    ];
  }

  String _layoutLabel(SDGADescriptionLayout layout) => switch (layout) {
    SDGADescriptionLayout.auto => l10n.optAuto,
    SDGADescriptionLayout.horizontal => l10n.optHorizontal,
    SDGADescriptionLayout.vertical => l10n.optVertical,
  };
}
