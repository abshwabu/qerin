<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

class Partnership extends Model
{
    use SoftDeletes;

    protected $fillable = [
        'requester_id',
        'partner_id',
        'invite_code',
        'status',
        'blocked_by_id',
        'report_reason',
        'requester_share_milestones',
        'partner_share_milestones',
        'paired_at',
    ];

    protected function casts(): array
    {
        return [
            'requester_share_milestones' => 'boolean',
            'partner_share_milestones' => 'boolean',
            'paired_at' => 'datetime',
        ];
    }

    public function requester(): BelongsTo
    {
        return $this->belongsTo(User::class, 'requester_id');
    }

    public function partner(): BelongsTo
    {
        return $this->belongsTo(User::class, 'partner_id');
    }

    public function checkins(): HasMany
    {
        return $this->hasMany(PartnerCheckin::class);
    }

    public function involvesUser(int $userId): bool
    {
        return $this->requester_id === $userId || $this->partner_id === $userId;
    }

    public function otherUserFor(int $userId): ?User
    {
        if ($this->requester_id === $userId) {
            return $this->partner;
        }
        if ($this->partner_id === $userId) {
            return $this->requester;
        }

        return null;
    }
}
