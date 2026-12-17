import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// The app's top-level destinations.
enum HomeTab {
  home(SDGAIconsStroke.home01),
  requests(SDGAIconsStroke.files01),
  account(SDGAIconsStroke.userCircle);

  const HomeTab(this.icon);

  final IconData icon;

  String label(AppLocalizations l10n) => switch (this) {
    HomeTab.home => l10n.patternTabHome,
    HomeTab.requests => l10n.patternTabRequests,
    HomeTab.account => l10n.patternTabAccount,
  };
}

/// The app shell: the home page, the user's requests and their account, as
/// a navigation bar on phones and tablets and a side drawer on desktops.
///
/// Pattern: `SDGAAppBar.main` titled with the current destination (the same
/// label as its navigation item), one `IndexedStack` child per destination
/// so each keeps its state, `SDGANavigationBar` below 960 and `SDGADrawer`
/// as a side column from 960.
class ServicesHomeScreen extends StatefulWidget {
  const ServicesHomeScreen({super.key, this.initialTab = HomeTab.home});

  final HomeTab initialTab;

  @override
  State<ServicesHomeScreen> createState() => _ServicesHomeScreenState();
}

class _ServicesHomeScreenState extends State<ServicesHomeScreen> {
  late HomeTab _tab = widget.initialTab;

  void _select(HomeTab tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bool wide = MediaQuery.sizeOf(context).width >= kExpandedWidth;

    Widget body = IndexedStack(
      index: _tab.index,
      children: [
        HomeView(onViewAllRequests: () => _select(HomeTab.requests)),
        RequestListView(onBrowseServices: () => _select(HomeTab.home)),
        const AccountView(),
      ],
    );
    if (wide) {
      body = Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SDGADrawer(
            items: [
              for (final tab in HomeTab.values)
                SDGADrawerItem(
                  label: tab.label(l10n),
                  leading: Icon(tab.icon),
                  // One request needs the user's action.
                  trailing: tab == HomeTab.requests
                      ? const SDGABadge(count: 1)
                      : null,
                  selected: tab == _tab,
                  onTap: () => _select(tab),
                ),
            ],
          ),
          Expanded(child: body),
        ],
      );
    }

    return SDGAScaffold(
      backgroundColor: SDGAColorScheme.of(context).backgrounds.body,
      appBar: SDGAAppBar.main(
        title: Text(_tab.label(l10n)),
        actions: const [_NotificationsAction()],
      ),
      body: body,
      bottomNavigationBar: wide
          ? null
          : SDGANavigationBar(
              items: [
                for (final tab in HomeTab.values)
                  SDGANavigationBarItem(
                    title: Text(tab.label(l10n)),
                    icon: Icon(tab.icon),
                    // One request needs the user's action.
                    badge: tab == HomeTab.requests
                        ? const SDGABadge(count: 1)
                        : null,
                    selected: tab == _tab,
                    onPressed: () => _select(tab),
                  ),
              ],
            ),
    );
  }
}

