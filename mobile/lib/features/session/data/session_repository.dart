import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/storage/app_database.dart';
import '../../../core/storage/quran_database.dart';

class ActiveSessionData {
  const ActiveSessionData({
    required this.clientSessionId,
    required this.surah,
    this.portionId,
    required this.startAyah,
    required this.endAyah,
    this.lineReference,
    required this.currentStep,
    required this.checklist,
    required this.ayahs,
    this.mushafSegments = const [],
    required this.isResumed,
  });

  final String clientSessionId;
  final QuranSurahRow surah;
  final int? portionId;
  final int startAyah;
  final int endAyah;
  final String? lineReference;
  final int currentStep;
  final Map<int, bool> checklist;
  final List<QuranAyahRow> ayahs;
  final List<MushafLineSegmentRow> mushafSegments;
  final bool isResumed;
}

class SessionRepository {
  SessionRepository({
    required Dio dio,
    required AppDatabase appDb,
    required QuranDatabase quranDb,
  })  : _dio = dio,
        _appDb = appDb,
        _quranDb = quranDb;

  final Dio _dio;
  final AppDatabase _appDb;
  final QuranDatabase _quranDb;

  Future<void> syncPendingSessions() async {
    final pending = await _appDb.getUnsyncedCompletedSessions();
    for (final s in pending) {
      try {
        await _dio.post<void>(
          '/sessions/complete',
          data: {
            'client_session_id': s.clientSessionId,
            'surah_id': s.surahId,
            'portion_id': s.portionId,
            'start_ayah': s.startAyah,
            'end_ayah': s.endAyah,
            'line_reference': s.lineReference,
            'checklist_state': jsonDecode(s.checklistJson),
            'confirmed_attempted': s.confirmedAttempted,
            'confirmed_self_tested': s.confirmedSelfTested,
            'recall_quality': s.recallQuality,
            'completed_at': s.completedAt?.toIso8601String(),
          },
        );
        await _appDb.markSessionSynced(s.clientSessionId);
      } on DioException {
        // Offline or unreachable; will retry on next sync.
        break;
      }
    }
  }

