import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';

import '../../../core/localization/l10n_helpers.dart';
import '../../../core/storage/quran_database.dart';
import '../../../core/theme/app_colors.dart';
import '../../plan/presentation/hifz_plan_controller.dart';
import '../data/revision_repository.dart';
import '../domain/revision_engine.dart';

class RevisionDashboardScreen extends ConsumerStatefulWidget {
  const RevisionDashboardScreen({super.key});

  @override
  ConsumerState<RevisionDashboardScreen> createState() =>
      _RevisionDashboardScreenState();
}

class _RevisionDashboardScreenState
    extends ConsumerState<RevisionDashboardScreen> {
  RevisionDashboardData? _data;
  bool _loading = true;
  final Set<int> _submittingIds = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final plan = ref.read(hifzPlanControllerProvider).valueOrNull;
    final data = await ref.read(revisionRepositoryProvider).fetchDashboard(
          preference: plan?.revisionPreference ?? 'balanced',
          dailyMinutes: plan?.dailyMinutes ?? 15,
          isRevisionOnly: plan?.isRevisionOnly ?? false,
          dailyPages: plan?.dailyPages,
        );
    if (mounted) {
      setState(() {
        _data = data;
        _loading = false;
      });
    }
  }

  Future<void> _markRevision(RevisionItem item, String quality) async {
    final current = _data;
    if (current == null || _submittingIds.contains(item.id)) return;

    final remainingDue =
        current.dueToday.where((e) => e.id != item.id).toList();
    final nextCompletedCount = current.completedTodayCount + 1;
    final nextRemainingMins = remainingDue.fold<int>(
      0,
      (sum, e) => sum + e.estimatedMinutes,
    );
    final nextFinished = remainingDue.isEmpty;

    setState(() {
      _submittingIds.add(item.id);
      _data = RevisionDashboardData(
        dueToday: remainingDue,
        weakPortions: quality == 'weak'
            ? [
                item,
                ...current.weakPortions.where((e) => e.id != item.id),
              ]
            : current.weakPortions.where((e) => e.id != item.id).toList(),
        recentlyMemorized: current.recentlyMemorized,
        longTerm: current.longTerm,
        completedTodayCount: nextCompletedCount,
        dailyCap: current.dailyCap,
        backlogSpreadDays: nextFinished ? 0 : current.backlogSpreadDays,
        dailyMinutes: current.dailyMinutes,
        hifzMinutesBudget: current.hifzMinutesBudget,
        revisionMinutesBudget: current.revisionMinutesBudget,
        recommendedMinutes: nextRemainingMins,
        finishedToday: nextFinished,
      );
    });

    try {
      await ref
          .read(revisionRepositoryProvider)
          .completeRevision(item: item, quality: quality);
    } catch (_) {
      if (mounted) {
        setState(() => _data = current);
      }
    } finally {
      if (mounted) {
        setState(() => _submittingIds.remove(item.id));
      }
    }
  }

  Future<void> _pickCustomSurahToRevise(AppLocalizations l10n) async {
    final surahs = await ref.read(quranDatabaseProvider).getAllSurahs();
    if (!mounted || surahs.isEmpty) return;

    var query = '';
    final chosen = await showModalBottomSheet<QuranSurahRow>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final filtered = surahs.where((s) {
            if (query.trim().isEmpty) return true;
            final q = query.trim().toLowerCase();
            return s.nameTransliteration.toLowerCase().contains(q) ||
                s.nameEnglish.toLowerCase().contains(q) ||
                s.nameArabic.contains(q) ||
                s.number.toString() == q;
          }).toList();

          return SafeArea(
            child: SizedBox(
              height: MediaQuery.of(ctx).size.height * 0.72,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Revise Custom Surah',
                          style: Theme.of(ctx).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          key: const Key('custom_revision_surah_search'),
                          decoration: InputDecoration(
                            hintText: l10n.onboardingSearchSurah,
                            prefixIcon: const Icon(Icons.search),
                          ),
                          onChanged: (v) => setSheetState(() => query = v),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (_, idx) {
                        final s = filtered[idx];
                        return ListTile(
                          key: Key('custom_revision_surah_${s.number}'),
                          leading: CircleAvatar(
                            backgroundColor: AppColors.warmSandLight,
                            foregroundColor: AppColors.deepForest,
                            child: Text('${s.number}'),
                          ),
                          title: Text(
                            localizedSurahName(
                              ctx,
                              nameTransliteration: s.nameTransliteration,
                              nameArabic: s.nameArabic,
                              surahNumber: s.number,
                            ),
                          ),
                          subtitle: Text('Page ${s.pageStart} · ${s.ayahCount} ayahs'),
                          trailing: Text(s.nameArabic),
                          onTap: () => Navigator.pop(ctx, s),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    if (chosen == null || !mounted) return;
    await _showCustomSurahActionSheet(l10n, chosen);
  }

  Future<void> _showCustomSurahActionSheet(
    AppLocalizations l10n,
    QuranSurahRow surah,
  ) async {
    var isFull = true;
    var startAyah = 1;
    var endAyah = surah.ayahCount;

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
                            decoration: InputDecoration(
                              labelText: l10n.salahStartAyah,
                            ),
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
                            decoration: InputDecoration(
                              labelText: l10n.salahEndAyah,
                            ),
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
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      if (isFull) {
                        context.push('/hifz/surah/${surah.number}');
                      } else {
                        context.push(
                          '/hifz/surah/${surah.number}?start=$startAyah&end=$endAyah',
                        );
                      }
                    },
                    icon: const Icon(Icons.menu_book_rounded, size: 18),
                    label: const Text('Open in Medina Mushaf'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openInMushaf(RevisionItem item) {
    if (item.pageNumber != null) {
      context.push('/hifz/surah/${item.surahId}?page=${item.pageNumber}');
      return;
    }
    final base =
        '/hifz/surah/${item.surahId}?start=${item.startAyah}&end=${item.endAyah}';
    if (item.lineReference != null && item.lineReference!.isNotEmpty) {
      final encoded = Uri.encodeQueryComponent(item.lineReference!);
      context.push('$base&lineRef=$encoded');
    } else {
      context.push(base);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = _data;
    final isRevisionOnly =
        ref.watch(hifzPlanControllerProvider).valueOrNull?.isRevisionOnly ??
            false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.revisionDashboardTitle)),
      body: _loading || data == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _buildProgressCard(context, l10n, data, isRevisionOnly),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    key: const Key('revise_custom_surah_btn'),
                    onPressed: () => _pickCustomSurahToRevise(l10n),
                    icon: const Icon(Icons.menu_book_outlined, size: 18),
                    label: const Text('Revise Custom Surah'),
                  ),
                  const SizedBox(height: 20),
                  _buildRecommendedSection(context, l10n, data),
                  if (!isRevisionOnly) ...[
                    const SizedBox(height: 20),
                    _buildSection(
                      context,
                      l10n,
                      title: l10n.weakPortionsTitle(data.weakPortions.length),
                      items: data.weakPortions,
                      emptyText: l10n.weakPortionsEmpty,
                    ),
                    const SizedBox(height: 20),
                    _buildSection(
                      context,
                      l10n,
                      title: l10n.recentlyMemorizedTitle(
                        data.recentlyMemorized.length,
                      ),
                      items: data.recentlyMemorized,
                      emptyText: l10n.recentlyMemorizedEmpty,
                    ),
                    const SizedBox(height: 20),
                    _buildSection(
                      context,
                      l10n,
                      title: l10n.longTermRevisionTitle(data.longTerm.length),
                      items: data.longTerm,
                      emptyText: l10n.longTermRevisionEmpty,
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildProgressCard(
    BuildContext context,
    AppLocalizations l10n,
    RevisionDashboardData data,
    bool isRevisionOnly,
  ) {
    final totalTodayTarget =
        (data.completedTodayCount + data.dueToday.length).clamp(1, 999);
    final progress =
        (data.completedTodayCount / totalTodayTarget).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.deepForest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.todaysRevisionProgress,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(color: AppColors.warmSand),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (isRevisionOnly)
                _TimePill(
                  label: '${data.dailyCap} pages/day',
                )
              else
                _TimePill(
                  label: '${data.hifzMinutesBudget} min Hifz',
                ),
              _TimePill(
                label: '${data.revisionMinutesBudget} min Revision',
                highlighted: true,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${l10n.revisionProgressSummary(data.completedTodayCount, totalTodayTarget)}'
            '${data.recommendedMinutes > 0 ? ' · ~${data.recommendedMinutes} min left' : ''}'
            '${data.backlogSpreadDays > 0 ? l10n.revisionBacklogSpread(data.backlogSpreadDays) : ''}',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppColors.offWhite),
          ),
          const SizedBox(height: 14),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: progress),
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            builder: (context, animatedValue, _) => LinearProgressIndicator(
              value: animatedValue,
              backgroundColor: AppColors.deepForestLight,
              color: AppColors.warmSand,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendedSection(
    BuildContext context,
    AppLocalizations l10n,
    RevisionDashboardData data,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.dueTodayTitle(data.dueToday.length),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 10),
        if (data.dueToday.isEmpty)
          Card(
            color: (data.finishedToday || data.completedTodayCount > 0)
                ? AppColors.warmSandLight
                : null,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: (data.finishedToday || data.completedTodayCount > 0)
                  ? Row(
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.deepForest,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'You are finished for today',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      color: AppColors.deepForest,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.dueTodayEmpty,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(color: AppColors.ink),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : Text(
                      l10n.dueTodayEmpty,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
            ),
          )
        else
          ...data.dueToday.map((item) {
            final isSubmitting = _submittingIds.contains(item.id);
            final surahTitle = localizedSurahName(
              context,
              nameTransliteration: item.surahName,
              nameArabic: item.surahNameArabic,
              surahNumber: item.surahId,
            );
            final portionLabel =
                (item.lineReference != null && item.lineReference!.isNotEmpty)
                    ? localizeLineReference(l10n, item.lineReference!)
                    : '${item.startAyah}–${item.endAyah}';

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  leading: isSubmitting
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Checkbox(
                          key: Key('revision_check_${item.id}'),
                          value: false,
                          onChanged: (checked) {
                            if (checked == true) {
                              _markRevision(item, 'strong');
                            }
                          },
                        ),
                  onTap: () => _openInMushaf(item),
                  title: Text('$surahTitle · $portionLabel'),
                  subtitle: Text(
                    '~${item.estimatedMinutes} min · ${localizeRevisionCategory(l10n, item.category)}',
                  ),
                  trailing: IconButton(
                    tooltip: l10n.qualityWeak,
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: AppColors.inkMuted,
                    ),
                    onPressed: isSubmitting
                        ? null
                        : () => _markRevision(item, 'weak'),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildSection(
    BuildContext context,
    AppLocalizations l10n, {
    required String title,
    required List<RevisionItem> items,
    required String emptyText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        if (items.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                emptyText,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          )
        else
          ...items.map((item) {
            final surahTitle = localizedSurahName(
              context,
              nameTransliteration: item.surahName,
              nameArabic: item.surahNameArabic,
              surahNumber: item.surahId,
            );
            final portionLabel =
                (item.lineReference != null && item.lineReference!.isNotEmpty)
                    ? localizeLineReference(l10n, item.lineReference!)
                    : '${item.startAyah}–${item.endAyah}';
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  onTap: () => _openInMushaf(item),
                  title: Text('$surahTitle · $portionLabel'),
                  subtitle: Text(
                    l10n.intervalCategoryLabel(
                      item.intervalDays,
                      localizeRevisionCategory(l10n, item.category),
                    ),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _TimePill extends StatelessWidget {
  const _TimePill({
    required this.label,
    this.highlighted = false,
  });

  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.warmSand : AppColors.deepForestLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: highlighted ? AppColors.deepForest : AppColors.offWhite,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
