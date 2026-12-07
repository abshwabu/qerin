<?php

namespace App\Policies;

use App\Models\MemorizationSession;
use App\Models\User;

class MemorizationSessionPolicy
{
    public function view(User $user, MemorizationSession $session): bool
    {
        return $session->user_id === $user->id;
    }

    public function update(User $user, MemorizationSession $session): bool
    {
        return $session->user_id === $user->id;
    }
}
