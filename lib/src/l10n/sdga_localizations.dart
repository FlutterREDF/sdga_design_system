import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:sdga_design_system/sdga_design_system.dart';

/// The default texts of the SDGA widgets, such as the labels of the number
/// input's step buttons or the accessibility labels of the carousel.
///
/// The package ships English ([SDGALocalizationsEn]) and Arabic
/// ([SDGALocalizationsAr]) texts.
///
/// ## No setup needed
///
/// The widgets call [SDGALocalizations.of], which works without
/// [SDGALocalizations.delegate]: when the app hasn't added the delegate, it
/// picks the Arabic texts when the ambient locale's language is Arabic, and
/// the English texts otherwise.
///
/// ## Adding the delegate
///
/// Add [delegate] to the app's `localizationsDelegates` to load the texts
/// through Flutter's [Localizations], like the Material ones:
///
/// ```dart
/// MaterialApp(
///   localizationsDelegates: const [
///     SDGALocalizations.delegate,
///     // Material, Cupertino and widgets, from package:material_ui.
///     ...GlobalMaterialLocalizations.delegates,
///   ],
///   supportedLocales: const [Locale('en'), Locale('ar')],
/// )
/// ```
///
/// ## Changing texts or adding a language
///
/// Extend [SDGALocalizationsEn] or [SDGALocalizationsAr] (to change a few
/// texts) or [SDGALocalizations] (for a new language), and load it with your
/// own [LocalizationsDelegate] of [SDGALocalizations], listed before
/// [delegate]:
///
/// ```dart
/// class MyLocalizations extends SDGALocalizationsEn {
///   const MyLocalizations();
///
///   @override
///   String get filterApplyButtonLabel => 'Show results';
/// }
///
/// class MyLocalizationsDelegate
///     extends LocalizationsDelegate<SDGALocalizations> {
///   const MyLocalizationsDelegate();
///
///   @override
///   bool isSupported(Locale locale) => locale.languageCode == 'en';
///
///   @override
///   Future<SDGALocalizations> load(Locale locale) =>
///       SynchronousFuture<SDGALocalizations>(const MyLocalizations());
///
///   @override
///   bool shouldReload(MyLocalizationsDelegate old) => false;
/// }
/// ```
///
/// Each widget's own parameter (for example
/// [SDGANumberInput.increaseButtonLabel]) still wins over these texts.
///
/// Texts with numbers use Western digits, like the rest of the package.
///
/// Texts that Flutter's [MaterialLocalizations] already has (such as the
/// delete button tooltip or [SDGAPagination]'s previous/next page labels)
/// come from there instead.
abstract class SDGALocalizations {
  /// Abstract const constructor, so subclasses can have const constructors.
  const SDGALocalizations();

  /// The delegate that loads the built-in English or Arabic texts.
  ///
  /// Adding it is optional: see [of].
  ///
  /// It accepts every locale, loading the Arabic texts for Arabic and the
  /// English texts for any other language, so an app that supports more
  /// languages gets no "locale not supported" warning. To translate another
  /// language, list your own delegate for it before this one.
  static const LocalizationsDelegate<SDGALocalizations> delegate =
      _SDGALocalizationsDelegate();

  /// The locales with built-in texts: English and Arabic. Other locales get
  /// the English texts.
  static const List<Locale> supportedLocales = [Locale('en'), Locale('ar')];

  /// The texts for the widgets at [context].
  ///
  /// Uses the [SDGALocalizations] loaded by a delegate when the app has one
  /// for the current locale. Otherwise it falls back to [forLocale] with the
  /// ambient locale (English when there is none), so it never fails.
  static SDGALocalizations of(BuildContext context) =>
      Localizations.of<SDGALocalizations>(context, SDGALocalizations) ??
      forLocale(Localizations.maybeLocaleOf(context));

  /// The built-in texts for [locale]: Arabic when its language is Arabic,
  /// English otherwise (including when [locale] is null).
  static SDGALocalizations forLocale(Locale? locale) =>
      locale?.languageCode == 'ar'
      ? const SDGALocalizationsAr()
      : const SDGALocalizationsEn();

