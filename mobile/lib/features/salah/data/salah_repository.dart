import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/storage/app_database.dart';

class SalahSuggestion {
  const SalahSuggestion({
    required this.surahId,
    required this.surahName,
    required this.surahNameArabic,
    required this.startAyah,
    required this.endAyah,
    required this.suggestionLabel,
  });

  final int surahId;
  final String surahName;
  final String surahNameArabic;
  final int startAyah;
  final int endAyah;
  final String suggestionLabel;

  factory SalahSuggestion.fromJson(Map<String, dynamic> json) {
    return SalahSuggestion(
      surahId: (json['surah_id'] as num).toInt(),
      surahName: (json['surah_name'] as String?) ?? '',
      surahNameArabic: (json['surah_name_arabic'] as String?) ?? '',
      startAyah: (json['start_ayah'] as num).toInt(),
      endAyah: (json['end_ayah'] as num).toInt(),
      suggestionLabel: (json['suggestion_label'] as String?) ?? '',
    );
  }
}

class SalahEntry {
  const SalahEntry({
    required this.id,
    required this.prayer,
    required this.type,
    required this.surahId,
    required this.startAyah,
    required this.endAyah,
    this.surahName,
    this.surahNameArabic,
  });

  final int id;
  final String prayer;
  final String type;
  final int surahId;
  final int startAyah;
  final int endAyah;
  final String? surahName;
  final String? surahNameArabic;

  factory SalahEntry.fromJson(Map<String, dynamic> json) {
    final surah = json['surah'] as Map<String, dynamic>?;
    return SalahEntry(
      id: (json['id'] as num).toInt(),
      prayer: json['prayer'] as String,
      type: json['type'] as String,
      surahId: (json['surah_id'] as num).toInt(),
      startAyah: (json['start_ayah'] as num).toInt(),
      endAyah: (json['end_ayah'] as num).toInt(),
      surahName: surah?['name_transliteration'] as String?,
      surahNameArabic: surah?['name_arabic'] as String?,
    );
  }
}

class SalahOverview {
  const SalahOverview({
    required this.note,
    required this.suggestions,
    required this.plannedByPrayer,
  });

  final String note;
  final Map<String, SalahSuggestion> suggestions;
  final Map<String, SalahEntry> plannedByPrayer;
}

class SalahRepository {
  SalahRepository(this._dio, this._db);

  final Dio _dio;
  final AppDatabase _db;

  static const _cacheKey = 'cached_salah_overview_json';

  Future<SalahOverview> fetchOverview() async {
    try {
      final resp = await _dio.get<Map<String, dynamic>>('/salah-revisions');
      final body = resp.data!;
      await _db.setPreference(_cacheKey, jsonEncode(body));
      return _parseOverview(body);
    } on DioException {
      final cachedRaw = await _db.getPreference(_cacheKey);
      if (cachedRaw != null && cachedRaw.isNotEmpty) {
        return _parseOverview(jsonDecode(cachedRaw) as Map<String, dynamic>);
      }
      rethrow;
    }
  }

  SalahOverview _parseOverview(Map<String, dynamic> body) {
    final rawSug = body['suggestions'] as Map<String, dynamic>? ?? {};
    final suggestions = <String, SalahSuggestion>{};
    rawSug.forEach((prayer, val) {
      if (val is Map<String, dynamic>) {
        suggestions[prayer] = SalahSuggestion.fromJson(val);
      }
    });

    final plannedList = (body['planned'] as List<dynamic>? ?? [])
        .map((e) => SalahEntry.fromJson(e as Map<String, dynamic>))
        .toList();
    final plannedByPrayer = {for (final p in plannedList) p.prayer: p};

    return SalahOverview(
      note: (body['note'] as String?) ??
          'Optional personal suggestions — not requirements. Never shared.',
      suggestions: suggestions,
      plannedByPrayer: plannedByPrayer,
    );
  }

  Future<void> savePlan({
    required String prayer,
    required int surahId,
    required int startAyah,
    required int endAyah,
  }) async {
    await _dio.post<void>(
      '/salah-revisions/plan',
      data: {
        'prayer': prayer,
        'surah_id': surahId,
        'start_ayah': startAyah,
        'end_ayah': endAyah,
      },
    );
  }

  Future<void> logVoluntary({
    required String prayer,
    required String type,
    required int surahId,
    required int startAyah,
    required int endAyah,
  }) async {
    await _dio.post<void>(
      '/salah-revisions/log',
      data: {
        'prayer': prayer,
        'type': type,
        'surah_id': surahId,
        'start_ayah': startAyah,
        'end_ayah': endAyah,
      },
    );
  }
}

final salahRepositoryProvider = Provider<SalahRepository>((ref) {
  return SalahRepository(
    ref.watch(dioProvider),
    ref.watch(appDatabaseProvider),
  );
});
