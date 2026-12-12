import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'quran_database.g.dart';

@DataClassName('QuranSurahRow')
class Surahs extends Table {
  IntColumn get id => integer()();
  IntColumn get number => integer()();
  TextColumn get nameArabic => text()();
  TextColumn get nameEnglish => text()();
  TextColumn get nameTransliteration => text()();
  TextColumn get revelationPlace => text()();
  IntColumn get ayahCount => integer()();
  IntColumn get pageStart => integer()();
  IntColumn get pageEnd => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('QuranAyahRow')
class Ayahs extends Table {
  IntColumn get id => integer()();
  IntColumn get surahId => integer()();
  IntColumn get numberInSurah => integer()();
  IntColumn get globalNumber => integer()();
  TextColumn get verseKey => text()();
  TextColumn get textUthmani => text()();
  IntColumn get juzNumber => integer()();
  IntColumn get hizbNumber => integer()();
  IntColumn get rubElHizbNumber => integer()();
  IntColumn get pageNumber => integer()();
  IntColumn get lineStart => integer().nullable()();
  IntColumn get lineEnd => integer().nullable()();
  IntColumn get sajda => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('QuranPortionRow')
class Portions extends Table {
  IntColumn get id => integer()();
  IntColumn get surahId => integer()();
  IntColumn get startAyah => integer()();
  IntColumn get endAyah => integer()();
  TextColumn get lineReference => text()();
  IntColumn get pageNumber => integer()();
  IntColumn get lineCount => integer()();
  IntColumn get sequenceOrder => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('MushafLineSegmentRow')
class MushafLineSegments extends Table {
  IntColumn get id => integer()();
  IntColumn get pageNumber => integer()();
  IntColumn get lineNumber => integer()();
  IntColumn get segmentOrder => integer()();
  TextColumn get lineType => text()();
  IntColumn get surahNumber => integer()();
  IntColumn get ayahId => integer().nullable()();
  IntColumn get numberInSurah => integer().nullable()();
  TextColumn get textUthmani => text()();
  IntColumn get hasAyahEnd => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Surahs, Ayahs, Portions, MushafLineSegments])
class QuranDatabase extends _$QuranDatabase {
  QuranDatabase() : super(_openReadOnlyAssetDb());

  @override
  int get schemaVersion => 2;

  Future<List<QuranSurahRow>> getAllSurahs() {
    return (select(surahs)..orderBy([(t) => OrderingTerm.asc(t.number)])).get();
  }

  Future<QuranSurahRow?> getSurahByNumber(int number) {
    return (select(surahs)..where((t) => t.number.equals(number)))
        .getSingleOrNull();
  }

  Future<List<QuranAyahRow>> getAyahsForSurah(
    int surahId, {
    int? startAyah,
    int? endAyah,
  }) {
    final query = select(ayahs)..where((t) => t.surahId.equals(surahId));
    if (startAyah != null) {
      query.where((t) => t.numberInSurah.isBiggerOrEqualValue(startAyah));
    }
    if (endAyah != null) {
      query.where((t) => t.numberInSurah.isSmallerOrEqualValue(endAyah));
    }
    query.orderBy([(t) => OrderingTerm.asc(t.numberInSurah)]);
    return query.get();
  }

  Future<List<QuranAyahRow>> getAyahsForPages(int startPage, int endPage) {
    final query = select(ayahs)
      ..where(
        (t) =>
            t.pageNumber.isBiggerOrEqualValue(startPage) &
            t.pageNumber.isSmallerOrEqualValue(endPage),
      )
      ..orderBy([(t) => OrderingTerm.asc(t.globalNumber)]);
    return query.get();
  }

  Future<List<MushafLineSegmentRow>> getMushafSegmentsForPages(
    int startPage,
    int endPage,
  ) {
    final query = select(mushafLineSegments)
      ..where(
        (t) =>
            t.pageNumber.isBiggerOrEqualValue(startPage) &
            t.pageNumber.isSmallerOrEqualValue(endPage),
      )
      ..orderBy([
        (t) => OrderingTerm.asc(t.pageNumber),
        (t) => OrderingTerm.asc(t.lineNumber),
        (t) => OrderingTerm.asc(t.segmentOrder),
      ]);
    return query.get();
  }

  /// Fetch exact Medina Mushaf line segments for a commitment slice on [pageNumber]
  /// between [startLine] and [endLine] (inclusive).
  Future<List<MushafLineSegmentRow>> getMushafSegmentsForLines({
    required int pageNumber,
    required int startLine,
    required int endLine,
    int? surahNumber,
  }) {
    final query = select(mushafLineSegments)
      ..where(
        (t) =>
            t.pageNumber.equals(pageNumber) &
            t.lineNumber.isBiggerOrEqualValue(startLine) &
            t.lineNumber.isSmallerOrEqualValue(endLine),
      );
    if (surahNumber != null) {
      query.where((t) => t.surahNumber.equals(surahNumber));
    }
    query.orderBy([
      (t) => OrderingTerm.asc(t.lineNumber),
      (t) => OrderingTerm.asc(t.segmentOrder),
    ]);
    return query.get();
  }

