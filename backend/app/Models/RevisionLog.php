<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

class RevisionLog extends Model
{
    use SoftDeletes;

    protected $fillable = [
        'user_id',
        'revision_schedule_id',
        'surah_id',
        'start_ayah',
        'end_ayah',
        'quality',
        'previous_interval_days',
        'new_interval_days',
        'client_log_id',
        'reviewed_at',
    ];

    protected function casts(): array
    {
        return [
            'start_ayah' => 'integer',
            'end_ayah' => 'integer',
            'previous_interval_days' => 'integer',
            'new_interval_days' => 'integer',
            'reviewed_at' => 'datetime',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function schedule(): BelongsTo
    {
        return $this->belongsTo(RevisionSchedule::class, 'revision_schedule_id');
    }

    public function surah(): BelongsTo
    {
        return $this->belongsTo(Surah::class);
    }
}
