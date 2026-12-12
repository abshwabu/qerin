class RevisionIntervalResult {
  const RevisionIntervalResult({
    required this.intervalDays,
    required this.easeFactor,
    required this.lapseCount,
    required this.consecutiveStrong,
    required this.category,
  });

  final int intervalDays;
  final double easeFactor;
  final int lapseCount;
  final int consecutiveStrong;
  final String category;
}

class RevisionItem {
  const RevisionItem({
    required this.id,
    required this.surahId,
    required this.startAyah,
    required this.endAyah,
    required this.category,
    required this.dueDate,
    required this.intervalDays,
    required this.easeFactor,
    required this.lapseCount,
    required this.consecutiveStrong,
    this.lastQuality,
    required this.completionStatus,
    this.surahName,
    this.surahNameArabic,
    this.estimatedMinutes = 1,
    this.lineReference,
    this.pageNumber,
  });

  final int id;
  final int surahId;
  final int startAyah;
  final int endAyah;
  final String category;
  final DateTime dueDate;
  final int intervalDays;
  final double easeFactor;
  final int lapseCount;
  final int consecutiveStrong;
  final String? lastQuality;
  final String completionStatus;
  final String? surahName;
  final String? surahNameArabic;
  final int estimatedMinutes;
  final String? lineReference;
  final int? pageNumber;

  factory RevisionItem.fromJson(Map<String, dynamic> json) {
    final surah = json['surah'] as Map<String, dynamic>?;
    return RevisionItem(
      id: (json['id'] as num).toInt(),
      surahId: (json['surah_id'] as num).toInt(),
      startAyah: (json['start_ayah'] as num).toInt(),
      endAyah: (json['end_ayah'] as num).toInt(),
      category: (json['category'] as String?) ?? 'new_hifz',
      dueDate: DateTime.parse(json['due_date'] as String),
      intervalDays: (json['interval_days'] as num?)?.toInt() ?? 1,
      easeFactor: (json['ease_factor'] as num?)?.toDouble() ?? 2.0,
      lapseCount: (json['lapse_count'] as num?)?.toInt() ?? 0,
      consecutiveStrong: (json['consecutive_strong'] as num?)?.toInt() ?? 0,
      lastQuality: json['last_quality'] as String?,
      completionStatus: (json['completion_status'] as String?) ?? 'pending',
      surahName: surah?['name_transliteration'] as String?,
      surahNameArabic: surah?['name_arabic'] as String?,
      estimatedMinutes: (json['estimated_minutes'] as num?)?.toInt() ?? 1,
      lineReference: json['line_reference'] as String?,
    );
  }
}

class RevisionEngineLogic {
  const RevisionEngineLogic._();

  static const List<int> defaultIntervals = [0, 1, 3, 7, 14, 30];

  static String categoryForInterval(int intervalDays) {
    if (intervalDays <= 1) return 'new_hifz';
    if (intervalDays < 14) return 'recent_revision';
    return 'long_term_revision';
  }

  static RevisionIntervalResult calculateNext({
    required int currentInterval,
    required double easeFactor,
    required int lapseCount,
    required int consecutiveStrong,
    required String quality,
  }) {
    late int nextInterval;
    late double nextEase;
    late int nextLapse;
    late int nextConsecutive;

    if (quality == 'not_memorized') {
      nextInterval = 1;
      nextEase = (easeFactor - 0.3).clamp(1.3, 2.8);
      nextLapse = lapseCount + 1;
      nextConsecutive = 0;
    } else if (quality == 'weak') {
      nextInterval = (currentInterval * 0.5).floor().clamp(1, 365);
      nextEase = (easeFactor - 0.2).clamp(1.3, 2.8);
      nextLapse = lapseCount + 1;
      nextConsecutive = 0;
    } else if (quality == 'moderate') {
      if (currentInterval < 1) {
        nextInterval = 1;
      } else if (currentInterval < 3) {
        nextInterval = 3;
      } else if (currentInterval < 7) {
        nextInterval = 7;
      } else {
        final scaled = (currentInterval * 1.4).round();
        nextInterval = scaled > currentInterval ? scaled : currentInterval + 1;
      }
      nextEase = easeFactor;
      nextLapse = lapseCount;
      nextConsecutive = 0;
    } else {
      var found = false;
      for (final step in defaultIntervals) {
        if (step > currentInterval && step > 0) {
          nextInterval = step;
          found = true;
          break;
        }
      }
      if (!found) {
        final scaled = (currentInterval * easeFactor).round();
        nextInterval = scaled > currentInterval ? scaled : currentInterval + 1;
      }
      nextEase = (easeFactor + 0.1).clamp(1.3, 2.8);
      nextConsecutive = consecutiveStrong + 1;
      nextLapse = (nextConsecutive >= 2 && lapseCount > 0)
          ? lapseCount - 1
          : lapseCount;
    }

    return RevisionIntervalResult(
      intervalDays: nextInterval,
      easeFactor: double.parse(nextEase.toStringAsFixed(2)),
      lapseCount: nextLapse,
      consecutiveStrong: nextConsecutive,
      category: categoryForInterval(nextInterval),
    );
  }

