import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/language_selector.dart';
import '../auth/presentation/auth_controller.dart';
import '../community/data/community_repository.dart';
import '../plan/presentation/hifz_plan_controller.dart';
import '../quran/domain/reciter.dart';
import '../quran/presentation/reciter_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authControllerProvider).valueOrNull;
    final plan = ref.watch(hifzPlanControllerProvider).valueOrNull;
    final reciter = ref.watch(reciterControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (user != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.email,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    Chip(
                      backgroundColor: AppColors.warmSandLight,
                      side: const BorderSide(color: AppColors.warmSand),
                      label: Text(
                        l10n.profileDailyGoal(plan?.dailyMinutes ?? user.dailyGoalMinutes),
                        style: const TextStyle(color: AppColors.deepForest),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (plan != null) ...[
            const SizedBox(height: 24),
            Text(
              'Daily Commitment',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Daily Time'),
                    const SizedBox(height: 8),
                    SegmentedButton<int>(
                      segments: const [
                        ButtonSegment(value: 10, label: Text('10 min')),
                        ButtonSegment(value: 15, label: Text('15 min')),
                        ButtonSegment(value: 20, label: Text('20 min')),
                      ],
                      selected: {plan.dailyMinutes},
                      onSelectionChanged: (s) {
                        ref
                            .read(hifzPlanControllerProvider.notifier)
                            .updateCommitment(dailyMinutes: s.first);
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text('Daily Lines'),
                    const SizedBox(height: 8),
                    SegmentedButton<int>(
                      segments: const [
                        ButtonSegment(value: 3, label: Text('3 lines')),
                        ButtonSegment(value: 4, label: Text('4 lines')),
                        ButtonSegment(value: 5, label: Text('5 lines')),
                      ],
                      selected: {plan.dailyLines},
                      onSelectionChanged: (s) {
                        ref
                            .read(hifzPlanControllerProvider.notifier)
                            .updateCommitment(dailyLines: s.first);
                      },
                    ),
                    const SizedBox(height: 16),
                    const Text('Revision Preference'),
                    const SizedBox(height: 8),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'light', label: Text('Light')),
                        ButtonSegment(value: 'balanced', label: Text('Balanced')),
                        ButtonSegment(value: 'intensive', label: Text('Intensive')),
                      ],
                      selected: {plan.revisionPreference},
                      onSelectionChanged: (s) {
                        ref
                            .read(hifzPlanControllerProvider.notifier)
                            .updateCommitment(revisionPreference: s.first);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          Text(
            'Reciter',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: reciter.slug,
            decoration: const InputDecoration(labelText: 'Preferred Reciter'),
            items: availableReciters
                .map(
                  (r) => DropdownMenuItem<String>(
                    value: r.slug,
                    child: Text('${r.name} (${r.nameArabic})'),
                  ),
                )
                .toList(),
            onChanged: (slug) {
              if (slug != null) {
                ref
                    .read(reciterControllerProvider.notifier)
                    .selectReciter(slug);
              }
            },
          ),
          const SizedBox(height: 24),
          Text(
            l10n.languageLabel,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          LanguageSelector(
            onSelected: (code) {
              ref
                  .read(authControllerProvider.notifier)
                  .updatePreferredLanguage(code);
            },
          ),
          const SizedBox(height: 24),
          Text(
            'Notifications & Quiet Hours',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          FutureBuilder<NotificationPrefsModel>(
            future: ref
                .read(communityRepositoryProvider)
                .fetchNotificationPrefs(),
            builder: (context, snapshot) {
              final prefs = snapshot.data;
              if (prefs == null) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Notification preferences load when online.'),
                  ),
                );
              }
              return Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Session reminder'),
                      value: prefs.sessionReminderEnabled,
                      onChanged: (v) => ref
                          .read(communityRepositoryProvider)
                          .updateNotificationPrefs(sessionReminderEnabled: v),
                    ),
                    SwitchListTile(
                      title: const Text('Due-revision reminder'),
                      value: prefs.revisionReminderEnabled,
                      onChanged: (v) => ref
                          .read(communityRepositoryProvider)
                          .updateNotificationPrefs(revisionReminderEnabled: v),
                    ),
                    SwitchListTile(
                      title: const Text('Partner encouragement'),
                      value: prefs.partnerEncouragementEnabled,
                      onChanged: (v) => ref
                          .read(communityRepositoryProvider)
                          .updateNotificationPrefs(
                            partnerEncouragementEnabled: v,
                          ),
                    ),
                    ListTile(
                      title: const Text('Quiet hours'),
                      subtitle: Text(
                        '${prefs.quietHoursStart} – ${prefs.quietHoursEnd} · Max 2 reminders/day',
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 36),
          OutlinedButton(
            onPressed: () {
              ref.read(authControllerProvider.notifier).logout();
            },
            child: Text(l10n.logoutButton),
          ),
        ],
      ),
    );
  }
}
