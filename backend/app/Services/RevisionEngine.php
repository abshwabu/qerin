<?php

namespace App\Services;

use App\Models\MemorizationRecord;
use App\Models\RevisionLog;
use App\Models\RevisionSchedule;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

class RevisionEngine
{
    /**
     * Default spaced-repetition intervals in days:
     * same session (0), next day (1), day 3, day 7, day 14, day 30.
     *
     * @var list<int>
     */
    public const DEFAULT_INTERVALS = [0, 1, 3, 7, 14, 30];

    public function categoryForInterval(int $intervalDays): string
    {
        if ($intervalDays <= 1) {
            return 'new_hifz';
        }
        if ($intervalDays < 14) {
            return 'recent_revision';
        }

        return 'long_term_revision';
    }

    /**
     * Compute the next interval, ease factor, lapse count, and category.
     *
     * @return array{interval_days: int, ease_factor: float, lapse_count: int, consecutive_strong: int, category: string}
     */
    public function calculateNext(
        int $currentInterval,
        float $easeFactor,
        int $lapseCount,
        int $consecutiveStrong,
        string $quality
    ): array {
        if ($quality === 'not_memorized') {
            $nextInterval = 1;
            $nextEase = max(1.3, round($easeFactor - 0.3, 2));
            $nextLapse = $lapseCount + 1;
            $nextConsecutive = 0;
        } elseif ($quality === 'weak') {
            $nextInterval = max(1, (int) floor($currentInterval * 0.5));
            $nextEase = max(1.3, round($easeFactor - 0.2, 2));
            $nextLapse = $lapseCount + 1;
            $nextConsecutive = 0;
        } elseif ($quality === 'moderate') {
            $nextInterval = $this->nextModerateInterval($currentInterval);
            $nextEase = $easeFactor;
            $nextLapse = $lapseCount;
            $nextConsecutive = 0;
        } else {
            // strong
            $nextInterval = $this->nextStrongInterval($currentInterval, $easeFactor);
            $nextEase = min(2.8, round($easeFactor + 0.1, 2));
            $nextConsecutive = $consecutiveStrong + 1;
            $nextLapse = ($nextConsecutive >= 2 && $lapseCount > 0) ? $lapseCount - 1 : $lapseCount;
        }

        return [
            'interval_days' => $nextInterval,
            'ease_factor' => $nextEase,
            'lapse_count' => $nextLapse,
            'consecutive_strong' => $nextConsecutive,
            'category' => $this->categoryForInterval($nextInterval),
        ];
    }

    private function nextModerateInterval(int $currentInterval): int
    {
        if ($currentInterval < 1) {
            return 1;
        }
        if ($currentInterval < 3) {
            return 3;
        }
        if ($currentInterval < 7) {
            return 7;
        }

        return max($currentInterval + 1, (int) round($currentInterval * 1.4));
    }

    private function nextStrongInterval(int $currentInterval, float $easeFactor): int
    {
        foreach (self::DEFAULT_INTERVALS as $step) {
            if ($step > $currentInterval && $step > 0) {
                return $step;
            }
        }

        return max($currentInterval + 1, (int) round($currentInterval * $easeFactor));
    }

    public function dailyCapForUser(User $user): int
    {
        $plan = $user->activeHifzPlan()->first();
        $preference = $plan?->revision_preference ?? 'balanced';
        $minutes = $plan?->daily_minutes ?? $user->daily_goal_minutes ?? 15;

        return $this->dailyCap($preference, (int) $minutes);
    }

    public function dailyCap(string $preference, int $dailyMinutes): int
    {
        return match ($preference) {
            'light' => min(3, max(2, intdiv($dailyMinutes, 5))),
            'intensive' => min(8, max(5, intdiv($dailyMinutes, 2))),
            default => min(5, max(3, intdiv($dailyMinutes, 3))),
        };
    }

    /**
     * Priority: repeatedly forgotten > due > recent > older maintenance.
     */
    public function priorityScore(RevisionSchedule $schedule, Carbon $today): int
    {
        return $this->priorityScoreForValues(
            $schedule->lapse_count,
            $schedule->last_quality,
            $schedule->due_date,
            $schedule->category,
            $today
        );
    }