  /// The accessibility label of [SDGANumberInput]'s increase button, for
  /// example "Increase".
  String get increaseButtonLabel;

  /// The accessibility label of [SDGANumberInput]'s decrease button, for
  /// example "Decrease".
  String get decreaseButtonLabel;

  /// The step count in [SDGARadialStepper]'s ring, for example "2 of 4".
  ///
  /// [step] is one-based.
  String stepCount(int step, int stepCount);

  /// What screen readers hear for [SDGARadialStepper]'s step, for example
  /// "Step 2 of 4".
  ///
  /// [step] is one-based.
  String stepSemanticLabel(int step, int stepCount);

  /// The accessibility label of [SDGACarousel]'s slide area and of its dots,
  /// for example "Slide 2 of 5".
  ///
  /// [slide] is one-based.
  String carouselSlideLabel(int slide, int count);

  /// The accessibility label of a dot of a standalone
  /// [SDGACarouselIndicator], for example "Page 2 of 4".
  ///
  /// [page] is one-based.
  String carouselPageLabel(int page, int count);

  /// The accessibility label of [SDGACarouselArrow]'s previous button.
  String get carouselPreviousButtonLabel;

  /// The accessibility label of [SDGACarouselArrow]'s next button.
  String get carouselNextButtonLabel;

  /// What screen readers hear for the range selected in
  /// [SDGADateRangePickerDialog]'s header, for example
  /// "Jan 1, 2026 to Jan 5, 2026".
  ///
  /// [start] and [end] are the already formatted dates, or the "Start Date"
  /// and "End Date" placeholders of [MaterialLocalizations] while nothing is
  /// selected.
  String dateRangeSemanticLabel(String start, String end);

  /// How screen readers announce [showSDGAFilterPanel]'s anchored panel.
  String get filterPanelLabel;

  /// The label of [SDGAFilterButton], for example "Filter".
  String get filterButtonLabel;

  /// The label of [SDGAFilterPanel]'s apply button, for example "Apply".
  String get filterApplyButtonLabel;

  /// The label of [SDGAFilterPanel]'s clear button, for example "Clear".
  String get filterClearButtonLabel;

  /// The label of the button that shows the [hiddenCount] hidden options of
  /// a collapsed [SDGAFilterSection.checkboxes], for example "Show 3 more".
  String filterShowMoreLabel(int hiddenCount);

  /// The label of the button that collapses an expanded
  /// [SDGAFilterSection.checkboxes] again, for example "Show less".
  String get filterShowLessLabel;

  /// The label of [SDGAFileInput]'s browse button, for example
  /// "Browse Files".
  String get fileInputBrowseButtonLabel;

  /// The tooltip and accessibility label of the button that uploads a file
  /// of [SDGAFileInput] again, for example after a failed upload: "Upload
  /// again".
  String get fileInputReuploadButtonLabel;

  /// What screen readers call [SDGAOtpInput] when its decoration has no
  /// label text, for example "Verification code".
  ///
  /// It has an English default, so a subclass of [SDGALocalizations] written
  /// for an older version keeps compiling: override it to translate it.
  String get otpInputLabel => 'Verification code';

  /// What screen readers hear after [SDGAOtpInput]'s label: how many digits
  /// the code has, for example "6 digits".
  ///
  /// Has an English default, like [otpInputLabel].
  String otpInputDigitCount(int length) =>
      length == 1 ? '1 digit' : '$length digits';

  /// What screen readers hear for an [SDGAAmount]: [formattedAmount] is the
  /// number as shown, without the Riyal sign ("1,250.50"), and [amount] its
  /// value, for choosing the plural form. For example "100 Saudi riyals".
  ///
  /// The plural form goes by the absolute value, so -1 reads
  /// "-1 Saudi riyal".
  ///
  /// It has an English default, so a subclass of [SDGALocalizations] written
  /// for an older version keeps compiling: override it to translate it.
  String amountSemanticLabel(String formattedAmount, num amount) =>
      amount.abs() == 1
      ? '$formattedAmount Saudi riyal'
      : '$formattedAmount Saudi riyals';

