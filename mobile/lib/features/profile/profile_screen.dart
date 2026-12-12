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
import '../salah/data/salah_notification_service.dart';
import '../salah/domain/salah_settings.dart';
import '../salah/presentation/salah_settings_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authControllerProvider).valueOrNull;
    final plan = ref.watch(hifzPlanControllerProvider).valueOrNull;
    final reciter = ref.watch(reciterControllerProvider);
    final salahSettings = ref.watch(salahSettingsControllerProvider);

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
                      user.isOfflineGuest ? 'Offline Mode' : user.email,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (user.isOfflineGuest) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Companion and Ustaz features are unavailable in offline mode.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.inkMuted,
                            ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Chip(
                      backgroundColor: AppColors.warmSandLight,
                      side: const BorderSide(color: AppColors.warmSand),
                      label: Text(
                        l10n.profileDailyGoal(
                          plan?.dailyMinutes ?? user.dailyGoalMinutes,
                        ),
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
              l10n.dailyCommitmentTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan.isRevisionOnly
                          ? '${l10n.dailyTimeLabel} (${plan.dailyMinutes} min)'
                          : l10n.dailyTimeLabel,
                    ),
                    const SizedBox(height: 8),
                    if (plan.isRevisionOnly ||
                        ![10, 15, 20].contains(plan.dailyMinutes))
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final mins in const [15, 30, 45, 60])
                            ChoiceChip(
                              label: Text(l10n.minutesShort(mins)),
                              selected: plan.dailyMinutes == mins,
                              onSelected: (_) {
                                ref
                                    .read(hifzPlanControllerProvider.notifier)
                                    .updateCommitment(dailyMinutes: mins);
                              },
                            ),
                        ],
                      )
                    else
                      SegmentedButton<int>(
                        segments: [
                          ButtonSegment(
                            value: 10,
                            label: Text(l10n.minutesShort(10)),
                          ),
                          ButtonSegment(
                            value: 15,
                            label: Text(l10n.minutesShort(15)),
                          ),
                          ButtonSegment(
                            value: 20,
                            label: Text(l10n.minutesShort(20)),
                          ),
                        ],
                        selected: {plan.dailyMinutes},
                        onSelectionChanged: (s) {
                          ref
                              .read(hifzPlanControllerProvider.notifier)
                              .updateCommitment(dailyMinutes: s.first);
                        },
                      ),
                    const SizedBox(height: 16),
                    if (plan.isRevisionOnly) ...[
                      Text('Daily Revision Target (${plan.dailyPages ?? 5} pages/day)'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final pages in const [2, 5, 10, 20])
                            ChoiceChip(
                              label: Text(pages == 20 ? '20 pages (1 Juz)' : '$pages pages'),
                              selected: (plan.dailyPages ?? 5) == pages,
                              onSelected: (_) {
                                ref
                                    .read(hifzPlanControllerProvider.notifier)
                                    .updateCommitment(dailyPages: pages);
                              },
                            ),
                        ],
                      ),
                    ] else ...[
                      Text(l10n.dailyLinesLabel),
                      const SizedBox(height: 8),
                      SegmentedButton<int>(
                        segments: [
                          ButtonSegment(
                            value: 3,
                            label: Text(l10n.linesShort(3)),
                          ),
                          ButtonSegment(
                            value: 4,
                            label: Text(l10n.linesShort(4)),
                          ),
                          ButtonSegment(
                            value: 5,
                            label: Text(l10n.linesShort(5)),
                          ),
                        ],
                        selected: {plan.dailyLines},
                        onSelectionChanged: (s) {
                          ref
                              .read(hifzPlanControllerProvider.notifier)
                              .updateCommitment(dailyLines: s.first);
                        },
                      ),
                    ],
                    const SizedBox(height: 16),
                    Text(l10n.revisionPreferenceLabel),
                    const SizedBox(height: 8),
                    SegmentedButton<String>(
                      segments: [
                        ButtonSegment(
                          value: 'light',
                          label: Text(l10n.prefLight),
                        ),
                        ButtonSegment(
                          value: 'balanced',
                          label: Text(l10n.prefBalanced),
                        ),
                        ButtonSegment(
                          value: 'intensive',
                          label: Text(l10n.prefIntensive),
                        ),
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
            l10n.reciterLabel,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: reciter.slug,
            decoration: InputDecoration(labelText: l10n.preferredReciterLabel),
            items: availableReciters
                .map(
                  (r) => DropdownMenuItem<String>(
                    value: r.slug,
                    child: Text(
                      '${r.name} (${r.nameArabic})',
                      overflow: TextOverflow.ellipsis,
                    ),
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
            'Salah Prayer Times',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    key: const Key('salah_location_dropdown'),
                    isExpanded: true,
                    initialValue: defaultSalahLocations
                            .any((l) => l.key == salahSettings.locationKey)
                        ? salahSettings.locationKey
                        : 'addis_ababa',
                    decoration: const InputDecoration(
                      labelText: 'Location',
                    ),
                    items: defaultSalahLocations
                        .map(
                          (loc) => DropdownMenuItem<String>(
                            value: loc.key,
                            child: Text(
                              loc.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (key) {
                      if (key == null) return;
                      final loc = defaultSalahLocations.firstWhere(
                        (l) => l.key == key,
                      );
                      ref
                          .read(salahSettingsControllerProvider.notifier)
                          .setLocation(loc);
                    },
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    key: const Key('salah_method_dropdown'),
                    isExpanded: true,
                    initialValue: salahCalculationMethods
                            .any((m) => m.key == salahSettings.calculationMethod)
                        ? salahSettings.calculationMethod
                        : 'muslim_world_league',
                    decoration: const InputDecoration(
                      labelText: 'Calculation Method',
                    ),
                    items: salahCalculationMethods
                        .map(
                          (m) => DropdownMenuItem<String>(
                            value: m.key,
                            child: Text(
                              m.label,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (key) {
                      if (key != null) {
                        ref
                            .read(salahSettingsControllerProvider.notifier)
                            .setCalculationMethod(key);
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () async {
                        final granted = await ref
                            .read(salahNotificationServiceProvider)
                            .requestPermissionNow();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                granted
                                    ? 'Notification permission enabled.'
                                    : 'Please enable notifications in system settings.',
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.notifications_outlined, size: 18),
                      label: const Text('Notification Permission'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (user?.isOfflineGuest != true) ...[
            const SizedBox(height: 24),
            Text(
              l10n.notificationsTitle,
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
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(l10n.notificationsLoadHint),
                    ),
                  );
                }
                return Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: Text(l10n.sessionReminderLabel),
                        value: prefs.sessionReminderEnabled,
                        onChanged: (v) => ref
                            .read(communityRepositoryProvider)
                            .updateNotificationPrefs(sessionReminderEnabled: v),
                      ),
                      SwitchListTile(
                        title: Text(l10n.revisionReminderLabel),
                        value: prefs.revisionReminderEnabled,
                        onChanged: (v) => ref
                            .read(communityRepositoryProvider)
                            .updateNotificationPrefs(revisionReminderEnabled: v),
                      ),
                      SwitchListTile(
                        title: Text(l10n.partnerEncouragementLabel),
                        value: prefs.partnerEncouragementEnabled,
                        onChanged: (v) => ref
                            .read(communityRepositoryProvider)
                            .updateNotificationPrefs(
                              partnerEncouragementEnabled: v,
                            ),
                      ),
                      ListTile(
                        title: Text(l10n.quietHoursLabel),
                        subtitle: Text(
                          l10n.quietHoursSubtitle(
                            prefs.quietHoursStart,
                            prefs.quietHoursEnd,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
          const SizedBox(height: 36),
          OutlinedButton(
            onPressed: () {
              ref.read(authControllerProvider.notifier).logout();
            },
            child: Text(
              user?.isOfflineGuest == true
                  ? 'Sign In / Create Account'
                  : l10n.logoutButton,
            ),
          ),
        ],
      ),
    );
  }
}
