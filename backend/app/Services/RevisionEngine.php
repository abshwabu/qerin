<?php

namespace App\Services;

use App\Models\Ayah;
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

    /**
     * Split total daily commitment minutes 50/50 between Hifz and Revision.
     * E.g. 20 min -> 10 min Hifz + 10 min Revision; 15 min -> 8 min Hifz + 7 min Revision.
     *
     * @return array{daily_minutes: int, hifz_minutes: int, revision_minutes: int}
     */
    public function timeSplitForUser(User $user): array
    {
        $plan = $user->activeHifzPlan()->first();
        $dailyMinutes = max(2, (int) ($plan?->daily_minutes ?? $user->daily_goal_minutes ?? 15));

        if ($plan && $plan->is_revision_only) {
            return [
                'daily_minutes' => $dailyMinutes,
                'hifz_minutes' => 0,
                'revision_minutes' => $dailyMinutes,
            ];
        }

        return $this->timeSplit($dailyMinutes);
    }

    /**
     * @return array{daily_minutes: int, hifz_minutes: int, revision_minutes: int}
     */
    public function timeSplit(int $dailyMinutes): array
    {
        $total = max(2, $dailyMinutes);
        $revisionMinutes = max(1, intdiv($total, 2));
        $hifzMinutes = $total - $revisionMinutes;

        return [
            'daily_minutes' => $total,
            'hifz_minutes' => $hifzMinutes,
            'revision_minutes' => $revisionMinutes,
        ];
    }

    /**
     * Estimate revision time in minutes and Medina Mushaf line reference for a schedule.
     * A fluent revision pace is ~5 Medina Mushaf lines per minute (15-line page ≈ 3 min, min 1 min).
     *
     * @return array{estimated_minutes: int, line_reference: ?string}
     */
    public function estimateScheduleEffort(RevisionSchedule $schedule): array
    {
        $ayahs = Ayah::query()
            ->where('surah_id', $schedule->surah_id)
            ->whereBetween('number_in_surah', [$schedule->start_ayah, $schedule->end_ayah])
            ->orderBy('number_in_surah')
            ->get(['page_number', 'line_start', 'line_end']);

        if ($ayahs->isEmpty()) {
            $ayahCount = max(1, ($schedule->end_ayah - $schedule->start_ayah) + 1);

            return [
                'estimated_minutes' => max(1, (int) ceil($ayahCount / 5)),
                'line_reference' => null,
            ];
        }

        $firstPage = $ayahs->first()->page_number;
        $lastPage = $ayahs->last()->page_number;
        $firstLine = $ayahs->where('page_number', $firstPage)->min('line_start');
        $lastLine = $ayahs->where('page_number', $lastPage)->max('line_end');

        if ($firstPage === $lastPage && $firstLine !== null && $lastLine !== null) {
            $lines = max(1, ($lastLine - $firstLine) + 1);
            $lineRef = $firstLine === $lastLine
                ? "Page {$firstPage}, Line {$firstLine}"
                : "Page {$firstPage}, Lines {$firstLine}–{$lastLine}";
        } else {
            $pageSpan = max(1, ($lastPage - $firstPage) + 1);
            $lines = $pageSpan * 12;
            $lineRef = "Pages {$firstPage}–{$lastPage}";
        }

        return [
            'estimated_minutes' => max(1, (int) ceil($lines / 5)),
            'line_reference' => $lineRef,
        ];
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
     * Prioritize due items, automatically select today's recommended revision
     * fitting the user's revision time budget (50% of daily commitment) and cap,
     * and spread any excess backlog over future days.
     *
     * @return array{
     *     due_today: Collection<int, RevisionSchedule>,
     *     total_overdue: int,
     *     daily_cap: int,
     *     spread_days: int,
     *     daily_minutes: int,
     *     hifz_minutes_budget: int,
     *     revision_minutes_budget: int,
     *     recommended_minutes: int
     * }
     */
    public function buildDailyQueue(User $user, ?Carbon $today = null): array
    {
        $today = ($today ?? now())->copy()->startOfDay();
        $cap = $this->dailyCapForUser($user);
        $split = $this->timeSplitForUser($user);
        $revisionBudget = $split['revision_minutes'];

        $todayLogs = RevisionLog::query()
            ->where('user_id', $user->id)
            ->whereDate('reviewed_at', $today->toDateString())
            ->get(['surah_id', 'start_ayah', 'end_ayah']);

        $completedTodayCount = $todayLogs->count();
        $completedMinutesToday = 0;
        foreach ($todayLogs as $log) {
            $tmp = new RevisionSchedule([
                'surah_id' => $log->surah_id,
                'start_ayah' => $log->start_ayah,
                'end_ayah' => $log->end_ayah,
            ]);
            $completedMinutesToday += $this->estimateScheduleEffort($tmp)['estimated_minutes'];
        }

        $remainingCap = max(0, $cap - $completedTodayCount);
        $remainingBudget = max(0, $revisionBudget - $completedMinutesToday);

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

        // If the user has already met today's revision cap/time budget, or cleared all due items today,
        // stop adding more items and mark today's revision as finished.
        if ($completedTodayCount > 0 && ($remainingCap === 0 || $remainingBudget === 0 || $sorted->isEmpty())) {
            return [
                'due_today' => collect(),
                'total_overdue' => $sorted->count(),
                'daily_cap' => $cap,
                'spread_days' => 0,
                'daily_minutes' => $split['daily_minutes'],
                'hifz_minutes_budget' => $split['hifz_minutes'],
                'revision_minutes_budget' => $revisionBudget,
                'recommended_minutes' => 0,
                'finished_today' => true,
            ];
        }

        $selected = collect();
        $usedMinutes = 0;

        foreach ($sorted as $item) {
            if ($selected->count() >= $remainingCap) {
                break;
            }
            $effort = $this->estimateScheduleEffort($item);
            $item->setAttribute('estimated_minutes', $effort['estimated_minutes']);
            $item->setAttribute('line_reference', $effort['line_reference']);

            if ($selected->isNotEmpty() && ($usedMinutes + $effort['estimated_minutes']) > $remainingBudget) {
                continue;
            }

            $selected->push($item);
            $usedMinutes += $effort['estimated_minutes'];
        }

        // Only proactively recommend upcoming memorized portions if nothing is due today
        // AND the user hasn't completed any revision yet today.
        if ($selected->isEmpty() && $completedTodayCount === 0) {
            $upcoming = RevisionSchedule::query()
                ->with('surah')
                ->where('user_id', $user->id)
                ->whereDate('due_date', '>', $today->toDateString())
                ->orderBy('due_date')
                ->limit($cap * 2)
                ->get();

            foreach ($upcoming as $item) {
                if ($selected->count() >= $remainingCap) {
                    break;
                }
                $effort = $this->estimateScheduleEffort($item);
                $item->setAttribute('estimated_minutes', $effort['estimated_minutes']);
                $item->setAttribute('line_reference', $effort['line_reference']);

                if ($selected->isNotEmpty() && ($usedMinutes + $effort['estimated_minutes']) > $remainingBudget) {
                    break;
                }

                $selected->push($item);
                $usedMinutes += $effort['estimated_minutes'];
            }
        }

        $selectedIds = $selected->pluck('id')->all();
        $overflow = $sorted->reject(fn (RevisionSchedule $s) => in_array($s->id, $selectedIds, true))->values();
        $spreadDays = $overflow->isEmpty() ? 0 : (int) ceil($overflow->count() / max(1, $selected->count()));

        if ($overflow->isNotEmpty()) {
            $batchSize = max(1, $selected->count());
            foreach ($overflow->chunk($batchSize) as $dayOffset => $batch) {
                $targetDate = $today->copy()->addDays($dayOffset + 1)->toDateString();
                $ids = $batch->pluck('id')->all();
                RevisionSchedule::query()
                    ->whereIn('id', $ids)
                    ->update(['due_date' => $targetDate]);
            }
        }

        return [
            'due_today' => $selected,
            'total_overdue' => $sorted->count(),
            'daily_cap' => $cap,
            'spread_days' => $spreadDays,
            'daily_minutes' => $split['daily_minutes'],
            'hifz_minutes_budget' => $split['hifz_minutes'],
            'revision_minutes_budget' => $revisionBudget,
            'recommended_minutes' => $usedMinutes,
            'finished_today' => false,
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
