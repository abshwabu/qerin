<?php

namespace App\Http\Resources\Api\V1;

use App\Models\Ayah;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin Ayah
 */
class AyahResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'surah_id' => $this->surah_id,
            'number_in_surah' => $this->number_in_surah,
            'global_number' => $this->global_number,
            'verse_key' => $this->verse_key,
            'text_uthmani' => $this->text_uthmani,
            'juz_number' => $this->juz_number,
            'hizb_number' => $this->hizb_number,
            'rub_el_hizb_number' => $this->rub_el_hizb_number,
            'page_number' => $this->page_number,
            'line_start' => $this->line_start,
            'line_end' => $this->line_end,
            'sajda' => $this->sajda,
            'audio_url' => $this->whenLoaded('audios', function () {
                return $this->audios->first()?->audio_url;
            }),
        ];
    }
}
