import 'package:flutter_test/flutter_test.dart';
import 'package:hifz_companion/features/revision/domain/revision_engine.dart';

void main() {
  test('RevisionEngineLogic adjusts intervals by quality', () {
    final s1 = RevisionEngineLogic.calculateNext(
      currentInterval: 0,
      easeFactor: 2.0,
      lapseCount: 0,
      consecutiveStrong: 0,
      quality: 'strong',
    );
    expect(s1.intervalDays, 1);
    expect(s1.category, 'new_hifz');

    final s2 = RevisionEngineLogic.calculateNext(
      currentInterval: 7,
      easeFactor: 2.1,
      lapseCount: 0,
      consecutiveStrong: 2,
      quality: 'strong',
    );
    expect(s2.intervalDays, 14);
    expect(s2.category, 'long_term_revision');

    final weak = RevisionEngineLogic.calculateNext(
      currentInterval: 14,
      easeFactor: 2.0,
      lapseCount: 0,
      consecutiveStrong: 2,
      quality: 'weak',
    );
    expect(weak.intervalDays, 7);
    expect(weak.lapseCount, 1);
  });

  test('RevisionEngineLogic prioritizes weak items and caps backlog', () {
    final today = DateTime(2026, 12, 7);
    final items = List.generate(10, (i) {
      return RevisionItem(
        id: i + 1,
        surahId: i + 1,
        startAyah: 1,
        endAyah: 5,
        category: i < 5 ? 'recent_revision' : 'long_term_revision',
        dueDate: today.subtract(const Duration(days: 14)),
        intervalDays: 7,
        easeFactor: 2.0,
        lapseCount: i == 9 ? 3 : 0,
        consecutiveStrong: 0,
        lastQuality: i == 9 ? 'weak' : 'moderate',
        completionStatus: 'pending',
      );
    });

    final capped = RevisionEngineLogic.prioritizeAndCap(
      dueItems: items,
      cap: 5,
      today: today,
    );
    expect(capped.length, 5);
    expect(capped.first.id, 10);
  });

  test('RevisionEngineLogic splits commitment 50/50 and fits recommendations to budget', () {
    final split20 = RevisionEngineLogic.timeSplit(20);
    expect(split20.hifzMinutes, 10);
    expect(split20.revisionMinutes, 10);

    final split15 = RevisionEngineLogic.timeSplit(15);
    expect(split15.hifzMinutes, 8);
    expect(split15.revisionMinutes, 7);

    final today = DateTime(2026, 12, 11);
    final items = List.generate(5, (i) {
      return RevisionItem(
        id: i + 1,
        surahId: 110 + i,
        startAyah: 1,
        endAyah: 4,
        category: 'recent_revision',
        dueDate: today,
        intervalDays: 3,
        easeFactor: 2.0,
        lapseCount: 0,
        consecutiveStrong: 0,
        completionStatus: 'pending',
        estimatedMinutes: 4,
      );
    });

    // 10 min budget with 4-min portions should fit 2 portions (8 min <= 10 min).
    final selected = RevisionEngineLogic.selectForBudget(
      dueItems: items,
      allItems: items,
      revisionMinutesBudget: split20.revisionMinutes,
      cap: 5,
      today: today,
    );
    expect(selected.length, 2);
  });
}
