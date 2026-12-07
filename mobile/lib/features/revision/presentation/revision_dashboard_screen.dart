import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';

import '../../../core/localization/l10n_helpers.dart';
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
        );
    if (mounted) {
      setState(() {
        _data = data;
        _loading = false;
      });
    }
  }

  Future<void> _rateRevision(
    AppLocalizations l10n,
    RevisionItem item,
  ) async {
    final quality = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${localizedSurahName(context, nameTransliteration: item.surahName, nameArabic: item.surahNameArabic, surahNumber: item.surahId)} (${item.startAyah}–${item.endAyah})',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              for (final opt in [
                ('strong', l10n.qualityStrong),
                ('moderate', l10n.qualityModerate),
                ('weak', l10n.qualityWeak),
                ('not_memorized', l10n.qualityNotMemorized),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx, opt.$1),
                    child: Text(opt.$2),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (quality != null) {
      await ref
          .read(revisionRepositoryProvider)
          .completeRevision(item: item, quality: quality);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = _data;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.revisionDashboardTitle)),
      body: _loading || data == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _buildProgressCard(context, l10n, data),
                  const SizedBox(height: 24),
                  _buildSection(
                    context,
                    l10n,
                    title: l10n.dueTodayTitle(data.dueToday.length),
                    items: data.dueToday,
                    emptyText: l10n.dueTodayEmpty,
                    allowReview: true,
                  ),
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
              ),
            ),
    );
  }

  Widget _buildProgressCard(
    BuildContext context,
    AppLocalizations l10n,
    RevisionDashboardData data,
  ) {
    final progress = data.dailyCap > 0
        ? (data.completedTodayCount / data.dailyCap).clamp(0.0, 1.0)
        : 0.0;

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
          Text(
            '${l10n.revisionProgressSummary(data.completedTodayCount, data.dailyCap)}'
            '${data.backlogSpreadDays > 0 ? l10n.revisionBacklogSpread(data.backlogSpreadDays) : ''}',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppColors.offWhite),
          ),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: AppColors.deepForestLight,
            color: AppColors.warmSand,
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    AppLocalizations l10n, {
    required String title,
    required List<RevisionItem> items,
    required String emptyText,
    bool allowReview = false,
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
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  onTap: () => context.push(
                    '/hifz/surah/${item.surahId}?start=${item.startAyah}&end=${item.endAyah}',
                  ),
                  title: Text(
                    '${localizedSurahName(context, nameTransliteration: item.surahName, nameArabic: item.surahNameArabic, surahNumber: item.surahId)} · ${item.startAyah}–${item.endAyah}',
                  ),
                  subtitle: Text(
                    l10n.intervalCategoryLabel(
                      item.intervalDays,
                      localizeRevisionCategory(l10n, item.category),
                    ),
                  ),
                  trailing: allowReview
                      ? TextButton(
                          onPressed: () => _rateRevision(l10n, item),
                          child: Text(l10n.reviewAction),
                        )
                      : null,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
