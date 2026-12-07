<?php

use App\Models\MemorizationRecord;
use App\Models\MemorizationSession;
use App\Models\Partnership;
use App\Models\RevisionLog;
use App\Models\RevisionSchedule;
use App\Models\SalahRevision;
use App\Models\Surah;
use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Laravel\Sanctum\Sanctum;

it('syncs airplane-mode sessions and revision logs idempotently and merges conflicts by timestamp', function () {
    $this->artisan('quran:import')->assertSuccessful();

    $user = User::factory()->create();
    Sanctum::actingAs($user);

    $ikhlas = Surah::where('number', 112)->firstOrFail();

    // Newer session already on server (strong at 12:00)
    $newerTime = now();
    $olderTime = now()->subHours(3);

    $this->postJson('/api/v1/sync', [
        'sessions' => [
            [
                'client_session_id' => 'uuid-newer',
                'surah_id' => $ikhlas->id,
                'start_ayah' => 1,
                'end_ayah' => 4,
                'confirmed_attempted' => true,
                'confirmed_self_tested' => true,
                'recall_quality' => 'strong',
                'completed_at' => $newerTime->toIso8601String(),
            ],
        ],
    ])->assertOk()->assertJsonPath('synced.sessions', 1);

    // Older offline session arrives later (weak at 09:00) + replay of uuid-newer
    $this->postJson('/api/v1/sync', [
        'sessions' => [
            [
                'client_session_id' => 'uuid-newer',
                'surah_id' => $ikhlas->id,
                'start_ayah' => 1,
                'end_ayah' => 4,
                'confirmed_attempted' => true,
                'confirmed_self_tested' => true,
                'recall_quality' => 'strong',
                'completed_at' => $newerTime->toIso8601String(),
            ],
            [
                'client_session_id' => 'uuid-older',
                'surah_id' => $ikhlas->id,
                'start_ayah' => 1,
                'end_ayah' => 4,
                'confirmed_attempted' => true,
                'confirmed_self_tested' => true,
                'recall_quality' => 'weak',
                'completed_at' => $olderTime->toIso8601String(),
            ],
        ],
        'revision_logs' => [
            [
                'client_log_id' => 'rev-uuid-1',
                'surah_id' => $ikhlas->id,
                'start_ayah' => 1,
                'end_ayah' => 4,
                'quality' => 'moderate',
                'reviewed_at' => $newerTime->toIso8601String(),
            ],
        ],
        'salah_logs' => [
            [
                'prayer' => 'fajr',
                'type' => 'recited_in_salah',
                'surah_id' => $ikhlas->id,
                'start_ayah' => 1,
                'end_ayah' => 4,
                'date' => now()->toDateString(),
            ],
        ],
    ])->assertOk()
        ->assertJsonPath('synced.sessions', 1)
        ->assertJsonPath('synced.revision_logs', 1)
        ->assertJsonPath('synced.salah_logs', 1);

    // Both session logs retained, no duplicate of uuid-newer
    expect(MemorizationSession::where('user_id', $user->id)->count())->toBe(2);
    expect(RevisionLog::where('user_id', $user->id)->count())->toBe(1);
    expect(SalahRevision::where('user_id', $user->id)->count())->toBe(1);

    // Record kept the newer 'strong' quality rating
    $record = MemorizationRecord::where('user_id', $user->id)->firstOrFail();
    expect($record->quality)->toBe('strong');
});

it('prevents unauthorized cross-user access via policies', function () {
    $this->artisan('quran:import')->assertSuccessful();

    $alice = User::factory()->create();
    $bob = User::factory()->create();
    $eve = User::factory()->create();

    $ikhlas = Surah::where('number', 112)->firstOrFail();

    $aliceSchedule = RevisionSchedule::create([
        'user_id' => $alice->id,
        'surah_id' => $ikhlas->id,
        'start_ayah' => 1,
        'end_ayah' => 4,
        'category' => 'new_hifz',
        'due_date' => now()->toDateString(),
        'interval_days' => 1,
        'completion_status' => 'pending',
    ]);

    $partnership = Partnership::create([
        'requester_id' => $alice->id,
        'partner_id' => $bob->id,
        'invite_code' => 'ABCD1234',
        'status' => 'active',
        'paired_at' => now(),
    ]);

    Sanctum::actingAs($eve);

    $this->postJson("/api/v1/revisions/{$aliceSchedule->id}/complete", [
        'quality' => 'strong',
    ])->assertForbidden();

    $this->postJson("/api/v1/partners/{$partnership->id}/checkin", [
        'type' => 'encouragement',
        'message' => 'Intrusion',
    ])->assertForbidden();

    $this->postJson("/api/v1/partners/{$partnership->id}/unpair")
        ->assertForbidden();
});

it('exports user data and soft-deletes account on verified password', function () {
    $user = User::factory()->create([
        'password' => Hash::make('my-secret-pass'),
    ]);
    $token = $user->createToken('mobile')->plainTextToken;

    $this->withToken($token)
        ->getJson('/api/v1/account/export')
        ->assertOk()
        ->assertJsonStructure([
            'exported_at',
            'user',
            'hifz_plans',
            'memorization_records',
            'memorization_sessions',
            'revision_schedules',
            'revision_logs',
            'salah_revisions',
            'milestones',
        ]);

    $this->withToken($token)
        ->deleteJson('/api/v1/account', ['password' => 'wrong-pass'])
        ->assertUnprocessable();

    $this->withToken($token)
        ->deleteJson('/api/v1/account', ['password' => 'my-secret-pass'])
        ->assertOk();

    $this->assertSoftDeleted('users', ['id' => $user->id]);
    expect($user->tokens()->count())->toBe(0);
});
