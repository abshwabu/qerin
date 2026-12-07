import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/quran_database.dart';
import '../../core/theme/app_colors.dart';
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

  // Step 1: Assessment
  String _level = 'beginner';
  bool _hasTeacher = false;
  String _socialMode = 'independent';
  final Set<int> _memorizedSurahIds = {};
  String _surahSearch = '';

  // Step 2: Commitment
  int _dailyMinutes = 15;
  int _dailyLines = 3;
  String _sessionTime = 'fajr';
  final _customTimeController = TextEditingController();
  String _revisionPreference = 'balanced';

  // Step 3: Pathway
  int? _startingSurahId;

  static const _defaultPathwayNumbers = [
    112, 113, 114, // Al-Ikhlas, Al-Falaq, An-Nas
    108, 103, 106, // Al-Kawthar, Al-Asr, Quraysh
    109, 107, 105, // Al-Kafirun, Al-Ma'un, Al-Fil
    104, 102, 101, // Al-Humazah, At-Takathur, Al-Qari'ah
  ];

  @override
  void dispose() {
    _customTimeController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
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
            sessionTime: _sessionTime,
            customSessionTime:
                _sessionTime == 'custom' ? _customTimeController.text.trim() : null,
            revisionPreference: _revisionPreference,
            startingSurahId: _startingSurahId,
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

  @override
  Widget build(BuildContext context) {
    final quranDb = ref.watch(quranDatabaseProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Step ${_step + 1} of 3'),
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
                      0 => _buildAssessmentStep(context, surahs),
                      1 => _buildCommitmentStep(context),
                      _ => _buildPathwayStep(context, surahs),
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
                              _finish();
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
                        : Text(_step < 2 ? 'Continue' : 'Begin My Plan'),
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
    List<QuranSurahRow> surahs,
  ) {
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
          'Your starting point',
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'No deadlines, no shame. Tell us where you are today.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        Text('Current level', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'beginner', label: Text('Beginner')),
            ButtonSegment(value: 'intermediate', label: Text('Intermediate')),
            ButtonSegment(value: 'advanced', label: Text('Advanced')),
          ],
          selected: {_level},
          onSelectionChanged: (s) => setState(() => _level = s.first),
        ),
        const SizedBox(height: 20),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('I have a teacher or Ustadha/Ustadh'),
          value: _hasTeacher,
          onChanged: (v) => setState(() => _hasTeacher = v),
        ),
        const SizedBox(height: 12),
        Text('How you prefer to learn', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'independent', label: Text('Independent')),
            ButtonSegment(value: 'partner', label: Text('Partner')),
            ButtonSegment(value: 'group', label: Text('Group')),
          ],
          selected: {_socialMode},
          onSelectionChanged: (s) => setState(() => _socialMode = s.first),
        ),
        const SizedBox(height: 24),
        Text(
          'Already-memorized surahs (${_memorizedSurahIds.length} selected)',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        TextField(
          decoration: const InputDecoration(
            hintText: 'Search surah by name or number...',
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (v) => setState(() => _surahSearch = v),
        ),
        const SizedBox(height: 12),
        Container(
          height: 240,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: ListView.builder(
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final surah = filtered[index];
              final checked = _memorizedSurahIds.contains(surah.id);
              return CheckboxListTile(
                value: checked,
                title: Text('${surah.number}. ${surah.nameTransliteration}'),
                subtitle: Text(surah.nameEnglish),
                secondary: Text(surah.nameArabic),
                onChanged: (val) {
                  setState(() {
                    if (val == true) {
                      _memorizedSurahIds.add(surah.id);
                    } else {
                      _memorizedSurahIds.remove(surah.id);
                    }
                  });
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCommitmentStep(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your daily commitment',
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Small, steady steps. You can adjust this anytime without losing progress.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        Text('Daily time', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 10, label: Text('10 min')),
            ButtonSegment(value: 15, label: Text('15 min')),
            ButtonSegment(value: 20, label: Text('20 min')),
          ],
          selected: {_dailyMinutes},
          onSelectionChanged: (s) => setState(() => _dailyMinutes = s.first),
        ),
        const SizedBox(height: 20),
        Text('Daily target', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 3, label: Text('3 lines')),
            ButtonSegment(value: 4, label: Text('4 lines')),
            ButtonSegment(value: 5, label: Text('5 lines')),
          ],
          selected: {_dailyLines},
          onSelectionChanged: (s) => setState(() => _dailyLines = s.first),
        ),
        const SizedBox(height: 20),
        Text('Preferred session time', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final entry in const [
              ('fajr', 'After Fajr'),
              ('dhuhr', 'After Dhuhr'),
              ('asr', 'After Asr'),
              ('maghrib', 'After Maghrib'),
              ('isha', 'After Isha'),
              ('custom', 'Custom'),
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
            decoration: const InputDecoration(
              labelText: 'Custom time (e.g. 06:30 or Before sleep)',
            ),
          ),
        ],
        const SizedBox(height: 20),
        Text('Revision preference', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'light', label: Text('Light')),
            ButtonSegment(value: 'balanced', label: Text('Balanced')),
            ButtonSegment(value: 'intensive', label: Text('Intensive')),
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
    List<QuranSurahRow> surahs,
  ) {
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
          'Your suggested pathway',
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'A gentle Juz Amma path, or pick any surah to begin with.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        DropdownButtonFormField<int?>(
          initialValue: _startingSurahId,
          decoration: const InputDecoration(
            labelText: 'Starting surah (optional override)',
          ),
          items: [
            const DropdownMenuItem<int?>(
              value: null,
              child: Text('Use suggested Juz Amma pathway'),
            ),
            ...surahs.map(
              (s) => DropdownMenuItem<int?>(
                value: s.id,
                child: Text('${s.number}. ${s.nameTransliteration} (${s.nameArabic})'),
              ),
            ),
          ],
          onChanged: (v) => setState(() => _startingSurahId = v),
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$_dailyLines lines/day · $_dailyMinutes min · $_revisionPreference revision',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.deepForest,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${_memorizedSurahIds.length} memorized surahs added to your revision library.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (suggested.isNotEmpty) ...[
                  const Divider(height: 24),
                  Text(
                    'Next up: ${suggested.take(6).map((s) => s.nameTransliteration).join(' → ')}',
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
