import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifz_companion/l10n/app_localizations.dart';

import '../localization/locale_controller.dart';
import '../theme/app_colors.dart';

class LanguageSelector extends ConsumerWidget {
  const LanguageSelector({
    super.key,
    this.onSelected,
  });

  final ValueChanged<String>? onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final currentCode = ref.watch(localeControllerProvider).languageCode;

    final options = [
      ('en', l10n.languageEnglish),
      ('ar', l10n.languageArabic),
      ('am', l10n.languageAmharic),
    ];

    return SegmentedButton<String>(
      segments: options
          .map(
            (opt) => ButtonSegment<String>(
              value: opt.$1,
              label: Text(opt.$2),
            ),
          )
          .toList(),
      selected: {currentCode},
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.warmSandLight;
          }
          return AppColors.surface;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.deepForest;
          }
          return AppColors.inkMuted;
        }),
        side: WidgetStateProperty.all(
          const BorderSide(color: AppColors.border),
        ),
      ),
      onSelectionChanged: (selection) {
        final code = selection.first;
        if (onSelected != null) {
          onSelected!(code);
        } else {
          ref.read(localeControllerProvider.notifier).setLocaleCode(code);
        }
      },
    );
  }
}
