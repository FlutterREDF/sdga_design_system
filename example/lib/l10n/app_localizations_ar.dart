// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get lightMode => 'الوضع الفاتح';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get password => 'كلمة المرور';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get login => 'تسجيل الدخول';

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
  String get learnMore => 'اعرف المزيد';

  @override
  String get validate => 'تحقّق';

  @override
  String get ok => 'حسنًا';

  @override
  String get dropdownKeyboardHint =>
      'لوحة المفاتيح: استخدم مفاتيح الأسهم لتمييز خيار، وEnter لاختياره، وEsc لإغلاق القائمة. اكتب لتصفية الخيارات عند تفعيل البحث.';

  @override
  String get radioKeyboardHint => 'استخدم مفاتيح الأسهم للتنقل بين الخيارات';

  @override
  String get cityRiyadh => 'الرياض';

  @override
  String get cityJeddah => 'جدة';

  @override
  String get cityDammam => 'الدمام';

  @override
  String get tooltipWideBody =>
      'تستخدم هذه الفقاعة القيود لتتسع حتى 320 بكسل قبل التفاف النص';

  @override
  String get endDrawerHint =>
      'عند وجود درج في نهاية الشاشة دون إجراءات، يضيف شريط التطبيق زرًا لفتحه. في الواجهة العربية يظهر الزر على اليسار.';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get settings => 'الإعدادات';

  @override
  String get openDialog => 'فتح مربع الحوار';

  @override
  String get deleteFileTitle => 'حذف الملف؟';

  @override
  String get deleteFileContent =>
      'سيُحذف هذا الملف نهائيًا من مستنداتك. لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get delete => 'حذف';

  @override
  String get cancel => 'إلغاء';
}
