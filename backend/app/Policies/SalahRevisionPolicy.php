<?php

namespace App\Policies;

use App\Models\SalahRevision;
use App\Models\User;

class SalahRevisionPolicy
{
    public function view(User $user, SalahRevision $salahRevision): bool
    {
        return $salahRevision->user_id === $user->id;
    }
}