    public function priorityScoreForValues(
        int $lapseCount,
        ?string $lastQuality,
        Carbon $dueDate,
        string $category,
        Carbon $today
    ): int {
        $score = 0;

        $isRepeatedlyForgotten = $lapseCount >= 2
            || in_array($lastQuality, ['weak', 'not_memorized'], true);

        if ($isRepeatedlyForgotten) {
            $score += 10000 + ($lapseCount * 100);
        }

        if ($dueDate->lte($today)) {
            $overdueDays = (int) $dueDate->diffInDays($today);
            $score += 5000 + min(500, $overdueDays);
        }

        if ($category === 'recent_revision' || $category === 'new_hifz') {
            $score += 2000;
        } else {
            $score += 1000;
        }

        return $score;
    }

    /**
     * Prioritize due items, cap today's list, and spread any excess backlog over future days.
     *
     * @return array{due_today: Collection<int, RevisionSchedule>, total_overdue: int, daily_cap: int, spread_days: int}
     */
    public function buildDailyQueue(User $user, ?Carbon $today = null): array
    {
        $today = ($today ?? now())->copy()->startOfDay();
        $cap = $this->dailyCapForUser($user);

        $dueItems = RevisionSchedule::query()
            ->with('surah')
            ->where('user_id', $user->id)
            ->whereDate('due_date', '<=', $today->toDateString())
            ->get();

        $sorted = $dueItems
            ->sortBy([
                fn (RevisionSchedule $a, RevisionSchedule $b) => $this->priorityScore($b, $today) <=> $this->priorityScore($a, $today),
                fn (RevisionSchedule $a, RevisionSchedule $b) => $a->due_date->timestamp <=> $b->due_date->timestamp,
            ])
            ->values();

        $dueToday = $sorted->take($cap);
        $overflow = $sorted->slice($cap)->values();
        $spreadDays = $overflow->isEmpty() ? 0 : (int) ceil($overflow->count() / $cap);

        if ($overflow->isNotEmpty()) {
            foreach ($overflow->chunk($cap) as $dayOffset => $batch) {
                $targetDate = $today->copy()->addDays($dayOffset + 1)->toDateString();
                $ids = $batch->pluck('id')->all();
                RevisionSchedule::query()
                    ->whereIn('id', $ids)
                    ->update(['due_date' => $targetDate]);
            }
        }

        return [
            'due_today' => $dueToday,
            'total_overdue' => $sorted->count(),
            'daily_cap' => $cap,
            'spread_days' => $spreadDays,
        ];
    }

    public function syncFromMemorizationRecord(
        MemorizationRecord $record,
        string $quality,
        ?Carbon $reviewedAt = null
    ): RevisionSchedule {
        $reviewedAt = $reviewedAt ?? now();

        $schedule = RevisionSchedule::query()->firstOrNew([
            'user_id' => $record->user_id,
            'surah_id' => $record->surah_id,
            'start_ayah' => $record->start_ayah,
            'end_ayah' => $record->end_ayah,
        ]);

        $currentInterval = $schedule->exists ? $schedule->interval_days : 0;
        $ease = $schedule->exists ? $schedule->ease_factor : 2.0;
        $lapses = $schedule->exists ? $schedule->lapse_count : 0;
        $consecutive = $schedule->exists ? $schedule->consecutive_strong : 0;

        $next = $this->calculateNext($currentInterval, $ease, $lapses, $consecutive, $quality);

        $schedule->fill([
            'memorization_record_id' => $record->id,
            'category' => $next['category'],
            'due_date' => $reviewedAt->copy()->addDays($next['interval_days'])->toDateString(),
            'interval_days' => $next['interval_days'],
            'ease_factor' => $next['ease_factor'],
            'lapse_count' => $next['lapse_count'],
            'consecutive_strong' => $next['consecutive_strong'],
            'last_quality' => $quality,
            'completion_status' => 'pending',
            'last_reviewed_at' => $reviewedAt,
        ]);
        $schedule->save();

        return $schedule;
    }

