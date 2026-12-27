import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'SDGA Design System'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @catalogHeadline.
  ///
  /// In en, this message translates to:
  /// **'Saudi DGA design system for Flutter'**
  String get catalogHeadline;

  /// No description provided for @catalogIntro.
  ///
  /// In en, this message translates to:
  /// **'Browse the components and foundations, try their options live, and check them in light and dark mode, in English and Arabic, and with large text.'**
  String get catalogIntro;

  /// No description provided for @catalogSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get catalogSearchLabel;

  /// No description provided for @catalogSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search components'**
  String get catalogSearchHint;

  /// No description provided for @catalogFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get catalogFilterAll;

  /// No description provided for @catalogNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results for “{query}”'**
  String catalogNoResults(Object query);

  /// No description provided for @catalogNoResultsHint.
  ///
  /// In en, this message translates to:
  /// **'Try another name, in English or Arabic.'**
  String get catalogNoResultsHint;

  /// No description provided for @catalogClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get catalogClearSearch;

  /// No description provided for @catalogItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String catalogItemCount(int count);

  /// No description provided for @settingsLanguageButton.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get settingsLanguageButton;

  /// No description provided for @settingsLanguageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch to Arabic'**
  String get settingsLanguageTooltip;

  /// No description provided for @settingsDarkModeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch to dark mode'**
  String get settingsDarkModeTooltip;

  /// No description provided for @settingsLightModeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch to light mode'**
  String get settingsLightModeTooltip;

  /// No description provided for @settingsTextSizeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Text size: {percent}% (tap to change)'**
  String settingsTextSizeTooltip(int percent);

  /// No description provided for @propertiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Properties'**
  String get propertiesTitle;

  /// No description provided for @propertiesButton.
  ///
  /// In en, this message translates to:
  /// **'Properties'**
  String get propertiesButton;

  /// No description provided for @propertiesNone.
  ///
  /// In en, this message translates to:
  /// **'This component has nothing to configure.'**
  String get propertiesNone;

  /// No description provided for @directionLtrLabel.
  ///
  /// In en, this message translates to:
  /// **'Always left to right'**
  String get directionLtrLabel;

  /// No description provided for @directionRtlLabel.
  ///
  /// In en, this message translates to:
  /// **'Always right to left'**
  String get directionRtlLabel;

  /// No description provided for @groupFoundations.
  ///
  /// In en, this message translates to:
  /// **'Foundations'**
  String get groupFoundations;

  /// No description provided for @groupActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get groupActions;

  /// No description provided for @groupForms.
  ///
  /// In en, this message translates to:
  /// **'Forms and inputs'**
  String get groupForms;

  /// No description provided for @groupNavigation.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get groupNavigation;

  /// No description provided for @groupContent.
  ///
  /// In en, this message translates to:
  /// **'Content display'**
  String get groupContent;

  /// No description provided for @groupFeedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get groupFeedback;

  /// No description provided for @groupLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get groupLoading;

  /// No description provided for @pageColorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get pageColorsTitle;

  /// No description provided for @pageColorsDescription.
  ///
  /// In en, this message translates to:
  /// **'Theme color tokens of SDGAColorScheme and the base palettes, in the current mode.'**
  String get pageColorsDescription;

  /// No description provided for @pageTypographyTitle.
  ///
  /// In en, this message translates to:
  /// **'Typography'**
  String get pageTypographyTitle;

  /// No description provided for @pageTypographyDescription.
  ///
  /// In en, this message translates to:
  /// **'The SDGATextStyles scale in IBM Plex Sans Arabic, with sample text in both languages.'**
  String get pageTypographyDescription;

  /// No description provided for @pageShadowsTitle.
  ///
  /// In en, this message translates to:
  /// **'Shadows'**
  String get pageShadowsTitle;

  /// No description provided for @pageShadowsDescription.
  ///
  /// In en, this message translates to:
  /// **'The SDGAShadows elevation levels on cards.'**
  String get pageShadowsDescription;

  /// No description provided for @pageIconsTitle.
  ///
  /// In en, this message translates to:
  /// **'Icons'**
  String get pageIconsTitle;

  /// No description provided for @pageIconsDescription.
  ///
  /// In en, this message translates to:
  /// **'A selection of the sdga_icons Stroke and Solid icons, with sizes and colors.'**
  String get pageIconsDescription;

  /// No description provided for @pageButtonsTitle.
  ///
  /// In en, this message translates to:
  /// **'Buttons'**
  String get pageButtonsTitle;

  /// No description provided for @pageButtonsDescription.
  ///
  /// In en, this message translates to:
  /// **'Trigger an action. Primary, secondary, subtle, transparent, destructive and floating buttons.'**
  String get pageButtonsDescription;

  /// No description provided for @pageChipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Chips'**
  String get pageChipsTitle;

  /// No description provided for @pageChipsDescription.
  ///
  /// In en, this message translates to:
  /// **'Compact elements to filter, select or remove options.'**
  String get pageChipsDescription;

  /// No description provided for @pageLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get pageLinkTitle;

  /// No description provided for @pageLinkDescription.
  ///
  /// In en, this message translates to:
  /// **'Navigates to another page or resource, inline or on its own.'**
  String get pageLinkDescription;

  /// No description provided for @pageCheckboxesTitle.
  ///
  /// In en, this message translates to:
  /// **'Checkboxes'**
  String get pageCheckboxesTitle;

  /// No description provided for @pageCheckboxesDescription.
  ///
  /// In en, this message translates to:
  /// **'Select one or more options, including an indeterminate state.'**
  String get pageCheckboxesDescription;

  /// No description provided for @pageRadioTitle.
  ///
  /// In en, this message translates to:
  /// **'Radio buttons'**
  String get pageRadioTitle;

  /// No description provided for @pageRadioDescription.
  ///
  /// In en, this message translates to:
  /// **'Select exactly one option from a list.'**
  String get pageRadioDescription;

  /// No description provided for @pageSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get pageSwitchTitle;

  /// No description provided for @pageSwitchDescription.
  ///
  /// In en, this message translates to:
  /// **'Turns a setting on or off immediately.'**
  String get pageSwitchDescription;

  /// No description provided for @pageSliderTitle.
  ///
  /// In en, this message translates to:
  /// **'Slider'**
  String get pageSliderTitle;

  /// No description provided for @pageSliderDescription.
  ///
  /// In en, this message translates to:
  /// **'Picks a value or a range by dragging a handle.'**
  String get pageSliderDescription;

  /// No description provided for @pageTextInputTitle.
  ///
  /// In en, this message translates to:
  /// **'Text input'**
  String get pageTextInputTitle;

  /// No description provided for @pageTextInputDescription.
  ///
  /// In en, this message translates to:
  /// **'Single and multi-line text fields with label, helper, error and affixes.'**
  String get pageTextInputDescription;

  /// No description provided for @pageNumberInputTitle.
  ///
  /// In en, this message translates to:
  /// **'Number input'**
  String get pageNumberInputTitle;

  /// No description provided for @pageNumberInputDescription.
  ///
  /// In en, this message translates to:
  /// **'A numeric field with step buttons, limits and sizes.'**
  String get pageNumberInputDescription;

  /// No description provided for @pageOtpInputTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification code input'**
  String get pageOtpInputTitle;

  /// No description provided for @pageOtpInputDescription.
  ///
  /// In en, this message translates to:
  /// **'One cell per digit for SMS codes and PINs, with autofill, paste and an error state.'**
  String get pageOtpInputDescription;

  /// No description provided for @pageDropdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Dropdown'**
  String get pageDropdownTitle;

  /// No description provided for @pageDropdownDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose one or more options from a list, with optional search.'**
  String get pageDropdownDescription;

  /// No description provided for @pageDatePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Date picker'**
  String get pageDatePickerTitle;

  /// No description provided for @pageDatePickerDescription.
  ///
  /// In en, this message translates to:
  /// **'Pick a date or a range of dates, in a dialog or inline.'**
  String get pageDatePickerDescription;

  /// No description provided for @pageFileUploadTitle.
  ///
  /// In en, this message translates to:
  /// **'File upload'**
  String get pageFileUploadTitle;

  /// No description provided for @pageFileUploadDescription.
  ///
  /// In en, this message translates to:
  /// **'Attach files, with upload progress and errors.'**
  String get pageFileUploadDescription;

  /// No description provided for @pageFiltrationTitle.
  ///
  /// In en, this message translates to:
  /// **'Filtration'**
  String get pageFiltrationTitle;

  /// No description provided for @pageFiltrationDescription.
  ///
  /// In en, this message translates to:
  /// **'A filter bar and panel to narrow down long lists.'**
  String get pageFiltrationDescription;

  /// No description provided for @pageRatingTitle.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get pageRatingTitle;

  /// No description provided for @pageRatingDescription.
  ///
  /// In en, this message translates to:
  /// **'Shows or collects a star rating.'**
  String get pageRatingDescription;

  /// No description provided for @pageAppBarTitle.
  ///
  /// In en, this message translates to:
  /// **'App bar'**
  String get pageAppBarTitle;

  /// No description provided for @pageAppBarDescription.
  ///
  /// In en, this message translates to:
  /// **'The top bar with title, navigation and actions.'**
  String get pageAppBarDescription;

  /// No description provided for @pageDrawerTitle.
  ///
  /// In en, this message translates to:
  /// **'Drawer'**
  String get pageDrawerTitle;

  /// No description provided for @pageDrawerDescription.
  ///
  /// In en, this message translates to:
  /// **'A side menu for the main sections of an app.'**
  String get pageDrawerDescription;

  /// No description provided for @pageNavigationBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Navigation bar'**
  String get pageNavigationBarTitle;

  /// No description provided for @pageNavigationBarDescription.
  ///
  /// In en, this message translates to:
  /// **'Bottom navigation between the top-level destinations.'**
  String get pageNavigationBarDescription;

  /// No description provided for @pageTabsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tabs'**
  String get pageTabsTitle;

  /// No description provided for @pageTabsDescription.
  ///
  /// In en, this message translates to:
  /// **'Switch between related views on the same page.'**
  String get pageTabsDescription;

  /// No description provided for @pageMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get pageMenuTitle;

  /// No description provided for @pageMenuDescription.
  ///
  /// In en, this message translates to:
  /// **'A list of actions that opens from a button.'**
  String get pageMenuDescription;

  /// No description provided for @pagePaginationTitle.
  ///
  /// In en, this message translates to:
  /// **'Pagination'**
  String get pagePaginationTitle;

  /// No description provided for @pagePaginationDescription.
  ///
  /// In en, this message translates to:
  /// **'Moves between pages of results.'**
  String get pagePaginationDescription;

  /// No description provided for @pageStepperTitle.
  ///
  /// In en, this message translates to:
  /// **'Stepper'**
  String get pageStepperTitle;

  /// No description provided for @pageStepperDescription.
  ///
  /// In en, this message translates to:
  /// **'Shows progress through the steps of a process.'**
  String get pageStepperDescription;

  /// No description provided for @pageRadialStepperTitle.
  ///
  /// In en, this message translates to:
  /// **'Radial stepper'**
  String get pageRadialStepperTitle;

  /// No description provided for @pageRadialStepperDescription.
  ///
  /// In en, this message translates to:
  /// **'A compact circular step counter for multi-step flows.'**
  String get pageRadialStepperDescription;

  /// No description provided for @pageAccordionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Accordions'**
  String get pageAccordionsTitle;

  /// No description provided for @pageAccordionsDescription.
  ///
  /// In en, this message translates to:
  /// **'Expandable sections that show and hide content.'**
  String get pageAccordionsDescription;

  /// No description provided for @pageAmountTitle.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get pageAmountTitle;

  /// No description provided for @pageAmountDescription.
  ///
  /// In en, this message translates to:
  /// **'An amount in Saudi riyals with the new Riyal sign.'**
  String get pageAmountDescription;

  /// No description provided for @pageAvatarsTitle.
  ///
  /// In en, this message translates to:
  /// **'Avatars'**
  String get pageAvatarsTitle;

  /// No description provided for @pageAvatarsDescription.
  ///
  /// In en, this message translates to:
  /// **'A person or entity as a picture, initials or icon, alone or in groups.'**
  String get pageAvatarsDescription;

  /// No description provided for @pageBadgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Badge'**
  String get pageBadgeTitle;

  /// No description provided for @pageBadgeDescription.
  ///
  /// In en, this message translates to:
  /// **'A small count or status dot on another element.'**
  String get pageBadgeDescription;

  /// No description provided for @pageCardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get pageCardsTitle;

  /// No description provided for @pageCardsDescription.
  ///
  /// In en, this message translates to:
  /// **'Group related content and actions in a container.'**
  String get pageCardsDescription;

  /// No description provided for @pageCarouselTitle.
  ///
  /// In en, this message translates to:
  /// **'Carousel'**
  String get pageCarouselTitle;

  /// No description provided for @pageCarouselDescription.
  ///
  /// In en, this message translates to:
  /// **'Slides through images or content, with arrows and indicators.'**
  String get pageCarouselDescription;

  /// No description provided for @pageContentSwitchersTitle.
  ///
  /// In en, this message translates to:
  /// **'Content switcher'**
  String get pageContentSwitchersTitle;

  /// No description provided for @pageContentSwitchersDescription.
  ///
  /// In en, this message translates to:
  /// **'Switch between alternative views of the same content.'**
  String get pageContentSwitchersDescription;

  /// No description provided for @pageListTitle.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get pageListTitle;

  /// No description provided for @pageListDescription.
  ///
  /// In en, this message translates to:
  /// **'Rows of text with optional icons, controls and actions.'**
  String get pageListDescription;

  /// No description provided for @pageTagsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get pageTagsTitle;

  /// No description provided for @pageTagsDescription.
  ///
  /// In en, this message translates to:
  /// **'Label, categorize or show the status of items.'**
  String get pageTagsDescription;

  /// No description provided for @pageTooltipTitle.
  ///
  /// In en, this message translates to:
  /// **'Tooltip'**
  String get pageTooltipTitle;

  /// No description provided for @pageTooltipDescription.
  ///
  /// In en, this message translates to:
  /// **'A short hint shown on hover, focus or long press.'**
  String get pageTooltipDescription;

  /// No description provided for @pageBannersTitle.
  ///
  /// In en, this message translates to:
  /// **'Banners'**
  String get pageBannersTitle;

  /// No description provided for @pageBannersDescription.
  ///
  /// In en, this message translates to:
  /// **'A prominent message across the top of a page.'**
  String get pageBannersDescription;

  /// No description provided for @pageInlineAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Inline alert'**
  String get pageInlineAlertTitle;

  /// No description provided for @pageInlineAlertDescription.
  ///
  /// In en, this message translates to:
  /// **'A contextual message inside the content.'**
  String get pageInlineAlertDescription;

  /// No description provided for @pageNotificationToastTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification toast'**
  String get pageNotificationToastTitle;

  /// No description provided for @pageNotificationToastDescription.
  ///
  /// In en, this message translates to:
  /// **'A brief message that appears over the content.'**
  String get pageNotificationToastDescription;

  /// No description provided for @pageModalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Modals'**
  String get pageModalsTitle;

  /// No description provided for @pageModalsDescription.
  ///
  /// In en, this message translates to:
  /// **'Dialogs and bottom sheets that need the user’s attention.'**
  String get pageModalsDescription;

  /// No description provided for @pageSpinnersTitle.
  ///
  /// In en, this message translates to:
  /// **'Spinners'**
  String get pageSpinnersTitle;

  /// No description provided for @pageSpinnersDescription.
  ///
  /// In en, this message translates to:
  /// **'An indeterminate loading indicator.'**
  String get pageSpinnersDescription;

  /// No description provided for @pageProgressBarsTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress bar'**
  String get pageProgressBarsTitle;

  /// No description provided for @pageProgressBarsDescription.
  ///
  /// In en, this message translates to:
  /// **'Linear progress of a task, determinate or not.'**
  String get pageProgressBarsDescription;

  /// No description provided for @pageCircularProgressBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Circular progress bar'**
  String get pageCircularProgressBarTitle;

  /// No description provided for @pageCircularProgressBarDescription.
  ///
  /// In en, this message translates to:
  /// **'Circular progress of a task with its percentage.'**
  String get pageCircularProgressBarDescription;

  /// No description provided for @pageSkeletonTitle.
  ///
  /// In en, this message translates to:
  /// **'Skeleton'**
  String get pageSkeletonTitle;

  /// No description provided for @pageSkeletonDescription.
  ///
  /// In en, this message translates to:
  /// **'Placeholders that show the layout while content loads.'**
  String get pageSkeletonDescription;

  /// No description provided for @propRequestFocus.
  ///
  /// In en, this message translates to:
  /// **'Move focus here'**
  String get propRequestFocus;

  /// No description provided for @propStyle.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get propStyle;

  /// No description provided for @propSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get propSize;

  /// No description provided for @propColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get propColor;

  /// No description provided for @propType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get propType;

  /// No description provided for @propDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get propDisabled;

  /// No description provided for @propRounded.
  ///
  /// In en, this message translates to:
  /// **'Rounded'**
  String get propRounded;

  /// No description provided for @propLeadingIcon.
  ///
  /// In en, this message translates to:
  /// **'Leading icon'**
  String get propLeadingIcon;

  /// No description provided for @propTrailingIcon.
  ///
  /// In en, this message translates to:
  /// **'Trailing icon'**
  String get propTrailingIcon;

  /// No description provided for @propIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get propIcon;

  /// No description provided for @propLabel.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get propLabel;

  /// No description provided for @propTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get propTitle;

  /// No description provided for @propDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get propDescription;

  /// No description provided for @propHelperText.
  ///
  /// In en, this message translates to:
  /// **'Helper text'**
  String get propHelperText;

  /// No description provided for @propError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get propError;

  /// No description provided for @propRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get propRequired;

  /// No description provided for @propValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get propValue;

  /// No description provided for @propSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get propSelected;

  /// No description provided for @propAnimation.
  ///
  /// In en, this message translates to:
  /// **'Animation'**
  String get propAnimation;

  /// No description provided for @propOrientation.
  ///
  /// In en, this message translates to:
  /// **'Orientation'**
  String get propOrientation;

  /// No description provided for @propCount.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get propCount;

  /// No description provided for @propActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get propActions;

  /// No description provided for @propCloseButton.
  ///
  /// In en, this message translates to:
  /// **'Close button'**
  String get propCloseButton;

  /// No description provided for @propOnColor.
  ///
  /// In en, this message translates to:
  /// **'On color'**
  String get propOnColor;

  /// No description provided for @optExtraSmall.
  ///
  /// In en, this message translates to:
  /// **'Extra small'**
  String get optExtraSmall;

  /// No description provided for @optSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get optSmall;

  /// No description provided for @optMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get optMedium;

  /// No description provided for @optLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get optLarge;

  /// No description provided for @optExtraLarge.
  ///
  /// In en, this message translates to:
  /// **'Extra large'**
  String get optExtraLarge;

  /// No description provided for @optNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get optNeutral;

  /// No description provided for @optBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get optBrand;

  /// No description provided for @optOnColor.
  ///
  /// In en, this message translates to:
  /// **'On color'**
  String get optOnColor;

  /// No description provided for @optInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get optInfo;

  /// No description provided for @optSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get optSuccess;

  /// No description provided for @optWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get optWarning;

  /// No description provided for @optError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get optError;

  /// No description provided for @optHorizontal.
  ///
  /// In en, this message translates to:
  /// **'Horizontal'**
  String get optHorizontal;

  /// No description provided for @optVertical.
  ///
  /// In en, this message translates to:
  /// **'Vertical'**
  String get optVertical;

  /// No description provided for @optDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get optDefault;

  /// No description provided for @optNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get optNone;

  /// No description provided for @optPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get optPrimary;

  /// No description provided for @optSecondary.
  ///
  /// In en, this message translates to:
  /// **'Secondary'**
  String get optSecondary;

  /// No description provided for @cityRiyadh.
  ///
  /// In en, this message translates to:
  /// **'Riyadh'**
  String get cityRiyadh;

  /// No description provided for @cityJeddah.
  ///
  /// In en, this message translates to:
  /// **'Jeddah'**
  String get cityJeddah;

  /// No description provided for @cityMakkah.
  ///
  /// In en, this message translates to:
  /// **'Makkah'**
  String get cityMakkah;

  /// No description provided for @cityMadinah.
  ///
  /// In en, this message translates to:
  /// **'Madinah'**
  String get cityMadinah;

  /// No description provided for @cityDammam.
  ///
  /// In en, this message translates to:
  /// **'Dammam'**
  String get cityDammam;

  /// No description provided for @cityAbha.
  ///
  /// In en, this message translates to:
  /// **'Abha'**
  String get cityAbha;

  /// No description provided for @cityTabuk.
  ///
  /// In en, this message translates to:
  /// **'Tabuk'**
  String get cityTabuk;

  /// No description provided for @cityAlUla.
  ///
  /// In en, this message translates to:
  /// **'AlUla'**
  String get cityAlUla;

  /// No description provided for @demoPersonName.
  ///
  /// In en, this message translates to:
  /// **'Sara Alqahtani'**
  String get demoPersonName;

  /// No description provided for @demoPersonInitials.
  ///
  /// In en, this message translates to:
  /// **'SQ'**
  String get demoPersonInitials;

  /// No description provided for @demoPersonEmail.
  ///
  /// In en, this message translates to:
  /// **'sara@example.sa'**
  String get demoPersonEmail;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @learnMore.
  ///
  /// In en, this message translates to:
  /// **'Learn more'**
  String get learnMore;

  /// No description provided for @arabicNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name (Arabic)'**
  String get arabicNameLabel;

  /// No description provided for @arabicNameHelper.
  ///
  /// In en, this message translates to:
  /// **'The keyboard opens in Arabic where supported'**
  String get arabicNameHelper;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailLabel;

  /// No description provided for @emailHelper.
  ///
  /// In en, this message translates to:
  /// **'The keyboard opens in English where supported'**
  String get emailHelper;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @amountHelper.
  ///
  /// In en, this message translates to:
  /// **'Tabbing into the field selects the whole amount'**
  String get amountHelper;

  /// No description provided for @nationalIdLabel.
  ///
  /// In en, this message translates to:
  /// **'National ID'**
  String get nationalIdLabel;

  /// No description provided for @nationalIdHint.
  ///
  /// In en, this message translates to:
  /// **'10 digits'**
  String get nationalIdHint;

  /// No description provided for @nationalIdRequired.
  ///
  /// In en, this message translates to:
  /// **'National ID is required'**
  String get nationalIdRequired;

  /// No description provided for @nationalIdInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter 10 digits starting with 1 or 2'**
  String get nationalIdInvalid;

  /// No description provided for @nationalIdFormatTitle.
  ///
  /// In en, this message translates to:
  /// **'National ID format'**
  String get nationalIdFormatTitle;

  /// No description provided for @nationalIdFormatBody.
  ///
  /// In en, this message translates to:
  /// **'Citizen IDs start with 1 and resident IDs start with 2. Both have 10 digits.'**
  String get nationalIdFormatBody;

  /// No description provided for @validate.
  ///
  /// In en, this message translates to:
  /// **'Validate'**
  String get validate;

  /// No description provided for @dropdownKeyboardHint.
  ///
  /// In en, this message translates to:
  /// **'Keyboard: use the arrow keys to highlight an option, Enter to select it and Esc to close the menu. Type to filter when search is on.'**
  String get dropdownKeyboardHint;

  /// No description provided for @radioKeyboardHint.
  ///
  /// In en, this message translates to:
  /// **'Use arrow keys to move between options'**
  String get radioKeyboardHint;

  /// No description provided for @tooltipWideBody.
  ///
  /// In en, this message translates to:
  /// **'This bubble uses constraints to grow up to 320px wide before the text wraps'**
  String get tooltipWideBody;

  /// No description provided for @openDialog.
  ///
  /// In en, this message translates to:
  /// **'Open Dialog'**
  String get openDialog;

  /// No description provided for @deleteFileTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete file?'**
  String get deleteFileTitle;

  /// No description provided for @deleteFileContent.
  ///
  /// In en, this message translates to:
  /// **'This file will be permanently deleted from your documents. This action cannot be undone.'**
  String get deleteFileContent;

  /// No description provided for @controlsReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Read-only'**
  String get controlsReadOnly;

  /// No description provided for @controlsWithLabel.
  ///
  /// In en, this message translates to:
  /// **'With label'**
  String get controlsWithLabel;

  /// No description provided for @controlsAlertMessage.
  ///
  /// In en, this message translates to:
  /// **'Alert message'**
  String get controlsAlertMessage;

  /// No description provided for @controlsAlertType.
  ///
  /// In en, this message translates to:
  /// **'Alert type'**
  String get controlsAlertType;

  /// No description provided for @controlsLabelSection.
  ///
  /// In en, this message translates to:
  /// **'Label and messages'**
  String get controlsLabelSection;

  /// No description provided for @controlsStateSection.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get controlsStateSection;

  /// No description provided for @controlsLongLabel.
  ///
  /// In en, this message translates to:
  /// **'Long label'**
  String get controlsLongLabel;

  /// No description provided for @buttonsTypeButton.
  ///
  /// In en, this message translates to:
  /// **'Button'**
  String get buttonsTypeButton;

  /// No description provided for @buttonsTypeIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon only'**
  String get buttonsTypeIcon;

  /// No description provided for @buttonsTypeDestructive.
  ///
  /// In en, this message translates to:
  /// **'Destructive'**
  String get buttonsTypeDestructive;

  /// No description provided for @buttonsTypeDestructiveIcon.
  ///
  /// In en, this message translates to:
  /// **'Destructive icon'**
  String get buttonsTypeDestructiveIcon;

  /// No description provided for @buttonsTypeMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get buttonsTypeMenu;

  /// No description provided for @buttonsTypeFab.
  ///
  /// In en, this message translates to:
  /// **'Floating'**
  String get buttonsTypeFab;

  /// No description provided for @buttonsTypeClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get buttonsTypeClose;

  /// No description provided for @buttonsStylePrimaryBrand.
  ///
  /// In en, this message translates to:
  /// **'Primary (brand)'**
  String get buttonsStylePrimaryBrand;

  /// No description provided for @buttonsStylePrimaryNeutral.
  ///
  /// In en, this message translates to:
  /// **'Primary (neutral)'**
  String get buttonsStylePrimaryNeutral;

  /// No description provided for @buttonsStyleSecondaryOutline.
  ///
  /// In en, this message translates to:
  /// **'Secondary outline'**
  String get buttonsStyleSecondaryOutline;

  /// No description provided for @buttonsStyleSubtle.
  ///
  /// In en, this message translates to:
  /// **'Subtle'**
  String get buttonsStyleSubtle;

  /// No description provided for @buttonsStyleTransparent.
  ///
  /// In en, this message translates to:
  /// **'Transparent'**
  String get buttonsStyleTransparent;

  /// No description provided for @buttonsLabel.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get buttonsLabel;

  /// No description provided for @buttonsLongText.
  ///
  /// In en, this message translates to:
  /// **'Submit the application and continue to the review step'**
  String get buttonsLongText;

  /// No description provided for @buttonsMenuLabel.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get buttonsMenuLabel;

  /// No description provided for @buttonsFabLabel.
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get buttonsFabLabel;

  /// No description provided for @buttonsShowLabel.
  ///
  /// In en, this message translates to:
  /// **'With label'**
  String get buttonsShowLabel;

  /// No description provided for @buttonsSingleLine.
  ///
  /// In en, this message translates to:
  /// **'Single line (maxLines: 1)'**
  String get buttonsSingleLine;

  /// No description provided for @buttonsLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get buttonsLoading;

  /// No description provided for @buttonsAllStyles.
  ///
  /// In en, this message translates to:
  /// **'Show all styles'**
  String get buttonsAllStyles;

  /// No description provided for @buttonsShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get buttonsShare;

  /// No description provided for @chipsBehavior.
  ///
  /// In en, this message translates to:
  /// **'Behavior'**
  String get chipsBehavior;

  /// No description provided for @chipsBehaviorFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get chipsBehaviorFilter;

  /// No description provided for @chipsBehaviorAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get chipsBehaviorAction;

  /// No description provided for @chipsBehaviorRemovable.
  ///
  /// In en, this message translates to:
  /// **'Removable'**
  String get chipsBehaviorRemovable;

  /// No description provided for @chipsBehaviorStatic.
  ///
  /// In en, this message translates to:
  /// **'Static'**
  String get chipsBehaviorStatic;

  /// No description provided for @chipsBehaviorHint.
  ///
  /// In en, this message translates to:
  /// **'Filter chips toggle, action chips run an action, removable chips only react to their delete button.'**
  String get chipsBehaviorHint;

  /// No description provided for @chipsSelectedCities.
  ///
  /// In en, this message translates to:
  /// **'Selected: {cities}'**
  String chipsSelectedCities(String cities);

  /// No description provided for @chipsNoneSelected.
  ///
  /// In en, this message translates to:
  /// **'Nothing selected'**
  String get chipsNoneSelected;

  /// No description provided for @chipsLastPressed.
  ///
  /// In en, this message translates to:
  /// **'Last tapped: {city}'**
  String chipsLastPressed(String city);

  /// No description provided for @linkText.
  ///
  /// In en, this message translates to:
  /// **'Visit the help center'**
  String get linkText;

  /// No description provided for @linkLongText.
  ///
  /// In en, this message translates to:
  /// **'Read the full terms and conditions of the service agreement'**
  String get linkLongText;

  /// No description provided for @linkInline.
  ///
  /// In en, this message translates to:
  /// **'Inline'**
  String get linkInline;

  /// No description provided for @linkVisited.
  ///
  /// In en, this message translates to:
  /// **'Visited'**
  String get linkVisited;

  /// No description provided for @linkSentenceBefore.
  ///
  /// In en, this message translates to:
  /// **'Not sure what to do next? '**
  String get linkSentenceBefore;

  /// No description provided for @linkSentenceAfter.
  ///
  /// In en, this message translates to:
  /// **' for step-by-step guides.'**
  String get linkSentenceAfter;

  /// No description provided for @linkInSentence.
  ///
  /// In en, this message translates to:
  /// **'Show in a sentence'**
  String get linkInSentence;

  /// No description provided for @checkboxesLabel.
  ///
  /// In en, this message translates to:
  /// **'Subscribe to the newsletter'**
  String get checkboxesLabel;

  /// No description provided for @checkboxesHelper.
  ///
  /// In en, this message translates to:
  /// **'We send one email a month with service updates.'**
  String get checkboxesHelper;

  /// No description provided for @checkboxesAlert.
  ///
  /// In en, this message translates to:
  /// **'Accept the terms to continue'**
  String get checkboxesAlert;

  /// No description provided for @checkboxesIndeterminate.
  ///
  /// In en, this message translates to:
  /// **'Indeterminate'**
  String get checkboxesIndeterminate;

  /// No description provided for @checkboxesGroup.
  ///
  /// In en, this message translates to:
  /// **'Group with “select all”'**
  String get checkboxesGroup;

  /// No description provided for @checkboxesSelectAll.
  ///
  /// In en, this message translates to:
  /// **'All cities'**
  String get checkboxesSelectAll;

  /// No description provided for @radioLabel.
  ///
  /// In en, this message translates to:
  /// **'Deliver to my national address'**
  String get radioLabel;

  /// No description provided for @radioHelper.
  ///
  /// In en, this message translates to:
  /// **'Your registered address in the national address service.'**
  String get radioHelper;

  /// No description provided for @radioAlert.
  ///
  /// In en, this message translates to:
  /// **'Choose a delivery option'**
  String get radioAlert;

  /// No description provided for @radioGroup.
  ///
  /// In en, this message translates to:
  /// **'Group (keyboard navigation)'**
  String get radioGroup;

  /// No description provided for @radioGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick-up city'**
  String get radioGroupTitle;

  /// No description provided for @switchLabel.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get switchLabel;

  /// No description provided for @switchHelper.
  ///
  /// In en, this message translates to:
  /// **'Get a message when your request status changes.'**
  String get switchHelper;

  /// No description provided for @switchAlert.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for this device'**
  String get switchAlert;

  /// No description provided for @switchTrailing.
  ///
  /// In en, this message translates to:
  /// **'Switch at the end'**
  String get switchTrailing;

  /// No description provided for @switchOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get switchOn;

  /// No description provided for @switchOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get switchOff;

  /// No description provided for @sliderVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get sliderVolume;

  /// No description provided for @sliderVolumeHelper.
  ///
  /// In en, this message translates to:
  /// **'Applies to all your devices'**
  String get sliderVolumeHelper;

  /// No description provided for @sliderPriceRange.
  ///
  /// In en, this message translates to:
  /// **'Price range'**
  String get sliderPriceRange;

  /// No description provided for @sliderPriceHelper.
  ///
  /// In en, this message translates to:
  /// **'Drag either handle'**
  String get sliderPriceHelper;

  /// No description provided for @sliderRange.
  ///
  /// In en, this message translates to:
  /// **'Range (two handles)'**
  String get sliderRange;

  /// No description provided for @sliderDiscrete.
  ///
  /// In en, this message translates to:
  /// **'Steps of 10'**
  String get sliderDiscrete;

  /// No description provided for @sliderShowValue.
  ///
  /// In en, this message translates to:
  /// **'Show value'**
  String get sliderShowValue;

  /// No description provided for @sliderPercent.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String sliderPercent(String value);

  /// No description provided for @ratingBrandColors.
  ///
  /// In en, this message translates to:
  /// **'Brand colors'**
  String get ratingBrandColors;

  /// No description provided for @ratingFractions.
  ///
  /// In en, this message translates to:
  /// **'Half stars'**
  String get ratingFractions;

  /// No description provided for @ratingInteractive.
  ///
  /// In en, this message translates to:
  /// **'Interactive'**
  String get ratingInteractive;

  /// No description provided for @ratingValue.
  ///
  /// In en, this message translates to:
  /// **'{value} out of 5'**
  String ratingValue(String value);

  /// No description provided for @ratingPrompt.
  ///
  /// In en, this message translates to:
  /// **'How was your experience?'**
  String get ratingPrompt;

  /// No description provided for @ratingKeyboardHint.
  ///
  /// In en, this message translates to:
  /// **'Arrow keys change the rating when it has focus.'**
  String get ratingKeyboardHint;

  /// No description provided for @numberStyleLighter.
  ///
  /// In en, this message translates to:
  /// **'Lighter'**
  String get numberStyleLighter;

  /// No description provided for @numberStyleDarker.
  ///
  /// In en, this message translates to:
  /// **'Darker'**
  String get numberStyleDarker;

  /// No description provided for @numberMode.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get numberMode;

  /// No description provided for @numberModeInteger.
  ///
  /// In en, this message translates to:
  /// **'Whole numbers'**
  String get numberModeInteger;

  /// No description provided for @numberModeDecimal.
  ///
  /// In en, this message translates to:
  /// **'Two decimal places'**
  String get numberModeDecimal;

  /// No description provided for @numberBounds.
  ///
  /// In en, this message translates to:
  /// **'Limits (0 to 10)'**
  String get numberBounds;

  /// No description provided for @numberButtons.
  ///
  /// In en, this message translates to:
  /// **'Step buttons'**
  String get numberButtons;

  /// No description provided for @numberButtonStyle.
  ///
  /// In en, this message translates to:
  /// **'Button style'**
  String get numberButtonStyle;

  /// No description provided for @numberButtonSolid.
  ///
  /// In en, this message translates to:
  /// **'Solid'**
  String get numberButtonSolid;

  /// No description provided for @numberButtonSubtle.
  ///
  /// In en, this message translates to:
  /// **'Subtle'**
  String get numberButtonSubtle;

  /// No description provided for @numberQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get numberQuantity;

  /// No description provided for @numberBetween.
  ///
  /// In en, this message translates to:
  /// **'Between 0 and 10'**
  String get numberBetween;

  /// No description provided for @numberAny.
  ///
  /// In en, this message translates to:
  /// **'Any number'**
  String get numberAny;

  /// No description provided for @numberInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid quantity'**
  String get numberInvalid;

  /// No description provided for @numberValue.
  ///
  /// In en, this message translates to:
  /// **'Value: {value}'**
  String numberValue(String value);

  /// No description provided for @numberEmpty.
  ///
  /// In en, this message translates to:
  /// **'empty'**
  String get numberEmpty;

  /// No description provided for @numberKeyboardHint.
  ///
  /// In en, this message translates to:
  /// **'Arrow up and down change the value; hold a button to repeat.'**
  String get numberKeyboardHint;

  /// No description provided for @numberFormSection.
  ///
  /// In en, this message translates to:
  /// **'In a form'**
  String get numberFormSection;

  /// No description provided for @numberGuests.
  ///
  /// In en, this message translates to:
  /// **'Guests'**
  String get numberGuests;

  /// No description provided for @numberGuestsHelper.
  ///
  /// In en, this message translates to:
  /// **'From 1 to 8 guests'**
  String get numberGuestsHelper;

  /// No description provided for @numberGuestsRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the number of guests'**
  String get numberGuestsRequired;

  /// No description provided for @numberSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get numberSubmit;

  /// No description provided for @numberSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted: {count} guests'**
  String numberSubmitted(String count);

  /// No description provided for @inputStyleDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get inputStyleDefault;

  /// No description provided for @inputStyleLighter.
  ///
  /// In en, this message translates to:
  /// **'Lighter'**
  String get inputStyleLighter;

  /// No description provided for @inputStyleDarker.
  ///
  /// In en, this message translates to:
  /// **'Darker'**
  String get inputStyleDarker;

  /// No description provided for @inputSectionState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get inputSectionState;

  /// No description provided for @inputSectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get inputSectionLabel;

  /// No description provided for @inputSectionContent.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get inputSectionContent;

  /// No description provided for @inputSectionAffixes.
  ///
  /// In en, this message translates to:
  /// **'Prefix and suffix'**
  String get inputSectionAffixes;

  /// No description provided for @inputReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Read only'**
  String get inputReadOnly;

  /// No description provided for @inputShowLabel.
  ///
  /// In en, this message translates to:
  /// **'Show label'**
  String get inputShowLabel;

  /// No description provided for @inputLargeLabel.
  ///
  /// In en, this message translates to:
  /// **'Large label'**
  String get inputLargeLabel;

  /// No description provided for @inputSemiBoldLabel.
  ///
  /// In en, this message translates to:
  /// **'Semi-bold label'**
  String get inputSemiBoldLabel;

  /// No description provided for @inputShowPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Show placeholder'**
  String get inputShowPlaceholder;

  /// No description provided for @inputShowHelper.
  ///
  /// In en, this message translates to:
  /// **'Show helper text'**
  String get inputShowHelper;

  /// No description provided for @inputShowError.
  ///
  /// In en, this message translates to:
  /// **'Show error'**
  String get inputShowError;

  /// No description provided for @textInputExample.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get textInputExample;

  /// No description provided for @textInputExamplePlayground.
  ///
  /// In en, this message translates to:
  /// **'Playground'**
  String get textInputExamplePlayground;

  /// No description provided for @textInputExampleKeyboard.
  ///
  /// In en, this message translates to:
  /// **'Keyboard and selection'**
  String get textInputExampleKeyboard;

  /// No description provided for @textInputExampleValidation.
  ///
  /// In en, this message translates to:
  /// **'Validation'**
  String get textInputExampleValidation;

  /// No description provided for @textInputMultiline.
  ///
  /// In en, this message translates to:
  /// **'Multiple lines'**
  String get textInputMultiline;

  /// No description provided for @textInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get textInputLabel;

  /// No description provided for @textInputHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Mohammed'**
  String get textInputHint;

  /// No description provided for @textInputHelper.
  ///
  /// In en, this message translates to:
  /// **'As written on your national ID'**
  String get textInputHelper;

  /// No description provided for @textInputError.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get textInputError;

  /// No description provided for @textInputPrefix.
  ///
  /// In en, this message translates to:
  /// **'Prefix'**
  String get textInputPrefix;

  /// No description provided for @textInputSuffix.
  ///
  /// In en, this message translates to:
  /// **'Suffix'**
  String get textInputSuffix;

  /// No description provided for @textInputPrefixIcon.
  ///
  /// In en, this message translates to:
  /// **'Prefix icon'**
  String get textInputPrefixIcon;

  /// No description provided for @textInputSuffixIcon.
  ///
  /// In en, this message translates to:
  /// **'Suffix icon'**
  String get textInputSuffixIcon;

  /// No description provided for @textInputAffixText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get textInputAffixText;

  /// No description provided for @textInputAffixDropdown.
  ///
  /// In en, this message translates to:
  /// **'Dropdown'**
  String get textInputAffixDropdown;

  /// No description provided for @textInputAffixTextSubtle.
  ///
  /// In en, this message translates to:
  /// **'Subtle text'**
  String get textInputAffixTextSubtle;

  /// No description provided for @textInputAffixDropdownSubtle.
  ///
  /// In en, this message translates to:
  /// **'Subtle dropdown'**
  String get textInputAffixDropdownSubtle;

  /// No description provided for @textInputPrefixText.
  ///
  /// In en, this message translates to:
  /// **'Mr.'**
  String get textInputPrefixText;

  /// No description provided for @textInputSuffixText.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get textInputSuffixText;

  /// No description provided for @textInputTitleChoose.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get textInputTitleChoose;

  /// No description provided for @textInputTitleMr.
  ///
  /// In en, this message translates to:
  /// **'Mr.'**
  String get textInputTitleMr;

  /// No description provided for @textInputTitleMrs.
  ///
  /// In en, this message translates to:
  /// **'Mrs.'**
  String get textInputTitleMrs;

  /// No description provided for @textInputTitleDr.
  ///
  /// In en, this message translates to:
  /// **'Dr.'**
  String get textInputTitleDr;

  /// No description provided for @textInputTitleEng.
  ///
  /// In en, this message translates to:
  /// **'Eng.'**
  String get textInputTitleEng;

  /// No description provided for @textInputRelation.
  ///
  /// In en, this message translates to:
  /// **'Relation'**
  String get textInputRelation;

  /// No description provided for @textInputRelationSelf.
  ///
  /// In en, this message translates to:
  /// **'Self'**
  String get textInputRelationSelf;

  /// No description provided for @textInputRelationParent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get textInputRelationParent;

  /// No description provided for @textInputRelationChild.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get textInputRelationChild;

  /// No description provided for @textInputRelationSpouse.
  ///
  /// In en, this message translates to:
  /// **'Spouse'**
  String get textInputRelationSpouse;

  /// No description provided for @textInputDirectionNote.
  ///
  /// In en, this message translates to:
  /// **'The Arabic name is always typed right to left and the email left to right, whatever the app language.'**
  String get textInputDirectionNote;

  /// No description provided for @textInputEmailHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get textInputEmailHint;

  /// No description provided for @textInputValidationNote.
  ///
  /// In en, this message translates to:
  /// **'Type an ID, then tap Validate. The error has a custom “Learn more” link.'**
  String get textInputValidationNote;

  /// No description provided for @dropdownLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get dropdownLabel;

  /// No description provided for @dropdownHint.
  ///
  /// In en, this message translates to:
  /// **'Select a city'**
  String get dropdownHint;

  /// No description provided for @dropdownHelper.
  ///
  /// In en, this message translates to:
  /// **'Where you live now'**
  String get dropdownHelper;

  /// No description provided for @dropdownError.
  ///
  /// In en, this message translates to:
  /// **'Select at least one city'**
  String get dropdownError;

  /// No description provided for @dropdownLongHint.
  ///
  /// In en, this message translates to:
  /// **'Select an option'**
  String get dropdownLongHint;

  /// No description provided for @dropdownLongLabel.
  ///
  /// In en, this message translates to:
  /// **'Option'**
  String get dropdownLongLabel;

  /// No description provided for @dropdownOption.
  ///
  /// In en, this message translates to:
  /// **'Option {number}'**
  String dropdownOption(int number);

  /// No description provided for @dropdownItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get dropdownItems;

  /// No description provided for @dropdownItemsCities.
  ///
  /// In en, this message translates to:
  /// **'Cities'**
  String get dropdownItemsCities;

  /// No description provided for @dropdownItemsLong.
  ///
  /// In en, this message translates to:
  /// **'10,000 options'**
  String get dropdownItemsLong;

  /// No description provided for @dropdownMultiselect.
  ///
  /// In en, this message translates to:
  /// **'Multiple selection'**
  String get dropdownMultiselect;

  /// No description provided for @dropdownClearButton.
  ///
  /// In en, this message translates to:
  /// **'Clear button'**
  String get dropdownClearButton;

  /// No description provided for @dropdownSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get dropdownSearch;

  /// No description provided for @datePickerMode.
  ///
  /// In en, this message translates to:
  /// **'Picker'**
  String get datePickerMode;

  /// No description provided for @datePickerModeCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get datePickerModeCalendar;

  /// No description provided for @datePickerModeYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get datePickerModeYear;

  /// No description provided for @datePickerModeWheel.
  ///
  /// In en, this message translates to:
  /// **'Date wheel'**
  String get datePickerModeWheel;

  /// No description provided for @datePickerModeTimer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get datePickerModeTimer;

  /// No description provided for @datePickerModeDialog.
  ///
  /// In en, this message translates to:
  /// **'Date dialog'**
  String get datePickerModeDialog;

  /// No description provided for @datePickerModeRangeDialog.
  ///
  /// In en, this message translates to:
  /// **'Range dialog'**
  String get datePickerModeRangeDialog;

  /// No description provided for @datePickerModeField.
  ///
  /// In en, this message translates to:
  /// **'Date field'**
  String get datePickerModeField;

  /// No description provided for @datePickerFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Appointment date'**
  String get datePickerFieldLabel;

  /// No description provided for @datePickerFieldHelper.
  ///
  /// In en, this message translates to:
  /// **'Tap the field to open the date picker'**
  String get datePickerFieldHelper;

  /// No description provided for @datePickerFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Select a date'**
  String get datePickerFieldRequired;

  /// No description provided for @datePickerFieldSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get datePickerFieldSubmit;

  /// No description provided for @datePickerHijri.
  ///
  /// In en, this message translates to:
  /// **'Hijri calendar'**
  String get datePickerHijri;

  /// No description provided for @datePickerWheelMode.
  ///
  /// In en, this message translates to:
  /// **'Wheel mode'**
  String get datePickerWheelMode;

  /// No description provided for @datePickerWheelTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get datePickerWheelTime;

  /// No description provided for @datePickerWheelDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get datePickerWheelDate;

  /// No description provided for @datePickerWheelDateAndTime.
  ///
  /// In en, this message translates to:
  /// **'Date and time'**
  String get datePickerWheelDateAndTime;

  /// No description provided for @datePickerWheelMonthYear.
  ///
  /// In en, this message translates to:
  /// **'Month and year'**
  String get datePickerWheelMonthYear;

  /// No description provided for @datePickerTimerMode.
  ///
  /// In en, this message translates to:
  /// **'Timer mode'**
  String get datePickerTimerMode;

  /// No description provided for @datePickerTimerHm.
  ///
  /// In en, this message translates to:
  /// **'Hours and minutes'**
  String get datePickerTimerHm;

  /// No description provided for @datePickerTimerMs.
  ///
  /// In en, this message translates to:
  /// **'Minutes and seconds'**
  String get datePickerTimerMs;

  /// No description provided for @datePickerTimerHms.
  ///
  /// In en, this message translates to:
  /// **'Hours, minutes and seconds'**
  String get datePickerTimerHms;

  /// No description provided for @datePickerEntryMode.
  ///
  /// In en, this message translates to:
  /// **'Entry mode'**
  String get datePickerEntryMode;

  /// No description provided for @datePickerEntryCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get datePickerEntryCalendar;

  /// No description provided for @datePickerEntryInput.
  ///
  /// In en, this message translates to:
  /// **'Typing'**
  String get datePickerEntryInput;

  /// No description provided for @datePickerEntryCalendarOnly.
  ///
  /// In en, this message translates to:
  /// **'Calendar only'**
  String get datePickerEntryCalendarOnly;

  /// No description provided for @datePickerEntryInputOnly.
  ///
  /// In en, this message translates to:
  /// **'Typing only'**
  String get datePickerEntryInputOnly;

  /// No description provided for @datePickerSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected: {date}'**
  String datePickerSelected(String date);

  /// No description provided for @datePickerGregorianValue.
  ///
  /// In en, this message translates to:
  /// **'Gregorian: {date}'**
  String datePickerGregorianValue(String date);

  /// No description provided for @datePickerHijriValue.
  ///
  /// In en, this message translates to:
  /// **'Hijri: {date}'**
  String datePickerHijriValue(String date);

  /// No description provided for @datePickerDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration: {duration}'**
  String datePickerDuration(String duration);

  /// No description provided for @datePickerNoRange.
  ///
  /// In en, this message translates to:
  /// **'No range selected'**
  String get datePickerNoRange;

  /// No description provided for @datePickerRange.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String datePickerRange(String start, String end);

  /// No description provided for @datePickerOpenGregorian.
  ///
  /// In en, this message translates to:
  /// **'Gregorian'**
  String get datePickerOpenGregorian;

  /// No description provided for @datePickerOpenHijri.
  ///
  /// In en, this message translates to:
  /// **'Hijri'**
  String get datePickerOpenHijri;

  /// No description provided for @fileUploadType.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get fileUploadType;

  /// No description provided for @fileUploadSingle.
  ///
  /// In en, this message translates to:
  /// **'Single file'**
  String get fileUploadSingle;

  /// No description provided for @fileUploadMultiple.
  ///
  /// In en, this message translates to:
  /// **'Multiple files'**
  String get fileUploadMultiple;

  /// No description provided for @fileUploadStatus.
  ///
  /// In en, this message translates to:
  /// **'Sample file status'**
  String get fileUploadStatus;

  /// No description provided for @fileUploadStatusSuccess.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get fileUploadStatusSuccess;

  /// No description provided for @fileUploadStatusUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading'**
  String get fileUploadStatusUploading;

  /// No description provided for @fileUploadStatusError.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get fileUploadStatusError;

  /// No description provided for @fileUploadShowProgress.
  ///
  /// In en, this message translates to:
  /// **'Show upload progress'**
  String get fileUploadShowProgress;

  /// No description provided for @fileUploadHasFile.
  ///
  /// In en, this message translates to:
  /// **'Sample file'**
  String get fileUploadHasFile;

  /// No description provided for @fileUploadSimulate.
  ///
  /// In en, this message translates to:
  /// **'Simulate an upload'**
  String get fileUploadSimulate;

  /// No description provided for @fileUploadSimulateHint.
  ///
  /// In en, this message translates to:
  /// **'Adds a file and advances its progress. Every third upload fails. The X cancels a running upload.'**
  String get fileUploadSimulateHint;

  /// No description provided for @fileUploadLabel.
  ///
  /// In en, this message translates to:
  /// **'Supporting documents'**
  String get fileUploadLabel;

  /// No description provided for @fileUploadHelper.
  ///
  /// In en, this message translates to:
  /// **'Up to 2 MB each, in JPG, PNG or PDF format.'**
  String get fileUploadHelper;

  /// No description provided for @fileUploadSampleName.
  ///
  /// In en, this message translates to:
  /// **'national-id.png'**
  String get fileUploadSampleName;

  /// No description provided for @fileUploadDocumentName.
  ///
  /// In en, this message translates to:
  /// **'document-{number}.pdf'**
  String fileUploadDocumentName(int number);

  /// No description provided for @fileUploadSampleError.
  ///
  /// In en, this message translates to:
  /// **'The file is larger than 2 MB.'**
  String get fileUploadSampleError;

  /// No description provided for @fileUploadConnectionError.
  ///
  /// In en, this message translates to:
  /// **'The connection was lost. Upload the file again.'**
  String get fileUploadConnectionError;

  /// No description provided for @filtrationPlacement.
  ///
  /// In en, this message translates to:
  /// **'Placement'**
  String get filtrationPlacement;

  /// No description provided for @filtrationPlacementStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get filtrationPlacementStart;

  /// No description provided for @filtrationPlacementCenter.
  ///
  /// In en, this message translates to:
  /// **'Center'**
  String get filtrationPlacementCenter;

  /// No description provided for @filtrationPlacementEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get filtrationPlacementEnd;

  /// No description provided for @filtrationPresentation.
  ///
  /// In en, this message translates to:
  /// **'Panel'**
  String get filtrationPresentation;

  /// No description provided for @filtrationPresentationAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get filtrationPresentationAutomatic;

  /// No description provided for @filtrationPresentationSheet.
  ///
  /// In en, this message translates to:
  /// **'Bottom sheet'**
  String get filtrationPresentationSheet;

  /// No description provided for @filtrationPresentationAnchored.
  ///
  /// In en, this message translates to:
  /// **'Next to the button'**
  String get filtrationPresentationAnchored;

  /// No description provided for @filtrationSearchField.
  ///
  /// In en, this message translates to:
  /// **'Search field'**
  String get filtrationSearchField;

  /// No description provided for @filtrationCollapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse long lists'**
  String get filtrationCollapse;

  /// No description provided for @filtrationInlinePanel.
  ///
  /// In en, this message translates to:
  /// **'Panel in the page'**
  String get filtrationInlinePanel;

  /// No description provided for @filtrationInlinePanelHint.
  ///
  /// In en, this message translates to:
  /// **'Shows the panel in the layout, as a side column would be on a tablet.'**
  String get filtrationInlinePanelHint;

  /// No description provided for @filtrationTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtrationTitle;

  /// No description provided for @filtrationApply.
  ///
  /// In en, this message translates to:
  /// **'Show results ({count})'**
  String filtrationApply(int count);

  /// No description provided for @filtrationClear.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get filtrationClear;

  /// No description provided for @filtrationCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get filtrationCity;

  /// No description provided for @filtrationSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None selected} =1{1 selected} other{{count} selected}}'**
  String filtrationSelectedCount(int count);

  /// No description provided for @filtrationSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search cities'**
  String get filtrationSearchHint;

  /// No description provided for @filtrationSort.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get filtrationSort;

  /// No description provided for @filtrationSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get filtrationSortNewest;

  /// No description provided for @filtrationSortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get filtrationSortOldest;

  /// No description provided for @filtrationSortMostViewed.
  ///
  /// In en, this message translates to:
  /// **'Most viewed'**
  String get filtrationSortMostViewed;

  /// No description provided for @filtrationStatus.
  ///
  /// In en, this message translates to:
  /// **'Request status'**
  String get filtrationStatus;

  /// No description provided for @filtrationStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get filtrationStatusOpen;

  /// No description provided for @filtrationStatusInReview.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get filtrationStatusInReview;

  /// No description provided for @filtrationStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get filtrationStatusClosed;

  /// No description provided for @filtrationTopics.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get filtrationTopics;

  /// No description provided for @filtrationTopicHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get filtrationTopicHealth;

  /// No description provided for @filtrationTopicEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get filtrationTopicEducation;

  /// No description provided for @filtrationTopicTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get filtrationTopicTransport;

  /// No description provided for @filtrationTopicHousing.
  ///
  /// In en, this message translates to:
  /// **'Housing'**
  String get filtrationTopicHousing;

  /// No description provided for @filtrationScore.
  ///
  /// In en, this message translates to:
  /// **'Satisfaction score'**
  String get filtrationScore;

  /// No description provided for @filtrationScoreChip.
  ///
  /// In en, this message translates to:
  /// **'Score {start}–{end}'**
  String filtrationScoreChip(int start, int end);

  /// No description provided for @filtrationPrice.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get filtrationPrice;

  /// No description provided for @filtrationPriceMin.
  ///
  /// In en, this message translates to:
  /// **'Minimum'**
  String get filtrationPriceMin;

  /// No description provided for @filtrationPriceMax.
  ///
  /// In en, this message translates to:
  /// **'Maximum'**
  String get filtrationPriceMax;

  /// No description provided for @filtrationDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get filtrationDate;

  /// No description provided for @filtrationRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get filtrationRating;

  /// No description provided for @filtrationRatingHighest.
  ///
  /// In en, this message translates to:
  /// **'Highest rated'**
  String get filtrationRatingHighest;

  /// No description provided for @filtrationRatingLowest.
  ///
  /// In en, this message translates to:
  /// **'Lowest rated'**
  String get filtrationRatingLowest;

  /// No description provided for @filtrationStars.
  ///
  /// In en, this message translates to:
  /// **'Minimum stars'**
  String get filtrationStars;

  /// No description provided for @filtrationStarsChip.
  ///
  /// In en, this message translates to:
  /// **'{count}+ stars'**
  String filtrationStarsChip(int count);

  /// No description provided for @filtrationRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {filter}'**
  String filtrationRemove(String filter);

  /// No description provided for @serviceStepPersonalTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal details'**
  String get serviceStepPersonalTitle;

  /// No description provided for @serviceStepPersonalDescription.
  ///
  /// In en, this message translates to:
  /// **'Your name and ID number'**
  String get serviceStepPersonalDescription;

  /// No description provided for @serviceStepAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get serviceStepAddressTitle;

  /// No description provided for @serviceStepAddressDescription.
  ///
  /// In en, this message translates to:
  /// **'Where we deliver the card'**
  String get serviceStepAddressDescription;

  /// No description provided for @serviceStepDocumentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get serviceStepDocumentsTitle;

  /// No description provided for @serviceStepDocumentsDescription.
  ///
  /// In en, this message translates to:
  /// **'Upload the attachments'**
  String get serviceStepDocumentsDescription;

  /// No description provided for @serviceStepPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get serviceStepPaymentTitle;

  /// No description provided for @serviceStepPaymentDescription.
  ///
  /// In en, this message translates to:
  /// **'Pay the service fee'**
  String get serviceStepPaymentDescription;

  /// No description provided for @serviceStepReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get serviceStepReviewTitle;

  /// No description provided for @serviceStepReviewDescription.
  ///
  /// In en, this message translates to:
  /// **'Check and submit'**
  String get serviceStepReviewDescription;

  /// No description provided for @serviceStepDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirmation'**
  String get serviceStepDoneTitle;

  /// No description provided for @serviceStepDoneDescription.
  ///
  /// In en, this message translates to:
  /// **'Get your request number'**
  String get serviceStepDoneDescription;

  /// No description provided for @stepBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get stepBack;

  /// No description provided for @stepNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get stepNext;

  /// No description provided for @propSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get propSteps;

  /// No description provided for @propInteractive.
  ///
  /// In en, this message translates to:
  /// **'Interactive'**
  String get propInteractive;

  /// No description provided for @demoScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'My services'**
  String get demoScreenTitle;

  /// No description provided for @demoScreenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Updated today'**
  String get demoScreenSubtitle;

  /// No description provided for @demoScreenBody.
  ///
  /// In en, this message translates to:
  /// **'Page content'**
  String get demoScreenBody;

  /// No description provided for @demoBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get demoBack;

  /// No description provided for @demoSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get demoSearch;

  /// No description provided for @demoNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get demoNotifications;

  /// No description provided for @demoHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get demoHome;

  /// No description provided for @demoServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get demoServices;

  /// No description provided for @demoPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get demoPayments;

  /// No description provided for @demoMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get demoMessages;

  /// No description provided for @demoHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get demoHelp;

  /// No description provided for @demoMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get demoMore;

  /// No description provided for @appBarTypeMain.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get appBarTypeMain;

  /// No description provided for @appBarShowLeading.
  ///
  /// In en, this message translates to:
  /// **'Back button'**
  String get appBarShowLeading;

  /// No description provided for @appBarImplyLeading.
  ///
  /// In en, this message translates to:
  /// **'Imply leading button'**
  String get appBarImplyLeading;

  /// No description provided for @appBarImplyLeadingHint.
  ///
  /// In en, this message translates to:
  /// **'Shows the drawer button when there is no back button and the screen has a drawer.'**
  String get appBarImplyLeadingHint;

  /// No description provided for @appBarStartDrawer.
  ///
  /// In en, this message translates to:
  /// **'Drawer'**
  String get appBarStartDrawer;

  /// No description provided for @appBarSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Subtitle'**
  String get appBarSubtitle;

  /// No description provided for @appBarActionsCount.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get appBarActionsCount;

  /// No description provided for @appBarTabBar.
  ///
  /// In en, this message translates to:
  /// **'Tab bar'**
  String get appBarTabBar;

  /// No description provided for @appBarEndDrawer.
  ///
  /// In en, this message translates to:
  /// **'End drawer'**
  String get appBarEndDrawer;

  /// No description provided for @appBarImplyActions.
  ///
  /// In en, this message translates to:
  /// **'Imply actions button'**
  String get appBarImplyActions;

  /// No description provided for @appBarImplyActionsHint.
  ///
  /// In en, this message translates to:
  /// **'With an end drawer and no actions, the app bar adds a button that opens it. In Arabic it appears on the left.'**
  String get appBarImplyActionsHint;

  /// No description provided for @appBarBodyHint.
  ///
  /// In en, this message translates to:
  /// **'The app bar above is live: change it from the properties.'**
  String get appBarBodyHint;

  /// No description provided for @appBarTabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get appBarTabAll;

  /// No description provided for @appBarTabActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get appBarTabActive;

  /// No description provided for @appBarTabClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get appBarTabClosed;

  /// No description provided for @drawerShowHeader.
  ///
  /// In en, this message translates to:
  /// **'Header'**
  String get drawerShowHeader;

  /// No description provided for @drawerShowIcons.
  ///
  /// In en, this message translates to:
  /// **'Icons'**
  String get drawerShowIcons;

  /// No description provided for @drawerOverlay.
  ///
  /// In en, this message translates to:
  /// **'Overlay'**
  String get drawerOverlay;

  /// No description provided for @drawerOpen.
  ///
  /// In en, this message translates to:
  /// **'Open drawer'**
  String get drawerOpen;

  /// No description provided for @drawerVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get drawerVerified;

  /// No description provided for @drawerAccount.
  ///
  /// In en, this message translates to:
  /// **'Account and help'**
  String get drawerAccount;

  /// No description provided for @drawerPassports.
  ///
  /// In en, this message translates to:
  /// **'Passports'**
  String get drawerPassports;

  /// No description provided for @drawerLicences.
  ///
  /// In en, this message translates to:
  /// **'Driving licenses'**
  String get drawerLicences;

  /// No description provided for @drawerVehicles.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get drawerVehicles;

  /// No description provided for @drawerBodyHint.
  ///
  /// In en, this message translates to:
  /// **'Open the drawer from the menu button or the button below.'**
  String get drawerBodyHint;

  /// No description provided for @navBarBadge.
  ///
  /// In en, this message translates to:
  /// **'Badge'**
  String get navBarBadge;

  /// No description provided for @navBarDisableItem.
  ///
  /// In en, this message translates to:
  /// **'Disable “Payments”'**
  String get navBarDisableItem;

  /// No description provided for @navBarItemCount.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get navBarItemCount;

  /// No description provided for @navBarSelected.
  ///
  /// In en, this message translates to:
  /// **'You are on “{page}”'**
  String navBarSelected(Object page);

  /// No description provided for @tabsOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get tabsOverview;

  /// No description provided for @tabsServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get tabsServices;

  /// No description provided for @tabsRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get tabsRequests;

  /// No description provided for @tabsPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get tabsPayments;

  /// No description provided for @tabsSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get tabsSupport;

  /// No description provided for @tabsShowIcons.
  ///
  /// In en, this message translates to:
  /// **'Icons'**
  String get tabsShowIcons;

  /// No description provided for @tabsShowDivider.
  ///
  /// In en, this message translates to:
  /// **'Bottom divider'**
  String get tabsShowDivider;

  /// No description provided for @tabsDisableOne.
  ///
  /// In en, this message translates to:
  /// **'Disable “Requests”'**
  String get tabsDisableOne;

  /// No description provided for @tabsContent.
  ///
  /// In en, this message translates to:
  /// **'Content of “{tab}”'**
  String tabsContent(Object tab);

  /// No description provided for @menuOpen.
  ///
  /// In en, this message translates to:
  /// **'Open menu'**
  String get menuOpen;

  /// No description provided for @menuTrigger.
  ///
  /// In en, this message translates to:
  /// **'Trigger'**
  String get menuTrigger;

  /// No description provided for @menuTriggerIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon button'**
  String get menuTriggerIcon;

  /// No description provided for @menuTriggerButton.
  ///
  /// In en, this message translates to:
  /// **'Button with label'**
  String get menuTriggerButton;

  /// No description provided for @menuLeadingIcons.
  ///
  /// In en, this message translates to:
  /// **'Leading icons'**
  String get menuLeadingIcons;

  /// No description provided for @menuGroupFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get menuGroupFile;

  /// No description provided for @menuGroupNotify.
  ///
  /// In en, this message translates to:
  /// **'Notify me by'**
  String get menuGroupNotify;

  /// No description provided for @menuGroupStatus.
  ///
  /// In en, this message translates to:
  /// **'Request status'**
  String get menuGroupStatus;

  /// No description provided for @menuEdit.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get menuEdit;

  /// No description provided for @menuDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get menuDownload;

  /// No description provided for @menuArchived.
  ///
  /// In en, this message translates to:
  /// **'Archive (unavailable)'**
  String get menuArchived;

  /// No description provided for @menuEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get menuEmail;

  /// No description provided for @menuSms.
  ///
  /// In en, this message translates to:
  /// **'Text message'**
  String get menuSms;

  /// No description provided for @menuApp.
  ///
  /// In en, this message translates to:
  /// **'App notification'**
  String get menuApp;

  /// No description provided for @menuStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get menuStatusDraft;

  /// No description provided for @menuStatusReview.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get menuStatusReview;

  /// No description provided for @menuStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get menuStatusApproved;

  /// No description provided for @menuStatusAction.
  ///
  /// In en, this message translates to:
  /// **'Action needed'**
  String get menuStatusAction;

  /// No description provided for @menuStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get menuStatusRejected;

  /// No description provided for @menuStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get menuStatusLabel;

  /// No description provided for @menuHint.
  ///
  /// In en, this message translates to:
  /// **'Keyboard: arrow keys move between items, Enter selects, Esc closes.'**
  String get menuHint;

  /// No description provided for @paginationTotal.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get paginationTotal;

  /// No description provided for @paginationStatus.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String paginationStatus(int current, int total);

  /// No description provided for @stepperStyleCircle.
  ///
  /// In en, this message translates to:
  /// **'Circle'**
  String get stepperStyleCircle;

  /// No description provided for @stepperStyleDot.
  ///
  /// In en, this message translates to:
  /// **'Dot'**
  String get stepperStyleDot;

  /// No description provided for @stepperShowTitle.
  ///
  /// In en, this message translates to:
  /// **'Titles'**
  String get stepperShowTitle;

  /// No description provided for @stepperShowDescription.
  ///
  /// In en, this message translates to:
  /// **'Descriptions'**
  String get stepperShowDescription;

  /// No description provided for @stepperAnimations.
  ///
  /// In en, this message translates to:
  /// **'Animations'**
  String get stepperAnimations;

  /// No description provided for @stepperCompletedSteps.
  ///
  /// In en, this message translates to:
  /// **'Completed steps can be selected'**
  String get stepperCompletedSteps;

  /// No description provided for @stepperUpcomingSteps.
  ///
  /// In en, this message translates to:
  /// **'Upcoming steps can be selected'**
  String get stepperUpcomingSteps;

  /// No description provided for @radialStepperSizeOption.
  ///
  /// In en, this message translates to:
  /// **'{size} ({diameter}px)'**
  String radialStepperSizeOption(Object size, int diameter);

  /// No description provided for @radialStepperShowCount.
  ///
  /// In en, this message translates to:
  /// **'Step count'**
  String get radialStepperShowCount;

  /// No description provided for @radialStepperPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous step'**
  String get radialStepperPrevious;

  /// No description provided for @radialStepperNext.
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get radialStepperNext;

  /// No description provided for @radialStepperPreviousLabel.
  ///
  /// In en, this message translates to:
  /// **'Previous: {step}'**
  String radialStepperPreviousLabel(Object step);

  /// No description provided for @radialStepperNextLabel.
  ///
  /// In en, this message translates to:
  /// **'Next: {step}'**
  String radialStepperNextLabel(Object step);

  /// No description provided for @carouselStyleDots.
  ///
  /// In en, this message translates to:
  /// **'Dots'**
  String get carouselStyleDots;

  /// No description provided for @carouselStyleArrows.
  ///
  /// In en, this message translates to:
  /// **'Arrows'**
  String get carouselStyleArrows;

  /// No description provided for @carouselStyleDotsOnly.
  ///
  /// In en, this message translates to:
  /// **'Dots only'**
  String get carouselStyleDotsOnly;

  /// No description provided for @carouselArrowStyle.
  ///
  /// In en, this message translates to:
  /// **'Arrow style'**
  String get carouselArrowStyle;

  /// No description provided for @carouselArrowPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get carouselArrowPrimary;

  /// No description provided for @carouselArrowSubtle.
  ///
  /// In en, this message translates to:
  /// **'Subtle'**
  String get carouselArrowSubtle;

  /// No description provided for @carouselArrowSize.
  ///
  /// In en, this message translates to:
  /// **'Arrow size'**
  String get carouselArrowSize;

  /// No description provided for @carouselDotSize.
  ///
  /// In en, this message translates to:
  /// **'Dot size'**
  String get carouselDotSize;

  /// No description provided for @carouselAutoPlay.
  ///
  /// In en, this message translates to:
  /// **'Auto-play'**
  String get carouselAutoPlay;

  /// No description provided for @carouselLoop.
  ///
  /// In en, this message translates to:
  /// **'Loop'**
  String get carouselLoop;

  /// No description provided for @carouselSlideServices.
  ///
  /// In en, this message translates to:
  /// **'Digital services'**
  String get carouselSlideServices;

  /// No description provided for @carouselSlideServicesBody.
  ///
  /// In en, this message translates to:
  /// **'Over 6,000 government services online'**
  String get carouselSlideServicesBody;

  /// No description provided for @carouselSlideData.
  ///
  /// In en, this message translates to:
  /// **'Open data'**
  String get carouselSlideData;

  /// No description provided for @carouselSlideDataBody.
  ///
  /// In en, this message translates to:
  /// **'Datasets published by government entities'**
  String get carouselSlideDataBody;

  /// No description provided for @carouselSlidePlatforms.
  ///
  /// In en, this message translates to:
  /// **'Government platforms'**
  String get carouselSlidePlatforms;

  /// No description provided for @carouselSlidePlatformsBody.
  ///
  /// In en, this message translates to:
  /// **'One account for every platform'**
  String get carouselSlidePlatformsBody;

  /// No description provided for @carouselSlideAccess.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get carouselSlideAccess;

  /// No description provided for @carouselSlideAccessBody.
  ///
  /// In en, this message translates to:
  /// **'Services everyone can use'**
  String get carouselSlideAccessBody;

  /// No description provided for @accordionsIconPosition.
  ///
  /// In en, this message translates to:
  /// **'Icon position'**
  String get accordionsIconPosition;

  /// No description provided for @accordionsIconStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get accordionsIconStart;

  /// No description provided for @accordionsIconEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get accordionsIconEnd;

  /// No description provided for @accordionsFlush.
  ///
  /// In en, this message translates to:
  /// **'Flush padding'**
  String get accordionsFlush;

  /// No description provided for @accordionsFlushEnd.
  ///
  /// In en, this message translates to:
  /// **'Flush end padding'**
  String get accordionsFlushEnd;

  /// No description provided for @accordionsDisableLast.
  ///
  /// In en, this message translates to:
  /// **'Disable the last item'**
  String get accordionsDisableLast;

  /// No description provided for @accordionsQ1.
  ///
  /// In en, this message translates to:
  /// **'How do I renew my national ID?'**
  String get accordionsQ1;

  /// No description provided for @accordionsA1.
  ///
  /// In en, this message translates to:
  /// **'Sign in to the government services portal, choose “Renew national ID”, confirm your details and pay the fee. The new card is delivered to your national address.'**
  String get accordionsA1;

  /// No description provided for @accordionsQ2.
  ///
  /// In en, this message translates to:
  /// **'How long does a request take?'**
  String get accordionsQ2;

  /// No description provided for @accordionsA2.
  ///
  /// In en, this message translates to:
  /// **'Most requests are processed within three working days. You can follow the status of your request from your dashboard at any time.'**
  String get accordionsA2;

  /// No description provided for @accordionsQ3.
  ///
  /// In en, this message translates to:
  /// **'Which documents do I need?'**
  String get accordionsQ3;

  /// No description provided for @accordionsA3.
  ///
  /// In en, this message translates to:
  /// **'A valid ID, a recent personal photo with a white background and, for some services, a proof of address.'**
  String get accordionsA3;

  /// No description provided for @accordionsQ4.
  ///
  /// In en, this message translates to:
  /// **'Can someone apply on my behalf?'**
  String get accordionsQ4;

  /// No description provided for @accordionsA4.
  ///
  /// In en, this message translates to:
  /// **'Yes, with a valid electronic power of attorney registered in the system.'**
  String get accordionsA4;

  /// No description provided for @accordionsQ5.
  ///
  /// In en, this message translates to:
  /// **'Who do I contact for help?'**
  String get accordionsQ5;

  /// No description provided for @accordionsA5.
  ///
  /// In en, this message translates to:
  /// **'Call the unified number 199099 or chat with us from the help center.'**
  String get accordionsA5;

  /// No description provided for @avatarsTypeInitials.
  ///
  /// In en, this message translates to:
  /// **'Initials'**
  String get avatarsTypeInitials;

  /// No description provided for @avatarsTypeIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get avatarsTypeIcon;

  /// No description provided for @avatarsTypeImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get avatarsTypeImage;

  /// No description provided for @avatarsSizeTiny.
  ///
  /// In en, this message translates to:
  /// **'Tiny'**
  String get avatarsSizeTiny;

  /// No description provided for @avatarsSizeHuge.
  ///
  /// In en, this message translates to:
  /// **'Huge'**
  String get avatarsSizeHuge;

  /// No description provided for @avatarsSquare.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get avatarsSquare;

  /// No description provided for @avatarsGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get avatarsGroup;

  /// No description provided for @avatarsStacked.
  ///
  /// In en, this message translates to:
  /// **'Stacked'**
  String get avatarsStacked;

  /// No description provided for @avatarsGroupInitials.
  ///
  /// In en, this message translates to:
  /// **'SQ,AM,NH,FK,RA,MO'**
  String get avatarsGroupInitials;

  /// No description provided for @badgeDot.
  ///
  /// In en, this message translates to:
  /// **'Dot'**
  String get badgeDot;

  /// No description provided for @badgeNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get badgeNotifications;

  /// No description provided for @badgeMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get badgeMessages;

  /// No description provided for @badgeAlone.
  ///
  /// In en, this message translates to:
  /// **'Alone'**
  String get badgeAlone;

  /// No description provided for @contentSwitchersScrollable.
  ///
  /// In en, this message translates to:
  /// **'Scrollable'**
  String get contentSwitchersScrollable;

  /// No description provided for @contentSwitchersDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get contentSwitchersDay;

  /// No description provided for @contentSwitchersWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get contentSwitchersWeek;

  /// No description provided for @contentSwitchersMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get contentSwitchersMonth;

  /// No description provided for @contentSwitchersYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get contentSwitchersYear;

  /// No description provided for @contentSwitchersShowing.
  ///
  /// In en, this message translates to:
  /// **'Showing: {item}'**
  String contentSwitchersShowing(Object item);

  /// No description provided for @cardsTypeDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get cardsTypeDefault;

  /// No description provided for @cardsTypeExpandable.
  ///
  /// In en, this message translates to:
  /// **'Expandable'**
  String get cardsTypeExpandable;

  /// No description provided for @cardsTypeSelectable.
  ///
  /// In en, this message translates to:
  /// **'Selectable'**
  String get cardsTypeSelectable;

  /// No description provided for @cardsTypeSingleChoice.
  ///
  /// In en, this message translates to:
  /// **'Single choice'**
  String get cardsTypeSingleChoice;

  /// No description provided for @cardsLicenceCommercial.
  ///
  /// In en, this message translates to:
  /// **'Commercial license'**
  String get cardsLicenceCommercial;

  /// No description provided for @cardsLicenceProfessional.
  ///
  /// In en, this message translates to:
  /// **'Professional license'**
  String get cardsLicenceProfessional;

  /// No description provided for @cardsLicenceIndustrial.
  ///
  /// In en, this message translates to:
  /// **'Industrial license for factories and workshops'**
  String get cardsLicenceIndustrial;

  /// No description provided for @cardsEffect.
  ///
  /// In en, this message translates to:
  /// **'Effect'**
  String get cardsEffect;

  /// No description provided for @cardsEffectShadow.
  ///
  /// In en, this message translates to:
  /// **'Shadow'**
  String get cardsEffectShadow;

  /// No description provided for @cardsEffectStroke.
  ///
  /// In en, this message translates to:
  /// **'Stroke'**
  String get cardsEffectStroke;

  /// No description provided for @cardsEffectNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get cardsEffectNone;

  /// No description provided for @cardsShowImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get cardsShowImage;

  /// No description provided for @cardsShowIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get cardsShowIcon;

  /// No description provided for @cardsShowTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get cardsShowTitle;

  /// No description provided for @cardsShowDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get cardsShowDescription;

  /// No description provided for @cardsShowCustomContent.
  ///
  /// In en, this message translates to:
  /// **'Custom content'**
  String get cardsShowCustomContent;

  /// No description provided for @cardsPrimaryAction.
  ///
  /// In en, this message translates to:
  /// **'Primary action'**
  String get cardsPrimaryAction;

  /// No description provided for @cardsSecondaryAction.
  ///
  /// In en, this message translates to:
  /// **'Secondary action'**
  String get cardsSecondaryAction;

  /// No description provided for @cardsContentSection.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get cardsContentSection;

  /// No description provided for @cardsExpanded.
  ///
  /// In en, this message translates to:
  /// **'Expanded'**
  String get cardsExpanded;

  /// No description provided for @cardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Commercial registration'**
  String get cardsTitle;

  /// No description provided for @cardsDescription.
  ///
  /// In en, this message translates to:
  /// **'Issue or renew a commercial registration online in minutes.'**
  String get cardsDescription;

  /// No description provided for @cardsTagPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get cardsTagPopular;

  /// No description provided for @cardsTagOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get cardsTagOnline;

  /// No description provided for @cardsTagFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get cardsTagFree;

  /// No description provided for @cardsReviews.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 review} other{{count} reviews}}'**
  String cardsReviews(int count);

  /// No description provided for @cardsApply.
  ///
  /// In en, this message translates to:
  /// **'Apply now'**
  String get cardsApply;

  /// No description provided for @cardsDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get cardsDetails;

  /// No description provided for @listTypeTile.
  ///
  /// In en, this message translates to:
  /// **'List tile'**
  String get listTypeTile;

  /// No description provided for @listTypeSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get listTypeSwitch;

  /// No description provided for @listTypeRadio.
  ///
  /// In en, this message translates to:
  /// **'Radio'**
  String get listTypeRadio;

  /// No description provided for @listTypeCheckbox.
  ///
  /// In en, this message translates to:
  /// **'Checkbox'**
  String get listTypeCheckbox;

  /// No description provided for @listTypeGroup.
  ///
  /// In en, this message translates to:
  /// **'Group in a card'**
  String get listTypeGroup;

  /// No description provided for @listTypeLongGroup.
  ///
  /// In en, this message translates to:
  /// **'Long list in a card'**
  String get listTypeLongGroup;

  /// No description provided for @listGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get listGroupTitle;

  /// No description provided for @listShowDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get listShowDescription;

  /// No description provided for @listChecked.
  ///
  /// In en, this message translates to:
  /// **'Checked'**
  String get listChecked;

  /// No description provided for @listIndeterminate.
  ///
  /// In en, this message translates to:
  /// **'Indeterminate'**
  String get listIndeterminate;

  /// No description provided for @listTileTitle.
  ///
  /// In en, this message translates to:
  /// **'Account settings'**
  String get listTileTitle;

  /// No description provided for @listTileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Name, email and password'**
  String get listTileSubtitle;

  /// No description provided for @listSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Email notifications'**
  String get listSwitchTitle;

  /// No description provided for @listSwitchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get updates about your requests'**
  String get listSwitchSubtitle;

  /// No description provided for @listCheckboxTitle.
  ///
  /// In en, this message translates to:
  /// **'I agree to the terms of use'**
  String get listCheckboxTitle;

  /// No description provided for @listCheckboxSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Read the terms before you continue'**
  String get listCheckboxSubtitle;

  /// No description provided for @listRadioSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Main branch'**
  String get listRadioSubtitle;

  /// No description provided for @tagsTypeTag.
  ///
  /// In en, this message translates to:
  /// **'Tag'**
  String get tagsTypeTag;

  /// No description provided for @tagsTypeIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon only'**
  String get tagsTypeIcon;

  /// No description provided for @tagsTypeStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get tagsTypeStatus;

  /// No description provided for @tagsStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get tagsStatus;

  /// No description provided for @tagsOutline.
  ///
  /// In en, this message translates to:
  /// **'Outline'**
  String get tagsOutline;

  /// No description provided for @tagsStyleInverted.
  ///
  /// In en, this message translates to:
  /// **'Inverted'**
  String get tagsStyleInverted;

  /// No description provided for @tagsStyleSubtle.
  ///
  /// In en, this message translates to:
  /// **'Subtle'**
  String get tagsStyleSubtle;

  /// No description provided for @tagsStyleGhost.
  ///
  /// In en, this message translates to:
  /// **'Ghost'**
  String get tagsStyleGhost;

  /// No description provided for @tagsLabel.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get tagsLabel;

  /// No description provided for @tagsStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get tagsStatusDraft;

  /// No description provided for @tagsStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get tagsStatusApproved;

  /// No description provided for @tagsStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get tagsStatusRejected;

  /// No description provided for @tagsStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get tagsStatusPending;

  /// No description provided for @tagsStatusInReview.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get tagsStatusInReview;

  /// No description provided for @tagsFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get tagsFavorite;

  /// No description provided for @tooltipShow.
  ///
  /// In en, this message translates to:
  /// **'Show the tooltip'**
  String get tooltipShow;

  /// No description provided for @tooltipShowIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get tooltipShowIcon;

  /// No description provided for @tooltipShowTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get tooltipShowTitle;

  /// No description provided for @tooltipShowBeak.
  ///
  /// In en, this message translates to:
  /// **'Pointer arrow'**
  String get tooltipShowBeak;

  /// No description provided for @tooltipInverted.
  ///
  /// In en, this message translates to:
  /// **'Inverted (dark)'**
  String get tooltipInverted;

  /// No description provided for @tooltipWide.
  ///
  /// In en, this message translates to:
  /// **'Wide bubble (up to 320px)'**
  String get tooltipWide;

  /// No description provided for @tooltipPlacement.
  ///
  /// In en, this message translates to:
  /// **'Placement'**
  String get tooltipPlacement;

  /// No description provided for @tooltipPlacementAuto.
  ///
  /// In en, this message translates to:
  /// **'Preferred position'**
  String get tooltipPlacementAuto;

  /// No description provided for @tooltipPlacementBeside.
  ///
  /// In en, this message translates to:
  /// **'Beside the target'**
  String get tooltipPlacementBeside;

  /// No description provided for @tooltipPreferredPosition.
  ///
  /// In en, this message translates to:
  /// **'Preferred position'**
  String get tooltipPreferredPosition;

  /// No description provided for @tooltipPositionTop.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get tooltipPositionTop;

  /// No description provided for @tooltipPositionBottom.
  ///
  /// In en, this message translates to:
  /// **'Bottom'**
  String get tooltipPositionBottom;

  /// No description provided for @tooltipPositionLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get tooltipPositionLeft;

  /// No description provided for @tooltipPositionRight.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get tooltipPositionRight;

  /// No description provided for @tooltipTitle.
  ///
  /// In en, this message translates to:
  /// **'Need help?'**
  String get tooltipTitle;

  /// No description provided for @tooltipBody.
  ///
  /// In en, this message translates to:
  /// **'Tooltips are up to 240px wide; longer text wraps onto more lines.'**
  String get tooltipBody;

  /// No description provided for @tooltipHint.
  ///
  /// In en, this message translates to:
  /// **'Tap an icon to show its tooltip.'**
  String get tooltipHint;

  /// No description provided for @alertPropDismissible.
  ///
  /// In en, this message translates to:
  /// **'Dismissible'**
  String get alertPropDismissible;

  /// No description provided for @alertPropLongMessage.
  ///
  /// In en, this message translates to:
  /// **'Long message'**
  String get alertPropLongMessage;

  /// No description provided for @alertPropLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get alertPropLink;

  /// No description provided for @alertPropButton.
  ///
  /// In en, this message translates to:
  /// **'Button'**
  String get alertPropButton;

  /// No description provided for @alertPropColoredBackground.
  ///
  /// In en, this message translates to:
  /// **'Colored background'**
  String get alertPropColoredBackground;

  /// No description provided for @alertDismissed.
  ///
  /// In en, this message translates to:
  /// **'The message was closed.'**
  String get alertDismissed;

  /// No description provided for @alertShowAgain.
  ///
  /// In en, this message translates to:
  /// **'Show again'**
  String get alertShowAgain;

  /// No description provided for @alertActionDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get alertActionDetails;

  /// No description provided for @alertActionLater.
  ///
  /// In en, this message translates to:
  /// **'Remind me later'**
  String get alertActionLater;

  /// No description provided for @alertNeutralTitle.
  ///
  /// In en, this message translates to:
  /// **'Your request is under review'**
  String get alertNeutralTitle;

  /// No description provided for @alertNeutralHelper.
  ///
  /// In en, this message translates to:
  /// **'We’ll let you know as soon as a decision is made.'**
  String get alertNeutralHelper;

  /// No description provided for @alertInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'You can now track your request online'**
  String get alertInfoTitle;

  /// No description provided for @alertInfoHelper.
  ///
  /// In en, this message translates to:
  /// **'Open “My requests” to see each step and its expected date.'**
  String get alertInfoHelper;

  /// No description provided for @alertSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Your request was submitted'**
  String get alertSuccessTitle;

  /// No description provided for @alertSuccessHelper.
  ///
  /// In en, this message translates to:
  /// **'Your request number is 4521. Keep it to follow up on your request.'**
  String get alertSuccessHelper;

  /// No description provided for @alertWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Your national ID expires in 30 days'**
  String get alertWarningTitle;

  /// No description provided for @alertWarningHelper.
  ///
  /// In en, this message translates to:
  /// **'Renew it before it expires to keep using government services.'**
  String get alertWarningHelper;

  /// No description provided for @alertErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t verify your identity'**
  String get alertErrorTitle;

  /// No description provided for @alertErrorHelper.
  ///
  /// In en, this message translates to:
  /// **'Check the details you entered and try again.'**
  String get alertErrorHelper;

  /// No description provided for @bannersLeadText.
  ///
  /// In en, this message translates to:
  /// **'Important:'**
  String get bannersLeadText;

  /// No description provided for @bannersMessage.
  ///
  /// In en, this message translates to:
  /// **'Online services will be unavailable on Friday from 1 to 3 AM for scheduled maintenance.'**
  String get bannersMessage;

  /// No description provided for @bannersMessageMore.
  ///
  /// In en, this message translates to:
  /// **'Save your work before then. Requests submitted during the maintenance will be processed once the services are back.'**
  String get bannersMessageMore;

  /// No description provided for @bannersButton.
  ///
  /// In en, this message translates to:
  /// **'View schedule'**
  String get bannersButton;

  /// No description provided for @bannersPropLeadText.
  ///
  /// In en, this message translates to:
  /// **'Lead text'**
  String get bannersPropLeadText;

  /// No description provided for @bannersLayoutHint.
  ///
  /// In en, this message translates to:
  /// **'Below 600px of screen width, the banner stacks its actions under the message.'**
  String get bannersLayoutHint;

  /// No description provided for @bannersShow.
  ///
  /// In en, this message translates to:
  /// **'Show over the screen'**
  String get bannersShow;

  /// No description provided for @bannersPropCountdown.
  ///
  /// In en, this message translates to:
  /// **'Countdown line'**
  String get bannersPropCountdown;

  /// No description provided for @toastPropLayout.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get toastPropLayout;

  /// No description provided for @toastLayoutAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto (by screen width)'**
  String get toastLayoutAuto;

  /// No description provided for @toastLayoutDesktop.
  ///
  /// In en, this message translates to:
  /// **'Desktop'**
  String get toastLayoutDesktop;

  /// No description provided for @toastLayoutMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get toastLayoutMobile;

  /// No description provided for @toastShow.
  ///
  /// In en, this message translates to:
  /// **'Show toast'**
  String get toastShow;

  /// No description provided for @toastPropPosition.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get toastPropPosition;

  /// No description provided for @toastPositionAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto (by screen width)'**
  String get toastPositionAuto;

  /// No description provided for @toastPositionTopStart.
  ///
  /// In en, this message translates to:
  /// **'Top start'**
  String get toastPositionTopStart;

  /// No description provided for @toastPositionTopCenter.
  ///
  /// In en, this message translates to:
  /// **'Top center'**
  String get toastPositionTopCenter;

  /// No description provided for @toastPositionTopEnd.
  ///
  /// In en, this message translates to:
  /// **'Top end'**
  String get toastPositionTopEnd;

  /// No description provided for @toastPositionBottomStart.
  ///
  /// In en, this message translates to:
  /// **'Bottom start'**
  String get toastPositionBottomStart;

  /// No description provided for @toastPositionBottomCenter.
  ///
  /// In en, this message translates to:
  /// **'Bottom center'**
  String get toastPositionBottomCenter;

  /// No description provided for @toastPositionBottomEnd.
  ///
  /// In en, this message translates to:
  /// **'Bottom end'**
  String get toastPositionBottomEnd;

  /// No description provided for @toastPropPersistent.
  ///
  /// In en, this message translates to:
  /// **'Keep until closed'**
  String get toastPropPersistent;

  /// No description provided for @modalsOpenSheet.
  ///
  /// In en, this message translates to:
  /// **'Open bottom sheet'**
  String get modalsOpenSheet;

  /// No description provided for @modalsSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your appointment'**
  String get modalsSheetTitle;

  /// No description provided for @modalsSheetBody.
  ///
  /// In en, this message translates to:
  /// **'Your appointment at the Riyadh service center is on Sunday at 10:00 AM. Bring your national ID and arrive 10 minutes early.'**
  String get modalsSheetBody;

  /// No description provided for @modalsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Section {number}'**
  String modalsSectionTitle(int number);

  /// No description provided for @modalsSectionBody.
  ///
  /// In en, this message translates to:
  /// **'Appointments can be changed up to 24 hours in advance. Missed appointments are canceled automatically, and a new one can be booked from the app.'**
  String get modalsSectionBody;

  /// No description provided for @modalsConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get modalsConfirm;

  /// No description provided for @modalsReschedule.
  ///
  /// In en, this message translates to:
  /// **'Reschedule'**
  String get modalsReschedule;

  /// No description provided for @modalsBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get modalsBack;

  /// No description provided for @modalsHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get modalsHelp;

  /// No description provided for @modalsSectionSheet.
  ///
  /// In en, this message translates to:
  /// **'Bottom sheet'**
  String get modalsSectionSheet;

  /// No description provided for @modalsSectionDialog.
  ///
  /// In en, this message translates to:
  /// **'Dialog'**
  String get modalsSectionDialog;

  /// No description provided for @modalsPropDismissible.
  ///
  /// In en, this message translates to:
  /// **'Close by tapping outside or dragging down'**
  String get modalsPropDismissible;

  /// No description provided for @modalsPropSnap.
  ///
  /// In en, this message translates to:
  /// **'Snap to content height'**
  String get modalsPropSnap;

  /// No description provided for @modalsPropPinActions.
  ///
  /// In en, this message translates to:
  /// **'Pin actions'**
  String get modalsPropPinActions;

  /// No description provided for @modalsPropPinActionsHint.
  ///
  /// In en, this message translates to:
  /// **'Keeps the buttons visible while the content scrolls'**
  String get modalsPropPinActionsHint;

  /// No description provided for @modalsPropLongContent.
  ///
  /// In en, this message translates to:
  /// **'Long content'**
  String get modalsPropLongContent;

  /// No description provided for @modalsPropStackActions.
  ///
  /// In en, this message translates to:
  /// **'Stack actions'**
  String get modalsPropStackActions;

  /// No description provided for @modalsPropHeaderLeading.
  ///
  /// In en, this message translates to:
  /// **'Header start action'**
  String get modalsPropHeaderLeading;

  /// No description provided for @modalsPropHeaderTrailing.
  ///
  /// In en, this message translates to:
  /// **'Header end action'**
  String get modalsPropHeaderTrailing;

  /// No description provided for @modalsPropDialogMaxWidth.
  ///
  /// In en, this message translates to:
  /// **'Limit width to 400px'**
  String get modalsPropDialogMaxWidth;

  /// No description provided for @loadingSizeWithPx.
  ///
  /// In en, this message translates to:
  /// **'{size} ({px}px)'**
  String loadingSizeWithPx(Object size, int px);

  /// No description provided for @loadingSizeTiny.
  ///
  /// In en, this message translates to:
  /// **'Tiny'**
  String get loadingSizeTiny;

  /// No description provided for @loadingSizeHuge.
  ///
  /// In en, this message translates to:
  /// **'Huge'**
  String get loadingSizeHuge;

  /// No description provided for @loadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loadingLabel;

  /// No description provided for @progressLabel.
  ///
  /// In en, this message translates to:
  /// **'Uploading documents'**
  String get progressLabel;

  /// No description provided for @progressHelperNone.
  ///
  /// In en, this message translates to:
  /// **'Keep this page open until the upload finishes.'**
  String get progressHelperNone;

  /// No description provided for @progressHelperSuccess.
  ///
  /// In en, this message translates to:
  /// **'All documents were uploaded.'**
  String get progressHelperSuccess;

  /// No description provided for @progressHelperError.
  ///
  /// In en, this message translates to:
  /// **'The upload failed. Check your connection and try again.'**
  String get progressHelperError;

  /// No description provided for @progressPropStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get progressPropStatus;

  /// No description provided for @progressStatusNone.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get progressStatusNone;

  /// No description provided for @progressStatusSuccess.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get progressStatusSuccess;

  /// No description provided for @progressStatusError.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get progressStatusError;

  /// No description provided for @progressPropIndeterminate.
  ///
  /// In en, this message translates to:
  /// **'Indeterminate'**
  String get progressPropIndeterminate;

  /// No description provided for @progressPropPercentage.
  ///
  /// In en, this message translates to:
  /// **'Percentage (large size)'**
  String get progressPropPercentage;

  /// No description provided for @progressPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String progressPercent(int percent);

  /// No description provided for @progressSimulate.
  ///
  /// In en, this message translates to:
  /// **'Simulate upload'**
  String get progressSimulate;

  /// No description provided for @circularCaption.
  ///
  /// In en, this message translates to:
  /// **'Active users'**
  String get circularCaption;

  /// No description provided for @circularPropPercentage.
  ///
  /// In en, this message translates to:
  /// **'Percentage'**
  String get circularPropPercentage;

  /// No description provided for @circularPropCaption.
  ///
  /// In en, this message translates to:
  /// **'Caption (120px and larger)'**
  String get circularPropCaption;

  /// No description provided for @skeletonExampleImageButtonText.
  ///
  /// In en, this message translates to:
  /// **'Image, button and text'**
  String get skeletonExampleImageButtonText;

  /// No description provided for @skeletonExampleIconList.
  ///
  /// In en, this message translates to:
  /// **'Icon and list'**
  String get skeletonExampleIconList;

  /// No description provided for @skeletonExampleImageContentButton.
  ///
  /// In en, this message translates to:
  /// **'Image, content and button'**
  String get skeletonExampleImageContentButton;

  /// No description provided for @skeletonExampleChartContent.
  ///
  /// In en, this message translates to:
  /// **'Chart and content'**
  String get skeletonExampleChartContent;

  /// No description provided for @skeletonExampleProfile.
  ///
  /// In en, this message translates to:
  /// **'Image, profile, content and button'**
  String get skeletonExampleProfile;

  /// No description provided for @skeletonExampleShapes.
  ///
  /// In en, this message translates to:
  /// **'All shapes'**
  String get skeletonExampleShapes;

  /// No description provided for @skeletonPropExample.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get skeletonPropExample;

  /// No description provided for @skeletonAnimationBackAndForth.
  ///
  /// In en, this message translates to:
  /// **'Back and forth'**
  String get skeletonAnimationBackAndForth;

  /// No description provided for @skeletonAnimationSweep.
  ///
  /// In en, this message translates to:
  /// **'Sweep'**
  String get skeletonAnimationSweep;

  /// No description provided for @skeletonPropAnimated.
  ///
  /// In en, this message translates to:
  /// **'Animate'**
  String get skeletonPropAnimated;

  /// No description provided for @skeletonPropLoaded.
  ///
  /// In en, this message translates to:
  /// **'Show loaded content'**
  String get skeletonPropLoaded;

  /// No description provided for @skeletonLoadedTitle.
  ///
  /// In en, this message translates to:
  /// **'Riyadh Season'**
  String get skeletonLoadedTitle;

  /// No description provided for @skeletonLoadedBody.
  ///
  /// In en, this message translates to:
  /// **'Events, concerts and family activities across the city, every evening until March.'**
  String get skeletonLoadedBody;

  /// No description provided for @colorsView.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get colorsView;

  /// No description provided for @colorsViewTokens.
  ///
  /// In en, this message translates to:
  /// **'Theme tokens'**
  String get colorsViewTokens;

  /// No description provided for @colorsViewPalettes.
  ///
  /// In en, this message translates to:
  /// **'Base palettes'**
  String get colorsViewPalettes;

  /// No description provided for @colorsGroup.
  ///
  /// In en, this message translates to:
  /// **'Token group'**
  String get colorsGroup;

  /// No description provided for @colorsTokensHint.
  ///
  /// In en, this message translates to:
  /// **'Values of the current theme. Switch to dark mode from the app bar to compare.'**
  String get colorsTokensHint;

  /// No description provided for @colorsPalettesHint.
  ///
  /// In en, this message translates to:
  /// **'SDGAColors swatches. They are the same in light and dark mode.'**
  String get colorsPalettesHint;

  /// No description provided for @colorsPalettePrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary (green)'**
  String get colorsPalettePrimary;

  /// No description provided for @colorsPaletteGold.
  ///
  /// In en, this message translates to:
  /// **'Secondary (gold)'**
  String get colorsPaletteGold;

  /// No description provided for @colorsPaletteLavender.
  ///
  /// In en, this message translates to:
  /// **'Tertiary (lavender)'**
  String get colorsPaletteLavender;

  /// No description provided for @colorsPaletteNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get colorsPaletteNeutral;

  /// No description provided for @colorsPaletteRed.
  ///
  /// In en, this message translates to:
  /// **'Red (error)'**
  String get colorsPaletteRed;

  /// No description provided for @colorsPaletteBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue (info)'**
  String get colorsPaletteBlue;

  /// No description provided for @colorsPaletteGreen.
  ///
  /// In en, this message translates to:
  /// **'Green (success)'**
  String get colorsPaletteGreen;

  /// No description provided for @colorsPaletteYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow (warning)'**
  String get colorsPaletteYellow;

  /// No description provided for @typographyCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get typographyCategory;

  /// No description provided for @typographyDisplay.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get typographyDisplay;

  /// No description provided for @typographyText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get typographyText;

  /// No description provided for @typographyWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get typographyWeight;

  /// No description provided for @typographyAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get typographyAll;

  /// No description provided for @typographyRegular.
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get typographyRegular;

  /// No description provided for @typographyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get typographyMedium;

  /// No description provided for @typographySemiBold.
  ///
  /// In en, this message translates to:
  /// **'Semibold'**
  String get typographySemiBold;

  /// No description provided for @typographyBold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get typographyBold;

  /// No description provided for @typographySample.
  ///
  /// In en, this message translates to:
  /// **'Sample'**
  String get typographySample;

  /// No description provided for @typographySampleShort.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get typographySampleShort;

  /// No description provided for @typographySampleParagraph.
  ///
  /// In en, this message translates to:
  /// **'Paragraph'**
  String get typographySampleParagraph;

  /// No description provided for @typographySampleTextShort.
  ///
  /// In en, this message translates to:
  /// **'Digital government services'**
  String get typographySampleTextShort;

  /// No description provided for @typographySampleTextParagraph.
  ///
  /// In en, this message translates to:
  /// **'Government services are now available online around the clock, so you can apply, pay and follow up on your requests from anywhere.'**
  String get typographySampleTextParagraph;

  /// No description provided for @typographyMetrics.
  ///
  /// In en, this message translates to:
  /// **'{size}px / {height}px line height'**
  String typographyMetrics(String size, String height);

  /// No description provided for @shadowsHint.
  ///
  /// In en, this message translates to:
  /// **'Each card uses one SDGAShadows level as its box shadow.'**
  String get shadowsHint;

  /// No description provided for @shadowsSurface.
  ///
  /// In en, this message translates to:
  /// **'Surface'**
  String get shadowsSurface;

  /// No description provided for @shadowsSurfaceWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get shadowsSurfaceWhite;

  /// No description provided for @shadowsSurfaceBody.
  ///
  /// In en, this message translates to:
  /// **'Page background'**
  String get shadowsSurfaceBody;

  /// No description provided for @shadowsRadius.
  ///
  /// In en, this message translates to:
  /// **'Corner radius'**
  String get shadowsRadius;

  /// No description provided for @iconsStyle.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get iconsStyle;

  /// No description provided for @iconsStroke.
  ///
  /// In en, this message translates to:
  /// **'Stroke'**
  String get iconsStroke;

  /// No description provided for @iconsSolid.
  ///
  /// In en, this message translates to:
  /// **'Solid'**
  String get iconsSolid;

  /// No description provided for @iconsColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get iconsColor;

  /// No description provided for @iconsColorDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get iconsColorDefault;

  /// No description provided for @iconsSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Filter icons'**
  String get iconsSearchLabel;

  /// No description provided for @iconsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Icon name, e.g. home'**
  String get iconsSearchHint;

  /// No description provided for @iconsShowNames.
  ///
  /// In en, this message translates to:
  /// **'Show names'**
  String get iconsShowNames;

  /// No description provided for @iconsHint.
  ///
  /// In en, this message translates to:
  /// **'A selection of {count} of the 4,400+ icons in each style of sdga_icons. Names are the Dart constants.'**
  String iconsHint(int count);

  /// No description provided for @iconsNoResults.
  ///
  /// In en, this message translates to:
  /// **'No icon matches this name.'**
  String get iconsNoResults;

  /// No description provided for @groupPatterns.
  ///
  /// In en, this message translates to:
  /// **'Screen patterns'**
  String get groupPatterns;

  /// No description provided for @patternOpenFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Open full screen'**
  String get patternOpenFullScreen;

  /// No description provided for @patternServiceBuildingPermit.
  ///
  /// In en, this message translates to:
  /// **'Building permit'**
  String get patternServiceBuildingPermit;

  /// No description provided for @patternServiceShopLicence.
  ///
  /// In en, this message translates to:
  /// **'Shop license'**
  String get patternServiceShopLicence;

  /// No description provided for @patternServiceEventPermit.
  ///
  /// In en, this message translates to:
  /// **'Event permit'**
  String get patternServiceEventPermit;

  /// No description provided for @patternServiceIssueReport.
  ///
  /// In en, this message translates to:
  /// **'Report an issue'**
  String get patternServiceIssueReport;

  /// No description provided for @patternServiceBuildingPermitDescription.
  ///
  /// In en, this message translates to:
  /// **'Apply for a permit to build a new home or extend an existing one.'**
  String get patternServiceBuildingPermitDescription;

  /// No description provided for @patternServiceShopLicenceDescription.
  ///
  /// In en, this message translates to:
  /// **'Issue or renew the license of a shop or commercial activity.'**
  String get patternServiceShopLicenceDescription;

  /// No description provided for @patternServiceEventPermitDescription.
  ///
  /// In en, this message translates to:
  /// **'Get a permit to hold a public or private event.'**
  String get patternServiceEventPermitDescription;

  /// No description provided for @patternServiceIssueReportDescription.
  ///
  /// In en, this message translates to:
  /// **'Report damaged roads, lighting or public facilities in your area.'**
  String get patternServiceIssueReportDescription;

  /// No description provided for @patternFeeFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get patternFeeFree;

  /// No description provided for @patternStatusInReview.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get patternStatusInReview;

  /// No description provided for @patternStatusActionRequired.
  ///
  /// In en, this message translates to:
  /// **'Action required'**
  String get patternStatusActionRequired;

  /// No description provided for @patternStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get patternStatusCompleted;

  /// No description provided for @patternStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get patternStatusRejected;

  /// No description provided for @patternStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Canceled'**
  String get patternStatusCancelled;

  /// No description provided for @patternCityRiyadh.
  ///
  /// In en, this message translates to:
  /// **'Riyadh'**
  String get patternCityRiyadh;

  /// No description provided for @patternCityJeddah.
  ///
  /// In en, this message translates to:
  /// **'Jeddah'**
  String get patternCityJeddah;

  /// No description provided for @patternCityMakkah.
  ///
  /// In en, this message translates to:
  /// **'Makkah'**
  String get patternCityMakkah;

  /// No description provided for @patternCityDammam.
  ///
  /// In en, this message translates to:
  /// **'Dammam'**
  String get patternCityDammam;

  /// No description provided for @patternSubmittedOn.
  ///
  /// In en, this message translates to:
  /// **'Submitted on {date}'**
  String patternSubmittedOn(Object date);

  /// No description provided for @patternOpensOutsideApp.
  ///
  /// In en, this message translates to:
  /// **'{label}, opens outside the app'**
  String patternOpensOutsideApp(Object label);

  /// No description provided for @patternPropState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get patternPropState;

  /// No description provided for @patternSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get patternSignInTitle;

  /// No description provided for @patternSignInHeading.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your account'**
  String get patternSignInHeading;

  /// No description provided for @patternSignInIntro.
  ///
  /// In en, this message translates to:
  /// **'Use your national ID number and password.'**
  String get patternSignInIntro;

  /// No description provided for @patternSignInErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Incorrect national ID number or password'**
  String get patternSignInErrorTitle;

  /// No description provided for @patternSignInErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Check them and try again. After 5 failed attempts the account is locked for 15 minutes.'**
  String get patternSignInErrorMessage;

  /// No description provided for @patternNationalIdLabel.
  ///
  /// In en, this message translates to:
  /// **'National ID number'**
  String get patternNationalIdLabel;

  /// No description provided for @patternNationalIdHint.
  ///
  /// In en, this message translates to:
  /// **'10 digits, starting with 1 or 2'**
  String get patternNationalIdHint;

  /// No description provided for @patternNationalIdRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your national ID number'**
  String get patternNationalIdRequired;

  /// No description provided for @patternNationalIdInvalid.
  ///
  /// In en, this message translates to:
  /// **'The national ID number must be 10 digits starting with 1 or 2'**
  String get patternNationalIdInvalid;

  /// No description provided for @patternPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get patternPasswordLabel;

  /// No description provided for @patternPasswordShow.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get patternPasswordShow;

  /// No description provided for @patternPasswordHide.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get patternPasswordHide;

  /// No description provided for @patternPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get patternPasswordRequired;

  /// No description provided for @patternRememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember me'**
  String get patternRememberMe;

  /// No description provided for @patternForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get patternForgotPassword;

  /// No description provided for @patternSignInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get patternSignInButton;

  /// No description provided for @patternCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get patternCreateAccount;

  /// No description provided for @patternPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get patternPrivacyPolicy;

  /// No description provided for @patternCodeHeading.
  ///
  /// In en, this message translates to:
  /// **'Enter the verification code'**
  String get patternCodeHeading;

  /// No description provided for @patternCodeIntro.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to the mobile number ending in {digits}.'**
  String patternCodeIntro(Object digits);

  /// No description provided for @patternCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get patternCodeLabel;

  /// No description provided for @patternCodeHint.
  ///
  /// In en, this message translates to:
  /// **'6 digits'**
  String get patternCodeHint;

  /// No description provided for @patternCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the 6-digit verification code'**
  String get patternCodeRequired;

  /// No description provided for @patternCodeResent.
  ///
  /// In en, this message translates to:
  /// **'A new code was sent'**
  String get patternCodeResent;

  /// No description provided for @patternCodeVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get patternCodeVerify;

  /// No description provided for @patternCodeChangeAccount.
  ///
  /// In en, this message translates to:
  /// **'Use another account'**
  String get patternCodeChangeAccount;

  /// No description provided for @patternPropStep.
  ///
  /// In en, this message translates to:
  /// **'Step'**
  String get patternPropStep;

  /// No description provided for @patternPropServerError.
  ///
  /// In en, this message translates to:
  /// **'Server error'**
  String get patternPropServerError;

  /// No description provided for @patternPropServerErrorHint.
  ///
  /// In en, this message translates to:
  /// **'The first sign-in attempt fails'**
  String get patternPropServerErrorHint;

  /// No description provided for @patternStepCredentials.
  ///
  /// In en, this message translates to:
  /// **'Credentials'**
  String get patternStepCredentials;

  /// No description provided for @patternStepVerification.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get patternStepVerification;

  /// No description provided for @patternTabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get patternTabHome;

  /// No description provided for @patternTabRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get patternTabRequests;

  /// No description provided for @patternTabAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get patternTabAccount;

  /// No description provided for @patternNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get patternNotifications;

  /// No description provided for @patternNotificationsNew.
  ///
  /// In en, this message translates to:
  /// **'Notifications, {count} new'**
  String patternNotificationsNew(int count);

  /// No description provided for @patternNotification1Title.
  ///
  /// In en, this message translates to:
  /// **'Your building permit request needs an updated document'**
  String get patternNotification1Title;

  /// No description provided for @patternNotification1Time.
  ///
  /// In en, this message translates to:
  /// **'3 days ago'**
  String get patternNotification1Time;

  /// No description provided for @patternNotification2Title.
  ///
  /// In en, this message translates to:
  /// **'Your shop license was issued'**
  String get patternNotification2Title;

  /// No description provided for @patternNotification2Time.
  ///
  /// In en, this message translates to:
  /// **'1 month ago'**
  String get patternNotification2Time;

  /// No description provided for @patternWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String patternWelcome(Object name);

  /// No description provided for @patternUserFirstName.
  ///
  /// In en, this message translates to:
  /// **'Mohammed'**
  String get patternUserFirstName;

  /// No description provided for @patternUserName.
  ///
  /// In en, this message translates to:
  /// **'Mohammed Alharbi'**
  String get patternUserName;

  /// No description provided for @patternHomeIntro.
  ///
  /// In en, this message translates to:
  /// **'What would you like to do today?'**
  String get patternHomeIntro;

  /// No description provided for @patternRenewalTitle.
  ///
  /// In en, this message translates to:
  /// **'Your shop license expires in 14 days'**
  String get patternRenewalTitle;

  /// No description provided for @patternRenewalMessage.
  ///
  /// In en, this message translates to:
  /// **'Renew it now to avoid a late fee.'**
  String get patternRenewalMessage;

  /// No description provided for @patternRenewNow.
  ///
  /// In en, this message translates to:
  /// **'Renew now'**
  String get patternRenewNow;

  /// No description provided for @patternSearchServicesLabel.
  ///
  /// In en, this message translates to:
  /// **'Search services'**
  String get patternSearchServicesLabel;

  /// No description provided for @patternSearchServicesHint.
  ///
  /// In en, this message translates to:
  /// **'Service name'**
  String get patternSearchServicesHint;

  /// No description provided for @patternClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get patternClearSearch;

  /// No description provided for @patternServicesSection.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get patternServicesSection;

  /// No description provided for @patternNoServices.
  ///
  /// In en, this message translates to:
  /// **'No services match “{query}”.'**
  String patternNoServices(Object query);

  /// No description provided for @patternRecentRequests.
  ///
  /// In en, this message translates to:
  /// **'Recent requests'**
  String get patternRecentRequests;

  /// No description provided for @patternViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get patternViewAll;

  /// No description provided for @patternPropDestination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get patternPropDestination;

  /// No description provided for @patternShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get patternShare;

  /// No description provided for @patternLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get patternLinkCopied;

  /// No description provided for @patternDigitalService.
  ///
  /// In en, this message translates to:
  /// **'Digital service'**
  String get patternDigitalService;

  /// No description provided for @patternServiceDetails.
  ///
  /// In en, this message translates to:
  /// **'Service details'**
  String get patternServiceDetails;

  /// No description provided for @patternProcessingTime.
  ///
  /// In en, this message translates to:
  /// **'Processing time'**
  String get patternProcessingTime;

  /// No description provided for @patternWorkingDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 working day} other{{days} working days}}'**
  String patternWorkingDays(int days);

  /// No description provided for @patternFee.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get patternFee;

  /// No description provided for @patternChannels.
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get patternChannels;

  /// No description provided for @patternChannelsValue.
  ///
  /// In en, this message translates to:
  /// **'App and website'**
  String get patternChannelsValue;

  /// No description provided for @patternBeneficiaries.
  ///
  /// In en, this message translates to:
  /// **'Beneficiaries'**
  String get patternBeneficiaries;

  /// No description provided for @patternBeneficiariesValue.
  ///
  /// In en, this message translates to:
  /// **'Citizens and residents'**
  String get patternBeneficiariesValue;

  /// No description provided for @patternSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get patternSteps;

  /// No description provided for @patternStep1.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your national ID.'**
  String get patternStep1;

  /// No description provided for @patternStep2.
  ///
  /// In en, this message translates to:
  /// **'Fill in the application details.'**
  String get patternStep2;

  /// No description provided for @patternStep3.
  ///
  /// In en, this message translates to:
  /// **'Attach the required documents.'**
  String get patternStep3;

  /// No description provided for @patternStep4.
  ///
  /// In en, this message translates to:
  /// **'Review the application and submit it.'**
  String get patternStep4;

  /// No description provided for @patternStep5.
  ///
  /// In en, this message translates to:
  /// **'Track your request from the Requests page.'**
  String get patternStep5;

  /// No description provided for @patternRequirements.
  ///
  /// In en, this message translates to:
  /// **'Requirements'**
  String get patternRequirements;

  /// No description provided for @patternRequirement1.
  ///
  /// In en, this message translates to:
  /// **'You are 18 years old or older.'**
  String get patternRequirement1;

  /// No description provided for @patternRequirement2.
  ///
  /// In en, this message translates to:
  /// **'Your national address is registered.'**
  String get patternRequirement2;

  /// No description provided for @patternRequirement3.
  ///
  /// In en, this message translates to:
  /// **'You have no unpaid municipal fines.'**
  String get patternRequirement3;

  /// No description provided for @patternRequiredDocuments.
  ///
  /// In en, this message translates to:
  /// **'Required documents'**
  String get patternRequiredDocuments;

  /// No description provided for @patternDocument1.
  ///
  /// In en, this message translates to:
  /// **'A copy of your national ID or residence permit.'**
  String get patternDocument1;

  /// No description provided for @patternDocument2.
  ///
  /// In en, this message translates to:
  /// **'Documents that support the request, as PDF or images.'**
  String get patternDocument2;

  /// No description provided for @patternDocument3.
  ///
  /// In en, this message translates to:
  /// **'The location on the map.'**
  String get patternDocument3;

  /// No description provided for @patternStartService.
  ///
  /// In en, this message translates to:
  /// **'Start the service'**
  String get patternStartService;

  /// No description provided for @patternRatingQuestion.
  ///
  /// In en, this message translates to:
  /// **'How satisfied are you with this service page?'**
  String get patternRatingQuestion;

  /// No description provided for @patternFeedbackLabel.
  ///
  /// In en, this message translates to:
  /// **'Tell us more (optional)'**
  String get patternFeedbackLabel;

  /// No description provided for @patternFeedbackSend.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get patternFeedbackSend;

  /// No description provided for @patternFeedbackSent.
  ///
  /// In en, this message translates to:
  /// **'Thank you, your feedback was sent'**
  String get patternFeedbackSent;

  /// No description provided for @patternFeedbackSentMessage.
  ///
  /// In en, this message translates to:
  /// **'It helps us improve our services.'**
  String get patternFeedbackSentMessage;

  /// No description provided for @patternPropService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get patternPropService;

  /// No description provided for @patternNewApplication.
  ///
  /// In en, this message translates to:
  /// **'New application'**
  String get patternNewApplication;

  /// No description provided for @patternStepDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get patternStepDetails;

  /// No description provided for @patternStepDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get patternStepDocuments;

  /// No description provided for @patternStepReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get patternStepReview;

  /// No description provided for @patternStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {count}: {title}'**
  String patternStepOf(int step, int count, Object title);

  /// No description provided for @patternNextStep.
  ///
  /// In en, this message translates to:
  /// **'Next: {title}'**
  String patternNextStep(Object title);

  /// No description provided for @patternApplicantDetails.
  ///
  /// In en, this message translates to:
  /// **'Applicant details'**
  String get patternApplicantDetails;

  /// No description provided for @patternFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get patternFullName;

  /// No description provided for @patternFullNameHelper.
  ///
  /// In en, this message translates to:
  /// **'From your national ID record'**
  String get patternFullNameHelper;

  /// No description provided for @patternMobileLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get patternMobileLabel;

  /// No description provided for @patternMobileRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your mobile number'**
  String get patternMobileRequired;

  /// No description provided for @patternMobileInvalid.
  ///
  /// In en, this message translates to:
  /// **'The mobile number must be 9 digits starting with 5, for example 512345678'**
  String get patternMobileInvalid;

  /// No description provided for @patternCityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get patternCityLabel;

  /// No description provided for @patternCityHint.
  ///
  /// In en, this message translates to:
  /// **'Select a city'**
  String get patternCityHint;

  /// No description provided for @patternCityRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a city'**
  String get patternCityRequired;

  /// No description provided for @patternDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Request details'**
  String get patternDetailsLabel;

  /// No description provided for @patternDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Describe what you need'**
  String get patternDetailsHint;

  /// No description provided for @patternDetailsRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the request details'**
  String get patternDetailsRequired;

  /// No description provided for @patternDetailsSample.
  ///
  /// In en, this message translates to:
  /// **'Adding a second floor to my house in Al Nakheel district.'**
  String get patternDetailsSample;

  /// No description provided for @patternDocumentsIntro.
  ///
  /// In en, this message translates to:
  /// **'Attach a copy of your ID and the documents that support your request.'**
  String get patternDocumentsIntro;

  /// No description provided for @patternAttachments.
  ///
  /// In en, this message translates to:
  /// **'Attachments'**
  String get patternAttachments;

  /// No description provided for @patternAttachmentsHelper.
  ///
  /// In en, this message translates to:
  /// **'PDF, JPG or PNG, up to 5 MB each'**
  String get patternAttachmentsHelper;

  /// No description provided for @patternAttachmentsRequired.
  ///
  /// In en, this message translates to:
  /// **'Please attach at least one document'**
  String get patternAttachmentsRequired;

  /// No description provided for @patternAttachmentsUploading.
  ///
  /// In en, this message translates to:
  /// **'Please wait until the files finish uploading'**
  String get patternAttachmentsUploading;

  /// No description provided for @patternReviewHeading.
  ///
  /// In en, this message translates to:
  /// **'Review your application'**
  String get patternReviewHeading;

  /// No description provided for @patternReviewIntro.
  ///
  /// In en, this message translates to:
  /// **'Check the details before you submit. You can\'t edit the application after that.'**
  String get patternReviewIntro;

  /// No description provided for @patternEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get patternEdit;

  /// No description provided for @patternConsent.
  ///
  /// In en, this message translates to:
  /// **'I confirm that the information I entered is correct'**
  String get patternConsent;

  /// No description provided for @patternConsentRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm that the information is correct'**
  String get patternConsentRequired;

  /// No description provided for @patternBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get patternBack;

  /// No description provided for @patternNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get patternNext;

  /// No description provided for @patternSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get patternSubmit;

  /// No description provided for @patternSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting'**
  String get patternSubmitting;

  /// No description provided for @patternDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard the application?'**
  String get patternDiscardTitle;

  /// No description provided for @patternDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'The information you entered will not be saved.'**
  String get patternDiscardMessage;

  /// No description provided for @patternDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get patternDiscard;

  /// No description provided for @patternKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get patternKeepEditing;

  /// No description provided for @patternResultSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Your application was submitted'**
  String get patternResultSuccessTitle;

  /// No description provided for @patternResultSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'We\'ll review it within {days} and notify you of the decision.'**
  String patternResultSuccessMessage(Object days);

  /// No description provided for @patternResultFailureTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t submit your application'**
  String get patternResultFailureTitle;

  /// No description provided for @patternResultFailureMessage.
  ///
  /// In en, this message translates to:
  /// **'Your answers are saved. Try again in a few minutes, or contact us if the problem continues.'**
  String get patternResultFailureMessage;

  /// No description provided for @patternRequestNumber.
  ///
  /// In en, this message translates to:
  /// **'Request number'**
  String get patternRequestNumber;

  /// No description provided for @patternService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get patternService;

  /// No description provided for @patternSubmittedDate.
  ///
  /// In en, this message translates to:
  /// **'Submitted on'**
  String get patternSubmittedDate;

  /// No description provided for @patternExpectedDecision.
  ///
  /// In en, this message translates to:
  /// **'Expected decision'**
  String get patternExpectedDecision;

  /// No description provided for @patternWithin.
  ///
  /// In en, this message translates to:
  /// **'Within {days}'**
  String patternWithin(Object days);

  /// No description provided for @patternCopyNumber.
  ///
  /// In en, this message translates to:
  /// **'Copy the request number'**
  String get patternCopyNumber;

  /// No description provided for @patternNumberCopied.
  ///
  /// In en, this message translates to:
  /// **'Request number copied'**
  String get patternNumberCopied;

  /// No description provided for @patternBackToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get patternBackToHome;

  /// No description provided for @patternViewRequest.
  ///
  /// In en, this message translates to:
  /// **'View the request'**
  String get patternViewRequest;

  /// No description provided for @patternTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get patternTryAgain;

  /// No description provided for @patternErrorCode.
  ///
  /// In en, this message translates to:
  /// **'Error code'**
  String get patternErrorCode;

  /// No description provided for @patternPropOutcome.
  ///
  /// In en, this message translates to:
  /// **'Outcome'**
  String get patternPropOutcome;

  /// No description provided for @patternOutcomeSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get patternOutcomeSuccess;

  /// No description provided for @patternOutcomeFailure.
  ///
  /// In en, this message translates to:
  /// **'Failure'**
  String get patternOutcomeFailure;

  /// No description provided for @patternSearchRequestsLabel.
  ///
  /// In en, this message translates to:
  /// **'Search requests'**
  String get patternSearchRequestsLabel;

  /// No description provided for @patternSearchRequestsHint.
  ///
  /// In en, this message translates to:
  /// **'Request number or service'**
  String get patternSearchRequestsHint;

  /// No description provided for @patternScopeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get patternScopeAll;

  /// No description provided for @patternScopeOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get patternScopeOpen;

  /// No description provided for @patternScopeClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get patternScopeClosed;

  /// No description provided for @patternFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter requests'**
  String get patternFilterTitle;

  /// No description provided for @patternPeriod30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get patternPeriod30Days;

  /// No description provided for @patternPeriod6Months.
  ///
  /// In en, this message translates to:
  /// **'Last 6 months'**
  String get patternPeriod6Months;

  /// No description provided for @patternPeriod12Months.
  ///
  /// In en, this message translates to:
  /// **'Last 12 months'**
  String get patternPeriod12Months;

  /// No description provided for @patternFilterClear.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get patternFilterClear;

  /// No description provided for @patternRemoveFilter.
  ///
  /// In en, this message translates to:
  /// **'Remove {label}'**
  String patternRemoveFilter(Object label);

  /// No description provided for @patternLoadingRequests.
  ///
  /// In en, this message translates to:
  /// **'Loading your requests'**
  String get patternLoadingRequests;

  /// No description provided for @patternLoadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your requests'**
  String get patternLoadErrorTitle;

  /// No description provided for @patternLoadErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get patternLoadErrorMessage;

  /// No description provided for @patternNoRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'You have no requests yet'**
  String get patternNoRequestsTitle;

  /// No description provided for @patternNoRequestsMessage.
  ///
  /// In en, this message translates to:
  /// **'The requests you submit appear here, with their status.'**
  String get patternNoRequestsMessage;

  /// No description provided for @patternBrowseServices.
  ///
  /// In en, this message translates to:
  /// **'Browse services'**
  String get patternBrowseServices;

  /// No description provided for @patternNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'No requests match'**
  String get patternNoMatchTitle;

  /// No description provided for @patternNoMatchMessage.
  ///
  /// In en, this message translates to:
  /// **'Try another search, or remove some filters.'**
  String get patternNoMatchMessage;

  /// No description provided for @patternClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear search and filters'**
  String get patternClearAll;

  /// No description provided for @patternStateLoaded.
  ///
  /// In en, this message translates to:
  /// **'Loaded'**
  String get patternStateLoaded;

  /// No description provided for @patternStateLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get patternStateLoading;

  /// No description provided for @patternStateEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get patternStateEmpty;

  /// No description provided for @patternStateError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get patternStateError;

  /// No description provided for @patternRequestDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Request details'**
  String get patternRequestDetailsTitle;

  /// No description provided for @patternActionTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload an updated site plan'**
  String get patternActionTitle;

  /// No description provided for @patternActionMessage.
  ///
  /// In en, this message translates to:
  /// **'The plan you attached is unclear. Upload a new copy by 24 December to keep your request open.'**
  String get patternActionMessage;

  /// No description provided for @patternUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get patternUpload;

  /// No description provided for @patternUploaded.
  ///
  /// In en, this message translates to:
  /// **'Document uploaded'**
  String get patternUploaded;

  /// No description provided for @patternUploadedMessage.
  ///
  /// In en, this message translates to:
  /// **'We\'ll continue reviewing your request.'**
  String get patternUploadedMessage;

  /// No description provided for @patternRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your request was rejected'**
  String get patternRejectedTitle;

  /// No description provided for @patternRejectedMessage.
  ///
  /// In en, this message translates to:
  /// **'The documents don\'t match the location on the map. You can apply again with the correct documents.'**
  String get patternRejectedMessage;

  /// No description provided for @patternApplyAgain.
  ///
  /// In en, this message translates to:
  /// **'Apply again'**
  String get patternApplyAgain;

  /// No description provided for @patternCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your request is complete'**
  String get patternCompletedTitle;

  /// No description provided for @patternCompletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Download the document, or show it from the app when asked.'**
  String get patternCompletedMessage;

  /// No description provided for @patternDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get patternDownload;

  /// No description provided for @patternDownloadStarted.
  ///
  /// In en, this message translates to:
  /// **'Download started'**
  String get patternDownloadStarted;

  /// No description provided for @patternDownloadFile.
  ///
  /// In en, this message translates to:
  /// **'Download {name}'**
  String patternDownloadFile(Object name);

  /// No description provided for @patternCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'You canceled this request'**
  String get patternCancelledTitle;

  /// No description provided for @patternCancelledMessage.
  ///
  /// In en, this message translates to:
  /// **'You can submit a new request at any time.'**
  String get patternCancelledMessage;

  /// No description provided for @patternProgress.
  ///
  /// In en, this message translates to:
  /// **'Request progress'**
  String get patternProgress;

  /// No description provided for @patternTimelineSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get patternTimelineSubmitted;

  /// No description provided for @patternTimelineDecision.
  ///
  /// In en, this message translates to:
  /// **'Decision'**
  String get patternTimelineDecision;

  /// No description provided for @patternTimelineWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your action'**
  String get patternTimelineWaiting;

  /// No description provided for @patternCancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel the request'**
  String get patternCancelRequest;

  /// No description provided for @patternCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this request?'**
  String get patternCancelTitle;

  /// No description provided for @patternCancelMessage.
  ///
  /// In en, this message translates to:
  /// **'You can\'t undo this. To continue later, you\'ll need to submit a new request.'**
  String get patternCancelMessage;

  /// No description provided for @patternKeepRequest.
  ///
  /// In en, this message translates to:
  /// **'Keep the request'**
  String get patternKeepRequest;

  /// No description provided for @patternRequestCancelled.
  ///
  /// In en, this message translates to:
  /// **'Request canceled'**
  String get patternRequestCancelled;

  /// No description provided for @patternPropStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get patternPropStatus;

  /// No description provided for @patternUserInitials.
  ///
  /// In en, this message translates to:
  /// **'MA'**
  String get patternUserInitials;

  /// No description provided for @patternEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get patternEditProfile;

  /// No description provided for @patternPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get patternPreferences;

  /// No description provided for @patternNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Request updates and reminders'**
  String get patternNotificationsSubtitle;

  /// No description provided for @patternLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get patternLanguage;

  /// No description provided for @patternDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get patternDarkMode;

  /// No description provided for @patternSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get patternSecurity;

  /// No description provided for @patternChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get patternChangePassword;

  /// No description provided for @patternBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Sign in with fingerprint'**
  String get patternBiometrics;

  /// No description provided for @patternHelp.
  ///
  /// In en, this message translates to:
  /// **'Help and support'**
  String get patternHelp;

  /// No description provided for @patternHelpCenter.
  ///
  /// In en, this message translates to:
  /// **'Help center'**
  String get patternHelpCenter;

  /// No description provided for @patternContactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get patternContactUs;

  /// No description provided for @patternSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get patternSignOut;

  /// No description provided for @patternSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of your account?'**
  String get patternSignOutTitle;

  /// No description provided for @patternSignOutMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'ll need your national ID number and password to sign in again.'**
  String get patternSignOutMessage;

  /// No description provided for @patternCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get patternCancel;

  /// No description provided for @patternDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get patternDeleteAccount;

  /// No description provided for @patternDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get patternDeleteTitle;

  /// No description provided for @patternDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This deletes your account and your request history. You can\'t undo it.'**
  String get patternDeleteMessage;

  /// No description provided for @patternAccountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted'**
  String get patternAccountDeleted;

  /// No description provided for @pagePatternSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get pagePatternSignInTitle;

  /// No description provided for @pagePatternSignInDescription.
  ///
  /// In en, this message translates to:
  /// **'National ID and password, then a verification code, with field validation and a server error.'**
  String get pagePatternSignInDescription;

  /// No description provided for @pagePatternServicesHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Services home'**
  String get pagePatternServicesHomeTitle;

  /// No description provided for @pagePatternServicesHomeDescription.
  ///
  /// In en, this message translates to:
  /// **'The app shell: services, recent requests and navigation that adapts to the width.'**
  String get pagePatternServicesHomeDescription;

  /// No description provided for @pagePatternServicePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Service page'**
  String get pagePatternServicePageTitle;

  /// No description provided for @pagePatternServicePageDescription.
  ///
  /// In en, this message translates to:
  /// **'The DGA service template: details, steps, requirements, documents and rating.'**
  String get pagePatternServicePageDescription;

  /// No description provided for @pagePatternApplicationTitle.
  ///
  /// In en, this message translates to:
  /// **'Application form'**
  String get pagePatternApplicationTitle;

  /// No description provided for @pagePatternApplicationDescription.
  ///
  /// In en, this message translates to:
  /// **'A multi-step form with a stepper, validation, uploads and a review step.'**
  String get pagePatternApplicationDescription;

  /// No description provided for @pagePatternResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get pagePatternResultTitle;

  /// No description provided for @pagePatternResultDescription.
  ///
  /// In en, this message translates to:
  /// **'Confirms a submission or explains a failure, and offers the next step.'**
  String get pagePatternResultDescription;

  /// No description provided for @pagePatternRequestListTitle.
  ///
  /// In en, this message translates to:
  /// **'Request list'**
  String get pagePatternRequestListTitle;

  /// No description provided for @pagePatternRequestListDescription.
  ///
  /// In en, this message translates to:
  /// **'Search, filters, and the loading, empty and error states of a list.'**
  String get pagePatternRequestListDescription;

  /// No description provided for @pagePatternRequestDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Request details'**
  String get pagePatternRequestDetailsTitle;

  /// No description provided for @pagePatternRequestDetailsDescription.
  ///
  /// In en, this message translates to:
  /// **'Status, the action required, a progress timeline and a confirmed cancellation.'**
  String get pagePatternRequestDetailsDescription;

  /// No description provided for @pagePatternSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Account and settings'**
  String get pagePatternSettingsTitle;

  /// No description provided for @pagePatternSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Profile, grouped settings, sign out and account deletion.'**
  String get pagePatternSettingsDescription;

  /// No description provided for @otpLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get otpLabel;

  /// No description provided for @otpHelper.
  ///
  /// In en, this message translates to:
  /// **'Enter the code we sent you by SMS'**
  String get otpHelper;

  /// No description provided for @otpWrong.
  ///
  /// In en, this message translates to:
  /// **'The code is incorrect. Check it and try again.'**
  String get otpWrong;

  /// No description provided for @otpDemoHint.
  ///
  /// In en, this message translates to:
  /// **'Try {code}: any other complete code shows the error. Long-press the cells to paste a code.'**
  String otpDemoHint(String code);

  /// No description provided for @otpVerified.
  ///
  /// In en, this message translates to:
  /// **'Code verified'**
  String get otpVerified;

  /// No description provided for @otpLength.
  ///
  /// In en, this message translates to:
  /// **'Number of digits'**
  String get otpLength;

  /// No description provided for @otpObscure.
  ///
  /// In en, this message translates to:
  /// **'Hide the digits (PIN)'**
  String get otpObscure;

  /// No description provided for @otpFormSection.
  ///
  /// In en, this message translates to:
  /// **'In a form'**
  String get otpFormSection;

  /// No description provided for @otpPinLabel.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get otpPinLabel;

  /// No description provided for @otpPinRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter all 4 digits'**
  String get otpPinRequired;

  /// No description provided for @otpSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get otpSave;

  /// No description provided for @otpPinSaved.
  ///
  /// In en, this message translates to:
  /// **'PIN saved'**
  String get otpPinSaved;

  /// No description provided for @pageFormValidationTitle.
  ///
  /// In en, this message translates to:
  /// **'Form validation'**
  String get pageFormValidationTitle;

  /// No description provided for @pageFormValidationDescription.
  ///
  /// In en, this message translates to:
  /// **'Form fields that validate, save and reset together: dropdown, multiselect dropdown, radio group, checkbox group, file upload and checkbox.'**
  String get pageFormValidationDescription;

  /// No description provided for @formCityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get formCityLabel;

  /// No description provided for @formCityHint.
  ///
  /// In en, this message translates to:
  /// **'Select a city'**
  String get formCityHint;

  /// No description provided for @formCityRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a city'**
  String get formCityRequired;

  /// No description provided for @formDeliveryLabel.
  ///
  /// In en, this message translates to:
  /// **'Delivery method'**
  String get formDeliveryLabel;

  /// No description provided for @formDeliveryHome.
  ///
  /// In en, this message translates to:
  /// **'Home delivery'**
  String get formDeliveryHome;

  /// No description provided for @formDeliveryPickup.
  ///
  /// In en, this message translates to:
  /// **'Pick up from a branch'**
  String get formDeliveryPickup;

  /// No description provided for @formDeliveryRequired.
  ///
  /// In en, this message translates to:
  /// **'Please choose a delivery method'**
  String get formDeliveryRequired;

  /// No description provided for @formLanguagesLabel.
  ///
  /// In en, this message translates to:
  /// **'Languages you speak'**
  String get formLanguagesLabel;

  /// No description provided for @formLanguagesHint.
  ///
  /// In en, this message translates to:
  /// **'Select languages'**
  String get formLanguagesHint;

  /// No description provided for @formLanguagesRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select at least one language'**
  String get formLanguagesRequired;

  /// No description provided for @formLanguageArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get formLanguageArabic;

  /// No description provided for @formLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get formLanguageEnglish;

  /// No description provided for @formLanguageFrench.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get formLanguageFrench;

  /// No description provided for @formServicesLabel.
  ///
  /// In en, this message translates to:
  /// **'Services to connect'**
  String get formServicesLabel;

  /// No description provided for @formServicesWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get formServicesWater;

  /// No description provided for @formServicesElectricity.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get formServicesElectricity;

  /// No description provided for @formServicesElectricityHelper.
  ///
  /// In en, this message translates to:
  /// **'Billed monthly'**
  String get formServicesElectricityHelper;

  /// No description provided for @formServicesGas.
  ///
  /// In en, this message translates to:
  /// **'Gas'**
  String get formServicesGas;

  /// No description provided for @formServicesRequired.
  ///
  /// In en, this message translates to:
  /// **'Please choose at least one service'**
  String get formServicesRequired;

  /// No description provided for @formAttachmentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Supporting documents'**
  String get formAttachmentsLabel;

  /// No description provided for @formAttachmentsHelper.
  ///
  /// In en, this message translates to:
  /// **'Up to 3 files'**
  String get formAttachmentsHelper;

  /// No description provided for @formAttachmentsRequired.
  ///
  /// In en, this message translates to:
  /// **'Please attach a document'**
  String get formAttachmentsRequired;

  /// No description provided for @formAttachmentsTooMany.
  ///
  /// In en, this message translates to:
  /// **'Attach up to 3 files'**
  String get formAttachmentsTooMany;

  /// No description provided for @formTerms.
  ///
  /// In en, this message translates to:
  /// **'I accept the terms and conditions'**
  String get formTerms;

  /// No description provided for @formTermsRequired.
  ///
  /// In en, this message translates to:
  /// **'Please accept the terms and conditions'**
  String get formTermsRequired;

  /// No description provided for @formSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get formSubmit;

  /// No description provided for @formSaved.
  ///
  /// In en, this message translates to:
  /// **'Your details were saved successfully'**
  String get formSaved;

  /// No description provided for @pageEmptyStateTitle.
  ///
  /// In en, this message translates to:
  /// **'Empty state'**
  String get pageEmptyStateTitle;

  /// No description provided for @pageEmptyStateDescription.
  ///
  /// In en, this message translates to:
  /// **'A message for a screen or list with nothing to show, and what to do next.'**
  String get pageEmptyStateDescription;

  /// No description provided for @pageBottomActionBarTitle.
  ///
  /// In en, this message translates to:
  /// **'Bottom action bar'**
  String get pageBottomActionBarTitle;

  /// No description provided for @pageBottomActionBarDescription.
  ///
  /// In en, this message translates to:
  /// **'A screen\'s main actions: fixed to the bottom of long screens, or at the end of short ones.'**
  String get pageBottomActionBarDescription;

  /// No description provided for @emptyStateKindEmpty.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get emptyStateKindEmpty;

  /// No description provided for @emptyStateKindNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get emptyStateKindNoResults;

  /// No description provided for @emptyStateKindError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get emptyStateKindError;

  /// No description provided for @bottomBarStyleFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get bottomBarStyleFixed;

  /// No description provided for @bottomBarStyleInline.
  ///
  /// In en, this message translates to:
  /// **'At the end of the content'**
  String get bottomBarStyleInline;

  /// No description provided for @bottomBarLongTitle.
  ///
  /// In en, this message translates to:
  /// **'A long screen'**
  String get bottomBarLongTitle;

  /// No description provided for @bottomBarLongBody.
  ///
  /// In en, this message translates to:
  /// **'The bar stays at the bottom while this content scrolls, so the main action is always in reach.'**
  String get bottomBarLongBody;

  /// No description provided for @bottomBarShortTitle.
  ///
  /// In en, this message translates to:
  /// **'A short screen'**
  String get bottomBarShortTitle;

  /// No description provided for @bottomBarShortBody.
  ///
  /// In en, this message translates to:
  /// **'On a phone the actions sit at the bottom, in thumb reach and above the keyboard. From 600 wide they sit right under the content.'**
  String get bottomBarShortBody;

  /// No description provided for @amountDecimalsAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get amountDecimalsAuto;

  /// No description provided for @amountMonthlyInstallment.
  ///
  /// In en, this message translates to:
  /// **'Monthly installment'**
  String get amountMonthlyInstallment;

  /// No description provided for @amountRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get amountRemaining;

  /// No description provided for @amountRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get amountRefund;

  /// No description provided for @amountSentenceBefore.
  ///
  /// In en, this message translates to:
  /// **'Monthly support of up to '**
  String get amountSentenceBefore;

  /// No description provided for @amountFeeMessage.
  ///
  /// In en, this message translates to:
  /// **'The request fee is {amount}, paid once.'**
  String amountFeeMessage(String amount);

  /// No description provided for @amountSignNote.
  ///
  /// In en, this message translates to:
  /// **'The sign stays on the left of the number in Arabic and English, with a space, as the SAMA guidelines ask.'**
  String get amountSignNote;

  /// No description provided for @propDecimals.
  ///
  /// In en, this message translates to:
  /// **'Decimals'**
  String get propDecimals;

  /// No description provided for @pageDescriptionListTitle.
  ///
  /// In en, this message translates to:
  /// **'Description list'**
  String get pageDescriptionListTitle;

  /// No description provided for @pageDescriptionListDescription.
  ///
  /// In en, this message translates to:
  /// **'Labels and their values, as in request details, a profile or a receipt.'**
  String get pageDescriptionListDescription;

  /// No description provided for @propLayout.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get propLayout;

  /// No description provided for @propDividers.
  ///
  /// In en, this message translates to:
  /// **'Dividers'**
  String get propDividers;

  /// No description provided for @optAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get optAuto;

  /// No description provided for @descListInCard.
  ///
  /// In en, this message translates to:
  /// **'In a card'**
  String get descListInCard;

  /// No description provided for @descListCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment details'**
  String get descListCardTitle;

  /// No description provided for @descListRequestNumber.
  ///
  /// In en, this message translates to:
  /// **'Request number'**
  String get descListRequestNumber;

  /// No description provided for @descListStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get descListStatus;

  /// No description provided for @descListStatusValue.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get descListStatusValue;

  /// No description provided for @descListMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get descListMobile;

  /// No description provided for @descListEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get descListEmail;

  /// No description provided for @descListIban.
  ///
  /// In en, this message translates to:
  /// **'IBAN'**
  String get descListIban;

  /// No description provided for @descListAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get descListAmount;

  /// No description provided for @descListAddress.
  ///
  /// In en, this message translates to:
  /// **'National address'**
  String get descListAddress;

  /// No description provided for @descListAddressValue.
  ///
  /// In en, this message translates to:
  /// **'2929 King Fahd Road, Al Olaya, Riyadh 12211'**
  String get descListAddressValue;

  /// No description provided for @descListReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get descListReceipt;

  /// No description provided for @descListReceiptLink.
  ///
  /// In en, this message translates to:
  /// **'View receipt'**
  String get descListReceiptLink;

  /// No description provided for @pageRatingSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Rating sheet'**
  String get pageRatingSheetTitle;

  /// No description provided for @pageRatingSheetDescription.
  ///
  /// In en, this message translates to:
  /// **'Asks for a satisfaction rating after a transaction.'**
  String get pageRatingSheetDescription;

  /// No description provided for @ratingSheetOpen.
  ///
  /// In en, this message translates to:
  /// **'Rate the service'**
  String get ratingSheetOpen;

  /// No description provided for @ratingSheetNoResult.
  ///
  /// In en, this message translates to:
  /// **'No rating yet.'**
  String get ratingSheetNoResult;

  /// No description provided for @ratingSheetSkipped.
  ///
  /// In en, this message translates to:
  /// **'The sheet was closed without a rating.'**
  String get ratingSheetSkipped;

  /// No description provided for @ratingSheetResult.
  ///
  /// In en, this message translates to:
  /// **'{stars} out of 5'**
  String ratingSheetResult(int stars);

  /// No description provided for @ratingSheetResultComment.
  ///
  /// In en, this message translates to:
  /// **'Comment: {comment}'**
  String ratingSheetResultComment(Object comment);

  /// No description provided for @ratingSheetThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your rating'**
  String get ratingSheetThanks;

  /// No description provided for @ratingSheetThanksMessage.
  ///
  /// In en, this message translates to:
  /// **'Your feedback helps us improve the service.'**
  String get ratingSheetThanksMessage;

  /// No description provided for @ratingSheetPropComment.
  ///
  /// In en, this message translates to:
  /// **'Comment field'**
  String get ratingSheetPropComment;

  /// No description provided for @ratingSheetPropMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Limit the comment to 200 characters'**
  String get ratingSheetPropMaxLength;

  /// No description provided for @ratingSheetPropSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip button'**
  String get ratingSheetPropSkip;

  /// No description provided for @ratingSheetPropCustomTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom title and question'**
  String get ratingSheetPropCustomTitle;

  /// No description provided for @ratingSheetCustomTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate your appointment'**
  String get ratingSheetCustomTitle;

  /// No description provided for @ratingSheetCustomDescription.
  ///
  /// In en, this message translates to:
  /// **'How was your visit to the service center?'**
  String get ratingSheetCustomDescription;

  /// No description provided for @patternRatePrompt.
  ///
  /// In en, this message translates to:
  /// **'How was your experience with this service?'**
  String get patternRatePrompt;

  /// No description provided for @patternRateService.
  ///
  /// In en, this message translates to:
  /// **'Rate the service'**
  String get patternRateService;

  /// No description provided for @patternRated.
  ///
  /// In en, this message translates to:
  /// **'Thank you for rating the service'**
  String get patternRated;

  /// No description provided for @filtrationPriceUpTo.
  ///
  /// In en, this message translates to:
  /// **'Up to {amount}'**
  String filtrationPriceUpTo(String amount);

  /// No description provided for @patternFileSizeKB.
  ///
  /// In en, this message translates to:
  /// **'{size} KB'**
  String patternFileSizeKB(String size);

  /// No description provided for @patternFileSizeMB.
  ///
  /// In en, this message translates to:
  /// **'{size} MB'**
  String patternFileSizeMB(String size);

  /// No description provided for @patternNationalIdEndingIn.
  ///
  /// In en, this message translates to:
  /// **'National ID ending in {digits}'**
  String patternNationalIdEndingIn(String digits);

  /// No description provided for @propDense.
  ///
  /// In en, this message translates to:
  /// **'Dense'**
  String get propDense;

  /// No description provided for @propCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get propCompact;

  /// No description provided for @accordionsAllowMultipleOpen.
  ///
  /// In en, this message translates to:
  /// **'Several open at once'**
  String get accordionsAllowMultipleOpen;

  /// No description provided for @cardsHeaderAction.
  ///
  /// In en, this message translates to:
  /// **'Action in the title row'**
  String get cardsHeaderAction;

  /// No description provided for @amountPayByMessage.
  ///
  /// In en, this message translates to:
  /// **'You will pay {amount} by {date}.'**
  String amountPayByMessage(String amount, String date);

  /// No description provided for @amountFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountFieldLabel;

  /// No description provided for @amountFieldHelper.
  ///
  /// In en, this message translates to:
  /// **'Thousands are grouped as you type; Arabic digits work too.'**
  String get amountFieldHelper;

  /// No description provided for @catalogNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get catalogNew;

  /// No description provided for @buttonsBadge.
  ///
  /// In en, this message translates to:
  /// **'Badge'**
  String get buttonsBadge;

  /// No description provided for @skeletonExampleForm.
  ///
  /// In en, this message translates to:
  /// **'Form (preset)'**
  String get skeletonExampleForm;

  /// No description provided for @skeletonExampleCard.
  ///
  /// In en, this message translates to:
  /// **'Card (preset)'**
  String get skeletonExampleCard;

  /// No description provided for @datePickerMarkEvents.
  ///
  /// In en, this message translates to:
  /// **'Mark appointment days'**
  String get datePickerMarkEvents;

  /// No description provided for @datePickerEventDay.
  ///
  /// In en, this message translates to:
  /// **'Has an appointment'**
  String get datePickerEventDay;

  /// No description provided for @bottomBarHeader.
  ///
  /// In en, this message translates to:
  /// **'Consent above the actions'**
  String get bottomBarHeader;

  /// No description provided for @numberGroupDigits.
  ///
  /// In en, this message translates to:
  /// **'Group thousands'**
  String get numberGroupDigits;

  /// No description provided for @numberClampOnBlur.
  ///
  /// In en, this message translates to:
  /// **'Clamp on blur'**
  String get numberClampOnBlur;

  /// No description provided for @numberClampOnBlurHint.
  ///
  /// In en, this message translates to:
  /// **'Off: a typed value outside the bounds stays, and the form explains it'**
  String get numberClampOnBlurHint;

  /// No description provided for @descListAppointment.
  ///
  /// In en, this message translates to:
  /// **'Appointment'**
  String get descListAppointment;

  /// No description provided for @filtrationPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get filtrationPeriod;

  /// No description provided for @filtrationFromChip.
  ///
  /// In en, this message translates to:
  /// **'From {date}'**
  String filtrationFromChip(String date);

  /// No description provided for @filtrationToChip.
  ///
  /// In en, this message translates to:
  /// **'To {date}'**
  String filtrationToChip(String date);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
