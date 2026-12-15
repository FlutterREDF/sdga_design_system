import 'package:example/components/components.dart';
import 'package:example/l10n/app_localizations.dart';
import 'package:example/main.dart';
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

part 'home_app_bar.dart';
part 'home_app_bar_options.dart';
part 'home_drawer.dart';
part 'home_drawer_options.dart';

enum _Pages {
  accordions('Accordions'),
  appBar('App Bar'),
  avatars('Avatars'),
  badge('Badge'),
  banners('Banners'),
  buttons('Buttons'),
  cards('Cards'),
  checkboxes('Checkboxes'),
  contentSwitchers('Content Switchers'),
  datePicker('Date picker'),
  drawer('Drawer'),
  dropdown('Dropdown'),
  fileUpload('File Upload'),
  inlineAlert('Inline Alert'),
  link('Link'),
  list('List'),
  menu('Menu'),
  modals('Modals'),
  navigationBar('Navigation Bar'),
  notificationToast('Notification Toast'),
  pagination('Pagination'),
  radio('Radio'),
  rating('Rating'),
  spinners('Spinners'),
  stepper('Stepper'),
  switchPage('Switch'),
  tabs('Tabs'),
  tags('Tags'),
  textInput('Text input'),
  tooltip('Tooltip');

  final String text;

  const _Pages(this.text);
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final HomeDrawerOptions _drawerOptions = HomeDrawerOptions();
  final HomeAppBarOptions _appBarOptions = HomeAppBarOptions();
  _Pages _currentPage = _Pages.buttons;

  void _onAppBarOptionsUpdated() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _appBarOptions.addListener(_onAppBarOptionsUpdated);
  }

  @override
  void dispose() {
    _appBarOptions.removeListener(_onAppBarOptionsUpdated);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = SDGAColorScheme.of(context);

    return HomeAppBarOptionsWrapper(
      options: _appBarOptions,
      child: HomeDrawerOptionsWrapper(
        options: _drawerOptions,
        child: Scaffold(
          backgroundColor: colors.backgrounds.white,
          drawerScrimColor: SDGAColors.blackAlpha.alpha30,
          drawer: _HomeDrawer(
            options: _drawerOptions,
            currentPage: _currentPage,
            onPageSelected: (context, page) {
              Scaffold.of(context).closeDrawer();
              setState(() {
                _currentPage = page;
              });
            },
          ),
          // Only on the App Bar page: with no actions, SDGAAppBar implies a
          // button that opens it (see automaticallyImplyActions).
          endDrawer:
              _currentPage == _Pages.appBar && _appBarOptions.showEndDrawer
              ? _buildEndDrawer()
              : null,
          appBar: _HomeAppBar(
            options: _appBarOptions,
            currentPage: _currentPage,
          ),
          body: Directionality(
            textDirection: TextDirection.ltr,
            child: _getPage(),
          ),
        ),
      ),
    );
  }

  Widget _buildEndDrawer() {
    final l10n = AppLocalizations.of(context)!;
    return Builder(
      builder: (context) {
        return SDGADrawer(
          items: [
            SDGADrawerItem(
              label: l10n.profile,
              leading: const SDGAIcon(SDGAIconsStroke.user),
              onTap: () => Scaffold.of(context).closeEndDrawer(),
            ),
            SDGADrawerItem(
              label: l10n.settings,
              leading: const SDGAIcon(SDGAIconsStroke.settings01),
              onTap: () => Scaffold.of(context).closeEndDrawer(),
            ),
          ],
        );
      },
    );
  }

  Widget _getPage() {
    switch (_currentPage) {
      case _Pages.accordions:
        return const AccordionsPage();
      case _Pages.appBar:
        return const AppBarPage();
      case _Pages.avatars:
        return const AvatarsPage();
      case _Pages.badge:
        return const BadgePage();
      case _Pages.banners:
        return const BannersPage();
      case _Pages.buttons:
        return const ButtonsPage();
      case _Pages.cards:
        return const CardsPage();
      case _Pages.checkboxes:
        return const CheckboxesPage();
      case _Pages.contentSwitchers:
        return const ContentSwitchersPage();
      case _Pages.datePicker:
        return const DatePickerPage();
      case _Pages.drawer:
        return const DrawerPage();
      case _Pages.dropdown:
        return const DropdownPage();
      case _Pages.fileUpload:
        return const FileUploadPage();
      case _Pages.inlineAlert:
        return const InlineAlertPage();
      case _Pages.link:
        return const LinkPage();
      case _Pages.list:
        return const ListPage();
      case _Pages.menu:
        return const MenuPage();
      case _Pages.modals:
        return const ModalsPage();
      case _Pages.navigationBar:
        return const NavigationBarPage();
      case _Pages.notificationToast:
        return const NotificationToastPage();
      case _Pages.pagination:
        return const PaginationPage();
      case _Pages.radio:
        return const RadioPage();
      case _Pages.rating:
        return const RatingPage();
      case _Pages.spinners:
        return const SpinnersPage();
      case _Pages.stepper:
        return const StepperPage();
      case _Pages.switchPage:
        return const SwitchPage();
      case _Pages.tabs:
        return const TabsPage();
      case _Pages.tags:
        return const TagsPage();
      case _Pages.textInput:
        return const TextInputPage();
      case _Pages.tooltip:
        return const TooltipPage();
    }
  }
}