  /// The default title of [SDGARatingSheet], for example "Rate the service".
  ///
  /// It has an English default, so a subclass of [SDGALocalizations] written
  /// for an older version keeps compiling: override it to translate it. The
  /// other `ratingSheet` texts have English defaults too.
  String get ratingSheetTitle => 'Rate the service';

  /// The default question above [SDGARatingSheet]'s stars, for example
  /// "How satisfied are you with this service?".
  String get ratingSheetDescription =>
      'How satisfied are you with this service?';

  /// What screen readers call [SDGARatingSheet]'s stars, for example
  /// "Rating".
  String get ratingSheetRatingLabel => 'Rating';

  /// What screen readers hear as the value of [SDGARatingSheet]'s stars:
  /// [stars] out of 5, for example "3 of 5 stars", or "Not rated" for 0.
  String ratingSheetRatingValue(int stars) => switch (stars) {
    0 => 'Not rated',
    1 => '1 of 5 stars',
    _ => '$stars of 5 stars',
  };

  /// The label of [SDGARatingSheet]'s optional comment field, for example
  /// "Comments (optional)".
  String get ratingSheetCommentLabel => 'Comments (optional)';

  /// The label of [SDGARatingSheet]'s submit button, for example
  /// "Submit rating".
  String get ratingSheetSubmitLabel => 'Submit rating';

  /// The label of [SDGARatingSheet]'s skip button, for example "Not now".
  String get ratingSheetSkipLabel => 'Not now';

  /// The error of a [SDGADatePickerFormField] with `validateRange` whose
  /// date is earlier than its first date or later than its last date, for
  /// example "Choose a date between 01/01/2020 and 31/12/2026.".
  ///
  /// [firstDate] and [lastDate] are already formatted like the field text,
  /// so they can be Hijri or use Arabic numerals.
  ///
  /// It has an English default, so a subclass of [SDGALocalizations] written
  /// for an older version keeps compiling: override it to translate it.
  String dateOutOfRangeErrorText(String firstDate, String lastDate) =>
      'Choose a date between $firstDate and $lastDate.';

  /// The error of a [SDGADatePickerFormField] with `validateRange` whose
  /// date is within its first and last dates but rejected by its
  /// `selectableDayPredicate`, for example "This date can't be chosen.
  /// Choose another date.".
  ///
  /// Has an English default, like [dateOutOfRangeErrorText].
  String get dateNotSelectableErrorText =>
      "This date can't be chosen. Choose another date.";

  /// The error of a [SDGADatePickerFormField] with `validateRange:
  /// SDGADateRangeCheck.last` whose date is later than its last date, for
  /// example "Choose a date on or before 31/12/2026.".
  ///
  /// [lastDate] is already formatted like the field text. Has an English
  /// default, like [dateOutOfRangeErrorText].
  String dateAfterLastErrorText(String lastDate) =>
      'Choose a date on or before $lastDate.';

  /// The error of a [SDGADatePickerFormField] with `validateRange:
  /// SDGADateRangeCheck.first` whose date is earlier than its first date, for
  /// example "Choose a date on or after 01/01/2020.".
  ///
  /// [firstDate] is already formatted like the field text. Has an English
  /// default, like [dateOutOfRangeErrorText].
  String dateBeforeFirstErrorText(String firstDate) =>
      'Choose a date on or after $firstDate.';

  /// What screen readers hear after the label of an [SDGAButton] that is
  /// `loading`, and announce when it starts loading, for example "Loading".
  ///
  /// It has an English default, so a subclass of [SDGALocalizations] written
  /// for an older version keeps compiling: override it to translate it.
  String get buttonLoadingLabel => 'Loading';

