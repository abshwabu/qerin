<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\CompleteSessionRequest;
use App\Http\Resources\Api\V1\AyahResource;
use App\Http\Resources\Api\V1\MemorizationRecordResource;
use App\Http\Resources\Api\V1\MemorizationSessionResource;
use App\Http\Resources\Api\V1\SurahResource;
use App\Models\Ayah;
use App\Models\MemorizationRecord;
use App\Models\MemorizationSession;
use App\Models\Portion;
use App\Models\Surah;
use App\Services\MilestoneService;
use App\Services\RevisionEngine;
use Carbon\Carbon;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class MemorizationSessionController extends Controller
{
    public function today(Request $request): JsonResponse
    {
        $user = $request->user();

        $inProgress = MemorizationSession::query()
            ->with('surah')
            ->where('user_id', $user->id)
            ->where('status', 'in_progress')
            ->latest('updated_at')
            ->first();

        if ($inProgress) {
            $ayahs = Ayah::query()
                ->where('surah_id', $inProgress->surah_id)
                ->whereBetween('number_in_surah', [$inProgress->start_ayah, $inProgress->end_ayah])
                ->orderBy('number_in_surah')
                ->get();

            return response()->json([
                'mode' => 'resume',
                'session' => new MemorizationSessionResource($inProgress),
                'surah' => new SurahResource($inProgress->surah),
                'start_ayah' => $inProgress->start_ayah,
                'end_ayah' => $inProgress->end_ayah,
                'line_reference' => $inProgress->line_reference,
                'ayahs' => AyahResource::collection($ayahs),
            ]);
        }

        $dateParam = $request->query('date');
        $tzOffsetMinutes = (int) $request->query('tz_offset_minutes', 0);

        if (is_string($dateParam) && preg_match('/^\d{4}-\d{2}-\d{2}$/', $dateParam)) {
            $localStartUtc = Carbon::parse($dateParam, 'UTC')->startOfDay()->subMinutes($tzOffsetMinutes);
            $localEndUtc = $localStartUtc->copy()->addDay();
            $completedToday = MemorizationSession::query()
                ->where('user_id', $user->id)
                ->where('status', 'completed')
                ->where('recall_quality', '!=', 'not_memorized')
                ->whereBetween('completed_at', [$localStartUtc, $localEndUtc])
                ->exists();
        } else {
            $completedToday = MemorizationSession::query()
                ->where('user_id', $user->id)
                ->where('status', 'completed')
                ->where('recall_quality', '!=', 'not_memorized')
                ->whereDate('completed_at', Carbon::today())
                ->exists();
        }

        if ($completedToday) {
            return response()->json([
                'mode' => 'completed_today',
                'completed_today' => true,
                'session' => null,
                'surah' => null,
                'start_ayah' => null,
                'end_ayah' => null,
                'line_reference' => null,
                'ayahs' => [],
            ]);
        }

        // If user marked a portion as "not_memorized" (status: learning), keep it as today's target.
        $pendingRecord = MemorizationRecord::query()
            ->with('surah')
            ->where('user_id', $user->id)
            ->where('status', 'learning')
            ->oldest('updated_at')
            ->first();

        if ($pendingRecord) {
            $ayahs = Ayah::query()
                ->where('surah_id', $pendingRecord->surah_id)
                ->whereBetween('number_in_surah', [$pendingRecord->start_ayah, $pendingRecord->end_ayah])
                ->orderBy('number_in_surah')
                ->get();

            $lineRef = $this->formatLineReferenceFromAyahs($ayahs);

            return response()->json([
                'mode' => 'retry',
                'session' => null,
                'surah' => new SurahResource($pendingRecord->surah),
                'start_ayah' => $pendingRecord->start_ayah,
                'end_ayah' => $pendingRecord->end_ayah,
                'line_reference' => $lineRef,
                'ayahs' => AyahResource::collection($ayahs),
            ]);
        }

        // Otherwise pick next unmemorized portion along the user's HifzPlan pathway.
        $plan = $user->activeHifzPlan()->first();
        $pathwayIds = $plan?->pathway_surah_ids ?? [];
        $memorizedRecordsBySurah = MemorizationRecord::query()
            ->where('user_id', $user->id)
            ->where('status', 'memorized')
            ->get(['surah_id', 'start_ayah', 'end_ayah'])
            ->groupBy('surah_id');

        $portion = null;
        foreach ($pathwayIds as $surahId) {
            $surahRecords = $memorizedRecordsBySurah->get($surahId, collect());
            $candidates = Portion::query()
                ->with('surah')
                ->where('surah_id', $surahId)
                ->orderBy('sequence_order')
                ->get();

            $nextPortion = $candidates->first(function (Portion $candidate) use ($surahRecords): bool {
                return ! $surahRecords->contains(function (MemorizationRecord $record) use ($candidate): bool {
                    return $record->start_ayah <= $candidate->start_ayah
                        && $record->end_ayah >= $candidate->end_ayah;
                });
            });

            if ($nextPortion !== null) {
                $portion = $nextPortion;
                break;
            }
        }

        if ($portion === null) {
            $fallbackSurahId = $pathwayIds[0] ?? Surah::query()->where('number', 112)->value('id');
            $portion = Portion::query()
                ->with('surah')
                ->where('surah_id', $fallbackSurahId)
                ->orderBy('sequence_order')
                ->first();
        }

        $ayahs = $portion
            ? Ayah::query()
                ->where('surah_id', $portion->surah_id)
                ->whereBetween('number_in_surah', [$portion->start_ayah, $portion->end_ayah])
                ->orderBy('number_in_surah')
                ->get()
            : collect();

        return response()->json([
            'mode' => 'new',
            'session' => null,
            'portion_id' => $portion?->id,
            'surah' => $portion ? new SurahResource($portion->surah) : null,
            'start_ayah' => $portion?->start_ayah ?? 1,
            'end_ayah' => $portion?->end_ayah ?? 1,
            'line_reference' => $portion?->line_reference,
            'ayahs' => AyahResource::collection($ayahs),
        ]);
    }

    public function complete(CompleteSessionRequest $request): JsonResponse
    {
        $user = $request->user();
        $validated = $request->validated();

        $existing = MemorizationSession::query()
            ->where('user_id', $user->id)
            ->where('client_session_id', $validated['client_session_id'])
            ->where('status', 'completed')
            ->first();

        if ($existing) {
            $record = MemorizationRecord::query()
                ->where('user_id', $user->id)
                ->where('surah_id', $existing->surah_id)
                ->where('start_ayah', $existing->start_ayah)
                ->where('end_ayah', $existing->end_ayah)
                ->first();

            return response()->json([
                'session' => new MemorizationSessionResource($existing),
                'record' => $record ? new MemorizationRecordResource($record) : null,
                'duplicate' => true,
            ]);
        }

        [$session, $record] = DB::transaction(function () use ($user, $validated): array {
            $completedAt = isset($validated['completed_at'])
                ? Carbon::parse($validated['completed_at'])
                : now();

            $session = MemorizationSession::query()->updateOrCreate(
                [
                    'user_id' => $user->id,
                    'client_session_id' => $validated['client_session_id'],
                ],
                [
                    'surah_id' => $validated['surah_id'],
                    'portion_id' => $validated['portion_id'] ?? null,
                    'start_ayah' => $validated['start_ayah'],
                    'end_ayah' => $validated['end_ayah'],
                    'line_reference' => $validated['line_reference'] ?? null,
                    'current_step' => 8,
                    'checklist_state' => $validated['checklist_state'] ?? null,
                    'confirmed_attempted' => true,
                    'confirmed_self_tested' => true,
                    'recall_quality' => $validated['recall_quality'],
                    'status' => 'completed',
                    'completed_at' => $completedAt,
                ]
            );

            $quality = $validated['recall_quality'];
            $isNotMemorized = $quality === 'not_memorized';

            $nextReviewAt = match ($quality) {
                'strong' => $completedAt->copy()->addDays(5),
                'moderate' => $completedAt->copy()->addDays(2),
                default => $completedAt->copy()->addDay(),
            };

            $record = MemorizationRecord::query()->updateOrCreate(
                [
                    'user_id' => $user->id,
                    'surah_id' => $validated['surah_id'],
                    'start_ayah' => $validated['start_ayah'],
                    'end_ayah' => $validated['end_ayah'],
                ],
                [
                    'status' => $isNotMemorized ? 'learning' : 'memorized',
                    'quality' => $quality,
                    'last_reviewed_at' => $completedAt,
                    'next_review_at' => $nextReviewAt,
                ]
            );

            $record->increment('review_count');

            if (! $isNotMemorized) {
                app(RevisionEngine::class)->syncFromMemorizationRecord($record, $quality, $completedAt);
            }

            return [$session, $record->fresh()];
        });

        $unlockedMilestones = app(MilestoneService::class)->evaluateForUser($user);

        return response()->json([
            'session' => new MemorizationSessionResource($session),
            'record' => new MemorizationRecordResource($record),
            'newly_unlocked_milestones' => $unlockedMilestones,
            'duplicate' => false,
        ], 201);
    }

    /**
     * Build a canonical Medina Mushaf line reference (e.g. "Page 604, Lines 3–4")
     * from a collection of ayahs.
     *
     * @param  \Illuminate\Support\Collection<int, Ayah>  $ayahs
     */
    private function formatLineReferenceFromAyahs($ayahs): ?string
    {
        if ($ayahs->isEmpty()) {
            return null;
        }

        $first = $ayahs->first();
        $page = $first->page_number;
        $samePageAyahs = $ayahs->where('page_number', $page);
        $startLine = $samePageAyahs->min('line_start');
        $endLine = $samePageAyahs->max('line_end');

        if ($startLine === null || $endLine === null) {
            return null;
        }

        return $startLine === $endLine
            ? "Page {$page}, Line {$startLine}"
            : "Page {$page}, Lines {$startLine}–{$endLine}";
    }
}
