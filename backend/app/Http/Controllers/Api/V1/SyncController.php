<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\MemorizationRecord;
use App\Models\MemorizationSession;
use App\Models\RevisionLog;
use App\Models\RevisionSchedule;
use App\Models\SalahRevision;
use App\Services\MilestoneService;
use App\Services\RevisionEngine;
use Carbon\Carbon;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

class SyncController extends Controller
{
    public function sync(
        Request $request,
        RevisionEngine $revisionEngine,
        MilestoneService $milestoneService
    ): JsonResponse {
        $validated = $request->validate([
            'sessions' => ['sometimes', 'array'],
            'sessions.*.client_session_id' => ['required', 'string', 'max:64'],
            'sessions.*.surah_id' => ['required', 'integer', 'exists:surahs,id'],
            'sessions.*.portion_id' => ['nullable', 'integer', 'exists:portions,id'],
            'sessions.*.start_ayah' => ['required', 'integer', 'min:1'],
            'sessions.*.end_ayah' => ['required', 'integer', 'min:1'],
            'sessions.*.line_reference' => ['nullable', 'string', 'max:64'],
            'sessions.*.confirmed_attempted' => ['required', 'accepted'],
            'sessions.*.confirmed_self_tested' => ['required', 'accepted'],
            'sessions.*.recall_quality' => ['required', 'string', Rule::in(['strong', 'moderate', 'weak', 'not_memorized'])],
            'sessions.*.completed_at' => ['required', 'date'],

            'revision_logs' => ['sometimes', 'array'],
            'revision_logs.*.client_log_id' => ['required', 'string', 'max:64'],
            'revision_logs.*.revision_schedule_id' => ['nullable', 'integer', 'exists:revision_schedules,id'],
            'revision_logs.*.surah_id' => ['required', 'integer', 'exists:surahs,id'],
            'revision_logs.*.start_ayah' => ['required', 'integer', 'min:1'],
            'revision_logs.*.end_ayah' => ['required', 'integer', 'min:1'],
            'revision_logs.*.quality' => ['required', 'string', Rule::in(['strong', 'moderate', 'weak', 'not_memorized'])],
            'revision_logs.*.reviewed_at' => ['required', 'date'],

            'salah_logs' => ['sometimes', 'array'],
            'salah_logs.*.prayer' => ['required', 'string', Rule::in(['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'])],
            'salah_logs.*.type' => ['required', 'string', Rule::in(['recited_in_salah', 'recited_outside_salah', 'needs_practice'])],
            'salah_logs.*.surah_id' => ['required', 'integer', 'exists:surahs,id'],
            'salah_logs.*.start_ayah' => ['required', 'integer', 'min:1'],
            'salah_logs.*.end_ayah' => ['required', 'integer', 'min:1'],
            'salah_logs.*.date' => ['required', 'date'],
        ]);

        $user = $request->user();
        $syncedSessions = 0;
        $syncedRevisions = 0;
        $syncedSalah = 0;

        DB::transaction(function () use (
            $user,
            $validated,
            $revisionEngine,
            &$syncedSessions,
            &$syncedRevisions,
            &$syncedSalah
        ): void {
            foreach ($validated['sessions'] ?? [] as $item) {
                $existing = MemorizationSession::query()
                    ->where('user_id', $user->id)
                    ->where('client_session_id', $item['client_session_id'])
                    ->first();

                if ($existing && $existing->status === 'completed') {
                    continue;
                }

                $completedAt = Carbon::parse($item['completed_at']);
                $quality = $item['recall_quality'];
                $isNotMemorized = $quality === 'not_memorized';

                MemorizationSession::query()->updateOrCreate(
                    [
                        'user_id' => $user->id,
                        'client_session_id' => $item['client_session_id'],
                    ],
                    [
                        'surah_id' => $item['surah_id'],
                        'portion_id' => $item['portion_id'] ?? null,
                        'start_ayah' => $item['start_ayah'],
                        'end_ayah' => $item['end_ayah'],
                        'line_reference' => $item['line_reference'] ?? null,
                        'current_step' => 8,
                        'confirmed_attempted' => true,
                        'confirmed_self_tested' => true,
                        'recall_quality' => $quality,
                        'status' => 'completed',
                        'completed_at' => $completedAt,
                    ]
                );

                $record = MemorizationRecord::query()->firstOrNew([
                    'user_id' => $user->id,
                    'surah_id' => $item['surah_id'],
                    'start_ayah' => $item['start_ayah'],
                    'end_ayah' => $item['end_ayah'],
                ]);

                // Conflict rule: keep the more recent quality rating by timestamp, never lose history.
                if (! $record->exists || ! $record->last_reviewed_at || $completedAt->gte($record->last_reviewed_at)) {
                    $record->fill([
                        'status' => $isNotMemorized ? 'learning' : 'memorized',
                        'quality' => $quality,
                        'last_reviewed_at' => $completedAt,
                        'next_review_at' => $completedAt->copy()->addDays(
                            match ($quality) {
                                'strong' => 5,
                                'moderate' => 2,
                                default => 1,
                            }
                        ),
                    ]);
                }
                $record->review_count = ($record->review_count ?? 0) + 1;
                $record->save();

                if (! $isNotMemorized) {
                    $revisionEngine->syncFromMemorizationRecord($record, $quality, $completedAt);
                }
                $syncedSessions++;
            }

            foreach ($validated['revision_logs'] ?? [] as $rev) {
                $exists = RevisionLog::query()
                    ->where('user_id', $user->id)
                    ->where('client_log_id', $rev['client_log_id'])
                    ->exists();

                if ($exists) {
                    continue;
                }

                $reviewedAt = Carbon::parse($rev['reviewed_at']);
                $schedule = isset($rev['revision_schedule_id'])
                    ? RevisionSchedule::query()
                        ->where('user_id', $user->id)
                        ->find($rev['revision_schedule_id'])
                    : RevisionSchedule::query()->firstOrCreate(
                        [
                            'user_id' => $user->id,
                            'surah_id' => $rev['surah_id'],
                            'start_ayah' => $rev['start_ayah'],
                            'end_ayah' => $rev['end_ayah'],
                        ],
                        [
                            'category' => 'new_hifz',
                            'due_date' => $reviewedAt->toDateString(),
                            'interval_days' => 1,
                            'completion_status' => 'pending',
                        ]
                    );

                if (! $schedule) {
                    continue;
                }

                // Always retain both log entries; only advance schedule if this event is >= last_reviewed_at.
                if ($schedule->last_reviewed_at && $reviewedAt->lt($schedule->last_reviewed_at)) {
                    RevisionLog::create([
                        'user_id' => $user->id,
                        'revision_schedule_id' => $schedule->id,
                        'surah_id' => $schedule->surah_id,
                        'start_ayah' => $schedule->start_ayah,
                        'end_ayah' => $schedule->end_ayah,
                        'quality' => $rev['quality'],
                        'previous_interval_days' => $schedule->interval_days,
                        'new_interval_days' => $schedule->interval_days,
                        'client_log_id' => $rev['client_log_id'],
                        'reviewed_at' => $reviewedAt,
                    ]);
                } else {
                    $revisionEngine->completeRevision(
                        $schedule,
                        $rev['quality'],
                        $rev['client_log_id'],
                        $reviewedAt
                    );
                }

                $syncedRevisions++;
            }

            foreach ($validated['salah_logs'] ?? [] as $salah) {
                SalahRevision::create([
                    'user_id' => $user->id,
                    'surah_id' => $salah['surah_id'],
                    'start_ayah' => $salah['start_ayah'],
                    'end_ayah' => $salah['end_ayah'],
                    'prayer' => $salah['prayer'],
                    'type' => $salah['type'],
                    'date' => Carbon::parse($salah['date'])->toDateString(),
                ]);
                $syncedSalah++;
            }
        });

        $unlocked = $milestoneService->evaluateForUser($user);

        return response()->json([
            'synced' => [
                'sessions' => $syncedSessions,
                'revision_logs' => $syncedRevisions,
                'salah_logs' => $syncedSalah,
            ],
            'newly_unlocked_milestones' => $unlocked,
        ]);
    }
}
