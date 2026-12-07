import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../auth/presentation/auth_controller.dart';
import '../journey/data/journey_repository.dart';
import '../plan/presentation/hifz_plan_controller.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  RecoveryStatus? _recovery;

  @override
  void initState() {
    super.initState();
    _loadRecovery();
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

  Future<void> _requestRestBreak() async {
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
                'Take a temporary break',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Your progress and milestones stay completely safe while expectations pause.',
              ),
              const SizedBox(height: 16),
              for (final d in const [3, 7, 14])
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx, d),
                    child: Text('Rest for $d days'),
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
    final recovery = _recovery;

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
                'Resting gently until ${recovery.restEndsAt}. Your progress is safe.',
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
                      recovery.message ??
                          "You missed a session. That is okay. Let's take a small step today.",
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton(
                          onPressed: () => context.push('/revisions'),
                          child: const Text('Short revision'),
                        ),
                        OutlinedButton(
                          onPressed: () => context.go('/community'),
                          child: const Text('Message partner'),
                        ),
                        OutlinedButton(
                          onPressed: () => context.go('/profile'),
                          child: const Text('Adjust commitment'),
                        ),
                        OutlinedButton(
                          onPressed: _requestRestBreak,
                          child: const Text('Request a break'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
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
                  plan != null
                      ? '${plan.dailyLines} lines · ${plan.dailyMinutes} min · after ${plan.sessionTime}'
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
                  child: const Text('Continue Hifz'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(20),
              onTap: () => context.push('/revisions'),
              title: Text(
                'Spaced-Repetition Revision',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              subtitle: Text(
                plan != null
                    ? 'Memorized in library: ${plan.memorizedCount} surahs · Revision: ${plan.revisionPreference}'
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
          const SizedBox(height: 14),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(20),
              onTap: () => context.push('/salah'),
              title: Text(
                'Salah Revision (Private & Optional)',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              subtitle: Text(
                'Optional personal suggestions per prayer · Never shared',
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
