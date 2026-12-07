import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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

  Future<void> _rateRevision(RevisionItem item) async {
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
                '${item.surahName ?? 'Surah ${item.surahId}'} (${item.startAyah}–${item.endAyah})',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              for (final opt in const [
                ('strong', 'Strong'),
                ('moderate', 'Moderate'),
                ('weak', 'Weak'),
                ('not_memorized', 'Not memorized'),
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
    final data = _data;

    return Scaffold(
      appBar: AppBar(title: const Text('Revision Dashboard')),
      body: _loading || data == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _buildProgressCard(context, data),
                  const SizedBox(height: 24),
                  _buildSection(
                    context,
                    title: 'Due Today (${data.dueToday.length})',
                    items: data.dueToday,
                    emptyText: 'All caught up for today.',
                    allowReview: true,
                  ),
                  const SizedBox(height: 20),
                  _buildSection(
                    context,
                    title: 'Weak Portions (${data.weakPortions.length})',
                    items: data.weakPortions,
                    emptyText: 'No weak portions right now.',
                  ),
                  const SizedBox(height: 20),
                  _buildSection(
                    context,
                    title:
                        'Recently Memorized (${data.recentlyMemorized.length})',
                    items: data.recentlyMemorized,
                    emptyText: 'No recent memorization items yet.',
                  ),
                  const SizedBox(height: 20),
                  _buildSection(
                    context,
                    title: 'Long-Term Revision (${data.longTerm.length})',
                    items: data.longTerm,
                    emptyText: 'Long-term items will appear as intervals grow.',
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildProgressCard(BuildContext context, RevisionDashboardData data) {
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
            'Today’s Revision Progress',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(color: AppColors.warmSand),
          ),
          const SizedBox(height: 8),
          Text(
            '${data.completedTodayCount} / ${data.dailyCap} portions reviewed'
            '${data.backlogSpreadDays > 0 ? ' · Backlog gently spread over ${data.backlogSpreadDays} days' : ''}',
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
    BuildContext context, {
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
                    '${item.surahName ?? 'Surah ${item.surahId}'} · Ayahs ${item.startAyah}–${item.endAyah}',
                  ),
                  subtitle: Text(
                    'Interval: ${item.intervalDays}d · ${item.category}',
                  ),
                  trailing: allowReview
                      ? TextButton(
                          onPressed: () => _rateRevision(item),
                          child: const Text('Review'),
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
