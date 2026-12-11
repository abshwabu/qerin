import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import '../../../core/localization/l10n_helpers.dart';
import '../../../core/storage/quran_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../journey/data/journey_repository.dart';
import '../data/salah_notification_service.dart';
import '../data/salah_repository.dart';
import '../domain/salah_settings.dart';
import 'salah_settings_controller.dart';

class SalahRevisionScreen extends ConsumerStatefulWidget {
  const SalahRevisionScreen({super.key});

  @override
  ConsumerState<SalahRevisionScreen> createState() =>
      _SalahRevisionScreenState();
}

class _SalahRevisionScreenState extends ConsumerState<SalahRevisionScreen> {
  SalahOverview? _overview;
  Map<int, QuranSurahRow> _surahsByNumber = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        ref.read(salahRepositoryProvider).fetchOverview(),
        ref.read(quranDatabaseProvider).getAllSurahs(),
      ]);
      final data = results[0] as SalahOverview;
      final surahs = results[1] as List<QuranSurahRow>;
      if (mounted) {
        setState(() {
          _overview = data;
          _surahsByNumber = {for (final s in surahs) s.number: s};
          _loading = false;
        });
      }
      await ref
          .read(salahSettingsControllerProvider.notifier)
          .rescheduleNotifications(overview: data);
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
                      // Automatically enable notification for this prayer when chosen.
                      await ref
                          .read(salahSettingsControllerProvider.notifier)
                          .togglePrayerReminder(prayer, true);
                      await _load();
                    },
                    child: Text(l10n.salahSaveForPrayer(prayerLabel)),
                  ),
                  const SizedBox(height: 8),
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
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final overview = _overview;
    final salahSettings = ref.watch(salahSettingsControllerProvider);
    final todayTimes = salahSettings.prayerTimesForDate(DateTime.now());
    final timeFormat = DateFormat.jm();

    final methodLabel = salahCalculationMethods
        .firstWhere(
          (m) => m.key == salahSettings.calculationMethod,
          orElse: () => salahCalculationMethods.first,
        )
        .label;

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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.notifications_active_outlined,
                            color: AppColors.deepForest,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Enable the prayers you want reminders for. You will receive a gentle notification at each selected prayer time reminding you which surah to revise.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: AppColors.deepForest),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${salahSettings.locationName} · $methodLabel',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: AppColors.deepForest,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.go('/profile'),
                            child: const Text('Settings'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ...prayers.map((entry) {
                  final key = entry.$1;
                  final label = entry.$2;
                  final isEnabled = salahSettings.enabledPrayers.contains(key);
                  final prayerTime = todayTimes[key];
                  final timeStr =
                      prayerTime != null ? timeFormat.format(prayerTime) : '';
                  final planned = overview.plannedByPrayer[key];
                  final suggestion = overview.suggestions[key];

                  final surahId = planned?.surahId ?? suggestion?.surahId;
                  final startAyah =
                      planned?.startAyah ?? suggestion?.startAyah ?? 1;
                  final endAyah = planned?.endAyah ?? suggestion?.endAyah ?? 1;
                  final surahRow =
                      surahId != null ? _surahsByNumber[surahId] : null;
                  final surahDisplayName = planned != null
                      ? localizedSurahName(
                          context,
                          nameTransliteration: planned.surahName,
                          nameArabic: planned.surahNameArabic,
                          surahNumber: planned.surahId,
                        )
                      : suggestion != null
                          ? localizedSurahName(
                              context,
                              nameTransliteration: suggestion.surahName,
                              nameArabic: suggestion.surahNameArabic,
                              surahNumber: suggestion.surahId,
                            )
                          : null;

                  final title = surahDisplayName != null
                      ? '$surahDisplayName ($startAyah–$endAyah)'
                      : l10n.salahChoosePrompt;

                  final previewMsg = surahDisplayName != null
                      ? buildSalahReminderMessage(
                          prayerLabel: label,
                          surahName: surahDisplayName,
                          startAyah: startAyah,
                          endAyah: endAyah,
                          totalSurahAyahs: surahRow?.ayahCount,
                        )
                      : null;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        label,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge,
                                      ),
                                      if (timeStr.isNotEmpty)
                                        Text(
                                          timeStr,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                color: AppColors.deepForest,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                    ],
                                  ),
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
                                Switch(
                                  key: Key('salah_switch_$key'),
                                  value: isEnabled,
                                  onChanged: (v) async {
                                    if (v) {
                                      await ref
                                          .read(salahNotificationServiceProvider)
                                          .requestPermissionNow();
                                    }
                                    await ref
                                        .read(salahSettingsControllerProvider
                                            .notifier)
                                        .togglePrayerReminder(key, v);
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            InkWell(
                              onTap: (surahId != null)
                                  ? () async {
                                      final row = surahRow ??
                                          await ref
                                              .read(quranDatabaseProvider)
                                              .getSurahByNumber(surahId);
                                      if (row != null && mounted) {
                                        await _showSurahOptionsSheet(
                                          l10n: l10n,
                                          prayer: key,
                                          prayerLabel: label,
                                          surah: row,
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
                            if (isEnabled && previewMsg != null) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.offWhite,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.notifications_none_rounded,
                                      size: 16,
                                      color: AppColors.deepForest,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        previewMsg,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(color: AppColors.ink),
                                      ),
                                    ),
                                  ],
                                ),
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
