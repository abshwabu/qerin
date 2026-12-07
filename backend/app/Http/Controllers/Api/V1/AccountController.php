<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\Api\V1\UserResource;
use App\Models\HifzPlan;
use App\Models\MemorizationRecord;
use App\Models\MemorizationSession;
use App\Models\Milestone;
use App\Models\NotificationPreference;
use App\Models\RestPeriod;
use App\Models\RevisionLog;
use App\Models\RevisionSchedule;
use App\Models\SalahRevision;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AccountController extends Controller
{
    public function export(Request $request): JsonResponse
    {
        $user = $request->user();

        return response()->json([
            'exported_at' => now()->toIso8601String(),
            'user' => new UserResource($user),
            'hifz_plans' => HifzPlan::query()->where('user_id', $user->id)->get(),
            'memorization_records' => MemorizationRecord::query()->where('user_id', $user->id)->get(),
            'memorization_sessions' => MemorizationSession::query()->where('user_id', $user->id)->get(),
            'revision_schedules' => RevisionSchedule::query()->where('user_id', $user->id)->get(),
            'revision_logs' => RevisionLog::query()->where('user_id', $user->id)->get(),
            'salah_revisions' => SalahRevision::query()->where('user_id', $user->id)->get(),
            'milestones' => Milestone::query()->where('user_id', $user->id)->get(),
            'rest_periods' => RestPeriod::query()->where('user_id', $user->id)->get(),
            'notification_preferences' => NotificationPreference::query()->where('user_id', $user->id)->first(),
        ]);
    }

    public function destroy(Request $request): JsonResponse
    {
        $request->validate([
            'password' => ['required', 'current_password'],
        ]);

        $user = $request->user();
        $user->tokens()->delete();
        $user->delete();

        return response()->json([
            'message' => 'Account scheduled for deletion.',
        ]);
    }
}
