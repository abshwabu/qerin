import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/locale_controller.dart';
import '../data/auth_repository.dart';
import '../domain/user_model.dart';

class AuthController extends AsyncNotifier<UserModel?> {
  @override
  Future<UserModel?> build() async {
    final repo = ref.read(authRepositoryProvider);
    return repo.restoreSession();
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user = await ref.read(authRepositoryProvider).login(
            email: email,
            password: password,
          );
      await ref
          .read(localeControllerProvider.notifier)
          .setLocaleCode(user.preferredLanguage);
      return user;
    });
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String preferredLanguage,
    int dailyGoalMinutes = 15,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final user = await ref.read(authRepositoryProvider).register(
            name: name,
            email: email,
            password: password,
            passwordConfirmation: passwordConfirmation,
            preferredLanguage: preferredLanguage,
            dailyGoalMinutes: dailyGoalMinutes,
          );
      await ref
          .read(localeControllerProvider.notifier)
          .setLocaleCode(user.preferredLanguage);
      return user;
    });
  }

  Future<void> continueOffline() async {
    final lang = ref.read(localeControllerProvider).languageCode;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return ref.read(authRepositoryProvider).enterOfflineMode(
            preferredLanguage: lang,
          );
    });
  }

  Future<void> updatePreferredLanguage(String code) async {
    await ref.read(localeControllerProvider.notifier).setLocaleCode(code);
    final current = state.valueOrNull;
    if (current == null) return;
    if (current.isOfflineGuest) {
      final updated = current.copyWith(preferredLanguage: code);
      state = AsyncData(updated);
      await ref.read(authRepositoryProvider).cacheUser(updated);
      return;
    }

    try {
      final updated = await ref
          .read(authRepositoryProvider)
          .updateProfile(preferredLanguage: code);
      state = AsyncData(updated);
    } catch (_) {
      state = AsyncData(current.copyWith(preferredLanguage: code));
    }
  }

  void updateUser(UserModel updated) {
    state = AsyncData(updated);
    ref.read(authRepositoryProvider).cacheUser(updated);
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData(null);
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, UserModel?>(AuthController.new);
