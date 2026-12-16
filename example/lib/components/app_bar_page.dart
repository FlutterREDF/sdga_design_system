import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// Demo of [SDGAAppBar], shown in its own screen ([PreviewFrame] with a
/// [Scaffold]) so every option, drawers included, works on its own.
class AppBarPage extends BaseComponentsPage {
  const AppBarPage({super.key});

  @override
  State<AppBarPage> createState() => _AppBarPageState();
}

class _AppBarPageState extends BaseComponentsPageState<AppBarPage>
    with SingleTickerProviderStateMixin {
  // Created eagerly: a lazy controller would first be created in dispose()
  // when the tab bar was never shown, which Flutter 3.41 rejects.
  late final TabController _tabController;

  bool _main = false;
  bool _showLeading = true;
  bool _startDrawer = true;
  bool _implyLeading = true;
  bool _showSubtitle = false;
  int _actionsCount = 2;
  bool _showTabBar = false;
  bool _endDrawer = false;
  bool _implyActions = true;

  @override
  bool get wrapWithFill => false;

  @override
  Key? get contentKey => ValueKey((_main, _startDrawer, _endDrawer));

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  static const List<IconData> _actionIcons = [
    SDGAIconsStroke.search01,
    SDGAIconsStroke.notification01,
    SDGAIconsStroke.settings01,
  ];

  List<String> get _actionTooltips => [
    l10n.demoSearch,
    l10n.demoNotifications,
    l10n.settings,
  ];

  @override
  Widget buildContent() {
    final colors = SDGAColorScheme.of(context);
    final Widget title = Text(l10n.demoScreenTitle);
    final List<Widget>? actions = _actionsCount == 0
        ? null
        : [
            for (var i = 0; i < _actionsCount; i++)
              SDGAAppBarAction.icon(
                icon: Icon(_actionIcons[i]),
                tooltip: _actionTooltips[i],
                onPressed: () {},
              ),
          ];
    final PreferredSizeWidget? bottom = _showTabBar
        ? SDGATabBar(
            controller: _tabController,
            tabs: [
              SDGATab(text: l10n.appBarTabAll),
              SDGATab(text: l10n.appBarTabActive),
              SDGATab(text: l10n.appBarTabClosed),
            ],
          )
        : null;

    final PreferredSizeWidget appBar = _main
        ? SDGAAppBar.main(
            title: title,
            actions: actions,
            automaticallyImplyActions: _implyActions,
            bottom: bottom,
          )
        : SDGAAppBar(
            leading: _showLeading
                ? SDGAAppBarAction.icon(
                    icon: const _BackIcon(),
                    tooltip: l10n.demoBack,
                    onPressed: () {},
                  )
                : null,
            automaticallyImplyLeading: _implyLeading,
            title: title,
            subtitle: _showSubtitle ? Text(l10n.demoScreenSubtitle) : null,
            actions: actions,
            automaticallyImplyActions: _implyActions,
            bottom: bottom,
          );

    return PreviewFrame(
      child: Scaffold(
        backgroundColor: colors.backgrounds.body,
        drawerScrimColor: SDGAColors.blackAlpha.alpha30,
        appBar: appBar,
        drawer: _startDrawer ? _DemoDrawer(close: _closeDrawer) : null,
        endDrawer: _endDrawer ? _DemoDrawer(close: _closeDrawer) : null,
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(SDGANumbers.spacingXL),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.demoScreenBody,
                  textAlign: TextAlign.center,
                  style: SDGATextStyles.textLargeSemiBold.copyWith(
                    color: colors.texts.defaultColor,
                  ),
                ),
                const SizedBox(height: SDGANumbers.spacingMD),
                buildHintText(l10n.appBarBodyHint),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _closeDrawer(BuildContext context) => Navigator.of(context).pop();

  @override
  List<Widget> buildProperties() {
    final bool canImplyActions = _actionsCount == 0 && _endDrawer;
    return [
      buildSelectionProperty(
        title: l10n.propType,
        value: _main ? l10n.appBarTypeMain : l10n.optDefault,
        values: const [false, true],
        getText: (main) => main ? l10n.appBarTypeMain : l10n.optDefault,
        onSelected: (main) => setState(() => _main = main),
      ),
      buildSelectionProperty(
        title: l10n.appBarActionsCount,
        value: '$_actionsCount',
        values: const [0, 1, 2, 3],
        getText: (count) => '$count',
        onSelected: (count) => setState(() => _actionsCount = count),
      ),
      if (!_main) ...[
        buildSwitchProperty(
          title: l10n.appBarShowLeading,
          value: _showLeading,
          onChanged: (v) => setState(() => _showLeading = v),
        ),
        buildSwitchProperty(
          title: l10n.appBarSubtitle,
          value: _showSubtitle,
          onChanged: (v) => setState(() => _showSubtitle = v),
        ),
      ],
      buildSwitchProperty(
        title: l10n.appBarTabBar,
        value: _showTabBar,
        onChanged: (v) => setState(() => _showTabBar = v),
      ),
      buildSwitchProperty(
        title: l10n.appBarStartDrawer,
        value: _startDrawer,
        onChanged: (v) => setState(() => _startDrawer = v),
      ),
      if (!_main && !_showLeading)
        buildSwitchProperty(
          title: l10n.appBarImplyLeading,
          subtitle: l10n.appBarImplyLeadingHint,
          value: _implyLeading,
          onChanged: (v) => setState(() => _implyLeading = v),
        ),
      buildSwitchProperty(
        title: l10n.appBarEndDrawer,
        value: _endDrawer,
        onChanged: (v) => setState(() => _endDrawer = v),
      ),
      if (canImplyActions)
        buildSwitchProperty(
          title: l10n.appBarImplyActions,
          subtitle: l10n.appBarImplyActionsHint,
          value: _implyActions,
          onChanged: (v) => setState(() => _implyActions = v),
        ),
    ];
  }
}

/// An arrow that points back in both directions.
class _BackIcon extends StatelessWidget {
  const _BackIcon();

  @override
  Widget build(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return Icon(
      rtl ? SDGAIconsStroke.arrowRight01 : SDGAIconsStroke.arrowLeft01,
    );
  }
}

class _DemoDrawer extends StatelessWidget {
  const _DemoDrawer({required this.close});

  final void Function(BuildContext context) close;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SDGADrawer(
      width: 280,
      items: [
        SDGADrawerItem(
          label: l10n.profile,
          leading: const Icon(SDGAIconsStroke.user),
          onTap: () => close(context),
        ),
        SDGADrawerItem(
          label: l10n.settings,
          leading: const Icon(SDGAIconsStroke.settings01),
          onTap: () => close(context),
        ),
      ],
    );
  }
}
