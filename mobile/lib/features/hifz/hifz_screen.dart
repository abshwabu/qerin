import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';

import '../../core/localization/l10n_helpers.dart';
import '../../core/storage/quran_database.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

class HifzScreen extends ConsumerWidget {
  const HifzScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final db = ref.watch(quranDatabaseProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navHifz)),
      body: FutureBuilder<(List<QuranSurahRow>, QuranPortionRow?)>(
        future: () async {
          final surahs = await db.getAllSurahs();
          final portion = await db.suggestNextPortion();
          return (surahs, portion);
        }(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final surahs = snapshot.data!.$1;
          final suggested = snapshot.data!.$2;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (suggested != null) ...[
                InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => context.push(
                    '/hifz/surah/${suggested.surahId}?start=${suggested.startAyah}&end=${suggested.endAyah}',
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.deepForest,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.homeDailyCommitment,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: AppColors.warmSand,
                                  ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.ayahRangeLabel(
                            localizeLineReference(l10n, suggested.lineReference),
                            suggested.startAyah,
                            suggested.endAyah,
                          ),
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.offWhite,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
              ...surahs.map(
                (surah) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      onTap: () => context.push('/hifz/surah/${surah.number}'),
                      leading: CircleAvatar(
                        backgroundColor: AppColors.warmSandLight,
                        foregroundColor: AppColors.deepForest,
                        child: Text(
                          '${surah.number}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      title: Text(
                        localizedSurahName(
                          context,
                          nameTransliteration: surah.nameTransliteration,
                          nameArabic: surah.nameArabic,
                          surahNumber: surah.number,
                        ),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      subtitle: Text(
                        isEnglishLocale(context)
                            ? l10n.surahSubtitle(
                                surah.nameEnglish,
                                surah.ayahCount,
                                surah.pageStart,
                              )
                            : l10n.surahCountPage(
                                surah.ayahCount,
                                surah.pageStart,
                              ),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.inkMuted,
                            ),
                      ),
                      trailing: Text(
                        surah.nameArabic,
                        style: AppTheme.quranTextStyle(
                          fontSize: 20,
                          height: 1.3,
                          color: AppColors.deepForest,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
