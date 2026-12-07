<?php

namespace App\Policies;

use App\Models\HifzPlan;
use App\Models\User;

class HifzPlanPolicy
{
    public function view(User $user, HifzPlan $plan): bool
    {
        return $plan->user_id === $user->id;
    }

    public function update(User $user, HifzPlan $plan): bool
    {
        return $plan->user_id === $user->id;
    }
}
