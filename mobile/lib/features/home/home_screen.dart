import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../auth/presentation/auth_controller.dart';
import '../journey/data/journey_repository.dart';
import '../plan/presentation/hifz_plan_controller.dart';
import '../revision/domain/revision_engine.dart';
import '../session/data/session_repository.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with WidgetsBindingObserver {
  RecoveryStatus? _recovery;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadRecovery();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(todayCommitmentCompletedProvider);
      _loadRecovery();
    }
  }

  Future<void> _loadRecovery() async {
    try {
      final status =
          await ref.read(journeyRepositoryProvider).fetchRecoveryStatus();
      if (mounted) setState(() => _recovery = status);
    } catch (_) {
      // Offline or unauthenticated
    }
  }

  String _localizedSessionTime(AppLocalizations l10n, String key) {
    return switch (key) {
      'fajr' => l10n.prayerFajr,
      'dhuhr' => l10n.prayerDhuhr,
      'asr' => l10n.prayerAsr,
      'maghrib' => l10n.prayerMaghrib,
      'isha' => l10n.prayerIsha,
      _ => l10n.sessionCustom,
    };
  }

  String _localizedPreference(AppLocalizations l10n, String pref) {
    return switch (pref) {
      'light' => l10n.prefLight,
      'intensive' => l10n.prefIntensive,
      _ => l10n.prefBalanced,
    };
  }

  Future<void> _requestRestBreak(AppLocalizations l10n) async {
    final days = await showModalBottomSheet<int>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.restBreakTitle,
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(l10n.restBreakDesc),
              const SizedBox(height: 16),
              for (final d in const [3, 7, 14])
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx, d),
                    child: Text(l10n.restForDays(d)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (days != null) {
      final updated = await ref
          .read(journeyRepositoryProvider)
          .startRestPeriod(days: days);
      if (mounted) setState(() => _recovery = updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authControllerProvider).valueOrNull;
    final plan = ref.watch(hifzPlanControllerProvider).valueOrNull;
    final completedToday =
        ref.watch(todayCommitmentCompletedProvider).valueOrNull ?? false;
    final recovery = _recovery;
    final timeSplit = plan != null
        ? RevisionEngineLogic.timeSplit(plan.dailyMinutes)
        : null;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navHome)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            l10n.homeGreeting(user?.name ?? ''),
            style: Theme.of(context).textTheme.displayMedium,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.tagline,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (recovery != null && recovery.onRest) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.warmSandLight,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.warmSand),
              ),
              child: Text(
                l10n.restingBanner(recovery.restEndsAt ?? ''),
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: AppColors.deepForest),
              ),
            ),
          ],
          if (recovery != null && recovery.needsRecovery) ...[
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.recoveryDefaultMessage,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton(
                          onPressed: () => context.push('/revisions'),
                          child: Text(l10n.recoveryShortRevision),
                        ),
                        OutlinedButton(
                          onPressed: () => context.go('/community'),
                          child: Text(l10n.recoveryMessagePartner),
                        ),
                        OutlinedButton(
                          onPressed: () => context.go('/profile'),
                          child: Text(l10n.recoveryAdjustCommitment),
                        ),
                        OutlinedButton(
                          onPressed: () => _requestRestBreak(l10n),
                          child: Text(l10n.recoveryRequestBreak),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (plan?.isRevisionOnly == true) ...[
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.deepForest,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily Revision Commitment',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppColors.warmSand,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${plan!.dailyPages ?? 5} pages/day · ${plan.dailyMinutes} min · ${_localizedSessionTime(l10n, plan.sessionTime)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.offWhite.withValues(alpha: 0.85),
                        ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا',
                    textDirection: TextDirection.rtl,
                    style: AppTheme.quranTextStyle(
                      fontSize: 24,
                      color: AppColors.offWhite,
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.warmSand,
                      foregroundColor: AppColors.deepForest,
                    ),
                    onPressed: () => context.push('/revisions'),
                    child: const Text('Start Daily Revision'),
                  ),
                ],
              ),
            ),
          ] else if (!completedToday) ...[
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.deepForest,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.homeDailyCommitment,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppColors.warmSand,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    plan != null && timeSplit != null
                        ? l10n.homePlanSummary(
                            plan.dailyLines,
                            timeSplit.hifzMinutes,
                            _localizedSessionTime(l10n, plan.sessionTime),
                          )
                        : l10n.homeDailyCommitmentDesc,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.offWhite.withValues(alpha: 0.85),
                        ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا',
                    textDirection: TextDirection.rtl,
                    style: AppTheme.quranTextStyle(
                      fontSize: 24,
                      color: AppColors.offWhite,
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.warmSand,
                      foregroundColor: AppColors.deepForest,
                    ),
                    onPressed: () => context.push('/session'),
                    child: Text(l10n.continueHifz),
                  ),
                ],
              ),
            ),
          ],
          if (plan?.isRevisionOnly != true) ...[
            const SizedBox(height: 24),
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(20),
                onTap: () => context.push('/revisions'),
                title: Text(
                  l10n.revisionCardTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                subtitle: Text(
                  plan != null && timeSplit != null
                      ? '${timeSplit.revisionMinutes} min · ${l10n.revisionCardSubtitle(plan.memorizedCount, _localizedPreference(l10n, plan.revisionPreference))}'
                      : l10n.homePlaceholderDesc,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: AppColors.deepForest,
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(20),
              onTap: () => context.push('/salah'),
              title: Text(
                l10n.salahCardTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              subtitle: Text(
                l10n.salahCardSubtitle,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              trailing: const Icon(
                Icons.lock_outline_rounded,
                size: 18,
                color: AppColors.deepForest,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
