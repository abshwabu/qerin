import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/quran_database.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

class SurahReaderScreen extends ConsumerWidget {
  const SurahReaderScreen({
    super.key,
    required this.surahNumber,
    this.startAyah,
    this.endAyah,
  });

  final int surahNumber;
  final int? startAyah;
  final int? endAyah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(quranDatabaseProvider);

    return FutureBuilder<(QuranSurahRow?, List<QuranAyahRow>)>(
      future: () async {
        final surah = await db.getSurahByNumber(surahNumber);
        if (surah == null) return (null, <QuranAyahRow>[]);
        final ayahs = await db.getAyahsForSurah(
          surah.id,
          startAyah: startAyah,
          endAyah: endAyah,
        );
        return (surah, ayahs);
      }(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final surah = snapshot.data!.$1;
        final ayahs = snapshot.data!.$2;

        if (surah == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Surah not found')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text('${surah.number}. ${surah.nameTransliteration}'),
            actions: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 16),
                child: Center(
                  child: Text(
                    surah.nameArabic,
                    style: AppTheme.quranTextStyle(
                      fontSize: 20,
                      height: 1.3,
                      color: AppColors.deepForest,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            itemCount: ayahs.length,
            separatorBuilder: (_, __) => const Divider(
              height: 32,
              color: AppColors.border,
            ),
            itemBuilder: (context, index) {
              final ayah = ayahs[index];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warmSandLight,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          ayah.verseKey,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.deepForest,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                      Text(
                        'Page ${ayah.pageNumber} · Juz ${ayah.juzNumber}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.inkMuted,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: SelectableText(
                      ayah.textUthmani,
                      textAlign: TextAlign.right,
                      style: AppTheme.quranTextStyle(
                        fontSize: 26,
                        height: 2.0,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
