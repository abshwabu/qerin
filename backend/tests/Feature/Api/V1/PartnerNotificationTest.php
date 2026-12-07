<?php

use App\Models\Milestone;
use App\Models\SalahRevision;
use App\Models\Surah;
use App\Models\User;
use App\Services\NotificationService;
use Carbon\Carbon;
use Laravel\Sanctum\Sanctum;

it('pairs two users, enforces private-by-default visibility rules, and exchanges encouragement', function () {
    $this->artisan('quran:import')->assertSuccessful();

    $alice = User::factory()->create(['name' => 'Alice']);
    $bob = User::factory()->create(['name' => 'Bob']);

    $ikhlas = Surah::where('number', 112)->firstOrFail();

    // Bob has Salah data and a Milestone (not shared by default)
    SalahRevision::create([
        'user_id' => $bob->id,
        'surah_id' => $ikhlas->id,
        'start_ayah' => 1,
        'end_ayah' => 4,
        'prayer' => 'fajr',
        'type' => 'recited_in_salah',
        'date' => now()->toDateString(),
    ]);

    Milestone::create([
        'user_id' => $bob->id,
        'key' => 'beginning_first_lines',
        'category' => 'beginning',
        'title' => 'First Steps',
        'description' => 'First lines memorized',
        'unlocked_at' => now(),
    ]);

    // Alice creates an invite code
    Sanctum::actingAs($alice);
    $invite = $this->postJson('/api/v1/partners/invite')->assertCreated();
    $code = $invite->json('invite_code');
    $partnershipId = $invite->json('id');

    // Bob accepts the invite
    Sanctum::actingAs($bob);
    $this->postJson('/api/v1/partners/accept', ['invite_code' => $code])
        ->assertOk()
        ->assertJsonPath('status', 'active');

    // Alice views Bob's limited status -> milestones hidden by default, no Salah or recall data
    Sanctum::actingAs($alice);
    $statusResp = $this->getJson('/api/v1/partners/active')
        ->assertOk()
        ->assertJsonPath('partner_status.completed_session_today', false)
        ->assertJsonCount(0, 'partner_status.shared_milestones');

    expect($statusResp->json('partner_status'))
        ->not->toHaveKey('salah')
        ->not->toHaveKey('recall_quality');

    // Bob opts in to share milestones
    Sanctum::actingAs($bob);
    $this->patchJson('/api/v1/partners/privacy', ['share_milestones' => true])
        ->assertOk();

    Sanctum::actingAs($alice);
    $this->getJson('/api/v1/partners/active')
        ->assertOk()
        ->assertJsonCount(1, 'partner_status.shared_milestones');

    // Alice sends encouragement -> unlocks community_first_checkin
    $this->postJson("/api/v1/partners/{$partnershipId}/checkin", [
        'type' => 'encouragement',
        'message' => 'May Allah bless your Hifz today!',
    ])->assertCreated();

    expect(Milestone::where('user_id', $alice->id)->where('key', 'community_first_checkin')->exists())
        ->toBeTrue();

    // Unpair anytime
    $this->postJson("/api/v1/partners/{$partnershipId}/unpair")
        ->assertOk()
        ->assertJsonPath('status', 'unpaired');
});

it('respects notification preferences, quiet hours, and 2/day non-partner cap', function () {
    $user = User::factory()->create();
    Sanctum::actingAs($user);

    $this->patchJson('/api/v1/notifications/preferences', [
        'session_reminder_enabled' => true,
        'revision_reminder_enabled' => true,
        'partner_encouragement_enabled' => false,
        'quiet_hours_start' => '22:00',
        'quiet_hours_end' => '05:00',
    ])->assertOk();

    $service = app(NotificationService::class);
    $daytime = Carbon::parse('2026-12-07 14:00:00');
    $quietNight = Carbon::parse('2026-12-07 23:30:00');

    // Quiet hours block
    expect($service->sendIfAllowed($user, 'session_reminder', 'T', 'B', $quietNight))->toBeNull();

    // Disabled partner encouragement blocked
    expect($service->sendIfAllowed($user, 'partner_encouragement', 'T', 'B', $daytime))->toBeNull();

    // Non-partner cap = 2 per day
    expect($service->sendIfAllowed($user, 'session_reminder', '1', 'B', $daytime))->not->toBeNull();
    expect($service->sendIfAllowed($user, 'revision_reminder', '2', 'B', $daytime))->not->toBeNull();
    expect($service->sendIfAllowed($user, 'session_reminder', '3', 'B', $daytime))->toBeNull();
});
