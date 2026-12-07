<?php

use App\Models\HifzPlan;
use App\Models\RevisionLog;
use App\Models\RevisionSchedule;
use App\Models\Surah;
use App\Models\User;
use Laravel\Sanctum\Sanctum;

it('caps and spreads overdue backlog after a 14-day absence while prioritizing weak portions', function () {
    $this->artisan('quran:import')->assertSuccessful();

    $user = User::factory()->create(['daily_goal_minutes' => 15]);
    Sanctum::actingAs($user);

    HifzPlan::create([
        'user_id' => $user->id,
        'level' => 'beginner',
        'has_teacher' => false,
        'social_mode' => 'independent',
        'daily_minutes' => 15,
        'daily_lines' => 3,
        'session_time' => 'fajr',
        'revision_preference' => 'balanced', // cap = 5
        'pathway_surah_ids' => [],
        'is_active' => true,
    ]);

    $surahs = Surah::query()->orderBy('number')->take(12)->get();
    $fourteenDaysAgo = now()->subDays(14)->toDateString();

    foreach ($surahs as $idx => $surah) {
        RevisionSchedule::create([
            'user_id' => $user->id,
            'surah_id' => $surah->id,
            'start_ayah' => 1,
            'end_ayah' => min(5, $surah->ayah_count),
            'category' => $idx < 6 ? 'recent_revision' : 'long_term_revision',
            'due_date' => $fourteenDaysAgo,
            'interval_days' => $idx < 6 ? 7 : 14,
            'lapse_count' => $idx === 11 ? 3 : 0, // make last surah repeatedly forgotten
            'last_quality' => $idx === 11 ? 'weak' : 'moderate',
            'completion_status' => 'pending',
        ]);
    }

    $response = $this->getJson('/api/v1/revisions/dashboard');
    $response->assertOk()
        ->assertJsonCount(5, 'due_today')
        ->assertJsonPath('summary.daily_cap', 5)
        ->assertJsonPath('summary.total_overdue_count', 12)
        ->assertJsonPath('summary.backlog_spread_days', 2);

    // Repeatedly forgotten surah (#12) must be first in due_today
    expect($response->json('due_today.0.surah_id'))->toBe($surahs[11]->id);

    // Remaining 7 overdue items must have been spread to future dates (> today)
    $remainingDueTodayOrEarlier = RevisionSchedule::query()
        ->where('user_id', $user->id)
        ->whereDate('due_date', '<=', now()->toDateString())
        ->count();
    expect($remainingDueTodayOrEarlier)->toBe(5);
});

it('records a revision log and schedules next due date on completion', function () {
    $this->artisan('quran:import')->assertSuccessful();

    $user = User::factory()->create();
    Sanctum::actingAs($user);

    $ikhlas = Surah::where('number', 112)->firstOrFail();

    $schedule = RevisionSchedule::create([
        'user_id' => $user->id,
        'surah_id' => $ikhlas->id,
        'start_ayah' => 1,
        'end_ayah' => 4,
        'category' => 'new_hifz',
        'due_date' => now()->toDateString(),
        'interval_days' => 1,
        'completion_status' => 'pending',
    ]);

    $this->postJson("/api/v1/revisions/{$schedule->id}/complete", [
        'quality' => 'strong',
        'client_log_id' => 'rev-log-001',
    ])
        ->assertOk()
        ->assertJsonPath('data.interval_days', 3)
        ->assertJsonPath('data.category', 'recent_revision')
        ->assertJsonPath('data.completion_status', 'completed');

    expect(RevisionLog::where('user_id', $user->id)->count())->toBe(1);
});
