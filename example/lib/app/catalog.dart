import 'package:example/example.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdga_icons/sdga_icons.dart';

/// A section of the catalog, shown as a group in the navigation and on the
/// home page.
enum CatalogGroup {
  foundations(SDGAIconsStroke.paintBoard),
  patterns(SDGAIconsStroke.smartPhone01),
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
    CatalogGroup.patterns => l10n.groupPatterns,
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
    this.isNew = false,
  });

  /// A stable, language-independent identifier, e.g. for tests.
  final String id;
  final CatalogGroup group;
  final IconData icon;
  final String Function(AppLocalizations l10n) title;
  final String Function(AppLocalizations l10n) description;
  final WidgetBuilder builder;

  /// Whether the page shows something added in the current release; the
  /// catalog marks it "New".
  final bool isNew;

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
  // Screen patterns: whole screens built from the components.
  CatalogEntry(
    id: 'patternSignIn',
    isNew: true,
    group: CatalogGroup.patterns,
    icon: SDGAIconsStroke.userCircle,
    title: (l) => l.pagePatternSignInTitle,
    description: (l) => l.pagePatternSignInDescription,
    builder: (_) => const SignInPatternPage(),
  ),
  CatalogEntry(
    id: 'patternServicesHome',
    isNew: true,
    group: CatalogGroup.patterns,
    icon: SDGAIconsStroke.home01,
    title: (l) => l.pagePatternServicesHomeTitle,
    description: (l) => l.pagePatternServicesHomeDescription,
    builder: (_) => const ServicesHomePatternPage(),
  ),
  CatalogEntry(
    id: 'patternServicePage',
    group: CatalogGroup.patterns,
    icon: SDGAIconsStroke.informationCircle,
    title: (l) => l.pagePatternServicePageTitle,
    description: (l) => l.pagePatternServicePageDescription,
    builder: (_) => const ServicePagePatternPage(),
  ),
  CatalogEntry(
    id: 'patternApplication',
    isNew: true,
    group: CatalogGroup.patterns,
    icon: SDGAIconsStroke.noteEdit,
    title: (l) => l.pagePatternApplicationTitle,
    description: (l) => l.pagePatternApplicationDescription,
    builder: (_) => const ApplicationPatternPage(),
  ),
  CatalogEntry(
    id: 'patternResult',
    group: CatalogGroup.patterns,
    icon: SDGAIconsStroke.checkmarkCircle02,
    title: (l) => l.pagePatternResultTitle,
    description: (l) => l.pagePatternResultDescription,
    builder: (_) => const ResultPatternPage(),
  ),
  CatalogEntry(
    id: 'patternRequestList',
    isNew: true,
    group: CatalogGroup.patterns,
    icon: SDGAIconsStroke.files01,
    title: (l) => l.pagePatternRequestListTitle,
    description: (l) => l.pagePatternRequestListDescription,
    builder: (_) => const RequestListPatternPage(),
  ),
  CatalogEntry(
    id: 'patternRequestDetails',
    isNew: true,
    group: CatalogGroup.patterns,
    icon: SDGAIconsStroke.fileValidation,
    title: (l) => l.pagePatternRequestDetailsTitle,
    description: (l) => l.pagePatternRequestDetailsDescription,
    builder: (_) => const RequestDetailsPatternPage(),
  ),
  CatalogEntry(
    id: 'patternSettings',
    group: CatalogGroup.patterns,
    icon: SDGAIconsStroke.settings02,
    title: (l) => l.pagePatternSettingsTitle,
    description: (l) => l.pagePatternSettingsDescription,
    builder: (_) => const SettingsPatternPage(),
  ),
  // Actions
  CatalogEntry(
    id: 'buttons',
    isNew: true,
    group: CatalogGroup.actions,
    icon: SDGAIconsStroke.cursorPointer02,
    title: (l) => l.pageButtonsTitle,
    description: (l) => l.pageButtonsDescription,
    builder: (_) => const ButtonsPage(),
  ),
  CatalogEntry(
    id: 'bottomActionBar',
    isNew: true,
    group: CatalogGroup.actions,
    icon: SDGAIconsStroke.layoutBottom,
    title: (l) => l.pageBottomActionBarTitle,
    description: (l) => l.pageBottomActionBarDescription,
    builder: (_) => const BottomActionBarPage(),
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
    isNew: true,
    group: CatalogGroup.forms,
    icon: SDGAIconsStroke.textFont,
    title: (l) => l.pageTextInputTitle,
    description: (l) => l.pageTextInputDescription,
    builder: (_) => const TextInputPage(),
  ),
  CatalogEntry(
    id: 'numberInput',
    isNew: true,
    group: CatalogGroup.forms,
    icon: SDGAIconsStroke.calculator,
    title: (l) => l.pageNumberInputTitle,
    description: (l) => l.pageNumberInputDescription,
    builder: (_) => const NumberInputPage(),
  ),
  CatalogEntry(
    id: 'otpInput',
    isNew: true,
    group: CatalogGroup.forms,
    icon: SDGAIconsStroke.passwordValidation,
    title: (l) => l.pageOtpInputTitle,
    description: (l) => l.pageOtpInputDescription,
    builder: (_) => const OtpInputPage(),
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
    isNew: true,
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
    id: 'formValidation',
    isNew: true,
    group: CatalogGroup.forms,
    icon: SDGAIconsStroke.checkList,
    title: (l) => l.pageFormValidationTitle,
    description: (l) => l.pageFormValidationDescription,
    builder: (_) => const FormValidationPage(),
  ),
  CatalogEntry(
    id: 'filtration',
    isNew: true,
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
    isNew: true,
    group: CatalogGroup.content,
    icon: SDGAIconsStroke.arrowUpDown,
    title: (l) => l.pageAccordionsTitle,
    description: (l) => l.pageAccordionsDescription,
    builder: (_) => const AccordionsPage(),
  ),
  CatalogEntry(
    id: 'amount',
    isNew: true,
    group: CatalogGroup.content,
    icon: SDGAIconsStroke.money01,
    title: (l) => l.pageAmountTitle,
    description: (l) => l.pageAmountDescription,
    builder: (_) => const AmountPage(),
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
    isNew: true,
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
    id: 'descriptionList',
    isNew: true,
    group: CatalogGroup.content,
    icon: SDGAIconsStroke.leftToRightListDash,
    title: (l) => l.pageDescriptionListTitle,
    description: (l) => l.pageDescriptionListDescription,
    builder: (_) => const DescriptionListPage(),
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
    id: 'emptyState',
    isNew: true,
    group: CatalogGroup.feedback,
    icon: SDGAIconsStroke.folderOpen,
    title: (l) => l.pageEmptyStateTitle,
    description: (l) => l.pageEmptyStateDescription,
    builder: (_) => const EmptyStatePage(),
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
  CatalogEntry(
    id: 'ratingSheet',
    group: CatalogGroup.feedback,
    icon: SDGAIconsStroke.starSquare,
    title: (l) => l.pageRatingSheetTitle,
    description: (l) => l.pageRatingSheetDescription,
    builder: (_) => const RatingSheetPage(),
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
    isNew: true,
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
