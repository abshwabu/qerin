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
}
