import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';

import '../../core/localization/l10n_helpers.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/app_database.dart';
import '../../core/storage/quran_database.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../plan/presentation/hifz_plan_controller.dart';
import '../session/data/session_repository.dart';

class _SuggestedTarget {
  const _SuggestedTarget({
    required this.surahNumber,
    required this.startAyah,
    required this.endAyah,
    required this.lineReference,
  });

  final int surahNumber;
  final int startAyah;
  final int endAyah;
  final String lineReference;
}

class HifzScreen extends ConsumerWidget {
  const HifzScreen({super.key});

  Future<(List<QuranSurahRow>, _SuggestedTarget?)> _loadData(
    WidgetRef ref,
    QuranDatabase db,
  ) async {
    final surahs = await db.getAllSurahs();
    if (await ref.read(sessionRepositoryProvider).isTodayCommitmentCompleted()) {
      return (surahs, null);
    }
    try {
      final now = DateTime.now();
      final dateKey =
          '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final resp = await ref.read(dioProvider).get<Map<String, dynamic>>(
        '/sessions/today',
        queryParameters: {
          'date': dateKey,
          'tz_offset_minutes': now.timeZoneOffset.inMinutes,
        },
      );
      final body = resp.data;
      if (body != null &&
          (body['completed_today'] == true ||
              body['mode'] == 'completed_today')) {
        return (surahs, null);
      }
      final surahJson = body?['surah'] as Map<String, dynamic>?;
      if (body != null && surahJson != null) {
        final target = _SuggestedTarget(
          surahNumber: (surahJson['number'] as num).toInt(),
          startAyah: (body['start_ayah'] as num?)?.toInt() ?? 1,
          endAyah: (body['end_ayah'] as num?)?.toInt() ?? 1,
          lineReference: (body['line_reference'] as String?) ?? '',
        );
        await ref.read(appDatabaseProvider).setPreference(
              'cached_today_target_json',
              jsonEncode({
                'surah_number': target.surahNumber,
                'start_ayah': target.startAyah,
                'end_ayah': target.endAyah,
                'line_reference': target.lineReference,
              }),
            );
        return (surahs, target);
      }
    } catch (_) {
      // Offline or unauthenticated — fall back to cached or local portion.
    }

    final cachedTarget = await ref
        .read(appDatabaseProvider)
        .getPreference('cached_today_target_json');
    if (cachedTarget != null && cachedTarget.isNotEmpty) {
      final decoded = jsonDecode(cachedTarget) as Map<String, dynamic>;
      return (
        surahs,
        _SuggestedTarget(
          surahNumber: (decoded['surah_number'] as num?)?.toInt() ?? 1,
          startAyah: (decoded['start_ayah'] as num?)?.toInt() ?? 1,
          endAyah: (decoded['end_ayah'] as num?)?.toInt() ?? 1,
          lineReference: (decoded['line_reference'] as String?) ?? '',
        ),
      );
    }

    final plan = ref.read(hifzPlanControllerProvider).valueOrNull;
    final fallbackSurah =
        (plan != null && plan.pathwaySurahIds.isNotEmpty)
            ? plan.pathwaySurahIds.first
            : 112;
    final portion = await db.suggestNextPortion(surahId: fallbackSurah) ??
        await db.suggestNextPortion(surahId: 112);
    return (
      surahs,
      portion != null
          ? _SuggestedTarget(
              surahNumber: portion.surahId,
              startAyah: portion.startAyah,
              endAyah: portion.endAyah,
              lineReference: portion.lineReference,
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final db = ref.watch(quranDatabaseProvider);
    final completedToday =
        ref.watch(todayCommitmentCompletedProvider).valueOrNull ?? false;
    final isRevisionOnly =
        ref.watch(hifzPlanControllerProvider).valueOrNull?.isRevisionOnly ??
            false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navHifz)),
      body: FutureBuilder<(List<QuranSurahRow>, _SuggestedTarget?)>(
        future: _loadData(ref, db),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final surahs = snapshot.data!.$1;
          final suggested = snapshot.data!.$2;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (!isRevisionOnly && !completedToday && suggested != null) ...[
                InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    final encodedRef = Uri.encodeQueryComponent(
                      suggested.lineReference,
                    );
                    context.push(
                      '/hifz/surah/${suggested.surahNumber}?start=${suggested.startAyah}&end=${suggested.endAyah}&lineRef=$encodedRef',
                    );
                  },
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
                          suggested.lineReference.isNotEmpty
                              ? localizeLineReference(
                                  l10n,
                                  suggested.lineReference,
                                )
                              : l10n.ayahRangeLabel(
                                  '',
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
