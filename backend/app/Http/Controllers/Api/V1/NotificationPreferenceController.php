<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Services\NotificationService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class NotificationPreferenceController extends Controller
{
    public function show(Request $request, NotificationService $service): JsonResponse
    {
        return response()->json([
            'data' => $service->preferencesFor($request->user()),
        ]);
    }

    public function update(Request $request, NotificationService $service): JsonResponse
    {
        $validated = $request->validate([
            'fcm_token' => ['sometimes', 'nullable', 'string', 'max:255'],
            'session_reminder_enabled' => ['sometimes', 'boolean'],
            'revision_reminder_enabled' => ['sometimes', 'boolean'],
            'partner_encouragement_enabled' => ['sometimes', 'boolean'],
            'quiet_hours_start' => ['sometimes', 'regex:/^\d{2}:\d{2}$/'],
            'quiet_hours_end' => ['sometimes', 'regex:/^\d{2}:\d{2}$/'],
            'max_non_partner_daily' => ['sometimes', 'integer', 'min:0', 'max:5'],
        ]);

        $prefs = $service->preferencesFor($request->user());
        $prefs->update($validated);

        return response()->json([
            'data' => $prefs->fresh(),
        ]);
    }
}
