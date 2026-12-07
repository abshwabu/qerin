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
  String get resetLinkSent => 'ለዚያ ኢሜይል መለያ ካለ የዳግም ማስጀመሪያ አገናኝ ተልኳል።';

  @override
  String get fieldRequired => 'ይህ መስክ አስፈላጊ ነው';

  @override
  String get invalidEmail => 'እባክዎ ትክክለኛ ኢሜይል ያስገቡ';

  @override
  String get passwordTooShort => 'የይለፍ ቃል ቢያንስ 8 ቁምፊዎች መሆን አለበት';

  @override
  String get passwordsDoNotMatch => 'የይለፍ ቃሎቹ አይዛመዱም';
}
