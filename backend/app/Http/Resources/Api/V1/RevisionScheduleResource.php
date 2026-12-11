<?php

namespace App\Http\Resources\Api\V1;

use App\Models\RevisionSchedule;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin RevisionSchedule
 */
class RevisionScheduleResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'surah_id' => $this->surah_id,
            'start_ayah' => $this->start_ayah,
            'end_ayah' => $this->end_ayah,
            'category' => $this->category,
            'due_date' => $this->due_date->toDateString(),
            'interval_days' => $this->interval_days,
            'ease_factor' => $this->ease_factor,
            'lapse_count' => $this->lapse_count,
            'last_quality' => $this->last_quality,
            'completion_status' => $this->completion_status,
            'last_reviewed_at' => $this->last_reviewed_at?->toIso8601String(),
            'estimated_minutes' => (int) ($this->getAttribute('estimated_minutes') ?? 1),
            'line_reference' => $this->getAttribute('line_reference'),
            'surah' => new SurahResource($this->whenLoaded('surah')),
        ];
    }
}
