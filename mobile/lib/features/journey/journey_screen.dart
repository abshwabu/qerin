import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';

import '../../core/theme/app_colors.dart';
import 'data/journey_repository.dart';

class JourneyScreen extends ConsumerStatefulWidget {
  const JourneyScreen({super.key});

  @override
  ConsumerState<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends ConsumerState<JourneyScreen> {
  JourneyData? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await ref.read(journeyRepositoryProvider).fetchJourney();
      if (mounted) {
        setState(() {
          _data = data;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = _data;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navJourney)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : data == null
              ? Center(
                  child: Text(
                    l10n.journeyPlaceholderDesc,
                    textAlign: TextAlign.center,
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      _buildTotalsRow(context, data.totals),
                      const SizedBox(height: 24),
                      Text(
                        '114-Surah Memorization Map',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      _buildSurahMap(context, data.surahMap),
                      const SizedBox(height: 24),
                      Text(
                        'Milestones (${data.milestones.length})',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      if (data.milestones.isEmpty)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text(
                              'Your milestones will appear here as you take steady steps.',
                            ),
                          ),
                        )
                      else
                        ...data.milestones.map(
                          (m) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0.94, end: 1.0),
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeOutCubic,
                              builder: (context, scale, child) =>
                                  Transform.scale(scale: scale, child: child),
                              child: Card(
                                child: ListTile(
                                  leading: const CircleAvatar(
                                    backgroundColor: AppColors.warmSandLight,
                                    foregroundColor: AppColors.deepForest,
                                    child: Icon(Icons.auto_awesome_rounded),
                                  ),
                                  title: Text(m.title),
                                  subtitle: Text(m.description),
                                ),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),
                      Text(
                        'Consistency History (${data.consistencyDates.length} days)',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: data.consistencyDates
                            .map(
                              (d) => Chip(
                                backgroundColor: AppColors.warmSandLight,
                                label: Text(d),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildTotalsRow(BuildContext context, JourneyTotals totals) {
    Widget stat(String label, int value) {
      return Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
            child: Column(
              children: [
                Text(
                  '$value',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: AppColors.deepForest,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        stat('Surahs', totals.memorizedSurahs),
        const SizedBox(width: 10),
        stat('Ayahs', totals.memorizedAyahs),
        const SizedBox(width: 10),
        stat('Lines', totals.memorizedLines),
      ],
    );
  }

  Widget _buildSurahMap(BuildContext context, List<SurahMapCell> cells) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 6,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        childAspectRatio: 1.0,
      ),
      itemCount: cells.length,
      itemBuilder: (context, index) {
        final cell = cells[index];
        final Color bg;
        final Color fg;
        if (cell.status == 'memorized') {
          bg = AppColors.deepForest;
          fg = AppColors.offWhite;
        } else if (cell.status == 'partial') {
          bg = AppColors.warmSand;
          fg = AppColors.deepForest;
        } else {
          bg = AppColors.surface;
          fg = AppColors.inkMuted;
        }

        return InkWell(
          onTap: () => context.push('/hifz/surah/${cell.number}'),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              '${cell.number}',
              style: TextStyle(
                color: fg,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      },
    );
  }
}
