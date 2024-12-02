import 'package:example/components/components.dart';
import 'package:example/main.dart';
import 'package:flutter/material.dart';
import 'package:sdga_design_system/sdga_design_system.dart';
import 'package:sdga_icons/sdga_icons.dart';

part 'home_drawer.dart';
part 'home_drawer_options.dart';

enum _Pages {
  accordions('Accordions'),
  appBar('App Bar', false),
  avatars('Avatars'),
  banners('Banners'),
  buttons('Buttons'),
  cards('Cards'),
  checkboxes('Checkboxes'),
  contentSwitchers('Content Switchers'),
  datePicker('Date picker', false),
  drawer('Drawer'),
  dropdown('Dropdown'),
  fileUpload('File Upload'),
  inlineAlert('Inline Alert'),
  link('Link'),
  list('List'),
  menu('Menu'),
  modals('Modals'),
  navigationBar('Navigation Bar', false),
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
  final bool done;

  const _Pages(this.text, [this.done = true]);
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final HomeDrawerOptions _options = HomeDrawerOptions();
  _Pages _currentPage = _Pages.datePicker;

  @override
  Widget build(BuildContext context) {
    final colors = SDGAColorScheme.of(context);
    final isLight = Theme.of(context).brightness == Brightness.light;

    return HomeDrawerOptionsWrapper(
      options: _options,
      child: Scaffold(
        backgroundColor: colors.backgrounds.white,
        drawerScrimColor: SDGAColors.blackAlpha.alpha30,
        drawer: _HomeDrawer(
          options: _options,
          currentPage: _currentPage,
          onPageSelected: (context, page) {
            Scaffold.of(context).closeDrawer();
            setState(() {
              _currentPage = page;
            });
          },
        ),
        appBar: AppBar(
          backgroundColor: colors.backgrounds.white,
          title: Text(
            _currentPage.text,
            style: SDGATextStyles.textSmallSemiBold
                .copyWith(color: colors.texts.defaultColor),
          ),
          elevation: 1,
          scrolledUnderElevation: 1,
          surfaceTintColor: colors.backgrounds.white,
          shadowColor: colors.borders.neutralSecondary,
          leading: Builder(builder: (context) {
            return Center(
              child: SDGATooltip(
                inverted: true,
                triggerMode: TooltipTriggerMode.tap,
                semanticMessage: "Open Drawer",
                body: const Text("Open Drawer"),
                child: SDGAButton.icon(
                  style: SDGAButtonStyle.secondary,
                  icon: const SDGAIcon(SDGAIconsStroke.menu02),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
            );
          }),
          centerTitle: true,
          actions: [
            SDGATooltip(
              inverted: true,
              triggerMode: TooltipTriggerMode.tap,
              semanticMessage: "Toggle Theme",
              body: const Text("Toggle Theme"),
              child: SDGAButton.icon(
                style: SDGAButtonStyle.secondary,
                icon: SDGAIcon(
                    isLight ? SDGAIconsSolid.moon02 : SDGAIconsSolid.sun02),
                onPressed: () => AppSettings.of(context).toggleTheme(),
              ),
            ),
            const SizedBox(width: SDGANumbers.spacingMD),
          ],
        ),
        body: Directionality(
          textDirection: TextDirection.ltr,
          child: _getPage(),
        ),
      ),
    );
  }

  Widget _getPage() {
    switch (_currentPage) {
      case _Pages.accordions:
        return const AccordionsPage();
      case _Pages.appBar:
        return const Padding(
          padding: EdgeInsets.all(SDGANumbers.spacingLG),
          child: Center(child: SDGAPlaceholder(message: 'Work in progress')),
        );
      case _Pages.avatars:
        return const AvatarsPage();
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
        return const Padding(
          padding: EdgeInsets.all(SDGANumbers.spacingLG),
          child: Center(child: SDGAPlaceholder(message: 'Work in progress')),
        );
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
        return const Padding(
          padding: EdgeInsets.all(SDGANumbers.spacingLG),
          child: Center(child: SDGAPlaceholder(message: 'Work in progress')),
        );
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
