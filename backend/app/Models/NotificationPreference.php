<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class NotificationPreference extends Model
{
    protected $fillable = [
        'user_id',
        'fcm_token',
        'session_reminder_enabled',
        'revision_reminder_enabled',
        'partner_encouragement_enabled',
        'quiet_hours_start',
        'quiet_hours_end',
        'max_non_partner_daily',
    ];

    protected function casts(): array
    {
        return [
            'session_reminder_enabled' => 'boolean',
            'revision_reminder_enabled' => 'boolean',
            'partner_encouragement_enabled' => 'boolean',
            'max_non_partner_daily' => 'integer',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
