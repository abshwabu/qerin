<?php

namespace App\Services;

use App\Models\HifzPlan;
use App\Models\MemorizationRecord;
use App\Models\Surah;
use App\Models\User;
use Illuminate\Support\Facades\DB;

class HifzPlanGenerator
{
    /**
     * Default beginner-friendly Juz Amma pathway (by surah number).
     *
     * @var list<int>
     */
    public const DEFAULT_PATHWAY_NUMBERS = [
        112, 113, 114, // Al-Ikhlas, Al-Falaq, An-Nas
        108, 103, 106, // Al-Kawthar, Al-Asr, Quraysh
        109, 107, 105, // Al-Kafirun, Al-Ma'un, Al-Fil
        104, 102, 101, // Al-Humazah, At-Takathur, Al-Qari'ah
        111, 110, 100, 99, 98, 97, 96, 95, 94, 93, 92, 91, 90, 89, 88, 87, 86, 85, 84, 83, 82, 81, 80, 79, 78,
    ];

    /**
     * Generate a HifzPlan and record any already-memorized surahs.
     *
     * @param  array<string, mixed>  $data
     */
    public function createFromOnboarding(User $user, array $data): HifzPlan
    {
        return DB::transaction(function () use ($user, $data): HifzPlan {
            $memorizedSurahIds = array_values(array_unique(array_map('intval', $data['memorized_surah_ids'] ?? [])));
            $startingSurahId = isset($data['starting_surah_id']) ? (int) $data['starting_surah_id'] : null;
            $revisionPreference = (string) ($data['revision_preference'] ?? 'balanced');

            $reviewDelayDays = match ($revisionPreference) {
                'light' => 3,
                'intensive' => 1,
                default => 2,
            };

            if ($memorizedSurahIds !== []) {
                $revisionEngine = app(RevisionEngine::class);
                $surahs = Surah::query()->whereIn('id', $memorizedSurahIds)->get();
                foreach ($surahs as $surah) {
                    $record = MemorizationRecord::query()->firstOrCreate(
                        [
                            'user_id' => $user->id,
                            'surah_id' => $surah->id,
                            'start_ayah' => 1,
                            'end_ayah' => $surah->ayah_count,
                        ],
                        [
                            'status' => 'memorized',
                            'quality' => 'moderate',
                            'next_review_at' => now()->addDays($reviewDelayDays),
                            'review_count' => 0,
                        ]
                    );
                    $revisionEngine->syncFromMemorizationRecord($record, 'moderate');
                }
            }

            $pathwayIds = $this->buildPathway($memorizedSurahIds, $startingSurahId);

            HifzPlan::query()
                ->where('user_id', $user->id)
                ->where('is_active', true)
                ->update(['is_active' => false]);

            $isRevisionOnly = (bool) ($data['is_revision_only'] ?? false)
                || count($memorizedSurahIds) >= 114;
            $dailyPages = $isRevisionOnly
                ? max(1, (int) ($data['daily_pages'] ?? 5))
                : (isset($data['daily_pages']) ? (int) $data['daily_pages'] : null);

            $plan = HifzPlan::create([
                'user_id' => $user->id,
                'level' => $data['level'],
                'has_teacher' => (bool) ($data['has_teacher'] ?? false),
                'social_mode' => $data['social_mode'] ?? 'independent',
                'daily_minutes' => (int) ($data['daily_minutes'] ?? 15),
                'daily_lines' => (int) ($data['daily_lines'] ?? 3),
                'is_revision_only' => $isRevisionOnly,
                'daily_pages' => $dailyPages,
                'session_time' => $data['session_time'] ?? 'fajr',
                'custom_session_time' => $data['custom_session_time'] ?? null,
                'revision_preference' => $revisionPreference,
                'starting_surah_id' => $isRevisionOnly ? null : ($startingSurahId ?? ($pathwayIds[0] ?? null)),
                'pathway_surah_ids' => $isRevisionOnly ? [] : $pathwayIds,
                'is_active' => true,
            ]);

            $user->update([
                'level' => $data['level'],
                'daily_goal_minutes' => (int) ($data['daily_minutes'] ?? 15),
                'onboarding_completed_at' => $user->onboarding_completed_at ?? now(),
            ]);

            return $plan;
        });
    }

    /**
     * Build ordered surah IDs for the memorization pathway, excluding already-memorized surahs.
     *
     * @param  list<int>  $memorizedSurahIds
     * @return list<int>
     */
    public function buildPathway(array $memorizedSurahIds, ?int $startingSurahId = null): array
    {
        $surahIdByNumber = Surah::query()->pluck('id', 'number')->all();

        $orderedIds = [];

        if ($startingSurahId !== null) {
            $startSurah = Surah::query()->find($startingSurahId);
            if ($startSurah) {
                $orderedIds[] = $startSurah->id;
                for ($n = $startSurah->number + 1; $n <= 114; $n++) {
                    if (isset($surahIdByNumber[$n])) {
                        $orderedIds[] = $surahIdByNumber[$n];
                    }
                }
            }
        }

        foreach (self::DEFAULT_PATHWAY_NUMBERS as $number) {
            if (isset($surahIdByNumber[$number])) {
                $orderedIds[] = $surahIdByNumber[$number];
            }
        }

        $orderedIds = array_values(array_unique($orderedIds));

        return array_values(array_filter(
            $orderedIds,
            fn (int $id) => ! in_array($id, $memorizedSurahIds, true)
        ));
    }
}
