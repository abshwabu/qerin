import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';

import '../../../core/localization/l10n_helpers.dart';
import '../../../core/storage/quran_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../journey/data/journey_repository.dart';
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
            note: '',
            suggestions: {},
            plannedByPrayer: {},
          );
          _loading = false;
        });
      }
    }
  }

  Future<void> _pickSurahForPrayer(
    AppLocalizations l10n,
    String prayer,
    String prayerLabel,
  ) async {
    final allSurahs = await ref.read(quranDatabaseProvider).getAllSurahs();
    Set<int> memorizedNumbers = {};
    try {
      final journey = await ref.read(journeyRepositoryProvider).fetchJourney();
      memorizedNumbers = journey.surahMap
          .where((c) => c.number != 1 && c.memorizedAyahs > 0)
          .map((c) => c.number)
          .toSet();
    } catch (_) {
      // Offline without cached journey
    }
    final surahs = allSurahs
        .where((s) => s.number != 1 && memorizedNumbers.contains(s.number))
        .toList();
    if (!mounted) return;

    if (surahs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.salahNoMemorizedSurahs)),
      );
      return;
    }

    final chosen = await showModalBottomSheet<QuranSurahRow>(
      context: context,
      builder: (ctx) => ListView.builder(
        itemCount: surahs.length,
        itemBuilder: (_, idx) {
          final s = surahs[idx];
          return ListTile(
            title: Text(
              '${s.number}. ${localizedSurahName(ctx, nameTransliteration: s.nameTransliteration, nameArabic: s.nameArabic, surahNumber: s.number)}',
            ),
            subtitle: Text('${s.ayahCount}'),
            trailing: Text(s.nameArabic),
            onTap: () => Navigator.pop(ctx, s),
          );
        },
      ),
    );

    if (chosen != null && mounted) {
      await _showSurahOptionsSheet(
        l10n: l10n,
        prayer: prayer,
        prayerLabel: prayerLabel,
        surah: chosen,
      );
    }
  }

  Future<void> _showSurahOptionsSheet({
    required AppLocalizations l10n,
    required String prayer,
    required String prayerLabel,
    required QuranSurahRow surah,
    int? initialStart,
    int? initialEnd,
  }) async {
    var isFull = initialStart == null ||
        (initialStart == 1 && (initialEnd ?? surah.ayahCount) == surah.ayahCount);
    var startAyah = initialStart ?? 1;
    var endAyah = initialEnd ?? surah.ayahCount;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final surahTitle = localizedSurahName(
            ctx,
            nameTransliteration: surah.nameTransliteration,
            nameArabic: surah.nameArabic,
            surahNumber: surah.number,
          );
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${surah.number}. $surahTitle',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(
                        value: true,
                        label: Text(l10n.salahFullSurah(surah.ayahCount)),
                      ),
                      ButtonSegment(
                        value: false,
                        label: Text(l10n.salahPartialSurah),
                      ),
                    ],
                    selected: {isFull},
                    onSelectionChanged: (s) {
                      setSheetState(() {
                        isFull = s.first;
                        if (isFull) {
                          startAyah = 1;
                          endAyah = surah.ayahCount;
                        }
                      });
                    },
                  ),
                  if (!isFull) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue: startAyah,
                            decoration:
                                InputDecoration(labelText: l10n.salahStartAyah),
                            items: [
                              for (var i = 1; i <= surah.ayahCount; i++)
                                DropdownMenuItem(value: i, child: Text('$i')),
                            ],
                            onChanged: (v) {
                              if (v == null) return;
                              setSheetState(() {
                                startAyah = v;
                                if (endAyah < startAyah) endAyah = startAyah;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            initialValue: endAyah,
                            decoration:
                                InputDecoration(labelText: l10n.salahEndAyah),
                            items: [
                              for (var i = startAyah; i <= surah.ayahCount; i++)
                                DropdownMenuItem(value: i, child: Text('$i')),
                            ],
                            onChanged: (v) {
                              if (v == null) return;
                              setSheetState(() => endAyah = v);
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () async {
                      Navigator.pop(ctx);
                      await ref.read(salahRepositoryProvider).savePlan(
                            prayer: prayer,
                            surahId: surah.id,
                            startAyah: startAyah,
                            endAyah: endAyah,
                            surahName: surah.nameTransliteration,
                            surahNameArabic: surah.nameArabic,
                          );
                      await _load();
                    },
                    child: Text(l10n.salahSaveForPrayer(prayerLabel)),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: () async {
                          Navigator.pop(ctx);
                          await _logAction(
                            l10n,
                            prayer: prayer,
                            type: 'recited_in_salah',
                            surahId: surah.id,
                            startAyah: startAyah,
                            endAyah: endAyah,
                          );
                        },
                        child: Text(l10n.recitedInSalah),
                      ),
                      OutlinedButton(
                        onPressed: () async {
                          Navigator.pop(ctx);
                          await _logAction(
                            l10n,
                            prayer: prayer,
                            type: 'recited_outside_salah',
                            surahId: surah.id,
                            startAyah: startAyah,
                            endAyah: endAyah,
                          );
                        },
                        child: Text(l10n.recitedOutsideSalah),
                      ),
                      OutlinedButton(
                        onPressed: () async {
                          Navigator.pop(ctx);
                          await _logAction(
                            l10n,
                            prayer: prayer,
                            type: 'needs_practice',
                            surahId: surah.id,
                            startAyah: startAyah,
                            endAyah: endAyah,
                          );
                        },
                        child: Text(l10n.needsAdditionalPractice),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          context.push(
                            '/hifz/surah/${surah.number}?start=$startAyah&end=$endAyah',
                          );
                        },
                        icon: const Icon(Icons.menu_book_outlined, size: 18),
                        label: Text(l10n.salahReadSurah),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _logAction(
    AppLocalizations l10n, {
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
        SnackBar(content: Text(l10n.salahSavedPrivately)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final overview = _overview;
    final prayers = [
      ('fajr', l10n.prayerFajr),
      ('dhuhr', l10n.prayerDhuhr),
      ('asr', l10n.prayerAsr),
      ('maghrib', l10n.prayerMaghrib),
      ('isha', l10n.prayerIsha),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.salahRevisionTitle)),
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
                          l10n.salahDefaultNote,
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
                ...prayers.map((entry) {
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
                      ? '${localizedSurahName(context, nameTransliteration: planned.surahName, nameArabic: planned.surahNameArabic, surahNumber: planned.surahId)} (${planned.startAyah}–${planned.endAyah})'
                      : suggestion != null
                          ? '${localizedSurahName(context, nameTransliteration: suggestion.surahName, nameArabic: suggestion.surahNameArabic, surahNumber: suggestion.surahId)} (${suggestion.startAyah}–${suggestion.endAyah})'
                          : l10n.salahChoosePrompt;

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
                                  onPressed: () =>
                                      _pickSurahForPrayer(l10n, key, label),
                                  child: Text(
                                    planned != null
                                        ? l10n.changeAction
                                        : l10n.chooseAction,
                                  ),
                                ),
                              ],
                            ),
                            InkWell(
                              onTap: (planned != null || suggestion != null)
                                  ? () async {
                                      final surahRow = await ref
                                          .read(quranDatabaseProvider)
                                          .getSurahByNumber(surahId);
                                      if (surahRow != null && mounted) {
                                        await _showSurahOptionsSheet(
                                          l10n: l10n,
                                          prayer: key,
                                          prayerLabel: label,
                                          surah: surahRow,
                                          initialStart: startAyah,
                                          initialEnd: endAyah,
                                        );
                                      }
                                    }
                                  : () => _pickSurahForPrayer(l10n, key, label),
                              child: Text(
                                title,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ),
                            if (planned == null && suggestion != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                localizeSalahSuggestionLabel(
                                  l10n,
                                  suggestion.suggestionLabel,
                                ),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                            if (planned != null || suggestion != null) ...[
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  OutlinedButton(
                                    onPressed: () => _logAction(
                                      l10n,
                                      prayer: key,
                                      type: 'recited_in_salah',
                                      surahId: surahId,
                                      startAyah: startAyah,
                                      endAyah: endAyah,
                                    ),
                                    child: Text(l10n.recitedInSalah),
                                  ),
                                  OutlinedButton(
                                    onPressed: () => _logAction(
                                      l10n,
                                      prayer: key,
                                      type: 'recited_outside_salah',
                                      surahId: surahId,
                                      startAyah: startAyah,
                                      endAyah: endAyah,
                                    ),
                                    child: Text(l10n.recitedOutsideSalah),
                                  ),
                                  OutlinedButton(
                                    onPressed: () => _logAction(
                                      l10n,
                                      prayer: key,
                                      type: 'needs_practice',
                                      surahId: surahId,
                                      startAyah: startAyah,
                                      endAyah: endAyah,
                                    ),
                                    child: Text(l10n.needsAdditionalPractice),
                                  ),
                                ],
                              ),
                            ],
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
