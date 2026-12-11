import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';

import '../../core/localization/l10n_helpers.dart';
import '../../core/storage/quran_database.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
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
      ref.invalidate(todayCommitmentCompletedProvider);
      if (mounted) {
        context.go('/home');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  String _stepTitle(AppLocalizations l10n, int step) {
    return switch (step) {
      1 => l10n.sessionStep1,
      2 => l10n.sessionStep2,
      3 => l10n.sessionStep3,
      4 => l10n.sessionStep4,
      5 => l10n.sessionStep5,
      6 => l10n.sessionStep6,
      7 => l10n.sessionStep7,
      _ => l10n.sessionStep8,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final session = _session;
    if (session == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.sessionTitle)),
        body: Center(child: Text(l10n.sessionNoPortion)),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_stepTitle(l10n, _step)),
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
          Expanded(child: _buildStepBody(context, l10n, session)),
          _buildFooter(context, l10n),
        ],
      ),
    );
  }

  Widget _buildStepBody(
    BuildContext context,
    AppLocalizations l10n,
    ActiveSessionData session,
  ) {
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
                    '${session.surah.number}. ${localizedSurahName(context, nameTransliteration: session.surah.nameTransliteration, nameArabic: session.surah.nameArabic, surahNumber: session.surah.number)}',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: AppColors.warmSand,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    (session.lineReference != null &&
                            session.lineReference!.isNotEmpty)
                        ? localizeLineReference(l10n, session.lineReference!)
                        : l10n.ayahRangeLabel(
                            '',
                            session.startAyah,
                            session.endAyah,
                          ),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.offWhite,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.sessionOrientHint,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        );
      case 4:
        final lineGroups = <int, List<MushafLineSegmentRow>>{};
        for (final seg in session.mushafSegments) {
          if (seg.lineType != 'text') continue;
          lineGroups.putIfAbsent(seg.lineNumber, () => []).add(seg);
        }
        final sortedLines = lineGroups.keys.toList()..sort();

        if (sortedLines.isEmpty) {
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
                  title: Text(l10n.ayahLabel(ayah.verseKey)),
                  subtitle: Text(
                    ayah.textUthmani,
                    textDirection: TextDirection.rtl,
                  ),
                ),
              );
            },
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: sortedLines.length,
          itemBuilder: (context, index) {
            final lineNumber = sortedLines[index];
            final segs = lineGroups[lineNumber]!;
            final pageNumber = segs.first.pageNumber;
            final lineText = segs
                .map((s) => s.textUthmani.trim())
                .where((t) => t.isNotEmpty)
                .join(' ');
            final checked = _checklist[lineNumber] ?? false;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              color: const Color(0xFFFAF5EA),
              child: CheckboxListTile(
                key: Key('line_checklist_$lineNumber'),
                value: checked,
                onChanged: (v) {
                  setState(() => _checklist[lineNumber] = v == true);
                },
                title: Text(
                  l10n.pageLineRef(pageNumber, lineNumber),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF4B6443),
                        fontWeight: FontWeight.w600,
                      ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        lineText,
                        maxLines: 1,
                        softWrap: false,
                        textScaler: TextScaler.noScaling,
                        style: AppTheme.quranTextStyle(
                          fontSize: 21,
                          height: 1.5,
                          color: const Color(0xFF141414),
                        ),
                      ),
                    ),
                  ),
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
          mushafMode: true,
          surahArabicName: session.surah.nameArabic,
          mushafLineSegments: session.mushafSegments,
          surahNamesByNumber: {session.surah.number: session.surah.nameArabic},
        );
    }
  }

  Widget _buildFooter(BuildContext context, AppLocalizations l10n) {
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
                child: Text(l10n.sessionBack),
              ),
            ),
          if (_step > 1) const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: FilledButton(
              onPressed: () => _goToStep(_step + 1),
              child: Text(l10n.sessionNextStep),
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
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.honestSelfAssessment,
          style: Theme.of(context).textTheme.displayMedium,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.honestSelfAssessmentDesc,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        CheckboxListTile(
          key: const Key('confirm_attempted_checkbox'),
          contentPadding: EdgeInsets.zero,
          value: confirmedAttempted,
          onChanged: (v) => onConfirmedAttemptedChanged(v == true),
          title: Text(l10n.confirmAttemptedLabel),
        ),
        CheckboxListTile(
          key: const Key('confirm_self_tested_checkbox'),
          contentPadding: EdgeInsets.zero,
          value: confirmedSelfTested,
          onChanged: (v) => onConfirmedSelfTestedChanged(v == true),
          title: Text(l10n.confirmSelfTestedLabel),
        ),
        const SizedBox(height: 20),
        Text(
          l10n.howDidRecallFeel,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in [
              ('strong', l10n.qualityStrong),
              ('moderate', l10n.qualityModerate),
              ('weak', l10n.qualityWeak),
              ('not_memorized', l10n.qualityNotMemorized),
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
              : Text(l10n.completeSessionButton),
        ),
      ],
    );
  }
}
