<?php

use App\Http\Controllers\Api\V1\AccountController;
use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\HifzPlanController;
use App\Http\Controllers\Api\V1\JourneyController;
use App\Http\Controllers\Api\V1\MemorizationSessionController;
use App\Http\Controllers\Api\V1\NotificationPreferenceController;
use App\Http\Controllers\Api\V1\OnboardingController;
use App\Http\Controllers\Api\V1\PartnerController;
use App\Http\Controllers\Api\V1\PortionController;
use App\Http\Controllers\Api\V1\ProfileController;
use App\Http\Controllers\Api\V1\QuranController;
use App\Http\Controllers\Api\V1\RecoveryController;
use App\Http\Controllers\Api\V1\RevisionController;
use App\Http\Controllers\Api\V1\SalahRevisionController;
use App\Http\Controllers\Api\V1\SyncController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->middleware('throttle:api')->group(function () {
    Route::prefix('auth')->middleware('throttle:auth')->group(function () {
        Route::post('/register', [AuthController::class, 'register']);
        Route::post('/login', [AuthController::class, 'login']);
        Route::post('/forgot-password', [AuthController::class, 'forgotPassword']);
        Route::post('/reset-password', [AuthController::class, 'resetPassword']);

        Route::get('/surahs', [QuranController::class, 'surahs']);
        Route::get('/surahs/{id}/ayahs', [QuranController::class, 'ayahs']);
        Route::get('/portions/suggest', [PortionController::class, 'suggest']);

        Route::middleware('auth:sanctum')->group(function () {
            Route::post('/logout', [AuthController::class, 'logout']);
        });
    });

    Route::get('/surahs', [QuranController::class, 'surahs']);
    Route::get('/surahs/{id}/ayahs', [QuranController::class, 'ayahs']);
    Route::get('/portions/suggest', [PortionController::class, 'suggest']);

    Route::middleware('auth:sanctum')->group(function () {
        Route::get('/profile', [ProfileController::class, 'show']);
        Route::patch('/profile', [ProfileController::class, 'update']);

        Route::post('/onboarding', [OnboardingController::class, 'store']);
        Route::get('/hifz-plan', [HifzPlanController::class, 'show']);
        Route::patch('/hifz-plan', [HifzPlanController::class, 'update']);
        Route::get('/memorization-records', [HifzPlanController::class, 'records']);

        Route::get('/sessions/today', [MemorizationSessionController::class, 'today']);
        Route::post('/sessions/complete', [MemorizationSessionController::class, 'complete']);

        Route::get('/revisions/dashboard', [RevisionController::class, 'dashboard']);
        Route::post('/revisions/{schedule}/complete', [RevisionController::class, 'complete']);

        Route::get('/salah-revisions', [SalahRevisionController::class, 'index']);
        Route::post('/salah-revisions/plan', [SalahRevisionController::class, 'plan']);
        Route::post('/salah-revisions/log', [SalahRevisionController::class, 'log']);

        Route::get('/journey', [JourneyController::class, 'index']);
        Route::get('/recovery/status', [RecoveryController::class, 'status']);
        Route::post('/recovery/rest', [RecoveryController::class, 'startRest']);
        Route::post('/recovery/resume', [RecoveryController::class, 'resume']);

        Route::get('/partners/active', [PartnerController::class, 'active']);
        Route::post('/partners/invite', [PartnerController::class, 'invite']);
        Route::post('/partners/accept', [PartnerController::class, 'accept']);
        Route::patch('/partners/privacy', [PartnerController::class, 'updatePrivacy']);
        Route::post('/partners/{partnership}/checkin', [PartnerController::class, 'sendCheckin']);
        Route::post('/partners/{partnership}/unpair', [PartnerController::class, 'unpair']);
        Route::post('/partners/{partnership}/block', [PartnerController::class, 'block']);

        Route::get('/notifications/preferences', [NotificationPreferenceController::class, 'show']);
        Route::patch('/notifications/preferences', [NotificationPreferenceController::class, 'update']);

        Route::post('/sync', [SyncController::class, 'sync']);
        Route::get('/account/export', [AccountController::class, 'export']);
        Route::delete('/account', [AccountController::class, 'destroy']);
    });
});
