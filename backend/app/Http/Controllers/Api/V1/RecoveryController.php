<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\RestPeriod;
use App\Services\RecoveryService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class RecoveryController extends Controller
{
    public function status(Request $request, RecoveryService $recoveryService): JsonResponse
    {
        return response()->json([
            'data' => $recoveryService->statusForUser($request->user()),
        ]);
    }

    public function startRest(Request $request, RecoveryService $recoveryService): JsonResponse
    {
        $validated = $request->validate([
            'days' => ['required', 'integer', 'min:1', 'max:30'],
            'reason' => ['nullable', 'string', 'max:255'],
        ]);

        $rest = $recoveryService->startRestPeriod(
            $request->user(),
            (int) $validated['days'],
            $validated['reason'] ?? null
        );

        return response()->json([
            'data' => [
                'id' => $rest->id,
                'starts_at' => $rest->starts_at->toDateString(),
                'ends_at' => $rest->ends_at->toDateString(),
                'reason' => $rest->reason,
                'is_active' => $rest->is_active,
            ],
            'status' => $recoveryService->statusForUser($request->user()),
        ], 201);
    }

    public function resume(Request $request, RecoveryService $recoveryService): JsonResponse
    {
        RestPeriod::query()
            ->where('user_id', $request->user()->id)
            ->where('is_active', true)
            ->update(['is_active' => false]);

        return response()->json([
            'status' => $recoveryService->statusForUser($request->user()),
        ]);
    }
}
