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
  String homePlanSummary(int lines, int minutes, String sessionTime) {
    return '$lines أسطر · $minutes دقيقة · بعد $sessionTime';
  }

  @override
  String get continueHifz => 'واصل الحفظ';

  @override
  String get revisionCardTitle => 'مراجعة التكرار المتباعد';

  @override
  String revisionCardSubtitle(int count, String preference) {
    return 'المحفوظ في مكتبتك: $count سورة · المراجعة: $preference';
  }

  @override
  String get salahCardTitle => 'مراجعة الصلاة (خاص واختياري)';

  @override
  String get salahCardSubtitle =>
      'اقتراحات شخصية اختيارية لكل صلاة · لا تُشارك أبداً';

  @override
  String restingBanner(String date) {
    return 'في فترة راحة حتى $date. تقدمك محفوظ بأمان.';
  }

  @override
  String get recoveryDefaultMessage =>
      'فاتتك جلسة. لا بأس بذلك. لنخطُ خطوة يسيرة اليوم.';

  @override
  String get recoveryShortRevision => 'مراجعة قصيرة';

  @override
  String get recoveryMessagePartner => 'مراسلة الشريك';

  @override
  String get recoveryAdjustCommitment => 'تعديل الالتزام';

  @override
  String get recoveryRequestBreak => 'طلب استراحة';

  @override
  String get restBreakTitle => 'خذ استراحة مؤقتة';

  @override
  String get restBreakDesc =>
      'تقدمك وإنجازاتك محفوظة بالكامل أثناء توقف التوقعات مؤقتاً.';

  @override
  String restForDays(int days) {
    return 'استراحة لمدة $days أيام';
  }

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
  String minutesShort(int minutes) {
    return '$minutes دقيقة';
  }

  @override
  String linesShort(int lines) {
    return '$lines أسطر';
  }

  @override
  String get dailyCommitmentTitle => 'الالتزام اليومي';

  @override
  String get dailyTimeLabel => 'الوقت اليومي';

  @override
  String get dailyLinesLabel => 'الأسطر اليومية';

  @override
  String get revisionPreferenceLabel => 'تفضيل المراجعة';

  @override
  String get prefLight => 'خفيف';

  @override
  String get prefBalanced => 'متوازن';

  @override
  String get prefIntensive => 'مكثف';

  @override
  String get reciterLabel => 'القارئ';

  @override
  String get preferredReciterLabel => 'القارئ المفضل';

  @override
  String get notificationsTitle => 'الإشعارات وساعات الهدوء';

  @override
  String get notificationsLoadHint => 'تُحمّل تفضيلات الإشعارات عند الاتصال.';

  @override
  String get sessionReminderLabel => 'تذكير الجلسة';

  @override
  String get revisionReminderLabel => 'تذكير المراجعة المستحقة';

  @override
  String get partnerEncouragementLabel => 'تشجيع الشريك';

  @override
  String get quietHoursLabel => 'ساعات الهدوء';

  @override
  String quietHoursSubtitle(String start, String end) {
    return '$start – $end · بحد أقصى تذكيران يومياً';
  }

  @override
  String onboardingStepOf(int step) {
    return 'الخطوة $step من 3';
  }

  @override
  String get onboardingContinue => 'متابعة';

  @override
  String get onboardingBeginPlan => 'ابدأ خطتي';

  @override
  String get onboardingAssessmentTitle => 'نقطة البداية';

  @override
  String get onboardingAssessmentSubtitle =>
      'بلا مواعيد ضاغطة ولا لوم. أخبرنا أين تقف اليوم.';

  @override
  String get onboardingCurrentLevel => 'المستوى الحالي';

  @override
  String get levelBeginner => 'مبتدئ';

  @override
  String get levelIntermediate => 'متوسط';

  @override
  String get levelAdvanced => 'متقدم';

  @override
  String get onboardingHasTeacher => 'لدي معلم أو معلمة';

  @override
  String get onboardingSocialMode => 'كيف تفضل التعلم';

  @override
  String get modeIndependent => 'مستقل';

  @override
  String get modePartner => 'مع شريك';

  @override
  String get modeGroup => 'مجموعة';

  @override
  String onboardingMemorizedCount(int count) {
    return 'السور المحفوظة مسبقاً ($count محددة)';
  }

  @override
  String get onboardingSearchSurah => 'ابحث عن سورة بالاسم أو الرقم...';

  @override
  String get onboardingCommitmentTitle => 'التزامك اليومي';

  @override
  String get onboardingCommitmentSubtitle =>
      'خطوات صغيرة ثابتة. يمكنك التعديل في أي وقت دون فقدان تقدمك.';

  @override
  String get onboardingDailyTarget => 'الهدف اليومي';

  @override
  String get onboardingSessionTime => 'وقت الجلسة المفضل';

  @override
  String get prayerFajr => 'الفجر';

  @override
  String get prayerDhuhr => 'الظهر';

  @override
  String get prayerAsr => 'العصر';

  @override
  String get prayerMaghrib => 'المغرب';

  @override
  String get prayerIsha => 'العشاء';

  @override
  String afterPrayer(String prayer) {
    return 'بعد $prayer';
  }

  @override
  String get sessionCustom => 'مخصص';

  @override
  String get customTimeHint => 'وقت مخصص (مثلاً 06:30 أو قبل النوم)';

  @override
  String get onboardingPathwayTitle => 'المسار المقترح لك';

  @override
  String get onboardingPathwaySubtitle =>
      'مسار لطيف في جزء عم، أو اختر أي سورة للبدء.';

  @override
  String get onboardingStartingSurah => 'سورة البداية (اختياري)';

  @override
  String get onboardingUseDefaultPathway => 'استخدام مسار جزء عم المقترح';

  @override
  String onboardingPathwaySummary(int lines, int minutes, String preference) {
    return '$lines أسطر/يوم · $minutes دقيقة · مراجعة $preference';
  }

  @override
  String onboardingMemorizedSummary(int count) {
    return 'تمت إضافة $count سورة محفوظة إلى مكتبة المراجعة.';
  }

  @override
  String onboardingNextUp(String surahs) {
    return 'التالي: $surahs';
  }

  @override
  String surahSubtitle(String english, int count, int page) {
    return '$english · $count آية · ص.$page';
  }

  @override
  String get surahNotFound => 'السورة غير موجودة';

  @override
  String ayahRangeLabel(String lineRef, int start, int end) {
    return '$lineRef · الآيات $start–$end';
  }

  @override
  String pageJuzLabel(int page, int juz) {
    return 'صفحة $page · جزء $juz';
  }

  @override
  String tapToRevealAyah(int number) {
    return 'اضغط لإظهار الآية $number';
  }

  @override
  String get hideText => 'إخفاء النص';

  @override
  String get showText => 'إظهار النص';

  @override
  String get decreaseFontSize => 'تصغير الخط';

  @override
  String get increaseFontSize => 'تكبير الخط';

  @override
  String get readyToPlay => 'جاهز للتشغيل';

  @override
  String ayahLabel(String key) {
    return 'الآية $key';
  }

  @override
  String repeatSpeedLabel(int current, int total, String speed) {
    return 'تكرار $current/$total · ${speed}x';
  }

  @override
  String repeatPerAyahMenu(int count) {
    return '${count}x لكل آية';
  }

  @override
  String get repeatRangeTooltip => 'تكرار المقطع';

  @override
  String get playbackSpeedTooltip => 'سرعة التشغيل';

  @override
  String get cacheAudioTooltip => 'حفظ الصوت دون إنترنت';

  @override
  String get audioCachedTooltip => 'الصوت محفوظ دون إنترنت';

  @override
  String get sessionTitle => 'جلسة الحفظ';

  @override
  String get sessionNoPortion => 'لا يوجد مقطع متاح';

  @override
  String get sessionStep1 => '١. مقطع اليوم';

  @override
  String get sessionStep2 => '٢. الاستماع للتلاوة';

  @override
  String get sessionStep3 => '٣. القراءة والترديد';

  @override
  String get sessionStep4 => '٤. الحفظ سطراً بسطر';

  @override
  String get sessionStep5 => '٥. ربط الأسطر معاً';

  @override
  String get sessionStep6 => '٦. التسميع غيباً';

  @override
  String get sessionStep7 => '٧. اختبار المقطع كاملاً';

  @override
  String get sessionStep8 => '٨. التقييم الذاتي والإتمام';

  @override
  String get sessionOrientHint =>
      'خذ نفساً هادئاً. اقرأ المقطع مرة لتتعرف عليه.';

  @override
  String get sessionBack => 'السابق';

  @override
  String get sessionNextStep => 'الخطوة التالية';

  @override
  String get honestSelfAssessment => 'تقييم ذاتي صادق';

  @override
  String get honestSelfAssessmentDesc =>
      'بلا ضغط. إن لم يُحفظ بعد، سيبقى هدفك اليسير غداً.';

  @override
  String get confirmAttemptedLabel => 'حاولت حفظ هذا المقطع';

  @override
  String get confirmSelfTestedLabel => 'اختبرت نفسي غيباً دون النظر';

  @override
  String get howDidRecallFeel => 'كيف كان استحضارك؟';

  @override
  String get qualityStrong => 'متقن';

  @override
  String get qualityModerate => 'متوسط';

  @override
  String get qualityWeak => 'ضعيف';

  @override
  String get qualityNotMemorized => 'غير محفوظ';

  @override
  String get completeSessionButton => 'إتمام الجلسة';

  @override
  String get revisionDashboardTitle => 'لوحة المراجعة';

  @override
  String get todaysRevisionProgress => 'تقدم مراجعة اليوم';

  @override
  String revisionProgressSummary(int completed, int cap) {
    return 'تمت مراجعة $completed / $cap مقاطع';
  }

  @override
  String revisionBacklogSpread(int days) {
    return ' · تم توزيع المتبقي بلطف على $days أيام';
  }

  @override
  String dueTodayTitle(int count) {
    return 'المستحق اليوم ($count)';
  }

  @override
  String get dueTodayEmpty => 'أتممت مراجعات اليوم بحمد الله.';

  @override
  String weakPortionsTitle(int count) {
    return 'مقاطع تحتاج تقوية ($count)';
  }

  @override
  String get weakPortionsEmpty => 'لا توجد مقاطع ضعيفة حالياً.';

  @override
  String recentlyMemorizedTitle(int count) {
    return 'محفوظ حديثاً ($count)';
  }

  @override
  String get recentlyMemorizedEmpty => 'لا توجد مقاطع محفوظة حديثاً بعد.';

  @override
  String longTermRevisionTitle(int count) {
    return 'المراجعة طويلة المدى ($count)';
  }

  @override
  String get longTermRevisionEmpty =>
      'ستظهر المقاطع طويلة المدى مع اتساع الفترات.';

  @override
  String get reviewAction => 'مراجعة';

  @override
  String intervalCategoryLabel(int days, String category) {
    return 'الفاصل: $days يوم · $category';
  }

  @override
  String get salahRevisionTitle => 'مراجعة الصلاة';

  @override
  String get salahDefaultNote =>
      'اقتراحات شخصية اختيارية — وليست إلزاماً. لا تُشارك أبداً.';

  @override
  String get salahSavedPrivately => 'حُفظت بخصوصية. بلا سلاسل متتالية ولا ضغط.';

  @override
  String get salahChoosePrompt => 'اضغط لاختيار مقطع اختياري';

  @override
  String get salahNoMemorizedSurahs =>
      'احفظ سورة أولاً لإضافتها إلى مراجعة الصلاة.';

  @override
  String salahFullSurah(int count) {
    return 'السورة كاملة (1–$count)';
  }

  @override
  String get salahPartialSurah => 'جزئي (اختر الآيات)';

  @override
  String get salahStartAyah => 'من الآية';

  @override
  String get salahEndAyah => 'إلى الآية';

  @override
  String salahSaveForPrayer(String prayer) {
    return 'حفظ لصلاة $prayer';
  }

  @override
  String get salahReadSurah => 'قراءة السورة';

  @override
  String get changeAction => 'تغيير';

  @override
  String get chooseAction => 'اختيار';

  @override
  String get recitedInSalah => 'قرأتها في الصلاة';

  @override
  String get recitedOutsideSalah => 'قرأتها خارج الصلاة';

  @override
  String get needsAdditionalPractice => 'تحتاج تدريب إضافي';

  @override
  String get journeySurahMapTitle => 'خريطة حفظ الـ ١١٤ سورة';

  @override
  String journeyMilestonesTitle(int count) {
    return 'الإنجازات ($count)';
  }

  @override
  String get journeyMilestonesEmpty => 'ستظهر إنجازاتك هنا مع خطواتك الثابتة.';

  @override
  String journeyConsistencyTitle(int count) {
    return 'سجل الانتظام ($count يوم)';
  }

  @override
  String get statSurahs => 'السور';

  @override
  String get statAyahs => 'الآيات';

  @override
  String get statLines => 'الأسطر';

  @override
  String get partnerTitle => 'شريك المتابعة';

  @override
  String get partnerPrivacyDesc =>
      'خاص افتراضياً. يرى شريكك فقط إن كنت أتممت جلسة اليوم وملخص انتظامك دون سلاسل — ولا يرى أبداً بيانات الصلاة أو تفاصيل التسميع.';

  @override
  String get createInviteCode => 'إنشاء رمز دعوة';

  @override
  String get haveInviteCode => 'لديك رمز دعوة؟';

  @override
  String get enterInviteCode => 'أدخل رمز الدعوة المكون من 8 أحرف';

  @override
  String get pairWithPartner => 'الربط مع شريك';

  @override
  String get shareInviteCodeTitle => 'شارك رمز الدعوة';

  @override
  String get waitingForPartner => 'بانتظار قبول شريكك.';

  @override
  String get yourPartnerFallback => 'شريكك';

  @override
  String get completedTodayYes => 'أتم جلسة اليوم: نعم';

  @override
  String get completedTodayNo => 'أتم جلسة اليوم: ليس بعد';

  @override
  String consistencySummaryLine(int d7, int d30) {
    return 'الانتظام: $d7 أيام (7ي) · $d30 يوماً (30ي)';
  }

  @override
  String get optionalNoteForPartner => 'رسالة اختيارية لشريكك';

  @override
  String get sendEncouragement => 'إرسال تشجيع';

  @override
  String get weeklyCheckin => 'تفقد أسبوعي';

  @override
  String get helpMeReturn => 'ساعدني على العودة';

  @override
  String get shareMyMilestones => 'مشاركة إنجازاتي مع الشريك';

  @override
  String get shareMyMilestonesSubtitle =>
      'مغلق افتراضياً. الصلاة والتسميع خاصان دائماً.';

  @override
  String get unpairAction => 'فك الارتباط';

  @override
  String get blockAndReport => 'حظر وإبلاغ';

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

  @override
  String surahNumberLabel(int number) {
    return 'سورة $number';
  }

  @override
  String surahCountPage(int count, int page) {
    return '$count آية · ص.$page';
  }

  @override
  String pageLinesRef(int page, int start, int end) {
    return 'صفحة $page، سطر $start–$end';
  }

  @override
  String pageLineRef(int page, int line) {
    return 'صفحة $page، سطر $line';
  }

  @override
  String get categoryNewHifz => 'حفظ جديد';

  @override
  String get categoryRecentRevision => 'مراجعة قريبة';

  @override
  String get categoryLongTermRevision => 'مراجعة بعيدة';

  @override
  String get salahSuggestionMemorized => 'اقتراح اختياري: سورة محفوظة';

  @override
  String get salahSuggestionSteady => 'اقتراح اختياري: مراجعة ثابتة';

  @override
  String get salahSuggestionRecent => 'اقتراح اختياري: محفوظ حديثاً';

  @override
  String get salahSuggestionShort => 'اقتراح اختياري: سورة قصيرة محفوظة';

  @override
  String get salahSuggestionPractice => 'اقتراح اختياري: جزء يحتاج إلى تمرين';

  @override
  String get milestoneBeginningTitle => 'الخطوات الأولى';

  @override
  String get milestoneBeginningDesc => 'أتممت أولى أسطر حفظ القرآن الكريم.';

  @override
  String milestoneConsistencyTitle(int count) {
    return '$count جلسة';
  }

  @override
  String milestoneConsistencyDesc(int count) {
    return 'واظبت بثبات على $count جلسة حفظ أو مراجعة.';
  }

  @override
  String milestoneLinesTitle(int count) {
    return 'حفظ $count سطراً';
  }

  @override
  String milestoneLinesDesc(int count) {
    return 'حملت $count سطراً من القرآن في قلبك.';
  }

  @override
  String get milestoneSurahSingleTitle => 'أول سورة كاملة';

  @override
  String milestoneSurahsTitle(int count) {
    return '$count سور كاملة';
  }

  @override
  String get milestoneSurahSingleDesc => 'أتممت حفظ سورة واحدة.';

  @override
  String milestoneSurahsDesc(int count) {
    return 'أتممت حفظ $count سور.';
  }

  @override
  String milestoneRevisionsTitle(int count) {
    return '$count مراجعة';
  }

  @override
  String milestoneRevisionsDesc(int count) {
    return 'أتممت $count مراجعة متباعدة.';
  }

  @override
  String get milestoneRetentionTitle => 'رسوخ عميق';

  @override
  String get milestoneRetentionDesc =>
      'استرجعت بنجاح جزءاً من المراجعة بعيدة المدى.';

  @override
  String get milestoneCommunityTitle => 'أول تفقد';

  @override
  String get milestoneCommunityDesc =>
      'أرسلت أول رسالة تشجيع لطيفة لشريك المتابعة.';
}
