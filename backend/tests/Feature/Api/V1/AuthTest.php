<?php

use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Password;

it('registers a new user and returns a sanctum token', function () {
    $response = $this->postJson('/api/v1/auth/register', [
        'name' => 'Amina Yusuf',
        'email' => 'amina@example.com',
        'password' => 'password123',
        'password_confirmation' => 'password123',
        'preferred_language' => 'am',
        'daily_goal_minutes' => 15,
    ]);

    $response->assertCreated()
        ->assertJsonStructure([
            'token',
            'user' => ['id', 'name', 'email', 'preferred_language', 'daily_goal_minutes'],
        ])
        ->assertJsonPath('user.preferred_language', 'am')
        ->assertJsonPath('user.daily_goal_minutes', 15);

    $this->assertDatabaseHas('users', [
        'email' => 'amina@example.com',
        'preferred_language' => 'am',
    ]);
});

it('validates registration input and rejects duplicate email', function () {
    User::factory()->create(['email' => 'taken@example.com']);

    $response = $this->postJson('/api/v1/auth/register', [
        'name' => '',
        'email' => 'taken@example.com',
        'password' => 'short',
        'password_confirmation' => 'mismatch',
        'preferred_language' => 'fr',
    ]);

    $response->assertUnprocessable()
        ->assertJsonValidationErrors(['name', 'email', 'password', 'preferred_language']);
});

it('logs in an existing user with valid credentials', function () {
    $user = User::factory()->create([
        'email' => 'bilal@example.com',
        'password' => Hash::make('secret1234'),
        'preferred_language' => 'ar',
    ]);

    $response = $this->postJson('/api/v1/auth/login', [
        'email' => 'bilal@example.com',
        'password' => 'secret1234',
    ]);

    $response->assertOk()
        ->assertJsonStructure(['token', 'user'])
        ->assertJsonPath('user.id', $user->id)
        ->assertJsonPath('user.preferred_language', 'ar');
});

it('rejects login with invalid credentials', function () {
    User::factory()->create([
        'email' => 'bilal@example.com',
        'password' => Hash::make('secret1234'),
    ]);

    $response = $this->postJson('/api/v1/auth/login', [
        'email' => 'bilal@example.com',
        'password' => 'wrong-password',
    ]);

    $response->assertUnprocessable()
        ->assertJsonValidationErrors(['email']);
});

it('logs out and revokes the current access token', function () {
    $user = User::factory()->create();
    $token = $user->createToken('mobile')->plainTextToken;

    $this->withToken($token)
        ->postJson('/api/v1/auth/logout')
        ->assertOk();

    expect($user->tokens()->count())->toBe(0);
});

it('accepts forgot password requests neutrally', function () {
    User::factory()->create(['email' => 'reset@example.com']);

    $this->postJson('/api/v1/auth/forgot-password', [
        'email' => 'reset@example.com',
    ])->assertOk();
});

it('resets password with a valid token', function () {
    $user = User::factory()->create([
        'email' => 'reset@example.com',
        'password' => Hash::make('oldpassword'),
    ]);

    $token = Password::createToken($user);

    $this->postJson('/api/v1/auth/reset-password', [
        'token' => $token,
        'email' => 'reset@example.com',
        'password' => 'newpassword123',
        'password_confirmation' => 'newpassword123',
    ])->assertOk();

    expect(Hash::check('newpassword123', $user->fresh()->password))->toBeTrue();
});
