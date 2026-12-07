<?php

use App\Models\MemorizationRecord;
use App\Models\MemorizationSession;
use App\Models\Milestone;
use App\Models\RevisionLog;
use App\Models\RevisionSchedule;
use App\Models\Surah;
use App\Models\User;
use Laravel\Sanctum\Sanctum;

it('unlocks beginning, completion, consistency, and retention milestones and returns 114-surah map', function () {
    $this->artisan('quran:import')->assertSuccessful();

    $user = User::factory()->create();
    Sanctum::actingAs($user);

    $ikhlas = Surah::where('number', 112)->firstOrFail();

    // Complete a full surah session -> unlocks beginning_first_lines + completion_1_surah
    $this->postJson('/api/v1/sessions/complete', [
        'client_session_id' => 'ms-sess-1',
        'surah_id' => $ikhlas->id,
        'start_ayah' => 1,
        'end_ayah' => $ikhlas->ayah_count,
        'confirmed_attempted' => true,
        'confirmed_self_tested' => true,
        'recall_quality' => 'strong',
    ])->assertCreated();

    expect(Milestone::where('user_id', $user->id)->pluck('key')->all())
        ->toContain('beginning_first_lines', 'completion_1_surah');

    // Add 6 more revision logs (one with previous_interval_days >= 14) -> consistency_7 + retention_long_term
    $schedule = RevisionSchedule::where('user_id', $user->id)->firstOrFail();
    for ($i = 0; $i < 6; $i++) {
        RevisionLog::create([
            'user_id' => $user->id,
            'revision_schedule_id' => $schedule->id,
            'surah_id' => $ikhlas->id,
            'start_ayah' => 1,
            'end_ayah' => $ikhlas->ayah_count,
            'quality' => 'strong',
            'previous_interval_days' => $i === 0 ? 14 : 3,
            'new_interval_days' => 30,
            'reviewed_at' => now()->subDays($i),
        ]);
    }

    $journey = $this->getJson('/api/v1/journey');
    $journey->assertOk()
        ->assertJsonCount(114, 'surah_map')
        ->assertJsonPath('totals.memorized_surahs', 1);

    $keys = collect($journey->json('milestones'))->pluck('key')->all();
    expect($keys)->toContain('consistency_7', 'retention_long_term');
});

it('shows calm recovery after missed days and pauses expectations during a rest period', function () {
    $this->artisan('quran:import')->assertSuccessful();

    $user = User::factory()->create([
        'onboarding_completed_at' => now()->subDays(5),
    ]);
    Sanctum::actingAs($user);

    $ikhlas = Surah::where('number', 112)->firstOrFail();

    MemorizationSession::create([
        'user_id' => $user->id,
        'surah_id' => $ikhlas->id,
        'start_ayah' => 1,
        'end_ayah' => 4,
        'confirmed_attempted' => true,
        'confirmed_self_tested' => true,
        'recall_quality' => 'moderate',
        'status' => 'completed',
        'client_session_id' => 'old-sess',
        'completed_at' => now()->subDays(3),
    ]);

    MemorizationRecord::create([
        'user_id' => $user->id,
        'surah_id' => $ikhlas->id,
        'start_ayah' => 1,
        'end_ayah' => 4,
        'status' => 'memorized',
        'quality' => 'moderate',
    ]);

    $this->getJson('/api/v1/recovery/status')
        ->assertOk()
        ->assertJsonPath('data.needs_recovery', true)
        ->assertJsonPath('data.message', "You missed a session. That is okay. Let's take a small step today.");

    // Request a 7-day rest period -> pauses expectations while keeping progress intact
    $this->postJson('/api/v1/recovery/rest', [
        'days' => 7,
        'reason' => 'Family travel',
    ])
        ->assertCreated()
        ->assertJsonPath('status.on_rest', true)
        ->assertJsonPath('status.needs_recovery', false);

    expect(MemorizationRecord::where('user_id', $user->id)->count())->toBe(1);
});
