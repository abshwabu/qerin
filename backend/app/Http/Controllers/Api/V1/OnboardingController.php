<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\OnboardingRequest;
use App\Http\Resources\Api\V1\HifzPlanResource;
use App\Http\Resources\Api\V1\UserResource;
use App\Services\HifzPlanGenerator;
use Illuminate\Http\JsonResponse;

class OnboardingController extends Controller
{
    public function store(OnboardingRequest $request, HifzPlanGenerator $generator): JsonResponse
    {
        $user = $request->user();
        $plan = $generator->createFromOnboarding($user, $request->validated());

        return response()->json([
            'user' => new UserResource($user->fresh()),
            'plan' => new HifzPlanResource($plan),
            'memorized_count' => $user->memorizationRecords()->where('status', 'memorized')->count(),
        ], 201);
    }
}
