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

    // Day 1: Lines 2–4 of Al-Fatiha (3 Medina Mushaf lines: Ayahs 1–4)
    $this->getJson('/api/v1/sessions/today')
        ->assertOk()
        ->assertJsonPath('surah.number', 1)
        ->assertJsonPath('line_reference', 'Page 1, Lines 2–4')
        ->assertJsonPath('start_ayah', 1)
        ->assertJsonPath('end_ayah', 4);

    $this->postJson('/api/v1/sessions/complete', [
        'client_session_id' => 'fatiha-p1',
        'surah_id' => $fatiha->id,
        'start_ayah' => 1,
        'end_ayah' => 4,
        'line_reference' => 'Page 1, Lines 2–4',
        'confirmed_attempted' => true,
        'confirmed_self_tested' => true,
        'recall_quality' => 'strong',
        'completed_at' => now()->subDay()->toIso8601String(),
    ])->assertCreated();

    // Day 2: Should advance to Lines 5–7 of Al-Fatiha (Ayahs 5–7), NOT Al-Baqarah
    $this->getJson('/api/v1/sessions/today')
        ->assertOk()
        ->assertJsonPath('surah.number', 1)
        ->assertJsonPath('line_reference', 'Page 1, Lines 5–7')
        ->assertJsonPath('start_ayah', 5)
        ->assertJsonPath('end_ayah', 7);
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

it('calculates daily commitment strictly by Medina Mushaf line numbers matching daily_lines', function () {
    $this->artisan('quran:import')->assertSuccessful();

    $user = User::factory()->create();
    Sanctum::actingAs($user);

    $baqarah = Surah::where('number', 2)->firstOrFail();

    \App\Models\HifzPlan::create([
        'user_id' => $user->id,
        'level' => 'intermediate',
        'has_teacher' => false,
        'social_mode' => 'independent',
        'daily_minutes' => 20,
        'daily_lines' => 5,
        'session_time' => 'fajr',
        'revision_preference' => 'balanced',
        'starting_surah_id' => $baqarah->id,
        'pathway_surah_ids' => [$baqarah->id],
        'is_active' => true,
    ]);

    // Page 2 of Al-Baqarah has text on lines 3–8; daily_lines=5 must return exact Lines 3–7 (5 lines).
    $day1 = $this->getJson('/api/v1/sessions/today')
        ->assertOk()
        ->assertJsonPath('surah.number', 2)
        ->assertJsonPath('line_reference', 'Page 2, Lines 3–7')
        ->assertJsonPath('line_count', 5);

    // Complete Day 1 (dated yesterday so today asks for the next slice).
    $this->postJson('/api/v1/sessions/complete', [
        'client_session_id' => 'sess-5lines-day1',
        'surah_id' => $baqarah->id,
        'start_ayah' => $day1->json('start_ayah'),
        'end_ayah' => $day1->json('end_ayah'),
        'line_reference' => 'Page 2, Lines 3–7',
        'confirmed_attempted' => true,
        'confirmed_self_tested' => true,
        'recall_quality' => 'strong',
        'completed_at' => now()->subDay()->toIso8601String(),
    ])->assertCreated();

    // Next day: Ayah 2:5 was cut between Line 7 and Line 8, so Line 7 carries over as +1 -> Lines 7–8.
    $day2 = $this->getJson('/api/v1/sessions/today')
        ->assertOk()
        ->assertJsonPath('surah.number', 2)
        ->assertJsonPath('line_reference', 'Page 2, Lines 7–8')
        ->assertJsonPath('line_count', 2);

    // Complete Day 2 (Page 2, Lines 7–8) dated 2 days ago, then test Page 3 (15-line page).
    $this->postJson('/api/v1/sessions/complete', [
        'client_session_id' => 'sess-5lines-day2',
        'surah_id' => $baqarah->id,
        'start_ayah' => $day2->json('start_ayah'),
        'end_ayah' => $day2->json('end_ayah'),
        'line_reference' => 'Page 2, Lines 7–8',
        'confirmed_attempted' => true,
        'confirmed_self_tested' => true,
        'recall_quality' => 'strong',
        'completed_at' => now()->subDays(2)->toIso8601String(),
    ])->assertCreated();

    // Page 3, Day 3: exact 5 lines -> Lines 1–5 (Ayah 2:9 is cut between Line 5 and Line 6).
    $day3 = $this->getJson('/api/v1/sessions/today')
        ->assertOk()
        ->assertJsonPath('surah.number', 2)
        ->assertJsonPath('line_reference', 'Page 3, Lines 1–5')
        ->assertJsonPath('line_count', 5);

    $this->postJson('/api/v1/sessions/complete', [
        'client_session_id' => 'sess-5lines-day3',
        'surah_id' => $baqarah->id,
        'start_ayah' => $day3->json('start_ayah'),
        'end_ayah' => $day3->json('end_ayah'),
        'line_reference' => 'Page 3, Lines 1–5',
        'confirmed_attempted' => true,
        'confirmed_self_tested' => true,
        'recall_quality' => 'strong',
        'completed_at' => now()->subDays(3)->toIso8601String(),
    ])->assertCreated();

    // Page 3, Day 4: Ayah 2:9 was cut on Line 5, so Line 5 appears as +1 -> Lines 5–10 (5 + 1 = 6 lines).
    $this->getJson('/api/v1/sessions/today')
        ->assertOk()
        ->assertJsonPath('surah.number', 2)
        ->assertJsonPath('line_reference', 'Page 3, Lines 5–10')
        ->assertJsonPath('line_count', 6);
});