  /// The error of [SDGAValidators.nationalId] for a value that isn't a valid
  /// national ID or Iqama number, for example "Enter a valid ID number: 10
  /// digits starting with 1 or 2.".
  ///
  /// It has an English default, so a subclass of [SDGALocalizations] written
  /// for an older version keeps compiling: override it to translate it.
  String get nationalIdErrorText =>
      'Enter a valid ID number: 10 digits starting with 1 or 2.';

  /// The error of [SDGAValidators.nationalId] with
  /// `type: SDGASaudiIdType.citizen`, for a value that isn't a valid
  /// citizen's national ID, for example "Enter a valid national ID number:
  /// 10 digits starting with 1.".
  ///
  /// Has an English default, like [nationalIdErrorText].
  String get citizenIdErrorText =>
      'Enter a valid national ID number: 10 digits starting with 1.';

  /// The error of [SDGAValidators.nationalId] with
  /// `type: SDGASaudiIdType.resident`, for a value that isn't a valid Iqama
  /// number, for example "Enter a valid Iqama number: 10 digits starting
  /// with 2.".
  ///
  /// Has an English default, like [nationalIdErrorText].
  String get iqamaErrorText =>
      'Enter a valid Iqama number: 10 digits starting with 2.';

  /// The error of [SDGAValidators.email] for a value that isn't an e-mail
  /// address, for example "Enter a valid email address, for example
  /// name@example.com.".
  ///
  /// Has an English default, like [nationalIdErrorText].
  String get emailErrorText =>
      'Enter a valid email address, for example name@example.com.';

  /// The error of [SDGAValidators.saudiMobile] and [SDGASaudiMobileFormField]
  /// for a value that isn't a Saudi mobile number, for example "Enter a
  /// valid mobile number, for example 0512345678.".
  ///
  /// [example] is a valid number written the way the field expects it:
  /// `0512345678`, or `512345678` after a `+966` prefix. Has an English
  /// default, like [nationalIdErrorText].
  String saudiMobileErrorText(String example) =>
      'Enter a valid mobile number, for example $example.';

  /// The error of [SDGAValidators.saudiIban] and [SDGASaudiIbanFormField]
  /// for a value that isn't a valid Saudi IBAN, for example "Enter a valid
  /// IBAN: SA followed by 22 digits.".
  ///
  /// Has an English default, like [nationalIdErrorText].
  String get saudiIbanErrorText =>
      'Enter a valid IBAN: SA followed by 22 digits.';

  /// The link of an [SDGAOtpResend] once the code can be sent again, for
  /// example "Resend code".
  ///
  /// It has an English default, so a subclass of [SDGALocalizations] written
  /// for an older version keeps compiling: override it to translate it.
  String get otpResendLabel => 'Resend code';

  /// The text of an [SDGAOtpResend] while the user waits, for example
  /// "Resend code in 0:45".
  ///
  /// [time] is the time left as `m:ss` with Western digits. Has an English
  /// default, like [otpResendLabel].
  String otpResendCountdown(String time) => 'Resend code in $time';

  /// What screen readers announce when an [SDGAOtpResend]'s countdown ends,
  /// for example "You can resend the code now".
  ///
  /// Has an English default, like [otpResendLabel].
  String get otpResendAvailableAnnouncement => 'You can resend the code now';

  /// What screen readers hear after the label of an icon button with a
  /// count badge, for example "3 unread" ("Notifications, 3 unread").
  ///
  /// It has an English default, so a subclass of [SDGALocalizations] written
  /// for an older version keeps compiling: override it to translate it.
  String badgeCountLabel(int count) => '$count unread';

  /// What screen readers hear after the label of an icon button with a dot
  /// badge (no count), for example "New".
  ///
  /// Has an English default, like [badgeCountLabel].
  String get badgeDotLabel => 'New';

  /// The default title of `SDGAEmptyState.error`.
  ///
  /// Has an English default, like [badgeCountLabel].
  String get emptyStateErrorTitle => "We couldn't load this content";

