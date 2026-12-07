<?php

use App\Models\RevisionSchedule;
use App\Models\Surah;
use App\Models\User;
use Laravel\Sanctum\Sanctum;

it('allows planning and logging portions per prayer privately', function () {
    $this->artisan('quran:import')->assertSuccessful();

    $userA = User::factory()->create();
    $userB = User::factory()->create();

    $ikhlas = Surah::where('number', 112)->firstOrFail();

    Sanctum::actingAs($userA);

    $this->postJson('/api/v1/salah-revisions/plan', [
        'prayer' => 'fajr',
        'surah_id' => $ikhlas->id,
        'start_ayah' => 1,
        'end_ayah' => 4,
    ])
        ->assertCreated()
        ->assertJsonPath('is_private', true)
        ->assertJsonPath('data.prayer', 'fajr')
        ->assertJsonPath('data.type', 'planned');

    $this->getJson('/api/v1/salah-revisions')
        ->assertOk()
        ->assertJsonPath('is_private', true)
        ->assertJsonCount(1, 'planned');

    // User B cannot see User A's Salah plans
    Sanctum::actingAs($userB);
    $this->getJson('/api/v1/salah-revisions')
        ->assertOk()
        ->assertJsonCount(0, 'planned')
        ->assertJsonCount(0, 'logs');
});

it('updates revision priority when logging needs_practice and gives light credit for recited_in_salah', function () {
    $this->artisan('quran:import')->assertSuccessful();

    $user = User::factory()->create();
    Sanctum::actingAs($user);

    $ikhlas = Surah::where('number', 112)->firstOrFail();
    $falaq = Surah::where('number', 113)->firstOrFail();

    $scheduleIkhlas = RevisionSchedule::create([
        'user_id' => $user->id,
        'surah_id' => $ikhlas->id,
        'start_ayah' => 1,
        'end_ayah' => 4,
        'category' => 'long_term_revision',
        'due_date' => now()->addDays(10)->toDateString(),
        'interval_days' => 14,
        'lapse_count' => 0,
        'completion_status' => 'pending',
    ]);

    // Log "needs_practice" in Isha -> raises revision priority immediately
    $this->postJson('/api/v1/salah-revisions/log', [
        'prayer' => 'isha',
        'type' => 'needs_practice',
        'surah_id' => $ikhlas->id,
        'start_ayah' => 1,
        'end_ayah' => 4,
    ])
        ->assertCreated()
        ->assertJsonPath('schedule_updated', true);

    $scheduleIkhlas->refresh();
    expect($scheduleIkhlas->lapse_count)->toBe(1)
        ->and($scheduleIkhlas->last_quality)->toBe('weak')
        ->and($scheduleIkhlas->due_date->toDateString())->toBe(now()->toDateString())
        ->and($scheduleIkhlas->interval_days)->toBe(7);

    // Log "recited_in_salah" for a due portion -> light +1 day nudge only
    $scheduleFalaq = RevisionSchedule::create([
        'user_id' => $user->id,
        'surah_id' => $falaq->id,
        'start_ayah' => 1,
        'end_ayah' => 5,
        'category' => 'recent_revision',
        'due_date' => now()->toDateString(),
        'interval_days' => 7,
        'lapse_count' => 0,
        'completion_status' => 'pending',
    ]);

    $this->postJson('/api/v1/salah-revisions/log', [
        'prayer' => 'fajr',
        'type' => 'recited_in_salah',
        'surah_id' => $falaq->id,
        'start_ayah' => 1,
        'end_ayah' => 5,
    ])->assertCreated();

    $scheduleFalaq->refresh();
    expect($scheduleFalaq->due_date->toDateString())->toBe(now()->addDay()->toDateString())
        ->and($scheduleFalaq->interval_days)->toBe(7);
});
