<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

class SalahRevision extends Model
{
    use SoftDeletes;

    protected $fillable = [
        'user_id',
        'portion_id',
        'surah_id',
        'start_ayah',
        'end_ayah',
        'prayer',
        'type',
        'date',
    ];

    protected function casts(): array
    {
        return [
            'start_ayah' => 'integer',
            'end_ayah' => 'integer',
            'date' => 'date',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function surah(): BelongsTo
    {
        return $this->belongsTo(Surah::class);
    }

    public function portion(): BelongsTo
    {
        return $this->belongsTo(Portion::class);
    }
}
