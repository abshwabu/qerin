<?php

namespace App\Services;

use App\Models\MemorizationSession;
use App\Models\RestPeriod;
use App\Models\RevisionLog;
use App\Models\User;
use Carbon\Carbon;

class RecoveryService
{
    public const RECOVERY_MESSAGE = "You missed a session. That is okay. Let's take a small step today.";

    /**
     * @return array{needs_recovery: bool, missed_days: int, message: string|null, on_rest: bool, rest_ends_at: string|null}
     */
    public function statusForUser(User $user, ?Carbon $today = null): array
    {
        $today = ($today ?? now())->copy()->startOfDay();

        $activeRest = RestPeriod::query()
            ->where('user_id', $user->id)
            ->where('is_active', true)
            ->whereDate('starts_at', '<=', $today->toDateString())
            ->whereDate('ends_at', '>=', $today->toDateString())
            ->latest('ends_at')
            ->first();

        if ($activeRest) {
            return [
                'needs_recovery' => false,
                'missed_days' => 0,
                'message' => null,
                'on_rest' => true,
                'rest_ends_at' => $activeRest->ends_at->toDateString(),
            ];
        }

        $lastSession = MemorizationSession::query()
            ->where('user_id', $user->id)
            ->where('status', 'completed')
            ->max('completed_at');

        $lastRevision = RevisionLog::query()
            ->where('user_id', $user->id)
            ->max('reviewed_at');

        $candidates = array_filter([
            $lastSession ? Carbon::parse($lastSession) : null,
            $lastRevision ? Carbon::parse($lastRevision) : null,
            $user->onboarding_completed_at,
        ]);

        if ($candidates === []) {
            return [
                'needs_recovery' => false,
                'missed_days' => 0,
                'message' => null,
                'on_rest' => false,
                'rest_ends_at' => null,
            ];
        }

        usort($candidates, fn (Carbon $a, Carbon $b) => $b->timestamp <=> $a->timestamp);
        $lastActivity = $candidates[0]->copy()->startOfDay();

        $daysSince = (int) $lastActivity->diffInDays($today);
        if ($daysSince >= 2) {
            return [
                'needs_recovery' => true,
                'missed_days' => $daysSince - 1,
                'message' => self::RECOVERY_MESSAGE,
                'on_rest' => false,
                'rest_ends_at' => null,
            ];
        }

        return [
            'needs_recovery' => false,
            'missed_days' => 0,
            'message' => null,
            'on_rest' => false,
            'rest_ends_at' => null,
        ];
    }

    public function startRestPeriod(User $user, int $days, ?string $reason = null, ?Carbon $today = null): RestPeriod
    {
        $today = ($today ?? now())->copy()->startOfDay();

        RestPeriod::query()
            ->where('user_id', $user->id)
            ->where('is_active', true)
            ->update(['is_active' => false]);

        return RestPeriod::create([
            'user_id' => $user->id,
            'starts_at' => $today->toDateString(),
            'ends_at' => $today->copy()->addDays($days)->toDateString(),
            'reason' => $reason,
            'is_active' => true,
        ]);
    }
}
