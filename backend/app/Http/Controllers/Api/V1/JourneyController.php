<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\MemorizationSession;
use App\Models\Milestone;
use App\Models\RevisionLog;
use App\Services\MilestoneService;
use App\Services\RecoveryService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class JourneyController extends Controller
{
    public function index(
        Request $request,
        MilestoneService $milestoneService,
        RecoveryService $recoveryService
    ): JsonResponse {
        $user = $request->user();

        $milestoneService->evaluateForUser($user);

        $totals = $milestoneService->computeTotals($user);
        $surahMap = $milestoneService->buildSurahMap($user);
        $recovery = $recoveryService->statusForUser($user);

        $milestones = Milestone::query()
            ->where('user_id', $user->id)
            ->orderByDesc('unlocked_at')
            ->get(['id', 'key', 'category', 'title', 'description', 'unlocked_at']);

        $revisionHistory = RevisionLog::query()
            ->with('surah:id,number,name_transliteration,name_arabic')
            ->where('user_id', $user->id)
            ->latest('reviewed_at')
            ->limit(20)
            ->get();

        $sessionDates = MemorizationSession::query()
            ->where('user_id', $user->id)
            ->where('status', 'completed')
            ->whereNotNull('completed_at')
            ->pluck('completed_at')
            ->map(fn ($dt) => $dt->toDateString());

        $revisionDates = RevisionLog::query()
            ->where('user_id', $user->id)
            ->pluck('reviewed_at')
            ->map(fn ($dt) => $dt->toDateString());

        $consistencyDates = $sessionDates
            ->merge($revisionDates)
            ->unique()
            ->sortDesc()
            ->values()
            ->take(30);

        return response()->json([
            'totals' => $totals,
            'surah_map' => $surahMap,
            'milestones' => $milestones,
            'revision_history' => $revisionHistory,
            'consistency_history' => $consistencyDates,
            'recovery' => $recovery,
        ]);
    }
}
