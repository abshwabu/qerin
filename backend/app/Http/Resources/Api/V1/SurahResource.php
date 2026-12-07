<?php

namespace App\Http\Resources\Api\V1;

use App\Models\Surah;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin Surah
 */
class SurahResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'number' => $this->number,
            'name_arabic' => $this->name_arabic,
            'name_english' => $this->name_english,
            'name_transliteration' => $this->name_transliteration,
            'revelation_place' => $this->revelation_place,
            'ayah_count' => $this->ayah_count,
            'page_start' => $this->page_start,
            'page_end' => $this->page_end,
        ];
    }
}