  /// The default description of `SDGAEmptyState.error`.
  ///
  /// Has an English default, like [badgeCountLabel].
  String get emptyStateErrorDescription =>
      'Check your internet connection and try again.';

  /// The label of the retry button of `SDGAEmptyState.error`.
  ///
  /// Has an English default, like [badgeCountLabel].
  String get emptyStateRetryLabel => 'Try again';

  /// What an [SDGADescriptionItem.text] without a value shows, or what
  /// screen readers hear when its empty text is only a dash.
  ///
  /// Has an English default, like [badgeCountLabel].
  String get descriptionEmptyValue => 'Not available';

  /// The number of results an [SDGAFilterBar] shows below the applied
  /// filters, for example "12 results" or "No results".
  ///
  /// [formattedCount] is [count] as shown, formatted with
  /// [MaterialLocalizations.formatDecimal] ("1,250"); [count] is for
  /// choosing the plural form.
  ///
  /// It has an English default, so a subclass of [SDGALocalizations] written
  /// for an older version keeps compiling: override it to translate it.
  String filterResultCountLabel(String formattedCount, int count) =>
      switch (count) {
        0 => 'No results',
        1 => '1 result',
        _ => '$formattedCount results',
      };

  /// The label of the "…" button of an [SDGATabBar], which lists the tabs that
  /// don't fit.
  ///
  /// Has an English default, like [filterResultCountLabel].
  ///
  /// Since 2.0.3.
  String get tabBarMoreTabsLabel => 'More tabs';

  /// The page of results an [SDGAFilterBar] shows below the applied
  /// filters, for example "Showing 1–20 of 120".
  ///
  /// [first], [last] and [total] are formatted with
  /// [MaterialLocalizations.formatDecimal]; [totalCount] is for choosing a
  /// plural form. Has an English default, like [filterResultCountLabel].
  ///
  /// Since 2.0.2.
  String filterResultRangeLabel(
    String first,
    String last,
    String total,
    int totalCount,
  ) => 'Showing $first–$last of $total';

  /// The default label of the apply button of an [SDGAFilterPanel] with a
  /// `resultCount`, for example "Show results (12)".
  ///
  /// [formattedCount] is the count as shown ("1,250"). Has an English
  /// default, like [filterResultCountLabel].
  String filterShowResultsLabel(String formattedCount, int count) =>
      'Show results ($formattedCount)';

  /// What screen readers hear for an [SDGARiyalAffix], the Riyal sign of an
  /// amount field: "Saudi riyal".
  ///
  /// It has an English default, so a subclass of [SDGALocalizations] written
  /// for an older version keeps compiling: override it to translate it.
  String get riyalAffixSemanticLabel => 'Saudi riyal';
}

/// The English [SDGALocalizations].
///
/// Extend it to change some of the texts, see [SDGALocalizations].
class SDGALocalizationsEn extends SDGALocalizations {
  /// Creates the English texts.
  const SDGALocalizationsEn();

  @override
  String get increaseButtonLabel => 'Increase';

  @override
  String get decreaseButtonLabel => 'Decrease';

  @override
  String stepCount(int step, int stepCount) => '$step of $stepCount';

  @override
  String stepSemanticLabel(int step, int stepCount) =>
      'Step $step of $stepCount';

  @override
  String carouselSlideLabel(int slide, int count) => 'Slide $slide of $count';

  @override
  String carouselPageLabel(int page, int count) => 'Page $page of $count';

  @override
  String get carouselPreviousButtonLabel => 'Previous page';

  @override
  String get carouselNextButtonLabel => 'Next page';

  @override
  String dateRangeSemanticLabel(String start, String end) => '$start to $end';

  @override
  String get filterPanelLabel => 'Filters';

  @override
  String get filterButtonLabel => 'Filter';

  @override
  String get filterApplyButtonLabel => 'Apply';

  @override
  String get filterClearButtonLabel => 'Clear';

  @override
  String filterShowMoreLabel(int hiddenCount) => 'Show $hiddenCount more';