/// The notifications button, with a dot for unread ones. It opens them in a
/// bottom sheet.
class _NotificationsAction extends StatelessWidget {
  const _NotificationsAction();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SDGAAppBarAction.icon(
      tooltip: l10n.patternNotificationsNew(2),
      icon: const Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(SDGAIconsStroke.notification01),
          PositionedDirectional(top: -2, end: -2, child: SDGABadge()),
        ],
      ),
      onPressed: () => showSDGAModal<void>(
        context: context,
        builder: (context, controller) => SingleChildScrollView(
          controller: controller,
          child: SDGAModal(
            title: Text(l10n.patternNotifications),
            padChildHorizontally: false,
            child: Column(
              children: [
                SDGAListTile(
                  leading: const Icon(SDGAIconsStroke.alert02),
                  title: Text(l10n.patternNotification1Title),
                  subtitle: Text(l10n.patternNotification1Time),
                  onTap: () => Navigator.pop(context),
                ),
                SDGAListTile(
                  leading: const Icon(SDGAIconsStroke.checkmarkBadge01),
                  title: Text(l10n.patternNotification2Title),
                  subtitle: Text(l10n.patternNotification2Time),
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The home destination: a greeting, an alert about the user's account, the
/// services and the latest requests.
///
/// Pattern (DGA home template, checklist #7): a service app leads with its
/// services. Cards in a grid whose column count follows the width and the
/// text size, then a "recent" section with a "View all" link.
class HomeView extends StatefulWidget {
  const HomeView({super.key, required this.onViewAllRequests});

  final VoidCallback onViewAllRequests;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final TextEditingController _search = TextEditingController();
  bool _showRenewal = true;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _push(Widget screen) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (context) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = SDGAColorScheme.of(context);
    final String query = _search.text.trim().toLowerCase();
    final services = ServiceKind.values
        .where((s) => s.title(l10n).toLowerCase().contains(query))
        .toList();

    return SDGAPageBody(
      maxWidth: SDGAPageBody.wideWidth,
      children: [
        SDGAPageHeading(
          title: Text(l10n.patternWelcome(l10n.patternUserFirstName)),
          description: Text(l10n.patternHomeIntro),
        ),
        const SizedBox(height: SDGANumbers.spacing3XL),
        if (_showRenewal) ...[
          SDGAInlineAlert(
            type: SDGAAlertType.warning,
            icon: const Icon(SDGAIconsStroke.alert02),
            title: Text(l10n.patternRenewalTitle),
            helperText: Text(l10n.patternRenewalMessage),
            onDismissPressed: () => setState(() => _showRenewal = false),
            actions: [
              SDGAButton(
                style: SDGAButtonStyle.subtle,
                size: SDGAWidgetSize.small,
                onPressed: () => _push(
                  const ApplicationScreen(kind: ServiceKind.shopLicence),
                ),
                child: Text(l10n.patternRenewNow),
              ),
            ],
          ),
          const SizedBox(height: SDGANumbers.spacing3XL),
        ],
        SDGATextField(
          controller: _search,
          textInputAction: TextInputAction.search,
          onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          decoration: SDGAInputDecoration(
            label: SDGALabel(l10n.patternSearchServicesLabel),
            hintText: l10n.patternSearchServicesHint,
            prefixIcon: const Icon(SDGAIconsStroke.search01),
            suffixIcon: _search.text.isEmpty
                ? null
                : SDGAButton.icon(
                    style: SDGAButtonStyle.transparent,
                    size: SDGAWidgetSize.small,
                    tooltip: l10n.patternClearSearch,
                    icon: const Icon(SDGAIconsStroke.cancel01),
                    onPressed: _search.clear,
                  ),
          ),
        ),
        const SizedBox(height: SDGANumbers.spacing3XL),
        SectionTitle(l10n.patternServicesSection),
        const SizedBox(height: SDGANumbers.spacingXL),
        if (services.isEmpty)
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.patternNoServices(_search.text.trim()),
              style: SDGATextStyles.textMediumRegular.copyWith(
                color: colors.texts.secondaryParagraph,
              ),
            ),
          )
        else
          _ServiceGrid(
            services: services,
            onSelected: (kind) => _push(ServicePageScreen(kind: kind)),
          ),
        const SizedBox(height: SDGANumbers.spacing4XL),
        SectionTitle(
          l10n.patternRecentRequests,
          trailing: SDGALink(
            onPressed: widget.onViewAllRequests,
            child: Text(l10n.patternViewAll),
          ),
        ),
        const SizedBox(height: SDGANumbers.spacingXL),
        for (final request in sampleRequests.take(2)) ...[
          RequestCard(
            request: request,
            onTap: () => _push(RequestDetailsScreen(request: request)),
          ),
          const SizedBox(height: SDGANumbers.spacingLG),
        ],
      ],
    );
  }
}

/// The services as cards: as many columns as fit cards of at least 150
/// (scaled with the text), up to four.
class _ServiceGrid extends StatelessWidget {
  const _ServiceGrid({required this.services, required this.onSelected});

  final List<ServiceKind> services;
  final ValueChanged<ServiceKind> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return EqualHeightGrid(
      minChildWidth: MediaQuery.textScalerOf(context).scale(150),
      children: [
        for (final kind in services)
          SDGACard(
            effect: SDGACardEffect.stroke,
            onTap: () => onSelected(kind),
            icon: SDGAFeaturedIcon(
              icon: Icon(kind.icon),
              circular: true,
              size: SDGAFeaturedIconSizes.medium,
              style: SDGAFeaturedIconStyle.light,
              color: SDGAWidgetColor.neutral,
            ),
            title: Text(kind.title(l10n)),
            description: Text(
              kind.description(l10n),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );
  }
}

class ServicesHomePatternPage extends BasePatternPage {
  const ServicesHomePatternPage({super.key});

  @override
  State<ServicesHomePatternPage> createState() =>
      _ServicesHomePatternPageState();
}

class _ServicesHomePatternPageState
    extends BasePatternPageState<ServicesHomePatternPage> {
  HomeTab _tab = HomeTab.home;

  @override
  List<Object?> get screenConfig => [_tab];

  @override
  String get routeName => kPatternHomeRoute;

  @override
  Widget buildScreen(BuildContext context) =>
      ServicesHomeScreen(initialTab: _tab);

  @override
  List<Widget> buildProperties() {
    return [
      buildSelectionProperty(
        title: l10n.patternPropDestination,
        value: _tab.label(l10n),
        values: HomeTab.values,
        getText: (tab) => tab.label(l10n),
        onSelected: (tab) => setState(() => _tab = tab),
      ),
    ];
  }
}
