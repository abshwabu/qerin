<?php

namespace App\Http\Resources\Api\V1;

use App\Models\HifzPlan;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin HifzPlan
 */
class HifzPlanResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'level' => $this->level,
            'has_teacher' => $this->has_teacher,
            'social_mode' => $this->social_mode,
            'daily_minutes' => $this->daily_minutes,
            'daily_lines' => $this->daily_lines,
            'is_revision_only' => (bool) $this->is_revision_only,
            'daily_pages' => $this->daily_pages,
            'session_time' => $this->session_time,
            'custom_session_time' => $this->custom_session_time,
            'revision_preference' => $this->revision_preference,
            'starting_surah_id' => $this->starting_surah_id,
            'pathway_surah_ids' => $this->pathway_surah_ids,
            'is_active' => $this->is_active,
        ];
    }
}
