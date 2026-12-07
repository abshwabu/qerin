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
  static const _pendingKey = 'pending_salah_actions_json';

  Future<void> _flushPendingActions() async {
    final raw = await _db.getPreference(_pendingKey);
    if (raw == null || raw.isEmpty) return;
    final list = (jsonDecode(raw) as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .toList();
    if (list.isEmpty) return;

    final remaining = <Map<String, dynamic>>[];
    for (var i = 0; i < list.length; i++) {
      final item = list[i];
      try {
        await _dio.post<void>(
          item['endpoint'] as String,
          data: item['data'] as Map<String, dynamic>,
        );
      } on DioException {
        remaining.addAll(list.sublist(i));
        break;
      }
    }
    await _db.setPreference(
      _pendingKey,
      remaining.isEmpty ? '' : jsonEncode(remaining),
    );
  }

  Future<void> _enqueuePendingAction(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final raw = await _db.getPreference(_pendingKey);
    final list = (raw != null && raw.isNotEmpty)
        ? (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>().toList()
        : <Map<String, dynamic>>[];
    list.add({'endpoint': endpoint, 'data': data});
    await _db.setPreference(_pendingKey, jsonEncode(list));
  }

  Future<SalahOverview> fetchOverview() async {
    try {
      await _flushPendingActions();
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
    String? surahName,
    String? surahNameArabic,
  }) async {
    final payload = {
      'prayer': prayer,
      'surah_id': surahId,
      'start_ayah': startAyah,
      'end_ayah': endAyah,
    };
    await _updateCachedPlan(
      prayer: prayer,
      surahId: surahId,
      startAyah: startAyah,
      endAyah: endAyah,
      surahName: surahName,
      surahNameArabic: surahNameArabic,
    );
    try {
      await _dio.post<void>('/salah-revisions/plan', data: payload);
    } on DioException {
      await _enqueuePendingAction('/salah-revisions/plan', payload);
    }
  }

  Future<void> _updateCachedPlan({
    required String prayer,
    required int surahId,
    required int startAyah,
    required int endAyah,
    String? surahName,
    String? surahNameArabic,
  }) async {
    final cachedRaw = await _db.getPreference(_cacheKey);
    final body = (cachedRaw != null && cachedRaw.isNotEmpty)
        ? Map<String, dynamic>.from(
            jsonDecode(cachedRaw) as Map<String, dynamic>,
          )
        : <String, dynamic>{
            'suggestions': <String, dynamic>{},
            'planned': <dynamic>[],
          };

    final planned = (body['planned'] as List<dynamic>? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map<String, dynamic>))
        .where((e) => e['prayer'] != prayer)
        .toList();

    planned.add({
      'id': DateTime.now().millisecondsSinceEpoch,
      'prayer': prayer,
      'type': 'planned',
      'surah_id': surahId,
      'start_ayah': startAyah,
      'end_ayah': endAyah,
      'surah': {
        'name_transliteration': surahName,
        'name_arabic': surahNameArabic,
      },
    });
    body['planned'] = planned;
    await _db.setPreference(_cacheKey, jsonEncode(body));
  }

  Future<void> logVoluntary({
    required String prayer,
    required String type,
    required int surahId,
    required int startAyah,
    required int endAyah,
  }) async {
    final payload = {
      'prayer': prayer,
      'type': type,
      'surah_id': surahId,
      'start_ayah': startAyah,
      'end_ayah': endAyah,
    };
    try {
      await _dio.post<void>('/salah-revisions/log', data: payload);
    } on DioException {
      await _enqueuePendingAction('/salah-revisions/log', payload);
    }
  }
}

final salahRepositoryProvider = Provider<SalahRepository>((ref) {
  return SalahRepository(
    ref.watch(dioProvider),
    ref.watch(appDatabaseProvider),
  );
});