  /// Resolve the Medina Mushaf line segments for a commitment given an optional
  /// [lineReference] (e.g. "Page 604, Lines 3–4") and fallback [ayahs].
  Future<List<MushafLineSegmentRow>> getCommitmentMushafSegments({
    required int surahNumber,
    required List<QuranAyahRow> ayahs,
    String? lineReference,
  }) async {
    final parsed = parseMushafLineReference(lineReference);
    if (parsed != null) {
      final segs = await getMushafSegmentsForLines(
        pageNumber: parsed.pageNumber,
        startLine: parsed.startLine,
        endLine: parsed.endLine,
        surahNumber: surahNumber,
      );
      if (segs.isNotEmpty) return segs;
    }

    if (ayahs.isEmpty) return const [];
    final firstPage = ayahs.first.pageNumber;
    final lastPage = ayahs.last.pageNumber;
    if (firstPage == lastPage) {
      final lineStarts = ayahs.map((a) => a.lineStart).whereType<int>();
      final lineEnds = ayahs.map((a) => a.lineEnd).whereType<int>();
      if (lineStarts.isNotEmpty && lineEnds.isNotEmpty) {
        final minLine = lineStarts.reduce((a, b) => a < b ? a : b);
        final maxLine = lineEnds.reduce((a, b) => a > b ? a : b);
        final segs = await getMushafSegmentsForLines(
          pageNumber: firstPage,
          startLine: minLine,
          endLine: maxLine,
          surahNumber: surahNumber,
        );
        if (segs.isNotEmpty) return segs;
      }
    }

    final ayahIds = ayahs.map((a) => a.id).toSet();
    final pageSegs = await getMushafSegmentsForPages(firstPage, lastPage);
    return pageSegs
        .where((s) => s.ayahId != null && ayahIds.contains(s.ayahId))
        .toList();
  }

  Future<QuranPortionRow?> suggestNextPortion({
    int? afterSequenceOrder,
    int? surahId,
  }) {
    final query = select(portions)
      ..orderBy([(t) => OrderingTerm.asc(t.sequenceOrder)])
      ..limit(1);

    if (surahId != null) {
      query.where((t) => t.surahId.equals(surahId));
    }
    if (afterSequenceOrder != null) {
      query.where((t) => t.sequenceOrder.isBiggerThanValue(afterSequenceOrder));
    }

    return query.getSingleOrNull();
  }
}

LazyDatabase _openReadOnlyAssetDb() {
  return LazyDatabase(() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final legacyFile = File(p.join(docsDir.path, 'quran_v1.sqlite'));
    if (await legacyFile.exists()) {
      try {
        await legacyFile.delete();
      } catch (_) {}
    }

    final dbFile = File(p.join(docsDir.path, 'quran_v2.sqlite'));

    if (!await dbFile.exists()) {
      final data = await rootBundle.load('assets/quran/quran.sqlite');
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      await dbFile.writeAsBytes(bytes, flush: true);
    }

    return NativeDatabase.createInBackground(dbFile);
  });
}

/// Parsed Medina Mushaf page & line range from a reference like
/// `'Page 604, Lines 3–4'` or `'Page 604, Line 3'`.
class MushafLineRange {
  const MushafLineRange({
    required this.pageNumber,
    required this.startLine,
    required this.endLine,
  });

  final int pageNumber;
  final int startLine;
  final int endLine;

  int get lineCount => (endLine - startLine) + 1;

  String toCanonicalReference() => startLine == endLine
      ? 'Page $pageNumber, Line $startLine'
      : 'Page $pageNumber, Lines $startLine–$endLine';
}

MushafLineRange? parseMushafLineReference(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  final trimmed = raw.trim();
  final rangeMatch = RegExp(
    r'^Page\s+(\d+),\s*Lines?\s+(\d+)[–-](\d+)$',
    caseSensitive: false,
  ).firstMatch(trimmed);
  if (rangeMatch != null) {
    return MushafLineRange(
      pageNumber: int.parse(rangeMatch.group(1)!),
      startLine: int.parse(rangeMatch.group(2)!),
      endLine: int.parse(rangeMatch.group(3)!),
    );
  }

  final singleMatch = RegExp(
    r'^Page\s+(\d+),\s*Line\s+(\d+)$',
    caseSensitive: false,
  ).firstMatch(trimmed);
  if (singleMatch != null) {
    final line = int.parse(singleMatch.group(2)!);
    return MushafLineRange(
      pageNumber: int.parse(singleMatch.group(1)!),
      startLine: line,
      endLine: line,
    );
  }
  return null;
}

final quranDatabaseProvider = Provider<QuranDatabase>((ref) {
  final db = QuranDatabase();
  ref.onDispose(db.close);
  return db;
});