  @override
  String get filterShowLessLabel => 'Show less';

  @override
  String get fileInputBrowseButtonLabel => 'Browse Files';

  @override
  String get fileInputReuploadButtonLabel => 'Upload again';

  @override
  String get otpInputLabel => 'Verification code';

  @override
  String otpInputDigitCount(int length) =>
      length == 1 ? '1 digit' : '$length digits';

  @override
  String get ratingSheetTitle => 'Rate the service';

  @override
  String get ratingSheetDescription =>
      'How satisfied are you with this service?';

  @override
  String get ratingSheetRatingLabel => 'Rating';

  @override
  String ratingSheetRatingValue(int stars) => switch (stars) {
    0 => 'Not rated',
    1 => '1 of 5 stars',
    _ => '$stars of 5 stars',
  };

  @override
  String get ratingSheetCommentLabel => 'Comments (optional)';

  @override
  String get ratingSheetSubmitLabel => 'Submit rating';

  @override
  String get ratingSheetSkipLabel => 'Not now';

  @override
  String dateOutOfRangeErrorText(String firstDate, String lastDate) =>
      'Choose a date between $firstDate and $lastDate.';

  @override
  String get dateNotSelectableErrorText =>
      "This date can't be chosen. Choose another date.";

  @override
  String dateAfterLastErrorText(String lastDate) =>
      'Choose a date on or before $lastDate.';

  @override
  String dateBeforeFirstErrorText(String firstDate) =>
      'Choose a date on or after $firstDate.';

  @override
  String get buttonLoadingLabel => 'Loading';

  @override
  String get nationalIdErrorText =>
      'Enter a valid ID number: 10 digits starting with 1 or 2.';

  @override
  String get citizenIdErrorText =>
      'Enter a valid national ID number: 10 digits starting with 1.';

  @override
  String get iqamaErrorText =>
      'Enter a valid Iqama number: 10 digits starting with 2.';

  @override
  String get emailErrorText =>
      'Enter a valid email address, for example name@example.com.';

  @override
  String saudiMobileErrorText(String example) =>
      'Enter a valid mobile number, for example $example.';

  @override
  String get saudiIbanErrorText =>
      'Enter a valid IBAN: SA followed by 22 digits.';

  @override
  String get otpResendLabel => 'Resend code';

  @override
  String otpResendCountdown(String time) => 'Resend code in $time';

  @override
  String get otpResendAvailableAnnouncement => 'You can resend the code now';

  @override
  String badgeCountLabel(int count) => '$count unread';

  @override
  String get badgeDotLabel => 'New';

  @override
  String get emptyStateErrorTitle => "We couldn't load this content";

  @override
  String get emptyStateErrorDescription =>
      'Check your internet connection and try again.';

  @override
  String get emptyStateRetryLabel => 'Try again';

  @override
  String get descriptionEmptyValue => 'Not available';

  @override
  String filterResultCountLabel(String formattedCount, int count) =>
      switch (count) {
        0 => 'No results',
        1 => '1 result',
        _ => '$formattedCount results',
      };

  @override
  String get tabBarMoreTabsLabel => 'More tabs';

  @override
  String filterResultRangeLabel(
    String first,
    String last,
    String total,
    int totalCount,
  ) => 'Showing $first–$last of $total';

  @override
  String filterShowResultsLabel(String formattedCount, int count) =>
      'Show results ($formattedCount)';

  @override
  String get riyalAffixSemanticLabel => 'Saudi riyal';
}

/// The Arabic [SDGALocalizations].
///
/// Numbers use Western digits, like the rest of the package. Extend it to
/// change some of the texts, see [SDGALocalizations].
class SDGALocalizationsAr extends SDGALocalizations {
  /// Creates the Arabic texts.
  const SDGALocalizationsAr();

  @override
  String get increaseButtonLabel => 'زيادة';

  @override
  String get decreaseButtonLabel => 'إنقاص';

  @override
  String stepCount(int step, int stepCount) => '$step من $stepCount';

