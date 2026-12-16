import 'package:example/example.dart';
// Kept for Flutter < 3.50 support (material_ui/cupertino_ui need 3.50).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// A section of the catalog, shown as a group in the navigation and on the
/// home page.
enum CatalogGroup {
  foundations(SDGAIconsStroke.paintBoard),
  actions(SDGAIconsStroke.mouse13),
  forms(SDGAIconsStroke.typeCursor),
  navigation(SDGAIconsStroke.navigation03),
  content(SDGAIconsStroke.dashboardSquare02),
  feedback(SDGAIconsStroke.notification01),
  loading(SDGAIconsStroke.loading01);

  const CatalogGroup(this.icon);

  final IconData icon;

  String title(AppLocalizations l10n) => switch (this) {
    CatalogGroup.foundations => l10n.groupFoundations,
    CatalogGroup.actions => l10n.groupActions,
    CatalogGroup.forms => l10n.groupForms,
    CatalogGroup.navigation => l10n.groupNavigation,
    CatalogGroup.content => l10n.groupContent,
    CatalogGroup.feedback => l10n.groupFeedback,
    CatalogGroup.loading => l10n.groupLoading,
  };
}

/// One page of the app: a component demo or a Foundations page.
@immutable
class CatalogEntry {
  const CatalogEntry({
    required this.id,
    required this.group,
    required this.icon,
    required this.title,
    required this.description,
    required this.builder,
  });

  /// A stable, language-independent identifier, e.g. for tests.
  final String id;
  final CatalogGroup group;
  final IconData icon;
  final String Function(AppLocalizations l10n) title;
  final String Function(AppLocalizations l10n) description;
  final WidgetBuilder builder;

  @override
  String toString() => 'CatalogEntry($id)';
}

