// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'رفيق الحفظ';

  @override
  String get tagline => 'خطوات يومية يسيرة. قلب مطمئن. تقدمك محفوظ دائماً.';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navHifz => 'الحفظ';

  @override
  String get navCommunity => 'المجتمع';

  @override
  String get navJourney => 'المسيرة';

  @override
  String get navProfile => 'الملف';

  @override
  String get loginTitle => 'مرحباً بعودتك';

  @override
  String get loginSubtitle => 'واصل حفظ القرآن الكريم بالوتيرة التي تناسبك.';

  @override
  String get registerTitle => 'ابدأ رحلتك';

  @override
  String get registerSubtitle =>
      'بلا مواعيد ضاغطة. بلا لوم. فقط صلة يومية ثابتة.';

  @override
  String get forgotPasswordTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get forgotPasswordSubtitle =>
      'أدخل بريدك الإلكتروني وسنرسل لك رابط الاستعادة.';

  @override
  String get nameLabel => 'الاسم';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get confirmPasswordLabel => 'تأكيد كلمة المرور';

  @override
  String get preferredLanguageLabel => 'اللغة المفضلة';

  @override
  String get dailyGoalLabel => 'الهدف اليومي (بالدقائق)';

  @override
  String get loginButton => 'تسجيل الدخول';

  @override
  String get registerButton => 'إنشاء حساب';

  @override
  String get sendResetLinkButton => 'إرسال رابط الاستعادة';

  @override
  String get forgotPasswordLink => 'نسيت كلمة المرور؟';

  @override
  String get noAccountPrompt => 'جديد في رفيق الحفظ؟';

  @override
  String get createAccountLink => 'أنشئ حساباً';

  @override
  String get haveAccountPrompt => 'لديك حساب بالفعل؟';

  @override
  String get signInLink => 'تسجيل الدخول';

  @override
  String get backToLogin => 'العودة لتسجيل الدخول';

  @override
  String get logoutButton => 'تسجيل الخروج';

  @override
  String get languageLabel => 'اللغة';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageAmharic => 'አማርኛ';

  @override
  String homeGreeting(String name) {
    return 'السلام عليكم، $name';
  }

  @override
  String get homeDailyCommitment => 'التزام اليوم اليسير';

  @override
  String get homeDailyCommitmentDesc => '٣–٥ أسطر · ١٠–٢٠ دقيقة · على مهلك';

  @override
  String get homePlaceholderTitle => 'الملاذ اليومي';

  @override
  String get homePlaceholderDesc =>
      'ستظهر هنا قائمة الحفظ اليومية وتذكيرات المراجعة في الصلاة.';

  @override
  String get hifzPlaceholderTitle => 'الحفظ والمراجعة';

  @override
  String get hifzPlaceholderDesc =>
      'ستتوفر هنا مراجعة التكرار المتباعد والأسطر الجديدة.';

  @override
  String get communityPlaceholderTitle => 'رفقة الخير';

  @override
  String get communityPlaceholderDesc =>
      'تواصل برفق مع شريك متابعة للتشجيع المتبادل.';

  @override
  String get journeyPlaceholderTitle => 'مسيرتك';

  @override
  String get journeyPlaceholderDesc =>
      'سجل هادئ لكل آية قرأتها وحفظتها. تقدمك لا يُحذف أبداً.';

  @override
  String get profileTitle => 'الملف الشخصي والتفضيلات';

  @override
  String profileDailyGoal(int minutes) {
    return '$minutes دقيقة / يوم';
  }

  @override
  String get resetLinkSent =>
      'إذا كان البريد مسجلاً، فقد تم إرسال رابط إعادة التعيين.';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب';

  @override
  String get invalidEmail => 'يرجى إدخال بريد إلكتروني صحيح';

  @override
  String get passwordTooShort => 'يجب أن تكون كلمة المرور 8 أحرف على الأقل';

  @override
  String get passwordsDoNotMatch => 'كلمتا المرور غير متطابقتين';
}
