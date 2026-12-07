<?php

use App\Models\MemorizationRecord;
use App\Models\MemorizationSession;
use App\Models\Surah;
use App\Models\User;
use Laravel\Sanctum\Sanctum;

it('rejects session completion without confirmation of memorization and self-testing', function () {
    $this->artisan('quran:import')->assertSuccessful();

    $user = User::factory()->create();
    Sanctum::actingAs($user);

    $ikhlas = Surah::where('number', 112)->firstOrFail();

    $this->postJson('/api/v1/sessions/complete', [
        'client_session_id' => 'sess-001',
        'surah_id' => $ikhlas->id,
        'start_ayah' => 1,
        'end_ayah' => 4,
        'confirmed_attempted' => false,
        'confirmed_self_tested' => true,
        'recall_quality' => 'strong',
    ])->assertUnprocessable()
        ->assertJsonValidationErrors(['confirmed_attempted']);

    $this->postJson('/api/v1/sessions/complete', [
        'client_session_id' => 'sess-002',
        'surah_id' => $ikhlas->id,
        'start_ayah' => 1,
        'end_ayah' => 4,
        'confirmed_attempted' => true,
        'confirmed_self_tested' => false,
        'recall_quality' => 'strong',
    ])->assertUnprocessable()
        ->assertJsonValidationErrors(['confirmed_self_tested']);

    expect(MemorizationSession::count())->toBe(0);
    expect(MemorizationRecord::count())->toBe(0);
});

it('completes a session once (idempotent) and stores recall quality for revision engine', function () {
    $this->artisan('quran:import')->assertSuccessful();

    $user = User::factory()->create();
    Sanctum::actingAs($user);

    $ikhlas = Surah::where('number', 112)->firstOrFail();

    $payload = [
        'client_session_id' => 'offline-uuid-123',
        'surah_id' => $ikhlas->id,
        'start_ayah' => 1,
        'end_ayah' => 4,
        'line_reference' => 'Page 604, Lines 4–5',
        'confirmed_attempted' => true,
        'confirmed_self_tested' => true,
        'recall_quality' => 'strong',
    ];

    $this->postJson('/api/v1/sessions/complete', $payload)
        ->assertCreated()
        ->assertJsonPath('duplicate', false)
        ->assertJsonPath('record.status', 'memorized')
        ->assertJsonPath('record.quality', 'strong');

    // Replaying the same offline client_session_id must not create a second record
    $this->postJson('/api/v1/sessions/complete', $payload)
        ->assertOk()
        ->assertJsonPath('duplicate', true);

    expect(MemorizationSession::where('user_id', $user->id)->count())->toBe(1);
    expect(MemorizationRecord::where('user_id', $user->id)->count())->toBe(1);
});

it('keeps not_memorized portion as today target tomorrow', function () {
    $this->artisan('quran:import')->assertSuccessful();

    $user = User::factory()->create();
    Sanctum::actingAs($user);

    $ikhlas = Surah::where('number', 112)->firstOrFail();

    $this->postJson('/api/v1/sessions/complete', [
        'client_session_id' => 'offline-uuid-not-mem',
        'surah_id' => $ikhlas->id,
        'start_ayah' => 1,
        'end_ayah' => 4,
        'confirmed_attempted' => true,
        'confirmed_self_tested' => true,
        'recall_quality' => 'not_memorized',
    ])->assertCreated()
        ->assertJsonPath('record.status', 'learning')
        ->assertJsonPath('record.quality', 'not_memorized');

    $this->getJson('/api/v1/sessions/today')
        ->assertOk()
        ->assertJsonPath('mode', 'retry')
        ->assertJsonPath('surah.number', 112)
        ->assertJsonPath('start_ayah', 1)
        ->assertJsonPath('end_ayah', 4);
});

it('advances to the next portion within the same surah before moving to the next surah', function (): void {
    $this->artisan('quran:import')->assertSuccessful();

    $user = User::factory()->create();
    Sanctum::actingAs($user);

    $fatiha = Surah::query()->where('number', 1)->firstOrFail();
    $baqarah = Surah::query()->where('number', 2)->firstOrFail();

    \App\Models\HifzPlan::query()->create([
        'user_id' => $user->id,
        'level' => 'beginner',
        'has_teacher' => false,
        'social_mode' => 'independent',
        'daily_minutes' => 15,
        'daily_lines' => 3,
        'session_time' => 'fajr',
        'revision_preference' => 'balanced',
        'starting_surah_id' => $fatiha->id,
        'pathway_surah_ids' => [$fatiha->id, $baqarah->id],
        'is_active' => true,
    ]);

    // Day 1: Ayahs 1-3 of Al-Fatiha
    $this->getJson('/api/v1/sessions/today')
        ->assertOk()
        ->assertJsonPath('surah.number', 1)
        ->assertJsonPath('start_ayah', 1)
        ->assertJsonPath('end_ayah', 3);

    $this->postJson('/api/v1/sessions/complete', [
        'client_session_id' => 'fatiha-p1',
        'surah_id' => $fatiha->id,
        'start_ayah' => 1,
        'end_ayah' => 3,
        'confirmed_attempted' => true,
        'confirmed_self_tested' => true,
        'recall_quality' => 'strong',
        'completed_at' => now()->subDay()->toIso8601String(),
    ])->assertCreated();

    // Day 2: Should advance to Ayahs 4-6 of Al-Fatiha, NOT Al-Baqarah
    $this->getJson('/api/v1/sessions/today')
        ->assertOk()
        ->assertJsonPath('surah.number', 1)
        ->assertJsonPath('start_ayah', 4)
        ->assertJsonPath('end_ayah', 6);
});

it('marks today commitment as completed after finishing a session today', function (): void {
    $this->artisan('quran:import')->assertSuccessful();

    $user = User::factory()->create();
    Sanctum::actingAs($user);

    $fatiha = Surah::query()->where('number', 1)->firstOrFail();

    $this->postJson('/api/v1/sessions/complete', [
        'client_session_id' => 'fatiha-today',
        'surah_id' => $fatiha->id,
        'start_ayah' => 1,
        'end_ayah' => 3,
        'confirmed_attempted' => true,
        'confirmed_self_tested' => true,
        'recall_quality' => 'strong',
    ])->assertCreated();

    $this->getJson('/api/v1/sessions/today')
        ->assertOk()
        ->assertJsonPath('mode', 'completed_today')
        ->assertJsonPath('completed_today', true)
        ->assertJsonPath('surah', null);
});
