// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SDGA Design System';

  @override
  String get navHome => 'Home';

  @override
  String get catalogHeadline => 'Saudi DGA design system for Flutter';

  @override
  String get catalogIntro =>
      'Browse the components and foundations, try their options live, and check them in light and dark mode, in English and Arabic, and with large text.';

  @override
  String get catalogSearchLabel => 'Search';

  @override
  String get catalogSearchHint => 'Search components';

  @override
  String get catalogFilterAll => 'All';

  @override
  String catalogNoResults(Object query) {
    return 'No results for “$query”';
  }

  @override
  String get catalogNoResultsHint => 'Try another name, in English or Arabic.';

  @override
  String get catalogClearSearch => 'Clear search';

  @override
  String catalogItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get settingsLanguageButton => 'العربية';

  @override
  String get settingsLanguageTooltip => 'Switch to Arabic';

  @override
  String get settingsDarkModeTooltip => 'Switch to dark mode';

  @override
  String get settingsLightModeTooltip => 'Switch to light mode';

  @override
  String settingsTextSizeTooltip(int percent) {
    return 'Text size: $percent% (tap to change)';
  }

  @override
  String get propertiesTitle => 'Properties';

  @override
  String get propertiesButton => 'Properties';

  @override
  String get propertiesNone => 'This component has nothing to configure.';

  @override
  String get directionLtrLabel => 'Always left to right';

  @override
  String get directionRtlLabel => 'Always right to left';

  @override
  String get groupFoundations => 'Foundations';

  @override
  String get groupActions => 'Actions';

  @override
  String get groupForms => 'Forms and inputs';

  @override
  String get groupNavigation => 'Navigation';

  @override
  String get groupContent => 'Content display';

  @override
  String get groupFeedback => 'Feedback';

  @override
  String get groupLoading => 'Loading';

  @override
  String get pageColorsTitle => 'Colors';

  @override
  String get pageColorsDescription =>
      'Theme color tokens of SDGAColorScheme and the base palettes, in the current mode.';

  @override
  String get pageTypographyTitle => 'Typography';

  @override
  String get pageTypographyDescription =>
      'The SDGATextStyles scale in IBM Plex Sans Arabic, with sample text in both languages.';

  @override
  String get pageShadowsTitle => 'Shadows';

  @override
  String get pageShadowsDescription =>
      'The SDGAShadows elevation levels on cards.';

  @override
  String get pageIconsTitle => 'Icons';

  @override
  String get pageIconsDescription =>
      'A selection of the sdga_icons Stroke and Solid icons, with sizes and colors.';

  @override
  String get pageButtonsTitle => 'Buttons';

  @override
  String get pageButtonsDescription =>
      'Trigger an action. Primary, secondary, subtle, transparent, destructive and floating buttons.';

  @override
  String get pageChipsTitle => 'Chips';

  @override
  String get pageChipsDescription =>
      'Compact elements to filter, select or remove options.';

  @override
  String get pageLinkTitle => 'Link';

  @override
  String get pageLinkDescription =>
      'Navigates to another page or resource, inline or on its own.';

  @override
  String get pageCheckboxesTitle => 'Checkboxes';

  @override
  String get pageCheckboxesDescription =>
      'Select one or more options, including an indeterminate state.';

  @override
  String get pageRadioTitle => 'Radio buttons';

  @override
  String get pageRadioDescription => 'Select exactly one option from a list.';

  @override
  String get pageSwitchTitle => 'Switch';

  @override
  String get pageSwitchDescription => 'Turns a setting on or off immediately.';

  @override
  String get pageSliderTitle => 'Slider';

  @override
  String get pageSliderDescription =>
      'Picks a value or a range by dragging a handle.';

  @override
  String get pageTextInputTitle => 'Text input';

  @override
  String get pageTextInputDescription =>
      'Single and multi-line text fields with label, helper, error and affixes.';

  @override
  String get pageNumberInputTitle => 'Number input';

  @override
  String get pageNumberInputDescription =>
      'A numeric field with step buttons, limits and sizes.';

  @override
  String get pageOtpInputTitle => 'Verification code input';

  @override
  String get pageOtpInputDescription =>
      'One cell per digit for SMS codes and PINs, with autofill, paste and an error state.';

  @override
  String get pageDropdownTitle => 'Dropdown';

  @override
  String get pageDropdownDescription =>
      'Choose one or more options from a list, with optional search.';

  @override
  String get pageDatePickerTitle => 'Date picker';

  @override
  String get pageDatePickerDescription =>
      'Pick a date or a range of dates, in a dialog or inline.';

  @override
  String get pageFileUploadTitle => 'File upload';

  @override
  String get pageFileUploadDescription =>
      'Attach files, with upload progress and errors.';

  @override
  String get pageFiltrationTitle => 'Filtration';

  @override
  String get pageFiltrationDescription =>
      'A filter bar and panel to narrow down long lists.';

  @override
  String get pageRatingTitle => 'Rating';

  @override
  String get pageRatingDescription => 'Shows or collects a star rating.';

  @override
  String get pageAppBarTitle => 'App bar';

  @override
  String get pageAppBarDescription =>
      'The top bar with title, navigation and actions.';

  @override
  String get pageDrawerTitle => 'Drawer';

  @override
  String get pageDrawerDescription =>
      'A side menu for the main sections of an app.';

  @override
  String get pageNavigationBarTitle => 'Navigation bar';

  @override
  String get pageNavigationBarDescription =>
      'Bottom navigation between the top-level destinations.';

  @override
  String get pageTabsTitle => 'Tabs';

  @override
  String get pageTabsDescription =>
      'Switch between related views on the same page.';

  @override
  String get pageMenuTitle => 'Menu';

  @override
  String get pageMenuDescription =>
      'A list of actions that opens from a button.';

  @override
  String get pagePaginationTitle => 'Pagination';

  @override
  String get pagePaginationDescription => 'Moves between pages of results.';

  @override
  String get pageStepperTitle => 'Stepper';

  @override
  String get pageStepperDescription =>
      'Shows progress through the steps of a process.';

  @override
  String get pageRadialStepperTitle => 'Radial stepper';

  @override
  String get pageRadialStepperDescription =>
      'A compact circular step counter for multi-step flows.';

  @override
  String get pageAccordionsTitle => 'Accordions';

  @override
  String get pageAccordionsDescription =>
      'Expandable sections that show and hide content.';

  @override
  String get pageAmountTitle => 'Amount';

  @override
  String get pageAmountDescription =>
      'An amount in Saudi riyals with the new Riyal sign.';

  @override
  String get pageAvatarsTitle => 'Avatars';

  @override
  String get pageAvatarsDescription =>
      'A person or entity as a picture, initials or icon, alone or in groups.';

  @override
  String get pageBadgeTitle => 'Badge';

  @override
  String get pageBadgeDescription =>
      'A small count or status dot on another element.';

  @override
  String get pageCardsTitle => 'Cards';

  @override
  String get pageCardsDescription =>
      'Group related content and actions in a container.';

  @override
  String get pageCarouselTitle => 'Carousel';

  @override
  String get pageCarouselDescription =>
      'Slides through images or content, with arrows and indicators.';

  @override
  String get pageContentSwitchersTitle => 'Content switcher';

  @override
  String get pageContentSwitchersDescription =>
      'Switch between alternative views of the same content.';

  @override
  String get pageListTitle => 'List';

  @override
  String get pageListDescription =>
      'Rows of text with optional icons, controls and actions.';

  @override
  String get pageTagsTitle => 'Tags';

  @override
  String get pageTagsDescription =>
      'Label, categorize or show the status of items.';

  @override
  String get pageTooltipTitle => 'Tooltip';

  @override
  String get pageTooltipDescription =>
      'A short hint shown on hover, focus or long press.';

  @override
  String get pageBannersTitle => 'Banners';

  @override
  String get pageBannersDescription =>
      'A prominent message across the top of a page.';

  @override
  String get pageInlineAlertTitle => 'Inline alert';

  @override
  String get pageInlineAlertDescription =>
      'A contextual message inside the content.';

  @override
  String get pageNotificationToastTitle => 'Notification toast';

  @override
  String get pageNotificationToastDescription =>
      'A brief message that appears over the content.';

  @override
  String get pageModalsTitle => 'Modals';

  @override
  String get pageModalsDescription =>
      'Dialogs and bottom sheets that need the user’s attention.';

  @override
  String get pageSpinnersTitle => 'Spinners';

  @override
  String get pageSpinnersDescription => 'An indeterminate loading indicator.';

  @override
  String get pageProgressBarsTitle => 'Progress bar';

  @override
  String get pageProgressBarsDescription =>
      'Linear progress of a task, determinate or not.';

  @override
  String get pageCircularProgressBarTitle => 'Circular progress bar';

  @override
  String get pageCircularProgressBarDescription =>
      'Circular progress of a task with its percentage.';

  @override
  String get pageSkeletonTitle => 'Skeleton';

  @override
  String get pageSkeletonDescription =>
      'Placeholders that show the layout while content loads.';

  @override
  String get propRequestFocus => 'Move focus here';

  @override
  String get propStyle => 'Style';

  @override
  String get propSize => 'Size';

  @override
  String get propColor => 'Color';

  @override
  String get propType => 'Type';

  @override
  String get propDisabled => 'Disabled';

  @override
  String get propRounded => 'Rounded';

  @override
  String get propLeadingIcon => 'Leading icon';

  @override
  String get propTrailingIcon => 'Trailing icon';

  @override
  String get propIcon => 'Icon';

  @override
  String get propLabel => 'Label';

  @override
  String get propTitle => 'Title';

  @override
  String get propDescription => 'Description';

  @override
  String get propHelperText => 'Helper text';

  @override
  String get propError => 'Error';

  @override
  String get propRequired => 'Required';

  @override
  String get propValue => 'Value';

  @override
  String get propSelected => 'Selected';

  @override
  String get propAnimation => 'Animation';

  @override
  String get propOrientation => 'Orientation';

  @override
  String get propCount => 'Count';

  @override
  String get propActions => 'Actions';

  @override
  String get propCloseButton => 'Close button';

  @override
  String get propOnColor => 'On color';

  @override
  String get optExtraSmall => 'Extra small';

  @override
  String get optSmall => 'Small';

  @override
  String get optMedium => 'Medium';

  @override
  String get optLarge => 'Large';

  @override
  String get optExtraLarge => 'Extra large';

  @override
  String get optNeutral => 'Neutral';

  @override
  String get optBrand => 'Brand';

  @override
  String get optOnColor => 'On color';

  @override
  String get optInfo => 'Info';

  @override
  String get optSuccess => 'Success';

  @override
  String get optWarning => 'Warning';

  @override
  String get optError => 'Error';

  @override
  String get optHorizontal => 'Horizontal';

  @override
  String get optVertical => 'Vertical';

  @override
  String get optDefault => 'Default';

  @override
  String get optNone => 'None';

  @override
  String get optPrimary => 'Primary';

  @override
  String get optSecondary => 'Secondary';

  @override
  String get cityRiyadh => 'Riyadh';

  @override
  String get cityJeddah => 'Jeddah';

  @override
  String get cityMakkah => 'Makkah';

  @override
  String get cityMadinah => 'Madinah';

  @override
  String get cityDammam => 'Dammam';

  @override
  String get cityAbha => 'Abha';

  @override
  String get cityTabuk => 'Tabuk';

  @override
  String get cityAlUla => 'AlUla';

  @override
  String get demoPersonName => 'Sara Alqahtani';

  @override
  String get demoPersonInitials => 'SQ';

  @override
  String get demoPersonEmail => 'sara@example.sa';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get reset => 'Reset';

  @override
  String get learnMore => 'Learn more';

  @override
  String get arabicNameLabel => 'Full name (Arabic)';

  @override
  String get arabicNameHelper => 'The keyboard opens in Arabic where supported';

  @override
  String get emailLabel => 'Email address';

  @override
  String get emailHelper => 'The keyboard opens in English where supported';

  @override
  String get amountLabel => 'Amount';

  @override
  String get amountHelper => 'Tabbing into the field selects the whole amount';

  @override
  String get nationalIdLabel => 'National ID';

  @override
  String get nationalIdHint => '10 digits';

  @override
  String get nationalIdRequired => 'National ID is required';

  @override
  String get nationalIdInvalid => 'Enter 10 digits starting with 1 or 2';

  @override
  String get nationalIdFormatTitle => 'National ID format';

  @override
  String get nationalIdFormatBody =>
      'Citizen IDs start with 1 and resident IDs start with 2. Both have 10 digits.';

  @override
  String get validate => 'Validate';

  @override
  String get dropdownKeyboardHint =>
      'Keyboard: use the arrow keys to highlight an option, Enter to select it and Esc to close the menu. Type to filter when search is on.';

  @override
  String get radioKeyboardHint => 'Use arrow keys to move between options';

  @override
  String get tooltipWideBody =>
      'This bubble uses constraints to grow up to 320px wide before the text wraps';

  @override
  String get openDialog => 'Open Dialog';

  @override
  String get deleteFileTitle => 'Delete file?';

  @override
  String get deleteFileContent =>
      'This file will be permanently deleted from your documents. This action cannot be undone.';

  @override
  String get controlsReadOnly => 'Read-only';

  @override
  String get controlsWithLabel => 'With label';

  @override
  String get controlsAlertMessage => 'Alert message';

  @override
  String get controlsAlertType => 'Alert type';

  @override
  String get controlsLabelSection => 'Label and messages';

  @override
  String get controlsStateSection => 'State';

  @override
  String get controlsLongLabel => 'Long label';

  @override
  String get buttonsTypeButton => 'Button';

  @override
  String get buttonsTypeIcon => 'Icon only';

  @override
  String get buttonsTypeDestructive => 'Destructive';

  @override
  String get buttonsTypeDestructiveIcon => 'Destructive icon';

  @override
  String get buttonsTypeMenu => 'Menu';

  @override
  String get buttonsTypeFab => 'Floating';

  @override
  String get buttonsTypeClose => 'Close';

  @override
  String get buttonsStylePrimaryBrand => 'Primary (brand)';

  @override
  String get buttonsStylePrimaryNeutral => 'Primary (neutral)';

  @override
  String get buttonsStyleSecondaryOutline => 'Secondary outline';

  @override
  String get buttonsStyleSubtle => 'Subtle';

  @override
  String get buttonsStyleTransparent => 'Transparent';

  @override
  String get buttonsLabel => 'Submit';

  @override
  String get buttonsLongText =>
      'Submit the application and continue to the review step';

  @override
  String get buttonsMenuLabel => 'Options';

  @override
  String get buttonsFabLabel => 'New request';

  @override
  String get buttonsShowLabel => 'With label';

  @override
  String get buttonsSingleLine => 'Single line (maxLines: 1)';

  @override
  String get buttonsLoading => 'Loading';

  @override
  String get buttonsAllStyles => 'Show all styles';

  @override
  String get buttonsShare => 'Share';

  @override
  String get chipsBehavior => 'Behavior';

  @override
  String get chipsBehaviorFilter => 'Filter';

  @override
  String get chipsBehaviorAction => 'Action';

  @override
  String get chipsBehaviorRemovable => 'Removable';

  @override
  String get chipsBehaviorStatic => 'Static';

  @override
  String get chipsBehaviorHint =>
      'Filter chips toggle, action chips run an action, removable chips only react to their delete button.';

  @override
  String chipsSelectedCities(String cities) {
    return 'Selected: $cities';
  }

  @override
  String get chipsNoneSelected => 'Nothing selected';

  @override
  String chipsLastPressed(String city) {
    return 'Last tapped: $city';
  }

  @override
  String get linkText => 'Visit the help center';

  @override
  String get linkLongText =>
      'Read the full terms and conditions of the service agreement';

  @override
  String get linkInline => 'Inline';

  @override
  String get linkVisited => 'Visited';

  @override
  String get linkSentenceBefore => 'Not sure what to do next? ';

  @override
  String get linkSentenceAfter => ' for step-by-step guides.';

  @override
  String get linkInSentence => 'Show in a sentence';

  @override
  String get checkboxesLabel => 'Subscribe to the newsletter';

  @override
  String get checkboxesHelper =>
      'We send one email a month with service updates.';

  @override
  String get checkboxesAlert => 'Accept the terms to continue';

  @override
  String get checkboxesIndeterminate => 'Indeterminate';

  @override
  String get checkboxesGroup => 'Group with “select all”';

  @override
  String get checkboxesSelectAll => 'All cities';

  @override
  String get radioLabel => 'Deliver to my national address';

  @override
  String get radioHelper =>
      'Your registered address in the national address service.';

  @override
  String get radioAlert => 'Choose a delivery option';

  @override
  String get radioGroup => 'Group (keyboard navigation)';

  @override
  String get radioGroupTitle => 'Pick-up city';

  @override
  String get switchLabel => 'Enable notifications';

  @override
  String get switchHelper => 'Get a message when your request status changes.';

  @override
  String get switchAlert => 'Notifications are off for this device';

  @override
  String get switchTrailing => 'Switch at the end';

  @override
  String get switchOn => 'On';

  @override
  String get switchOff => 'Off';

  @override
  String get sliderVolume => 'Volume';

  @override
  String get sliderVolumeHelper => 'Applies to all your devices';

  @override
  String get sliderPriceRange => 'Price range';

  @override
  String get sliderPriceHelper => 'Drag either handle';

  @override
  String get sliderRange => 'Range (two handles)';

  @override
  String get sliderDiscrete => 'Steps of 10';

  @override
  String get sliderShowValue => 'Show value';

  @override
  String sliderPercent(String value) {
    return '$value%';
  }

  @override
  String get ratingBrandColors => 'Brand colors';

  @override
  String get ratingFractions => 'Half stars';

  @override
  String get ratingInteractive => 'Interactive';

  @override
  String ratingValue(String value) {
    return '$value out of 5';
  }

  @override
  String get ratingPrompt => 'How was your experience?';

  @override
  String get ratingKeyboardHint =>
      'Arrow keys change the rating when it has focus.';

  @override
  String get numberStyleLighter => 'Lighter';

  @override
  String get numberStyleDarker => 'Darker';

  @override
  String get numberMode => 'Numbers';

  @override
  String get numberModeInteger => 'Whole numbers';

  @override
  String get numberModeDecimal => 'Two decimal places';

  @override
  String get numberBounds => 'Limits (0 to 10)';

  @override
  String get numberButtons => 'Step buttons';

  @override
  String get numberButtonStyle => 'Button style';

  @override
  String get numberButtonSolid => 'Solid';

  @override
  String get numberButtonSubtle => 'Subtle';

  @override
  String get numberQuantity => 'Quantity';

  @override
  String get numberBetween => 'Between 0 and 10';

  @override
  String get numberAny => 'Any number';

  @override
  String get numberInvalid => 'Enter a valid quantity';

  @override
  String numberValue(String value) {
    return 'Value: $value';
  }

  @override
  String get numberEmpty => 'empty';

  @override
  String get numberKeyboardHint =>
      'Arrow up and down change the value; hold a button to repeat.';

  @override
  String get numberFormSection => 'In a form';

  @override
  String get numberGuests => 'Guests';

  @override
  String get numberGuestsHelper => 'From 1 to 8 guests';

  @override
  String get numberGuestsRequired => 'Enter the number of guests';

  @override
  String get numberSubmit => 'Submit';

  @override
  String numberSubmitted(String count) {
    return 'Submitted: $count guests';
  }

  @override
  String get inputStyleDefault => 'Default';

  @override
  String get inputStyleLighter => 'Lighter';

  @override
  String get inputStyleDarker => 'Darker';

  @override
  String get inputSectionState => 'State';

  @override
  String get inputSectionLabel => 'Label';

  @override
  String get inputSectionContent => 'Content';

  @override
  String get inputSectionAffixes => 'Prefix and suffix';

  @override
  String get inputReadOnly => 'Read only';

  @override
  String get inputShowLabel => 'Show label';

  @override
  String get inputLargeLabel => 'Large label';

  @override
  String get inputSemiBoldLabel => 'Semi-bold label';

  @override
  String get inputShowPlaceholder => 'Show placeholder';

  @override
  String get inputShowHelper => 'Show helper text';

  @override
  String get inputShowError => 'Show error';

  @override
  String get textInputExample => 'Example';

  @override
  String get textInputExamplePlayground => 'Playground';

  @override
  String get textInputExampleKeyboard => 'Keyboard and selection';

  @override
  String get textInputExampleValidation => 'Validation';

  @override
  String get textInputMultiline => 'Multiple lines';

  @override
  String get textInputLabel => 'Full name';

  @override
  String get textInputHint => 'e.g. Mohammed';

  @override
  String get textInputHelper => 'As written on your national ID';

  @override
  String get textInputError => 'Enter your full name';

  @override
  String get textInputPrefix => 'Prefix';

  @override
  String get textInputSuffix => 'Suffix';

  @override
  String get textInputPrefixIcon => 'Prefix icon';

  @override
  String get textInputSuffixIcon => 'Suffix icon';

  @override
  String get textInputAffixText => 'Text';

  @override
  String get textInputAffixDropdown => 'Dropdown';

  @override
  String get textInputAffixTextSubtle => 'Subtle text';

  @override
  String get textInputAffixDropdownSubtle => 'Subtle dropdown';

  @override
  String get textInputPrefixText => 'Mr.';

  @override
  String get textInputSuffixText => 'Family';

  @override
  String get textInputTitleChoose => 'Title';

  @override
  String get textInputTitleMr => 'Mr.';

  @override
  String get textInputTitleMrs => 'Mrs.';

  @override
  String get textInputTitleDr => 'Dr.';

  @override
  String get textInputTitleEng => 'Eng.';

  @override
  String get textInputRelation => 'Relation';

  @override
  String get textInputRelationSelf => 'Self';

  @override
  String get textInputRelationParent => 'Parent';

  @override
  String get textInputRelationChild => 'Child';

  @override
  String get textInputRelationSpouse => 'Spouse';

  @override
  String get textInputDirectionNote =>
      'The Arabic name is always typed right to left and the email left to right, whatever the app language.';

  @override
  String get textInputEmailHint => 'name@example.com';

  @override
  String get textInputValidationNote =>
      'Type an ID, then tap Validate. The error has a custom “Learn more” link.';

  @override
  String get dropdownLabel => 'City';

  @override
  String get dropdownHint => 'Select a city';

  @override
  String get dropdownHelper => 'Where you live now';

  @override
  String get dropdownError => 'Select at least one city';

  @override
  String get dropdownLongHint => 'Select an option';

  @override
  String get dropdownLongLabel => 'Option';

  @override
  String dropdownOption(int number) {
    return 'Option $number';
  }

  @override
  String get dropdownItems => 'Items';

  @override
  String get dropdownItemsCities => 'Cities';

  @override
  String get dropdownItemsLong => '10,000 options';

  @override
  String get dropdownMultiselect => 'Multiple selection';

  @override
  String get dropdownClearButton => 'Clear button';

  @override
  String get dropdownSearch => 'Search';

  @override
  String get datePickerMode => 'Picker';

  @override
  String get datePickerModeCalendar => 'Calendar';

  @override
  String get datePickerModeYear => 'Year';

  @override
  String get datePickerModeWheel => 'Date wheel';

  @override
  String get datePickerModeTimer => 'Timer';

  @override
  String get datePickerModeDialog => 'Date dialog';

  @override
  String get datePickerModeRangeDialog => 'Range dialog';

  @override
  String get datePickerModeField => 'Date field';

  @override
  String get datePickerFieldLabel => 'Appointment date';

  @override
  String get datePickerFieldHelper => 'Tap the field to open the date picker';

  @override
  String get datePickerFieldRequired => 'Select a date';

  @override
  String get datePickerFieldSubmit => 'Submit';

  @override
  String get datePickerHijri => 'Hijri calendar';

  @override
  String get datePickerWheelMode => 'Wheel mode';

  @override
  String get datePickerWheelTime => 'Time';

  @override
  String get datePickerWheelDate => 'Date';

  @override
  String get datePickerWheelDateAndTime => 'Date and time';

  @override
  String get datePickerWheelMonthYear => 'Month and year';

  @override
  String get datePickerTimerMode => 'Timer mode';

  @override
  String get datePickerTimerHm => 'Hours and minutes';

  @override
  String get datePickerTimerMs => 'Minutes and seconds';

  @override
  String get datePickerTimerHms => 'Hours, minutes and seconds';

  @override
  String get datePickerEntryMode => 'Entry mode';

  @override
  String get datePickerEntryCalendar => 'Calendar';

  @override
  String get datePickerEntryInput => 'Typing';

  @override
  String get datePickerEntryCalendarOnly => 'Calendar only';

  @override
  String get datePickerEntryInputOnly => 'Typing only';

  @override
  String datePickerSelected(String date) {
    return 'Selected: $date';
  }

  @override
  String datePickerGregorianValue(String date) {
    return 'Gregorian: $date';
  }

  @override
  String datePickerHijriValue(String date) {
    return 'Hijri: $date';
  }

  @override
  String datePickerDuration(String duration) {
    return 'Duration: $duration';
  }

  @override
  String get datePickerNoRange => 'No range selected';

  @override
  String datePickerRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get datePickerOpenGregorian => 'Gregorian';

  @override
  String get datePickerOpenHijri => 'Hijri';

  @override
  String get fileUploadType => 'Files';

  @override
  String get fileUploadSingle => 'Single file';

  @override
  String get fileUploadMultiple => 'Multiple files';

  @override
  String get fileUploadStatus => 'Sample file status';

  @override
  String get fileUploadStatusSuccess => 'Uploaded';

  @override
  String get fileUploadStatusUploading => 'Uploading';

  @override
  String get fileUploadStatusError => 'Failed';

  @override
  String get fileUploadShowProgress => 'Show upload progress';

  @override
  String get fileUploadHasFile => 'Sample file';

  @override
  String get fileUploadSimulate => 'Simulate an upload';

  @override
  String get fileUploadSimulateHint =>
      'Adds a file and advances its progress. Every third upload fails. The X cancels a running upload.';

  @override
  String get fileUploadLabel => 'Supporting documents';

  @override
  String get fileUploadHelper => 'Up to 2 MB each, in JPG, PNG or PDF format.';

  @override
  String get fileUploadSampleName => 'national-id.png';

  @override
  String fileUploadDocumentName(int number) {
    return 'document-$number.pdf';
  }

  @override
  String get fileUploadSampleError => 'The file is larger than 2 MB.';

  @override
  String get fileUploadConnectionError =>
      'The connection was lost. Upload the file again.';

  @override
  String get filtrationPlacement => 'Placement';

  @override
  String get filtrationPlacementStart => 'Start';

  @override
  String get filtrationPlacementCenter => 'Center';

  @override
  String get filtrationPlacementEnd => 'End';

  @override
  String get filtrationPresentation => 'Panel';

  @override
  String get filtrationPresentationAutomatic => 'Automatic';

  @override
  String get filtrationPresentationSheet => 'Bottom sheet';

  @override
  String get filtrationPresentationAnchored => 'Next to the button';

  @override
  String get filtrationSearchField => 'Search field';

  @override
  String get filtrationCollapse => 'Collapse long lists';

  @override
  String get filtrationInlinePanel => 'Panel in the page';

  @override
  String get filtrationInlinePanelHint =>
      'Shows the panel in the layout, as a side column would be on a tablet.';

  @override
  String get filtrationTitle => 'Filters';

  @override
  String filtrationApply(int count) {
    return 'Show results ($count)';
  }

  @override
  String get filtrationClear => 'Clear all';

  @override
  String get filtrationCity => 'City';

  @override
  String filtrationSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      one: '1 selected',
      zero: 'None selected',
    );
    return '$_temp0';
  }

  @override
  String get filtrationSearchHint => 'Search cities';

  @override
  String get filtrationSort => 'Sort by';

  @override
  String get filtrationSortNewest => 'Newest';

  @override
  String get filtrationSortOldest => 'Oldest';

  @override
  String get filtrationSortMostViewed => 'Most viewed';

  @override
  String get filtrationStatus => 'Request status';

  @override
  String get filtrationStatusOpen => 'Open';

  @override
  String get filtrationStatusInReview => 'In review';

  @override
  String get filtrationStatusClosed => 'Closed';

  @override
  String get filtrationTopics => 'Topics';

  @override
  String get filtrationTopicHealth => 'Health';

  @override
  String get filtrationTopicEducation => 'Education';

  @override
  String get filtrationTopicTransport => 'Transport';

  @override
  String get filtrationTopicHousing => 'Housing';

  @override
  String get filtrationScore => 'Satisfaction score';

  @override
  String filtrationScoreChip(int start, int end) {
    return 'Score $start–$end';
  }

  @override
  String get filtrationPrice => 'Fee';

  @override
  String get filtrationPriceMin => 'Minimum';

  @override
  String get filtrationPriceMax => 'Maximum';

  @override
  String get filtrationDate => 'Date';

  @override
  String get filtrationRating => 'Rating';

  @override
  String get filtrationRatingHighest => 'Highest rated';

  @override
  String get filtrationRatingLowest => 'Lowest rated';

  @override
  String get filtrationStars => 'Minimum stars';

  @override
  String filtrationStarsChip(int count) {
    return '$count+ stars';
  }

  @override
  String filtrationRemove(String filter) {
    return 'Remove $filter';
  }

  @override
  String get serviceStepPersonalTitle => 'Personal details';

  @override
  String get serviceStepPersonalDescription => 'Your name and ID number';

  @override
  String get serviceStepAddressTitle => 'Address';

  @override
  String get serviceStepAddressDescription => 'Where we deliver the card';

  @override
  String get serviceStepDocumentsTitle => 'Documents';

  @override
  String get serviceStepDocumentsDescription => 'Upload the attachments';

  @override
  String get serviceStepPaymentTitle => 'Payment';

  @override
  String get serviceStepPaymentDescription => 'Pay the service fee';

  @override
  String get serviceStepReviewTitle => 'Review';

  @override
  String get serviceStepReviewDescription => 'Check and submit';

  @override
  String get serviceStepDoneTitle => 'Confirmation';

  @override
  String get serviceStepDoneDescription => 'Get your request number';

  @override
  String get stepBack => 'Back';

  @override
  String get stepNext => 'Next';

  @override
  String get propSteps => 'Steps';

  @override
  String get propInteractive => 'Interactive';

  @override
  String get demoScreenTitle => 'My services';

  @override
  String get demoScreenSubtitle => 'Updated today';

  @override
  String get demoScreenBody => 'Page content';

  @override
  String get demoBack => 'Back';

  @override
  String get demoSearch => 'Search';

  @override
  String get demoNotifications => 'Notifications';

  @override
  String get demoHome => 'Home';

  @override
  String get demoServices => 'Services';

  @override
  String get demoPayments => 'Payments';

  @override
  String get demoMessages => 'Messages';

  @override
  String get demoHelp => 'Help';

  @override
  String get demoMore => 'More';

  @override
  String get appBarTypeMain => 'Main';

  @override
  String get appBarShowLeading => 'Back button';

  @override
  String get appBarImplyLeading => 'Imply leading button';

  @override
  String get appBarImplyLeadingHint =>
      'Shows the drawer button when there is no back button and the screen has a drawer.';

  @override
  String get appBarStartDrawer => 'Drawer';

  @override
  String get appBarSubtitle => 'Subtitle';

  @override
  String get appBarActionsCount => 'Actions';

  @override
  String get appBarTabBar => 'Tab bar';

  @override
  String get appBarEndDrawer => 'End drawer';

  @override
  String get appBarImplyActions => 'Imply actions button';

  @override
  String get appBarImplyActionsHint =>
      'With an end drawer and no actions, the app bar adds a button that opens it. In Arabic it appears on the left.';

  @override
  String get appBarBodyHint =>
      'The app bar above is live: change it from the properties.';

  @override
  String get appBarTabAll => 'All';

  @override
  String get appBarTabActive => 'Active';

  @override
  String get appBarTabClosed => 'Closed';

  @override
  String get drawerShowHeader => 'Header';

  @override
  String get drawerShowIcons => 'Icons';

  @override
  String get drawerOverlay => 'Overlay';

  @override
  String get drawerOpen => 'Open drawer';

  @override
  String get drawerVerified => 'Verified';

  @override
  String get drawerAccount => 'Account and help';

  @override
  String get drawerPassports => 'Passports';

  @override
  String get drawerLicences => 'Driving licenses';

  @override
  String get drawerVehicles => 'Vehicles';

  @override
  String get drawerBodyHint =>
      'Open the drawer from the menu button or the button below.';

  @override
  String get navBarBadge => 'Badge';

  @override
  String get navBarDisableItem => 'Disable “Payments”';

  @override
  String get navBarItemCount => 'Items';

  @override
  String navBarSelected(Object page) {
    return 'You are on “$page”';
  }

  @override
  String get tabsOverview => 'Overview';

  @override
  String get tabsServices => 'Services';

  @override
  String get tabsRequests => 'Requests';

  @override
  String get tabsPayments => 'Payments';

  @override
  String get tabsSupport => 'Support';

  @override
  String get tabsShowIcons => 'Icons';

  @override
  String get tabsShowDivider => 'Bottom divider';

  @override
  String get tabsDisableOne => 'Disable “Requests”';

  @override
  String tabsContent(Object tab) {
    return 'Content of “$tab”';
  }

  @override
  String get menuOpen => 'Open menu';

  @override
  String get menuTrigger => 'Trigger';

  @override
  String get menuTriggerIcon => 'Icon button';

  @override
  String get menuTriggerButton => 'Button with label';

  @override
  String get menuLeadingIcons => 'Leading icons';

  @override
  String get menuGroupFile => 'File';

  @override
  String get menuGroupNotify => 'Notify me by';

  @override
  String get menuGroupStatus => 'Request status';

  @override
  String get menuEdit => 'Rename';

  @override
  String get menuDownload => 'Download';

  @override
  String get menuArchived => 'Archive (unavailable)';

  @override
  String get menuEmail => 'Email';

  @override
  String get menuSms => 'Text message';

  @override
  String get menuApp => 'App notification';

  @override
  String get menuStatusDraft => 'Draft';

  @override
  String get menuStatusReview => 'Under review';

  @override
  String get menuStatusApproved => 'Approved';

  @override
  String get menuStatusAction => 'Action needed';

  @override
  String get menuStatusRejected => 'Rejected';

  @override
  String get menuStatusLabel => 'Status';

  @override
  String get menuHint =>
      'Keyboard: arrow keys move between items, Enter selects, Esc closes.';

  @override
  String get paginationTotal => 'Pages';

  @override
  String paginationStatus(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get stepperStyleCircle => 'Circle';

  @override
  String get stepperStyleDot => 'Dot';

  @override
  String get stepperShowTitle => 'Titles';

  @override
  String get stepperShowDescription => 'Descriptions';

  @override
  String get stepperAnimations => 'Animations';

  @override
  String get stepperCompletedSteps => 'Completed steps can be selected';

  @override
  String get stepperUpcomingSteps => 'Upcoming steps can be selected';

  @override
  String radialStepperSizeOption(Object size, int diameter) {
    return '$size (${diameter}px)';
  }

  @override
  String get radialStepperShowCount => 'Step count';

  @override
  String get radialStepperPrevious => 'Previous step';

  @override
  String get radialStepperNext => 'Next step';

  @override
  String radialStepperPreviousLabel(Object step) {
    return 'Previous: $step';
  }

  @override
  String radialStepperNextLabel(Object step) {
    return 'Next: $step';
  }

  @override
  String get carouselStyleDots => 'Dots';

  @override
  String get carouselStyleArrows => 'Arrows';

  @override
  String get carouselStyleDotsOnly => 'Dots only';

  @override
  String get carouselArrowStyle => 'Arrow style';

  @override
  String get carouselArrowPrimary => 'Primary';

  @override
  String get carouselArrowSubtle => 'Subtle';

  @override
  String get carouselArrowSize => 'Arrow size';

  @override
  String get carouselDotSize => 'Dot size';

  @override
  String get carouselAutoPlay => 'Auto-play';

  @override
  String get carouselLoop => 'Loop';

  @override
  String get carouselSlideServices => 'Digital services';

  @override
  String get carouselSlideServicesBody =>
      'Over 6,000 government services online';

  @override
  String get carouselSlideData => 'Open data';

  @override
  String get carouselSlideDataBody =>
      'Datasets published by government entities';

  @override
  String get carouselSlidePlatforms => 'Government platforms';

  @override
  String get carouselSlidePlatformsBody => 'One account for every platform';

  @override
  String get carouselSlideAccess => 'Accessibility';

  @override
  String get carouselSlideAccessBody => 'Services everyone can use';

  @override
  String get accordionsIconPosition => 'Icon position';

  @override
  String get accordionsIconStart => 'Start';

  @override
  String get accordionsIconEnd => 'End';

  @override
  String get accordionsFlush => 'Flush padding';

  @override
  String get accordionsFlushEnd => 'Flush end padding';

  @override
  String get accordionsDisableLast => 'Disable the last item';

  @override
  String get accordionsQ1 => 'How do I renew my national ID?';

  @override
  String get accordionsA1 =>
      'Sign in to the government services portal, choose “Renew national ID”, confirm your details and pay the fee. The new card is delivered to your national address.';

  @override
  String get accordionsQ2 => 'How long does a request take?';

  @override
  String get accordionsA2 =>
      'Most requests are processed within three working days. You can follow the status of your request from your dashboard at any time.';

  @override
  String get accordionsQ3 => 'Which documents do I need?';

  @override
  String get accordionsA3 =>
      'A valid ID, a recent personal photo with a white background and, for some services, a proof of address.';

  @override
  String get accordionsQ4 => 'Can someone apply on my behalf?';

  @override
  String get accordionsA4 =>
      'Yes, with a valid electronic power of attorney registered in the system.';

  @override
  String get accordionsQ5 => 'Who do I contact for help?';

  @override
  String get accordionsA5 =>
      'Call the unified number 199099 or chat with us from the help center.';

  @override
  String get avatarsTypeInitials => 'Initials';

  @override
  String get avatarsTypeIcon => 'Icon';

  @override
  String get avatarsTypeImage => 'Image';

  @override
  String get avatarsSizeTiny => 'Tiny';

  @override
  String get avatarsSizeHuge => 'Huge';

  @override
  String get avatarsSquare => 'Square';

  @override
  String get avatarsGroup => 'Group';

  @override
  String get avatarsStacked => 'Stacked';

  @override
  String get avatarsGroupInitials => 'SQ,AM,NH,FK,RA,MO';

  @override
  String get badgeDot => 'Dot';

  @override
  String get badgeNotifications => 'Notifications';

  @override
  String get badgeMessages => 'Messages';

  @override
  String get badgeAlone => 'Alone';

  @override
  String get contentSwitchersScrollable => 'Scrollable';

  @override
  String get contentSwitchersDay => 'Day';

  @override
  String get contentSwitchersWeek => 'Week';

  @override
  String get contentSwitchersMonth => 'Month';

  @override
  String get contentSwitchersYear => 'Year';

  @override
  String contentSwitchersShowing(Object item) {
    return 'Showing: $item';
  }

  @override
  String get cardsTypeDefault => 'Default';

  @override
  String get cardsTypeExpandable => 'Expandable';

  @override
  String get cardsTypeSelectable => 'Selectable';

  @override
  String get cardsTypeSingleChoice => 'Single choice';

  @override
  String get cardsLicenceCommercial => 'Commercial license';

  @override
  String get cardsLicenceProfessional => 'Professional license';

  @override
  String get cardsLicenceIndustrial =>
      'Industrial license for factories and workshops';

  @override
  String get cardsEffect => 'Effect';

  @override
  String get cardsEffectShadow => 'Shadow';

  @override
  String get cardsEffectStroke => 'Stroke';

  @override
  String get cardsEffectNone => 'None';

  @override
  String get cardsShowImage => 'Image';

  @override
  String get cardsShowIcon => 'Icon';

  @override
  String get cardsShowTitle => 'Title';

  @override
  String get cardsShowDescription => 'Description';

  @override
  String get cardsShowCustomContent => 'Custom content';

  @override
  String get cardsPrimaryAction => 'Primary action';

  @override
  String get cardsSecondaryAction => 'Secondary action';

  @override
  String get cardsContentSection => 'Content';

  @override
  String get cardsExpanded => 'Expanded';

  @override
  String get cardsTitle => 'Commercial registration';

  @override
  String get cardsDescription =>
      'Issue or renew a commercial registration online in minutes.';

  @override
  String get cardsTagPopular => 'Popular';

  @override
  String get cardsTagOnline => 'Online';

  @override
  String get cardsTagFree => 'Free';

  @override
  String cardsReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return '$_temp0';
  }

  @override
  String get cardsApply => 'Apply now';

  @override
  String get cardsDetails => 'Details';

  @override
  String get listTypeTile => 'List tile';

  @override
  String get listTypeSwitch => 'Switch';

  @override
  String get listTypeRadio => 'Radio';

  @override
  String get listTypeCheckbox => 'Checkbox';

  @override
  String get listTypeGroup => 'Group in a card';

  @override
  String get listTypeLongGroup => 'Long list in a card';

  @override
  String get listGroupTitle => 'Preferences';

  @override
  String get listShowDescription => 'Description';

  @override
  String get listChecked => 'Checked';

  @override
  String get listIndeterminate => 'Indeterminate';

  @override
  String get listTileTitle => 'Account settings';

  @override
  String get listTileSubtitle => 'Name, email and password';

  @override
  String get listSwitchTitle => 'Email notifications';

  @override
  String get listSwitchSubtitle => 'Get updates about your requests';

  @override
  String get listCheckboxTitle => 'I agree to the terms of use';

  @override
  String get listCheckboxSubtitle => 'Read the terms before you continue';

  @override
  String get listRadioSubtitle => 'Main branch';

  @override
  String get tagsTypeTag => 'Tag';

  @override
  String get tagsTypeIcon => 'Icon only';

  @override
  String get tagsTypeStatus => 'Status';

  @override
  String get tagsStatus => 'Status';

  @override
  String get tagsOutline => 'Outline';

  @override
  String get tagsStyleInverted => 'Inverted';

  @override
  String get tagsStyleSubtle => 'Subtle';

  @override
  String get tagsStyleGhost => 'Ghost';

  @override
  String get tagsLabel => 'New';

  @override
  String get tagsStatusDraft => 'Draft';

  @override
  String get tagsStatusApproved => 'Approved';

  @override
  String get tagsStatusRejected => 'Rejected';

  @override
  String get tagsStatusPending => 'Pending';

  @override
  String get tagsStatusInReview => 'In review';

  @override
  String get tagsFavorite => 'Favorite';

  @override
  String get tooltipShow => 'Show the tooltip';

  @override
  String get tooltipShowIcon => 'Icon';

  @override
  String get tooltipShowTitle => 'Title';

  @override
  String get tooltipShowBeak => 'Pointer arrow';

  @override
  String get tooltipInverted => 'Inverted (dark)';

  @override
  String get tooltipWide => 'Wide bubble (up to 320px)';

  @override
  String get tooltipPlacement => 'Placement';

  @override
  String get tooltipPlacementAuto => 'Preferred position';

  @override
  String get tooltipPlacementBeside => 'Beside the target';

  @override
  String get tooltipPreferredPosition => 'Preferred position';

  @override
  String get tooltipPositionTop => 'Top';

  @override
  String get tooltipPositionBottom => 'Bottom';

  @override
  String get tooltipPositionLeft => 'Left';

  @override
  String get tooltipPositionRight => 'Right';

  @override
  String get tooltipTitle => 'Need help?';

  @override
  String get tooltipBody =>
      'Tooltips are up to 240px wide; longer text wraps onto more lines.';

  @override
  String get tooltipHint => 'Tap an icon to show its tooltip.';

  @override
  String get alertPropDismissible => 'Dismissible';

  @override
  String get alertPropLongMessage => 'Long message';

  @override
  String get alertPropLink => 'Link';

  @override
  String get alertPropButton => 'Button';

  @override
  String get alertPropColoredBackground => 'Colored background';

  @override
  String get alertDismissed => 'The message was closed.';

  @override
  String get alertShowAgain => 'Show again';

  @override
  String get alertActionDetails => 'View details';

  @override
  String get alertActionLater => 'Remind me later';

  @override
  String get alertNeutralTitle => 'Your request is under review';

  @override
  String get alertNeutralHelper =>
      'We’ll let you know as soon as a decision is made.';

  @override
  String get alertInfoTitle => 'You can now track your request online';

  @override
  String get alertInfoHelper =>
      'Open “My requests” to see each step and its expected date.';

  @override
  String get alertSuccessTitle => 'Your request was submitted';

  @override
  String get alertSuccessHelper =>
      'Your request number is 4521. Keep it to follow up on your request.';

  @override
  String get alertWarningTitle => 'Your national ID expires in 30 days';

  @override
  String get alertWarningHelper =>
      'Renew it before it expires to keep using government services.';

  @override
  String get alertErrorTitle => 'We couldn’t verify your identity';

  @override
  String get alertErrorHelper => 'Check the details you entered and try again.';

  @override
  String get bannersLeadText => 'Important:';

  @override
  String get bannersMessage =>
      'Online services will be unavailable on Friday from 1 to 3 AM for scheduled maintenance.';

  @override
  String get bannersMessageMore =>
      'Save your work before then. Requests submitted during the maintenance will be processed once the services are back.';

  @override
  String get bannersButton => 'View schedule';

  @override
  String get bannersPropLeadText => 'Lead text';

  @override
  String get bannersLayoutHint =>
      'Below 600px of screen width, the banner stacks its actions under the message.';

  @override
  String get bannersShow => 'Show over the screen';

  @override
  String get bannersPropCountdown => 'Countdown line';

  @override
  String get toastPropLayout => 'Layout';

  @override
  String get toastLayoutAuto => 'Auto (by screen width)';

  @override
  String get toastLayoutDesktop => 'Desktop';

  @override
  String get toastLayoutMobile => 'Mobile';

  @override
  String get toastShow => 'Show toast';

  @override
  String get toastPropPosition => 'Position';

  @override
  String get toastPositionAuto => 'Auto (by screen width)';

  @override
  String get toastPositionTopStart => 'Top start';

  @override
  String get toastPositionTopCenter => 'Top center';

  @override
  String get toastPositionTopEnd => 'Top end';

  @override
  String get toastPositionBottomStart => 'Bottom start';

  @override
  String get toastPositionBottomCenter => 'Bottom center';

  @override
  String get toastPositionBottomEnd => 'Bottom end';

  @override
  String get toastPropPersistent => 'Keep until closed';

  @override
  String get modalsOpenSheet => 'Open bottom sheet';

  @override
  String get modalsSheetTitle => 'Confirm your appointment';

  @override
  String get modalsSheetBody =>
      'Your appointment at the Riyadh service center is on Sunday at 10:00 AM. Bring your national ID and arrive 10 minutes early.';

  @override
  String modalsSectionTitle(int number) {
    return 'Section $number';
  }

  @override
  String get modalsSectionBody =>
      'Appointments can be changed up to 24 hours in advance. Missed appointments are canceled automatically, and a new one can be booked from the app.';

  @override
  String get modalsConfirm => 'Confirm';

  @override
  String get modalsReschedule => 'Reschedule';

  @override
  String get modalsBack => 'Back';

  @override
  String get modalsHelp => 'Help';

  @override
  String get modalsSectionSheet => 'Bottom sheet';

  @override
  String get modalsSectionDialog => 'Dialog';

  @override
  String get modalsPropDismissible =>
      'Close by tapping outside or dragging down';

  @override
  String get modalsPropSnap => 'Snap to content height';

  @override
  String get modalsPropPinActions => 'Pin actions';

  @override
  String get modalsPropPinActionsHint =>
      'Keeps the buttons visible while the content scrolls';

  @override
  String get modalsPropLongContent => 'Long content';

  @override
  String get modalsPropStackActions => 'Stack actions';

  @override
  String get modalsPropHeaderLeading => 'Header start action';

  @override
  String get modalsPropHeaderTrailing => 'Header end action';

  @override
  String get modalsPropDialogMaxWidth => 'Limit width to 400px';

  @override
  String loadingSizeWithPx(Object size, int px) {
    return '$size (${px}px)';
  }

  @override
  String get loadingSizeTiny => 'Tiny';

  @override
  String get loadingSizeHuge => 'Huge';

  @override
  String get loadingLabel => 'Loading…';

  @override
  String get progressLabel => 'Uploading documents';

  @override
  String get progressHelperNone =>
      'Keep this page open until the upload finishes.';

  @override
  String get progressHelperSuccess => 'All documents were uploaded.';

  @override
  String get progressHelperError =>
      'The upload failed. Check your connection and try again.';

  @override
  String get progressPropStatus => 'Status';

  @override
  String get progressStatusNone => 'In progress';

  @override
  String get progressStatusSuccess => 'Complete';

  @override
  String get progressStatusError => 'Failed';

  @override
  String get progressPropIndeterminate => 'Indeterminate';

  @override
  String get progressPropPercentage => 'Percentage (large size)';

  @override
  String progressPercent(int percent) {
    return '$percent%';
  }

  @override
  String get progressSimulate => 'Simulate upload';

  @override
  String get circularCaption => 'Active users';

  @override
  String get circularPropPercentage => 'Percentage';

  @override
  String get circularPropCaption => 'Caption (120px and larger)';

  @override
  String get skeletonExampleImageButtonText => 'Image, button and text';

  @override
  String get skeletonExampleIconList => 'Icon and list';

  @override
  String get skeletonExampleImageContentButton => 'Image, content and button';

  @override
  String get skeletonExampleChartContent => 'Chart and content';

  @override
  String get skeletonExampleProfile => 'Image, profile, content and button';

  @override
  String get skeletonExampleShapes => 'All shapes';

  @override
  String get skeletonPropExample => 'Example';

  @override
  String get skeletonAnimationBackAndForth => 'Back and forth';

  @override
  String get skeletonAnimationSweep => 'Sweep';

  @override
  String get skeletonPropAnimated => 'Animate';

  @override
  String get skeletonPropLoaded => 'Show loaded content';

  @override
  String get skeletonLoadedTitle => 'Riyadh Season';

  @override
  String get skeletonLoadedBody =>
      'Events, concerts and family activities across the city, every evening until March.';

  @override
  String get colorsView => 'Show';

  @override
  String get colorsViewTokens => 'Theme tokens';

  @override
  String get colorsViewPalettes => 'Base palettes';

  @override
  String get colorsGroup => 'Token group';

  @override
  String get colorsTokensHint =>
      'Values of the current theme. Switch to dark mode from the app bar to compare.';

  @override
  String get colorsPalettesHint =>
      'SDGAColors swatches. They are the same in light and dark mode.';

  @override
  String get colorsPalettePrimary => 'Primary (green)';

  @override
  String get colorsPaletteGold => 'Secondary (gold)';

  @override
  String get colorsPaletteLavender => 'Tertiary (lavender)';

  @override
  String get colorsPaletteNeutral => 'Neutral';

  @override
  String get colorsPaletteRed => 'Red (error)';

  @override
  String get colorsPaletteBlue => 'Blue (info)';

  @override
  String get colorsPaletteGreen => 'Green (success)';

  @override
  String get colorsPaletteYellow => 'Yellow (warning)';

  @override
  String get typographyCategory => 'Category';

  @override
  String get typographyDisplay => 'Display';

  @override
  String get typographyText => 'Text';

  @override
  String get typographyWeight => 'Weight';

  @override
  String get typographyAll => 'All';

  @override
  String get typographyRegular => 'Regular';

  @override
  String get typographyMedium => 'Medium';

  @override
  String get typographySemiBold => 'Semibold';

  @override
  String get typographyBold => 'Bold';

  @override
  String get typographySample => 'Sample';

  @override
  String get typographySampleShort => 'Short';

  @override
  String get typographySampleParagraph => 'Paragraph';

  @override
  String get typographySampleTextShort => 'Digital government services';

  @override
  String get typographySampleTextParagraph =>
      'Government services are now available online around the clock, so you can apply, pay and follow up on your requests from anywhere.';

  @override
  String typographyMetrics(String size, String height) {
    return '${size}px / ${height}px line height';
  }

  @override
  String get shadowsHint =>
      'Each card uses one SDGAShadows level as its box shadow.';

  @override
  String get shadowsSurface => 'Surface';

  @override
  String get shadowsSurfaceWhite => 'White';

  @override
  String get shadowsSurfaceBody => 'Page background';

  @override
  String get shadowsRadius => 'Corner radius';

  @override
  String get iconsStyle => 'Style';

  @override
  String get iconsStroke => 'Stroke';

  @override
  String get iconsSolid => 'Solid';

  @override
  String get iconsColor => 'Color';

  @override
  String get iconsColorDefault => 'Default';

  @override
  String get iconsSearchLabel => 'Filter icons';

  @override
  String get iconsSearchHint => 'Icon name, e.g. home';

  @override
  String get iconsShowNames => 'Show names';

  @override
  String iconsHint(int count) {
    return 'A selection of $count of the 4,400+ icons in each style of sdga_icons. Names are the Dart constants.';
  }

  @override
  String get iconsNoResults => 'No icon matches this name.';

  @override
  String get groupPatterns => 'Screen patterns';

  @override
  String get patternOpenFullScreen => 'Open full screen';

  @override
  String get patternServiceBuildingPermit => 'Building permit';

  @override
  String get patternServiceShopLicence => 'Shop license';

  @override
  String get patternServiceEventPermit => 'Event permit';

  @override
  String get patternServiceIssueReport => 'Report an issue';

  @override
  String get patternServiceBuildingPermitDescription =>
      'Apply for a permit to build a new home or extend an existing one.';

  @override
  String get patternServiceShopLicenceDescription =>
      'Issue or renew the license of a shop or commercial activity.';

  @override
  String get patternServiceEventPermitDescription =>
      'Get a permit to hold a public or private event.';

  @override
  String get patternServiceIssueReportDescription =>
      'Report damaged roads, lighting or public facilities in your area.';

  @override
  String get patternFeeFree => 'Free';

  @override
  String get patternStatusInReview => 'In review';

  @override
  String get patternStatusActionRequired => 'Action required';

  @override
  String get patternStatusCompleted => 'Completed';

  @override
  String get patternStatusRejected => 'Rejected';

  @override
  String get patternStatusCancelled => 'Canceled';

  @override
  String get patternCityRiyadh => 'Riyadh';

  @override
  String get patternCityJeddah => 'Jeddah';

  @override
  String get patternCityMakkah => 'Makkah';

  @override
  String get patternCityDammam => 'Dammam';

  @override
  String patternSubmittedOn(Object date) {
    return 'Submitted on $date';
  }

  @override
  String patternOpensOutsideApp(Object label) {
    return '$label, opens outside the app';
  }

  @override
  String get patternPropState => 'State';

  @override
  String get patternSignInTitle => 'Sign in';

  @override
  String get patternSignInHeading => 'Sign in to your account';

  @override
  String get patternSignInIntro => 'Use your national ID number and password.';

  @override
  String get patternSignInErrorTitle =>
      'Incorrect national ID number or password';

  @override
  String get patternSignInErrorMessage =>
      'Check them and try again. After 5 failed attempts the account is locked for 15 minutes.';

  @override
  String get patternNationalIdLabel => 'National ID number';

  @override
  String get patternNationalIdHint => '10 digits, starting with 1 or 2';

  @override
  String get patternNationalIdRequired =>
      'Please enter your national ID number';

  @override
  String get patternNationalIdInvalid =>
      'The national ID number must be 10 digits starting with 1 or 2';

  @override
  String get patternPasswordLabel => 'Password';

  @override
  String get patternPasswordShow => 'Show password';

  @override
  String get patternPasswordHide => 'Hide password';

  @override
  String get patternPasswordRequired => 'Please enter your password';

  @override
  String get patternRememberMe => 'Remember me';

  @override
  String get patternForgotPassword => 'Forgot your password?';

  @override
  String get patternSignInButton => 'Sign in';

  @override
  String get patternCreateAccount => 'Create an account';

  @override
  String get patternPrivacyPolicy => 'Privacy policy';

  @override
  String get patternCodeHeading => 'Enter the verification code';

  @override
  String patternCodeIntro(Object digits) {
    return 'We sent a 6-digit code to the mobile number ending in $digits.';
  }

  @override
  String get patternCodeLabel => 'Verification code';

  @override
  String get patternCodeHint => '6 digits';

  @override
  String get patternCodeRequired =>
      'Please enter the 6-digit verification code';

  @override
  String get patternCodeResent => 'A new code was sent';

  @override
  String get patternCodeVerify => 'Verify';

  @override
  String get patternCodeChangeAccount => 'Use another account';

  @override
  String get patternPropStep => 'Step';

  @override
  String get patternPropServerError => 'Server error';

  @override
  String get patternPropServerErrorHint => 'The first sign-in attempt fails';

  @override
  String get patternStepCredentials => 'Credentials';

  @override
  String get patternStepVerification => 'Verification code';

  @override
  String get patternTabHome => 'Home';

  @override
  String get patternTabRequests => 'Requests';

  @override
  String get patternTabAccount => 'Account';

  @override
  String get patternNotifications => 'Notifications';

  @override
  String patternNotificationsNew(int count) {
    return 'Notifications, $count new';
  }

  @override
  String get patternNotification1Title =>
      'Your building permit request needs an updated document';

  @override
  String get patternNotification1Time => '3 days ago';

  @override
  String get patternNotification2Title => 'Your shop license was issued';

  @override
  String get patternNotification2Time => '1 month ago';

  @override
  String patternWelcome(Object name) {
    return 'Welcome, $name';
  }

  @override
  String get patternUserFirstName => 'Mohammed';

  @override
  String get patternUserName => 'Mohammed Alharbi';

  @override
  String get patternHomeIntro => 'What would you like to do today?';

  @override
  String get patternRenewalTitle => 'Your shop license expires in 14 days';

  @override
  String get patternRenewalMessage => 'Renew it now to avoid a late fee.';

  @override
  String get patternRenewNow => 'Renew now';

  @override
  String get patternSearchServicesLabel => 'Search services';

  @override
  String get patternSearchServicesHint => 'Service name';

  @override
  String get patternClearSearch => 'Clear search';

  @override
  String get patternServicesSection => 'Services';

  @override
  String patternNoServices(Object query) {
    return 'No services match “$query”.';
  }

  @override
  String get patternRecentRequests => 'Recent requests';

  @override
  String get patternViewAll => 'View all';

  @override
  String get patternPropDestination => 'Destination';

  @override
  String get patternShare => 'Share';

  @override
  String get patternLinkCopied => 'Link copied';

  @override
  String get patternDigitalService => 'Digital service';

  @override
  String get patternServiceDetails => 'Service details';

  @override
  String get patternProcessingTime => 'Processing time';

  @override
  String patternWorkingDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days working days',
      one: '1 working day',
    );
    return '$_temp0';
  }

  @override
  String get patternFee => 'Fee';

  @override
  String get patternChannels => 'Channels';

  @override
  String get patternChannelsValue => 'App and website';

  @override
  String get patternBeneficiaries => 'Beneficiaries';

  @override
  String get patternBeneficiariesValue => 'Citizens and residents';

  @override
  String get patternSteps => 'Steps';

  @override
  String get patternStep1 => 'Sign in with your national ID.';

  @override
  String get patternStep2 => 'Fill in the application details.';

  @override
  String get patternStep3 => 'Attach the required documents.';

  @override
  String get patternStep4 => 'Review the application and submit it.';

  @override
  String get patternStep5 => 'Track your request from the Requests page.';

  @override
  String get patternRequirements => 'Requirements';

  @override
  String get patternRequirement1 => 'You are 18 years old or older.';

  @override
  String get patternRequirement2 => 'Your national address is registered.';

  @override
  String get patternRequirement3 => 'You have no unpaid municipal fines.';

  @override
  String get patternRequiredDocuments => 'Required documents';

  @override
  String get patternDocument1 =>
      'A copy of your national ID or residence permit.';

  @override
  String get patternDocument2 =>
      'Documents that support the request, as PDF or images.';

  @override
  String get patternDocument3 => 'The location on the map.';

  @override
  String get patternStartService => 'Start the service';

  @override
  String get patternRatingQuestion =>
      'How satisfied are you with this service page?';

  @override
  String get patternFeedbackLabel => 'Tell us more (optional)';

  @override
  String get patternFeedbackSend => 'Send feedback';

  @override
  String get patternFeedbackSent => 'Thank you, your feedback was sent';

  @override
  String get patternFeedbackSentMessage => 'It helps us improve our services.';

  @override
  String get patternPropService => 'Service';

  @override
  String get patternNewApplication => 'New application';

  @override
  String get patternStepDetails => 'Details';

  @override
  String get patternStepDocuments => 'Documents';

  @override
  String get patternStepReview => 'Review';

  @override
  String patternStepOf(int step, int count, Object title) {
    return 'Step $step of $count: $title';
  }

  @override
  String patternNextStep(Object title) {
    return 'Next: $title';
  }

  @override
  String get patternApplicantDetails => 'Applicant details';

  @override
  String get patternFullName => 'Full name';

  @override
  String get patternFullNameHelper => 'From your national ID record';

  @override
  String get patternMobileLabel => 'Mobile number';

  @override
  String get patternMobileRequired => 'Please enter your mobile number';

  @override
  String get patternMobileInvalid =>
      'The mobile number must be 9 digits starting with 5, for example 512345678';

  @override
  String get patternCityLabel => 'City';

  @override
  String get patternCityHint => 'Select a city';

  @override
  String get patternCityRequired => 'Please select a city';

  @override
  String get patternDetailsLabel => 'Request details';

  @override
  String get patternDetailsHint => 'Describe what you need';

  @override
  String get patternDetailsRequired => 'Please enter the request details';

  @override
  String get patternDetailsSample =>
      'Adding a second floor to my house in Al Nakheel district.';

  @override
  String get patternDocumentsIntro =>
      'Attach a copy of your ID and the documents that support your request.';

  @override
  String get patternAttachments => 'Attachments';

  @override
  String get patternAttachmentsHelper => 'PDF, JPG or PNG, up to 5 MB each';

  @override
  String get patternAttachmentsRequired =>
      'Please attach at least one document';

  @override
  String get patternAttachmentsUploading =>
      'Please wait until the files finish uploading';

  @override
  String get patternReviewHeading => 'Review your application';

  @override
  String get patternReviewIntro =>
      'Check the details before you submit. You can\'t edit the application after that.';

  @override
  String get patternEdit => 'Edit';

  @override
  String get patternConsent =>
      'I confirm that the information I entered is correct';

  @override
  String get patternConsentRequired =>
      'Please confirm that the information is correct';

  @override
  String get patternBack => 'Back';

  @override
  String get patternNext => 'Next';

  @override
  String get patternSubmit => 'Submit';

  @override
  String get patternSubmitting => 'Submitting';

  @override
  String get patternDiscardTitle => 'Discard the application?';

  @override
  String get patternDiscardMessage =>
      'The information you entered will not be saved.';

  @override
  String get patternDiscard => 'Discard';

  @override
  String get patternKeepEditing => 'Keep editing';

  @override
  String get patternResultSuccessTitle => 'Your application was submitted';

  @override
  String patternResultSuccessMessage(Object days) {
    return 'We\'ll review it within $days and notify you of the decision.';
  }

  @override
  String get patternResultFailureTitle =>
      'We couldn\'t submit your application';

  @override
  String get patternResultFailureMessage =>
      'Your answers are saved. Try again in a few minutes, or contact us if the problem continues.';

  @override
  String get patternRequestNumber => 'Request number';

  @override
  String get patternService => 'Service';

  @override
  String get patternSubmittedDate => 'Submitted on';

  @override
  String get patternExpectedDecision => 'Expected decision';

  @override
  String patternWithin(Object days) {
    return 'Within $days';
  }

  @override
  String get patternCopyNumber => 'Copy the request number';

  @override
  String get patternNumberCopied => 'Request number copied';

  @override
  String get patternBackToHome => 'Back to home';

  @override
  String get patternViewRequest => 'View the request';

  @override
  String get patternTryAgain => 'Try again';

  @override
  String get patternErrorCode => 'Error code';

  @override
  String get patternPropOutcome => 'Outcome';

  @override
  String get patternOutcomeSuccess => 'Success';

  @override
  String get patternOutcomeFailure => 'Failure';

  @override
  String get patternSearchRequestsLabel => 'Search requests';

  @override
  String get patternSearchRequestsHint => 'Request number or service';

  @override
  String get patternScopeAll => 'All';

  @override
  String get patternScopeOpen => 'Open';

  @override
  String get patternScopeClosed => 'Closed';

  @override
  String get patternFilterTitle => 'Filter requests';

  @override
  String get patternPeriod30Days => 'Last 30 days';

  @override
  String get patternPeriod6Months => 'Last 6 months';

  @override
  String get patternPeriod12Months => 'Last 12 months';

  @override
  String get patternFilterClear => 'Clear filters';

  @override
  String patternRemoveFilter(Object label) {
    return 'Remove $label';
  }

  @override
  String get patternLoadingRequests => 'Loading your requests';

  @override
  String get patternLoadErrorTitle => 'We couldn\'t load your requests';

  @override
  String get patternLoadErrorMessage =>
      'Check your internet connection and try again.';

  @override
  String get patternNoRequestsTitle => 'You have no requests yet';

  @override
  String get patternNoRequestsMessage =>
      'The requests you submit appear here, with their status.';

  @override
  String get patternBrowseServices => 'Browse services';

  @override
  String get patternNoMatchTitle => 'No requests match';

  @override
  String get patternNoMatchMessage =>
      'Try another search, or remove some filters.';

  @override
  String get patternClearAll => 'Clear search and filters';

  @override
  String get patternStateLoaded => 'Loaded';

  @override
  String get patternStateLoading => 'Loading';

  @override
  String get patternStateEmpty => 'Empty';

  @override
  String get patternStateError => 'Error';

  @override
  String get patternRequestDetailsTitle => 'Request details';

  @override
  String get patternActionTitle => 'Upload an updated site plan';

  @override
  String get patternActionMessage =>
      'The plan you attached is unclear. Upload a new copy by 24 December to keep your request open.';

  @override
  String get patternUpload => 'Upload';

  @override
  String get patternUploaded => 'Document uploaded';

  @override
  String get patternUploadedMessage =>
      'We\'ll continue reviewing your request.';

  @override
  String get patternRejectedTitle => 'Your request was rejected';

  @override
  String get patternRejectedMessage =>
      'The documents don\'t match the location on the map. You can apply again with the correct documents.';

  @override
  String get patternApplyAgain => 'Apply again';

  @override
  String get patternCompletedTitle => 'Your request is complete';

  @override
  String get patternCompletedMessage =>
      'Download the document, or show it from the app when asked.';

  @override
  String get patternDownload => 'Download';

  @override
  String get patternDownloadStarted => 'Download started';

  @override
  String patternDownloadFile(Object name) {
    return 'Download $name';
  }

  @override
  String get patternCancelledTitle => 'You canceled this request';

  @override
  String get patternCancelledMessage =>
      'You can submit a new request at any time.';

  @override
  String get patternProgress => 'Request progress';

  @override
  String get patternTimelineSubmitted => 'Submitted';

  @override
  String get patternTimelineDecision => 'Decision';

  @override
  String get patternTimelineWaiting => 'Waiting for your action';

  @override
  String get patternCancelRequest => 'Cancel the request';

  @override
  String get patternCancelTitle => 'Cancel this request?';

  @override
  String get patternCancelMessage =>
      'You can\'t undo this. To continue later, you\'ll need to submit a new request.';

  @override
  String get patternKeepRequest => 'Keep the request';

  @override
  String get patternRequestCancelled => 'Request canceled';

  @override
  String get patternPropStatus => 'Status';

  @override
  String get patternUserInitials => 'MA';

  @override
  String get patternEditProfile => 'Edit profile';

  @override
  String get patternPreferences => 'Preferences';

  @override
  String get patternNotificationsSubtitle => 'Request updates and reminders';

  @override
  String get patternLanguage => 'Language';

  @override
  String get patternDarkMode => 'Dark mode';

  @override
  String get patternSecurity => 'Security';

  @override
  String get patternChangePassword => 'Change password';

  @override
  String get patternBiometrics => 'Sign in with fingerprint';

  @override
  String get patternHelp => 'Help and support';

  @override
  String get patternHelpCenter => 'Help center';

  @override
  String get patternContactUs => 'Contact us';

  @override
  String get patternSignOut => 'Sign out';

  @override
  String get patternSignOutTitle => 'Sign out of your account?';

  @override
  String get patternSignOutMessage =>
      'You\'ll need your national ID number and password to sign in again.';

  @override
  String get patternCancel => 'Cancel';

  @override
  String get patternDeleteAccount => 'Delete account';

  @override
  String get patternDeleteTitle => 'Delete your account?';

  @override
  String get patternDeleteMessage =>
      'This deletes your account and your request history. You can\'t undo it.';

  @override
  String get patternAccountDeleted => 'Your account was deleted';

  @override
  String get pagePatternSignInTitle => 'Sign in';

  @override
  String get pagePatternSignInDescription =>
      'National ID and password, then a verification code, with field validation and a server error.';

  @override
  String get pagePatternServicesHomeTitle => 'Services home';

  @override
  String get pagePatternServicesHomeDescription =>
      'The app shell: services, recent requests and navigation that adapts to the width.';

  @override
  String get pagePatternServicePageTitle => 'Service page';

  @override
  String get pagePatternServicePageDescription =>
      'The DGA service template: details, steps, requirements, documents and rating.';

  @override
  String get pagePatternApplicationTitle => 'Application form';

  @override
  String get pagePatternApplicationDescription =>
      'A multi-step form with a stepper, validation, uploads and a review step.';

  @override
  String get pagePatternResultTitle => 'Result';

  @override
  String get pagePatternResultDescription =>
      'Confirms a submission or explains a failure, and offers the next step.';

  @override
  String get pagePatternRequestListTitle => 'Request list';

  @override
  String get pagePatternRequestListDescription =>
      'Search, filters, and the loading, empty and error states of a list.';

  @override
  String get pagePatternRequestDetailsTitle => 'Request details';

  @override
  String get pagePatternRequestDetailsDescription =>
      'Status, the action required, a progress timeline and a confirmed cancellation.';

  @override
  String get pagePatternSettingsTitle => 'Account and settings';

  @override
  String get pagePatternSettingsDescription =>
      'Profile, grouped settings, sign out and account deletion.';

  @override
  String get otpLabel => 'Verification code';

  @override
  String get otpHelper => 'Enter the code we sent you by SMS';

  @override
  String get otpWrong => 'The code is incorrect. Check it and try again.';

  @override
  String otpDemoHint(String code) {
    return 'Try $code: any other complete code shows the error. Long-press the cells to paste a code.';
  }

  @override
  String get otpVerified => 'Code verified';

  @override
  String get otpLength => 'Number of digits';

  @override
  String get otpObscure => 'Hide the digits (PIN)';

  @override
  String get otpFormSection => 'In a form';

  @override
  String get otpPinLabel => 'PIN';

  @override
  String get otpPinRequired => 'Please enter all 4 digits';

  @override
  String get otpSave => 'Save';

  @override
  String get otpPinSaved => 'PIN saved';

  @override
  String get pageFormValidationTitle => 'Form validation';

  @override
  String get pageFormValidationDescription =>
      'Form fields that validate, save and reset together: dropdown, multiselect dropdown, radio group, checkbox group, file upload and checkbox.';

  @override
  String get formCityLabel => 'City';

  @override
  String get formCityHint => 'Select a city';

  @override
  String get formCityRequired => 'Please select a city';

  @override
  String get formDeliveryLabel => 'Delivery method';

  @override
  String get formDeliveryHome => 'Home delivery';

  @override
  String get formDeliveryPickup => 'Pick up from a branch';

  @override
  String get formDeliveryRequired => 'Please choose a delivery method';

  @override
  String get formLanguagesLabel => 'Languages you speak';

  @override
  String get formLanguagesHint => 'Select languages';

  @override
  String get formLanguagesRequired => 'Please select at least one language';

  @override
  String get formLanguageArabic => 'Arabic';

  @override
  String get formLanguageEnglish => 'English';

  @override
  String get formLanguageFrench => 'French';

  @override
  String get formServicesLabel => 'Services to connect';

  @override
  String get formServicesWater => 'Water';

  @override
  String get formServicesElectricity => 'Electricity';

  @override
  String get formServicesElectricityHelper => 'Billed monthly';

  @override
  String get formServicesGas => 'Gas';

  @override
  String get formServicesRequired => 'Please choose at least one service';

  @override
  String get formAttachmentsLabel => 'Supporting documents';

  @override
  String get formAttachmentsHelper => 'Up to 3 files';

  @override
  String get formAttachmentsRequired => 'Please attach a document';

  @override
  String get formAttachmentsTooMany => 'Attach up to 3 files';

  @override
  String get formTerms => 'I accept the terms and conditions';

  @override
  String get formTermsRequired => 'Please accept the terms and conditions';

  @override
  String get formSubmit => 'Submit';

  @override
  String get formSaved => 'Your details were saved successfully';

  @override
  String get pageEmptyStateTitle => 'Empty state';

  @override
  String get pageEmptyStateDescription =>
      'A message for a screen or list with nothing to show, and what to do next.';

  @override
  String get pageBottomActionBarTitle => 'Bottom action bar';

  @override
  String get pageBottomActionBarDescription =>
      'A screen\'s main actions: fixed to the bottom of long screens, or at the end of short ones.';

  @override
  String get emptyStateKindEmpty => 'Empty';

  @override
  String get emptyStateKindNoResults => 'No results';

  @override
  String get emptyStateKindError => 'Error';

  @override
  String get bottomBarStyleFixed => 'Fixed';

  @override
  String get bottomBarStyleInline => 'At the end of the content';

  @override
  String get bottomBarLongTitle => 'A long screen';

  @override
  String get bottomBarLongBody =>
      'The bar stays at the bottom while this content scrolls, so the main action is always in reach.';

  @override
  String get bottomBarShortTitle => 'A short screen';

  @override
  String get bottomBarShortBody =>
      'On a phone the actions sit at the bottom, in thumb reach and above the keyboard. From 600 wide they sit right under the content.';

  @override
  String get amountDecimalsAuto => 'Auto';

  @override
  String get amountMonthlyInstallment => 'Monthly installment';

  @override
  String get amountRemaining => 'Remaining';

  @override
  String get amountRefund => 'Refund';

  @override
  String get amountSentenceBefore => 'Monthly support of up to ';

  @override
  String amountFeeMessage(String amount) {
    return 'The request fee is $amount, paid once.';
  }

  @override
  String get amountSignNote =>
      'The sign stays on the left of the number in Arabic and English, with a space, as the SAMA guidelines ask.';

  @override
  String get propDecimals => 'Decimals';

  @override
  String get pageDescriptionListTitle => 'Description list';

  @override
  String get pageDescriptionListDescription =>
      'Labels and their values, as in request details, a profile or a receipt.';

  @override
  String get propLayout => 'Layout';

  @override
  String get propDividers => 'Dividers';

  @override
  String get optAuto => 'Auto';

  @override
  String get descListInCard => 'In a card';

  @override
  String get descListCardTitle => 'Payment details';

  @override
  String get descListRequestNumber => 'Request number';

  @override
  String get descListStatus => 'Status';

  @override
  String get descListStatusValue => 'Paid';

  @override
  String get descListMobile => 'Mobile number';

  @override
  String get descListEmail => 'Email';

  @override
  String get descListIban => 'IBAN';

  @override
  String get descListAmount => 'Amount';

  @override
  String get descListAddress => 'National address';

  @override
  String get descListAddressValue =>
      '2929 King Fahd Road, Al Olaya, Riyadh 12211';

  @override
  String get descListReceipt => 'Receipt';

  @override
  String get descListReceiptLink => 'View receipt';

  @override
  String get pageRatingSheetTitle => 'Rating sheet';

  @override
  String get pageRatingSheetDescription =>
      'Asks for a satisfaction rating after a transaction.';

  @override
  String get ratingSheetOpen => 'Rate the service';

  @override
  String get ratingSheetNoResult => 'No rating yet.';

  @override
  String get ratingSheetSkipped => 'The sheet was closed without a rating.';

  @override
  String ratingSheetResult(int stars) {
    return '$stars out of 5';
  }

  @override
  String ratingSheetResultComment(Object comment) {
    return 'Comment: $comment';
  }

  @override
  String get ratingSheetThanks => 'Thank you for your rating';

  @override
  String get ratingSheetThanksMessage =>
      'Your feedback helps us improve the service.';

  @override
  String get ratingSheetPropComment => 'Comment field';

  @override
  String get ratingSheetPropMaxLength => 'Limit the comment to 200 characters';

  @override
  String get ratingSheetPropSkip => 'Skip button';

  @override
  String get ratingSheetPropCustomTitle => 'Custom title and question';

  @override
  String get ratingSheetCustomTitle => 'Rate your appointment';

  @override
  String get ratingSheetCustomDescription =>
      'How was your visit to the service center?';

  @override
  String get patternRatePrompt => 'How was your experience with this service?';

  @override
  String get patternRateService => 'Rate the service';

  @override
  String get patternRated => 'Thank you for rating the service';

  @override
  String filtrationPriceUpTo(String amount) {
    return 'Up to $amount';
  }

  @override
  String patternFileSizeKB(String size) {
    return '$size KB';
  }

  @override
  String patternFileSizeMB(String size) {
    return '$size MB';
  }

  @override
  String patternNationalIdEndingIn(String digits) {
    return 'National ID ending in $digits';
  }

  @override
  String get propDense => 'Dense';

  @override
  String get propCompact => 'Compact';

  @override
  String get accordionsAllowMultipleOpen => 'Several open at once';

  @override
  String get cardsHeaderAction => 'Action in the title row';

  @override
  String amountPayByMessage(String amount, String date) {
    return 'You will pay $amount by $date.';
  }

  @override
  String get amountFieldLabel => 'Amount';

  @override
  String get amountFieldHelper =>
      'Thousands are grouped as you type; Arabic digits work too.';

  @override
  String get catalogNew => 'New';

  @override
  String get buttonsBadge => 'Badge';

  @override
  String get skeletonExampleForm => 'Form (preset)';

  @override
  String get skeletonExampleCard => 'Card (preset)';

  @override
  String get datePickerMarkEvents => 'Mark appointment days';

  @override
  String get datePickerEventDay => 'Has an appointment';

  @override
  String get bottomBarHeader => 'Consent above the actions';

  @override
  String get numberGroupDigits => 'Group thousands';

  @override
  String get numberClampOnBlur => 'Clamp on blur';

  @override
  String get numberClampOnBlurHint =>
      'Off: a typed value outside the bounds stays, and the form explains it';

  @override
  String get descListAppointment => 'Appointment';

  @override
  String get filtrationPeriod => 'Period';

  @override
  String filtrationFromChip(String date) {
    return 'From $date';
  }

  @override
  String filtrationToChip(String date) {
    return 'To $date';
  }
}
