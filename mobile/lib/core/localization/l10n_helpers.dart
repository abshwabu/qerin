import 'package:flutter/widgets.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';

/// Returns true when the active UI locale is Arabic.
bool isArabicLocale(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ar';

/// Returns true when the active UI locale is English.
bool isEnglishLocale(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'en';

/// Picks the most natural surah title for the active locale.
String localizedSurahName(
  BuildContext context, {
  String? nameTransliteration,
  String? nameArabic,
  required int surahNumber,
}) {
  final l10n = AppLocalizations.of(context);
  if (isArabicLocale(context) && nameArabic != null && nameArabic.isNotEmpty) {
    return nameArabic;
  }
  if (nameTransliteration != null && nameTransliteration.isNotEmpty) {
    return nameTransliteration;
  }
  if (nameArabic != null && nameArabic.isNotEmpty) {
    return nameArabic;
  }
  return l10n.surahNumberLabel(surahNumber);
}

/// Localizes Mushaf page/line references stored as `'Page X, Lines Y–Z'`.
String localizeLineReference(AppLocalizations l10n, String raw) {
  final linesMatch = RegExp(
    r'^Page\s+(\d+),\s*Lines?\s+(\d+)[–-](\d+)$',
    caseSensitive: false,
  ).firstMatch(raw.trim());
  if (linesMatch != null) {
    return l10n.pageLinesRef(
      int.parse(linesMatch.group(1)!),
      int.parse(linesMatch.group(2)!),
      int.parse(linesMatch.group(3)!),
    );
  }

  final singleMatch = RegExp(
    r'^Page\s+(\d+),\s*Line\s+(\d+)$',
    caseSensitive: false,
  ).firstMatch(raw.trim());
  if (singleMatch != null) {
    return l10n.pageLineRef(
      int.parse(singleMatch.group(1)!),
      int.parse(singleMatch.group(2)!),
    );
  }

  return raw;
}

/// Localizes spaced-repetition category identifiers.
String localizeRevisionCategory(AppLocalizations l10n, String category) {
  return switch (category) {
    'new_hifz' => l10n.categoryNewHifz,
    'recent_revision' => l10n.categoryRecentRevision,
    'long_term_revision' => l10n.categoryLongTermRevision,
    _ => category,
  };
}

/// Localizes Salah suggestion labels returned by the backend.
String localizeSalahSuggestionLabel(AppLocalizations l10n, String raw) {
  return switch (raw) {
    'Optional suggestion: a memorized surah' => l10n.salahSuggestionMemorized,
    'Optional suggestion: steady review' => l10n.salahSuggestionSteady,
    'Optional suggestion: recently memorized' => l10n.salahSuggestionRecent,
    'Optional suggestion: short memorized surah' => l10n.salahSuggestionShort,
    'Optional suggestion: portion needing practice' =>
      l10n.salahSuggestionPractice,
    _ => raw,
  };
}

/// Localizes milestone titles by their backend milestone key.
String localizeMilestoneTitle(
  AppLocalizations l10n,
  String key,
  String fallback,
) {
  if (key == 'beginning_first_lines') return l10n.milestoneBeginningTitle;
  if (key == 'retention_long_term') return l10n.milestoneRetentionTitle;
  if (key == 'community_first_checkin') return l10n.milestoneCommunityTitle;

  final consistency = RegExp(r'^consistency_(\d+)$').firstMatch(key);
  if (consistency != null) {
    return l10n.milestoneConsistencyTitle(int.parse(consistency.group(1)!));
  }

  final lines = RegExp(r'^memorization_(\d+)_lines$').firstMatch(key);
  if (lines != null) {
    return l10n.milestoneLinesTitle(int.parse(lines.group(1)!));
  }

  final surahs = RegExp(r'^completion_(\d+)_surahs?$').firstMatch(key);
  if (surahs != null) {
    final count = int.parse(surahs.group(1)!);
    return count == 1
        ? l10n.milestoneSurahSingleTitle
        : l10n.milestoneSurahsTitle(count);
  }

  final revisions = RegExp(r'^revision_(\d+)$').firstMatch(key);
  if (revisions != null) {
    return l10n.milestoneRevisionsTitle(int.parse(revisions.group(1)!));
  }

  return fallback;
}

/// Localizes milestone descriptions by their backend milestone key.
String localizeMilestoneDescription(
  AppLocalizations l10n,
  String key,
  String fallback,
) {
  if (key == 'beginning_first_lines') return l10n.milestoneBeginningDesc;
  if (key == 'retention_long_term') return l10n.milestoneRetentionDesc;
  if (key == 'community_first_checkin') return l10n.milestoneCommunityDesc;

  final consistency = RegExp(r'^consistency_(\d+)$').firstMatch(key);
  if (consistency != null) {
    return l10n.milestoneConsistencyDesc(int.parse(consistency.group(1)!));
  }

  final lines = RegExp(r'^memorization_(\d+)_lines$').firstMatch(key);
  if (lines != null) {
    return l10n.milestoneLinesDesc(int.parse(lines.group(1)!));
  }

  final surahs = RegExp(r'^completion_(\d+)_surahs?$').firstMatch(key);
  if (surahs != null) {
    final count = int.parse(surahs.group(1)!);
    return count == 1
        ? l10n.milestoneSurahSingleDesc
        : l10n.milestoneSurahsDesc(count);
  }

  final revisions = RegExp(r'^revision_(\d+)$').firstMatch(key);
  if (revisions != null) {
    return l10n.milestoneRevisionsDesc(int.parse(revisions.group(1)!));
  }

  return fallback;
}
