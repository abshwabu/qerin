import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/storage/app_database.dart';
import '../domain/revision_engine.dart';

class RevisionDashboardData {
  const RevisionDashboardData({
    required this.dueToday,
    required this.weakPortions,
    required this.recentlyMemorized,
    required this.longTerm,
    required this.completedTodayCount,
    required this.dailyCap,
    required this.backlogSpreadDays,
    required this.dailyMinutes,
    required this.hifzMinutesBudget,
    required this.revisionMinutesBudget,
    required this.recommendedMinutes,
    this.finishedToday = false,
  });

  final List<RevisionItem> dueToday;
  final List<RevisionItem> weakPortions;
  final List<RevisionItem> recentlyMemorized;
  final List<RevisionItem> longTerm;
  final int completedTodayCount;
  final int dailyCap;
  final int backlogSpreadDays;
  final int dailyMinutes;
  final int hifzMinutesBudget;
  final int revisionMinutesBudget;
  final int recommendedMinutes;
  final bool finishedToday;
}

class RevisionRepository {
  RevisionRepository({
    required Dio dio,
    required AppDatabase appDb,
  })  : _dio = dio,
        _appDb = appDb;

  final Dio _dio;
  final AppDatabase _appDb;

  Future<RevisionDashboardData> fetchDashboard({
    String preference = 'balanced',
    int dailyMinutes = 15,
  }) async {
    try {
      final resp = await _dio.get<Map<String, dynamic>>('/revisions/dashboard');
      final body = resp.data!;

      final dueToday = (body['due_today'] as List<dynamic>)
          .map((e) => RevisionItem.fromJson(e as Map<String, dynamic>))
          .toList();
      final weak = (body['weak_portions'] as List<dynamic>)
          .map((e) => RevisionItem.fromJson(e as Map<String, dynamic>))
          .toList();
      final recent = (body['recently_memorized'] as List<dynamic>)
          .map((e) => RevisionItem.fromJson(e as Map<String, dynamic>))
          .toList();
      final longTerm = (body['long_term'] as List<dynamic>)
          .map((e) => RevisionItem.fromJson(e as Map<String, dynamic>))
          .toList();
      final summary = body['summary'] as Map<String, dynamic>;

      final byId = <int, RevisionItem>{};
      for (final item in [...dueToday, ...weak, ...recent, ...longTerm]) {
        byId[item.id] = item;
      }
      final all = byId.values.toList();
      await _appDb.replaceLocalRevisionSchedules(
        all
            .map(
              (item) => LocalRevisionSchedulesCompanion.insert(
                id: Value(item.id),
                surahId: item.surahId,
                startAyah: item.startAyah,
                endAyah: item.endAyah,
                category: Value(item.category),
                dueDate: item.dueDate,
                intervalDays: Value(item.intervalDays),
                easeFactor: Value(item.easeFactor),
                lapseCount: Value(item.lapseCount),
                consecutiveStrong: Value(item.consecutiveStrong),
                lastQuality: Value(item.lastQuality),
                completionStatus: Value(item.completionStatus),
              ),
            )
            .toList(),
      );

      final fallbackSplit = RevisionEngineLogic.timeSplit(dailyMinutes);
      final recommendedMins = (summary['recommended_minutes'] as num?)?.toInt() ??
          dueToday.fold<int>(0, (sum, i) => sum + i.estimatedMinutes);

      final completedTodayCount =
          (summary['completed_today_count'] as num).toInt();
      final finishedToday = (summary['finished_today'] as bool?) ??
          (dueToday.isEmpty && completedTodayCount > 0);

      return RevisionDashboardData(
        dueToday: dueToday,
        weakPortions: weak,
        recentlyMemorized: recent,
        longTerm: longTerm,
        completedTodayCount: completedTodayCount,
        dailyCap: (summary['daily_cap'] as num).toInt(),
        backlogSpreadDays: (summary['backlog_spread_days'] as num).toInt(),
        dailyMinutes: (summary['daily_minutes'] as num?)?.toInt() ??
            fallbackSplit.dailyMinutes,
        hifzMinutesBudget:
            (summary['hifz_minutes_budget'] as num?)?.toInt() ??
                fallbackSplit.hifzMinutes,
        revisionMinutesBudget:
            (summary['revision_minutes_budget'] as num?)?.toInt() ??
                fallbackSplit.revisionMinutes,
        recommendedMinutes: recommendedMins,
        finishedToday: finishedToday,
      );
    } on DioException {
      return _buildOfflineDashboard(
        preference: preference,
        dailyMinutes: dailyMinutes,
      );
    }
  }

