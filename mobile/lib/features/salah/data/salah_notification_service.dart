import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../../core/storage/app_database.dart';
import '../../../core/storage/quran_database.dart';
import '../domain/salah_settings.dart';
import 'salah_repository.dart';

class SalahNotificationService {
  SalahNotificationService({
    required AppDatabase appDb,
    required QuranDatabase quranDb,
  })  : _appDb = appDb,
        _quranDb = quranDb;

  final AppDatabase _appDb;
  final QuranDatabase _quranDb;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  static const _channelId = 'salah_revision_reminders';
  static const _channelName = 'Salah Revision Reminders';
  static const _channelDesc =
      'Gentle reminders of what to revise during your selected prayers.';
  static const List<String> _prayerOrder = [
    'fajr',
    'dhuhr',
    'asr',
    'maghrib',
    'isha',
  ];
  static const Map<String, String> _prayerNames = {
    'fajr': 'Fajr',
    'dhuhr': 'Dhuhr',
    'asr': 'Asr',
    'maghrib': 'Maghrib',
    'isha': 'Isha',
  };

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      tz_data.initializeTimeZones();
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const settings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
        macOS: darwinInit,
      );
      await _plugin.initialize(settings);
      _initialized = true;
    } catch (e) {
      debugPrint('SalahNotificationService.initialize skipped: $e');
    }
  }

  /// Requests notification permission on first app launch.
  Future<void> requestPermissionOnFirstLaunch() async {
    await initialize();
    final alreadyAsked =
        await _appDb.getPreference('notification_permission_requested');
    if (alreadyAsked == 'true') return;
    await _appDb.setPreference('notification_permission_requested', 'true');
    await requestPermissionNow();
  }

  Future<bool> requestPermissionNow() async {
    await initialize();
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final androidGranted = await android?.requestNotificationsPermission();
      await android?.requestExactAlarmsPermission();

      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      final iosGranted = await ios?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );

      return (androidGranted ?? iosGranted) ?? true;
    } catch (e) {
      debugPrint('SalahNotificationService.requestPermissionNow skipped: $e');
      return false;
    }
  }

  /// Cancels old Salah notifications and schedules the next 7 days of reminders
  /// for every enabled prayer using the user's location and calculation method.
  Future<void> rescheduleAll({
    required SalahSettings settings,
    required SalahOverview overview,
  }) async {
    await initialize();
    if (!_initialized) return;

    // Cancel existing Salah reminder slots (7 days * 5 prayers = 35 IDs: 1000..1034).
    for (var id = 1000; id < 1035; id++) {
      try {
        await _plugin.cancel(id);
      } catch (_) {}
    }

    if (settings.enabledPrayers.isEmpty) return;

    final allSurahs = await _quranDb.getAllSurahs();
    final surahsByNumber = {for (final s in allSurahs) s.number: s};

    final now = DateTime.now();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    for (var dayOffset = 0; dayOffset < 7; dayOffset++) {
      final targetDate = DateTime(now.year, now.month, now.day + dayOffset);
      final times = settings.prayerTimesForDate(targetDate);

      for (var pIdx = 0; pIdx < _prayerOrder.length; pIdx++) {
        final prayerKey = _prayerOrder[pIdx];
        if (!settings.enabledPrayers.contains(prayerKey)) continue;

        final scheduledLocal = times[prayerKey];
        if (scheduledLocal == null || !scheduledLocal.isAfter(now)) continue;

        final planned = overview.plannedByPrayer[prayerKey];
        final suggestion = overview.suggestions[prayerKey];
        final surahId = planned?.surahId ?? suggestion?.surahId;
        final startAyah = planned?.startAyah ?? suggestion?.startAyah ?? 1;
        final endAyah = planned?.endAyah ?? suggestion?.endAyah ?? 1;
        final surahRow = surahId != null ? surahsByNumber[surahId] : null;
        final surahName = planned?.surahName ??
            suggestion?.surahName ??
            surahRow?.nameTransliteration;

        final prayerLabel = _prayerNames[prayerKey] ?? prayerKey;
        final body = surahName != null
            ? buildSalahReminderMessage(
                prayerLabel: prayerLabel,
                surahName: surahName,
                startAyah: startAyah,
                endAyah: endAyah,
                totalSurahAyahs: surahRow?.ayahCount,
              )
            : 'Remember to revise your memorized Quran on your $prayerLabel prayer.';

        final notificationId = 1000 + (dayOffset * 5) + pIdx;
        final tzScheduled = tz.TZDateTime.from(scheduledLocal.toUtc(), tz.UTC);

        try {
          await _plugin.zonedSchedule(
            notificationId,
            '$prayerLabel Prayer Revision',
            body,
            tzScheduled,
            details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
          );
        } catch (e) {
          debugPrint('Failed to schedule $prayerKey notification: $e');
        }
      }
    }
  }
}

final salahNotificationServiceProvider =
    Provider<SalahNotificationService>((ref) {
  return SalahNotificationService(
    appDb: ref.watch(appDatabaseProvider),
    quranDb: ref.watch(quranDatabaseProvider),
  );
});
