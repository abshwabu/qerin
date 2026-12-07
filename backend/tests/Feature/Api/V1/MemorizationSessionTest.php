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
