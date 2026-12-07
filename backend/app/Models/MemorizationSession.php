<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

class MemorizationSession extends Model
{
    use SoftDeletes;

    protected $fillable = [
        'user_id',
        'surah_id',
        'portion_id',
        'start_ayah',
        'end_ayah',
        'line_reference',
        'current_step',
        'checklist_state',
        'confirmed_attempted',
        'confirmed_self_tested',
        'recall_quality',
        'status',
        'client_session_id',
        'completed_at',
    ];

    protected function casts(): array
    {
        return [
            'start_ayah' => 'integer',
            'end_ayah' => 'integer',
            'current_step' => 'integer',
            'checklist_state' => 'array',
            'confirmed_attempted' => 'boolean',
            'confirmed_self_tested' => 'boolean',
            'completed_at' => 'datetime',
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
