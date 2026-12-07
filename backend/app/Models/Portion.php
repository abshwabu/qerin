<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Portion extends Model
{
    protected $fillable = [
        'surah_id',
        'start_ayah',
        'end_ayah',
        'line_reference',
        'page_number',
        'line_count',
        'sequence_order',
    ];

    public function surah(): BelongsTo
    {
        return $this->belongsTo(Surah::class);
    }
}