  Future<ActiveSessionData?> loadOrCreateTodaySession({
    int? fallbackSurahId,
  }) async {
    await syncPendingSessions();

    final local = await _appDb.getActiveLocalSession();

    // Try fetching today's authoritative target from API first so stale local
    // sessions (e.g. from an earlier offline fallback) never override today's plan.
    int? apiSurahNumber;
    int? apiPortionId;
    int? apiStartAyah;
    int? apiEndAyah;
    String? apiLineRef;
    var reachedBackend = false;

    try {
      final tzOffset = DateTime.now().timeZoneOffset.inMinutes;
      final resp = await _dio.get<Map<String, dynamic>>(
        '/sessions/today',
        queryParameters: {
          'date': _todayDateKey(),
          'tz_offset_minutes': tzOffset,
        },
      );
      reachedBackend = true;
      final body = resp.data!;
      if (body['completed_today'] == true ||
          body['mode'] == 'completed_today') {
        if (local != null) {
          await _appDb.abandonActiveLocalSession(local.clientSessionId);
        }
        return null;
      }
      final surahJson = body['surah'] as Map<String, dynamic>?;
      if (surahJson != null) {
        apiSurahNumber = (surahJson['number'] as num).toInt();
        apiPortionId = (body['portion_id'] as num?)?.toInt();
        apiStartAyah = (body['start_ayah'] as num?)?.toInt() ?? 1;
        apiEndAyah = (body['end_ayah'] as num?)?.toInt() ?? 1;
        apiLineRef = body['line_reference'] as String?;
        await _appDb.setPreference(
          'cached_today_target_json',
          jsonEncode({
            'surah_number': apiSurahNumber,
            'portion_id': apiPortionId,
            'start_ayah': apiStartAyah,
            'end_ayah': apiEndAyah,
            'line_reference': apiLineRef,
          }),
        );
      }
    } on DioException {
      // Offline or unreachable — fall back to local session, cached target, or pathway.
    }

    // Resume local in-progress session only if offline OR it matches today's backend target.
    if (local != null) {
      final matchesBackend = !reachedBackend ||
          (apiSurahNumber != null &&
              local.surahId == apiSurahNumber &&
              local.startAyah == apiStartAyah &&
              local.endAyah == apiEndAyah &&
              (apiLineRef == null || local.lineReference == apiLineRef));
      if (matchesBackend) {
        final surah = await _quranDb.getSurahByNumber(local.surahId);
        if (surah != null) {
          final ayahs = await _quranDb.getAyahsForSurah(
            surah.id,
            startAyah: local.startAyah,
            endAyah: local.endAyah,
          );
          final mushafSegments = await _quranDb.getCommitmentMushafSegments(
            surahNumber: surah.number,
            ayahs: ayahs,
            lineReference: local.lineReference,
          );
          final resolvedLineRef =
              _resolveLineReference(local.lineReference, mushafSegments);
          final decoded =
              (jsonDecode(local.checklistJson) as Map<String, dynamic>)
                  .map((k, v) => MapEntry(int.parse(k), v == true));
          return ActiveSessionData(
            clientSessionId: local.clientSessionId,
            surah: surah,
            portionId: local.portionId,
            startAyah: local.startAyah,
            endAyah: local.endAyah,
            lineReference: resolvedLineRef,
            currentStep: local.currentStep,
            checklist: decoded,
            ayahs: ayahs,
            mushafSegments: mushafSegments,
            isResumed: true,
          );
        }
      } else {
        await _appDb.abandonActiveLocalSession(local.clientSessionId);
      }
    }

    int surahId = apiSurahNumber ?? fallbackSurahId ?? 112;
    int? portionId = apiPortionId;
    int startAyah = apiStartAyah ?? 1;
    int endAyah = apiEndAyah ?? 4;
    String? lineRef = apiLineRef;

    if (apiSurahNumber == null) {
      final cachedTarget =
          await _appDb.getPreference('cached_today_target_json');
      if (cachedTarget != null && cachedTarget.isNotEmpty) {
        final decoded = jsonDecode(cachedTarget) as Map<String, dynamic>;
        surahId = (decoded['surah_number'] as num?)?.toInt() ?? surahId;
        portionId = (decoded['portion_id'] as num?)?.toInt();
        startAyah = (decoded['start_ayah'] as num?)?.toInt() ?? 1;
        endAyah = (decoded['end_ayah'] as num?)?.toInt() ?? 1;
        lineRef = decoded['line_reference'] as String?;
      } else {
        final targetSurah = fallbackSurahId ?? 112;
        final portion =
            await _quranDb.suggestNextPortion(surahId: targetSurah) ??
                await _quranDb.suggestNextPortion(surahId: 112);
        if (portion != null) {
          surahId = portion.surahId;
          portionId = portion.id;
          startAyah = portion.startAyah;
          endAyah = portion.endAyah;
          lineRef = portion.lineReference;
        }
      }
    }

    final surah = await _quranDb.getSurahByNumber(surahId);
    if (surah == null) return null;

    final ayahs = await _quranDb.getAyahsForSurah(
      surah.id,
      startAyah: startAyah,
      endAyah: endAyah,
    );
    final mushafSegments = await _quranDb.getCommitmentMushafSegments(
      surahNumber: surah.number,
      ayahs: ayahs,
      lineReference: lineRef,
    );
    final resolvedLineRef = _resolveLineReference(lineRef, mushafSegments);

    final clientSessionId =
        'sess_${DateTime.now().millisecondsSinceEpoch}_${surah.number}';

    await _appDb.upsertLocalSession(
      LocalMemorizationSessionsCompanion.insert(
        clientSessionId: clientSessionId,
        surahId: surah.id,
        portionId: Value(portionId),
        startAyah: startAyah,
        endAyah: endAyah,
        lineReference: Value(resolvedLineRef),
        currentStep: const Value(1),
        status: const Value('in_progress'),
      ),
    );

    return ActiveSessionData(
      clientSessionId: clientSessionId,
      surah: surah,
      portionId: portionId,
      startAyah: startAyah,
      endAyah: endAyah,
      lineReference: resolvedLineRef,
      currentStep: 1,
      checklist: const {},
      ayahs: ayahs,
      mushafSegments: mushafSegments,
      isResumed: false,
    );
  }

