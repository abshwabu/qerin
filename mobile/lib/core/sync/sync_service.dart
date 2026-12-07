import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/dio_client.dart';
import '../storage/app_database.dart';

class SyncService {
  SyncService({
    required Dio dio,
    required AppDatabase appDb,
  })  : _dio = dio,
        _appDb = appDb;

  final Dio _dio;
  final AppDatabase _appDb;

  Future<bool> flushPending() async {
    final pendingSessions = await _appDb.getUnsyncedCompletedSessions();
    final pendingRevLogs = await (_appDb.select(_appDb.localRevisionLogs)
          ..where((t) => t.syncedAt.isNull()))
        .get();

    if (pendingSessions.isEmpty && pendingRevLogs.isEmpty) {
      return true;
    }

    try {
      await _dio.post<void>(
        '/sync',
        data: {
          'sessions': pendingSessions
              .map(
                (s) => {
                  'client_session_id': s.clientSessionId,
                  'surah_id': s.surahId,
                  'portion_id': s.portionId,
                  'start_ayah': s.startAyah,
                  'end_ayah': s.endAyah,
                  'line_reference': s.lineReference,
                  'confirmed_attempted': s.confirmedAttempted,
                  'confirmed_self_tested': s.confirmedSelfTested,
                  'recall_quality': s.recallQuality,
                  'completed_at':
                      (s.completedAt ?? DateTime.now()).toIso8601String(),
                },
              )
              .toList(),
          'revision_logs': pendingRevLogs
              .map(
                (r) => {
                  'client_log_id': r.clientLogId,
                  'revision_schedule_id': r.scheduleId,
                  'surah_id': 1,
                  'start_ayah': 1,
                  'end_ayah': 1,
                  'quality': r.quality,
                  'reviewed_at': r.reviewedAt.toIso8601String(),
                },
              )
              .toList(),
        },
      );

      for (final s in pendingSessions) {
        await _appDb.markSessionSynced(s.clientSessionId);
      }
      final now = DateTime.now();
      for (final r in pendingRevLogs) {
        await (_appDb.update(_appDb.localRevisionLogs)
              ..where((t) => t.clientLogId.equals(r.clientLogId)))
            .write(LocalRevisionLogsCompanion(syncedAt: Value(now)));
      }
      return true;
    } on DioException {
      return false;
    }
  }
}

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(
    dio: ref.watch(dioProvider),
    appDb: ref.watch(appDatabaseProvider),
  );
});