    /**
     * Complete a scheduled revision, log it, and schedule the next due date.
     */
    public function completeRevision(
        RevisionSchedule $schedule,
        string $quality,
        ?string $clientLogId = null,
        ?Carbon $reviewedAt = null
    ): RevisionSchedule {
        $reviewedAt = $reviewedAt ?? now();

        if ($clientLogId !== null) {
            $existingLog = RevisionLog::query()
                ->where('user_id', $schedule->user_id)
                ->where('client_log_id', $clientLogId)
                ->first();
            if ($existingLog) {
                return $schedule->fresh('surah');
            }
        }

        return DB::transaction(function () use ($schedule, $quality, $clientLogId, $reviewedAt): RevisionSchedule {
            $previousInterval = $schedule->interval_days;
            $next = $this->calculateNext(
                $schedule->interval_days,
                $schedule->ease_factor,
                $schedule->lapse_count,
                $schedule->consecutive_strong,
                $quality
            );

            RevisionLog::create([
                'user_id' => $schedule->user_id,
                'revision_schedule_id' => $schedule->id,
                'surah_id' => $schedule->surah_id,
                'start_ayah' => $schedule->start_ayah,
                'end_ayah' => $schedule->end_ayah,
                'quality' => $quality,
                'previous_interval_days' => $previousInterval,
                'new_interval_days' => $next['interval_days'],
                'client_log_id' => $clientLogId,
                'reviewed_at' => $reviewedAt,
            ]);

            $schedule->update([
                'category' => $next['category'],
                'due_date' => $reviewedAt->copy()->addDays($next['interval_days'])->toDateString(),
                'interval_days' => $next['interval_days'],
                'ease_factor' => $next['ease_factor'],
                'lapse_count' => $next['lapse_count'],
                'consecutive_strong' => $next['consecutive_strong'],
                'last_quality' => $quality,
                'completion_status' => 'completed',
                'last_reviewed_at' => $reviewedAt,
            ]);

            return $schedule->fresh('surah');
        });
    }

    /**
     * Apply voluntary Salah revision feedback:
     * - 'needs_practice' raises priority (increments lapse_count, sets last_quality='weak', due today).
     * - 'recited_in_salah' / 'recited_outside_salah' gives light credit (+1 day if due today, never full replacement).
     */
    public function applySalahFeedback(
        int $userId,
        int $surahId,
        int $startAyah,
        int $endAyah,
        string $type,
        ?Carbon $today = null
    ): ?RevisionSchedule {
        $today = ($today ?? now())->copy()->startOfDay();

        if ($type === 'needs_practice') {
            $schedule = RevisionSchedule::query()->firstOrNew([
                'user_id' => $userId,
                'surah_id' => $surahId,
                'start_ayah' => $startAyah,
                'end_ayah' => $endAyah,
            ]);

            $schedule->fill([
                'category' => $schedule->exists ? $schedule->category : 'recent_revision',
                'due_date' => $today->toDateString(),
                'interval_days' => $schedule->exists ? max(1, (int) floor($schedule->interval_days * 0.5)) : 1,
                'ease_factor' => $schedule->exists ? max(1.3, round($schedule->ease_factor - 0.15, 2)) : 2.0,
                'lapse_count' => ($schedule->exists ? $schedule->lapse_count : 0) + 1,
                'consecutive_strong' => 0,
                'last_quality' => 'weak',
                'completion_status' => 'pending',
                'last_reviewed_at' => now(),
            ]);
            $schedule->save();

            return $schedule;
        }

        if (in_array($type, ['recited_in_salah', 'recited_outside_salah'], true)) {
            $schedule = RevisionSchedule::query()
                ->where('user_id', $userId)
                ->where('surah_id', $surahId)
                ->where('start_ayah', $startAyah)
                ->where('end_ayah', $endAyah)
                ->first();

            if ($schedule) {
                $updates = ['last_reviewed_at' => now()];
                // Light revision credit only: nudge due_date by +1 day if currently due, never replacing full intervals.
                if ($schedule->due_date->lte($today)) {
                    $updates['due_date'] = $today->copy()->addDay()->toDateString();
                }
                $schedule->update($updates);
            }

            return $schedule;
        }

        return null;
    }
}
