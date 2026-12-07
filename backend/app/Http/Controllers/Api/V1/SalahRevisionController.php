<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\SalahLogRequest;
use App\Http\Requests\Api\V1\SalahPlanRequest;
use App\Http\Resources\Api\V1\SalahRevisionResource;
use App\Models\MemorizationRecord;
use App\Models\RevisionSchedule;
use App\Models\SalahRevision;
use App\Models\Surah;
use App\Services\RevisionEngine;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class SalahRevisionController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $today = $request->date('date')?->toDateString() ?? now()->toDateString();

        $entries = SalahRevision::query()
            ->with('surah')
            ->where('user_id', $user->id)
            ->whereDate('date', $today)
            ->get();

        $planned = $entries->where('type', 'planned')->values();
        $logs = $entries->where('type', '!=', 'planned')->values();

        return response()->json([
            'is_private' => true,
            'note' => 'Optional personal suggestions — not requirements. Never shared.',
            'suggestions' => $this->buildOptionalSuggestions($user->id),
            'planned' => SalahRevisionResource::collection($planned),
            'logs' => SalahRevisionResource::collection($logs),
        ]);
    }

    public function plan(SalahPlanRequest $request): JsonResponse
    {
        $user = $request->user();
        $validated = $request->validated();
        $date = $validated['date'] ?? now()->toDateString();

        $entry = SalahRevision::query()->updateOrCreate(
            [
                'user_id' => $user->id,
                'prayer' => $validated['prayer'],
                'type' => 'planned',
                'date' => $date,
            ],
            [
                'portion_id' => $validated['portion_id'] ?? null,
                'surah_id' => $validated['surah_id'],
                'start_ayah' => $validated['start_ayah'],
                'end_ayah' => $validated['end_ayah'],
            ]
        );

        return response()->json([
            'is_private' => true,
            'data' => new SalahRevisionResource($entry->load('surah')),
        ], 201);
    }

    public function log(SalahLogRequest $request, RevisionEngine $engine): JsonResponse
    {
        $user = $request->user();
        $validated = $request->validated();
        $date = $validated['date'] ?? now()->toDateString();

        $entry = SalahRevision::create([
            'user_id' => $user->id,
            'portion_id' => $validated['portion_id'] ?? null,
            'surah_id' => $validated['surah_id'],
            'start_ayah' => $validated['start_ayah'],
            'end_ayah' => $validated['end_ayah'],
            'prayer' => $validated['prayer'],
            'type' => $validated['type'],
            'date' => $date,
        ]);

        $updatedSchedule = $engine->applySalahFeedback(
            $user->id,
            (int) $validated['surah_id'],
            (int) $validated['start_ayah'],
            (int) $validated['end_ayah'],
            $validated['type']
        );

        return response()->json([
            'is_private' => true,
            'data' => new SalahRevisionResource($entry->load('surah')),
            'schedule_updated' => $updatedSchedule !== null,
        ], 201);
    }

    /**
     * Build optional personal suggestions per prayer without any streaks or obligations.
     *
     * @return array<string, array<string, mixed>|null>
     */
    private function buildOptionalSuggestions(int $userId): array
    {
        $memorized = MemorizationRecord::query()
            ->with('surah')
            ->where('user_id', $userId)
            ->where('status', 'memorized')
            ->whereHas('surah', fn ($q) => $q->where('number', '!=', 1))
            ->latest('updated_at')
            ->get();

        $weakSchedule = RevisionSchedule::query()
            ->with('surah')
            ->where('user_id', $userId)
            ->whereHas('surah', fn ($q) => $q->where('number', '!=', 1))
            ->where(function ($q): void {
                $q->where('lapse_count', '>=', 1)
                    ->orWhereIn('last_quality', ['weak', 'not_memorized']);
            })
            ->orderByDesc('lapse_count')
            ->first();

        $fallbackSurah = Surah::query()->where('number', 112)->first();

        $firstMem = $memorized->first();
        $secondMem = $memorized->skip(1)->first() ?? $firstMem;

        $format = function (?object $item, string $label) use ($fallbackSurah): ?array {
            if ($item && $item->surah) {
                return [
                    'surah_id' => $item->surah_id,
                    'surah_name' => $item->surah->name_transliteration,
                    'surah_name_arabic' => $item->surah->name_arabic,
                    'start_ayah' => $item->start_ayah,
                    'end_ayah' => $item->end_ayah,
                    'suggestion_label' => $label,
                ];
            }
            if ($fallbackSurah) {
                return [
                    'surah_id' => $fallbackSurah->id,
                    'surah_name' => $fallbackSurah->name_transliteration,
                    'surah_name_arabic' => $fallbackSurah->name_arabic,
                    'start_ayah' => 1,
                    'end_ayah' => $fallbackSurah->ayah_count,
                    'suggestion_label' => $label,
                ];
            }

            return null;
        };

        return [
            'fajr' => $format($firstMem, 'Optional suggestion: a memorized surah'),
            'dhuhr' => $format($secondMem, 'Optional suggestion: steady review'),
            'asr' => $format($firstMem, 'Optional suggestion: recently memorized'),
            'maghrib' => $format($secondMem, 'Optional suggestion: short memorized surah'),
            'isha' => $format($weakSchedule ?? $firstMem, 'Optional suggestion: portion needing practice'),
        ];
    }
}
