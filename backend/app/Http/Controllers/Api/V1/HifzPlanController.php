<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\UpdateHifzPlanRequest;
use App\Http\Resources\Api\V1\HifzPlanResource;
use App\Http\Resources\Api\V1\MemorizationRecordResource;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class HifzPlanController extends Controller
{
    public function show(Request $request): JsonResponse
    {
        $user = $request->user();
        $plan = $user->activeHifzPlan()->firstOrFail();

        return response()->json([
            'data' => new HifzPlanResource($plan),
            'memorized_count' => $user->memorizationRecords()->where('status', 'memorized')->count(),
        ]);
    }

    public function update(UpdateHifzPlanRequest $request): JsonResponse
    {
        $user = $request->user();
        $plan = $user->activeHifzPlan()->firstOrFail();

        $validated = $request->validated();
        $plan->update($validated);

        if (isset($validated['daily_minutes'])) {
            $user->update(['daily_goal_minutes' => $validated['daily_minutes']]);
        }

        return response()->json([
            'data' => new HifzPlanResource($plan->fresh()),
            'memorized_count' => $user->memorizationRecords()->where('status', 'memorized')->count(),
        ]);
    }

    public function records(Request $request): AnonymousResourceCollection
    {
        $records = $request->user()
            ->memorizationRecords()
            ->with('surah')
            ->orderBy('surah_id')
            ->get();

        return MemorizationRecordResource::collection($records);
    }
}
