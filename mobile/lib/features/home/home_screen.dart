import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../auth/presentation/auth_controller.dart';
import '../plan/presentation/hifz_plan_controller.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authControllerProvider).valueOrNull;
    final plan = ref.watch(hifzPlanControllerProvider).valueOrNull;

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
