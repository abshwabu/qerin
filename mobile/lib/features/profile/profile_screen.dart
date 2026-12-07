import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/language_selector.dart';
import '../auth/presentation/auth_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authControllerProvider).valueOrNull;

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
                        l10n.profileDailyGoal(user.dailyGoalMinutes),
                        style: const TextStyle(color: AppColors.deepForest),
                      ),
                    ),
                  ],
                ),
              ),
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
