<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

class RevisionSchedule extends Model
{
    use SoftDeletes;

    protected $fillable = [
        'user_id',
        'memorization_record_id',
        'surah_id',
        'start_ayah',
        'end_ayah',
        'category',
        'due_date',
        'interval_days',
        'ease_factor',
        'lapse_count',
        'consecutive_strong',
        'last_quality',
        'completion_status',
        'last_reviewed_at',
    ];

    protected function casts(): array
    {
        return [
            'start_ayah' => 'integer',
            'end_ayah' => 'integer',
            'due_date' => 'date',
            'interval_days' => 'integer',
            'ease_factor' => 'float',
            'lapse_count' => 'integer',
            'consecutive_strong' => 'integer',
            'last_reviewed_at' => 'datetime',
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

    public function memorizationRecord(): BelongsTo
    {
        return $this->belongsTo(MemorizationRecord::class);
    }

    public function logs(): HasMany
    {
        return $this->hasMany(RevisionLog::class);
    }
}
