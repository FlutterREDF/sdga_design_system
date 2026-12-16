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
  String get amountLabel => 'المبلغ (ريال سعودي)';

  @override
  String get amountHelper => 'يُحدَّد المبلغ بالكامل عند التركيز على الحقل';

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
  String get sliderPriceRange => 'نطاق السعر (ريال)';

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
  String get filtrationCurrency => 'ر.س';

  @override
  String filtrationPriceChip(String min, String max) {
    return '$min–$max ر.س';
  }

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
}
