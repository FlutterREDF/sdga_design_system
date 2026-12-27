// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'نظام التصميم الموحّد';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get catalogHeadline =>
      'نظام التصميم الموحّد لهيئة الحكومة الرقمية في Flutter';

  @override
  String get catalogIntro =>
      'تصفّح المكونات والأسس، وجرّب خياراتها مباشرةً، وتحقّق من مظهرها في الوضعين الفاتح والداكن، وباللغتين العربية والإنجليزية، ومع النصوص الكبيرة.';

  @override
  String get catalogSearchLabel => 'البحث';

  @override
  String get catalogSearchHint => 'ابحث عن مكوّن';

  @override
  String get catalogFilterAll => 'الكل';

  @override
  String catalogNoResults(Object query) {
    return 'لا توجد نتائج لـ«$query»';
  }

  @override
  String get catalogNoResultsHint => 'جرّب اسمًا آخر بالعربية أو بالإنجليزية.';

  @override
  String get catalogClearSearch => 'مسح البحث';

  @override
  String catalogItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر',
      many: '$count عنصرًا',
      few: '$count عناصر',
      two: 'عنصران',
      one: 'عنصر واحد',
      zero: 'لا عناصر',
    );
    return '$_temp0';
  }

  @override
  String get settingsLanguageButton => 'English';

  @override
  String get settingsLanguageTooltip => 'التبديل إلى الإنجليزية';

  @override
  String get settingsDarkModeTooltip => 'التبديل إلى الوضع الداكن';

  @override
  String get settingsLightModeTooltip => 'التبديل إلى الوضع الفاتح';

  @override
  String settingsTextSizeTooltip(int percent) {
    return 'حجم النص: $percent٪ (انقر للتغيير)';
  }

  @override
  String get propertiesTitle => 'الخصائص';

  @override
  String get propertiesButton => 'الخصائص';

  @override
  String get propertiesNone => 'لا توجد خصائص قابلة للتعديل لهذا المكوّن.';

  @override
  String get directionLtrLabel => 'من اليسار إلى اليمين دائمًا';

  @override
  String get directionRtlLabel => 'من اليمين إلى اليسار دائمًا';

  @override
  String get groupFoundations => 'الأسس';

  @override
  String get groupActions => 'الإجراءات';

  @override
  String get groupForms => 'النماذج والمدخلات';

  @override
  String get groupNavigation => 'التنقّل';

  @override
  String get groupContent => 'عرض المحتوى';

  @override
  String get groupFeedback => 'التنبيهات والرسائل';

  @override
  String get groupLoading => 'التحميل';

  @override
  String get pageColorsTitle => 'الألوان';

  @override
  String get pageColorsDescription =>
      'رموز ألوان SDGAColorScheme ولوحات الألوان الأساسية في الوضع الحالي.';

  @override
  String get pageTypographyTitle => 'الخطوط';

  @override
  String get pageTypographyDescription =>
      'مقاييس أنماط SDGATextStyles بخط IBM Plex Sans Arabic، مع نصوص تجريبية باللغتين.';

  @override
  String get pageShadowsTitle => 'الظلال';

  @override
  String get pageShadowsDescription =>
      'مستويات الارتفاع في SDGAShadows معروضةً على بطاقات.';

  @override
  String get pageIconsTitle => 'الأيقونات';

  @override
  String get pageIconsDescription =>
      'مجموعة مختارة من أيقونات sdga_icons بنمطيها الخطي والمصمت، مع الأحجام والألوان.';

  @override
  String get pageButtonsTitle => 'الأزرار';

  @override
  String get pageButtonsDescription =>
      'لتنفيذ إجراء. أزرار أساسية وثانوية وخفيفة وشفافة وأزرار حذف وأزرار عائمة.';

  @override
  String get pageChipsTitle => 'الشرائح';

  @override
  String get pageChipsDescription =>
      'عناصر مدمجة لتصفية الخيارات أو اختيارها أو إزالتها.';

  @override
  String get pageLinkTitle => 'الرابط';

  @override
  String get pageLinkDescription =>
      'للانتقال إلى صفحة أو مورد آخر، ضمن النص أو منفردًا.';

  @override
  String get pageCheckboxesTitle => 'مربعات الاختيار';

  @override
  String get pageCheckboxesDescription =>
      'لاختيار خيار أو أكثر، مع حالة الاختيار الجزئي.';

  @override
  String get pageRadioTitle => 'أزرار الاختيار';

  @override
  String get pageRadioDescription => 'لاختيار خيار واحد فقط من قائمة.';

  @override
  String get pageSwitchTitle => 'مفتاح التبديل';

  @override
  String get pageSwitchDescription => 'لتشغيل إعداد أو إيقافه مباشرةً.';

  @override
  String get pageSliderTitle => 'شريط التمرير';

  @override
  String get pageSliderDescription => 'لاختيار قيمة أو نطاق بسحب المقبض.';

  @override
  String get pageTextInputTitle => 'حقل النص';

  @override
  String get pageTextInputDescription =>
      'حقول نصية بسطر واحد أو أكثر، مع التسمية ونص المساعدة والخطأ والإضافات.';

  @override
  String get pageNumberInputTitle => 'حقل الأرقام';

  @override
  String get pageNumberInputDescription =>
      'حقل رقمي بأزرار زيادة ونقصان وحدود دنيا وعليا وأحجام مختلفة.';

  @override
  String get pageOtpInputTitle => 'حقل رمز التحقق';

  @override
  String get pageOtpInputDescription =>
      'خانة لكل رقم لرموز التحقق والأرقام السرية، مع التعبئة التلقائية واللصق وحالة الخطأ.';

  @override
  String get pageDropdownTitle => 'القائمة المنسدلة';

  @override
  String get pageDropdownDescription =>
      'لاختيار خيار أو أكثر من قائمة، مع بحث اختياري.';

  @override
  String get pageDatePickerTitle => 'منتقي التاريخ';

  @override
  String get pageDatePickerDescription =>
      'لاختيار تاريخ أو فترة زمنية، في مربع حوار أو ضمن الصفحة.';

  @override
  String get pageFileUploadTitle => 'رفع الملفات';

  @override
  String get pageFileUploadDescription =>
      'لإرفاق الملفات، مع عرض تقدّم الرفع والأخطاء.';

  @override
  String get pageFiltrationTitle => 'التصفية';

  @override
  String get pageFiltrationDescription =>
      'شريط ولوحة تصفية لتضييق نتائج القوائم الطويلة.';

  @override
  String get pageRatingTitle => 'التقييم';

  @override
  String get pageRatingDescription => 'لعرض تقييم بالنجوم أو جمعه.';

  @override
  String get pageAppBarTitle => 'شريط التطبيق';

  @override
  String get pageAppBarDescription =>
      'الشريط العلوي الذي يضم العنوان وأزرار التنقّل والإجراءات.';

  @override
  String get pageDrawerTitle => 'القائمة الجانبية';

  @override
  String get pageDrawerDescription =>
      'قائمة جانبية للأقسام الرئيسية في التطبيق.';

  @override
  String get pageNavigationBarTitle => 'شريط التنقّل';

  @override
  String get pageNavigationBarDescription =>
      'تنقّل سفلي بين الوجهات الرئيسية في التطبيق.';

  @override
  String get pageTabsTitle => 'علامات التبويب';

  @override
  String get pageTabsDescription => 'للتبديل بين عروض مترابطة في الصفحة نفسها.';

  @override
  String get pageMenuTitle => 'القائمة';

  @override
  String get pageMenuDescription => 'قائمة إجراءات تُفتح من زر.';

  @override
  String get pagePaginationTitle => 'ترقيم الصفحات';

  @override
  String get pagePaginationDescription => 'للتنقّل بين صفحات النتائج.';

  @override
  String get pageStepperTitle => 'خطوات المراحل';

  @override
  String get pageStepperDescription => 'يعرض التقدّم عبر خطوات عملية ما.';

  @override
  String get pageRadialStepperTitle => 'مؤشر الخطوات الدائري';

  @override
  String get pageRadialStepperDescription =>
      'عدّاد خطوات دائري مدمج للعمليات متعددة المراحل.';

  @override
  String get pageAccordionsTitle => 'الأقسام القابلة للطي';

  @override
  String get pageAccordionsDescription =>
      'أقسام تتوسّع لإظهار المحتوى وإخفائه.';

  @override
  String get pageAmountTitle => 'المبلغ';

  @override
  String get pageAmountDescription =>
      'مبلغ بالريال السعودي مع رمز الريال الجديد.';

  @override
  String get pageAvatarsTitle => 'الصور الرمزية';

  @override
  String get pageAvatarsDescription =>
      'تمثيل شخص أو جهة بصورة أو أحرف أولى أو أيقونة، منفردة أو ضمن مجموعة.';

  @override
  String get pageBadgeTitle => 'الشارة';

  @override
  String get pageBadgeDescription => 'عدد صغير أو نقطة حالة فوق عنصر آخر.';

  @override
  String get pageCardsTitle => 'البطاقات';

  @override
  String get pageCardsDescription =>
      'تجمع المحتوى والإجراءات المترابطة في حاوية واحدة.';

  @override
  String get pageCarouselTitle => 'العرض الدوّار';

  @override
  String get pageCarouselDescription =>
      'لتصفّح الصور أو المحتوى بالتمرير، مع أسهم ومؤشرات.';

  @override
  String get pageContentSwitchersTitle => 'مبدّل المحتوى';

  @override
  String get pageContentSwitchersDescription =>
      'للتبديل بين طرق عرض مختلفة للمحتوى نفسه.';

  @override
  String get pageListTitle => 'القائمة النصية';

  @override
  String get pageListDescription =>
      'صفوف من النصوص مع أيقونات وعناصر تحكّم وإجراءات اختيارية.';

  @override
  String get pageTagsTitle => 'الوسوم';

  @override
  String get pageTagsDescription =>
      'لتسمية العناصر أو تصنيفها أو إظهار حالتها.';

  @override
  String get pageTooltipTitle => 'التلميح';

  @override
  String get pageTooltipDescription =>
      'إرشاد قصير يظهر عند التمرير أو التركيز أو الضغط المطوّل.';

  @override
  String get pageBannersTitle => 'اللافتات';

  @override
  String get pageBannersDescription => 'رسالة بارزة في أعلى الصفحة.';

  @override
  String get pageInlineAlertTitle => 'التنبيه المضمّن';

  @override
  String get pageInlineAlertDescription => 'رسالة سياقية ضمن المحتوى.';

  @override
  String get pageNotificationToastTitle => 'الإشعار المنبثق';

  @override
  String get pageNotificationToastDescription =>
      'رسالة قصيرة تظهر فوق المحتوى.';

  @override
  String get pageModalsTitle => 'النوافذ المنبثقة';

  @override
  String get pageModalsDescription =>
      'مربعات حوار ولوحات سفلية تتطلّب انتباه المستخدم.';

  @override
  String get pageSpinnersTitle => 'مؤشرات التحميل';

  @override
  String get pageSpinnersDescription => 'مؤشر تحميل لمدة غير محددة.';

  @override
  String get pageProgressBarsTitle => 'شريط التقدّم';

  @override
  String get pageProgressBarsDescription =>
      'تقدّم مهمة بشكل خطي، محدد أو غير محدد.';

  @override
  String get pageCircularProgressBarTitle => 'شريط التقدّم الدائري';

  @override
  String get pageCircularProgressBarDescription =>
      'تقدّم مهمة بشكل دائري مع النسبة المئوية.';

  @override
  String get pageSkeletonTitle => 'الهيكل المؤقت';

  @override
  String get pageSkeletonDescription =>
      'عناصر مؤقتة تُظهر تخطيط الصفحة أثناء تحميل المحتوى.';

  @override
  String get propRequestFocus => 'نقل التركيز إلى المكوّن';

  @override
  String get propStyle => 'النمط';

  @override
  String get propSize => 'الحجم';

  @override
  String get propColor => 'اللون';

  @override
  String get propType => 'النوع';

  @override
  String get propDisabled => 'معطّل';

  @override
  String get propRounded => 'حواف دائرية';

  @override
  String get propLeadingIcon => 'أيقونة في البداية';

  @override
  String get propTrailingIcon => 'أيقونة في النهاية';

  @override
  String get propIcon => 'الأيقونة';

  @override
  String get propLabel => 'التسمية';

  @override
  String get propTitle => 'العنوان';

  @override
  String get propDescription => 'الوصف';

  @override
  String get propHelperText => 'نص المساعدة';

  @override
  String get propError => 'رسالة خطأ';

  @override
  String get propRequired => 'إلزامي';

  @override
  String get propValue => 'القيمة';

  @override
  String get propSelected => 'محدَّد';

  @override
  String get propAnimation => 'الحركة';

  @override
  String get propOrientation => 'الاتجاه';

  @override
  String get propCount => 'العدد';

  @override
  String get propActions => 'الإجراءات';

  @override
  String get propCloseButton => 'زر الإغلاق';

  @override
  String get propOnColor => 'على خلفية ملوّنة';

  @override
  String get optExtraSmall => 'صغير جدًا';

  @override
  String get optSmall => 'صغير';

  @override
  String get optMedium => 'متوسط';

  @override
  String get optLarge => 'كبير';

  @override
  String get optExtraLarge => 'كبير جدًا';

  @override
  String get optNeutral => 'محايد';

  @override
  String get optBrand => 'الهوية';

  @override
  String get optOnColor => 'على لون';

  @override
  String get optInfo => 'معلومات';

  @override
  String get optSuccess => 'نجاح';

  @override
  String get optWarning => 'تحذير';

  @override
  String get optError => 'خطأ';

  @override
  String get optHorizontal => 'أفقي';

  @override
  String get optVertical => 'عمودي';

  @override
  String get optDefault => 'افتراضي';

  @override
  String get optNone => 'بلا';

  @override
  String get optPrimary => 'أساسي';

  @override
  String get optSecondary => 'ثانوي';

  @override
  String get cityRiyadh => 'الرياض';

  @override
  String get cityJeddah => 'جدة';

  @override
  String get cityMakkah => 'مكة المكرمة';

  @override
  String get cityMadinah => 'المدينة المنورة';

  @override
  String get cityDammam => 'الدمام';

  @override
  String get cityAbha => 'أبها';

  @override
  String get cityTabuk => 'تبوك';

  @override
  String get cityAlUla => 'العُلا';

  @override
  String get demoPersonName => 'سارة القحطاني';

  @override
  String get demoPersonInitials => 'س ق';

  @override
  String get demoPersonEmail => 'sara@example.sa';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get settings => 'الإعدادات';

  @override
  String get ok => 'حسنًا';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get save => 'حفظ';

  @override
  String get reset => 'إعادة تعيين';

  @override
  String get learnMore => 'اعرف المزيد';

  @override
  String get arabicNameLabel => 'الاسم الكامل (بالعربية)';

  @override
  String get arabicNameHelper => 'تُفتح لوحة المفاتيح بالعربية عند توفرها';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get emailHelper => 'تُفتح لوحة المفاتيح بالإنجليزية عند توفرها';

  @override
  String get amountLabel => 'المبلغ';

  @override
  String get amountHelper =>
      'يُحدَّد المبلغ بالكامل عند الانتقال إلى الحقل بمفتاح Tab';

  @override
  String get nationalIdLabel => 'رقم الهوية الوطنية';

  @override
  String get nationalIdHint => '10 أرقام';

  @override
  String get nationalIdRequired => 'رقم الهوية الوطنية مطلوب';

  @override
  String get nationalIdInvalid => 'أدخل 10 أرقام تبدأ بـ 1 أو 2';

  @override
  String get nationalIdFormatTitle => 'صيغة رقم الهوية الوطنية';

  @override
  String get nationalIdFormatBody =>
      'يبدأ رقم هوية المواطن بالرقم 1، ويبدأ رقم هوية المقيم بالرقم 2، ويتكوّن كلاهما من 10 أرقام.';

  @override
  String get validate => 'تحقّق';

  @override
  String get dropdownKeyboardHint =>
      'لوحة المفاتيح: استخدم مفاتيح الأسهم لتمييز خيار، وEnter لاختياره، وEsc لإغلاق القائمة. اكتب لتصفية الخيارات عند تفعيل البحث.';

  @override
  String get radioKeyboardHint => 'استخدم مفاتيح الأسهم للتنقل بين الخيارات';

  @override
  String get tooltipWideBody =>
      'تستخدم هذه الفقاعة القيود لتتسع حتى 320 بكسل قبل التفاف النص';

  @override
  String get openDialog => 'فتح مربع الحوار';

  @override
  String get deleteFileTitle => 'حذف الملف؟';

  @override
  String get deleteFileContent =>
      'سيُحذف هذا الملف نهائيًا من مستنداتك. لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get controlsReadOnly => 'للقراءة فقط';

  @override
  String get controlsWithLabel => 'مع تسمية';

  @override
  String get controlsAlertMessage => 'رسالة تنبيه';

  @override
  String get controlsAlertType => 'نوع التنبيه';

  @override
  String get controlsLabelSection => 'التسمية والرسائل';

  @override
  String get controlsStateSection => 'الحالة';

  @override
  String get controlsLongLabel => 'تسمية طويلة';

  @override
  String get buttonsTypeButton => 'زر';

  @override
  String get buttonsTypeIcon => 'أيقونة فقط';

  @override
  String get buttonsTypeDestructive => 'زر حذف';

  @override
  String get buttonsTypeDestructiveIcon => 'أيقونة حذف';

  @override
  String get buttonsTypeMenu => 'زر قائمة';

  @override
  String get buttonsTypeFab => 'زر عائم';

  @override
  String get buttonsTypeClose => 'زر إغلاق';

  @override
  String get buttonsStylePrimaryBrand => 'أساسي (الهوية)';

  @override
  String get buttonsStylePrimaryNeutral => 'أساسي (محايد)';

  @override
  String get buttonsStyleSecondaryOutline => 'ثانوي بإطار';

  @override
  String get buttonsStyleSubtle => 'خفيف';

  @override
  String get buttonsStyleTransparent => 'شفاف';

  @override
  String get buttonsLabel => 'إرسال';

  @override
  String get buttonsLongText => 'إرسال الطلب والانتقال إلى خطوة المراجعة';

  @override
  String get buttonsMenuLabel => 'خيارات';

  @override
  String get buttonsFabLabel => 'طلب جديد';

  @override
  String get buttonsShowLabel => 'مع تسمية';

  @override
  String get buttonsSingleLine => 'سطر واحد (maxLines: 1)';

  @override
  String get buttonsLoading => 'قيد التحميل';

  @override
  String get buttonsAllStyles => 'عرض جميع الأنماط';

  @override
  String get buttonsShare => 'مشاركة';

  @override
  String get chipsBehavior => 'السلوك';

  @override
  String get chipsBehaviorFilter => 'تصفية';

  @override
  String get chipsBehaviorAction => 'إجراء';

  @override
  String get chipsBehaviorRemovable => 'قابلة للإزالة';

  @override
  String get chipsBehaviorStatic => 'ثابتة';

  @override
  String get chipsBehaviorHint =>
      'تُبدّل شرائح التصفية حالة الاختيار، وتنفّذ شرائح الإجراء أمرًا، أما الشرائح القابلة للإزالة فلا تستجيب إلا لزر الحذف.';

  @override
  String chipsSelectedCities(String cities) {
    return 'المحدَّد: $cities';
  }

  @override
  String get chipsNoneSelected => 'لم يُحدَّد شيء';

  @override
  String chipsLastPressed(String city) {
    return 'آخر شريحة نُقرت: $city';
  }

  @override
  String get linkText => 'زيارة مركز المساعدة';

  @override
  String get linkLongText =>
      'اطّلع على الشروط والأحكام الكاملة لاتفاقية الخدمة';

  @override
  String get linkInline => 'ضمن النص';

  @override
  String get linkVisited => 'تمت زيارته';

  @override
  String get linkSentenceBefore => 'لست متأكدًا من الخطوة التالية؟ ';

  @override
  String get linkSentenceAfter => ' للاطلاع على الأدلة خطوة بخطوة.';

  @override
  String get linkInSentence => 'عرضه ضمن جملة';

  @override
  String get checkboxesLabel => 'الاشتراك في النشرة البريدية';

  @override
  String get checkboxesHelper =>
      'نرسل رسالة واحدة شهريًا تتضمن آخر تحديثات الخدمة.';

  @override
  String get checkboxesAlert => 'يجب الموافقة على الشروط للمتابعة';

  @override
  String get checkboxesIndeterminate => 'اختيار جزئي';

  @override
  String get checkboxesGroup => 'مجموعة مع «تحديد الكل»';

  @override
  String get checkboxesSelectAll => 'جميع المدن';

  @override
  String get radioLabel => 'التوصيل إلى عنواني الوطني';

  @override
  String get radioHelper => 'عنوانك المسجّل في خدمة العنوان الوطني.';

  @override
  String get radioAlert => 'اختر طريقة التوصيل';

  @override
  String get radioGroup => 'مجموعة (التنقّل بلوحة المفاتيح)';

  @override
  String get radioGroupTitle => 'مدينة الاستلام';

  @override
  String get switchLabel => 'تفعيل الإشعارات';

  @override
  String get switchHelper => 'تصلك رسالة عند تغيّر حالة طلبك.';

  @override
  String get switchAlert => 'الإشعارات متوقفة على هذا الجهاز';

  @override
  String get switchTrailing => 'المفتاح في النهاية';

  @override
  String get switchOn => 'مفعّل';

  @override
  String get switchOff => 'متوقف';

  @override
  String get sliderVolume => 'مستوى الصوت';

  @override
  String get sliderVolumeHelper => 'يُطبَّق على جميع أجهزتك';

  @override
  String get sliderPriceRange => 'نطاق السعر';

  @override
  String get sliderPriceHelper => 'اسحب أيًّا من المقبضين';

  @override
  String get sliderRange => 'نطاق (مقبضان)';

  @override
  String get sliderDiscrete => 'بخطوات من 10';

  @override
  String get sliderShowValue => 'إظهار القيمة';

  @override
  String sliderPercent(String value) {
    return '$value٪';
  }

  @override
  String get ratingBrandColors => 'ألوان الهوية';

  @override
  String get ratingFractions => 'أنصاف النجوم';

  @override
  String get ratingInteractive => 'قابل للتفاعل';

  @override
  String ratingValue(String value) {
    return '$value من 5';
  }

  @override
  String get ratingPrompt => 'كيف كانت تجربتك؟';

  @override
  String get ratingKeyboardHint =>
      'تغيّر مفاتيح الأسهم التقييم عند التركيز عليه.';

  @override
  String get numberStyleLighter => 'أفتح';

  @override
  String get numberStyleDarker => 'أغمق';

  @override
  String get numberMode => 'نوع الأرقام';

  @override
  String get numberModeInteger => 'أعداد صحيحة';

  @override
  String get numberModeDecimal => 'منزلتان عشريتان';

  @override
  String get numberBounds => 'الحدود (من 0 إلى 10)';

  @override
  String get numberButtons => 'أزرار الزيادة والنقصان';

  @override
  String get numberButtonStyle => 'نمط الأزرار';

  @override
  String get numberButtonSolid => 'مصمت';

  @override
  String get numberButtonSubtle => 'خفيف';

  @override
  String get numberQuantity => 'الكمية';

  @override
  String get numberBetween => 'من 0 إلى 10';

  @override
  String get numberAny => 'أي رقم';

  @override
  String get numberInvalid => 'أدخل كمية صحيحة';

  @override
  String numberValue(String value) {
    return 'القيمة: $value';
  }

  @override
  String get numberEmpty => 'فارغ';

  @override
  String get numberKeyboardHint =>
      'يغيّر السهمان لأعلى ولأسفل القيمة، واضغط مطوّلًا على الزر للتكرار.';

  @override
  String get numberFormSection => 'ضمن نموذج';

  @override
  String get numberGuests => 'عدد الضيوف';

  @override
  String get numberGuestsHelper => 'من 1 إلى 8 ضيوف';

  @override
  String get numberGuestsRequired => 'أدخل عدد الضيوف';

  @override
  String get numberSubmit => 'إرسال';

  @override
  String numberSubmitted(String count) {
    return 'تم إرسال عدد الضيوف: $count';
  }

  @override
  String get inputStyleDefault => 'افتراضي';

  @override
  String get inputStyleLighter => 'أفتح';

  @override
  String get inputStyleDarker => 'أغمق';

  @override
  String get inputSectionState => 'الحالة';

  @override
  String get inputSectionLabel => 'التسمية';

  @override
  String get inputSectionContent => 'المحتوى';

  @override
  String get inputSectionAffixes => 'البادئة واللاحقة';

  @override
  String get inputReadOnly => 'للقراءة فقط';

  @override
  String get inputShowLabel => 'إظهار التسمية';

  @override
  String get inputLargeLabel => 'تسمية كبيرة';

  @override
  String get inputSemiBoldLabel => 'تسمية بخط عريض';

  @override
  String get inputShowPlaceholder => 'إظهار النص التوضيحي';

  @override
  String get inputShowHelper => 'إظهار نص المساعدة';

  @override
  String get inputShowError => 'إظهار رسالة الخطأ';

  @override
  String get textInputExample => 'المثال';

  @override
  String get textInputExamplePlayground => 'تجربة حرة';

  @override
  String get textInputExampleKeyboard => 'لوحة المفاتيح والتحديد';

  @override
  String get textInputExampleValidation => 'التحقق من الإدخال';

  @override
  String get textInputMultiline => 'عدة أسطر';

  @override
  String get textInputLabel => 'الاسم الكامل';

  @override
  String get textInputHint => 'مثال: محمد';

  @override
  String get textInputHelper => 'كما هو مكتوب في الهوية الوطنية';

  @override
  String get textInputError => 'أدخل اسمك الكامل';

  @override
  String get textInputPrefix => 'البادئة';

  @override
  String get textInputSuffix => 'اللاحقة';

  @override
  String get textInputPrefixIcon => 'أيقونة البادئة';

  @override
  String get textInputSuffixIcon => 'أيقونة اللاحقة';

  @override
  String get textInputAffixText => 'نص';

  @override
  String get textInputAffixDropdown => 'قائمة منسدلة';

  @override
  String get textInputAffixTextSubtle => 'نص خفيف';

  @override
  String get textInputAffixDropdownSubtle => 'قائمة منسدلة خفيفة';

  @override
  String get textInputPrefixText => 'السيد';

  @override
  String get textInputSuffixText => 'العائلة';

  @override
  String get textInputTitleChoose => 'اللقب';

  @override
  String get textInputTitleMr => 'السيد';

  @override
  String get textInputTitleMrs => 'السيدة';

  @override
  String get textInputTitleDr => 'الدكتور';

  @override
  String get textInputTitleEng => 'المهندس';

  @override
  String get textInputRelation => 'الصلة';

  @override
  String get textInputRelationSelf => 'نفسي';

  @override
  String get textInputRelationParent => 'أحد الوالدين';

  @override
  String get textInputRelationChild => 'ابن أو ابنة';

  @override
  String get textInputRelationSpouse => 'الزوج أو الزوجة';

  @override
  String get textInputDirectionNote =>
      'يُكتب الاسم العربي من اليمين إلى اليسار والبريد الإلكتروني من اليسار إلى اليمين دائمًا، أيًّا كانت لغة التطبيق.';

  @override
  String get textInputEmailHint => 'name@example.com';

  @override
  String get textInputValidationNote =>
      'اكتب رقم هوية ثم اضغط «تحقّق». تتضمن رسالة الخطأ رابط «اعرف المزيد» مخصّصًا.';

  @override
  String get dropdownLabel => 'المدينة';

  @override
  String get dropdownHint => 'اختر مدينة';

  @override
  String get dropdownHelper => 'مكان إقامتك الحالي';

  @override
  String get dropdownError => 'اختر مدينة واحدة على الأقل';

  @override
  String get dropdownLongHint => 'اختر خيارًا';

  @override
  String get dropdownLongLabel => 'الخيار';

  @override
  String dropdownOption(int number) {
    return 'الخيار $number';
  }

  @override
  String get dropdownItems => 'العناصر';

  @override
  String get dropdownItemsCities => 'المدن';

  @override
  String get dropdownItemsLong => '10,000 خيار';

  @override
  String get dropdownMultiselect => 'اختيار متعدد';

  @override
  String get dropdownClearButton => 'زر المسح';

  @override
  String get dropdownSearch => 'البحث';

  @override
  String get datePickerMode => 'المنتقي';

  @override
  String get datePickerModeCalendar => 'التقويم';

  @override
  String get datePickerModeYear => 'السنة';

  @override
  String get datePickerModeWheel => 'عجلة التاريخ';

  @override
  String get datePickerModeTimer => 'المؤقت';

  @override
  String get datePickerModeDialog => 'نافذة التاريخ';

  @override
  String get datePickerModeRangeDialog => 'نافذة الفترة';

  @override
  String get datePickerModeField => 'حقل التاريخ';

  @override
  String get datePickerFieldLabel => 'تاريخ الموعد';

  @override
  String get datePickerFieldHelper => 'اضغط على الحقل لفتح منتقي التاريخ';

  @override
  String get datePickerFieldRequired => 'الرجاء اختيار التاريخ';

  @override
  String get datePickerFieldSubmit => 'إرسال';

  @override
  String get datePickerHijri => 'التقويم الهجري';

  @override
  String get datePickerWheelMode => 'نمط العجلة';

  @override
  String get datePickerWheelTime => 'الوقت';

  @override
  String get datePickerWheelDate => 'التاريخ';

  @override
  String get datePickerWheelDateAndTime => 'التاريخ والوقت';

  @override
  String get datePickerWheelMonthYear => 'الشهر والسنة';

  @override
  String get datePickerTimerMode => 'نمط المؤقت';

  @override
  String get datePickerTimerHm => 'الساعات والدقائق';

  @override
  String get datePickerTimerMs => 'الدقائق والثواني';

  @override
  String get datePickerTimerHms => 'الساعات والدقائق والثواني';

  @override
  String get datePickerEntryMode => 'طريقة الإدخال';

  @override
  String get datePickerEntryCalendar => 'التقويم';

  @override
  String get datePickerEntryInput => 'الكتابة';

  @override
  String get datePickerEntryCalendarOnly => 'التقويم فقط';

  @override
  String get datePickerEntryInputOnly => 'الكتابة فقط';

  @override
  String datePickerSelected(String date) {
    return 'المحدد: $date';
  }

  @override
  String datePickerGregorianValue(String date) {
    return 'الميلادي: $date';
  }

  @override
  String datePickerHijriValue(String date) {
    return 'الهجري: $date';
  }

  @override
  String datePickerDuration(String duration) {
    return 'المدة: $duration';
  }

  @override
  String get datePickerNoRange => 'لم تُحدَّد فترة';

  @override
  String datePickerRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get datePickerOpenGregorian => 'ميلادي';

  @override
  String get datePickerOpenHijri => 'هجري';

  @override
  String get fileUploadType => 'الملفات';

  @override
  String get fileUploadSingle => 'ملف واحد';

  @override
  String get fileUploadMultiple => 'عدة ملفات';

  @override
  String get fileUploadStatus => 'حالة الملف النموذجي';

  @override
  String get fileUploadStatusSuccess => 'مرفوع';

  @override
  String get fileUploadStatusUploading => 'جارٍ الرفع';

  @override
  String get fileUploadStatusError => 'فشل الرفع';

  @override
  String get fileUploadShowProgress => 'إظهار تقدّم الرفع';

  @override
  String get fileUploadHasFile => 'ملف نموذجي';

  @override
  String get fileUploadSimulate => 'محاكاة رفع ملف';

  @override
  String get fileUploadSimulateHint =>
      'يضيف ملفًا ويعرض تقدّم رفعه. يفشل رفع كل ملف ثالث، ويلغي زر الإغلاق الرفع الجاري.';

  @override
  String get fileUploadLabel => 'المستندات الداعمة';

  @override
  String get fileUploadHelper =>
      'بحد أقصى 2 ميجابايت للملف، بصيغة JPG أو PNG أو PDF.';

  @override
  String get fileUploadSampleName => 'صورة-الهوية.png';

  @override
  String fileUploadDocumentName(int number) {
    return 'مستند-$number.pdf';
  }

  @override
  String get fileUploadSampleError => 'حجم الملف أكبر من 2 ميجابايت.';

  @override
  String get fileUploadConnectionError => 'انقطع الاتصال. ارفع الملف مرة أخرى.';

  @override
  String get filtrationPlacement => 'المحاذاة';

  @override
  String get filtrationPlacementStart => 'البداية';

  @override
  String get filtrationPlacementCenter => 'الوسط';

  @override
  String get filtrationPlacementEnd => 'النهاية';

  @override
  String get filtrationPresentation => 'لوحة التصفية';

  @override
  String get filtrationPresentationAutomatic => 'تلقائية';

  @override
  String get filtrationPresentationSheet => 'لوحة سفلية';

  @override
  String get filtrationPresentationAnchored => 'بجانب الزر';

  @override
  String get filtrationSearchField => 'حقل البحث';

  @override
  String get filtrationCollapse => 'طيّ القوائم الطويلة';

  @override
  String get filtrationInlinePanel => 'اللوحة ضمن الصفحة';

  @override
  String get filtrationInlinePanelHint =>
      'تعرض اللوحة ضمن تخطيط الصفحة، كما في عمود جانبي على الجهاز اللوحي.';

  @override
  String get filtrationTitle => 'عوامل التصفية';

  @override
  String filtrationApply(int count) {
    return 'عرض النتائج ($count)';
  }

  @override
  String get filtrationClear => 'مسح الكل';

  @override
  String get filtrationCity => 'المدينة';

  @override
  String filtrationSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محددة',
      many: '$count محددة',
      few: '$count محددة',
      two: 'محددتان',
      one: 'محددة واحدة',
      zero: 'لم يُحدَّد شيء',
    );
    return '$_temp0';
  }

  @override
  String get filtrationSearchHint => 'ابحث عن مدينة';

  @override
  String get filtrationSort => 'الترتيب حسب';

  @override
  String get filtrationSortNewest => 'الأحدث';

  @override
  String get filtrationSortOldest => 'الأقدم';

  @override
  String get filtrationSortMostViewed => 'الأكثر مشاهدة';

  @override
  String get filtrationStatus => 'حالة الطلب';

  @override
  String get filtrationStatusOpen => 'مفتوح';

  @override
  String get filtrationStatusInReview => 'قيد المراجعة';

  @override
  String get filtrationStatusClosed => 'مغلق';

  @override
  String get filtrationTopics => 'المواضيع';

  @override
  String get filtrationTopicHealth => 'الصحة';

  @override
  String get filtrationTopicEducation => 'التعليم';

  @override
  String get filtrationTopicTransport => 'النقل';

  @override
  String get filtrationTopicHousing => 'الإسكان';

  @override
  String get filtrationScore => 'مؤشر الرضا';

  @override
  String filtrationScoreChip(int start, int end) {
    return 'الرضا $start–$end';
  }

  @override
  String get filtrationPrice => 'الرسوم';

  @override
  String get filtrationPriceMin => 'الحد الأدنى';

  @override
  String get filtrationPriceMax => 'الحد الأعلى';

  @override
  String get filtrationDate => 'التاريخ';

  @override
  String get filtrationRating => 'التقييم';

  @override
  String get filtrationRatingHighest => 'الأعلى تقييمًا';

  @override
  String get filtrationRatingLowest => 'الأقل تقييمًا';

  @override
  String get filtrationStars => 'الحد الأدنى للنجوم';

  @override
  String filtrationStarsChip(int count) {
    return '$count+ نجوم';
  }

  @override
  String filtrationRemove(String filter) {
    return 'إزالة $filter';
  }

  @override
  String get serviceStepPersonalTitle => 'البيانات الشخصية';

  @override
  String get serviceStepPersonalDescription => 'الاسم ورقم الهوية';

  @override
  String get serviceStepAddressTitle => 'العنوان';

  @override
  String get serviceStepAddressDescription => 'عنوان توصيل البطاقة';

  @override
  String get serviceStepDocumentsTitle => 'المستندات';

  @override
  String get serviceStepDocumentsDescription => 'إرفاق المستندات المطلوبة';

  @override
  String get serviceStepPaymentTitle => 'الدفع';

  @override
  String get serviceStepPaymentDescription => 'سداد رسوم الخدمة';

  @override
  String get serviceStepReviewTitle => 'المراجعة';

  @override
  String get serviceStepReviewDescription => 'التحقق من الطلب وإرساله';

  @override
  String get serviceStepDoneTitle => 'التأكيد';

  @override
  String get serviceStepDoneDescription => 'استلام رقم الطلب';

  @override
  String get stepBack => 'السابق';

  @override
  String get stepNext => 'التالي';

  @override
  String get propSteps => 'عدد الخطوات';

  @override
  String get propInteractive => 'قابل للتفاعل';

  @override
  String get demoScreenTitle => 'خدماتي';

  @override
  String get demoScreenSubtitle => 'آخر تحديث اليوم';

  @override
  String get demoScreenBody => 'محتوى الصفحة';

  @override
  String get demoBack => 'رجوع';

  @override
  String get demoSearch => 'بحث';

  @override
  String get demoNotifications => 'الإشعارات';

  @override
  String get demoHome => 'الرئيسية';

  @override
  String get demoServices => 'الخدمات';

  @override
  String get demoPayments => 'المدفوعات';

  @override
  String get demoMessages => 'الرسائل';

  @override
  String get demoHelp => 'المساعدة';

  @override
  String get demoMore => 'المزيد';

  @override
  String get appBarTypeMain => 'رئيسي';

  @override
  String get appBarShowLeading => 'زر الرجوع';

  @override
  String get appBarImplyLeading => 'زر بداية تلقائي';

  @override
  String get appBarImplyLeadingHint =>
      'يُظهر زر القائمة الجانبية عند عدم وجود زر رجوع ووجود قائمة جانبية في الشاشة.';

  @override
  String get appBarStartDrawer => 'قائمة جانبية';

  @override
  String get appBarSubtitle => 'العنوان الفرعي';

  @override
  String get appBarActionsCount => 'عدد الإجراءات';

  @override
  String get appBarTabBar => 'شريط علامات التبويب';

  @override
  String get appBarEndDrawer => 'قائمة جانبية في النهاية';

  @override
  String get appBarImplyActions => 'زر إجراءات تلقائي';

  @override
  String get appBarImplyActionsHint =>
      'عند وجود قائمة جانبية في النهاية دون إجراءات، يضيف شريط التطبيق زرًا لفتحها، ويظهر على اليسار في الواجهة العربية.';

  @override
  String get appBarBodyHint =>
      'شريط التطبيق في الأعلى تفاعلي، ويمكنك تعديله من الخصائص.';

  @override
  String get appBarTabAll => 'الكل';

  @override
  String get appBarTabActive => 'النشطة';

  @override
  String get appBarTabClosed => 'المغلقة';

  @override
  String get drawerShowHeader => 'الترويسة';

  @override
  String get drawerShowIcons => 'الأيقونات';

  @override
  String get drawerOverlay => 'شفافية فوق المحتوى';

  @override
  String get drawerOpen => 'فتح القائمة الجانبية';

  @override
  String get drawerVerified => 'موثّق';

  @override
  String get drawerAccount => 'الحساب والمساعدة';

  @override
  String get drawerPassports => 'الجوازات';

  @override
  String get drawerLicences => 'رخص القيادة';

  @override
  String get drawerVehicles => 'المركبات';

  @override
  String get drawerBodyHint =>
      'افتح القائمة الجانبية من زر القائمة أو من الزر أدناه.';

  @override
  String get navBarBadge => 'شارة';

  @override
  String get navBarDisableItem => 'تعطيل «المدفوعات»';

  @override
  String get navBarItemCount => 'عدد العناصر';

  @override
  String navBarSelected(Object page) {
    return 'أنت الآن في «$page»';
  }

  @override
  String get tabsOverview => 'نظرة عامة';

  @override
  String get tabsServices => 'الخدمات';

  @override
  String get tabsRequests => 'الطلبات';

  @override
  String get tabsPayments => 'المدفوعات';

  @override
  String get tabsSupport => 'الدعم';

  @override
  String get tabsShowIcons => 'الأيقونات';

  @override
  String get tabsShowDivider => 'الخط الفاصل السفلي';

  @override
  String get tabsDisableOne => 'تعطيل «الطلبات»';

  @override
  String tabsContent(Object tab) {
    return 'محتوى «$tab»';
  }

  @override
  String get menuOpen => 'فتح القائمة';

  @override
  String get menuTrigger => 'زر الفتح';

  @override
  String get menuTriggerIcon => 'زر أيقونة';

  @override
  String get menuTriggerButton => 'زر بنص';

  @override
  String get menuLeadingIcons => 'أيقونات في البداية';

  @override
  String get menuGroupFile => 'الملف';

  @override
  String get menuGroupNotify => 'إشعاري عبر';

  @override
  String get menuGroupStatus => 'حالة الطلب';

  @override
  String get menuEdit => 'إعادة التسمية';

  @override
  String get menuDownload => 'تنزيل';

  @override
  String get menuArchived => 'أرشفة (غير متاحة)';

  @override
  String get menuEmail => 'البريد الإلكتروني';

  @override
  String get menuSms => 'رسالة نصية';

  @override
  String get menuApp => 'إشعار التطبيق';

  @override
  String get menuStatusDraft => 'مسودة';

  @override
  String get menuStatusReview => 'قيد المراجعة';

  @override
  String get menuStatusApproved => 'مقبول';

  @override
  String get menuStatusAction => 'بحاجة إلى إجراء';

  @override
  String get menuStatusRejected => 'مرفوض';

  @override
  String get menuStatusLabel => 'الحالة';

  @override
  String get menuHint =>
      'لوحة المفاتيح: تنقّل بين العناصر بمفاتيح الأسهم، واختر بمفتاح Enter، وأغلق بمفتاح Esc.';

  @override
  String get paginationTotal => 'عدد الصفحات';

  @override
  String paginationStatus(int current, int total) {
    return 'الصفحة $current من $total';
  }

  @override
  String get stepperStyleCircle => 'دائرة';

  @override
  String get stepperStyleDot => 'نقطة';

  @override
  String get stepperShowTitle => 'العناوين';

  @override
  String get stepperShowDescription => 'الأوصاف';

  @override
  String get stepperAnimations => 'الحركة';

  @override
  String get stepperCompletedSteps => 'إمكانية اختيار الخطوات المكتملة';

  @override
  String get stepperUpcomingSteps => 'إمكانية اختيار الخطوات القادمة';

  @override
  String radialStepperSizeOption(Object size, int diameter) {
    return '$size ($diameter بكسل)';
  }

  @override
  String get radialStepperShowCount => 'عدد الخطوات داخل الدائرة';

  @override
  String get radialStepperPrevious => 'الخطوة السابقة';

  @override
  String get radialStepperNext => 'الخطوة التالية';

  @override
  String radialStepperPreviousLabel(Object step) {
    return 'السابقة: $step';
  }

  @override
  String radialStepperNextLabel(Object step) {
    return 'التالية: $step';
  }

  @override
  String get carouselStyleDots => 'نقاط';

  @override
  String get carouselStyleArrows => 'أسهم';

  @override
  String get carouselStyleDotsOnly => 'نقاط فقط';

  @override
  String get carouselArrowStyle => 'نمط الأسهم';

  @override
  String get carouselArrowPrimary => 'أساسي';

  @override
  String get carouselArrowSubtle => 'خفيف';

  @override
  String get carouselArrowSize => 'حجم الأسهم';

  @override
  String get carouselDotSize => 'حجم النقاط';

  @override
  String get carouselAutoPlay => 'تشغيل تلقائي';

  @override
  String get carouselLoop => 'تكرار من البداية';

  @override
  String get carouselSlideServices => 'الخدمات الرقمية';

  @override
  String get carouselSlideServicesBody => 'أكثر من 6,000 خدمة حكومية إلكترونية';

  @override
  String get carouselSlideData => 'البيانات المفتوحة';

  @override
  String get carouselSlideDataBody => 'مجموعات بيانات تنشرها الجهات الحكومية';

  @override
  String get carouselSlidePlatforms => 'المنصات الحكومية';

  @override
  String get carouselSlidePlatformsBody => 'حساب واحد لجميع المنصات';

  @override
  String get carouselSlideAccess => 'إمكانية الوصول';

  @override
  String get carouselSlideAccessBody => 'خدمات في متناول الجميع';

  @override
  String get accordionsIconPosition => 'موضع الأيقونة';

  @override
  String get accordionsIconStart => 'البداية';

  @override
  String get accordionsIconEnd => 'النهاية';

  @override
  String get accordionsFlush => 'بلا هوامش جانبية';

  @override
  String get accordionsFlushEnd => 'بلا هامش في النهاية';

  @override
  String get accordionsDisableLast => 'تعطيل العنصر الأخير';

  @override
  String get accordionsQ1 => 'كيف أجدّد هويتي الوطنية؟';

  @override
  String get accordionsA1 =>
      'سجّل الدخول إلى بوابة الخدمات الحكومية، واختر «تجديد الهوية الوطنية»، ثم أكّد بياناتك وادفع الرسوم. تصلك البطاقة الجديدة على عنوانك الوطني.';

  @override
  String get accordionsQ2 => 'كم تستغرق معالجة الطلب؟';

  @override
  String get accordionsA2 =>
      'تُعالَج معظم الطلبات خلال ثلاثة أيام عمل، ويمكنك متابعة حالة طلبك من لوحة التحكم في أي وقت.';

  @override
  String get accordionsQ3 => 'ما المستندات المطلوبة؟';

  @override
  String get accordionsA3 =>
      'هوية سارية، وصورة شخصية حديثة بخلفية بيضاء، وإثبات عنوان لبعض الخدمات.';

  @override
  String get accordionsQ4 => 'هل يمكن لشخص آخر التقديم نيابةً عني؟';

  @override
  String get accordionsA4 =>
      'نعم، بموجب وكالة إلكترونية سارية ومسجّلة في النظام.';

  @override
  String get accordionsQ5 => 'بمن أتواصل للمساعدة؟';

  @override
  String get accordionsA5 =>
      'اتصل بالرقم الموحّد 199099 أو راسلنا عبر مركز المساعدة.';

  @override
  String get avatarsTypeInitials => 'الأحرف الأولى';

  @override
  String get avatarsTypeIcon => 'أيقونة';

  @override
  String get avatarsTypeImage => 'صورة';

  @override
  String get avatarsSizeTiny => 'ضئيل';

  @override
  String get avatarsSizeHuge => 'ضخم';

  @override
  String get avatarsSquare => 'مربّع';

  @override
  String get avatarsGroup => 'مجموعة';

  @override
  String get avatarsStacked => 'متراكبة';

  @override
  String get avatarsGroupInitials => 'س ق,ع م,ن ح,ف خ,ر ع,م ع';

  @override
  String get badgeDot => 'نقطة';

  @override
  String get badgeNotifications => 'الإشعارات';

  @override
  String get badgeMessages => 'الرسائل';

  @override
  String get badgeAlone => 'منفردة';

  @override
  String get contentSwitchersScrollable => 'قابل للتمرير';

  @override
  String get contentSwitchersDay => 'يوم';

  @override
  String get contentSwitchersWeek => 'أسبوع';

  @override
  String get contentSwitchersMonth => 'شهر';

  @override
  String get contentSwitchersYear => 'سنة';

  @override
  String contentSwitchersShowing(Object item) {
    return 'المعروض: $item';
  }

  @override
  String get cardsTypeDefault => 'افتراضية';

  @override
  String get cardsTypeExpandable => 'قابلة للتوسيع';

  @override
  String get cardsTypeSelectable => 'قابلة للتحديد';

  @override
  String get cardsTypeSingleChoice => 'اختيار واحد';

  @override
  String get cardsLicenceCommercial => 'رخصة تجارية';

  @override
  String get cardsLicenceProfessional => 'رخصة مهنية';

  @override
  String get cardsLicenceIndustrial => 'رخصة صناعية للمصانع والورش الحرفية';

  @override
  String get cardsEffect => 'التأثير';

  @override
  String get cardsEffectShadow => 'ظل';

  @override
  String get cardsEffectStroke => 'حدّ';

  @override
  String get cardsEffectNone => 'بلا تأثير';

  @override
  String get cardsShowImage => 'صورة';

  @override
  String get cardsShowIcon => 'أيقونة';

  @override
  String get cardsShowTitle => 'العنوان';

  @override
  String get cardsShowDescription => 'الوصف';

  @override
  String get cardsShowCustomContent => 'محتوى مخصّص';

  @override
  String get cardsPrimaryAction => 'الإجراء الأساسي';

  @override
  String get cardsSecondaryAction => 'الإجراء الثانوي';

  @override
  String get cardsContentSection => 'المحتوى';

  @override
  String get cardsExpanded => 'موسّعة';

  @override
  String get cardsTitle => 'السجل التجاري';

  @override
  String get cardsDescription =>
      'أصدِر سجلك التجاري أو جدّده إلكترونيًا في دقائق.';

  @override
  String get cardsTagPopular => 'الأكثر طلبًا';

  @override
  String get cardsTagOnline => 'إلكترونية';

  @override
  String get cardsTagFree => 'مجانية';

  @override
  String cardsReviews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مراجعة',
      many: '$count مراجعة',
      few: '$count مراجعات',
      two: 'مراجعتان',
      one: 'مراجعة واحدة',
      zero: 'لا مراجعات',
    );
    return '$_temp0';
  }

  @override
  String get cardsApply => 'قدّم الآن';

  @override
  String get cardsDetails => 'التفاصيل';

  @override
  String get listTypeTile => 'عنصر قائمة';

  @override
  String get listTypeSwitch => 'مفتاح تبديل';

  @override
  String get listTypeRadio => 'زر اختيار';

  @override
  String get listTypeCheckbox => 'مربع اختيار';

  @override
  String get listTypeGroup => 'مجموعة في بطاقة';

  @override
  String get listTypeLongGroup => 'قائمة طويلة في بطاقة';

  @override
  String get listGroupTitle => 'التفضيلات';

  @override
  String get listShowDescription => 'الوصف';

  @override
  String get listChecked => 'محدَّد';

  @override
  String get listIndeterminate => 'تحديد جزئي';

  @override
  String get listTileTitle => 'إعدادات الحساب';

  @override
  String get listTileSubtitle => 'الاسم والبريد الإلكتروني وكلمة المرور';

  @override
  String get listSwitchTitle => 'إشعارات البريد الإلكتروني';

  @override
  String get listSwitchSubtitle => 'تلقَّ تحديثات حول طلباتك';

  @override
  String get listCheckboxTitle => 'أوافق على شروط الاستخدام';

  @override
  String get listCheckboxSubtitle => 'اقرأ الشروط قبل المتابعة';

  @override
  String get listRadioSubtitle => 'الفرع الرئيسي';

  @override
  String get tagsTypeTag => 'وسم';

  @override
  String get tagsTypeIcon => 'أيقونة فقط';

  @override
  String get tagsTypeStatus => 'حالة';

  @override
  String get tagsStatus => 'الحالة';

  @override
  String get tagsOutline => 'بحدود فقط';

  @override
  String get tagsStyleInverted => 'معكوس';

  @override
  String get tagsStyleSubtle => 'خفيف';

  @override
  String get tagsStyleGhost => 'شفاف';

  @override
  String get tagsLabel => 'جديد';

  @override
  String get tagsStatusDraft => 'مسودة';

  @override
  String get tagsStatusApproved => 'مقبول';

  @override
  String get tagsStatusRejected => 'مرفوض';

  @override
  String get tagsStatusPending => 'قيد الانتظار';

  @override
  String get tagsStatusInReview => 'قيد المراجعة';

  @override
  String get tagsFavorite => 'مفضّل';

  @override
  String get tooltipShow => 'إظهار التلميح';

  @override
  String get tooltipShowIcon => 'أيقونة';

  @override
  String get tooltipShowTitle => 'العنوان';

  @override
  String get tooltipShowBeak => 'سهم الإشارة';

  @override
  String get tooltipInverted => 'معكوس (داكن)';

  @override
  String get tooltipWide => 'فقاعة عريضة (حتى 320 بكسل)';

  @override
  String get tooltipPlacement => 'طريقة التموضع';

  @override
  String get tooltipPlacementAuto => 'الموضع المفضّل';

  @override
  String get tooltipPlacementBeside => 'بجانب العنصر';

  @override
  String get tooltipPreferredPosition => 'الموضع المفضّل';

  @override
  String get tooltipPositionTop => 'أعلى';

  @override
  String get tooltipPositionBottom => 'أسفل';

  @override
  String get tooltipPositionLeft => 'يسار';

  @override
  String get tooltipPositionRight => 'يمين';

  @override
  String get tooltipTitle => 'تحتاج إلى مساعدة؟';

  @override
  String get tooltipBody =>
      'يصل عرض التلميح إلى 240 بكسل، ويلتف النص الأطول على عدة أسطر.';

  @override
  String get tooltipHint => 'انقر على أيقونة لإظهار تلميحها.';

  @override
  String get alertPropDismissible => 'قابل للإغلاق';

  @override
  String get alertPropLongMessage => 'رسالة طويلة';

  @override
  String get alertPropLink => 'رابط';

  @override
  String get alertPropButton => 'زر';

  @override
  String get alertPropColoredBackground => 'خلفية ملوّنة';

  @override
  String get alertDismissed => 'أُغلقت الرسالة.';

  @override
  String get alertShowAgain => 'إظهار مجددًا';

  @override
  String get alertActionDetails => 'عرض التفاصيل';

  @override
  String get alertActionLater => 'ذكّرني لاحقًا';

  @override
  String get alertNeutralTitle => 'طلبك قيد المراجعة';

  @override
  String get alertNeutralHelper => 'سنُعلمك فور اتخاذ القرار بشأنه.';

  @override
  String get alertInfoTitle => 'يمكنك الآن متابعة طلبك إلكترونيًا';

  @override
  String get alertInfoHelper => 'افتح «طلباتي» لمعرفة كل خطوة وموعدها المتوقع.';

  @override
  String get alertSuccessTitle => 'تم إرسال طلبك بنجاح';

  @override
  String get alertSuccessHelper => 'رقم طلبك 4521، احتفظ به لمتابعة الطلب.';

  @override
  String get alertWarningTitle => 'تنتهي صلاحية هويتك الوطنية خلال 30 يومًا';

  @override
  String get alertWarningHelper =>
      'جدّدها قبل انتهائها لتتمكن من الاستمرار في استخدام الخدمات الحكومية.';

  @override
  String get alertErrorTitle => 'تعذّر التحقق من هويتك';

  @override
  String get alertErrorHelper =>
      'تأكّد من البيانات التي أدخلتها وحاول مرة أخرى.';

  @override
  String get bannersLeadText => 'تنبيه مهم:';

  @override
  String get bannersMessage =>
      'ستتوقف الخدمات الإلكترونية يوم الجمعة من الساعة 1 إلى 3 فجرًا لأعمال صيانة مجدولة.';

  @override
  String get bannersMessageMore =>
      'احفظ عملك قبل هذا الموعد، وستُعالَج الطلبات المقدَّمة أثناء الصيانة فور عودة الخدمات.';

  @override
  String get bannersButton => 'عرض الجدول';

  @override
  String get bannersPropLeadText => 'النص الافتتاحي';

  @override
  String get bannersLayoutHint =>
      'عندما يقل عرض الشاشة عن 600 بكسل، تنتقل إجراءات اللافتة أسفل الرسالة.';

  @override
  String get bannersShow => 'إظهار أعلى الشاشة';

  @override
  String get bannersPropCountdown => 'خط العد التنازلي';

  @override
  String get toastPropLayout => 'التخطيط';

  @override
  String get toastLayoutAuto => 'تلقائي (حسب عرض الشاشة)';

  @override
  String get toastLayoutDesktop => 'سطح المكتب';

  @override
  String get toastLayoutMobile => 'الجوال';

  @override
  String get toastShow => 'إظهار الإشعار';

  @override
  String get toastPropPosition => 'الموضع';

  @override
  String get toastPositionAuto => 'تلقائي (حسب عرض الشاشة)';

  @override
  String get toastPositionTopStart => 'أعلى البداية';

  @override
  String get toastPositionTopCenter => 'أعلى الوسط';

  @override
  String get toastPositionTopEnd => 'أعلى النهاية';

  @override
  String get toastPositionBottomStart => 'أسفل البداية';

  @override
  String get toastPositionBottomCenter => 'أسفل الوسط';

  @override
  String get toastPositionBottomEnd => 'أسفل النهاية';

  @override
  String get toastPropPersistent => 'إبقاؤه حتى الإغلاق';

  @override
  String get modalsOpenSheet => 'فتح اللوحة السفلية';

  @override
  String get modalsSheetTitle => 'تأكيد الموعد';

  @override
  String get modalsSheetBody =>
      'موعدك في مركز خدمة الرياض يوم الأحد الساعة 10:00 صباحًا. أحضر هويتك الوطنية واحرص على الحضور قبل الموعد بعشر دقائق.';

  @override
  String modalsSectionTitle(int number) {
    return 'القسم $number';
  }

  @override
  String get modalsSectionBody =>
      'يمكن تغيير الموعد قبل 24 ساعة على الأقل. تُلغى المواعيد الفائتة تلقائيًا، ويمكنك حجز موعد جديد من التطبيق.';

  @override
  String get modalsConfirm => 'تأكيد';

  @override
  String get modalsReschedule => 'تغيير الموعد';

  @override
  String get modalsBack => 'رجوع';

  @override
  String get modalsHelp => 'مساعدة';

  @override
  String get modalsSectionSheet => 'اللوحة السفلية';

  @override
  String get modalsSectionDialog => 'مربع الحوار';

  @override
  String get modalsPropDismissible => 'الإغلاق بالنقر خارجها أو السحب للأسفل';

  @override
  String get modalsPropSnap => 'الالتصاق بارتفاع المحتوى';

  @override
  String get modalsPropPinActions => 'تثبيت الإجراءات';

  @override
  String get modalsPropPinActionsHint =>
      'تبقى الأزرار ظاهرة أثناء تمرير المحتوى';

  @override
  String get modalsPropLongContent => 'محتوى طويل';

  @override
  String get modalsPropStackActions => 'ترتيب الإجراءات عموديًا';

  @override
  String get modalsPropHeaderLeading => 'إجراء في بداية الرأس';

  @override
  String get modalsPropHeaderTrailing => 'إجراء في نهاية الرأس';

  @override
  String get modalsPropDialogMaxWidth => 'تحديد العرض بـ 400 بكسل';

  @override
  String loadingSizeWithPx(Object size, int px) {
    return '$size ($px بكسل)';
  }

  @override
  String get loadingSizeTiny => 'دقيق';

  @override
  String get loadingSizeHuge => 'ضخم';

  @override
  String get loadingLabel => 'جارٍ التحميل…';

  @override
  String get progressLabel => 'جارٍ رفع المستندات';

  @override
  String get progressHelperNone => 'أبقِ هذه الصفحة مفتوحة حتى يكتمل الرفع.';

  @override
  String get progressHelperSuccess => 'رُفعت جميع المستندات بنجاح.';

  @override
  String get progressHelperError =>
      'تعذّر الرفع. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get progressPropStatus => 'الحالة';

  @override
  String get progressStatusNone => 'قيد التنفيذ';

  @override
  String get progressStatusSuccess => 'مكتمل';

  @override
  String get progressStatusError => 'فشل';

  @override
  String get progressPropIndeterminate => 'غير محدد المدة';

  @override
  String get progressPropPercentage => 'النسبة المئوية (الحجم الكبير)';

  @override
  String progressPercent(int percent) {
    return '$percent٪';
  }

  @override
  String get progressSimulate => 'محاكاة الرفع';

  @override
  String get circularCaption => 'المستخدمون النشطون';

  @override
  String get circularPropPercentage => 'النسبة المئوية';

  @override
  String get circularPropCaption => 'التسمية (120 بكسل فأكبر)';

  @override
  String get skeletonExampleImageButtonText => 'صورة وزر ونص';

  @override
  String get skeletonExampleIconList => 'أيقونة وقائمة';

  @override
  String get skeletonExampleImageContentButton => 'صورة ومحتوى وزر';

  @override
  String get skeletonExampleChartContent => 'مخطط ومحتوى';

  @override
  String get skeletonExampleProfile => 'صورة وملف شخصي ومحتوى وزر';

  @override
  String get skeletonExampleShapes => 'جميع الأشكال';

  @override
  String get skeletonPropExample => 'المثال';

  @override
  String get skeletonAnimationBackAndForth => 'ذهابًا وإيابًا';

  @override
  String get skeletonAnimationSweep => 'لمعان متحرّك';

  @override
  String get skeletonPropAnimated => 'تحريك';

  @override
  String get skeletonPropLoaded => 'عرض المحتوى بعد التحميل';

  @override
  String get skeletonLoadedTitle => 'موسم الرياض';

  @override
  String get skeletonLoadedBody =>
      'فعاليات وحفلات وأنشطة عائلية في أرجاء المدينة، كل مساء حتى شهر مارس.';

  @override
  String get colorsView => 'العرض';

  @override
  String get colorsViewTokens => 'رموز السمة';

  @override
  String get colorsViewPalettes => 'لوحات الألوان الأساسية';

  @override
  String get colorsGroup => 'مجموعة الرموز';

  @override
  String get colorsTokensHint =>
      'قيم السمة الحالية. بدّل إلى الوضع الداكن من شريط التطبيق للمقارنة.';

  @override
  String get colorsPalettesHint =>
      'تدرّجات SDGAColors، وهي ثابتة في الوضعين الفاتح والداكن.';

  @override
  String get colorsPalettePrimary => 'الأساسي (الأخضر)';

  @override
  String get colorsPaletteGold => 'الثانوي (الذهبي)';

  @override
  String get colorsPaletteLavender => 'الثالث (الخزامى)';

  @override
  String get colorsPaletteNeutral => 'المحايد';

  @override
  String get colorsPaletteRed => 'الأحمر (الخطأ)';

  @override
  String get colorsPaletteBlue => 'الأزرق (المعلومات)';

  @override
  String get colorsPaletteGreen => 'الأخضر (النجاح)';

  @override
  String get colorsPaletteYellow => 'الأصفر (التحذير)';

  @override
  String get typographyCategory => 'الفئة';

  @override
  String get typographyDisplay => 'العناوين';

  @override
  String get typographyText => 'النصوص';

  @override
  String get typographyWeight => 'الوزن';

  @override
  String get typographyAll => 'الكل';

  @override
  String get typographyRegular => 'عادي';

  @override
  String get typographyMedium => 'متوسط';

  @override
  String get typographySemiBold => 'شبه عريض';

  @override
  String get typographyBold => 'عريض';

  @override
  String get typographySample => 'النص التجريبي';

  @override
  String get typographySampleShort => 'قصير';

  @override
  String get typographySampleParagraph => 'فقرة';

  @override
  String get typographySampleTextShort => 'خدمات الحكومة الرقمية';

  @override
  String get typographySampleTextParagraph =>
      'أصبحت الخدمات الحكومية متاحة إلكترونيًا على مدار الساعة، لتتمكّن من تقديم طلباتك وسداد رسومها ومتابعتها من أي مكان.';

  @override
  String typographyMetrics(String size, String height) {
    return '$size بكسل / ارتفاع السطر $height بكسل';
  }

  @override
  String get shadowsHint =>
      'تستخدم كل بطاقة مستوى واحدًا من SDGAShadows ظلًّا لها.';

  @override
  String get shadowsSurface => 'السطح';

  @override
  String get shadowsSurfaceWhite => 'أبيض';

  @override
  String get shadowsSurfaceBody => 'خلفية الصفحة';

  @override
  String get shadowsRadius => 'نصف قطر الزوايا';

  @override
  String get iconsStyle => 'النمط';

  @override
  String get iconsStroke => 'خطّي';

  @override
  String get iconsSolid => 'مصمت';

  @override
  String get iconsColor => 'اللون';

  @override
  String get iconsColorDefault => 'افتراضي';

  @override
  String get iconsSearchLabel => 'تصفية الأيقونات';

  @override
  String get iconsSearchHint => 'اسم الأيقونة، مثل home';

  @override
  String get iconsShowNames => 'إظهار الأسماء';

  @override
  String iconsHint(int count) {
    return 'مجموعة مختارة من $count أيقونة من بين أكثر من 4400 أيقونة في كل نمط من sdga_icons. الأسماء هي أسماء الثوابت في Dart.';
  }

  @override
  String get iconsNoResults => 'لا توجد أيقونة بهذا الاسم.';

  @override
  String get groupPatterns => 'أنماط الشاشات';

  @override
  String get patternOpenFullScreen => 'فتح بملء الشاشة';

  @override
  String get patternServiceBuildingPermit => 'رخصة بناء';

  @override
  String get patternServiceShopLicence => 'رخصة محل تجاري';

  @override
  String get patternServiceEventPermit => 'تصريح فعالية';

  @override
  String get patternServiceIssueReport => 'الإبلاغ عن مشكلة';

  @override
  String get patternServiceBuildingPermitDescription =>
      'قدّم طلب ترخيص لبناء منزل جديد أو توسعة منزل قائم.';

  @override
  String get patternServiceShopLicenceDescription =>
      'أصدر أو جدّد ترخيص محل أو نشاط تجاري.';

  @override
  String get patternServiceEventPermitDescription =>
      'احصل على تصريح لإقامة فعالية عامة أو خاصة.';

  @override
  String get patternServiceIssueReportDescription =>
      'أبلغ عن تلف الطرق أو الإنارة أو المرافق العامة في حيّك.';

  @override
  String get patternFeeFree => 'مجانية';

  @override
  String get patternStatusInReview => 'قيد المراجعة';

  @override
  String get patternStatusActionRequired => 'مطلوب إجراء';

  @override
  String get patternStatusCompleted => 'مكتمل';

  @override
  String get patternStatusRejected => 'مرفوض';

  @override
  String get patternStatusCancelled => 'ملغى';

  @override
  String get patternCityRiyadh => 'الرياض';

  @override
  String get patternCityJeddah => 'جدة';

  @override
  String get patternCityMakkah => 'مكة المكرمة';

  @override
  String get patternCityDammam => 'الدمام';

  @override
  String patternSubmittedOn(Object date) {
    return 'تاريخ التقديم: $date';
  }

  @override
  String patternOpensOutsideApp(Object label) {
    return '$label، يفتح خارج التطبيق';
  }

  @override
  String get patternPropState => 'الحالة';

  @override
  String get patternSignInTitle => 'تسجيل الدخول';

  @override
  String get patternSignInHeading => 'تسجيل الدخول إلى حسابك';

  @override
  String get patternSignInIntro => 'استخدم رقم الهوية الوطنية وكلمة المرور.';

  @override
  String get patternSignInErrorTitle =>
      'رقم الهوية الوطنية أو كلمة المرور غير صحيحة';

  @override
  String get patternSignInErrorMessage =>
      'تحقق منهما وحاول مرة أخرى. بعد 5 محاولات خاطئة يُقفل الحساب لمدة 15 دقيقة.';

  @override
  String get patternNationalIdLabel => 'رقم الهوية الوطنية';

  @override
  String get patternNationalIdHint => '10 أرقام تبدأ بـ 1 أو 2';

  @override
  String get patternNationalIdRequired => 'الرجاء إدخال رقم الهوية الوطنية';

  @override
  String get patternNationalIdInvalid =>
      'يجب أن يتكون رقم الهوية الوطنية من 10 أرقام تبدأ بـ 1 أو 2';

  @override
  String get patternPasswordLabel => 'كلمة المرور';

  @override
  String get patternPasswordShow => 'إظهار كلمة المرور';

  @override
  String get patternPasswordHide => 'إخفاء كلمة المرور';

  @override
  String get patternPasswordRequired => 'الرجاء إدخال كلمة المرور';

  @override
  String get patternRememberMe => 'تذكرني';

  @override
  String get patternForgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get patternSignInButton => 'تسجيل الدخول';

  @override
  String get patternCreateAccount => 'إنشاء حساب';

  @override
  String get patternPrivacyPolicy => 'سياسة الخصوصية';

  @override
  String get patternCodeHeading => 'أدخل رمز التحقق';

  @override
  String patternCodeIntro(Object digits) {
    return 'أرسلنا رمزًا من 6 أرقام إلى رقم الجوال المنتهي بـ $digits.';
  }

  @override
  String get patternCodeLabel => 'رمز التحقق';

  @override
  String get patternCodeHint => '6 أرقام';

  @override
  String get patternCodeRequired =>
      'الرجاء إدخال رمز التحقق المكوّن من 6 أرقام';

  @override
  String get patternCodeResent => 'تم إرسال رمز جديد';

  @override
  String get patternCodeVerify => 'تحقق';

  @override
  String get patternCodeChangeAccount => 'استخدام حساب آخر';

  @override
  String get patternPropStep => 'الخطوة';

  @override
  String get patternPropServerError => 'خطأ من الخادم';

  @override
  String get patternPropServerErrorHint => 'تفشل أول محاولة لتسجيل الدخول';

  @override
  String get patternStepCredentials => 'بيانات الدخول';

  @override
  String get patternStepVerification => 'رمز التحقق';

  @override
  String get patternTabHome => 'الرئيسية';

  @override
  String get patternTabRequests => 'طلباتي';

  @override
  String get patternTabAccount => 'حسابي';

  @override
  String get patternNotifications => 'الإشعارات';

  @override
  String patternNotificationsNew(int count) {
    return 'الإشعارات، $count جديدة';
  }

  @override
  String get patternNotification1Title =>
      'طلب رخصة البناء بحاجة إلى مستند محدَّث';

  @override
  String get patternNotification1Time => 'قبل 3 أيام';

  @override
  String get patternNotification2Title => 'تم إصدار رخصة المحل التجاري';

  @override
  String get patternNotification2Time => 'قبل شهر';

  @override
  String patternWelcome(Object name) {
    return 'مرحبًا، $name';
  }

  @override
  String get patternUserFirstName => 'محمد';

  @override
  String get patternUserName => 'محمد الحربي';

  @override
  String get patternHomeIntro => 'ماذا تريد أن تنجز اليوم؟';

  @override
  String get patternRenewalTitle => 'تنتهي رخصة محلك التجاري خلال 14 يومًا';

  @override
  String get patternRenewalMessage => 'جدّدها الآن لتجنب غرامة التأخير.';

  @override
  String get patternRenewNow => 'التجديد الآن';

  @override
  String get patternSearchServicesLabel => 'ابحث في الخدمات';

  @override
  String get patternSearchServicesHint => 'اسم الخدمة';

  @override
  String get patternClearSearch => 'مسح البحث';

  @override
  String get patternServicesSection => 'الخدمات';

  @override
  String patternNoServices(Object query) {
    return 'لا توجد خدمات تطابق «$query».';
  }

  @override
  String get patternRecentRequests => 'أحدث الطلبات';

  @override
  String get patternViewAll => 'عرض الكل';

  @override
  String get patternPropDestination => 'الوجهة';

  @override
  String get patternShare => 'مشاركة';

  @override
  String get patternLinkCopied => 'تم نسخ الرابط';

  @override
  String get patternDigitalService => 'خدمة إلكترونية';

  @override
  String get patternServiceDetails => 'تفاصيل الخدمة';

  @override
  String get patternProcessingTime => 'مدة الإنجاز';

  @override
  String patternWorkingDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوم عمل',
      many: '$days يوم عمل',
      few: '$days أيام عمل',
      two: 'يوما عمل',
      one: 'يوم عمل واحد',
    );
    return '$_temp0';
  }

  @override
  String get patternFee => 'الرسوم';

  @override
  String get patternChannels => 'قنوات تقديم الخدمة';

  @override
  String get patternChannelsValue => 'التطبيق والموقع الإلكتروني';

  @override
  String get patternBeneficiaries => 'المستفيدون';

  @override
  String get patternBeneficiariesValue => 'المواطنون والمقيمون';

  @override
  String get patternSteps => 'الخطوات';

  @override
  String get patternStep1 => 'سجّل الدخول برقم الهوية الوطنية.';

  @override
  String get patternStep2 => 'عبّئ بيانات الطلب.';

  @override
  String get patternStep3 => 'أرفق المستندات المطلوبة.';

  @override
  String get patternStep4 => 'راجع الطلب وأرسله.';

  @override
  String get patternStep5 => 'تابع طلبك من صفحة طلباتي.';

  @override
  String get patternRequirements => 'الشروط';

  @override
  String get patternRequirement1 => 'أن يكون عمرك 18 سنة فأكثر.';

  @override
  String get patternRequirement2 => 'أن يكون عنوانك الوطني مسجلًا.';

  @override
  String get patternRequirement3 => 'ألا تكون عليك مخالفات بلدية غير مسددة.';

  @override
  String get patternRequiredDocuments => 'المستندات المطلوبة';

  @override
  String get patternDocument1 => 'صورة من الهوية الوطنية أو الإقامة.';

  @override
  String get patternDocument2 => 'المستندات الداعمة للطلب بصيغة PDF أو صور.';

  @override
  String get patternDocument3 => 'الموقع على الخريطة.';

  @override
  String get patternStartService => 'ابدأ الخدمة';

  @override
  String get patternRatingQuestion => 'ما مدى رضاك عن صفحة الخدمة؟';

  @override
  String get patternFeedbackLabel => 'أخبرنا بالمزيد (اختياري)';

  @override
  String get patternFeedbackSend => 'إرسال التقييم';

  @override
  String get patternFeedbackSent => 'شكرًا لك، تم إرسال تقييمك';

  @override
  String get patternFeedbackSentMessage => 'يساعدنا تقييمك على تحسين خدماتنا.';

  @override
  String get patternPropService => 'الخدمة';

  @override
  String get patternNewApplication => 'طلب جديد';

  @override
  String get patternStepDetails => 'البيانات';

  @override
  String get patternStepDocuments => 'المستندات';

  @override
  String get patternStepReview => 'المراجعة';

  @override
  String patternStepOf(int step, int count, Object title) {
    return 'الخطوة $step من $count: $title';
  }

  @override
  String patternNextStep(Object title) {
    return 'التالي: $title';
  }

  @override
  String get patternApplicantDetails => 'بيانات مقدم الطلب';

  @override
  String get patternFullName => 'الاسم الكامل';

  @override
  String get patternFullNameHelper => 'من سجل الهوية الوطنية';

  @override
  String get patternMobileLabel => 'رقم الجوال';

  @override
  String get patternMobileRequired => 'الرجاء إدخال رقم الجوال';

  @override
  String get patternMobileInvalid =>
      'يجب أن يتكون رقم الجوال من 9 أرقام تبدأ بـ 5، مثال: 512345678';

  @override
  String get patternCityLabel => 'المدينة';

  @override
  String get patternCityHint => 'اختر المدينة';

  @override
  String get patternCityRequired => 'الرجاء اختيار المدينة';

  @override
  String get patternDetailsLabel => 'تفاصيل الطلب';

  @override
  String get patternDetailsHint => 'صف ما تحتاجه';

  @override
  String get patternDetailsRequired => 'الرجاء إدخال تفاصيل الطلب';

  @override
  String get patternDetailsSample => 'إضافة دور ثانٍ لمنزلي في حي النخيل.';

  @override
  String get patternDocumentsIntro =>
      'أرفق صورة من هويتك والمستندات الداعمة لطلبك.';

  @override
  String get patternAttachments => 'المرفقات';

  @override
  String get patternAttachmentsHelper =>
      'PDF أو JPG أو PNG، بحد أقصى 5 ميجابايت لكل ملف';

  @override
  String get patternAttachmentsRequired => 'الرجاء إرفاق مستند واحد على الأقل';

  @override
  String get patternAttachmentsUploading =>
      'الرجاء الانتظار حتى يكتمل رفع الملفات';

  @override
  String get patternReviewHeading => 'راجع طلبك';

  @override
  String get patternReviewIntro =>
      'تحقق من البيانات قبل الإرسال، إذ لا يمكن تعديل الطلب بعده.';

  @override
  String get patternEdit => 'تعديل';

  @override
  String get patternConsent => 'أقر بصحة البيانات التي أدخلتها';

  @override
  String get patternConsentRequired => 'الرجاء الإقرار بصحة البيانات';

  @override
  String get patternBack => 'السابق';

  @override
  String get patternNext => 'التالي';

  @override
  String get patternSubmit => 'إرسال الطلب';

  @override
  String get patternSubmitting => 'جارٍ الإرسال';

  @override
  String get patternDiscardTitle => 'هل تريد تجاهل الطلب؟';

  @override
  String get patternDiscardMessage => 'لن يتم حفظ البيانات التي أدخلتها.';

  @override
  String get patternDiscard => 'تجاهل';

  @override
  String get patternKeepEditing => 'متابعة التعبئة';

  @override
  String get patternResultSuccessTitle => 'تم إرسال الطلب بنجاح';

  @override
  String patternResultSuccessMessage(Object days) {
    return 'سنراجع طلبك خلال $days ونبلغك بالقرار.';
  }

  @override
  String get patternResultFailureTitle => 'تعذّر إرسال الطلب';

  @override
  String get patternResultFailureMessage =>
      'تم حفظ بياناتك. حاول مرة أخرى بعد دقائق، أو تواصل معنا إذا استمرت المشكلة.';

  @override
  String get patternRequestNumber => 'رقم الطلب';

  @override
  String get patternService => 'الخدمة';

  @override
  String get patternSubmittedDate => 'تاريخ التقديم';

  @override
  String get patternExpectedDecision => 'موعد القرار المتوقع';

  @override
  String patternWithin(Object days) {
    return 'خلال $days';
  }

  @override
  String get patternCopyNumber => 'نسخ رقم الطلب';

  @override
  String get patternNumberCopied => 'تم نسخ رقم الطلب';

  @override
  String get patternBackToHome => 'العودة إلى الرئيسية';

  @override
  String get patternViewRequest => 'عرض الطلب';

  @override
  String get patternTryAgain => 'إعادة المحاولة';

  @override
  String get patternErrorCode => 'رمز الخطأ';

  @override
  String get patternPropOutcome => 'النتيجة';

  @override
  String get patternOutcomeSuccess => 'نجاح';

  @override
  String get patternOutcomeFailure => 'فشل';

  @override
  String get patternSearchRequestsLabel => 'ابحث في الطلبات';

  @override
  String get patternSearchRequestsHint => 'رقم الطلب أو اسم الخدمة';

  @override
  String get patternScopeAll => 'الكل';

  @override
  String get patternScopeOpen => 'الجارية';

  @override
  String get patternScopeClosed => 'المنتهية';

  @override
  String get patternFilterTitle => 'تصفية الطلبات';

  @override
  String get patternPeriod30Days => 'آخر 30 يومًا';

  @override
  String get patternPeriod6Months => 'آخر 6 أشهر';

  @override
  String get patternPeriod12Months => 'آخر 12 شهرًا';

  @override
  String get patternFilterClear => 'مسح الفلاتر';

  @override
  String patternRemoveFilter(Object label) {
    return 'إزالة $label';
  }

  @override
  String get patternLoadingRequests => 'جارٍ تحميل طلباتك';

  @override
  String get patternLoadErrorTitle => 'تعذّر تحميل طلباتك';

  @override
  String get patternLoadErrorMessage =>
      'تحقق من اتصالك بالإنترنت وحاول مرة أخرى.';

  @override
  String get patternNoRequestsTitle => 'لا توجد لديك طلبات بعد';

  @override
  String get patternNoRequestsMessage =>
      'تظهر هنا الطلبات التي تقدمها مع حالتها.';

  @override
  String get patternBrowseServices => 'تصفح الخدمات';

  @override
  String get patternNoMatchTitle => 'لا توجد طلبات مطابقة';

  @override
  String get patternNoMatchMessage => 'جرّب بحثًا آخر، أو أزل بعض الفلاتر.';

  @override
  String get patternClearAll => 'مسح البحث والفلاتر';

  @override
  String get patternStateLoaded => 'محمّلة';

  @override
  String get patternStateLoading => 'قيد التحميل';

  @override
  String get patternStateEmpty => 'فارغة';

  @override
  String get patternStateError => 'خطأ';

  @override
  String get patternRequestDetailsTitle => 'تفاصيل الطلب';

  @override
  String get patternActionTitle => 'ارفع مخططًا محدَّثًا للموقع';

  @override
  String get patternActionMessage =>
      'المخطط المرفق غير واضح. ارفع نسخة جديدة قبل 24 ديسمبر ليبقى طلبك قائمًا.';

  @override
  String get patternUpload => 'رفع';

  @override
  String get patternUploaded => 'تم رفع المستند';

  @override
  String get patternUploadedMessage => 'سنتابع مراجعة طلبك.';

  @override
  String get patternRejectedTitle => 'تم رفض طلبك';

  @override
  String get patternRejectedMessage =>
      'المستندات لا تطابق الموقع على الخريطة. يمكنك التقديم مجددًا بالمستندات الصحيحة.';

  @override
  String get patternApplyAgain => 'التقديم مجددًا';

  @override
  String get patternCompletedTitle => 'تم إنجاز طلبك';

  @override
  String get patternCompletedMessage =>
      'نزّل المستند، أو اعرضه من التطبيق عند الطلب.';

  @override
  String get patternDownload => 'تنزيل';

  @override
  String get patternDownloadStarted => 'بدأ التنزيل';

  @override
  String patternDownloadFile(Object name) {
    return 'تنزيل $name';
  }

  @override
  String get patternCancelledTitle => 'ألغيت هذا الطلب';

  @override
  String get patternCancelledMessage => 'يمكنك تقديم طلب جديد في أي وقت.';

  @override
  String get patternProgress => 'مراحل الطلب';

  @override
  String get patternTimelineSubmitted => 'تم التقديم';

  @override
  String get patternTimelineDecision => 'القرار';

  @override
  String get patternTimelineWaiting => 'بانتظار إجراء منك';

  @override
  String get patternCancelRequest => 'إلغاء الطلب';

  @override
  String get patternCancelTitle => 'هل تريد إلغاء الطلب؟';

  @override
  String get patternCancelMessage =>
      'لا يمكن التراجع عن هذا الإجراء، وستحتاج إلى تقديم طلب جديد لاحقًا.';

  @override
  String get patternKeepRequest => 'الإبقاء على الطلب';

  @override
  String get patternRequestCancelled => 'تم إلغاء الطلب';

  @override
  String get patternPropStatus => 'حالة الطلب';

  @override
  String get patternUserInitials => 'مح';

  @override
  String get patternEditProfile => 'تعديل الملف الشخصي';

  @override
  String get patternPreferences => 'التفضيلات';

  @override
  String get patternNotificationsSubtitle => 'تحديثات الطلبات والتذكيرات';

  @override
  String get patternLanguage => 'اللغة';

  @override
  String get patternDarkMode => 'الوضع الداكن';

  @override
  String get patternSecurity => 'الأمان';

  @override
  String get patternChangePassword => 'تغيير كلمة المرور';

  @override
  String get patternBiometrics => 'تسجيل الدخول بالبصمة';

  @override
  String get patternHelp => 'المساعدة والدعم';

  @override
  String get patternHelpCenter => 'مركز المساعدة';

  @override
  String get patternContactUs => 'تواصل معنا';

  @override
  String get patternSignOut => 'تسجيل الخروج';

  @override
  String get patternSignOutTitle => 'هل تريد تسجيل الخروج؟';

  @override
  String get patternSignOutMessage =>
      'ستحتاج إلى رقم الهوية الوطنية وكلمة المرور لتسجيل الدخول مجددًا.';

  @override
  String get patternCancel => 'إلغاء';

  @override
  String get patternDeleteAccount => 'حذف الحساب';

  @override
  String get patternDeleteTitle => 'هل تريد حذف حسابك؟';

  @override
  String get patternDeleteMessage =>
      'سيؤدي هذا إلى حذف حسابك وسجل طلباتك، ولا يمكن التراجع عنه.';

  @override
  String get patternAccountDeleted => 'تم حذف حسابك';

  @override
  String get pagePatternSignInTitle => 'تسجيل الدخول';

  @override
  String get pagePatternSignInDescription =>
      'رقم الهوية الوطنية وكلمة المرور ثم رمز التحقق، مع التحقق من الحقول وخطأ من الخادم.';

  @override
  String get pagePatternServicesHomeTitle => 'الصفحة الرئيسية للخدمات';

  @override
  String get pagePatternServicesHomeDescription =>
      'هيكل التطبيق: الخدمات وأحدث الطلبات وتنقّل يتكيف مع عرض الشاشة.';

  @override
  String get pagePatternServicePageTitle => 'صفحة الخدمة';

  @override
  String get pagePatternServicePageDescription =>
      'قالب صفحة الخدمة: التفاصيل والخطوات والشروط والمستندات والتقييم.';

  @override
  String get pagePatternApplicationTitle => 'نموذج الطلب';

  @override
  String get pagePatternApplicationDescription =>
      'نموذج متعدد الخطوات مع مؤشر للخطوات والتحقق من الحقول ورفع الملفات وخطوة للمراجعة.';

  @override
  String get pagePatternResultTitle => 'شاشة النتيجة';

  @override
  String get pagePatternResultDescription =>
      'تؤكد إرسال الطلب أو توضح سبب تعذّره، وتعرض الخطوة التالية.';

  @override
  String get pagePatternRequestListTitle => 'قائمة الطلبات';

  @override
  String get pagePatternRequestListDescription =>
      'البحث والتصفية وحالات التحميل والقائمة الفارغة والخطأ.';

  @override
  String get pagePatternRequestDetailsTitle => 'تفاصيل الطلب';

  @override
  String get pagePatternRequestDetailsDescription =>
      'الحالة والإجراء المطلوب ومراحل الطلب وإلغاء بعد التأكيد.';

  @override
  String get pagePatternSettingsTitle => 'الحساب والإعدادات';

  @override
  String get pagePatternSettingsDescription =>
      'الملف الشخصي والإعدادات المجمّعة وتسجيل الخروج وحذف الحساب.';

  @override
  String get otpLabel => 'رمز التحقق';

  @override
  String get otpHelper => 'أدخل الرمز الذي أرسلناه إليك في رسالة نصية';

  @override
  String get otpWrong => 'الرمز غير صحيح. تحقق منه وحاول مرة أخرى.';

  @override
  String otpDemoHint(String code) {
    return 'جرّب $code: أي رمز مكتمل آخر يُظهر الخطأ. اضغط مطولًا على الخانات للصق رمز.';
  }

  @override
  String get otpVerified => 'تم التحقق من الرمز';

  @override
  String get otpLength => 'عدد الأرقام';

  @override
  String get otpObscure => 'إخفاء الأرقام (رقم سري)';

  @override
  String get otpFormSection => 'داخل نموذج';

  @override
  String get otpPinLabel => 'الرقم السري';

  @override
  String get otpPinRequired => 'الرجاء إدخال الأرقام الأربعة';

  @override
  String get otpSave => 'حفظ';

  @override
  String get otpPinSaved => 'تم حفظ الرقم السري';

  @override
  String get pageFormValidationTitle => 'التحقق من النماذج';

  @override
  String get pageFormValidationDescription =>
      'حقول نموذج يُتحقق منها وتُحفظ ويُعاد تعيينها معًا: القائمة المنسدلة والقائمة المنسدلة متعددة الاختيار ومجموعة أزرار الاختيار ومجموعة مربعات الاختيار ورفع الملفات ومربع الاختيار.';

  @override
  String get formCityLabel => 'المدينة';

  @override
  String get formCityHint => 'اختر المدينة';

  @override
  String get formCityRequired => 'الرجاء اختيار المدينة';

  @override
  String get formDeliveryLabel => 'طريقة الاستلام';

  @override
  String get formDeliveryHome => 'التوصيل إلى المنزل';

  @override
  String get formDeliveryPickup => 'الاستلام من الفرع';

  @override
  String get formDeliveryRequired => 'الرجاء اختيار طريقة الاستلام';

  @override
  String get formLanguagesLabel => 'اللغات التي تتحدثها';

  @override
  String get formLanguagesHint => 'اختر اللغات';

  @override
  String get formLanguagesRequired => 'الرجاء اختيار لغة واحدة على الأقل';

  @override
  String get formLanguageArabic => 'العربية';

  @override
  String get formLanguageEnglish => 'الإنجليزية';

  @override
  String get formLanguageFrench => 'الفرنسية';

  @override
  String get formServicesLabel => 'الخدمات المطلوب توصيلها';

  @override
  String get formServicesWater => 'المياه';

  @override
  String get formServicesElectricity => 'الكهرباء';

  @override
  String get formServicesElectricityHelper => 'تصدر فاتورتها شهريًا';

  @override
  String get formServicesGas => 'الغاز';

  @override
  String get formServicesRequired => 'الرجاء اختيار خدمة واحدة على الأقل';

  @override
  String get formAttachmentsLabel => 'المستندات الداعمة';

  @override
  String get formAttachmentsHelper => 'حتى 3 ملفات';

  @override
  String get formAttachmentsRequired => 'الرجاء إرفاق مستند';

  @override
  String get formAttachmentsTooMany => 'يمكنك إرفاق 3 ملفات كحد أقصى';

  @override
  String get formTerms => 'أوافق على الشروط والأحكام';

  @override
  String get formTermsRequired => 'الرجاء الموافقة على الشروط والأحكام';

  @override
  String get formSubmit => 'إرسال';

  @override
  String get formSaved => 'تم حفظ البيانات بنجاح';

  @override
  String get pageEmptyStateTitle => 'الحالة الفارغة';

  @override
  String get pageEmptyStateDescription =>
      'رسالة لشاشة أو قائمة لا يوجد فيها ما يُعرض، مع الإجراء التالي.';

  @override
  String get pageBottomActionBarTitle => 'شريط الإجراءات السفلي';

  @override
  String get pageBottomActionBarDescription =>
      'الإجراءات الرئيسية للشاشة: مثبتة في أسفل الشاشات الطويلة، أو في نهاية الشاشات القصيرة.';

  @override
  String get emptyStateKindEmpty => 'فارغة';

  @override
  String get emptyStateKindNoResults => 'لا توجد نتائج';

  @override
  String get emptyStateKindError => 'خطأ';

  @override
  String get bottomBarStyleFixed => 'مثبّت';

  @override
  String get bottomBarStyleInline => 'في نهاية المحتوى';

  @override
  String get bottomBarLongTitle => 'شاشة طويلة';

  @override
  String get bottomBarLongBody =>
      'يبقى الشريط في أسفل الشاشة أثناء تمرير هذا المحتوى، فيبقى الإجراء الرئيسي في متناول اليد دائمًا.';

  @override
  String get bottomBarShortTitle => 'شاشة قصيرة';

  @override
  String get bottomBarShortBody =>
      'على الجوال تكون الإجراءات في أسفل الشاشة، في متناول الإبهام وفوق لوحة المفاتيح. ومن عرض 600 تكون أسفل المحتوى مباشرة.';

  @override
  String get amountDecimalsAuto => 'تلقائي';

  @override
  String get amountMonthlyInstallment => 'القسط الشهري';

  @override
  String get amountRemaining => 'المتبقي';

  @override
  String get amountRefund => 'المبلغ المسترد';

  @override
  String get amountSentenceBefore => 'دعم شهري يصل إلى ';

  @override
  String amountFeeMessage(String amount) {
    return 'رسوم الطلب $amount تُدفع مرة واحدة.';
  }

  @override
  String get amountSignNote =>
      'يبقى الرمز على يسار الرقم في العربية والإنجليزية مع مسافة بينهما، وفق إرشادات البنك المركزي السعودي.';

  @override
  String get propDecimals => 'الخانات العشرية';

  @override
  String get pageDescriptionListTitle => 'قائمة التفاصيل';

  @override
  String get pageDescriptionListDescription =>
      'عناوين وقيمها، كما في تفاصيل الطلب أو الملف الشخصي أو الإيصال.';

  @override
  String get propLayout => 'التخطيط';

  @override
  String get propDividers => 'الفواصل';

  @override
  String get optAuto => 'تلقائي';

  @override
  String get descListInCard => 'داخل بطاقة';

  @override
  String get descListCardTitle => 'تفاصيل الدفع';

  @override
  String get descListRequestNumber => 'رقم الطلب';

  @override
  String get descListStatus => 'الحالة';

  @override
  String get descListStatusValue => 'مدفوع';

  @override
  String get descListMobile => 'رقم الجوال';

  @override
  String get descListEmail => 'البريد الإلكتروني';

  @override
  String get descListIban => 'رقم الآيبان';

  @override
  String get descListAmount => 'المبلغ';

  @override
  String get descListAddress => 'العنوان الوطني';

  @override
  String get descListAddressValue =>
      '2929 طريق الملك فهد، حي العليا، الرياض 12211';

  @override
  String get descListReceipt => 'الإيصال';

  @override
  String get descListReceiptLink => 'عرض الإيصال';

  @override
  String get pageRatingSheetTitle => 'نافذة التقييم';

  @override
  String get pageRatingSheetDescription =>
      'تطلب تقييم الرضا بعد إتمام المعاملة.';

  @override
  String get ratingSheetOpen => 'قيّم الخدمة';

  @override
  String get ratingSheetNoResult => 'لا يوجد تقييم بعد.';

  @override
  String get ratingSheetSkipped => 'أُغلقت النافذة دون تقييم.';

  @override
  String ratingSheetResult(int stars) {
    return '$stars من 5';
  }

  @override
  String ratingSheetResultComment(Object comment) {
    return 'الملاحظات: $comment';
  }

  @override
  String get ratingSheetThanks => 'شكرًا لتقييمك';

  @override
  String get ratingSheetThanksMessage => 'تساعدنا ملاحظاتك على تحسين الخدمة.';

  @override
  String get ratingSheetPropComment => 'حقل الملاحظات';

  @override
  String get ratingSheetPropMaxLength => 'تحديد الملاحظات بـ 200 حرف';

  @override
  String get ratingSheetPropSkip => 'زر التخطي';

  @override
  String get ratingSheetPropCustomTitle => 'عنوان وسؤال مخصصان';

  @override
  String get ratingSheetCustomTitle => 'قيّم موعدك';

  @override
  String get ratingSheetCustomDescription => 'كيف كانت زيارتك لمركز الخدمة؟';

  @override
  String get patternRatePrompt => 'كيف كانت تجربتك مع هذه الخدمة؟';

  @override
  String get patternRateService => 'قيّم الخدمة';

  @override
  String get patternRated => 'شكرًا لتقييمك الخدمة';

  @override
  String filtrationPriceUpTo(String amount) {
    return 'حتى $amount';
  }

  @override
  String patternFileSizeKB(String size) {
    return '$size كيلوبايت';
  }

  @override
  String patternFileSizeMB(String size) {
    return '$size ميجابايت';
  }

  @override
  String patternNationalIdEndingIn(String digits) {
    return 'رقم الهوية المنتهي بـ $digits';
  }

  @override
  String get propDense => 'مضغوطة';

  @override
  String get propCompact => 'مصغّرة';

  @override
  String get accordionsAllowMultipleOpen => 'فتح أكثر من عنصر';

  @override
  String get cardsHeaderAction => 'إجراء في سطر العنوان';

  @override
  String amountPayByMessage(String amount, String date) {
    return 'ستدفع $amount قبل $date.';
  }

  @override
  String get amountFieldLabel => 'المبلغ';

  @override
  String get amountFieldHelper =>
      'تُفصل الآلاف أثناء الكتابة، وتُقبل الأرقام العربية أيضًا.';

  @override
  String get catalogNew => 'جديد';

  @override
  String get buttonsBadge => 'شارة';

  @override
  String get skeletonExampleForm => 'نموذج (جاهز)';

  @override
  String get skeletonExampleCard => 'بطاقة (جاهزة)';

  @override
  String get datePickerMarkEvents => 'تمييز أيام المواعيد';

  @override
  String get datePickerEventDay => 'يوجد موعد';

  @override
  String get bottomBarHeader => 'موافقة فوق الأزرار';

  @override
  String get numberGroupDigits => 'تجميع الآلاف';

  @override
  String get numberClampOnBlur => 'حصر القيمة عند مغادرة الحقل';

  @override
  String get numberClampOnBlurHint =>
      'عند الإيقاف تبقى القيمة المكتوبة خارج الحدود ويوضح النموذج الخطأ';

  @override
  String get descListAppointment => 'الموعد';

  @override
  String get filtrationPeriod => 'الفترة';

  @override
  String filtrationFromChip(String date) {
    return 'من $date';
  }

  @override
  String filtrationToChip(String date) {
    return 'إلى $date';
  }
}
