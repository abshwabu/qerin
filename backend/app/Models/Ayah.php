<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Ayah extends Model
{
    protected $fillable = [
        'surah_id',
        'number_in_surah',
        'global_number',
        'verse_key',
        'text_uthmani',
        'juz_number',
        'hizb_number',
        'rub_el_hizb_number',
        'page_number',
        'line_start',
        'line_end',
        'sajda',
    ];

    protected function casts(): array
    {
        return [
            'sajda' => 'boolean',
        ];
    }

    public function surah(): BelongsTo
    {
        return $this->belongsTo(Surah::class);
    }

    public function audios(): HasMany
    {
        return $this->hasMany(AyahAudio::class);
    }
}
