<?php

use App\Models\User;
use Laravel\Sanctum\Sanctum;

it('requires authentication to view profile', function () {
    $this->getJson('/api/v1/profile')->assertUnauthorized();
});

it('returns authenticated user profile', function () {
    $user = User::factory()->create([
        'preferred_language' => 'en',
        'daily_goal_minutes' => 15,
    ]);

    Sanctum::actingAs($user);

    $this->getJson('/api/v1/profile')
        ->assertOk()
        ->assertJsonPath('data.id', $user->id)
        ->assertJsonPath('data.email', $user->email);
});

it('updates preferred language and daily goal', function () {
    $user = User::factory()->create([
        'preferred_language' => 'en',
        'daily_goal_minutes' => 15,
    ]);

    Sanctum::actingAs($user);

    $this->patchJson('/api/v1/profile', [
        'preferred_language' => 'ar',
        'daily_goal_minutes' => 20,
    ])
        ->assertOk()
        ->assertJsonPath('data.preferred_language', 'ar')
        ->assertJsonPath('data.daily_goal_minutes', 20);
});

it('soft deletes user records instead of hard deleting', function () {
    $user = User::factory()->create();
    $user->delete();

    $this->assertSoftDeleted('users', ['id' => $user->id]);
});
