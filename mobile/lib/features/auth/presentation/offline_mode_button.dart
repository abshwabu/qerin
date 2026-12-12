import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import 'auth_controller.dart';

class ContinueOfflineButton extends ConsumerWidget {
  const ContinueOfflineButton({
    super.key,
    this.disabled = false,
  });

  final bool disabled;

  Future<void> _confirmOfflineMode(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Use Offline Mode?'),
        content: const Text(
          'You can read the Medina Mushaf, follow daily Hifz lines, revise, and receive Salah reminders completely offline without an account.\n\n'
          'Please note: In offline mode, you cannot use the app with a Companion (accountability partner) or an Ustaz (teacher), and your progress is saved only on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('confirm_offline_mode_btn'),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Continue Offline'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(authControllerProvider.notifier).continueOffline();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          key: const Key('continue_offline_btn'),
          onPressed: disabled ? null : () => _confirmOfflineMode(context, ref),
          icon: const Icon(Icons.cloud_off_outlined, size: 18),
          label: const Text('Continue Offline (Skip Sign Up)'),
        ),
        const SizedBox(height: 6),
        Text(
          'Offline mode does not support Companion or Ustaz features.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.inkMuted,
              ),
        ),
      ],
    );
  }
}
