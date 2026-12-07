import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/storage/app_database.dart';

class JourneyTotals {
  const JourneyTotals({
    required this.memorizedSurahs,
    required this.memorizedAyahs,
    required this.memorizedLines,
    required this.totalSessions,
    required this.totalRevisions,
  });

  final int memorizedSurahs;
  final int memorizedAyahs;
  final int memorizedLines;
  final int totalSessions;
  final int totalRevisions;

  factory JourneyTotals.fromJson(Map<String, dynamic> json) {
    return JourneyTotals(
      memorizedSurahs: (json['memorized_surahs'] as num?)?.toInt() ?? 0,
      memorizedAyahs: (json['memorized_ayahs'] as num?)?.toInt() ?? 0,
      memorizedLines: (json['memorized_lines'] as num?)?.toInt() ?? 0,
      totalSessions: (json['total_sessions'] as num?)?.toInt() ?? 0,
      totalRevisions: (json['total_revisions'] as num?)?.toInt() ?? 0,
    );
  }
}

class SurahMapCell {
  const SurahMapCell({
    required this.surahId,
    required this.number,
    required this.nameTransliteration,
    required this.nameArabic,
    required this.ayahCount,
    required this.memorizedAyahs,
    required this.status,
  });

  final int surahId;
  final int number;
  final String nameTransliteration;
  final String nameArabic;
  final int ayahCount;
  final int memorizedAyahs;
  final String status;

  factory SurahMapCell.fromJson(Map<String, dynamic> json) {
    return SurahMapCell(
      surahId: (json['surah_id'] as num).toInt(),
      number: (json['number'] as num).toInt(),
      nameTransliteration: json['name_transliteration'] as String,
      nameArabic: json['name_arabic'] as String,
      ayahCount: (json['ayah_count'] as num).toInt(),
      memorizedAyahs: (json['memorized_ayahs'] as num).toInt(),
      status: (json['status'] as String?) ?? 'none',
    );
  }
}

class MilestoneItem {
  const MilestoneItem({
    required this.key,
    required this.category,
    required this.title,
    required this.description,
    required this.unlockedAt,
  });

  final String key;
  final String category;
  final String title;
  final String description;
  final DateTime unlockedAt;

  factory MilestoneItem.fromJson(Map<String, dynamic> json) {
    return MilestoneItem(
      key: json['key'] as String,
      category: json['category'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      unlockedAt: DateTime.parse(json['unlocked_at'] as String),
    );
  }
}

class RecoveryStatus {
  const RecoveryStatus({
    required this.needsRecovery,
    required this.missedDays,
    this.message,
    required this.onRest,
    this.restEndsAt,
  });

  final bool needsRecovery;
  final int missedDays;
  final String? message;
  final bool onRest;
  final String? restEndsAt;

  factory RecoveryStatus.fromJson(Map<String, dynamic> json) {
    return RecoveryStatus(
      needsRecovery: (json['needs_recovery'] as bool?) ?? false,
      missedDays: (json['missed_days'] as num?)?.toInt() ?? 0,
      message: json['message'] as String?,
      onRest: (json['on_rest'] as bool?) ?? false,
      restEndsAt: json['rest_ends_at'] as String?,
    );
  }
}

class JourneyData {
  const JourneyData({
    required this.totals,
    required this.surahMap,
    required this.milestones,
    required this.consistencyDates,
    required this.recovery,
  });

  final JourneyTotals totals;
  final List<SurahMapCell> surahMap;
  final List<MilestoneItem> milestones;
  final List<String> consistencyDates;
  final RecoveryStatus recovery;
}

class JourneyRepository {
  JourneyRepository(this._dio, this._db);

  final Dio _dio;
  final AppDatabase _db;

  static const _cacheKey = 'cached_journey_json';

  Future<JourneyData> fetchJourney() async {
    try {
      final resp = await _dio.get<Map<String, dynamic>>('/journey');
      final body = resp.data!;
      await _db.setPreference(_cacheKey, jsonEncode(body));
      return _parseJourney(body);
    } on DioException {
      final cachedRaw = await _db.getPreference(_cacheKey);
      if (cachedRaw != null && cachedRaw.isNotEmpty) {
        return _parseJourney(jsonDecode(cachedRaw) as Map<String, dynamic>);
      }
      rethrow;
    }
  }

  JourneyData _parseJourney(Map<String, dynamic> body) {
    return JourneyData(
      totals: JourneyTotals.fromJson(body['totals'] as Map<String, dynamic>),
      surahMap: (body['surah_map'] as List<dynamic>)
          .map((e) => SurahMapCell.fromJson(e as Map<String, dynamic>))
          .toList(),
      milestones: (body['milestones'] as List<dynamic>)
          .map((e) => MilestoneItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      consistencyDates: (body['consistency_history'] as List<dynamic>)
          .map((e) => e.toString())
          .toList(),
      recovery:
          RecoveryStatus.fromJson(body['recovery'] as Map<String, dynamic>),
    );
  }

  Future<RecoveryStatus> fetchRecoveryStatus() async {
    final resp = await _dio.get<Map<String, dynamic>>('/recovery/status');
    return RecoveryStatus.fromJson(
      resp.data!['data'] as Map<String, dynamic>,
    );
  }

  Future<RecoveryStatus> startRestPeriod({
    required int days,
    String? reason,
  }) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/recovery/rest',
      data: {
        'days': days,
        if (reason != null && reason.isNotEmpty) 'reason': reason,
      },
    );
    return RecoveryStatus.fromJson(
      resp.data!['status'] as Map<String, dynamic>,
    );
  }

  Future<RecoveryStatus> resumeFromRest() async {
    final resp = await _dio.post<Map<String, dynamic>>('/recovery/resume');
    return RecoveryStatus.fromJson(
      resp.data!['status'] as Map<String, dynamic>,
    );
  }
}

final journeyRepositoryProvider = Provider<JourneyRepository>((ref) {
  return JourneyRepository(
    ref.watch(dioProvider),
    ref.watch(appDatabaseProvider),
  );
});
