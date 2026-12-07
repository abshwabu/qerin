<?php

namespace App\Http\Resources\Api\V1;

use App\Models\MemorizationSession;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin MemorizationSession
 */
class MemorizationSessionResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'client_session_id' => $this->client_session_id,
            'surah_id' => $this->surah_id,
            'portion_id' => $this->portion_id,
            'start_ayah' => $this->start_ayah,
            'end_ayah' => $this->end_ayah,
            'line_reference' => $this->line_reference,
            'current_step' => $this->current_step,
            'checklist_state' => $this->checklist_state,
            'confirmed_attempted' => $this->confirmed_attempted,
            'confirmed_self_tested' => $this->confirmed_self_tested,
            'recall_quality' => $this->recall_quality,
            'status' => $this->status,
            'completed_at' => $this->completed_at?->toIso8601String(),
            'surah' => new SurahResource($this->whenLoaded('surah')),
        ];
    }
}
