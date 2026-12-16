import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// From this width the navigation is a permanent side bar instead of a
/// drawer.
const double kSideNavigationBreakpoint = 1024;

/// The app's shell: an app bar with the display settings, the navigation
/// (drawer or side bar) and either the catalog home or the selected page.
class HomePage extends StatefulWidget {
  const HomePage({super.key, this.initialPage});

  /// The [CatalogEntry.id] of the page to show first, or null for the home
  /// page.
  final String? initialPage;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late CatalogEntry? _current = widget.initialPage == null
      ? null
      : catalogEntry(widget.initialPage!);

  void _open(CatalogEntry? entry) {
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      _scaffoldKey.currentState!.closeDrawer();
    }
    setState(() => _current = entry);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = SDGAColorScheme.of(context);
    final bool wide =
        MediaQuery.sizeOf(context).width >= kSideNavigationBreakpoint;
    final CatalogEntry? current = _current;

    final Widget navigation = AppNavigation(
      current: current,
      onSelected: _open,
    );

    Widget body = current == null
        ? CatalogView(onSelected: _open)
        : CatalogEntryScope(
            entry: current,
            // A new page state for every entry.
            child: KeyedSubtree(
              key: ValueKey(current.id),
              child: Builder(builder: current.builder),
            ),
          );
    if (wide) {
      body = Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          navigation,
          Expanded(child: body),
        ],
      );
    }

    return PopScope(
      // Back goes from a page to the catalog home first.
      canPop: current == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _open(null);
      },
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: colors.backgrounds.body,
        drawerScrimColor: SDGAColors.blackAlpha.alpha30,
        drawer: wide ? null : navigation,
        appBar: SDGAAppBar(
          leading: wide
              ? (current == null
                    ? null
                    : SDGAAppBarAction.icon(
                        icon: const _DirectionalIcon(
                          SDGAIconsStroke.arrowLeft01,
                        ),
                        tooltip: l10n.navHome,
                        onPressed: () => _open(null),
                      ))
              : SDGAAppBarAction.icon(
                  icon: const Icon(SDGAIconsStroke.menu01),
                  tooltip: MaterialLocalizations.of(
                    context,
                  ).openAppDrawerTooltip,
                  onPressed: () => _scaffoldKey.currentState!.openDrawer(),
                ),
          automaticallyImplyLeading: false,
          title: Text(
            current?.title(l10n) ?? l10n.appTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: buildSettingsActions(context),
        ),
        body: body,
      ),
    );
  }
}

/// The app bar's display settings: language, text size and theme.
List<Widget> buildSettingsActions(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  final settings = AppSettings.of(context);
  return [
    SDGAAppBarAction(
      tooltip: l10n.settingsLanguageTooltip,
      onPressed: settings.toggleLocale,
      child: Text(l10n.settingsLanguageButton),
    ),
    SDGAAppBarAction.icon(
      tooltip: l10n.settingsTextSizeTooltip((settings.textScale * 100).round()),
      icon: const Icon(SDGAIconsStroke.textFont),
      onPressed: settings.cycleTextScale,
    ),
    SDGAAppBarAction.icon(
      tooltip: settings.isDark
          ? l10n.settingsLightModeTooltip
          : l10n.settingsDarkModeTooltip,
      icon: Icon(
        settings.isDark ? SDGAIconsStroke.sun03 : SDGAIconsStroke.moon02,
      ),
      onPressed: settings.toggleTheme,
    ),
  ];
}

/// An arrow that points the other way in right-to-left layouts.
class _DirectionalIcon extends StatelessWidget {
  const _DirectionalIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return Transform.flip(flipX: rtl, child: Icon(icon));
  }
}
