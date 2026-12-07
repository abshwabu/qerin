<?php

namespace App\Http\Resources\Api\V1;

use App\Models\MemorizationRecord;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin MemorizationRecord
 */
class MemorizationRecordResource extends JsonResource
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
            'status' => $this->status,
            'quality' => $this->quality,
            'next_review_at' => $this->next_review_at?->toIso8601String(),
            'last_reviewed_at' => $this->last_reviewed_at?->toIso8601String(),
            'review_count' => $this->review_count,
            'surah' => new SurahResource($this->whenLoaded('surah')),
        ];
    }
}
