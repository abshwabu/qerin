import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';

import '../../core/localization/l10n_helpers.dart';
import '../../core/storage/quran_database.dart';
import '../../core/theme/app_colors.dart';
import '../auth/presentation/auth_controller.dart';
import '../plan/presentation/hifz_plan_controller.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  bool _submitting = false;
  String? _error;

  String _level = 'beginner';
  bool _hasTeacher = false;
  String _socialMode = 'independent';
  final Set<int> _memorizedSurahIds = {};
  String _surahSearch = '';
  final ScrollController _surahListController = ScrollController();
  static const double _surahRowHeight = 68.0;

  int _dailyMinutes = 15;
  int _dailyLines = 3;
  int _dailyPages = 5;
  bool _useCustomMinutes = false;
  bool _useCustomPages = false;
  String _sessionTime = 'fajr';
  final _customTimeController = TextEditingController();
  final _customPagesController = TextEditingController(text: '5');
  final _customMinutesController = TextEditingController(text: '30');
  String _revisionPreference = 'balanced';

  int? _startingSurahId;

  static const _defaultPathwayNumbers = [
    112, 113, 114,
    108, 103, 106,
    109, 107, 105,
    104, 102, 101,
  ];

  @override
  void dispose() {
    _customTimeController.dispose();
    _customPagesController.dispose();
    _customMinutesController.dispose();
    _surahListController.dispose();
    super.dispose();
  }

  Future<void> _finish({required bool isRevisionOnly}) async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref.read(hifzPlanControllerProvider.notifier).submitOnboarding(
            level: _level,
            hasTeacher: _hasTeacher,
            socialMode: _socialMode,
            memorizedSurahIds: _memorizedSurahIds.toList(),
            dailyMinutes: _dailyMinutes,
            dailyLines: _dailyLines,
            isRevisionOnly: isRevisionOnly,
            dailyPages: isRevisionOnly ? _dailyPages : null,
            sessionTime: _sessionTime,
            customSessionTime:
                _sessionTime == 'custom' ? _customTimeController.text.trim() : null,
            revisionPreference: _revisionPreference,
            startingSurahId: isRevisionOnly ? null : _startingSurahId,
          );
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  String _localizedPreference(AppLocalizations l10n, String pref) {
    return switch (pref) {
      'light' => l10n.prefLight,
      'intensive' => l10n.prefIntensive,
      _ => l10n.prefBalanced,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final quranDb = ref.watch(quranDatabaseProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.onboardingStepOf(_step + 1)),
        leading: _step > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _submitting ? null : () => setState(() => _step--),
              )
            : null,
      ),
      body: SafeArea(
        child: FutureBuilder<List<QuranSurahRow>>(
          future: quranDb.getAllSurahs(),
          builder: (context, snapshot) {
            final surahs = snapshot.data ?? [];
            final isRevisionOnly = surahs.isNotEmpty &&
                _memorizedSurahIds.length >= surahs.length;
            return Column(
              children: [
                LinearProgressIndicator(
                  value: (_step + 1) / 3,
                  backgroundColor: AppColors.warmSandLight,
                  color: AppColors.deepForest,
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      _error!,
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: switch (_step) {
                      0 => _buildAssessmentStep(context, l10n, surahs),
                      1 => _buildCommitmentStep(
                          context,
                          l10n,
                          isRevisionOnly: isRevisionOnly,
                        ),
                      _ => _buildPathwayStep(
                          context,
                          l10n,
                          surahs,
                          isRevisionOnly: isRevisionOnly,
                        ),
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: FilledButton(
                    onPressed: _submitting
                        ? null
                        : () {
                            if (_step < 2) {
                              setState(() => _step++);
                            } else {
                              _finish(isRevisionOnly: isRevisionOnly);
                            }
                          },
                    child: _submitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.offWhite,
                            ),
                          )
                        : Text(
                            _step < 2
                                ? l10n.onboardingContinue
                                : l10n.onboardingBeginPlan,
                          ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildAssessmentStep(
    BuildContext context,
    AppLocalizations l10n,
    List<QuranSurahRow> surahs,
  ) {
    final isOfflineGuest =
        ref.watch(authControllerProvider).valueOrNull?.isOfflineGuest ?? false;
    final filtered = surahs.where((s) {
      if (_surahSearch.trim().isEmpty) return true;
      final q = _surahSearch.trim().toLowerCase();
      return s.nameTransliteration.toLowerCase().contains(q) ||
          s.nameEnglish.toLowerCase().contains(q) ||
          s.nameArabic.contains(q) ||
          s.number.toString() == q;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.onboardingAssessmentTitle,
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.onboardingAssessmentSubtitle,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        Text(
          l10n.onboardingCurrentLevel,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 10),
        SegmentedButton<String>(
          segments: [
            ButtonSegment(value: 'beginner', label: Text(l10n.levelBeginner)),
            ButtonSegment(
              value: 'intermediate',
              label: Text(l10n.levelIntermediate),
            ),
            ButtonSegment(value: 'advanced', label: Text(l10n.levelAdvanced)),
          ],
          selected: {_level},
          onSelectionChanged: (s) => setState(() => _level = s.first),
        ),
        if (!isOfflineGuest) ...[
          const SizedBox(height: 20),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.onboardingHasTeacher),
            value: _hasTeacher,
            onChanged: (v) => setState(() => _hasTeacher = v),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.onboardingSocialMode,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(
                value: 'independent',
                label: Text(l10n.modeIndependent),
              ),
              ButtonSegment(value: 'partner', label: Text(l10n.modePartner)),
              ButtonSegment(value: 'group', label: Text(l10n.modeGroup)),
            ],
            selected: {_socialMode},
            onSelectionChanged: (s) => setState(() => _socialMode = s.first),
          ),
        ],
        const SizedBox(height: 24),
        Text(
          l10n.onboardingMemorizedCount(_memorizedSurahIds.length),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Card(
          color: (surahs.isNotEmpty &&
                  _memorizedSurahIds.length == surahs.length)
              ? AppColors.warmSandLight
              : AppColors.surface,
          child: CheckboxListTile(
            key: const Key('surah_finished_whole_quran_checkbox'),
            value: surahs.isNotEmpty &&
                _memorizedSurahIds.length == surahs.length,
            title: const Text(
              'Finished (Whole Quran)',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.deepForest,
              ),
            ),
            subtitle: const Text(
              'Select all 114 surahs — I have memorized the entire Quran',
            ),
            onChanged: surahs.isEmpty
                ? null
                : (val) {
                    setState(() {
                      if (val == true) {
                        _memorizedSurahIds
                          ..clear()
                          ..addAll(surahs.map((s) => s.id));
                      } else {
                        _memorizedSurahIds.clear();
                      }
                    });
                  },
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          decoration: InputDecoration(
            hintText: l10n.onboardingSearchSurah,
            prefixIcon: const Icon(Icons.search),
          ),
          onChanged: (v) => setState(() => _surahSearch = v),
        ),
        const SizedBox(height: 12),
        Container(
          height: 256,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: ListView.builder(
            key: const Key('onboarding_surah_list'),
            controller: _surahListController,
            itemExtent: _surahRowHeight,
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final surah = filtered[index];
              final checked = _memorizedSurahIds.contains(surah.id);
              return Material(
                color: checked
                    ? AppColors.warmSandLight.withValues(alpha: 0.45)
                    : Colors.transparent,
                child: CheckboxListTile(
                  key: Key('onboarding_surah_${surah.number}'),
                  value: checked,
                  title: Text(
                    '${surah.number}. ${localizedSurahName(context, nameTransliteration: surah.nameTransliteration, nameArabic: surah.nameArabic, surahNumber: surah.number)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: isEnglishLocale(context)
                      ? Text(
                          surah.nameEnglish,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )
                      : null,
                  secondary: Text(surah.nameArabic),
                  onChanged: (val) {
                    setState(() {
                      if (val == true) {
                        _memorizedSurahIds.add(surah.id);
                      } else {
                        _memorizedSurahIds.remove(surah.id);
                      }
                    });
                    if (val == true &&
                        _surahListController.hasClients &&
                        index + 1 < filtered.length) {
                      final maxExtent =
                          _surahListController.position.maxScrollExtent;
                      final targetOffset = ((index + 1) * _surahRowHeight)
                          .clamp(0.0, maxExtent);
                      _surahListController.animateTo(
                        targetOffset,
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                      );
                    }
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCommitmentStep(
    BuildContext context,
    AppLocalizations l10n, {
    required bool isRevisionOnly,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isRevisionOnly
              ? 'Your daily revision commitment'
              : l10n.onboardingCommitmentTitle,
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 8),
        Text(
          isRevisionOnly
              ? 'Since you have memorized the whole Quran, your daily commitment is dedicated to revision (Muraja\'ah) rather than new Hifz.'
              : l10n.onboardingCommitmentSubtitle,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        Text(
          l10n.dailyTimeLabel,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 10),
        if (isRevisionOnly) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final mins in const [15, 30, 45, 60])
                ChoiceChip(
                  label: Text(l10n.minutesShort(mins)),
                  selected: !_useCustomMinutes && _dailyMinutes == mins,
                  onSelected: (_) => setState(() {
                    _useCustomMinutes = false;
                    _dailyMinutes = mins;
                    _customMinutesController.text = '$mins';
                  }),
                ),
              ChoiceChip(
                key: const Key('custom_daily_minutes_chip'),
                label: Text(l10n.sessionCustom),
                selected: _useCustomMinutes,
                onSelected: (_) => setState(() {
                  _useCustomMinutes = true;
                  _customMinutesController.text = '$_dailyMinutes';
                }),
              ),
            ],
          ),
          if (_useCustomMinutes) ...[
            const SizedBox(height: 12),
            TextField(
              key: const Key('custom_daily_minutes_input'),
              controller: _customMinutesController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Custom daily minutes (5–240)',
                suffixText: 'min',
              ),
              onChanged: (v) {
                final parsed = int.tryParse(v.trim());
                if (parsed != null && parsed >= 5 && parsed <= 240) {
                  setState(() => _dailyMinutes = parsed);
                }
              },
            ),
          ],
        ] else
          SegmentedButton<int>(
            segments: [
              ButtonSegment(value: 10, label: Text(l10n.minutesShort(10))),
              ButtonSegment(value: 15, label: Text(l10n.minutesShort(15))),
              ButtonSegment(value: 20, label: Text(l10n.minutesShort(20))),
            ],
            selected: {_dailyMinutes},
            onSelectionChanged: (s) => setState(() => _dailyMinutes = s.first),
          ),
        const SizedBox(height: 20),
        if (isRevisionOnly) ...[
          Text(
            'Daily revision target (pages)',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final pages in const [2, 5, 10, 20])
                ChoiceChip(
                  label: Text(pages == 20 ? '20 pages (1 Juz)' : '$pages pages'),
                  selected: !_useCustomPages && _dailyPages == pages,
                  onSelected: (_) => setState(() {
                    _useCustomPages = false;
                    _dailyPages = pages;
                    _customPagesController.text = '$pages';
                  }),
                ),
              ChoiceChip(
                key: const Key('custom_daily_pages_chip'),
                label: Text(l10n.sessionCustom),
                selected: _useCustomPages,
                onSelected: (_) => setState(() {
                  _useCustomPages = true;
                  _customPagesController.text = '$_dailyPages';
                }),
              ),
            ],
          ),
          if (_useCustomPages) ...[
            const SizedBox(height: 12),
            TextField(
              key: const Key('custom_daily_pages_input'),
              controller: _customPagesController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Custom daily pages (1–60)',
                suffixText: 'pages',
              ),
              onChanged: (v) {
                final parsed = int.tryParse(v.trim());
                if (parsed != null && parsed >= 1 && parsed <= 60) {
                  setState(() => _dailyPages = parsed);
                }
              },
            ),
          ],
        ] else ...[
          Text(
            l10n.onboardingDailyTarget,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          SegmentedButton<int>(
            segments: [
              ButtonSegment(value: 3, label: Text(l10n.linesShort(3))),
              ButtonSegment(value: 4, label: Text(l10n.linesShort(4))),
              ButtonSegment(value: 5, label: Text(l10n.linesShort(5))),
            ],
            selected: {_dailyLines},
            onSelectionChanged: (s) => setState(() => _dailyLines = s.first),
          ),
        ],
        const SizedBox(height: 20),
        Text(
          l10n.onboardingSessionTime,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final entry in [
              ('fajr', l10n.afterPrayer(l10n.prayerFajr)),
              ('dhuhr', l10n.afterPrayer(l10n.prayerDhuhr)),
              ('asr', l10n.afterPrayer(l10n.prayerAsr)),
              ('maghrib', l10n.afterPrayer(l10n.prayerMaghrib)),
              ('isha', l10n.afterPrayer(l10n.prayerIsha)),
              ('custom', l10n.sessionCustom),
            ])
              ChoiceChip(
                label: Text(entry.$2),
                selected: _sessionTime == entry.$1,
                onSelected: (_) => setState(() => _sessionTime = entry.$1),
              ),
          ],
        ),
        if (_sessionTime == 'custom') ...[
          const SizedBox(height: 12),
          TextField(
            controller: _customTimeController,
            decoration: InputDecoration(labelText: l10n.customTimeHint),
          ),
        ],
        const SizedBox(height: 20),
        Text(
          l10n.revisionPreferenceLabel,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 10),
        SegmentedButton<String>(
          segments: [
            ButtonSegment(value: 'light', label: Text(l10n.prefLight)),
            ButtonSegment(value: 'balanced', label: Text(l10n.prefBalanced)),
            ButtonSegment(value: 'intensive', label: Text(l10n.prefIntensive)),
          ],
          selected: {_revisionPreference},
          onSelectionChanged: (s) =>
              setState(() => _revisionPreference = s.first),
        ),
      ],
    );
  }

  Widget _buildPathwayStep(
    BuildContext context,
    AppLocalizations l10n,
    List<QuranSurahRow> surahs, {
    required bool isRevisionOnly,
  }) {
    final byNumber = {for (final s in surahs) s.number: s};
    final suggested = _defaultPathwayNumbers
        .map((n) => byNumber[n])
        .whereType<QuranSurahRow>()
        .where((s) => !_memorizedSurahIds.contains(s.id))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isRevisionOnly ? 'Your revision plan' : l10n.onboardingPathwayTitle,
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 8),
        Text(
          isRevisionOnly
              ? 'All 114 surahs are marked as memorized. Your daily commitment is focused completely on revision.'
              : l10n.onboardingPathwaySubtitle,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        if (!isRevisionOnly) ...[
          DropdownButtonFormField<int?>(
            initialValue: _startingSurahId,
            decoration: InputDecoration(labelText: l10n.onboardingStartingSurah),
            items: [
              DropdownMenuItem<int?>(
                value: null,
                child: Text(l10n.onboardingUseDefaultPathway),
              ),
              ...surahs.map(
                (s) => DropdownMenuItem<int?>(
                  value: s.id,
                  child: Text(
                    isArabicLocale(context)
                        ? '${s.number}. ${s.nameArabic}'
                        : '${s.number}. ${s.nameTransliteration} (${s.nameArabic})',
                  ),
                ),
              ),
            ],
            onChanged: (v) => setState(() => _startingSurahId = v),
          ),
          const SizedBox(height: 20),
        ],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isRevisionOnly
                      ? '$_dailyPages pages/day · $_dailyMinutes min/day · ${_localizedPreference(l10n, _revisionPreference)} revision'
                      : l10n.onboardingPathwaySummary(
                          _dailyLines,
                          _dailyMinutes,
                          _localizedPreference(l10n, _revisionPreference),
                        ),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.deepForest,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.onboardingMemorizedSummary(_memorizedSurahIds.length),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (!isRevisionOnly && suggested.isNotEmpty) ...[
                  const Divider(height: 24),
                  Text(
                    l10n.onboardingNextUp(
                      suggested
                          .take(6)
                          .map(
                            (s) => localizedSurahName(
                              context,
                              nameTransliteration: s.nameTransliteration,
                              nameArabic: s.nameArabic,
                              surahNumber: s.number,
                            ),
                          )
                          .join(' → '),
                    ),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
