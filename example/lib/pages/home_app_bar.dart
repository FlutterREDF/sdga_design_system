part of 'home_page.dart';

class _HomeAppBar extends StatefulWidget implements PreferredSizeWidget {
  const _HomeAppBar({required this.options, required this.currentPage});

  final HomeAppBarOptions options;
  final _Pages currentPage;

  @override
  State<_HomeAppBar> createState() => _HomeAppBarState();

  @override
  Size get preferredSize {
    // Add tab bar height if it's shown
    final hasTabBar = options.showTabBar && currentPage == _Pages.appBar;
    return Size.fromHeight(58.0 + (hasTabBar ? 48.0 : 0.0));
  }
}

class _HomeAppBarState extends State<_HomeAppBar>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  void _onOptionsUpdated() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    widget.options.addListener(_onOptionsUpdated);
  }

  @override
  void dispose() {
    _tabController.dispose();
    widget.options.removeListener(_onOptionsUpdated);
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _HomeAppBar oldWidget) {
    if (oldWidget.options != widget.options) {
      oldWidget.options.removeListener(_onOptionsUpdated);
      widget.options.addListener(_onOptionsUpdated);
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    final colors = SDGAColorScheme.of(context);
    final isLight = Theme.of(context).brightness == Brightness.light;

    // Only apply app bar options when viewing the app bar page
    if (widget.currentPage == _Pages.appBar) {
      Widget? leading = widget.options.showLeading
          ? Builder(
              builder: (context) {
                return SDGAAppBarAction.icon(
                  icon: const SDGAIcon(SDGAIconsStroke.arrowLeft01),
                  tooltip: "Back",
                  onPressed: () {},
                );
              },
            )
          : null;

      Widget? subtitle = widget.options.showSubtitle
          ? const Text('This is a subtitle')
          : null;

      List<Widget>? actions = widget.options.showActions
          ? List.generate(
              widget.options.actionsCount,
              (index) => SDGAAppBarAction.icon(
                icon: SDGAIcon(
                  index == 0
                      ? SDGAIconsStroke.search01
                      : index == 1
                      ? SDGAIconsStroke.notification01
                      : SDGAIconsStroke.settings01,
                ),
                tooltip: index == 0
                    ? "Search"
                    : index == 1
                    ? "Notifications"
                    : "Settings",
                onPressed: () {},
              ),
            )
          : null;

      PreferredSizeWidget? bottom = widget.options.showTabBar
          ? SDGATabBar(
              controller: _tabController,
              tabs: const [
                SDGATab(child: Text('Tab 1')),
                SDGATab(child: Text('Tab 2')),
                SDGATab(child: Text('Tab 3')),
              ],
            )
          : null;

      if (widget.options.isMain) {
        return SDGAAppBar.main(
          title: Text(
            widget.currentPage.text,
            style: SDGATextStyles.displayExtraSmallSemiBold.copyWith(
              color: colors.texts.defaultColor,
            ),
          ),
          actions: actions,
          automaticallyImplyActions: widget.options.automaticallyImplyActions,
          bottom: bottom,
        );
      } else {
        return SDGAAppBar(
          leading: leading,
          automaticallyImplyLeading: widget.options.automaticallyImplyLeading,
          title: Text(
            widget.currentPage.text,
            style: SDGATextStyles.textSmallSemiBold.copyWith(
              color: colors.texts.defaultColor,
            ),
          ),
          subtitle: subtitle,
          actions: actions,
          automaticallyImplyActions: widget.options.automaticallyImplyActions,
          bottom: bottom,
        );
      }
    }

    // Default app bar for all other pages
    return SDGAAppBar(
      title: Text(
        widget.currentPage.text,
        style: SDGATextStyles.textSmallSemiBold.copyWith(
          color: colors.texts.defaultColor,
        ),
      ),
      leading: Builder(
        builder: (context) {
          return SDGAAppBarAction.icon(
            icon: const SDGAIcon(SDGAIconsStroke.menu02),
            tooltip: "Open Drawer",
            onPressed: () => Scaffold.of(context).openDrawer(),
          );
        },
      ),
      actions: [
        SDGAAppBarAction.icon(
          tooltip: "Toggle Theme",
          icon: SDGAIcon(
            isLight ? SDGAIconsSolid.moon02 : SDGAIconsSolid.sun02,
          ),
          onPressed: () => AppSettings.of(context).toggleTheme(),
        ),
      ],
    );
  }
}
