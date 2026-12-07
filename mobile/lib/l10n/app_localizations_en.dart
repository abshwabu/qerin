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
}
