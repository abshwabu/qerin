// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hifz Companion';

  @override
  String get tagline => 'Small daily steps. Steady heart. Progress never lost.';

  @override
  String get navHome => 'Home';

  @override
  String get navHifz => 'Hifz';

  @override
  String get navCommunity => 'Community';

  @override
  String get navJourney => 'Journey';

  @override
  String get navProfile => 'Profile';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle =>
      'Continue your Quran memorization at your own pace.';

  @override
  String get registerTitle => 'Begin your journey';

  @override
  String get registerSubtitle =>
      'No deadlines. No shame. Just steady daily connection.';

  @override
  String get forgotPasswordTitle => 'Reset password';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your email and we will send a reset link.';

  @override
  String get nameLabel => 'Name';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get confirmPasswordLabel => 'Confirm Password';

  @override
  String get preferredLanguageLabel => 'Preferred Language';

  @override
  String get dailyGoalLabel => 'Daily Goal (minutes)';

  @override
  String get loginButton => 'Sign In';

  @override
  String get registerButton => 'Create Account';

  @override
  String get sendResetLinkButton => 'Send Reset Link';

  @override
  String get forgotPasswordLink => 'Forgot password?';

  @override
  String get noAccountPrompt => 'New to Hifz Companion?';

  @override
  String get createAccountLink => 'Create an account';

  @override
  String get haveAccountPrompt => 'Already have an account?';

  @override
  String get signInLink => 'Sign in';

  @override
  String get backToLogin => 'Back to sign in';

  @override
  String get logoutButton => 'Sign Out';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageAmharic => 'አማርኛ';

  @override
  String homeGreeting(String name) {
    return 'As-salamu alaykum, $name';
  }

  @override
  String get homeDailyCommitment => 'Today\'s gentle commitment';

  @override
  String get homeDailyCommitmentDesc =>
      '3–5 lines · 10–20 minutes · At your own pace';

  @override
  String homePlanSummary(int lines, int minutes, String sessionTime) {
    return '$lines lines · $minutes min · after $sessionTime';
  }

  @override
  String get continueHifz => 'Continue Hifz';

  @override
  String get revisionCardTitle => 'Spaced-Repetition Revision';

  @override
  String revisionCardSubtitle(int count, String preference) {
    return 'Memorized in library: $count surahs · Revision: $preference';
  }

  @override
  String get salahCardTitle => 'Salah Revision (Private & Optional)';

  @override
  String get salahCardSubtitle =>
      'Optional personal suggestions per prayer · Never shared';

  @override
  String restingBanner(String date) {
    return 'Resting gently until $date. Your progress is safe.';
  }

  @override
  String get recoveryDefaultMessage =>
      'You missed a session. That is okay. Let\'s take a small step today.';

  @override
  String get recoveryShortRevision => 'Short revision';

  @override
  String get recoveryMessagePartner => 'Message partner';

  @override
  String get recoveryAdjustCommitment => 'Adjust commitment';

  @override
  String get recoveryRequestBreak => 'Request a break';

  @override
  String get restBreakTitle => 'Take a temporary break';

  @override
  String get restBreakDesc =>
      'Your progress and milestones stay completely safe while expectations pause.';

  @override
  String restForDays(int days) {
    return 'Rest for $days days';
  }

  @override
  String get homePlaceholderTitle => 'Daily Sanctuary';

  @override
  String get homePlaceholderDesc =>
      'Your daily memorization queue and Salah revision prompts will appear here.';

  @override
  String get hifzPlaceholderTitle => 'Memorization & Revision';

  @override
  String get hifzPlaceholderDesc =>
      'Spaced-repetition revision and new ayah lines will live here.';

  @override
  String get communityPlaceholderTitle => 'Accountability Circle';

  @override
  String get communityPlaceholderDesc =>
      'Connect gently with an accountability partner for mutual encouragement.';

  @override
  String get journeyPlaceholderTitle => 'Your Journey';

  @override
  String get journeyPlaceholderDesc =>
      'A calm record of every ayah you have touched. Progress is never deleted.';

  @override
  String get profileTitle => 'Profile & Preferences';

  @override
  String profileDailyGoal(int minutes) {
    return '$minutes min / day';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String linesShort(int lines) {
    return '$lines lines';
  }

  @override
  String get dailyCommitmentTitle => 'Daily Commitment';

  @override
  String get dailyTimeLabel => 'Daily Time';

  @override
  String get dailyLinesLabel => 'Daily Lines';

  @override
  String get revisionPreferenceLabel => 'Revision Preference';

  @override
  String get prefLight => 'Light';

  @override
  String get prefBalanced => 'Balanced';

  @override
  String get prefIntensive => 'Intensive';

  @override
  String get reciterLabel => 'Reciter';

  @override
  String get preferredReciterLabel => 'Preferred Reciter';

  @override
  String get notificationsTitle => 'Notifications & Quiet Hours';

  @override
  String get notificationsLoadHint =>
      'Notification preferences load when online.';

  @override
  String get sessionReminderLabel => 'Session reminder';

  @override
  String get revisionReminderLabel => 'Due-revision reminder';

  @override
  String get partnerEncouragementLabel => 'Partner encouragement';

  @override
  String get quietHoursLabel => 'Quiet hours';

  @override
  String quietHoursSubtitle(String start, String end) {
    return '$start – $end · Max 2 reminders/day';
  }

  @override
  String onboardingStepOf(int step) {
    return 'Step $step of 3';
  }

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingBeginPlan => 'Begin My Plan';

  @override
  String get onboardingAssessmentTitle => 'Your starting point';

  @override
  String get onboardingAssessmentSubtitle =>
      'No deadlines, no shame. Tell us where you are today.';

  @override
  String get onboardingCurrentLevel => 'Current level';

  @override
  String get levelBeginner => 'Beginner';

  @override
  String get levelIntermediate => 'Intermediate';

  @override
  String get levelAdvanced => 'Advanced';

  @override
  String get onboardingHasTeacher => 'I have a teacher or Ustadha/Ustadh';

  @override
  String get onboardingSocialMode => 'How you prefer to learn';

  @override
  String get modeIndependent => 'Independent';

  @override
  String get modePartner => 'Partner';

  @override
  String get modeGroup => 'Group';

  @override
  String onboardingMemorizedCount(int count) {
    return 'Already-memorized surahs ($count selected)';
  }

  @override
  String get onboardingSearchSurah => 'Search surah by name or number...';

  @override
  String get onboardingCommitmentTitle => 'Your daily commitment';

  @override
  String get onboardingCommitmentSubtitle =>
      'Small, steady steps. You can adjust this anytime without losing progress.';

  @override
  String get onboardingDailyTarget => 'Daily target';

  @override
  String get onboardingSessionTime => 'Preferred session time';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String afterPrayer(String prayer) {
    return 'After $prayer';
  }

  @override
  String get sessionCustom => 'Custom';

  @override
  String get customTimeHint => 'Custom time (e.g. 06:30 or Before sleep)';

  @override
  String get onboardingPathwayTitle => 'Your suggested pathway';

  @override
  String get onboardingPathwaySubtitle =>
      'A gentle Juz Amma path, or pick any surah to begin with.';

  @override
  String get onboardingStartingSurah => 'Starting surah (optional override)';

  @override
  String get onboardingUseDefaultPathway => 'Use suggested Juz Amma pathway';

  @override
  String onboardingPathwaySummary(int lines, int minutes, String preference) {
    return '$lines lines/day · $minutes min · $preference revision';
  }

  @override
  String onboardingMemorizedSummary(int count) {
    return '$count memorized surahs added to your revision library.';
  }

  @override
  String onboardingNextUp(String surahs) {
    return 'Next up: $surahs';
  }

  @override
  String surahSubtitle(String english, int count, int page) {
    return '$english · $count ayahs · p.$page';
  }

  @override
  String get surahNotFound => 'Surah not found';

  @override
  String ayahRangeLabel(String lineRef, int start, int end) {
    return '$lineRef · Ayahs $start–$end';
  }

  @override
  String pageJuzLabel(int page, int juz) {
    return 'Page $page · Juz $juz';
  }

  @override
  String tapToRevealAyah(int number) {
    return 'Tap to reveal ayah $number';
  }

  @override
  String get hideText => 'Hide Text';

  @override
  String get showText => 'Show Text';

  @override
  String get decreaseFontSize => 'Decrease font size';

  @override
  String get increaseFontSize => 'Increase font size';

  @override
  String get readyToPlay => 'Ready to play';

  @override
  String ayahLabel(String key) {
    return 'Ayah $key';
  }

  @override
  String repeatSpeedLabel(int current, int total, String speed) {
    return 'Repeat $current/$total · ${speed}x';
  }

  @override
  String repeatPerAyahMenu(int count) {
    return '${count}x per ayah';
  }

  @override
  String get repeatRangeTooltip => 'Repeat range';

  @override
  String get playbackSpeedTooltip => 'Playback speed';

  @override
  String get cacheAudioTooltip => 'Cache audio offline';

  @override
  String get audioCachedTooltip => 'Audio cached offline';

  @override
  String get sessionTitle => 'Hifz Session';

  @override
  String get sessionNoPortion => 'No portion available';

  @override
  String get sessionStep1 => '1. Today’s Portion';

  @override
  String get sessionStep2 => '2. Listen to Recitation';

  @override
  String get sessionStep3 => '3. Read & Repeat';

  @override
  String get sessionStep4 => '4. Memorize Line by Line';

  @override
  String get sessionStep5 => '5. Connect Lines Together';

  @override
  String get sessionStep6 => '6. Recite Without Looking';

  @override
  String get sessionStep7 => '7. Test Whole Portion';

  @override
  String get sessionStep8 => '8. Self-Assess & Complete';

  @override
  String get sessionOrientHint =>
      'Take a calm breath. Read the portion once to orient yourself.';

  @override
  String get sessionBack => 'Back';

  @override
  String get sessionNextStep => 'Next Step';

  @override
  String get honestSelfAssessment => 'Honest self-assessment';

  @override
  String get honestSelfAssessmentDesc =>
      'No pressure. If it is not memorized yet, it will stay as your gentle target tomorrow.';

  @override
  String get confirmAttemptedLabel => 'I attempted memorizing this portion';

  @override
  String get confirmSelfTestedLabel => 'I self-tested without looking';

  @override
  String get howDidRecallFeel => 'How did recall feel?';

  @override
  String get qualityStrong => 'Strong';

  @override
  String get qualityModerate => 'Moderate';

  @override
  String get qualityWeak => 'Weak';

  @override
  String get qualityNotMemorized => 'Not memorized';

  @override
  String get completeSessionButton => 'Complete Session';

  @override
  String get revisionDashboardTitle => 'Revision Dashboard';

  @override
  String get todaysRevisionProgress => 'Today’s Revision Progress';

  @override
  String revisionProgressSummary(int completed, int cap) {
    return '$completed / $cap portions reviewed';
  }

  @override
  String revisionBacklogSpread(int days) {
    return ' · Backlog gently spread over $days days';
  }

  @override
  String dueTodayTitle(int count) {
    return 'Due Today ($count)';
  }

  @override
  String get dueTodayEmpty => 'All caught up for today.';

  @override
  String weakPortionsTitle(int count) {
    return 'Weak Portions ($count)';
  }

  @override
  String get weakPortionsEmpty => 'No weak portions right now.';

  @override
  String recentlyMemorizedTitle(int count) {
    return 'Recently Memorized ($count)';
  }

  @override
  String get recentlyMemorizedEmpty => 'No recent memorization items yet.';

  @override
  String longTermRevisionTitle(int count) {
    return 'Long-Term Revision ($count)';
  }

  @override
  String get longTermRevisionEmpty =>
      'Long-term items will appear as intervals grow.';

  @override
  String get reviewAction => 'Review';

  @override
  String intervalCategoryLabel(int days, String category) {
    return 'Interval: ${days}d · $category';
  }

  @override
  String get salahRevisionTitle => 'Salah Revision';

  @override
  String get salahDefaultNote =>
      'Optional personal suggestions — not requirements. Never shared.';

  @override
  String get salahSavedPrivately => 'Saved privately. No streaks, no pressure.';

  @override
  String get salahChoosePrompt => 'Tap to choose an optional portion';

  @override
  String get salahNoMemorizedSurahs =>
      'Memorize a surah first to add it to your Salah revision.';

  @override
  String salahFullSurah(int count) {
    return 'Full surah (1–$count)';
  }

  @override
  String get salahPartialSurah => 'Partial (select ayahs)';

  @override
  String get salahStartAyah => 'Start ayah';

  @override
  String get salahEndAyah => 'End ayah';

  @override
  String salahSaveForPrayer(String prayer) {
    return 'Save for $prayer';
  }

  @override
  String get salahReadSurah => 'Read surah';

  @override
  String get changeAction => 'Change';

  @override
  String get chooseAction => 'Choose';

  @override
  String get recitedInSalah => 'Recited in Salah';

  @override
  String get recitedOutsideSalah => 'Recited outside Salah';

  @override
  String get needsAdditionalPractice => 'Needs additional practice';

  @override
  String get journeySurahMapTitle => '114-Surah Memorization Map';

  @override
  String journeyMilestonesTitle(int count) {
    return 'Milestones ($count)';
  }

  @override
  String get journeyMilestonesEmpty =>
      'Your milestones will appear here as you take steady steps.';

  @override
  String journeyConsistencyTitle(int count) {
    return 'Consistency History ($count days)';
  }

  @override
  String get statSurahs => 'Surahs';

  @override
  String get statAyahs => 'Ayahs';

  @override
  String get statLines => 'Lines';

  @override
  String get partnerTitle => 'Accountability Partner';

  @override
  String get partnerPrivacyDesc =>
      'Private by default. Your partner only sees whether you completed a session today and your streak-free consistency summary — never Salah data or recall details.';

  @override
  String get createInviteCode => 'Create Invite Code';

  @override
  String get haveInviteCode => 'Have an invite code?';

  @override
  String get enterInviteCode => 'Enter 8-character invite code';

  @override
  String get pairWithPartner => 'Pair with Partner';

  @override
  String get shareInviteCodeTitle => 'Share your invite code';

  @override
  String get waitingForPartner => 'Waiting for your partner to accept.';

  @override
  String get yourPartnerFallback => 'Your Partner';

  @override
  String get completedTodayYes => 'Completed session today: Yes';

  @override
  String get completedTodayNo => 'Completed session today: Not yet';

  @override
  String consistencySummaryLine(int d7, int d30) {
    return 'Consistency: $d7 days (7d) · $d30 days (30d)';
  }

  @override
  String get optionalNoteForPartner => 'Optional note for your partner';

  @override
  String get sendEncouragement => 'Send Encouragement';

  @override
  String get weeklyCheckin => 'Weekly Check-In';

  @override
  String get helpMeReturn => 'Help Me Return';

  @override
  String get shareMyMilestones => 'Share my milestones with partner';

  @override
  String get shareMyMilestonesSubtitle =>
      'Off by default. Salah & recall stay private.';

  @override
  String get unpairAction => 'Unpair';

  @override
  String get blockAndReport => 'Block & Report';

  @override
  String get resetLinkSent =>
      'If an account exists for that email, a reset link has been sent.';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get invalidEmail => 'Please enter a valid email address';

  @override
  String get passwordTooShort => 'Password must be at least 8 characters';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String surahNumberLabel(int number) {
    return 'Surah $number';
  }

  @override
  String surahCountPage(int count, int page) {
    return '$count ayahs · p.$page';
  }

  @override
  String pageLinesRef(int page, int start, int end) {
    return 'Page $page, Lines $start–$end';
  }

  @override
  String pageLineRef(int page, int line) {
    return 'Page $page, Line $line';
  }

  @override
  String get categoryNewHifz => 'New Hifz';

  @override
  String get categoryRecentRevision => 'Recent Revision';

  @override
  String get categoryLongTermRevision => 'Long-Term Revision';

  @override
  String get salahSuggestionMemorized =>
      'Optional suggestion: a memorized surah';

  @override
  String get salahSuggestionSteady => 'Optional suggestion: steady review';

  @override
  String get salahSuggestionRecent => 'Optional suggestion: recently memorized';

  @override
  String get salahSuggestionShort =>
      'Optional suggestion: short memorized surah';

  @override
  String get salahSuggestionPractice =>
      'Optional suggestion: portion needing practice';

  @override
  String get milestoneBeginningTitle => 'First Steps';

  @override
  String get milestoneBeginningDesc =>
      'Completed your first lines of Quran memorization.';

  @override
  String milestoneConsistencyTitle(int count) {
    return '$count Sessions';
  }

  @override
  String milestoneConsistencyDesc(int count) {
    return 'Showed up steadily for $count memorization or revision sessions.';
  }

  @override
  String milestoneLinesTitle(int count) {
    return '$count Lines Memorized';
  }

  @override
  String milestoneLinesDesc(int count) {
    return 'Carried $count lines of the Quran in your heart.';
  }

  @override
  String get milestoneSurahSingleTitle => 'First Complete Surah';

  @override
  String milestoneSurahsTitle(int count) {
    return '$count Complete Surahs';
  }

  @override
  String get milestoneSurahSingleDesc => 'Completed memorization of 1 surah.';

  @override
  String milestoneSurahsDesc(int count) {
    return 'Completed memorization of $count surahs.';
  }

  @override
  String milestoneRevisionsTitle(int count) {
    return '$count Revisions';
  }

  @override
  String milestoneRevisionsDesc(int count) {
    return 'Completed $count spaced-repetition reviews.';
  }

  @override
  String get milestoneRetentionTitle => 'Deep Retention';

  @override
  String get milestoneRetentionDesc =>
      'Successfully recalled a long-term revision portion.';

  @override
  String get milestoneCommunityTitle => 'First Check-In';

  @override
  String get milestoneCommunityDesc =>
      'Sent your first gentle check-in to an accountability partner.';
}
