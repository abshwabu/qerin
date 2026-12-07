import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Hifz Companion'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Small daily steps. Steady heart. Progress never lost.'**
  String get tagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navHifz.
  ///
  /// In en, this message translates to:
  /// **'Hifz'**
  String get navHifz;

  /// No description provided for @navCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get navCommunity;

  /// No description provided for @navJourney.
  ///
  /// In en, this message translates to:
  /// **'Journey'**
  String get navJourney;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Continue your Quran memorization at your own pace.'**
  String get loginSubtitle;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Begin your journey'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No deadlines. No shame. Just steady daily connection.'**
  String get registerSubtitle;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we will send a reset link.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordLabel;

  /// No description provided for @preferredLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Preferred Language'**
  String get preferredLanguageLabel;

  /// No description provided for @dailyGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily Goal (minutes)'**
  String get dailyGoalLabel;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get loginButton;

  /// No description provided for @registerButton.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerButton;

  /// No description provided for @sendResetLinkButton.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get sendResetLinkButton;

  /// No description provided for @forgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordLink;

  /// No description provided for @noAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'New to Hifz Companion?'**
  String get noAccountPrompt;

  /// No description provided for @createAccountLink.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAccountLink;

  /// No description provided for @haveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccountPrompt;

  /// No description provided for @signInLink.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInLink;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get backToLogin;

  /// No description provided for @logoutButton.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get logoutButton;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageAmharic.
  ///
  /// In en, this message translates to:
  /// **'አማርኛ'**
  String get languageAmharic;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'As-salamu alaykum, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeDailyCommitment.
  ///
  /// In en, this message translates to:
  /// **'Today\'s gentle commitment'**
  String get homeDailyCommitment;

  /// No description provided for @homeDailyCommitmentDesc.
  ///
  /// In en, this message translates to:
  /// **'3–5 lines · 10–20 minutes · At your own pace'**
  String get homeDailyCommitmentDesc;

  /// No description provided for @homePlanSummary.
  ///
  /// In en, this message translates to:
  /// **'{lines} lines · {minutes} min · after {sessionTime}'**
  String homePlanSummary(int lines, int minutes, String sessionTime);

  /// No description provided for @continueHifz.
  ///
  /// In en, this message translates to:
  /// **'Continue Hifz'**
  String get continueHifz;

  /// No description provided for @revisionCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Spaced-Repetition Revision'**
  String get revisionCardTitle;

  /// No description provided for @revisionCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Memorized in library: {count} surahs · Revision: {preference}'**
  String revisionCardSubtitle(int count, String preference);

  /// No description provided for @salahCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Salah Revision (Private & Optional)'**
  String get salahCardTitle;

  /// No description provided for @salahCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Optional personal suggestions per prayer · Never shared'**
  String get salahCardSubtitle;

  /// No description provided for @restingBanner.
  ///
  /// In en, this message translates to:
  /// **'Resting gently until {date}. Your progress is safe.'**
  String restingBanner(String date);

  /// No description provided for @recoveryDefaultMessage.
  ///
  /// In en, this message translates to:
  /// **'You missed a session. That is okay. Let\'s take a small step today.'**
  String get recoveryDefaultMessage;

  /// No description provided for @recoveryShortRevision.
  ///
  /// In en, this message translates to:
  /// **'Short revision'**
  String get recoveryShortRevision;

  /// No description provided for @recoveryMessagePartner.
  ///
  /// In en, this message translates to:
  /// **'Message partner'**
  String get recoveryMessagePartner;

  /// No description provided for @recoveryAdjustCommitment.
  ///
  /// In en, this message translates to:
  /// **'Adjust commitment'**
  String get recoveryAdjustCommitment;

  /// No description provided for @recoveryRequestBreak.
  ///
  /// In en, this message translates to:
  /// **'Request a break'**
  String get recoveryRequestBreak;

  /// No description provided for @restBreakTitle.
  ///
  /// In en, this message translates to:
  /// **'Take a temporary break'**
  String get restBreakTitle;

  /// No description provided for @restBreakDesc.
  ///
  /// In en, this message translates to:
  /// **'Your progress and milestones stay completely safe while expectations pause.'**
  String get restBreakDesc;

  /// No description provided for @restForDays.
  ///
  /// In en, this message translates to:
  /// **'Rest for {days} days'**
  String restForDays(int days);

  /// No description provided for @homePlaceholderTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Sanctuary'**
  String get homePlaceholderTitle;

  /// No description provided for @homePlaceholderDesc.
  ///
  /// In en, this message translates to:
  /// **'Your daily memorization queue and Salah revision prompts will appear here.'**
  String get homePlaceholderDesc;

  /// No description provided for @hifzPlaceholderTitle.
  ///
  /// In en, this message translates to:
  /// **'Memorization & Revision'**
  String get hifzPlaceholderTitle;

  /// No description provided for @hifzPlaceholderDesc.
  ///
  /// In en, this message translates to:
  /// **'Spaced-repetition revision and new ayah lines will live here.'**
  String get hifzPlaceholderDesc;

  /// No description provided for @communityPlaceholderTitle.
  ///
  /// In en, this message translates to:
  /// **'Accountability Circle'**
  String get communityPlaceholderTitle;

  /// No description provided for @communityPlaceholderDesc.
  ///
  /// In en, this message translates to:
  /// **'Connect gently with an accountability partner for mutual encouragement.'**
  String get communityPlaceholderDesc;

  /// No description provided for @journeyPlaceholderTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Journey'**
  String get journeyPlaceholderTitle;

  /// No description provided for @journeyPlaceholderDesc.
  ///
  /// In en, this message translates to:
  /// **'A calm record of every ayah you have touched. Progress is never deleted.'**
  String get journeyPlaceholderDesc;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile & Preferences'**
  String get profileTitle;

  /// No description provided for @profileDailyGoal.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min / day'**
  String profileDailyGoal(int minutes);

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// No description provided for @linesShort.
  ///
  /// In en, this message translates to:
  /// **'{lines} lines'**
  String linesShort(int lines);

  /// No description provided for @dailyCommitmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Commitment'**
  String get dailyCommitmentTitle;

  /// No description provided for @dailyTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily Time'**
  String get dailyTimeLabel;

  /// No description provided for @dailyLinesLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily Lines'**
  String get dailyLinesLabel;

  /// No description provided for @revisionPreferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Revision Preference'**
  String get revisionPreferenceLabel;

  /// No description provided for @prefLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get prefLight;

  /// No description provided for @prefBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get prefBalanced;

  /// No description provided for @prefIntensive.
  ///
  /// In en, this message translates to:
  /// **'Intensive'**
  String get prefIntensive;

  /// No description provided for @reciterLabel.
  ///
  /// In en, this message translates to:
  /// **'Reciter'**
  String get reciterLabel;

  /// No description provided for @preferredReciterLabel.
  ///
  /// In en, this message translates to:
  /// **'Preferred Reciter'**
  String get preferredReciterLabel;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications & Quiet Hours'**
  String get notificationsTitle;

  /// No description provided for @notificationsLoadHint.
  ///
  /// In en, this message translates to:
  /// **'Notification preferences load when online.'**
  String get notificationsLoadHint;

  /// No description provided for @sessionReminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Session reminder'**
  String get sessionReminderLabel;

  /// No description provided for @revisionReminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Due-revision reminder'**
  String get revisionReminderLabel;

  /// No description provided for @partnerEncouragementLabel.
  ///
  /// In en, this message translates to:
  /// **'Partner encouragement'**
  String get partnerEncouragementLabel;

  /// No description provided for @quietHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get quietHoursLabel;

  /// No description provided for @quietHoursSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end} · Max 2 reminders/day'**
  String quietHoursSubtitle(String start, String end);

  /// No description provided for @onboardingStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of 3'**
  String onboardingStepOf(int step);

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// No description provided for @onboardingBeginPlan.
  ///
  /// In en, this message translates to:
  /// **'Begin My Plan'**
  String get onboardingBeginPlan;

  /// No description provided for @onboardingAssessmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Your starting point'**
  String get onboardingAssessmentTitle;

  /// No description provided for @onboardingAssessmentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No deadlines, no shame. Tell us where you are today.'**
  String get onboardingAssessmentSubtitle;

  /// No description provided for @onboardingCurrentLevel.
  ///
  /// In en, this message translates to:
  /// **'Current level'**
  String get onboardingCurrentLevel;

  /// No description provided for @levelBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get levelBeginner;

  /// No description provided for @levelIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get levelIntermediate;

  /// No description provided for @levelAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get levelAdvanced;

  /// No description provided for @onboardingHasTeacher.
  ///
  /// In en, this message translates to:
  /// **'I have a teacher or Ustadha/Ustadh'**
  String get onboardingHasTeacher;

  /// No description provided for @onboardingSocialMode.
  ///
  /// In en, this message translates to:
  /// **'How you prefer to learn'**
  String get onboardingSocialMode;

  /// No description provided for @modeIndependent.
  ///
  /// In en, this message translates to:
  /// **'Independent'**
  String get modeIndependent;

  /// No description provided for @modePartner.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get modePartner;

  /// No description provided for @modeGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get modeGroup;

  /// No description provided for @onboardingMemorizedCount.
  ///
  /// In en, this message translates to:
  /// **'Already-memorized surahs ({count} selected)'**
  String onboardingMemorizedCount(int count);

  /// No description provided for @onboardingSearchSurah.
  ///
  /// In en, this message translates to:
  /// **'Search surah by name or number...'**
  String get onboardingSearchSurah;

  /// No description provided for @onboardingCommitmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Your daily commitment'**
  String get onboardingCommitmentTitle;

  /// No description provided for @onboardingCommitmentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Small, steady steps. You can adjust this anytime without losing progress.'**
  String get onboardingCommitmentSubtitle;

  /// No description provided for @onboardingDailyTarget.
  ///
  /// In en, this message translates to:
  /// **'Daily target'**
  String get onboardingDailyTarget;

  /// No description provided for @onboardingSessionTime.
  ///
  /// In en, this message translates to:
  /// **'Preferred session time'**
  String get onboardingSessionTime;

  /// No description provided for @prayerFajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get prayerFajr;

  /// No description provided for @prayerDhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get prayerDhuhr;

  /// No description provided for @prayerAsr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get prayerIsha;

  /// No description provided for @afterPrayer.
  ///
  /// In en, this message translates to:
  /// **'After {prayer}'**
  String afterPrayer(String prayer);

  /// No description provided for @sessionCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get sessionCustom;

  /// No description provided for @customTimeHint.
  ///
  /// In en, this message translates to:
  /// **'Custom time (e.g. 06:30 or Before sleep)'**
  String get customTimeHint;

  /// No description provided for @onboardingPathwayTitle.
  ///
  /// In en, this message translates to:
  /// **'Your suggested pathway'**
  String get onboardingPathwayTitle;

  /// No description provided for @onboardingPathwaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'A gentle Juz Amma path, or pick any surah to begin with.'**
  String get onboardingPathwaySubtitle;

  /// No description provided for @onboardingStartingSurah.
  ///
  /// In en, this message translates to:
  /// **'Starting surah (optional override)'**
  String get onboardingStartingSurah;

  /// No description provided for @onboardingUseDefaultPathway.
  ///
  /// In en, this message translates to:
  /// **'Use suggested Juz Amma pathway'**
  String get onboardingUseDefaultPathway;

  /// No description provided for @onboardingPathwaySummary.
  ///
  /// In en, this message translates to:
  /// **'{lines} lines/day · {minutes} min · {preference} revision'**
  String onboardingPathwaySummary(int lines, int minutes, String preference);

  /// No description provided for @onboardingMemorizedSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} memorized surahs added to your revision library.'**
  String onboardingMemorizedSummary(int count);

  /// No description provided for @onboardingNextUp.
  ///
  /// In en, this message translates to:
  /// **'Next up: {surahs}'**
  String onboardingNextUp(String surahs);

  /// No description provided for @surahSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{english} · {count} ayahs · p.{page}'**
  String surahSubtitle(String english, int count, int page);

  /// No description provided for @surahNotFound.
  ///
  /// In en, this message translates to:
  /// **'Surah not found'**
  String get surahNotFound;

  /// No description provided for @ayahRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'{lineRef} · Ayahs {start}–{end}'**
  String ayahRangeLabel(String lineRef, int start, int end);

  /// No description provided for @pageJuzLabel.
  ///
  /// In en, this message translates to:
  /// **'Page {page} · Juz {juz}'**
  String pageJuzLabel(int page, int juz);

  /// No description provided for @tapToRevealAyah.
  ///
  /// In en, this message translates to:
  /// **'Tap to reveal ayah {number}'**
  String tapToRevealAyah(int number);

  /// No description provided for @hideText.
  ///
  /// In en, this message translates to:
  /// **'Hide Text'**
  String get hideText;

  /// No description provided for @showText.
  ///
  /// In en, this message translates to:
  /// **'Show Text'**
  String get showText;

  /// No description provided for @decreaseFontSize.
  ///
  /// In en, this message translates to:
  /// **'Decrease font size'**
  String get decreaseFontSize;

  /// No description provided for @increaseFontSize.
  ///
  /// In en, this message translates to:
  /// **'Increase font size'**
  String get increaseFontSize;

  /// No description provided for @readyToPlay.
  ///
  /// In en, this message translates to:
  /// **'Ready to play'**
  String get readyToPlay;

  /// No description provided for @ayahLabel.
  ///
  /// In en, this message translates to:
  /// **'Ayah {key}'**
  String ayahLabel(String key);

  /// No description provided for @repeatSpeedLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat {current}/{total} · {speed}x'**
  String repeatSpeedLabel(int current, int total, String speed);

  /// No description provided for @repeatPerAyahMenu.
  ///
  /// In en, this message translates to:
  /// **'{count}x per ayah'**
  String repeatPerAyahMenu(int count);

  /// No description provided for @repeatRangeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Repeat range'**
  String get repeatRangeTooltip;

  /// No description provided for @playbackSpeedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Playback speed'**
  String get playbackSpeedTooltip;

  /// No description provided for @cacheAudioTooltip.
  ///
  /// In en, this message translates to:
  /// **'Cache audio offline'**
  String get cacheAudioTooltip;

  /// No description provided for @audioCachedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Audio cached offline'**
  String get audioCachedTooltip;

  /// No description provided for @sessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Hifz Session'**
  String get sessionTitle;

  /// No description provided for @sessionNoPortion.
  ///
  /// In en, this message translates to:
  /// **'No portion available'**
  String get sessionNoPortion;

  /// No description provided for @sessionStep1.
  ///
  /// In en, this message translates to:
  /// **'1. Today’s Portion'**
  String get sessionStep1;

  /// No description provided for @sessionStep2.
  ///
  /// In en, this message translates to:
  /// **'2. Listen to Recitation'**
  String get sessionStep2;

  /// No description provided for @sessionStep3.
  ///
  /// In en, this message translates to:
  /// **'3. Read & Repeat'**
  String get sessionStep3;

  /// No description provided for @sessionStep4.
  ///
  /// In en, this message translates to:
  /// **'4. Memorize Line by Line'**
  String get sessionStep4;

  /// No description provided for @sessionStep5.
  ///
  /// In en, this message translates to:
  /// **'5. Connect Lines Together'**
  String get sessionStep5;

  /// No description provided for @sessionStep6.
  ///
  /// In en, this message translates to:
  /// **'6. Recite Without Looking'**
  String get sessionStep6;

  /// No description provided for @sessionStep7.
  ///
  /// In en, this message translates to:
  /// **'7. Test Whole Portion'**
  String get sessionStep7;

  /// No description provided for @sessionStep8.
  ///
  /// In en, this message translates to:
  /// **'8. Self-Assess & Complete'**
  String get sessionStep8;

  /// No description provided for @sessionOrientHint.
  ///
  /// In en, this message translates to:
  /// **'Take a calm breath. Read the portion once to orient yourself.'**
  String get sessionOrientHint;

  /// No description provided for @sessionBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get sessionBack;

  /// No description provided for @sessionNextStep.
  ///
  /// In en, this message translates to:
  /// **'Next Step'**
  String get sessionNextStep;

  /// No description provided for @honestSelfAssessment.
  ///
  /// In en, this message translates to:
  /// **'Honest self-assessment'**
  String get honestSelfAssessment;

  /// No description provided for @honestSelfAssessmentDesc.
  ///
  /// In en, this message translates to:
  /// **'No pressure. If it is not memorized yet, it will stay as your gentle target tomorrow.'**
  String get honestSelfAssessmentDesc;

  /// No description provided for @confirmAttemptedLabel.
  ///
  /// In en, this message translates to:
  /// **'I attempted memorizing this portion'**
  String get confirmAttemptedLabel;

  /// No description provided for @confirmSelfTestedLabel.
  ///
  /// In en, this message translates to:
  /// **'I self-tested without looking'**
  String get confirmSelfTestedLabel;

  /// No description provided for @howDidRecallFeel.
  ///
  /// In en, this message translates to:
  /// **'How did recall feel?'**
  String get howDidRecallFeel;

  /// No description provided for @qualityStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get qualityStrong;

  /// No description provided for @qualityModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get qualityModerate;

  /// No description provided for @qualityWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get qualityWeak;

  /// No description provided for @qualityNotMemorized.
  ///
  /// In en, this message translates to:
  /// **'Not memorized'**
  String get qualityNotMemorized;

  /// No description provided for @completeSessionButton.
  ///
  /// In en, this message translates to:
  /// **'Complete Session'**
  String get completeSessionButton;

  /// No description provided for @revisionDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Revision Dashboard'**
  String get revisionDashboardTitle;

  /// No description provided for @todaysRevisionProgress.
  ///
  /// In en, this message translates to:
  /// **'Today’s Revision Progress'**
  String get todaysRevisionProgress;

  /// No description provided for @revisionProgressSummary.
  ///
  /// In en, this message translates to:
  /// **'{completed} / {cap} portions reviewed'**
  String revisionProgressSummary(int completed, int cap);

  /// No description provided for @revisionBacklogSpread.
  ///
  /// In en, this message translates to:
  /// **' · Backlog gently spread over {days} days'**
  String revisionBacklogSpread(int days);

  /// No description provided for @dueTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Due Today ({count})'**
  String dueTodayTitle(int count);

  /// No description provided for @dueTodayEmpty.
  ///
  /// In en, this message translates to:
  /// **'All caught up for today.'**
  String get dueTodayEmpty;

  /// No description provided for @weakPortionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Weak Portions ({count})'**
  String weakPortionsTitle(int count);

  /// No description provided for @weakPortionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No weak portions right now.'**
  String get weakPortionsEmpty;

  /// No description provided for @recentlyMemorizedTitle.
  ///
  /// In en, this message translates to:
  /// **'Recently Memorized ({count})'**
  String recentlyMemorizedTitle(int count);

  /// No description provided for @recentlyMemorizedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No recent memorization items yet.'**
  String get recentlyMemorizedEmpty;

  /// No description provided for @longTermRevisionTitle.
  ///
  /// In en, this message translates to:
  /// **'Long-Term Revision ({count})'**
  String longTermRevisionTitle(int count);

  /// No description provided for @longTermRevisionEmpty.
  ///
  /// In en, this message translates to:
  /// **'Long-term items will appear as intervals grow.'**
  String get longTermRevisionEmpty;

  /// No description provided for @reviewAction.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reviewAction;

  /// No description provided for @intervalCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Interval: {days}d · {category}'**
  String intervalCategoryLabel(int days, String category);

  /// No description provided for @salahRevisionTitle.
  ///
  /// In en, this message translates to:
  /// **'Salah Revision'**
  String get salahRevisionTitle;

  /// No description provided for @salahDefaultNote.
  ///
  /// In en, this message translates to:
  /// **'Optional personal suggestions — not requirements. Never shared.'**
  String get salahDefaultNote;

  /// No description provided for @salahSavedPrivately.
  ///
  /// In en, this message translates to:
  /// **'Saved privately. No streaks, no pressure.'**
  String get salahSavedPrivately;

  /// No description provided for @salahChoosePrompt.
  ///
  /// In en, this message translates to:
  /// **'Tap to choose an optional portion'**
  String get salahChoosePrompt;

  /// No description provided for @salahNoMemorizedSurahs.
  ///
  /// In en, this message translates to:
  /// **'Memorize a surah first to add it to your Salah revision.'**
  String get salahNoMemorizedSurahs;

  /// No description provided for @salahFullSurah.
  ///
  /// In en, this message translates to:
  /// **'Full surah (1–{count})'**
  String salahFullSurah(int count);

  /// No description provided for @salahPartialSurah.
  ///
  /// In en, this message translates to:
  /// **'Partial (select ayahs)'**
  String get salahPartialSurah;

  /// No description provided for @salahStartAyah.
  ///
  /// In en, this message translates to:
  /// **'Start ayah'**
  String get salahStartAyah;

  /// No description provided for @salahEndAyah.
  ///
  /// In en, this message translates to:
  /// **'End ayah'**
  String get salahEndAyah;

  /// No description provided for @salahSaveForPrayer.
  ///
  /// In en, this message translates to:
  /// **'Save for {prayer}'**
  String salahSaveForPrayer(String prayer);

  /// No description provided for @salahReadSurah.
  ///
  /// In en, this message translates to:
  /// **'Read surah'**
  String get salahReadSurah;

  /// No description provided for @changeAction.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeAction;

  /// No description provided for @chooseAction.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get chooseAction;

  /// No description provided for @recitedInSalah.
  ///
  /// In en, this message translates to:
  /// **'Recited in Salah'**
  String get recitedInSalah;

  /// No description provided for @recitedOutsideSalah.
  ///
  /// In en, this message translates to:
  /// **'Recited outside Salah'**
  String get recitedOutsideSalah;

  /// No description provided for @needsAdditionalPractice.
  ///
  /// In en, this message translates to:
  /// **'Needs additional practice'**
  String get needsAdditionalPractice;

  /// No description provided for @journeySurahMapTitle.
  ///
  /// In en, this message translates to:
  /// **'114-Surah Memorization Map'**
  String get journeySurahMapTitle;

  /// No description provided for @journeyMilestonesTitle.
  ///
  /// In en, this message translates to:
  /// **'Milestones ({count})'**
  String journeyMilestonesTitle(int count);

  /// No description provided for @journeyMilestonesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your milestones will appear here as you take steady steps.'**
  String get journeyMilestonesEmpty;

  /// No description provided for @journeyConsistencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Consistency History ({count} days)'**
  String journeyConsistencyTitle(int count);

  /// No description provided for @statSurahs.
  ///
  /// In en, this message translates to:
  /// **'Surahs'**
  String get statSurahs;

  /// No description provided for @statAyahs.
  ///
  /// In en, this message translates to:
  /// **'Ayahs'**
  String get statAyahs;

  /// No description provided for @statLines.
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get statLines;

  /// No description provided for @partnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Accountability Partner'**
  String get partnerTitle;

  /// No description provided for @partnerPrivacyDesc.
  ///
  /// In en, this message translates to:
  /// **'Private by default. Your partner only sees whether you completed a session today and your streak-free consistency summary — never Salah data or recall details.'**
  String get partnerPrivacyDesc;

  /// No description provided for @createInviteCode.
  ///
  /// In en, this message translates to:
  /// **'Create Invite Code'**
  String get createInviteCode;

  /// No description provided for @haveInviteCode.
  ///
  /// In en, this message translates to:
  /// **'Have an invite code?'**
  String get haveInviteCode;

  /// No description provided for @enterInviteCode.
  ///
  /// In en, this message translates to:
  /// **'Enter 8-character invite code'**
  String get enterInviteCode;

  /// No description provided for @pairWithPartner.
  ///
  /// In en, this message translates to:
  /// **'Pair with Partner'**
  String get pairWithPartner;

  /// No description provided for @shareInviteCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Share your invite code'**
  String get shareInviteCodeTitle;

  /// No description provided for @waitingForPartner.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your partner to accept.'**
  String get waitingForPartner;

  /// No description provided for @yourPartnerFallback.
  ///
  /// In en, this message translates to:
  /// **'Your Partner'**
  String get yourPartnerFallback;

  /// No description provided for @completedTodayYes.
  ///
  /// In en, this message translates to:
  /// **'Completed session today: Yes'**
  String get completedTodayYes;

  /// No description provided for @completedTodayNo.
  ///
  /// In en, this message translates to:
  /// **'Completed session today: Not yet'**
  String get completedTodayNo;

  /// No description provided for @consistencySummaryLine.
  ///
  /// In en, this message translates to:
  /// **'Consistency: {d7} days (7d) · {d30} days (30d)'**
  String consistencySummaryLine(int d7, int d30);

  /// No description provided for @optionalNoteForPartner.
  ///
  /// In en, this message translates to:
  /// **'Optional note for your partner'**
  String get optionalNoteForPartner;

  /// No description provided for @sendEncouragement.
  ///
  /// In en, this message translates to:
  /// **'Send Encouragement'**
  String get sendEncouragement;

  /// No description provided for @weeklyCheckin.
  ///
  /// In en, this message translates to:
  /// **'Weekly Check-In'**
  String get weeklyCheckin;

  /// No description provided for @helpMeReturn.
  ///
  /// In en, this message translates to:
  /// **'Help Me Return'**
  String get helpMeReturn;

  /// No description provided for @shareMyMilestones.
  ///
  /// In en, this message translates to:
  /// **'Share my milestones with partner'**
  String get shareMyMilestones;

  /// No description provided for @shareMyMilestonesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Off by default. Salah & recall stay private.'**
  String get shareMyMilestonesSubtitle;

  /// No description provided for @unpairAction.
  ///
  /// In en, this message translates to:
  /// **'Unpair'**
  String get unpairAction;

  /// No description provided for @blockAndReport.
  ///
  /// In en, this message translates to:
  /// **'Block & Report'**
  String get blockAndReport;

  /// No description provided for @resetLinkSent.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for that email, a reset link has been sent.'**
  String get resetLinkSent;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequired;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get invalidEmail;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get passwordTooShort;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @surahNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Surah {number}'**
  String surahNumberLabel(int number);

  /// No description provided for @surahCountPage.
  ///
  /// In en, this message translates to:
  /// **'{count} ayahs · p.{page}'**
  String surahCountPage(int count, int page);

  /// No description provided for @pageLinesRef.
  ///
  /// In en, this message translates to:
  /// **'Page {page}, Lines {start}–{end}'**
  String pageLinesRef(int page, int start, int end);

  /// No description provided for @pageLineRef.
  ///
  /// In en, this message translates to:
  /// **'Page {page}, Line {line}'**
  String pageLineRef(int page, int line);

  /// No description provided for @categoryNewHifz.
  ///
  /// In en, this message translates to:
  /// **'New Hifz'**
  String get categoryNewHifz;

  /// No description provided for @categoryRecentRevision.
  ///
  /// In en, this message translates to:
  /// **'Recent Revision'**
  String get categoryRecentRevision;

  /// No description provided for @categoryLongTermRevision.
  ///
  /// In en, this message translates to:
  /// **'Long-Term Revision'**
  String get categoryLongTermRevision;

  /// No description provided for @salahSuggestionMemorized.
  ///
  /// In en, this message translates to:
  /// **'Optional suggestion: a memorized surah'**
  String get salahSuggestionMemorized;

  /// No description provided for @salahSuggestionSteady.
  ///
  /// In en, this message translates to:
  /// **'Optional suggestion: steady review'**
  String get salahSuggestionSteady;

  /// No description provided for @salahSuggestionRecent.
  ///
  /// In en, this message translates to:
  /// **'Optional suggestion: recently memorized'**
  String get salahSuggestionRecent;

  /// No description provided for @salahSuggestionShort.
  ///
  /// In en, this message translates to:
  /// **'Optional suggestion: short memorized surah'**
  String get salahSuggestionShort;

  /// No description provided for @salahSuggestionPractice.
  ///
  /// In en, this message translates to:
  /// **'Optional suggestion: portion needing practice'**
  String get salahSuggestionPractice;

  /// No description provided for @milestoneBeginningTitle.
  ///
  /// In en, this message translates to:
  /// **'First Steps'**
  String get milestoneBeginningTitle;

  /// No description provided for @milestoneBeginningDesc.
  ///
  /// In en, this message translates to:
  /// **'Completed your first lines of Quran memorization.'**
  String get milestoneBeginningDesc;

  /// No description provided for @milestoneConsistencyTitle.
  ///
  /// In en, this message translates to:
  /// **'{count} Sessions'**
  String milestoneConsistencyTitle(int count);

  /// No description provided for @milestoneConsistencyDesc.
  ///
  /// In en, this message translates to:
  /// **'Showed up steadily for {count} memorization or revision sessions.'**
  String milestoneConsistencyDesc(int count);

  /// No description provided for @milestoneLinesTitle.
  ///
  /// In en, this message translates to:
  /// **'{count} Lines Memorized'**
  String milestoneLinesTitle(int count);

  /// No description provided for @milestoneLinesDesc.
  ///
  /// In en, this message translates to:
  /// **'Carried {count} lines of the Quran in your heart.'**
  String milestoneLinesDesc(int count);

  /// No description provided for @milestoneSurahSingleTitle.
  ///
  /// In en, this message translates to:
  /// **'First Complete Surah'**
  String get milestoneSurahSingleTitle;

  /// No description provided for @milestoneSurahsTitle.
  ///
  /// In en, this message translates to:
  /// **'{count} Complete Surahs'**
  String milestoneSurahsTitle(int count);

  /// No description provided for @milestoneSurahSingleDesc.
  ///
  /// In en, this message translates to:
  /// **'Completed memorization of 1 surah.'**
  String get milestoneSurahSingleDesc;

  /// No description provided for @milestoneSurahsDesc.
  ///
  /// In en, this message translates to:
  /// **'Completed memorization of {count} surahs.'**
  String milestoneSurahsDesc(int count);

  /// No description provided for @milestoneRevisionsTitle.
  ///
  /// In en, this message translates to:
  /// **'{count} Revisions'**
  String milestoneRevisionsTitle(int count);

  /// No description provided for @milestoneRevisionsDesc.
  ///
  /// In en, this message translates to:
  /// **'Completed {count} spaced-repetition reviews.'**
  String milestoneRevisionsDesc(int count);

  /// No description provided for @milestoneRetentionTitle.
  ///
  /// In en, this message translates to:
  /// **'Deep Retention'**
  String get milestoneRetentionTitle;

  /// No description provided for @milestoneRetentionDesc.
  ///
  /// In en, this message translates to:
  /// **'Successfully recalled a long-term revision portion.'**
  String get milestoneRetentionDesc;

  /// No description provided for @milestoneCommunityTitle.
  ///
  /// In en, this message translates to:
  /// **'First Check-In'**
  String get milestoneCommunityTitle;

  /// No description provided for @milestoneCommunityDesc.
  ///
  /// In en, this message translates to:
  /// **'Sent your first gentle check-in to an accountability partner.'**
  String get milestoneCommunityDesc;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['am', 'ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
