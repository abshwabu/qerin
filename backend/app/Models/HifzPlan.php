<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

class HifzPlan extends Model
{
    use SoftDeletes;

    protected $fillable = [
        'user_id',
        'level',
        'has_teacher',
        'social_mode',
        'daily_minutes',
        'daily_lines',
        'is_revision_only',
        'daily_pages',
        'session_time',
        'custom_session_time',
        'revision_preference',
        'starting_surah_id',
        'pathway_surah_ids',
        'is_active',
    ];

    protected function casts(): array
    {
        return [
            'has_teacher' => 'boolean',
            'daily_minutes' => 'integer',
            'daily_lines' => 'integer',
            'is_revision_only' => 'boolean',
            'daily_pages' => 'integer',
            'pathway_surah_ids' => 'array',
            'is_active' => 'boolean',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function startingSurah(): BelongsTo
    {
        return $this->belongsTo(Surah::class, 'starting_surah_id');
    }
}
