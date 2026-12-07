<?php

namespace App\Http\Resources\Api\V1;

use App\Models\Portion;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin Portion
 */
class PortionResource extends JsonResource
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
            'line_reference' => $this->line_reference,
            'page_number' => $this->page_number,
            'line_count' => $this->line_count,
            'sequence_order' => $this->sequence_order,
            'surah' => new SurahResource($this->whenLoaded('surah')),
        ];
    }
}
