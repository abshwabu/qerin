<?php

namespace App\Policies;

use App\Models\RevisionSchedule;
use App\Models\User;

class RevisionSchedulePolicy
{
    public function view(User $user, RevisionSchedule $schedule): bool
    {
        return $schedule->user_id === $user->id;
    }

    public function update(User $user, RevisionSchedule $schedule): bool
    {
        return $schedule->user_id === $user->id;
    }
}