  @override
  String stepSemanticLabel(int step, int stepCount) =>
      'الخطوة $step من $stepCount';

  @override
  String carouselSlideLabel(int slide, int count) => 'الشريحة $slide من $count';

  @override
  String carouselPageLabel(int page, int count) => 'الصفحة $page من $count';

  @override
  String get carouselPreviousButtonLabel => 'الصفحة السابقة';

  @override
  String get carouselNextButtonLabel => 'الصفحة التالية';

  @override
  String dateRangeSemanticLabel(String start, String end) =>
      'من $start إلى $end';

  @override
  String get filterPanelLabel => 'عوامل التصفية';

  @override
  String get filterButtonLabel => 'تصفية';

  @override
  String get filterApplyButtonLabel => 'تطبيق';

  @override
  String get filterClearButtonLabel => 'مسح';

  @override
  String filterShowMoreLabel(int hiddenCount) => 'عرض المزيد ($hiddenCount)';

  @override
  String get filterShowLessLabel => 'عرض أقل';

  @override
  String get fileInputBrowseButtonLabel => 'تصفح الملفات';

  @override
  String get fileInputReuploadButtonLabel => 'إعادة الرفع';

  @override
  String get otpInputLabel => 'رمز التحقق';

  @override
  String otpInputDigitCount(int length) => switch (_arabicPlural(length)) {
    _ArabicPlural.one => 'رقم واحد',
    _ArabicPlural.two => 'رقمان',
    _ArabicPlural.few => '$length أرقام',
    _ArabicPlural.many => '$length رقمًا',
    _ArabicPlural.other => '$length رقم',
  };

  @override
  String amountSemanticLabel(String formattedAmount, num amount) {
    final _ArabicPlural form = _arabicPlural(amount);
    // "ريال سعودي واحد" and "ريالان سعوديان" have no number to carry a minus.
    if (amount < 0 &&
        (form == _ArabicPlural.one || form == _ArabicPlural.two)) {
      return '$formattedAmount ريال سعودي';
    }
    return switch (form) {
      _ArabicPlural.one => 'ريال سعودي واحد',
      _ArabicPlural.two => 'ريالان سعوديان',
      _ArabicPlural.few => '$formattedAmount ريالات سعودية',
      _ArabicPlural.many => '$formattedAmount ريالًا سعوديًا',
      _ArabicPlural.other => '$formattedAmount ريال سعودي',
    };
  }

  @override
  String get ratingSheetTitle => 'قيّم الخدمة';

  @override
  String get ratingSheetDescription => 'ما مدى رضاك عن هذه الخدمة؟';

  @override
  String get ratingSheetRatingLabel => 'التقييم';

  @override
  String ratingSheetRatingValue(int stars) => switch (stars) {
    0 => 'بدون تقييم',
    1 => 'نجمة واحدة من 5',
    2 => 'نجمتان من 5',
    _ => '$stars نجوم من 5',
  };

  @override
  String get ratingSheetCommentLabel => 'ملاحظات (اختياري)';

  @override
  String get ratingSheetSubmitLabel => 'إرسال التقييم';

  @override
  String get ratingSheetSkipLabel => 'ليس الآن';

  @override
  String dateOutOfRangeErrorText(String firstDate, String lastDate) =>
      'اختر تاريخًا بين $firstDate و$lastDate.';

  @override
  String get dateNotSelectableErrorText =>
      'لا يمكن اختيار هذا التاريخ. اختر تاريخًا آخر.';

  @override
  String dateAfterLastErrorText(String lastDate) =>
      'اختر تاريخًا في $lastDate أو قبله.';

  @override
  String dateBeforeFirstErrorText(String firstDate) =>
      'اختر تاريخًا في $firstDate أو بعده.';

  @override
  String get buttonLoadingLabel => 'جارٍ التحميل';

  @override
  String get nationalIdErrorText =>
      'الرجاء إدخال رقم هوية صحيح من 10 أرقام يبدأ بـ 1 أو 2.';