/// Every page of the app, in navigation order within each group.
///
/// The navigation, the home page and the tests are all built from this list,
/// so adding a page here is all it takes to make it reachable (and tested).
final List<CatalogEntry> catalog = [
  // Foundations
  CatalogEntry(
    id: 'colors',
    group: CatalogGroup.foundations,
    icon: SDGAIconsStroke.colors,
    title: (l) => l.pageColorsTitle,
    description: (l) => l.pageColorsDescription,
    builder: (_) => const ColorsPage(),
  ),
  CatalogEntry(
    id: 'typography',
    group: CatalogGroup.foundations,
    icon: SDGAIconsStroke.textFont,
    title: (l) => l.pageTypographyTitle,
    description: (l) => l.pageTypographyDescription,
    builder: (_) => const TypographyPage(),
  ),
  CatalogEntry(
    id: 'shadows',
    group: CatalogGroup.foundations,
    icon: SDGAIconsStroke.layers01,
    title: (l) => l.pageShadowsTitle,
    description: (l) => l.pageShadowsDescription,
    builder: (_) => const ShadowsPage(),
  ),
  CatalogEntry(
    id: 'icons',
    group: CatalogGroup.foundations,
    icon: SDGAIconsStroke.dashboardCircle,
    title: (l) => l.pageIconsTitle,
    description: (l) => l.pageIconsDescription,
    builder: (_) => const IconsPage(),
  ),
  // Actions
  CatalogEntry(
    id: 'buttons',
    group: CatalogGroup.actions,
    icon: SDGAIconsStroke.cursorPointer02,
    title: (l) => l.pageButtonsTitle,
    description: (l) => l.pageButtonsDescription,
    builder: (_) => const ButtonsPage(),
  ),
  CatalogEntry(
    id: 'chips',
    group: CatalogGroup.actions,
    icon: SDGAIconsStroke.filterHorizontal,
    title: (l) => l.pageChipsTitle,
    description: (l) => l.pageChipsDescription,
    builder: (_) => const ChipsPage(),
  ),
  CatalogEntry(
    id: 'link',
    group: CatalogGroup.actions,
    icon: SDGAIconsStroke.link01,
    title: (l) => l.pageLinkTitle,
    description: (l) => l.pageLinkDescription,
    builder: (_) => const LinkPage(),
  ),
  // Forms and inputs
  CatalogEntry(
    id: 'checkboxes',
    group: CatalogGroup.forms,
    icon: SDGAIconsStroke.checkmarkSquare02,
    title: (l) => l.pageCheckboxesTitle,
    description: (l) => l.pageCheckboxesDescription,
    builder: (_) => const CheckboxesPage(),
  ),
  CatalogEntry(
    id: 'radio',
    group: CatalogGroup.forms,
    icon: SDGAIconsStroke.radioButton,
    title: (l) => l.pageRadioTitle,
    description: (l) => l.pageRadioDescription,
    builder: (_) => const RadioPage(),
  ),
  CatalogEntry(
    id: 'switch',
    group: CatalogGroup.forms,
    icon: SDGAIconsStroke.toggleOn,
    title: (l) => l.pageSwitchTitle,
    description: (l) => l.pageSwitchDescription,
    builder: (_) => const SwitchPage(),
  ),
  CatalogEntry(
    id: 'slider',
    group: CatalogGroup.forms,
    icon: SDGAIconsStroke.slidersHorizontal,
    title: (l) => l.pageSliderTitle,
    description: (l) => l.pageSliderDescription,
    builder: (_) => const SliderPage(),
  ),
  CatalogEntry(
    id: 'textInput',
    group: CatalogGroup.forms,
    icon: SDGAIconsStroke.textFont,
    title: (l) => l.pageTextInputTitle,
    description: (l) => l.pageTextInputDescription,
    builder: (_) => const TextInputPage(),
  ),
  CatalogEntry(
    id: 'numberInput',
    group: CatalogGroup.forms,
    icon: SDGAIconsStroke.calculator,
    title: (l) => l.pageNumberInputTitle,
    description: (l) => l.pageNumberInputDescription,
    builder: (_) => const NumberInputPage(),
  ),
  CatalogEntry(
    id: 'dropdown',
    group: CatalogGroup.forms,
    icon: SDGAIconsStroke.arrowDown01,
    title: (l) => l.pageDropdownTitle,
    description: (l) => l.pageDropdownDescription,
    builder: (_) => const DropdownPage(),
  ),
  CatalogEntry(
    id: 'datePicker',
    group: CatalogGroup.forms,
    icon: SDGAIconsStroke.calendar03,
    title: (l) => l.pageDatePickerTitle,
    description: (l) => l.pageDatePickerDescription,
    builder: (_) => const DatePickerPage(),
  ),
  CatalogEntry(
    id: 'fileUpload',
    group: CatalogGroup.forms,
    icon: SDGAIconsStroke.cloudUpload,
    title: (l) => l.pageFileUploadTitle,
    description: (l) => l.pageFileUploadDescription,
    builder: (_) => const FileUploadPage(),
  ),
  CatalogEntry(
    id: 'filtration',
    group: CatalogGroup.forms,
    icon: SDGAIconsStroke.filter,
    title: (l) => l.pageFiltrationTitle,
    description: (l) => l.pageFiltrationDescription,
    builder: (_) => const FiltrationPage(),
  ),
  CatalogEntry(
    id: 'rating',
    group: CatalogGroup.forms,
    icon: SDGAIconsStroke.star,
    title: (l) => l.pageRatingTitle,
    description: (l) => l.pageRatingDescription,
    builder: (_) => const RatingPage(),
  ),
  // Navigation
  CatalogEntry(
    id: 'appBar',
    group: CatalogGroup.navigation,
    icon: SDGAIconsStroke.layoutTop,
    title: (l) => l.pageAppBarTitle,
    description: (l) => l.pageAppBarDescription,
    builder: (_) => const AppBarPage(),
  ),
  CatalogEntry(
    id: 'drawer',
    group: CatalogGroup.navigation,
    icon: SDGAIconsStroke.sidebarLeft,
    title: (l) => l.pageDrawerTitle,
    description: (l) => l.pageDrawerDescription,
    builder: (_) => const DrawerPage(),
  ),
  CatalogEntry(
    id: 'navigationBar',
    group: CatalogGroup.navigation,
    icon: SDGAIconsStroke.layoutBottom,
    title: (l) => l.pageNavigationBarTitle,
    description: (l) => l.pageNavigationBarDescription,
    builder: (_) => const NavigationBarPage(),
  ),
  CatalogEntry(
    id: 'tabs',
    group: CatalogGroup.navigation,
    icon: SDGAIconsStroke.browser,
    title: (l) => l.pageTabsTitle,
    description: (l) => l.pageTabsDescription,
    builder: (_) => const TabsPage(),
  ),
  CatalogEntry(
    id: 'menu',
    group: CatalogGroup.navigation,
    icon: SDGAIconsStroke.menu01,
    title: (l) => l.pageMenuTitle,
    description: (l) => l.pageMenuDescription,
    builder: (_) => const MenuPage(),
  ),
  CatalogEntry(
    id: 'pagination',
    group: CatalogGroup.navigation,
    icon: SDGAIconsStroke.moreHorizontal,
    title: (l) => l.pagePaginationTitle,
    description: (l) => l.pagePaginationDescription,
    builder: (_) => const PaginationPage(),
  ),
  CatalogEntry(
    id: 'stepper',
    group: CatalogGroup.navigation,
    icon: SDGAIconsStroke.workflowSquare01,
    title: (l) => l.pageStepperTitle,
    description: (l) => l.pageStepperDescription,
    builder: (_) => const StepperPage(),
  ),
  CatalogEntry(
    id: 'radialStepper',
    group: CatalogGroup.navigation,
    icon: SDGAIconsStroke.loading03,
    title: (l) => l.pageRadialStepperTitle,
    description: (l) => l.pageRadialStepperDescription,
    builder: (_) => const RadialStepperPage(),
  ),
  // Content display
  CatalogEntry(
    id: 'accordions',
    group: CatalogGroup.content,
    icon: SDGAIconsStroke.arrowUpDown,
    title: (l) => l.pageAccordionsTitle,
    description: (l) => l.pageAccordionsDescription,
    builder: (_) => const AccordionsPage(),
  ),
  CatalogEntry(
    id: 'avatars',
    group: CatalogGroup.content,
    icon: SDGAIconsStroke.userCircle,
    title: (l) => l.pageAvatarsTitle,
    description: (l) => l.pageAvatarsDescription,
    builder: (_) => const AvatarsPage(),
  ),
  CatalogEntry(
    id: 'badge',
    group: CatalogGroup.content,
    icon: SDGAIconsStroke.notificationSquare,
    title: (l) => l.pageBadgeTitle,
    description: (l) => l.pageBadgeDescription,
    builder: (_) => const BadgePage(),
  ),
  CatalogEntry(
    id: 'cards',
    group: CatalogGroup.content,
    icon: SDGAIconsStroke.creditCard,
    title: (l) => l.pageCardsTitle,
    description: (l) => l.pageCardsDescription,
    builder: (_) => const CardsPage(),
  ),
  CatalogEntry(
    id: 'carousel',
    group: CatalogGroup.content,
    icon: SDGAIconsStroke.image01,
    title: (l) => l.pageCarouselTitle,
    description: (l) => l.pageCarouselDescription,
    builder: (_) => const CarouselPage(),
  ),
  CatalogEntry(
    id: 'contentSwitchers',
    group: CatalogGroup.content,
    icon: SDGAIconsStroke.toggleOff,
    title: (l) => l.pageContentSwitchersTitle,
    description: (l) => l.pageContentSwitchersDescription,
    builder: (_) => const ContentSwitchersPage(),
  ),
  CatalogEntry(
    id: 'list',
    group: CatalogGroup.content,
    icon: SDGAIconsStroke.listView,
    title: (l) => l.pageListTitle,
    description: (l) => l.pageListDescription,
    builder: (_) => const ListPage(),
  ),
  CatalogEntry(
    id: 'tags',
    group: CatalogGroup.content,
    icon: SDGAIconsStroke.tag01,
    title: (l) => l.pageTagsTitle,
    description: (l) => l.pageTagsDescription,
    builder: (_) => const TagsPage(),
  ),
  CatalogEntry(
    id: 'tooltip',
    group: CatalogGroup.content,
    icon: SDGAIconsStroke.message01,
    title: (l) => l.pageTooltipTitle,
    description: (l) => l.pageTooltipDescription,
    builder: (_) => const TooltipPage(),
  ),
  // Feedback
  CatalogEntry(
    id: 'banners',
    group: CatalogGroup.feedback,
    icon: SDGAIconsStroke.megaphone01,
    title: (l) => l.pageBannersTitle,
    description: (l) => l.pageBannersDescription,
    builder: (_) => const BannersPage(),
  ),
  CatalogEntry(
    id: 'inlineAlert',
    group: CatalogGroup.feedback,
    icon: SDGAIconsStroke.alertCircle,
    title: (l) => l.pageInlineAlertTitle,
    description: (l) => l.pageInlineAlertDescription,
    builder: (_) => const InlineAlertPage(),
  ),
  CatalogEntry(
    id: 'notificationToast',
    group: CatalogGroup.feedback,
    icon: SDGAIconsStroke.notification03,
    title: (l) => l.pageNotificationToastTitle,
    description: (l) => l.pageNotificationToastDescription,
    builder: (_) => const NotificationToastPage(),
  ),
  CatalogEntry(
    id: 'modals',
    group: CatalogGroup.feedback,
    icon: SDGAIconsStroke.squareSquare,
    title: (l) => l.pageModalsTitle,
    description: (l) => l.pageModalsDescription,
    builder: (_) => const ModalsPage(),
  ),
  // Loading
  CatalogEntry(
    id: 'spinners',
    group: CatalogGroup.loading,
    icon: SDGAIconsStroke.loading02,
    title: (l) => l.pageSpinnersTitle,
    description: (l) => l.pageSpinnersDescription,
    builder: (_) => const SpinnersPage(),
  ),
  CatalogEntry(
    id: 'progressBars',
    group: CatalogGroup.loading,
    icon: SDGAIconsStroke.chartBarLine,
    title: (l) => l.pageProgressBarsTitle,
    description: (l) => l.pageProgressBarsDescription,
    builder: (_) => const ProgressBarsPage(),
  ),
  CatalogEntry(
    id: 'circularProgressBar',
    group: CatalogGroup.loading,
    icon: SDGAIconsStroke.pieChart,
    title: (l) => l.pageCircularProgressBarTitle,
    description: (l) => l.pageCircularProgressBarDescription,
    builder: (_) => const CircularProgressBarPage(),
  ),
  CatalogEntry(
    id: 'skeleton',
    group: CatalogGroup.loading,
    icon: SDGAIconsStroke.imageComposition,
    title: (l) => l.pageSkeletonTitle,
    description: (l) => l.pageSkeletonDescription,
    builder: (_) => const SkeletonPage(),
  ),
];

/// The entry with [id].
CatalogEntry catalogEntry(String id) =>
    catalog.firstWhere((entry) => entry.id == id);
