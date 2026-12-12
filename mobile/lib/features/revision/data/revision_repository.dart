import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/storage/app_database.dart';
import '../../../core/storage/quran_database.dart';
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
    required QuranDatabase quranDb,
  })  : _dio = dio,
        _appDb = appDb,
        _quranDb = quranDb;

  final Dio _dio;
  final AppDatabase _appDb;
  final QuranDatabase _quranDb;

  static const _hafizCursorKey = 'hafiz_revision_cursor_page';
  static const _hafizTodayKey = 'hafiz_revision_today_json';

  String _todayDateKey() {
    final now = DateTime.now();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Builds today's page-by-page Medina Mushaf revision plan for a Hafiz
  /// (user who memorized the entire Quran, `isRevisionOnly == true`).
  Future<RevisionDashboardData> fetchHafizDailyPages({
    required int dailyPages,
    required int dailyMinutes,
  }) async {
    final targetPages = dailyPages.clamp(1, 60);
    final todayKey = _todayDateKey();
    final rawToday = await _appDb.getPreference(_hafizTodayKey);

    int startPage;
    Set<int> completedPages = {};

    if (rawToday != null && rawToday.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawToday) as Map<String, dynamic>;
        if (decoded['date'] == todayKey) {
          startPage = ((decoded['start_page'] as num?)?.toInt() ?? 1).clamp(1, 604);
          completedPages = ((decoded['completed_pages'] as List<dynamic>?) ?? [])
              .map((e) => (e as num).toInt())
              .toSet();
        } else {
          // New day: advance cursor past yesterday's completed pages.
          final prevStart = (decoded['start_page'] as num?)?.toInt() ?? 1;
          final prevDone =
              ((decoded['completed_pages'] as List<dynamic>?) ?? []).length;
          final nextCursor = prevDone > 0
              ? (((prevStart - 1 + prevDone) % 604) + 1)
              : prevStart;
          await _appDb.setPreference(_hafizCursorKey, '$nextCursor');
          startPage = nextCursor;
        }
      } catch (_) {
        startPage = int.tryParse(
                (await _appDb.getPreference(_hafizCursorKey)) ?? '1') ??
            1;
      }
    } else {
      startPage = int.tryParse(
              (await _appDb.getPreference(_hafizCursorKey)) ?? '1') ??
          1;
    }

    startPage = startPage.clamp(1, 604);
    await _appDb.setPreference(
      _hafizTodayKey,
      jsonEncode({
        'date': todayKey,
        'start_page': startPage,
        'completed_pages': completedPages.toList(),
      }),
    );

    final allSurahs = await _quranDb.getAllSurahs();
    final surahByNumber = {for (final s in allSurahs) s.number: s};

    final dueToday = <RevisionItem>[];
    final perPageMins =
        (dailyMinutes / targetPages).round().clamp(1, 30);

    for (var i = 0; i < targetPages; i++) {
      final pageNum = ((startPage - 1 + i) % 604) + 1;
      if (completedPages.contains(pageNum)) continue;

      final pageAyahs = await _quranDb.getAyahsForPages(pageNum, pageNum);
      final firstAyah = pageAyahs.isNotEmpty ? pageAyahs.first : null;
      final surahNum = firstAyah?.surahId ?? 1;
      final surahRow = surahByNumber[surahNum];
      final juzNum = firstAyah?.juzNumber ?? 1;

      dueToday.add(
        RevisionItem(
          id: 900000 + pageNum,
          surahId: surahNum,
          startAyah: firstAyah?.numberInSurah ?? 1,
          endAyah: pageAyahs.isNotEmpty ? pageAyahs.last.numberInSurah : 1,
          category: 'long_term_revision',
          dueDate: DateTime.now(),
          intervalDays: 1,
          easeFactor: 2.5,
          lapseCount: 0,
          consecutiveStrong: 0,
          completionStatus: 'pending',
          surahName: surahRow?.nameTransliteration ?? 'Page $pageNum',
          surahNameArabic: surahRow?.nameArabic,
          estimatedMinutes: perPageMins,
          lineReference: 'Page $pageNum · Juz $juzNum',
          pageNumber: pageNum,
        ),
      );
    }

    final finishedToday = dueToday.isEmpty && completedPages.isNotEmpty;
    final remainingMins =
        dueToday.fold<int>(0, (sum, item) => sum + item.estimatedMinutes);

    return RevisionDashboardData(
      dueToday: dueToday,
      weakPortions: const [],
      recentlyMemorized: const [],
      longTerm: const [],
      completedTodayCount: completedPages.length,
      dailyCap: targetPages,
      backlogSpreadDays: 0,
      dailyMinutes: dailyMinutes,
      hifzMinutesBudget: 0,
      revisionMinutesBudget: dailyMinutes,
      recommendedMinutes: remainingMins,
      finishedToday: finishedToday,
    );
  }

  Future<void> completeHafizPage(int pageNumber) async {
    final todayKey = _todayDateKey();
    final rawToday = await _appDb.getPreference(_hafizTodayKey);
    var startPage = pageNumber;
    final completed = <int>{};

    if (rawToday != null && rawToday.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawToday) as Map<String, dynamic>;
        if (decoded['date'] == todayKey) {
          startPage = (decoded['start_page'] as num?)?.toInt() ?? pageNumber;
          completed.addAll(
            ((decoded['completed_pages'] as List<dynamic>?) ?? [])
                .map((e) => (e as num).toInt()),
          );
        }
      } catch (_) {}
    }

    completed.add(pageNumber);
    await _appDb.setPreference(
      _hafizTodayKey,
      jsonEncode({
        'date': todayKey,
        'start_page': startPage,
        'completed_pages': completed.toList(),
      }),
    );
  }

  Future<RevisionDashboardData> fetchDashboard({
    String preference = 'balanced',
    int dailyMinutes = 15,
    bool isRevisionOnly = false,
    int? dailyPages,
  }) async {
    if (isRevisionOnly) {
      return fetchHafizDailyPages(
        dailyPages: dailyPages ?? 5,
        dailyMinutes: dailyMinutes,
      );
    }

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
    if (item.pageNumber != null && item.id >= 900000) {
      await completeHafizPage(item.pageNumber!);
      return;
    }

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
    quranDb: ref.watch(quranDatabaseProvider),
  );
});
