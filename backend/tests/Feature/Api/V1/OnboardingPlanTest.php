<?php

use App\Models\MemorizationRecord;
use App\Models\Surah;
use App\Models\User;
use Laravel\Sanctum\Sanctum;

it('completes onboarding, generates default Juz Amma pathway, and records already-memorized surahs', function () {
    $this->artisan('quran:import')->assertSuccessful();

    $user = User::factory()->create();
    Sanctum::actingAs($user);

    $ikhlas = Surah::where('number', 112)->firstOrFail();
    $falaq = Surah::where('number', 113)->firstOrFail();
    $nas = Surah::where('number', 114)->firstOrFail();
    $kawthar = Surah::where('number', 108)->firstOrFail();

    $response = $this->postJson('/api/v1/onboarding', [
        'level' => 'beginner',
        'has_teacher' => false,
        'social_mode' => 'partner',
        'memorized_surah_ids' => [$ikhlas->id, $falaq->id],
        'daily_minutes' => 15,
        'daily_lines' => 3,
        'session_time' => 'fajr',
        'revision_preference' => 'balanced',
    ]);

    $response->assertCreated()
        ->assertJsonPath('user.level', 'beginner')
        ->assertJsonPath('plan.daily_minutes', 15)
        ->assertJsonPath('plan.daily_lines', 3)
        ->assertJsonPath('memorized_count', 2);

    expect($user->fresh()->onboarding_completed_at)->not->toBeNull();

    // Already-memorized surahs become MemorizationRecords (status: memorized, quality: moderate)
    $this->assertDatabaseHas('memorization_records', [
        'user_id' => $user->id,
        'surah_id' => $ikhlas->id,
        'status' => 'memorized',
        'quality' => 'moderate',
    ]);

    // Pathway excludes memorized surahs (112, 113) and starts at An-Nas (114) then Al-Kawthar (108)
    $pathway = $response->json('plan.pathway_surah_ids');
    expect($pathway)->not->toContain($ikhlas->id)
        ->and($pathway)->not->toContain($falaq->id)
        ->and($pathway[0])->toBe($nas->id)
        ->and($pathway[1])->toBe($kawthar->id);
});

it('allows user to pick any custom starting surah', function () {
    $this->artisan('quran:import')->assertSuccessful();

    $user = User::factory()->create();
    Sanctum::actingAs($user);

    $naba = Surah::where('number', 78)->firstOrFail();

    $response = $this->postJson('/api/v1/onboarding', [
        'level' => 'intermediate',
        'has_teacher' => true,
        'social_mode' => 'group',
        'daily_minutes' => 20,
        'daily_lines' => 5,
        'session_time' => 'maghrib',
        'revision_preference' => 'intensive',
        'starting_surah_id' => $naba->id,
    ]);

    $response->assertCreated()
        ->assertJsonPath('plan.starting_surah_id', $naba->id)
        ->assertJsonPath('plan.pathway_surah_ids.0', $naba->id);
});

it('updates commitment without erasing memorization records', function () {
    $this->artisan('quran:import')->assertSuccessful();

    $user = User::factory()->create();
    Sanctum::actingAs($user);

    $ikhlas = Surah::where('number', 112)->firstOrFail();

    $this->postJson('/api/v1/onboarding', [
        'level' => 'beginner',
        'has_teacher' => false,
        'social_mode' => 'independent',
        'memorized_surah_ids' => [$ikhlas->id],
        'daily_minutes' => 10,
        'daily_lines' => 3,
        'session_time' => 'fajr',
        'revision_preference' => 'light',
    ])->assertCreated();

    $this->patchJson('/api/v1/hifz-plan', [
        'daily_minutes' => 20,
        'daily_lines' => 5,
        'session_time' => 'isha',
        'revision_preference' => 'intensive',
    ])
        ->assertOk()
        ->assertJsonPath('data.daily_minutes', 20)
        ->assertJsonPath('data.daily_lines', 5)
        ->assertJsonPath('data.session_time', 'isha')
        ->assertJsonPath('memorized_count', 1);

    expect(MemorizationRecord::where('user_id', $user->id)->count())->toBe(1);
    expect($user->fresh()->daily_goal_minutes)->toBe(20);
});
