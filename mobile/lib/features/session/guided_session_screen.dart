import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../plan/presentation/hifz_plan_controller.dart';
import '../quran/presentation/quran_reader_widget.dart';
import 'data/session_repository.dart';

class GuidedSessionScreen extends ConsumerStatefulWidget {
  const GuidedSessionScreen({super.key});

  @override
  ConsumerState<GuidedSessionScreen> createState() =>
      _GuidedSessionScreenState();
}

class _GuidedSessionScreenState extends ConsumerState<GuidedSessionScreen> {
  ActiveSessionData? _session;
  bool _loading = true;
  int _step = 1;
  Map<int, bool> _checklist = {};
  bool _confirmedAttempted = false;
  bool _confirmedSelfTested = false;
  String? _recallQuality;
  bool _submitting = false;

  static const _stepTitles = [
    '1. Today’s Portion',
    '2. Listen to Recitation',
    '3. Read & Repeat',
    '4. Memorize Line by Line',
    '5. Connect Lines Together',
    '6. Recite Without Looking',
    '7. Test Whole Portion',
    '8. Self-Assess & Complete',
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final plan = ref.read(hifzPlanControllerProvider).valueOrNull;
    final fallbackSurah =
        (plan != null && plan.pathwaySurahIds.isNotEmpty)
            ? plan.pathwaySurahIds.first
            : null;

    final session = await ref
        .read(sessionRepositoryProvider)
        .loadOrCreateTodaySession(fallbackSurahId: fallbackSurah);

    if (mounted) {
      setState(() {
        _session = session;
        _step = session?.currentStep ?? 1;
        _checklist = Map<int, bool>.from(session?.checklist ?? {});
        _loading = false;
      });
    }
  }

  Future<void> _goToStep(int nextStep) async {
    setState(() => _step = nextStep);
    if (_session != null) {
      await ref.read(sessionRepositoryProvider).saveStepProgress(
            data: _session!,
            currentStep: nextStep,
            checklist: _checklist,
          );
    }
  }

  Future<void> _complete() async {
    if (_session == null ||
        !_confirmedAttempted ||
        !_confirmedSelfTested ||
        _recallQuality == null) {
      return;
    }
    setState(() => _submitting = true);
    try {
      await ref.read(sessionRepositoryProvider).completeSession(
            data: _session!,
            checklist: _checklist,
            confirmedAttempted: _confirmedAttempted,
            confirmedSelfTested: _confirmedSelfTested,
            recallQuality: _recallQuality!,
          );
      if (mounted) {
        context.go('/home');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final session = _session;
    if (session == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Hifz Session')),
        body: const Center(child: Text('No portion available')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_stepTitles[_step - 1]),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: Center(
              child: Text(
                '$_step / 8',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.deepForest,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: _step / 8,
            backgroundColor: AppColors.warmSandLight,
            color: AppColors.deepForest,
          ),
          Expanded(child: _buildStepBody(context, session)),
          _buildFooter(context),
        ],
      ),
    );
  }

  Widget _buildStepBody(BuildContext context, ActiveSessionData session) {
    switch (_step) {
      case 1:
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.deepForest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${session.surah.number}. ${session.surah.nameTransliteration}',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: AppColors.warmSand,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Ayahs ${session.startAyah}–${session.endAyah}'
                    '${session.lineReference != null ? ' · ${session.lineReference}' : ''}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.offWhite,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Take a calm breath. Read the portion once to orient yourself.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        );
      case 4:
        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: session.ayahs.length,
          itemBuilder: (context, index) {
            final ayah = session.ayahs[index];
            final checked = _checklist[ayah.numberInSurah] ?? false;
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: CheckboxListTile(
                value: checked,
                onChanged: (v) {
                  setState(() => _checklist[ayah.numberInSurah] = v == true);
                },
                title: Text('Ayah ${ayah.verseKey}'),
                subtitle: Text(
                  ayah.textUthmani,
                  textDirection: TextDirection.rtl,
                ),
              ),
            );
          },
        );
      case 8:
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: GuidedSessionCompletionPanel(
            confirmedAttempted: _confirmedAttempted,
            confirmedSelfTested: _confirmedSelfTested,
            recallQuality: _recallQuality,
            submitting: _submitting,
            onConfirmedAttemptedChanged: (v) =>
                setState(() => _confirmedAttempted = v),
            onConfirmedSelfTestedChanged: (v) =>
                setState(() => _confirmedSelfTested = v),
            onQualitySelected: (q) => setState(() => _recallQuality = q),
            onComplete: _complete,
          ),
        );
      default:
        return QuranReaderWidget(
          surahNumber: session.surah.number,
          ayahs: session.ayahs,
        );
    }
  }

  Widget _buildFooter(BuildContext context) {
    if (_step == 8) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (_step > 1)
            Expanded(
              child: OutlinedButton(
                onPressed: () => _goToStep(_step - 1),
                child: const Text('Back'),
              ),
            ),
          if (_step > 1) const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: FilledButton(
              onPressed: () => _goToStep(_step + 1),
              child: const Text('Next Step'),
            ),
          ),
        ],
      ),
    );
  }
}

class GuidedSessionCompletionPanel extends StatelessWidget {
  const GuidedSessionCompletionPanel({
    super.key,
    required this.confirmedAttempted,
    required this.confirmedSelfTested,
    required this.recallQuality,
    required this.submitting,
    required this.onConfirmedAttemptedChanged,
    required this.onConfirmedSelfTestedChanged,
    required this.onQualitySelected,
    required this.onComplete,
  });

  final bool confirmedAttempted;
  final bool confirmedSelfTested;
  final String? recallQuality;
  final bool submitting;
  final ValueChanged<bool> onConfirmedAttemptedChanged;
  final ValueChanged<bool> onConfirmedSelfTestedChanged;
  final ValueChanged<String> onQualitySelected;
  final VoidCallback onComplete;

  bool get canComplete =>
      confirmedAttempted &&
      confirmedSelfTested &&
      recallQuality != null &&
      !submitting;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Honest self-assessment',
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'No pressure. If it is not memorized yet, it will stay as your gentle target tomorrow.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        CheckboxListTile(
          key: const Key('confirm_attempted_checkbox'),
          contentPadding: EdgeInsets.zero,
          value: confirmedAttempted,
          onChanged: (v) => onConfirmedAttemptedChanged(v == true),
          title: const Text('I attempted memorizing this portion'),
        ),
        CheckboxListTile(
          key: const Key('confirm_self_tested_checkbox'),
          contentPadding: EdgeInsets.zero,
          value: confirmedSelfTested,
          onChanged: (v) => onConfirmedSelfTestedChanged(v == true),
          title: const Text('I self-tested without looking'),
        ),
        const SizedBox(height: 20),
        Text(
          'How did recall feel?',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in const [
              ('strong', 'Strong'),
              ('moderate', 'Moderate'),
              ('weak', 'Weak'),
              ('not_memorized', 'Not memorized'),
            ])
              ChoiceChip(
                key: Key('quality_${option.$1}'),
                label: Text(option.$2),
                selected: recallQuality == option.$1,
                onSelected: (_) => onQualitySelected(option.$1),
              ),
          ],
        ),
        const SizedBox(height: 28),
        FilledButton(
          key: const Key('complete_session_btn'),
          onPressed: canComplete ? onComplete : null,
          child: submitting
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.offWhite,
                  ),
                )
              : const Text('Complete Session'),
        ),
      ],
    );
  }
}
