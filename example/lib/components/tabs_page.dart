import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

const List<IconData> _icons = [
  SDGAIconsStroke.home01,
  SDGAIconsStroke.dashboardSquare02,
  SDGAIconsStroke.file01,
  SDGAIconsStroke.creditCard,
  SDGAIconsStroke.helpCircle,
];

class TabsPage extends BaseComponentsPage {
  const TabsPage({super.key});

  @override
  State<TabsPage> createState() => _TabsPageState();
}

class _TabsPageState extends BaseComponentsPageState<TabsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: _icons.length,
    vsync: this,
  );
  SDGAWidgetSize _size = SDGAWidgetSize.large;
  Axis _axis = Axis.horizontal;
  bool _showDivider = true;
  bool _showIcons = true;
  bool _disableOne = false;

  /// The tab "Disable" turns off.
  static const int _disabledIndex = 2;

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<String> get _titles => [
    l10n.tabsOverview,
    l10n.tabsServices,
    l10n.tabsRequests,
    l10n.tabsPayments,
    l10n.tabsSupport,
  ];

  @override
  Widget buildContent() {
    final colors = SDGAColorScheme.of(context);
    final titles = _titles;
    final Widget tabBar = SDGATabBar(
      controller: _tabController,
      size: _size,
      direction: _axis,
      showBottomDivider: _showDivider,
      tabs: [
        for (var index = 0; index < titles.length; index++)
          SDGATab(
            text: titles[index],
            icon: _showIcons ? Icon(_icons[index]) : null,
            enabled: !(_disableOne && index == _disabledIndex),
          ),
      ],
    );
    // What the selected tab would show.
    final Widget panel = AnimatedBuilder(
      animation: _tabController,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.all(SDGANumbers.spacingXL),
        child: Text(
          l10n.tabsContent(titles[_tabController.index]),
          textAlign: TextAlign.center,
          style: SDGATextStyles.textMediumRegular.copyWith(
            color: colors.texts.secondaryParagraph,
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.all(SDGANumbers.spacingXL),
      child: _axis == Axis.horizontal
          ? Column(mainAxisSize: MainAxisSize.min, children: [tabBar, panel])
          : Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                tabBar,
                Flexible(child: panel),
              ],
            ),
    );
  }

  @override
  List<Widget> buildProperties() {
    return [
      buildSelectionProperty(
        title: l10n.propOrientation,
        value: _axis.label(l10n),
        values: Axis.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _axis = item),
      ),
      buildSelectionProperty(
        title: l10n.propSize,
        value: _size.label(l10n),
        values: SDGAWidgetSize.values,
        getText: (item) => item.label(l10n),
        onSelected: (item) => setState(() => _size = item),
      ),
      buildSwitchProperty(
        title: l10n.tabsShowIcons,
        value: _showIcons,
        onChanged: (v) => setState(() => _showIcons = v),
      ),
      buildSwitchProperty(
        title: l10n.tabsShowDivider,
        value: _showDivider,
        onChanged: (v) => setState(() => _showDivider = v),
      ),
      buildSwitchProperty(
        title: l10n.tabsDisableOne,
        value: _disableOne,
        onChanged: (v) => setState(() {
          _disableOne = v;
          if (v && _tabController.index == _disabledIndex) {
            _tabController.index = 0;
          }
        }),
      ),
    ];
  }
}
