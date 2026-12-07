<?php

namespace App\Http\Resources\Api\V1;

use App\Models\SalahRevision;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin SalahRevision
 */
class SalahRevisionResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'prayer' => $this->prayer,
            'type' => $this->type,
            'portion_id' => $this->portion_id,
            'surah_id' => $this->surah_id,
            'start_ayah' => $this->start_ayah,
            'end_ayah' => $this->end_ayah,
            'date' => $this->date->toDateString(),
            'surah' => new SurahResource($this->whenLoaded('surah')),
        ];
    }
}
