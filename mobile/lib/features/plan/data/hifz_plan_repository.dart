import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/storage/app_database.dart';
import '../../../core/storage/quran_database.dart';
import '../../auth/domain/user_model.dart';
import '../domain/hifz_plan_model.dart';

class HifzPlanRepository {
  HifzPlanRepository(this._dio, this._db, this._quranDb);

  final Dio _dio;
  final AppDatabase _db;
  final QuranDatabase _quranDb;

  static const _cacheKey = 'cached_hifz_plan_json';

  static const List<int> _defaultPathwayNumbers = [
    112, 113, 114, 108, 103, 106, 109, 107, 105, 104, 102, 101,
    111, 110, 100, 99, 98, 97, 96, 95, 94, 93, 92, 91, 90, 89, 88, 87, 86,
    85, 84, 83, 82, 81, 80, 79, 78,
  ];

  Future<bool> _isOfflineGuest() async {
    return (await _db.getPreference('offline_mode')) == 'true';
  }

  List<int> _buildOfflinePathway(
    List<int> memorizedSurahIds,
    int? startingSurahId,
  ) {
    final ordered = <int>[];
    if (startingSurahId != null) {
      for (var n = startingSurahId; n <= 114; n++) {
        ordered.add(n);
      }
    }
    for (final n in _defaultPathwayNumbers) {
      if (!ordered.contains(n)) ordered.add(n);
    }
    final memSet = memorizedSurahIds.toSet();
    return ordered.where((id) => !memSet.contains(id)).toList();
  }

