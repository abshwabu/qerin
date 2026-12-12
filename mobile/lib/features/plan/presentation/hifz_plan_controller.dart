import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/app_database.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/hifz_plan_repository.dart';
import '../domain/hifz_plan_model.dart';

class HifzPlanController extends AsyncNotifier<HifzPlanModel?> {
  @override
  Future<HifzPlanModel?> build() async {
    final user = ref.watch(authControllerProvider).valueOrNull;
    if (user == null || !user.hasCompletedOnboarding) {
      return null;
    }
    return ref.read(hifzPlanRepositoryProvider).fetchActivePlan();
  }

  Future<void> submitOnboarding({
    required String level,
    required bool hasTeacher,
    required String socialMode,
    required List<int> memorizedSurahIds,
    required int dailyMinutes,
    required int dailyLines,
    bool isRevisionOnly = false,
    int? dailyPages,
    required String sessionTime,
    String? customSessionTime,
    required String revisionPreference,
    int? startingSurahId,
  }) async {
    state = const AsyncLoading();
    final result = await ref.read(hifzPlanRepositoryProvider).submitOnboarding(
          level: level,
          hasTeacher: hasTeacher,
          socialMode: socialMode,
          memorizedSurahIds: memorizedSurahIds,
          dailyMinutes: dailyMinutes,
          dailyLines: dailyLines,
          isRevisionOnly: isRevisionOnly,
          dailyPages: dailyPages,
          sessionTime: sessionTime,
          customSessionTime: customSessionTime,
          revisionPreference: revisionPreference,
          startingSurahId: startingSurahId,
        );

    ref.read(authControllerProvider.notifier).updateUser(result.$1);
    state = AsyncData(result.$2);
  }

  Future<void> updateCommitment({
    int? dailyMinutes,
    int? dailyLines,
    int? dailyPages,
    String? sessionTime,
    String? customSessionTime,
    String? revisionPreference,
  }) async {
    final updated = await ref.read(hifzPlanRepositoryProvider).updateCommitment(
          dailyMinutes: dailyMinutes,
          dailyLines: dailyLines,
          dailyPages: dailyPages,
          sessionTime: sessionTime,
          customSessionTime: customSessionTime,
          revisionPreference: revisionPreference,
        );
    state = AsyncData(updated);
    if (dailyLines != null) {
      await ref
          .read(appDatabaseProvider)
          .setPreference('cached_today_target_json', '');
    }
  }
}

final hifzPlanControllerProvider =
    AsyncNotifierProvider<HifzPlanController, HifzPlanModel?>(
  HifzPlanController.new,
);
