// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class AppLocalizationsAm extends AppLocalizations {
  AppLocalizationsAm([String locale = 'am']) : super(locale);

  @override
  String get appTitle => 'ሂፍዝ ጓደኛ';

  @override
  String get tagline => 'ትንሽ የዕለት እርምጃዎች። የተረጋጋ ልብ። እድገትዎ መቼም አይጠፋም።';

  @override
  String get navHome => 'መነሻ';

  @override
  String get navHifz => 'ሂፍዝ';

  @override
  String get navCommunity => 'ማህበረሰብ';

  @override
  String get navJourney => 'ጉዞ';

  @override
  String get navProfile => 'መገለጫ';

  @override
  String get loginTitle => 'እንኳን ደህና መጡ';

  @override
  String get loginSubtitle => 'የቁርአን ሂፍዝዎን በራስዎ ፍጥነት ይቀጥሉ።';

  @override
  String get registerTitle => 'ጉዞዎን ይጀምሩ';

  @override
  String get registerSubtitle => 'የጊዜ ገደብ የለም። እፍረት የለም። የተረጋጋ የዕለት ግንኙነት ብቻ።';

  @override
  String get forgotPasswordTitle => 'የይለፍ ቃል ዳግም ያስጀምሩ';

  @override
  String get forgotPasswordSubtitle =>
      'ኢሜይልዎን ያስገቡና የዳግም ማስጀመሪያ አገናኝ እንልክልዎታለን።';

  @override
  String get nameLabel => 'ስም';

  @override
  String get emailLabel => 'ኢሜይል';

  @override
  String get passwordLabel => 'የይለፍ ቃል';

  @override
  String get confirmPasswordLabel => 'የይለፍ ቃል ያረጋግጡ';

  @override
  String get preferredLanguageLabel => 'የሚመርጡት ቋንቋ';

  @override
  String get dailyGoalLabel => 'የዕለት ግብ (በደቂቃ)';

  @override
  String get loginButton => 'ግባ';

  @override
  String get registerButton => 'መለያ ፍጠር';

  @override
  String get sendResetLinkButton => 'የዳግም ማስጀመሪያ አገናኝ ላክ';

  @override
  String get forgotPasswordLink => 'የይለፍ ቃል ረሱ?';

  @override
  String get noAccountPrompt => 'ለሂፍዝ ጓደኛ አዲስ ነዎት?';

  @override
  String get createAccountLink => 'መለያ ይፍጠሩ';

  @override
  String get haveAccountPrompt => 'ቀድሞውኑ መለያ አለዎት?';

  @override
  String get signInLink => 'ይግቡ';

  @override
  String get backToLogin => 'ወደ መግቢያ ተመለስ';

  @override
  String get logoutButton => 'ውጣ';

  @override
  String get languageLabel => 'ቋንቋ';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageAmharic => 'አማርኛ';

  @override
  String homeGreeting(String name) {
    return 'አሰላሙ አለይኩም፣ $name';
  }

  @override
  String get homeDailyCommitment => 'የዛሬው ቀላል ቃል ኪዳን';

  @override
  String get homeDailyCommitmentDesc => '3–5 መስመሮች · 10–20 ደቂቃዎች · በራስዎ ፍጥነት';

  @override
  String homePlanSummary(int lines, int minutes, String sessionTime) {
    return '$lines መስመሮች · $minutes ደቂቃ · ከ$sessionTime በኋላ';
  }

  @override
  String get continueHifz => 'ሂፍዝን ቀጥል';

  @override
  String get revisionCardTitle => 'የተራራቀ ድግግሞሽ ክለሳ';

  @override
  String revisionCardSubtitle(int count, String preference) {
    return 'በመዝገብዎ የተሸመደዱ፡ $count ሱራዎች · ክለሳ፡ $preference';
  }

  @override
  String get salahCardTitle => 'የሶላት ክለሳ (የግል እና በፍቃድ)';

  @override
  String get salahCardSubtitle => 'ለእያንዳንዱ ሶላት በፍቃድ የሚመረጡ የግል ምክሮች · መቼም አይጋራም';

  @override
  String restingBanner(String date) {
    return 'እስከ $date ድረስ በእረፍት ላይ ነዎት። እድገትዎ የተጠበቀ ነው።';
  }

  @override
  String get recoveryDefaultMessage =>
      'አንድ ክፍለ ጊዜ አምልጦዎታል። ምንም ችግር የለም። ዛሬ ትንሽ እርምጃ እንውሰድ።';

  @override
  String get recoveryShortRevision => 'አጭር ክለሳ';

  @override
  String get recoveryMessagePartner => 'ለአጋር መልእክት ላክ';

  @override
  String get recoveryAdjustCommitment => 'ቃል ኪዳን አስተካክል';

  @override
  String get recoveryRequestBreak => 'እረፍት ጠይቅ';

  @override
  String get restBreakTitle => 'ጊዜያዊ እረፍት ይውሰዱ';

  @override
  String get restBreakDesc => 'ግዴታዎች ለጊዜው ሲቆሙ እድገትዎ እና ስኬቶችዎ ሙሉ በሙሉ ይጠበቃሉ።';

  @override
  String restForDays(int days) {
    return 'ለ$days ቀናት እረፍት';
  }

  @override
  String get homePlaceholderTitle => 'የዕለት መቅደስ';

  @override
  String get homePlaceholderDesc => 'የዕለት ሂፍዝዎ እና የሶላት ክለሳ ማሳሰቢያዎች እዚህ ይታያሉ።';

  @override
  String get hifzPlaceholderTitle => 'ሂፍዝ እና ክለሳ';

  @override
  String get hifzPlaceholderDesc => 'የተራራቀ ድግግሞሽ ክለሳ እና አዲስ አያቶች እዚህ ይገኛሉ።';

  @override
  String get communityPlaceholderTitle => 'የተጠያቂነት ክበብ';

  @override
  String get communityPlaceholderDesc => 'ለጋራ ማበረታቻ ከተጠያቂነት አጋር ጋር በእርጋታ ይገናኙ።';

  @override
  String get journeyPlaceholderTitle => 'ጉዞዎ';

  @override
  String get journeyPlaceholderDesc =>
      'የነኩትን እያንዳንዱን አያት የሚያሳይ የተረጋጋ መዝገብ። እድገትዎ መቼም አይሰረዝም።';

  @override
  String get profileTitle => 'መገለጫ እና ምርጫዎች';

  @override
  String profileDailyGoal(int minutes) {
    return '$minutes ደቂቃ / ቀን';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes ደቂቃ';
  }

  @override
  String linesShort(int lines) {
    return '$lines መስመሮች';
  }

  @override
  String get dailyCommitmentTitle => 'የዕለት ቃል ኪዳን';

  @override
  String get dailyTimeLabel => 'የዕለት ጊዜ';

  @override
  String get dailyLinesLabel => 'የዕለት መስመሮች';

  @override
  String get revisionPreferenceLabel => 'የክለሳ ምርጫ';

  @override
  String get prefLight => 'ቀላል';

  @override
  String get prefBalanced => 'ሚዛናዊ';

  @override
  String get prefIntensive => 'ጥልቅ';

  @override
  String get reciterLabel => 'ቃሪእ';

  @override
  String get preferredReciterLabel => 'የሚመርጡት ቃሪእ';

  @override
  String get notificationsTitle => 'ማሳወቂያዎች እና የጸጥታ ሰዓታት';

  @override
  String get notificationsLoadHint => 'የማሳወቂያ ምርጫዎች በመስመር ላይ ሲሆኑ ይጫናሉ።';

  @override
  String get sessionReminderLabel => 'የክፍለ ጊዜ ማሳሰቢያ';

  @override
  String get revisionReminderLabel => 'የክለሳ ጊዜ ማሳሰቢያ';

  @override
  String get partnerEncouragementLabel => 'የአጋር ማበረታቻ';

  @override
  String get quietHoursLabel => 'የጸጥታ ሰዓታት';

  @override
  String quietHoursSubtitle(String start, String end) {
    return '$start – $end · በቀን ቢበዛ 2 ማሳሰቢያዎች';
  }

  @override
  String onboardingStepOf(int step) {
    return 'ደረጃ $step ከ 3';
  }

  @override
  String get onboardingContinue => 'ቀጥል';

  @override
  String get onboardingBeginPlan => 'እቅዴን ጀምር';

  @override
  String get onboardingAssessmentTitle => 'መነሻ ነጥብዎ';

  @override
  String get onboardingAssessmentSubtitle =>
      'የጊዜ ገደብ የለም፣ እፍረት የለም። ዛሬ የት እንዳሉ ይንገሩን።';

  @override
  String get onboardingCurrentLevel => 'የአሁኑ ደረጃ';

  @override
  String get levelBeginner => 'ጀማሪ';

  @override
  String get levelIntermediate => 'መካከለኛ';

  @override
  String get levelAdvanced => 'ከፍተኛ';

  @override
  String get onboardingHasTeacher => 'መምህር / ኡስታዝ አለኝ';

  @override
  String get onboardingSocialMode => 'እንዴት መማር ይመርጣሉ';

  @override
  String get modeIndependent => 'በግል';

  @override
  String get modePartner => 'ከአጋር ጋር';

  @override
  String get modeGroup => 'በቡድን';

  @override
  String onboardingMemorizedCount(int count) {
    return 'ቀድሞ የሸመደዱት ሱራዎች ($count ተመርጠዋል)';
  }

  @override
  String get onboardingSearchSurah => 'ሱራ በስም ወይም በቁጥር ይፈልጉ...';

  @override
  String get onboardingCommitmentTitle => 'የዕለት ቃል ኪዳንዎ';

  @override
  String get onboardingCommitmentSubtitle =>
      'ትንሽ እና ቋሚ እርምጃዎች። እድገትዎ ሳይጠፋ በማንኛውም ጊዜ ማስተካከል ይችላሉ።';

  @override
  String get onboardingDailyTarget => 'የዕለት ግብ';

  @override
  String get onboardingSessionTime => 'የሚመርጡት የክፍለ ጊዜ ሰዓት';

  @override
  String get prayerFajr => 'ፈጅር';

  @override
  String get prayerDhuhr => 'ዙህር';

  @override
  String get prayerAsr => 'ዐስር';

  @override
  String get prayerMaghrib => 'መግሪብ';

  @override
  String get prayerIsha => 'ዒሻእ';

  @override
  String afterPrayer(String prayer) {
    return 'ከ$prayer በኋላ';
  }

  @override
  String get sessionCustom => 'ሌላ ሰዓት';

  @override
  String get customTimeHint => 'የተለየ ሰዓት (ለምሳሌ 06:30 ወይም ከመተኛት በፊት)';

  @override
  String get onboardingPathwayTitle => 'የተጠቆመ መንገድዎ';

  @override
  String get onboardingPathwaySubtitle =>
      'ቀላል የጁዝ ዐምማ መንገድ፣ ወይም ለመጀመር ማንኛውንም ሱራ ይምረጡ።';

  @override
  String get onboardingStartingSurah => 'መነሻ ሱራ (አማራጭ)';

  @override
  String get onboardingUseDefaultPathway => 'የተጠቆመውን የጁዝ ዐምማ መንገድ ተጠቀም';

  @override
  String onboardingPathwaySummary(int lines, int minutes, String preference) {
    return '$lines መስመሮች/ቀን · $minutes ደቂቃ · $preference ክለሳ';
  }

  @override
  String onboardingMemorizedSummary(int count) {
    return '$count የተሸመደዱ ሱራዎች ወደ ክለሳ መዝገብዎ ታክለዋል።';
  }

  @override
  String onboardingNextUp(String surahs) {
    return 'ቀጣይ፡ $surahs';
  }

  @override
  String surahSubtitle(String english, int count, int page) {
    return '$english · $count አያቶች · ገጽ $page';
  }

  @override
  String get surahNotFound => 'ሱራው አልተገኘም';

  @override
  String ayahRangeLabel(String lineRef, int start, int end) {
    return '$lineRef · አያት $start–$end';
  }

  @override
  String pageJuzLabel(int page, int juz) {
    return 'ገጽ $page · ጁዝ $juz';
  }

  @override
  String tapToRevealAyah(int number) {
    return 'አያት $numberን ለማየት ይንኩ';
  }

  @override
  String get hideText => 'ጽሑፍ ደብቅ';

  @override
  String get showText => 'ጽሑፍ አሳይ';

  @override
  String get decreaseFontSize => 'ፊደል አሳንስ';

  @override
  String get increaseFontSize => 'ፊደል አሳድግ';

  @override
  String get readyToPlay => 'ለማጫወት ዝግጁ';

  @override
  String ayahLabel(String key) {
    return 'አያት $key';
  }

  @override
  String repeatSpeedLabel(int current, int total, String speed) {
    return 'ድግግሞሽ $current/$total · ${speed}x';
  }

  @override
  String repeatPerAyahMenu(int count) {
    return 'በአያት ${count}x';
  }

  @override
  String get repeatRangeTooltip => 'ክፍሉን ደጋግም';

  @override
  String get playbackSpeedTooltip => 'የንባብ ፍጥነት';

  @override
  String get cacheAudioTooltip => 'ድምጽ ከመስመር ውጭ አስቀምጥ';

  @override
  String get audioCachedTooltip => 'ድምጽ ከመስመር ውጭ ተቀምጧል';

  @override
  String get sessionTitle => 'የሂፍዝ ክፍለ ጊዜ';

  @override
  String get sessionNoPortion => 'ምንም ክፍል አልተገኘም';

  @override
  String get sessionStep1 => '1. የዛሬው ክፍል';

  @override
  String get sessionStep2 => '2. ቂርአቱን ያዳምጡ';

  @override
  String get sessionStep3 => '3. ያንብቡ እና ይደጋግሙ';

  @override
  String get sessionStep4 => '4. መስመር በመስመር ይሸምድዱ';

  @override
  String get sessionStep5 => '5. መስመሮቹን ያገናኙ';

  @override
  String get sessionStep6 => '6. ሳያዩ ይቅሩ';

  @override
  String get sessionStep7 => '7. ሙሉ ክፍሉን ይፈትኑ';

  @override
  String get sessionStep8 => '8. ራስን መገምገም እና ማጠናቀቅ';

  @override
  String get sessionOrientHint => 'እረፍት ይውሰዱ። ክፍሉን ለመረዳት አንድ ጊዜ ያንብቡት።';

  @override
  String get sessionBack => 'ተመለስ';

  @override
  String get sessionNextStep => 'ቀጣይ ደረጃ';

  @override
  String get honestSelfAssessment => 'ታማኝ የራስ ግምገማ';

  @override
  String get honestSelfAssessmentDesc =>
      'ምንም ጫና የለም። ገና ካልተሸመደደ ነገም ቀላል ግብዎ ሆኖ ይቆያል።';

  @override
  String get confirmAttemptedLabel => 'ይህን ክፍል ለመሸምደድ ሞክሬያለሁ';

  @override
  String get confirmSelfTestedLabel => 'ሳላይ ራሴን ፈትኛለሁ';

  @override
  String get howDidRecallFeel => 'ማስታወስዎ እንዴት ነበር?';

  @override
  String get qualityStrong => 'ጠንካራ';

  @override
  String get qualityModerate => 'መካከለኛ';

  @override
  String get qualityWeak => 'ደካማ';

  @override
  String get qualityNotMemorized => 'አልተሸመደደም';

  @override
  String get completeSessionButton => 'ክፍለ ጊዜውን አጠናቅቅ';

  @override
  String get revisionDashboardTitle => 'የክለሳ መቆጣጠሪያ';

  @override
  String get todaysRevisionProgress => 'የዛሬው የክለሳ እድገት';

  @override
  String revisionProgressSummary(int completed, int cap) {
    return '$completed / $cap ክፍሎች ተከልሰዋል';
  }

  @override
  String revisionBacklogSpread(int days) {
    return ' · የቀረው በ$days ቀናት ላይ በእርጋታ ተከፋፍሏል';
  }

  @override
  String dueTodayTitle(int count) {
    return 'የዛሬ ክለሳ ($count)';
  }

  @override
  String get dueTodayEmpty => 'ለዛሬ ሁሉንም ከልሰዋል።';

  @override
  String weakPortionsTitle(int count) {
    return 'ልምምድ የሚፈልጉ ($count)';
  }

  @override
  String get weakPortionsEmpty => 'አሁን ደካማ ክፍሎች የሉም።';

  @override
  String recentlyMemorizedTitle(int count) {
    return 'በቅርቡ የተሸመደዱ ($count)';
  }

  @override
  String get recentlyMemorizedEmpty => 'ገና በቅርቡ የተሸመደዱ ክፍሎች የሉም።';

  @override
  String longTermRevisionTitle(int count) {
    return 'የረጅም ጊዜ ክለሳ ($count)';
  }

  @override
  String get longTermRevisionEmpty => 'የረጅም ጊዜ ክፍሎች ክፍተቱ ሲያድግ እዚህ ይታያሉ።';

  @override
  String get reviewAction => 'ክለሳ';

  @override
  String intervalCategoryLabel(int days, String category) {
    return 'ክፍተት፡ $days ቀን · $category';
  }

  @override
  String get salahRevisionTitle => 'የሶላት ክለሳ';

  @override
  String get salahDefaultNote => 'በፍቃድ የሚመረጡ የግል ምክሮች — ግዴታ አይደሉም። መቼም አይጋሩም።';

  @override
  String get salahSavedPrivately => 'በግል ተቀምጧል። ተከታታይ ቁጥር ወይም ጫና የለም።';

  @override
  String get salahChoosePrompt => 'በፍቃድ ክፍል ለመምረጥ ይንኩ';

  @override
  String get salahNoMemorizedSurahs => 'ለሶላት ክለሳ ለመጨመር መጀመሪያ ሱራ ይሸምድዱ።';

  @override
  String salahFullSurah(int count) {
    return 'ሙሉ ሱራ (1–$count)';
  }

  @override
  String get salahPartialSurah => 'በከፊል (አያቶችን ይምረጡ)';

  @override
  String get salahStartAyah => 'መጀመሪያ አያ';

  @override
  String get salahEndAyah => 'መጨረሻ አያ';

  @override
  String salahSaveForPrayer(String prayer) {
    return 'ለ$prayer አስቀምጥ';
  }

  @override
  String get salahReadSurah => 'ሱራውን አንብብ';

  @override
  String get changeAction => 'ቀይር';

  @override
  String get chooseAction => 'ምረጥ';

  @override
  String get recitedInSalah => 'በሶላት ውስጥ ቀራሁት';

  @override
  String get recitedOutsideSalah => 'ከሶላት ውጭ ቀራሁት';

  @override
  String get needsAdditionalPractice => 'ተጨማሪ ልምምድ ያስፈልገዋል';

  @override
  String get journeySurahMapTitle => 'የ114 ሱራዎች የሂፍዝ ካርታ';

  @override
  String journeyMilestonesTitle(int count) {
    return 'ምዕራፎች ($count)';
  }

  @override
  String get journeyMilestonesEmpty => 'ቋሚ እርምጃዎችን ሲወስዱ ስኬቶችዎ እዚህ ይታያሉ።';

  @override
  String journeyConsistencyTitle(int count) {
    return 'የቀጣይነት ታሪክ ($count ቀናት)';
  }

  @override
  String get statSurahs => 'ሱራዎች';

  @override
  String get statAyahs => 'አያቶች';

  @override
  String get statLines => 'መስመሮች';

  @override
  String get partnerTitle => 'የተጠያቂነት አጋር';

  @override
  String get partnerPrivacyDesc =>
      'በነባሪ የግል ነው። አጋርዎ ዛሬ ክፍለ ጊዜ ማጠናቀቅዎን እና የቀጣይነት ማጠቃለያዎን ብቻ ያያል — የሶላት መረጃ ወይም የማስታወስ ዝርዝር መቼም አይታይም።';

  @override
  String get createInviteCode => 'የግብዣ ኮድ ፍጠር';

  @override
  String get haveInviteCode => 'የግብዣ ኮድ አለዎት?';

  @override
  String get enterInviteCode => 'ባለ 8 ፊደል የግብዣ ኮድ ያስገቡ';

  @override
  String get pairWithPartner => 'ከአጋር ጋር ተጣመር';

  @override
  String get shareInviteCodeTitle => 'የግብዣ ኮድዎን ያጋሩ';

  @override
  String get waitingForPartner => 'አጋርዎ እስኪቀበል በመጠበቅ ላይ።';

  @override
  String get yourPartnerFallback => 'አጋርዎ';

  @override
  String get completedTodayYes => 'የዛሬውን ክፍለ ጊዜ አጠናቋል፡ አዎ';

  @override
  String get completedTodayNo => 'የዛሬውን ክፍለ ጊዜ አጠናቋል፡ ገና';

  @override
  String consistencySummaryLine(int d7, int d30) {
    return 'ቀጣይነት፡ $d7 ቀናት (7ቀ) · $d30 ቀናት (30ቀ)';
  }

  @override
  String get optionalNoteForPartner => 'ለአጋርዎ አማራጭ መልእክት';

  @override
  String get sendEncouragement => 'ማበረታቻ ላክ';

  @override
  String get weeklyCheckin => 'ሳምንታዊ ጥያቄ';

  @override
  String get helpMeReturn => 'እንድመለስ እርዳኝ';

  @override
  String get shareMyMilestones => 'ምዕራፎቼን ከአጋር ጋር አጋራ';

  @override
  String get shareMyMilestonesSubtitle =>
      'በነባሪ ዝግ ነው። ሶላት እና ግምገማ ሁልጊዜ የግል ናቸው።';

  @override
  String get unpairAction => 'ጥምረት አቋርጥ';

  @override
  String get blockAndReport => 'አግድ እና ሪፖርት አድርግ';

  @override
  String get resetLinkSent => 'ለዚያ ኢሜይል መለያ ካለ የዳግም ማስጀመሪያ አገናኝ ተልኳል።';

  @override
  String get fieldRequired => 'ይህ መስክ አስፈላጊ ነው';

  @override
  String get invalidEmail => 'እባክዎ ትክክለኛ ኢሜይል ያስገቡ';

  @override
  String get passwordTooShort => 'የይለፍ ቃል ቢያንስ 8 ቁምፊዎች መሆን አለበት';

  @override
  String get passwordsDoNotMatch => 'የይለፍ ቃሎቹ አይዛመዱም';

  @override
  String surahNumberLabel(int number) {
    return 'ሱራ $number';
  }

  @override
  String surahCountPage(int count, int page) {
    return '$count አያቶች · ገጽ $page';
  }

  @override
  String pageLinesRef(int page, int start, int end) {
    return 'ገጽ $page፣ መስመር $start–$end';
  }

  @override
  String pageLineRef(int page, int line) {
    return 'ገጽ $page፣ መስመር $line';
  }

  @override
  String get categoryNewHifz => 'አዲስ ሂፍዝ';

  @override
  String get categoryRecentRevision => 'የቅርብ ክለሳ';

  @override
  String get categoryLongTermRevision => 'የረጅም ጊዜ ክለሳ';

  @override
  String get salahSuggestionMemorized => 'አማራጭ ምክር፡ የተሸመደደ ሱራ';

  @override
  String get salahSuggestionSteady => 'አማራጭ ምክር፡ ቋሚ ክለሳ';

  @override
  String get salahSuggestionRecent => 'አማራጭ ምክር፡ በቅርቡ የተሸመደደ';

  @override
  String get salahSuggestionShort => 'አማራጭ ምክር፡ አጭር የተሸመደደ ሱራ';

  @override
  String get salahSuggestionPractice => 'አማራጭ ምክር፡ ልምምድ የሚፈልግ ክፍል';

  @override
  String get milestoneBeginningTitle => 'የመጀመሪያ እርምጃዎች';

  @override
  String get milestoneBeginningDesc => 'የመጀመሪያዎቹን የቁርአን መስመሮች ሽምደዳ አጠናቀዋል።';

  @override
  String milestoneConsistencyTitle(int count) {
    return '$count ክፍለ ጊዜያት';
  }

  @override
  String milestoneConsistencyDesc(int count) {
    return 'ለ$count የሽምደዳ ወይም የክለሳ ክፍለ ጊዜያት በጽናት ተገኝተዋል።';
  }

  @override
  String milestoneLinesTitle(int count) {
    return '$count መስመሮች ተሸምድደዋል';
  }

  @override
  String milestoneLinesDesc(int count) {
    return '$count የቁርአን መስመሮችን በልብዎ ይዘዋል።';
  }

  @override
  String get milestoneSurahSingleTitle => 'የመጀመሪያ ሙሉ ሱራ';

  @override
  String milestoneSurahsTitle(int count) {
    return '$count ሙሉ ሱራዎች';
  }

  @override
  String get milestoneSurahSingleDesc => 'የ1 ሱራ ሽምደዳ አጠናቀዋል።';

  @override
  String milestoneSurahsDesc(int count) {
    return 'የ$count ሱራዎችን ሽምደዳ አጠናቀዋል።';
  }

  @override
  String milestoneRevisionsTitle(int count) {
    return '$count ክለሳዎች';
  }

  @override
  String milestoneRevisionsDesc(int count) {
    return '$count የክለሳ ግምገማዎችን አጠናቀዋል።';
  }

  @override
  String get milestoneRetentionTitle => 'ጥልቅ ማስታወስ';

  @override
  String get milestoneRetentionDesc => 'የረጅም ጊዜ የክለሳ ክፍልን በተሳካ ሁኔታ አስታውሰዋል።';

  @override
  String get milestoneCommunityTitle => 'የመጀመሪያ መልእክት';

  @override
  String get milestoneCommunityDesc =>
      'ለተጠያቂነት አጋርዎ የመጀመሪያውን የማበረታቻ መልእክት ልከዋል።';
}