  Future<(UserModel, HifzPlanModel)> submitOnboarding({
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
    final effectiveRevisionOnly =
        isRevisionOnly || memorizedSurahIds.length >= 114;
    final effectiveDailyPages = effectiveRevisionOnly
        ? (dailyPages ?? 5).clamp(1, 60)
        : dailyPages;

    if (await _isOfflineGuest()) {
      final rawUser = await _db.getPreference('cached_user_json');
      final existingUser = (rawUser != null && rawUser.isNotEmpty)
          ? UserModel.fromJson(jsonDecode(rawUser) as Map<String, dynamic>)
          : const UserModel(
              id: 0,
              name: 'Offline Learner',
              email: '',
              preferredLanguage: 'en',
              dailyGoalMinutes: 15,
              isOfflineGuest: true,
            );
      final updatedUser = existingUser.copyWith(
        level: level,
        dailyGoalMinutes: dailyMinutes,
        onboardingCompletedAt: DateTime.now(),
        isOfflineGuest: true,
      );
      final pathway = effectiveRevisionOnly
          ? const <int>[]
          : _buildOfflinePathway(memorizedSurahIds, startingSurahId);
      final planJson = {
        'id': 0,
        'level': level,
        'has_teacher': false,
        'social_mode': 'independent',
        'daily_minutes': dailyMinutes,
        'daily_lines': dailyLines,
        'is_revision_only': effectiveRevisionOnly,
        'daily_pages': effectiveDailyPages,
        'session_time': sessionTime,
        'custom_session_time': customSessionTime,
        'revision_preference': revisionPreference,
        'starting_surah_id': effectiveRevisionOnly
            ? null
            : (startingSurahId ?? (pathway.isNotEmpty ? pathway.first : 112)),
        'pathway_surah_ids': pathway,
      };
      final plan = HifzPlanModel.fromJson(
        planJson,
        memorizedCount: memorizedSurahIds.length,
      );
      await _db.setPreference(
        _cacheKey,
        jsonEncode({
          'data': planJson,
          'memorized_count': memorizedSurahIds.length,
        }),
      );
      await _db.setPreference('cached_user_json', jsonEncode(updatedUser.toJson()));

      // Seed local revision schedules for any memorized surahs selected offline.
      if (!effectiveRevisionOnly && memorizedSurahIds.isNotEmpty) {
        final allSurahs = await _quranDb.getAllSurahs();
        final byId = {for (final s in allSurahs) s.id: s};
        final now = DateTime.now();
        final entries = <LocalRevisionSchedulesCompanion>[];
        var localId = 1;
        for (final surahId in memorizedSurahIds) {
          final surah = byId[surahId];
          if (surah == null) continue;
          entries.add(
            LocalRevisionSchedulesCompanion.insert(
              id: Value(localId++),
              surahId: surah.number,
              startAyah: 1,
              endAyah: surah.ayahCount,
              category: const Value('recent_revision'),
              dueDate: now,
              intervalDays: const Value(3),
              completionStatus: const Value('pending'),
            ),
          );
        }
        if (entries.isNotEmpty) {
          await _db.replaceLocalRevisionSchedules(entries);
        }
      }
      return (updatedUser, plan);
    }

    final response = await _dio.post<Map<String, dynamic>>(
      '/onboarding',
      data: {
        'level': level,
        'has_teacher': hasTeacher,
        'social_mode': socialMode,
        'memorized_surah_ids': memorizedSurahIds,
        'daily_minutes': dailyMinutes,
        'daily_lines': dailyLines,
        'is_revision_only': effectiveRevisionOnly,
        if (effectiveDailyPages != null) 'daily_pages': effectiveDailyPages,
        'session_time': sessionTime,
        if (customSessionTime != null && customSessionTime.isNotEmpty)
          'custom_session_time': customSessionTime,
        'revision_preference': revisionPreference,
        if (!effectiveRevisionOnly && startingSurahId != null)
          'starting_surah_id': startingSurahId,
      },
    );

    final body = response.data!;
    final user = UserModel.fromJson(body['user'] as Map<String, dynamic>);
    final memorizedCount = (body['memorized_count'] as num?)?.toInt() ?? 0;
    final plan = HifzPlanModel.fromJson(
      body['plan'] as Map<String, dynamic>,
      memorizedCount: memorizedCount,
    );
    await _db.setPreference(
      _cacheKey,
      jsonEncode({
        'data': body['plan'],
        'memorized_count': memorizedCount,
      }),
    );
    return (user, plan);
  }

  Future<HifzPlanModel?> fetchActivePlan() async {
    if (await _isOfflineGuest()) {
      final cachedRaw = await _db.getPreference(_cacheKey);
      if (cachedRaw != null && cachedRaw.isNotEmpty) {
        final body = jsonDecode(cachedRaw) as Map<String, dynamic>;
        return HifzPlanModel.fromJson(
          body['data'] as Map<String, dynamic>,
          memorizedCount: (body['memorized_count'] as num?)?.toInt() ?? 0,
        );
      }
      return null;
    }

    try {
      final response = await _dio.get<Map<String, dynamic>>('/hifz-plan');
      final body = response.data!;
      final memorizedCount = (body['memorized_count'] as num?)?.toInt() ?? 0;
      await _db.setPreference(
        _cacheKey,
        jsonEncode({
          'data': body['data'],
          'memorized_count': memorizedCount,
        }),
      );
      return HifzPlanModel.fromJson(
        body['data'] as Map<String, dynamic>,
        memorizedCount: memorizedCount,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      final cachedRaw = await _db.getPreference(_cacheKey);
      if (cachedRaw != null && cachedRaw.isNotEmpty) {
        final body = jsonDecode(cachedRaw) as Map<String, dynamic>;
        return HifzPlanModel.fromJson(
          body['data'] as Map<String, dynamic>,
          memorizedCount: (body['memorized_count'] as num?)?.toInt() ?? 0,
        );
      }
      rethrow;
    }
  }

  Future<HifzPlanModel> updateCommitment({
    int? dailyMinutes,
    int? dailyLines,
    int? dailyPages,
    String? sessionTime,
    String? customSessionTime,
    String? revisionPreference,
  }) async {
    if (await _isOfflineGuest()) {
      final cachedRaw = await _db.getPreference(_cacheKey);
      final decoded = (cachedRaw != null && cachedRaw.isNotEmpty)
          ? jsonDecode(cachedRaw) as Map<String, dynamic>
          : <String, dynamic>{};
      final data = Map<String, dynamic>.from(
        (decoded['data'] as Map<String, dynamic>?) ??
            {
              'id': 0,
              'level': 'beginner',
              'has_teacher': false,
              'social_mode': 'independent',
              'daily_minutes': 15,
              'daily_lines': 3,
              'is_revision_only': false,
              'daily_pages': null,
              'session_time': 'fajr',
              'revision_preference': 'balanced',
              'pathway_surah_ids': _defaultPathwayNumbers,
            },
      );
      if (dailyMinutes != null) data['daily_minutes'] = dailyMinutes;
      if (dailyLines != null) data['daily_lines'] = dailyLines;
      if (dailyPages != null) data['daily_pages'] = dailyPages;
      if (sessionTime != null) data['session_time'] = sessionTime;
      if (customSessionTime != null) {
        data['custom_session_time'] = customSessionTime;
      }
      if (revisionPreference != null) {
        data['revision_preference'] = revisionPreference;
      }
      final memorizedCount = (decoded['memorized_count'] as num?)?.toInt() ?? 0;
      await _db.setPreference(
        _cacheKey,
        jsonEncode({'data': data, 'memorized_count': memorizedCount}),
      );
      return HifzPlanModel.fromJson(data, memorizedCount: memorizedCount);
    }

    final response = await _dio.patch<Map<String, dynamic>>(
      '/hifz-plan',
      data: {
        if (dailyMinutes != null) 'daily_minutes': dailyMinutes,
        if (dailyLines != null) 'daily_lines': dailyLines,
        if (dailyPages != null) 'daily_pages': dailyPages,
        if (sessionTime != null) 'session_time': sessionTime,
        if (customSessionTime != null) 'custom_session_time': customSessionTime,
        if (revisionPreference != null)
          'revision_preference': revisionPreference,
      },
    );

    final body = response.data!;
    final memorizedCount = (body['memorized_count'] as num?)?.toInt() ?? 0;
    await _db.setPreference(
      _cacheKey,
      jsonEncode({
        'data': body['data'],
        'memorized_count': memorizedCount,
      }),
    );
    return HifzPlanModel.fromJson(
      body['data'] as Map<String, dynamic>,
      memorizedCount: memorizedCount,
    );
  }
}

final hifzPlanRepositoryProvider = Provider<HifzPlanRepository>((ref) {
  return HifzPlanRepository(
    ref.watch(dioProvider),
    ref.watch(appDatabaseProvider),
    ref.watch(quranDatabaseProvider),
  );
});
