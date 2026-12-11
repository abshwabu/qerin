import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/app_database.dart';
import '../data/salah_notification_service.dart';
import '../data/salah_repository.dart';
import '../domain/salah_settings.dart';

class SalahSettingsController extends Notifier<SalahSettings> {
  static const _prefKey = 'salah_settings_json';

  @override
  SalahSettings build() {
    _load();
    return const SalahSettings();
  }

  Future<void> _load() async {
    final raw = await ref.read(appDatabaseProvider).getPreference(_prefKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        state = SalahSettings.fromJson(decoded);
      } catch (_) {}
    }
  }

  Future<void> _saveAndReschedule(SalahSettings next) async {
    state = next;
    await ref
        .read(appDatabaseProvider)
        .setPreference(_prefKey, jsonEncode(next.toJson()));
    await rescheduleNotifications();
  }

  Future<void> setLocation(SalahLocationOption option) async {
    await _saveAndReschedule(
      state.copyWith(
        locationKey: option.key,
        locationName: option.name,
        latitude: option.latitude,
        longitude: option.longitude,
      ),
    );
  }

  Future<void> setCustomLocation({
    required String name,
    required double latitude,
    required double longitude,
  }) async {
    await _saveAndReschedule(
      state.copyWith(
        locationKey: 'custom',
        locationName: name,
        latitude: latitude,
        longitude: longitude,
      ),
    );
  }

  Future<void> setCalculationMethod(String methodKey) async {
    await _saveAndReschedule(
      state.copyWith(calculationMethod: methodKey),
    );
  }

  Future<void> togglePrayerReminder(String prayerKey, bool enabled) async {
    final nextSet = Set<String>.from(state.enabledPrayers);
    if (enabled) {
      nextSet.add(prayerKey);
    } else {
      nextSet.remove(prayerKey);
    }
    await _saveAndReschedule(state.copyWith(enabledPrayers: nextSet));
  }

  Future<void> rescheduleNotifications({SalahOverview? overview}) async {
    try {
      final effectiveOverview = overview ??
          await ref.read(salahRepositoryProvider).fetchOverview();
      await ref.read(salahNotificationServiceProvider).rescheduleAll(
            settings: state,
            overview: effectiveOverview,
          );
    } catch (_) {
      // Offline without cached overview; skip silently
    }
  }
}

final salahSettingsControllerProvider =
    NotifierProvider<SalahSettingsController, SalahSettings>(
  SalahSettingsController.new,
);
