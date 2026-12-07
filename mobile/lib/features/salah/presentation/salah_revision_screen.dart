import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/quran_database.dart';
import '../../../core/theme/app_colors.dart';
import '../data/salah_repository.dart';

class SalahRevisionScreen extends ConsumerStatefulWidget {
  const SalahRevisionScreen({super.key});

  @override
  ConsumerState<SalahRevisionScreen> createState() =>
      _SalahRevisionScreenState();
}

class _SalahRevisionScreenState extends ConsumerState<SalahRevisionScreen> {
  SalahOverview? _overview;
  bool _loading = true;

  static const _prayers = [
    ('fajr', 'Fajr'),
    ('dhuhr', 'Dhuhr'),
    ('asr', 'Asr'),
    ('maghrib', 'Maghrib'),
    ('isha', 'Isha'),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await ref.read(salahRepositoryProvider).fetchOverview();
      if (mounted) {
        setState(() {
          _overview = data;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _overview = const SalahOverview(
            note:
                'Optional personal suggestions — not requirements. Never shared.',
            suggestions: {},
            plannedByPrayer: {},
          );
          _loading = false;
        });
      }
    }
  }

  Future<void> _pickSurahForPrayer(String prayer) async {
    final surahs = await ref.read(quranDatabaseProvider).getAllSurahs();
    if (!mounted) return;

    final chosen = await showModalBottomSheet<QuranSurahRow>(
      context: context,
      builder: (ctx) => ListView.builder(
        itemCount: surahs.length,
        itemBuilder: (_, idx) {
          final s = surahs[idx];
          return ListTile(
            title: Text('${s.number}. ${s.nameTransliteration}'),
            subtitle: Text('${s.ayahCount} ayahs'),
            trailing: Text(s.nameArabic),
            onTap: () => Navigator.pop(ctx, s),
          );
        },
      ),
    );

    if (chosen != null) {
      await ref.read(salahRepositoryProvider).savePlan(
            prayer: prayer,
            surahId: chosen.id,
            startAyah: 1,
            endAyah: chosen.ayahCount,
          );
      await _load();
    }
  }

  Future<void> _logAction({
    required String prayer,
    required String type,
    required int surahId,
    required int startAyah,
    required int endAyah,
  }) async {
    await ref.read(salahRepositoryProvider).logVoluntary(
          prayer: prayer,
          type: type,
          surahId: surahId,
          startAyah: startAyah,
          endAyah: endAyah,
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saved privately. No streaks, no pressure.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final overview = _overview;

    return Scaffold(
      appBar: AppBar(title: const Text('Salah Revision')),
      body: _loading || overview == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.warmSandLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.warmSand),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.lock_outline_rounded,
                        color: AppColors.deepForest,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          overview.note,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: AppColors.deepForest),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ..._prayers.map((entry) {
                  final key = entry.$1;
                  final label = entry.$2;
                  final planned = overview.plannedByPrayer[key];
                  final suggestion = overview.suggestions[key];

                  final surahId =
                      planned?.surahId ?? suggestion?.surahId ?? 112;
                  final startAyah =
                      planned?.startAyah ?? suggestion?.startAyah ?? 1;
                  final endAyah = planned?.endAyah ?? suggestion?.endAyah ?? 4;
                  final title = planned != null
                      ? '${planned.surahName ?? 'Surah ${planned.surahId}'} (${planned.startAyah}–${planned.endAyah})'
                      : suggestion != null
                          ? '${suggestion.surahName} (${suggestion.startAyah}–${suggestion.endAyah})'
                          : 'Tap to choose an optional portion';

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  label,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                TextButton(
                                  onPressed: () => _pickSurahForPrayer(key),
                                  child: Text(
                                    planned != null ? 'Change' : 'Choose',
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              title,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            if (planned == null && suggestion != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                suggestion.suggestionLabel,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                OutlinedButton(
                                  onPressed: () => _logAction(
                                    prayer: key,
                                    type: 'recited_in_salah',
                                    surahId: surahId,
                                    startAyah: startAyah,
                                    endAyah: endAyah,
                                  ),
                                  child: const Text('Recited in Salah'),
                                ),
                                OutlinedButton(
                                  onPressed: () => _logAction(
                                    prayer: key,
                                    type: 'recited_outside_salah',
                                    surahId: surahId,
                                    startAyah: startAyah,
                                    endAyah: endAyah,
                                  ),
                                  child: const Text('Recited outside Salah'),
                                ),
                                OutlinedButton(
                                  onPressed: () => _logAction(
                                    prayer: key,
                                    type: 'needs_practice',
                                    surahId: surahId,
                                    startAyah: startAyah,
                                    endAyah: endAyah,
                                  ),
                                  child: const Text('Needs additional practice'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
    );
  }
}
