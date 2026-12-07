<?php

namespace App\Policies;

use App\Models\MemorizationRecord;
use App\Models\User;

class MemorizationRecordPolicy
{
    public function view(User $user, MemorizationRecord $record): bool
    {
        return $record->user_id === $user->id;
    }

    public function update(User $user, MemorizationRecord $record): bool
    {
        return $record->user_id === $user->id;
    }
}
