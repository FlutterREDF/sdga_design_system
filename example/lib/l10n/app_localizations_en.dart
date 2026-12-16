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
  String get amountLabel => 'Amount (SAR)';

  @override
  String get amountHelper => 'Focusing the field selects the whole amount';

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
  String get sliderPriceRange => 'Price range (SAR)';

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
  String get filtrationCurrency => 'SAR';

  @override
  String filtrationPriceChip(String min, String max) {
    return '$min–$max SAR';
  }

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
  String get drawerPassports => 'Passports';

  @override
  String get drawerLicences => 'Driving licences';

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
      'Call the unified number 199099 or chat with us from the help centre.';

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
      'Appointments can be changed up to 24 hours in advance. Missed appointments are cancelled automatically, and a new one can be booked from the app.';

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
}
