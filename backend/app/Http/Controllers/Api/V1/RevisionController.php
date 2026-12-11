<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\CompleteRevisionRequest;
use App\Http\Resources\Api\V1\RevisionScheduleResource;
use App\Models\RevisionLog;
use App\Models\RevisionSchedule;
use App\Services\MilestoneService;
use App\Services\RevisionEngine;
use Carbon\Carbon;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;

class RevisionController extends Controller
{
    public function dashboard(Request $request, RevisionEngine $engine): JsonResponse
    {
        $user = $request->user();
        $today = now()->startOfDay();

        $queue = $engine->buildDailyQueue($user, $today);

        $allSchedules = RevisionSchedule::query()
            ->with('surah')
            ->where('user_id', $user->id)
            ->get();

        $weakPortions = $allSchedules->filter(
            fn (RevisionSchedule $s) => $s->lapse_count >= 1 || in_array($s->last_quality, ['weak', 'not_memorized'], true)
        )->values();

        $recentlyMemorized = $allSchedules->filter(
            fn (RevisionSchedule $s) => in_array($s->category, ['new_hifz', 'recent_revision'], true)
        )->values();

        $longTerm = $allSchedules->filter(
            fn (RevisionSchedule $s) => $s->category === 'long_term_revision'
        )->values();

        $completedToday = RevisionLog::query()
            ->where('user_id', $user->id)
            ->whereDate('reviewed_at', $today->toDateString())
            ->count();

        return response()->json([
            'due_today' => RevisionScheduleResource::collection($queue['due_today']),
            'weak_portions' => RevisionScheduleResource::collection($weakPortions),
            'recently_memorized' => RevisionScheduleResource::collection($recentlyMemorized),
            'long_term' => RevisionScheduleResource::collection($longTerm),
            'summary' => [
                'total_scheduled' => $allSchedules->count(),
                'due_today_count' => $queue['due_today']->count(),
                'total_overdue_count' => $queue['total_overdue'],
                'completed_today_count' => $completedToday,
                'daily_cap' => $queue['daily_cap'],
                'backlog_spread_days' => $queue['spread_days'],
                'daily_minutes' => $queue['daily_minutes'],
                'hifz_minutes_budget' => $queue['hifz_minutes_budget'],
                'revision_minutes_budget' => $queue['revision_minutes_budget'],
                'recommended_minutes' => $queue['recommended_minutes'],
                'finished_today' => $queue['finished_today'],
            ],
        ]);
    }

    public function complete(
        CompleteRevisionRequest $request,
        RevisionSchedule $schedule,
        RevisionEngine $engine
    ): JsonResponse {
        Gate::authorize('update', $schedule);

        $validated = $request->validated();
        $reviewedAt = isset($validated['reviewed_at'])
            ? Carbon::parse($validated['reviewed_at'])
            : now();

        $updated = $engine->completeRevision(
            $schedule,
            $validated['quality'],
            $validated['client_log_id'] ?? null,
            $reviewedAt
        );

        $unlocked = app(MilestoneService::class)->evaluateForUser($request->user());

        return response()->json([
            'data' => new RevisionScheduleResource($updated),
            'newly_unlocked_milestones' => $unlocked,
        ]);
    }
}
