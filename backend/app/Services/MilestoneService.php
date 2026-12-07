<?php

namespace App\Services;

use App\Models\Ayah;
use App\Models\MemorizationRecord;
use App\Models\MemorizationSession;
use App\Models\Milestone;
use App\Models\RevisionLog;
use App\Models\Surah;
use App\Models\User;
use Illuminate\Support\Collection;

class MilestoneService
{
    /**
     * Evaluate and unlock any newly earned milestones for the user.
     * Milestones are never revoked or deleted.
     *
     * @return Collection<int, Milestone>
     */
    public function evaluateForUser(User $user): Collection
    {
        $totals = $this->computeTotals($user);
        $candidates = [];

        if ($totals['memorized_lines'] >= 1 || $totals['total_sessions'] >= 1) {
            $candidates[] = [
                'key' => 'beginning_first_lines',
                'category' => 'beginning',
                'title' => 'First Steps',
                'description' => 'Completed your first lines of Quran memorization.',
            ];
        }

        foreach ([7, 30, 100] as $count) {
            if ($totals['total_sessions'] >= $count) {
                $candidates[] = [
                    'key' => "consistency_{$count}",
                    'category' => 'consistency',
                    'title' => "{$count} Sessions",
                    'description' => "Showed up steadily for {$count} memorization or revision sessions.",
                ];
            }
        }

        foreach ([100, 500] as $lines) {
            if ($totals['memorized_lines'] >= $lines) {
                $candidates[] = [
                    'key' => "memorization_{$lines}_lines",
                    'category' => 'memorization',
                    'title' => "{$lines} Lines Memorized",
                    'description' => "Carried {$lines} lines of the Quran in your heart.",
                ];
            }
        }

        foreach ([1, 5, 10] as $surahs) {
            if ($totals['memorized_surahs'] >= $surahs) {
                $candidates[] = [
                    'key' => "completion_{$surahs}_surah" . ($surahs > 1 ? 's' : ''),
                    'category' => 'completion',
                    'title' => $surahs === 1 ? 'First Complete Surah' : "{$surahs} Complete Surahs",
                    'description' => "Completed memorization of {$surahs} surah" . ($surahs > 1 ? 's' : '') . '.',
                ];
            }
        }

        foreach ([50, 100, 500] as $revs) {
            if ($totals['total_revisions'] >= $revs) {
                $candidates[] = [
                    'key' => "revision_{$revs}",
                    'category' => 'revision',
                    'title' => "{$revs} Revisions",
                    'description' => "Completed {$revs} spaced-repetition reviews.",
                ];
            }
        }

        $hasLongTermRetention = RevisionLog::query()
            ->where('user_id', $user->id)
            ->where('previous_interval_days', '>=', 14)
            ->whereIn('quality', ['strong', 'moderate'])
            ->exists();

        if ($hasLongTermRetention) {
            $candidates[] = [
                'key' => 'retention_long_term',
                'category' => 'retention',
                'title' => 'Deep Retention',
                'description' => 'Successfully recalled a long-term revision portion.',
            ];
        }

        $newlyUnlocked = collect();
        foreach ($candidates as $c) {
            $milestone = Milestone::query()->firstOrCreate(
                ['user_id' => $user->id, 'key' => $c['key']],
                [
                    'category' => $c['category'],
                    'title' => $c['title'],
                    'description' => $c['description'],
                    'unlocked_at' => now(),
                ]
            );
            if ($milestone->wasRecentlyCreated) {
                $newlyUnlocked->push($milestone);
            }
        }

        return $newlyUnlocked;
    }

    public function unlockCommunityFirstCheckin(User $user): Milestone
    {
        return Milestone::query()->firstOrCreate(
            ['user_id' => $user->id, 'key' => 'community_first_checkin'],
            [
                'category' => 'community',
                'title' => 'First Check-In',
                'description' => 'Shared your first gentle accountability check-in.',
                'unlocked_at' => now(),
            ]
        );
    }

    /**
     * @return array{memorized_surahs: int, memorized_ayahs: int, memorized_lines: int, total_sessions: int, total_revisions: int}
     */
    public function computeTotals(User $user): array
    {
        $records = MemorizationRecord::query()
            ->with('surah:id,ayah_count')
            ->where('user_id', $user->id)
            ->where('status', 'memorized')
            ->get();

        $memorizedAyahs = 0;
        $memorizedLines = 0;
        $completedSurahIds = [];

        foreach ($records as $record) {
            $ayahCountInRecord = max(0, $record->end_ayah - $record->start_ayah + 1);
            $memorizedAyahs += $ayahCountInRecord;

            $lines = Ayah::query()
                ->where('surah_id', $record->surah_id)
                ->whereBetween('number_in_surah', [$record->start_ayah, $record->end_ayah])
                ->get(['line_start', 'line_end']);

            $distinctLines = 0;
            foreach ($lines as $a) {
                if ($a->line_start !== null && $a->line_end !== null) {
                    $distinctLines += max(1, $a->line_end - $a->line_start + 1);
                } else {
                    $distinctLines += 1;
                }
            }
            $memorizedLines += max($ayahCountInRecord > 0 ? 1 : 0, (int) ceil($distinctLines * 0.6));

            if ($record->surah && $record->start_ayah <= 1 && $record->end_ayah >= $record->surah->ayah_count) {
                $completedSurahIds[$record->surah_id] = true;
            }
        }

        $completedSessions = MemorizationSession::query()
            ->where('user_id', $user->id)
            ->where('status', 'completed')
            ->count();

        $totalRevisions = RevisionLog::query()
            ->where('user_id', $user->id)
            ->count();

        return [
            'memorized_surahs' => count($completedSurahIds),
            'memorized_ayahs' => $memorizedAyahs,
            'memorized_lines' => $memorizedLines,
            'total_sessions' => $completedSessions + $totalRevisions,
            'total_revisions' => $totalRevisions,
        ];
    }

    /**
     * @return list<array<string, mixed>>
     */
    public function buildSurahMap(User $user): array
    {
        $recordsBySurah = MemorizationRecord::query()
            ->where('user_id', $user->id)
            ->where('status', 'memorized')
            ->get()
            ->groupBy('surah_id');

        return Surah::query()
            ->orderBy('number')
            ->get()
            ->map(function (Surah $surah) use ($recordsBySurah): array {
                $records = $recordsBySurah->get($surah->id, collect());
                $memorizedAyahs = 0;
                foreach ($records as $r) {
                    $memorizedAyahs += max(0, $r->end_ayah - $r->start_ayah + 1);
                }
                $memorizedAyahs = min($surah->ayah_count, $memorizedAyahs);

                $status = 'none';
                if ($memorizedAyahs >= $surah->ayah_count && $surah->ayah_count > 0) {
                    $status = 'memorized';
                } elseif ($memorizedAyahs > 0) {
                    $status = 'partial';
                }

                return [
                    'surah_id' => $surah->id,
                    'number' => $surah->number,
                    'name_transliteration' => $surah->name_transliteration,
                    'name_arabic' => $surah->name_arabic,
                    'ayah_count' => $surah->ayah_count,
                    'memorized_ayahs' => $memorizedAyahs,
                    'status' => $status,
                ];
            })
            ->all();
    }
}
