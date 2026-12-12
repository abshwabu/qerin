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
use App\Models\MushafLine;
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

        // Otherwise pick next unmemorized Medina Mushaf line slice along the user's HifzPlan pathway,
        // calculated strictly by Medina Mushaf line numbers matching the user's daily_lines commitment.
        $plan = $user->activeHifzPlan()->first();
        $targetLines = max(1, (int) ($plan?->daily_lines ?? 3));
        $pathwayIds = $plan?->pathway_surah_ids ?? [];
        if ($pathwayIds === []) {
            $fallbackId = Surah::query()->where('number', 112)->value('id');
            if ($fallbackId !== null) {
                $pathwayIds = [$fallbackId];
            }
        }

        $memorizedRecordsBySurah = MemorizationRecord::query()
            ->where('user_id', $user->id)
            ->where('status', 'memorized')
            ->get(['surah_id', 'start_ayah', 'end_ayah'])
            ->groupBy('surah_id');

        $completedSessionsBySurah = MemorizationSession::query()
            ->where('user_id', $user->id)
            ->where('status', 'completed')
            ->where('recall_quality', '!=', 'not_memorized')
            ->get(['surah_id', 'line_reference'])
            ->groupBy('surah_id');

        $targetSurah = null;
        $startAyah = 1;
        $endAyah = 1;
        $lineReference = null;
        $lineCount = 0;

        foreach ($pathwayIds as $surahId) {
            $mushafLines = MushafLine::query()
                ->where('surah_id', $surahId)
                ->orderBy('page_number')
                ->orderBy('line_number')
                ->get();

            if ($mushafLines->isEmpty()) {
                continue;
            }

            $surahRecords = $memorizedRecordsBySurah->get($surahId, collect());
            $surahSessions = $completedSessionsBySurah->get($surahId, collect());

            $coveredLineKeys = $this->extractCoveredLineKeys($surahSessions);
            $surahAyahCount = (int) Surah::query()->where('id', $surahId)->value('ayah_count');

            // If user already memorized the entire surah (e.g. during onboarding), skip it.
            $fullyMemorized = $surahRecords->contains(
                fn (MemorizationRecord $r) => $r->start_ayah <= 1 && $r->end_ayah >= $surahAyahCount
            );
            if ($fullyMemorized) {
                continue;
            }

            $uncovered = $mushafLines->filter(function (MushafLine $line) use ($coveredLineKeys, $surahRecords): bool {
                $key = "{$line->page_number}:{$line->line_number}";
                if (isset($coveredLineKeys[$key])) {
                    return false;
                }

                // Only fall back to ayah-range records when no line_reference sessions exist for this surah.
                if ($coveredLineKeys === []) {
                    foreach ($surahRecords as $record) {
                        if ($record->start_ayah <= $line->start_ayah_number
                            && $record->end_ayah >= $line->end_ayah_number) {
                            return false;
                        }
                    }
                }

                return true;
            })->values();

            if ($uncovered->isEmpty()) {
                continue;
            }

            $firstUncovered = $uncovered->first();
            $firstPage = $firstUncovered->page_number;
            $slice = $uncovered
                ->takeWhile(fn (MushafLine $l) => $l->page_number === $firstPage)
                ->take($targetLines)
                ->values();

            // If the previous session's last line on this page cut an ayah in half
            // (same ayah continues onto today's first uncovered line), include that
            // previous line as +1 so the user gets the full ayah plus their chosen line count.
            $firstUncoveredIdx = $mushafLines->search(
                fn (MushafLine $l) => $l->id === $firstUncovered->id
            );
            if ($firstUncoveredIdx !== false && $firstUncoveredIdx > 0) {
                $prevLine = $mushafLines[$firstUncoveredIdx - 1];
                if ($prevLine->page_number === $firstPage
                    && $prevLine->end_ayah_number === $firstUncovered->start_ayah_number) {
                    $slice = collect([$prevLine])->merge($slice)->values();
                }
            }

            $startLineNum = $slice->first()->line_number;
            $endLineNum = $slice->last()->line_number;
            $lineCount = $slice->count();
            $lineReference = $startLineNum === $endLineNum
                ? "Page {$firstPage}, Line {$startLineNum}"
                : "Page {$firstPage}, Lines {$startLineNum}–{$endLineNum}";
            $startAyah = (int) $slice->min('start_ayah_number');
            $endAyah = (int) $slice->max('end_ayah_number');
            $targetSurah = Surah::query()->find($surahId);
            break;
        }

        if ($targetSurah === null) {
            $fallbackSurahId = $pathwayIds[0] ?? Surah::query()->where('number', 112)->value('id');
            $targetSurah = Surah::query()->find($fallbackSurahId);
            $firstLines = $targetSurah
                ? MushafLine::query()
                    ->where('surah_id', $targetSurah->id)
                    ->orderBy('page_number')
                    ->orderBy('line_number')
                    ->get()
                : collect();
            if ($firstLines->isNotEmpty()) {
                $firstPage = $firstLines->first()->page_number;
                $slice = $firstLines
                    ->takeWhile(fn (MushafLine $l) => $l->page_number === $firstPage)
                    ->take($targetLines)
                    ->values();
                $startLineNum = $slice->first()->line_number;
                $endLineNum = $slice->last()->line_number;
                $lineCount = $slice->count();
                $lineReference = $startLineNum === $endLineNum
                    ? "Page {$firstPage}, Line {$startLineNum}"
                    : "Page {$firstPage}, Lines {$startLineNum}–{$endLineNum}";
                $startAyah = (int) $slice->min('start_ayah_number');
                $endAyah = (int) $slice->max('end_ayah_number');
            }
        }

        $ayahs = $targetSurah
            ? Ayah::query()
                ->where('surah_id', $targetSurah->id)
                ->whereBetween('number_in_surah', [$startAyah, $endAyah])
                ->orderBy('number_in_surah')
                ->get()
            : collect();

        return response()->json([
            'mode' => 'new',
            'session' => null,
            'portion_id' => null,
            'surah' => $targetSurah ? new SurahResource($targetSurah) : null,
            'start_ayah' => $startAyah,
            'end_ayah' => $endAyah,
            'line_reference' => $lineReference,
            'line_count' => $lineCount,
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
     * Extract covered "page:line" keys from completed session line references
     * (e.g. "Page 3, Lines 1–5" -> ["3:1", "3:2", "3:3", "3:4", "3:5"]).
     *
     * @param  \Illuminate\Support\Collection<int, MemorizationSession>  $sessions
     * @return array<string, true>
     */
    private function extractCoveredLineKeys($sessions): array
    {
        $covered = [];
        foreach ($sessions as $session) {
            $raw = trim((string) ($session->line_reference ?? ''));
            if ($raw === '') {
                continue;
            }
            if (preg_match('/^Page\s+(\d+),\s*Lines?\s+(\d+)[–-](\d+)$/iu', $raw, $m)) {
                $page = (int) $m[1];
                $start = (int) $m[2];
                $end = (int) $m[3];
                for ($ln = $start; $ln <= $end; $ln++) {
                    $covered["{$page}:{$ln}"] = true;
                }
            } elseif (preg_match('/^Page\s+(\d+),\s*Line\s+(\d+)$/iu', $raw, $m)) {
                $page = (int) $m[1];
                $ln = (int) $m[2];
                $covered["{$page}:{$ln}"] = true;
            }
        }

        return $covered;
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