  /// Split daily commitment minutes 50/50 between Hifz and Revision.
  static ({int dailyMinutes, int hifzMinutes, int revisionMinutes}) timeSplit(
    int dailyMinutes,
  ) {
    final total = dailyMinutes < 2 ? 2 : dailyMinutes;
    final revisionMinutes = (total ~/ 2).clamp(1, total);
    final hifzMinutes = total - revisionMinutes;
    return (
      dailyMinutes: total,
      hifzMinutes: hifzMinutes,
      revisionMinutes: revisionMinutes,
    );
  }

  static int dailyCap(String preference, int dailyMinutes) {
    switch (preference) {
      case 'light':
        return (dailyMinutes ~/ 5).clamp(2, 3);
      case 'intensive':
        return (dailyMinutes ~/ 2).clamp(5, 8);
      default:
        return (dailyMinutes ~/ 3).clamp(3, 5);
    }
  }

  static int priorityScore(RevisionItem item, DateTime today) {
    var score = 0;
    final isRepeatedlyForgotten = item.lapseCount >= 2 ||
        item.lastQuality == 'weak' ||
        item.lastQuality == 'not_memorized';
    if (isRepeatedlyForgotten) {
      score += 10000 + (item.lapseCount * 100);
    }
    if (!item.dueDate.isAfter(today)) {
      final overdueDays = today.difference(item.dueDate).inDays.clamp(0, 500);
      score += 5000 + overdueDays;
    }
    if (item.category == 'recent_revision' || item.category == 'new_hifz') {
      score += 2000;
    } else {
      score += 1000;
    }
    return score;
  }

  static List<RevisionItem> prioritizeAndCap({
    required List<RevisionItem> dueItems,
    required int cap,
    required DateTime today,
  }) {
    final sorted = List<RevisionItem>.from(dueItems)
      ..sort((a, b) {
        final scoreCmp =
            priorityScore(b, today).compareTo(priorityScore(a, today));
        if (scoreCmp != 0) return scoreCmp;
        return a.dueDate.compareTo(b.dueDate);
      });
    return sorted.take(cap).toList();
  }

  /// Automatically select today's recommended revision items fitting the user's
  /// revision time budget (50% of daily commitment) and daily cap.
  static List<RevisionItem> selectForBudget({
    required List<RevisionItem> dueItems,
    required List<RevisionItem> allItems,
    required int revisionMinutesBudget,
    required int cap,
    required DateTime today,
  }) {
    final sortedDue = List<RevisionItem>.from(dueItems)
      ..sort((a, b) {
        final scoreCmp =
            priorityScore(b, today).compareTo(priorityScore(a, today));
        if (scoreCmp != 0) return scoreCmp;
        return a.dueDate.compareTo(b.dueDate);
      });

    final selected = <RevisionItem>[];
    var usedMinutes = 0;

    for (final item in sortedDue) {
      if (selected.length >= cap) break;
      final mins = item.estimatedMinutes < 1 ? 1 : item.estimatedMinutes;
      if (selected.isNotEmpty && (usedMinutes + mins) > revisionMinutesBudget) {
        continue;
      }
      selected.add(item);
      usedMinutes += mins;
    }

    if (selected.isEmpty) {
      final upcoming = allItems
          .where((i) => i.dueDate.isAfter(today))
          .toList()
        ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
      for (final item in upcoming) {
        if (selected.length >= cap) break;
        final mins = item.estimatedMinutes < 1 ? 1 : item.estimatedMinutes;
        if (selected.isNotEmpty &&
            (usedMinutes + mins) > revisionMinutesBudget) {
          break;
        }
        selected.add(item);
        usedMinutes += mins;
      }
    }

    return selected;
  }
}