  @override
  String get citizenIdErrorText =>
      'الرجاء إدخال رقم هوية وطنية صحيح من 10 أرقام يبدأ بـ 1.';

  @override
  String get iqamaErrorText =>
      'الرجاء إدخال رقم إقامة صحيح من 10 أرقام يبدأ بـ 2.';

  @override
  String get emailErrorText =>
      'الرجاء إدخال بريد إلكتروني صحيح، مثال: name@example.com.';

  @override
  String saudiMobileErrorText(String example) =>
      'الرجاء إدخال رقم جوال صحيح، مثال: $example.';

  @override
  String get saudiIbanErrorText =>
      'الرجاء إدخال رقم آيبان صحيح يبدأ بـ SA ويليه 22 رقمًا.';

  @override
  String get otpResendLabel => 'إعادة إرسال الرمز';

  @override
  String otpResendCountdown(String time) => 'إعادة إرسال الرمز بعد $time';

  @override
  String get otpResendAvailableAnnouncement => 'يمكنك الآن إعادة إرسال الرمز';

  @override
  String badgeCountLabel(int count) => '$count غير مقروءة';

  @override
  String get badgeDotLabel => 'جديد';

  @override
  String get emptyStateErrorTitle => 'تعذّر تحميل المحتوى';

  @override
  String get emptyStateErrorDescription =>
      'تحقق من اتصالك بالإنترنت وحاول مرة أخرى.';

  @override
  String get emptyStateRetryLabel => 'إعادة المحاولة';

  @override
  String get descriptionEmptyValue => 'غير متوفر';

  @override
  String filterResultCountLabel(String formattedCount, int count) => count == 0
      ? 'لا توجد نتائج'
      : switch (_arabicPlural(count)) {
          _ArabicPlural.one => 'نتيجة واحدة',
          _ArabicPlural.two => 'نتيجتان',
          _ArabicPlural.few => '$formattedCount نتائج',
          _ArabicPlural.many || _ArabicPlural.other => '$formattedCount نتيجة',
        };

  @override
  String get tabBarMoreTabsLabel => 'المزيد من التبويبات';

  @override
  String filterResultRangeLabel(
    String first,
    String last,
    String total,
    int totalCount,
  ) => 'عرض $first–$last من $total';

  @override
  String filterShowResultsLabel(String formattedCount, int count) =>
      'عرض النتائج ($formattedCount)';

  @override
  String get riyalAffixSemanticLabel => 'ريال سعودي';
}

/// The Arabic (CLDR) plural categories, without "zero", which reads like
/// [other] ("0 ريال").
enum _ArabicPlural { one, two, few, many, other }

/// The Arabic plural category of [n]'s absolute value: 1 one, 2 two,
/// 3–10 few, 11–99 many, and 0, 100–102 and fractions other; above 100 it
/// goes by the last two digits (103 few, 111 many, 200 other).
_ArabicPlural _arabicPlural(num n) {
  final num value = n.abs();
  if (!value.isFinite || value != value.truncateToDouble()) {
    return _ArabicPlural.other;
  }
  final int whole = value.toInt();
  if (whole == 1) return _ArabicPlural.one;
  if (whole == 2) return _ArabicPlural.two;
  final int rest = whole % 100;
  if (rest >= 3 && rest <= 10) return _ArabicPlural.few;
  if (rest >= 11) return _ArabicPlural.many;
  return _ArabicPlural.other;
}

class _SDGALocalizationsDelegate
    extends LocalizationsDelegate<SDGALocalizations> {
  const _SDGALocalizationsDelegate();

  // Every locale: the languages without built-in texts get English, like
  // SDGALocalizations.of does without the delegate.
  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<SDGALocalizations> load(Locale locale) =>
      SynchronousFuture<SDGALocalizations>(SDGALocalizations.forLocale(locale));

  @override
  bool shouldReload(_SDGALocalizationsDelegate old) => false;

  @override
  String toString() => 'SDGALocalizations.delegate(en, ar)';
}
