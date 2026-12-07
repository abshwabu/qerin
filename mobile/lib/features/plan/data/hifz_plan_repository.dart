import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/storage/app_database.dart';
import '../../auth/domain/user_model.dart';
import '../domain/hifz_plan_model.dart';

class HifzPlanRepository {
  HifzPlanRepository(this._dio, this._db);

  final Dio _dio;
  final AppDatabase _db;

  static const _cacheKey = 'cached_hifz_plan_json';

  Future<(UserModel, HifzPlanModel)> submitOnboarding({
    required String level,
    required bool hasTeacher,
    required String socialMode,
    required List<int> memorizedSurahIds,
    required int dailyMinutes,
    required int dailyLines,
    required String sessionTime,
    String? customSessionTime,
    required String revisionPreference,
    int? startingSurahId,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/onboarding',
      data: {
        'level': level,
        'has_teacher': hasTeacher,
        'social_mode': socialMode,
        'memorized_surah_ids': memorizedSurahIds,
        'daily_minutes': dailyMinutes,
        'daily_lines': dailyLines,
        'session_time': sessionTime,
        if (customSessionTime != null && customSessionTime.isNotEmpty)
          'custom_session_time': customSessionTime,
        'revision_preference': revisionPreference,
        if (startingSurahId != null) 'starting_surah_id': startingSurahId,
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
    String? sessionTime,
    String? customSessionTime,
    String? revisionPreference,
  }) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      '/hifz-plan',
      data: {
        if (dailyMinutes != null) 'daily_minutes': dailyMinutes,
        if (dailyLines != null) 'daily_lines': dailyLines,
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
  );
});