  Future<RevisionDashboardData> _buildOfflineDashboard({
    required String preference,
    required int dailyMinutes,
  }) async {
    final rows = await _appDb.getLocalRevisionSchedules();
    final today = DateTime.now();
    final cap = RevisionEngineLogic.dailyCap(preference, dailyMinutes);

    final items = rows
        .map(
          (r) => RevisionItem(
            id: r.id,
            surahId: r.surahId,
            startAyah: r.startAyah,
            endAyah: r.endAyah,
            category: r.category,
            dueDate: r.dueDate,
            intervalDays: r.intervalDays,
            easeFactor: r.easeFactor,
            lapseCount: r.lapseCount,
            consecutiveStrong: r.consecutiveStrong,
            lastQuality: r.lastQuality,
            completionStatus: r.completionStatus,
          ),
        )
        .toList();

    final split = RevisionEngineLogic.timeSplit(dailyMinutes);
    final startOfToday = DateTime(today.year, today.month, today.day);
    final logs = await _appDb.select(_appDb.localRevisionLogs).get();
    final completedTodayCount =
        logs.where((l) => !l.reviewedAt.isBefore(startOfToday)).length;

    final dueAll = items
        .where((i) => !i.dueDate.isAfter(today))
        .toList();

    final remainingCap = (cap - completedTodayCount).clamp(0, cap);
    final finishedToday =
        completedTodayCount > 0 && (remainingCap == 0 || dueAll.isEmpty);

    final dueToday = finishedToday
        ? const <RevisionItem>[]
        : RevisionEngineLogic.selectForBudget(
            dueItems: dueAll,
            allItems: completedTodayCount > 0 ? const [] : items,
            revisionMinutesBudget: split.revisionMinutes,
            cap: remainingCap,
            today: today,
          );

    final weak = items
        .where(
          (i) =>
              i.lapseCount >= 1 ||
              i.lastQuality == 'weak' ||
              i.lastQuality == 'not_memorized',
        )
        .toList();
    final recent = items
        .where(
          (i) =>
              i.category == 'new_hifz' || i.category == 'recent_revision',
        )
        .toList();
    final longTerm =
        items.where((i) => i.category == 'long_term_revision').toList();

    final overflow = (dueAll.length - dueToday.length).clamp(0, dueAll.length);
    final spreadDays = finishedToday
        ? 0
        : (overflow > 0
            ? (overflow / (dueToday.isEmpty ? 1 : dueToday.length)).ceil()
            : 0);
    final recommendedMins =
        dueToday.fold<int>(0, (sum, i) => sum + i.estimatedMinutes);

    return RevisionDashboardData(
      dueToday: dueToday,
      weakPortions: weak,
      recentlyMemorized: recent,
      longTerm: longTerm,
      completedTodayCount: completedTodayCount,
      dailyCap: cap,
      backlogSpreadDays: spreadDays,
      dailyMinutes: split.dailyMinutes,
      hifzMinutesBudget: split.hifzMinutes,
      revisionMinutesBudget: split.revisionMinutes,
      recommendedMinutes: recommendedMins,
      finishedToday: finishedToday,
    );
  }

  Future<void> completeRevision({
    required RevisionItem item,
    required String quality,
  }) async {
    final clientLogId =
        'rev_${item.id}_${DateTime.now().millisecondsSinceEpoch}';
    final now = DateTime.now();

    final next = RevisionEngineLogic.calculateNext(
      currentInterval: item.intervalDays,
      easeFactor: item.easeFactor,
      lapseCount: item.lapseCount,
      consecutiveStrong: item.consecutiveStrong,
      quality: quality,
    );

    await (_appDb.update(_appDb.localRevisionSchedules)
          ..where((t) => t.id.equals(item.id)))
        .write(
      LocalRevisionSchedulesCompanion(
        category: Value(next.category),
        dueDate: Value(now.add(Duration(days: next.intervalDays))),
        intervalDays: Value(next.intervalDays),
        easeFactor: Value(next.easeFactor),
        lapseCount: Value(next.lapseCount),
        consecutiveStrong: Value(next.consecutiveStrong),
        lastQuality: Value(quality),
        completionStatus: const Value('completed'),
        lastReviewedAt: Value(now),
      ),
    );

    await _appDb.into(_appDb.localRevisionLogs).insertOnConflictUpdate(
          LocalRevisionLogsCompanion.insert(
            clientLogId: clientLogId,
            scheduleId: item.id,
            quality: quality,
            reviewedAt: now,
          ),
        );

    try {
      await _dio.post<void>(
        '/revisions/${item.id}/complete',
        data: {
          'quality': quality,
          'client_log_id': clientLogId,
          'reviewed_at': now.toIso8601String(),
        },
      );
    } on DioException {
      // Saved locally; will sync later.
    }
  }
}

final revisionRepositoryProvider = Provider<RevisionRepository>((ref) {
  return RevisionRepository(
    dio: ref.watch(dioProvider),
    appDb: ref.watch(appDatabaseProvider),
  );
});