  Future<void> saveStepProgress({
    required ActiveSessionData data,
    required int currentStep,
    required Map<int, bool> checklist,
  }) async {
    final encodedChecklist = jsonEncode(
      checklist.map((k, v) => MapEntry(k.toString(), v)),
    );
    await _appDb.upsertLocalSession(
      LocalMemorizationSessionsCompanion.insert(
        clientSessionId: data.clientSessionId,
        surahId: data.surah.id,
        portionId: Value(data.portionId),
        startAyah: data.startAyah,
        endAyah: data.endAyah,
        lineReference: Value(data.lineReference),
        currentStep: Value(currentStep),
        checklistJson: Value(encodedChecklist),
        status: const Value('in_progress'),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> completeSession({
    required ActiveSessionData data,
    required Map<int, bool> checklist,
    required bool confirmedAttempted,
    required bool confirmedSelfTested,
    required String recallQuality,
  }) async {
    if (!confirmedAttempted || !confirmedSelfTested) {
      throw StateError(
        'Completion requires confirming memorization attempt and self-testing.',
      );
    }

    final now = DateTime.now();
    final encodedChecklist = jsonEncode(
      checklist.map((k, v) => MapEntry(k.toString(), v)),
    );

    await _appDb.upsertLocalSession(
      LocalMemorizationSessionsCompanion.insert(
        clientSessionId: data.clientSessionId,
        surahId: data.surah.id,
        portionId: Value(data.portionId),
        startAyah: data.startAyah,
        endAyah: data.endAyah,
        lineReference: Value(data.lineReference),
        currentStep: const Value(8),
        checklistJson: Value(encodedChecklist),
        confirmedAttempted: Value(confirmedAttempted),
        confirmedSelfTested: Value(confirmedSelfTested),
        recallQuality: Value(recallQuality),
        status: const Value('completed'),
        completedAt: Value(now),
        updatedAt: Value(now),
      ),
    );

    if (recallQuality != 'not_memorized') {
      await _appDb.setPreference('completed_commitment_date', _todayDateKey());
      await _appDb.setPreference('cached_today_target_json', '');
    }

    await syncPendingSessions();
  }

  String? _resolveLineReference(
    String? existing,
    List<MushafLineSegmentRow> segments,
  ) {
    if (existing != null && existing.trim().isNotEmpty) {
      return existing;
    }
    final textSegs = segments.where((s) => s.lineType == 'text').toList();
    if (textSegs.isEmpty) return existing;
    final page = textSegs.first.pageNumber;
    final samePage = textSegs.where((s) => s.pageNumber == page);
    final minLine =
        samePage.map((s) => s.lineNumber).reduce((a, b) => a < b ? a : b);
    final maxLine =
        samePage.map((s) => s.lineNumber).reduce((a, b) => a > b ? a : b);
    return MushafLineRange(
      pageNumber: page,
      startLine: minLine,
      endLine: maxLine,
    ).toCanonicalReference();
  }

  String _todayDateKey() {
    final now = DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<bool> isTodayCommitmentCompleted() async {
    final todayKey = _todayDateKey();
    if (await _appDb.hasCompletedSessionToday()) {
      return true;
    }
    final cachedDate = await _appDb.getPreference('completed_commitment_date');
    if (cachedDate == todayKey) {
      return true;
    }
    try {
      final tzOffset = DateTime.now().timeZoneOffset.inMinutes;
      final resp = await _dio.get<Map<String, dynamic>>(
        '/sessions/today',
        queryParameters: {
          'date': _todayDateKey(),
          'tz_offset_minutes': tzOffset,
        },
      );
      final body = resp.data;
      if (body != null &&
          (body['completed_today'] == true ||
              body['mode'] == 'completed_today')) {
        await _appDb.setPreference('completed_commitment_date', todayKey);
        return true;
      }
    } catch (_) {
      // Offline or unauthenticated
    }
    return false;
  }
}

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  return SessionRepository(
    dio: ref.watch(dioProvider),
    appDb: ref.watch(appDatabaseProvider),
    quranDb: ref.watch(quranDatabaseProvider),
  );
});

final todayCommitmentCompletedProvider = FutureProvider<bool>((ref) {
  return ref.watch(sessionRepositoryProvider).isTodayCommitmentCompleted();
});
