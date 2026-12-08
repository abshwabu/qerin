import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';

import '../../core/localization/l10n_helpers.dart';
import '../../core/storage/quran_database.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../quran/presentation/quran_reader_widget.dart';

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
            body: Center(
              child: Text(AppLocalizations.of(context).surahNotFound),
            ),
          );
        }

        final isMushaf = startAyah == null && endAyah == null;

        return Scaffold(
          backgroundColor: isMushaf ? const Color(0xFFFAF5EA) : null,
          appBar: AppBar(
            backgroundColor: isMushaf ? const Color(0xFFFAF5EA) : null,
            title: Text(
              '${surah.number}. ${localizedSurahName(context, nameTransliteration: surah.nameTransliteration, nameArabic: surah.nameArabic, surahNumber: surah.number)}',
            ),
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
          body: QuranReaderWidget(
            surahNumber: surah.number,
            ayahs: ayahs,
            mushafMode: isMushaf,
            surahArabicName: surah.nameArabic,
          ),
        );
      },
    );
  }
}
