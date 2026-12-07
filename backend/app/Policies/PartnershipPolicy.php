<?php

namespace App\Policies;

use App\Models\Partnership;
use App\Models\User;

class PartnershipPolicy
{
    public function view(User $user, Partnership $partnership): bool
    {
        return $partnership->involvesUser($user->id);
    }

    public function interact(User $user, Partnership $partnership): bool
    {
        return $partnership->involvesUser($user->id);
    }
}
