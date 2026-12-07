<?php

namespace App\Services;

use App\Models\NotificationLog;
use App\Models\NotificationPreference;
use App\Models\User;
use Carbon\Carbon;

class NotificationService
{
    public const NON_PARTNER_TYPES = ['session_reminder', 'revision_reminder'];

    public function preferencesFor(User $user): NotificationPreference
    {
        return NotificationPreference::query()->firstOrCreate(
            ['user_id' => $user->id],
            [
                'session_reminder_enabled' => true,
                'revision_reminder_enabled' => true,
                'partner_encouragement_enabled' => true,
                'quiet_hours_start' => '22:00',
                'quiet_hours_end' => '05:00',
                'max_non_partner_daily' => 2,
            ]
        );
    }

    public function isInQuietHours(NotificationPreference $prefs, ?Carbon $now = null): bool
    {
        $now = $now ?? now();
        $currentMinutes = ((int) $now->format('H')) * 60 + ((int) $now->format('i'));

        [$startH, $startM] = array_map('intval', explode(':', $prefs->quiet_hours_start));
        [$endH, $endM] = array_map('intval', explode(':', $prefs->quiet_hours_end));

        $startMinutes = $startH * 60 + $startM;
        $endMinutes = $endH * 60 + $endM;

        if ($startMinutes === $endMinutes) {
            return false;
        }

        if ($startMinutes < $endMinutes) {
            return $currentMinutes >= $startMinutes && $currentMinutes < $endMinutes;
        }

        // Overnight range (e.g. 22:00 -> 05:00)
        return $currentMinutes >= $startMinutes || $currentMinutes < $endMinutes;
    }

    public function canSend(User $user, string $type, ?Carbon $now = null): bool
    {
        $now = $now ?? now();
        $prefs = $this->preferencesFor($user);

        $enabled = match ($type) {
            'session_reminder' => $prefs->session_reminder_enabled,
            'revision_reminder' => $prefs->revision_reminder_enabled,
            'partner_encouragement' => $prefs->partner_encouragement_enabled,
            default => false,
        };

        if (! $enabled) {
            return false;
        }

        if ($this->isInQuietHours($prefs, $now)) {
            return false;
        }

        if (in_array($type, self::NON_PARTNER_TYPES, true)) {
            $sentToday = NotificationLog::query()
                ->where('user_id', $user->id)
                ->whereIn('type', self::NON_PARTNER_TYPES)
                ->whereDate('sent_at', $now->toDateString())
                ->count();

            if ($sentToday >= $prefs->max_non_partner_daily) {
                return false;
            }
        }

        return true;
    }

    public function sendIfAllowed(
        User $user,
        string $type,
        string $title,
        string $body,
        ?Carbon $now = null
    ): ?NotificationLog {
        $now = $now ?? now();

        if (! $this->canSend($user, $type, $now)) {
            return null;
        }

        // In production, this dispatches via FCM using $prefs->fcm_token.
        return NotificationLog::create([
            'user_id' => $user->id,
            'type' => $type,
            'title' => $title,
            'body' => $body,
            'sent_at' => $now,
        ]);
    }
}
