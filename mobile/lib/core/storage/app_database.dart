import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// Cached authenticated user profile for offline-first startup.
class CachedUserProfiles extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get email => text()();
  TextColumn get preferredLanguage => text().withDefault(const Constant('en'))();
  IntColumn get dailyGoalMinutes => integer().withDefault(const Constant(15))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Local app preferences (locale, etc.) stored offline.
class AppPreferences extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Offline memorization progress log.
/// Progress is NEVER hard-deleted; soft-deletes use [deletedAt].
class HifzProgressLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer()();
  IntColumn get surahNumber => integer()();
  IntColumn get ayahNumber => integer()();
  TextColumn get status => text().withDefault(const Constant('learning'))();
  DateTimeColumn get lastReviewedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();
}

/// Offline-first guided memorization session state & sync queue.
class LocalMemorizationSessions extends Table {
  TextColumn get clientSessionId => text()();
  IntColumn get surahId => integer()();
  IntColumn get portionId => integer().nullable()();
  IntColumn get startAyah => integer()();
  IntColumn get endAyah => integer()();
  TextColumn get lineReference => text().nullable()();
  IntColumn get currentStep => integer().withDefault(const Constant(1))();
  TextColumn get checklistJson => text().withDefault(const Constant('{}'))();
  BoolColumn get confirmedAttempted =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get confirmedSelfTested =>
      boolean().withDefault(const Constant(false))();
  TextColumn get recallQuality => text().nullable()();
  TextColumn get status =>
      text().withDefault(const Constant('in_progress'))();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get syncedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {clientSessionId};
}

/// Offline-first revision schedule entries.
class LocalRevisionSchedules extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get surahId => integer()();
  IntColumn get startAyah => integer()();
  IntColumn get endAyah => integer()();
  TextColumn get category => text().withDefault(const Constant('new_hifz'))();
  DateTimeColumn get dueDate => dateTime()();
  IntColumn get intervalDays => integer().withDefault(const Constant(1))();
  RealColumn get easeFactor => real().withDefault(const Constant(2.0))();
  IntColumn get lapseCount => integer().withDefault(const Constant(0))();
  IntColumn get consecutiveStrong => integer().withDefault(const Constant(0))();
  TextColumn get lastQuality => text().nullable()();
  TextColumn get completionStatus =>
      text().withDefault(const Constant('pending'))();
  DateTimeColumn get lastReviewedAt => dateTime().nullable()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
}

/// Offline-first revision completion logs pending sync.
class LocalRevisionLogs extends Table {
  TextColumn get clientLogId => text()();
  IntColumn get scheduleId => integer()();
  TextColumn get quality => text()();
  DateTimeColumn get reviewedAt => dateTime()();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {clientLogId};
}

@DriftDatabase(
  tables: [
    CachedUserProfiles,
    AppPreferences,
    HifzProgressLogs,
    LocalMemorizationSessions,
    LocalRevisionSchedules,
    LocalRevisionLogs,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 3;

  Future<String?> getPreference(String key) async {
    final row = await (select(appPreferences)
          ..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> setPreference(String key, String value) async {
    await into(appPreferences).insertOnConflictUpdate(
      AppPreferencesCompanion.insert(key: key, value: value),
    );
  }

  Future<void> upsertUserProfile({
    required int id,
    required String name,
    required String email,
    required String preferredLanguage,
    required int dailyGoalMinutes,
  }) async {
    await into(cachedUserProfiles).insertOnConflictUpdate(
      CachedUserProfilesCompanion.insert(
        id: Value(id),
        name: name,
        email: email,
        preferredLanguage: Value(preferredLanguage),
        dailyGoalMinutes: Value(dailyGoalMinutes),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<CachedUserProfile?> getCachedUserProfile() async {
    return (select(cachedUserProfiles)..limit(1)).getSingleOrNull();
  }

  Future<void> clearCachedUserProfiles() async {
    await delete(cachedUserProfiles).go();
  }

  Future<LocalMemorizationSession?> getActiveLocalSession() async {
    return (select(localMemorizationSessions)
          ..where((t) =>
              t.status.equals('in_progress') & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<bool> hasCompletedSessionToday() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final startOfNextDay = startOfDay.add(const Duration(days: 1));
    final rows = await (select(localMemorizationSessions)
          ..where((t) =>
              t.status.equals('completed') &
              t.deletedAt.isNull() &
              t.completedAt.isBiggerOrEqualValue(startOfDay) &
              t.completedAt.isSmallerThanValue(startOfNextDay))
          ..limit(1))
        .get();
    return rows.isNotEmpty;
  }

  Future<void> abandonActiveLocalSession(String clientSessionId) async {
    await (update(localMemorizationSessions)
          ..where((t) => t.clientSessionId.equals(clientSessionId)))
        .write(
      LocalMemorizationSessionsCompanion(
        status: const Value('abandoned'),
        deletedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> upsertLocalSession(
    LocalMemorizationSessionsCompanion entry,
  ) async {
    await into(localMemorizationSessions).insertOnConflictUpdate(entry);
  }

  Future<List<LocalMemorizationSession>> getUnsyncedCompletedSessions() {
    return (select(localMemorizationSessions)
          ..where((t) =>
              t.status.equals('completed') &
              t.syncedAt.isNull() &
              t.deletedAt.isNull()))
        .get();
  }

  Future<void> markSessionSynced(String clientSessionId) async {
    await (update(localMemorizationSessions)
          ..where((t) => t.clientSessionId.equals(clientSessionId)))
        .write(
      LocalMemorizationSessionsCompanion(syncedAt: Value(DateTime.now())),
    );
  }

  Future<List<LocalRevisionSchedule>> getLocalRevisionSchedules() {
    return (select(localRevisionSchedules)
          ..where((t) => t.deletedAt.isNull()))
        .get();
  }

  Future<void> replaceLocalRevisionSchedules(
    List<LocalRevisionSchedulesCompanion> rows,
  ) async {
    await transaction(() async {
      await delete(localRevisionSchedules).go();
      for (final row in rows) {
        await into(localRevisionSchedules).insert(row);
      }
    });
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'hifz_companion.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
