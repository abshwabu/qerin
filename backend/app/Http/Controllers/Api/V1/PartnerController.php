<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\MemorizationSession;
use App\Models\Milestone;
use App\Models\PartnerCheckin;
use App\Models\Partnership;
use App\Models\RevisionLog;
use App\Models\User;
use App\Services\MilestoneService;
use App\Services\NotificationService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

class PartnerController extends Controller
{
    public function active(Request $request): JsonResponse
    {
        $user = $request->user();

        $partnership = Partnership::query()
            ->with(['requester:id,name', 'partner:id,name'])
            ->whereIn('status', ['pending', 'active'])
            ->where(function ($q) use ($user): void {
                $q->where('requester_id', $user->id)
                    ->orWhere('partner_id', $user->id);
            })
            ->latest('id')
            ->first();

        if (! $partnership) {
            return response()->json(['partnership' => null]);
        }

        $partnerUser = $partnership->otherUserFor($user->id);
        $partnerStatus = null;

        if ($partnership->status === 'active' && $partnerUser) {
            $partnerSharesMilestones = $partnership->requester_id === $user->id
                ? $partnership->partner_share_milestones
                : $partnership->requester_share_milestones;

            $partnerStatus = $this->buildLimitedPartnerStatus($partnerUser, $partnerSharesMilestones);
        }

        $myShareMilestones = $partnership->requester_id === $user->id
            ? $partnership->requester_share_milestones
            : $partnership->partner_share_milestones;

        $checkins = PartnerCheckin::query()
            ->where('partnership_id', $partnership->id)
            ->latest('id')
            ->limit(20)
            ->get(['id', 'sender_id', 'recipient_id', 'type', 'message', 'created_at']);

        return response()->json([
            'partnership' => [
                'id' => $partnership->id,
                'invite_code' => $partnership->invite_code,
                'status' => $partnership->status,
                'share_my_milestones' => $myShareMilestones,
                'paired_at' => $partnership->paired_at?->toIso8601String(),
                'partner' => $partnerUser ? [
                    'id' => $partnerUser->id,
                    'name' => $partnerUser->name,
                ] : null,
            ],
            'partner_status' => $partnerStatus,
            'checkins' => $checkins,
        ]);
    }

    public function invite(Request $request): JsonResponse
    {
        $user = $request->user();

        $existing = Partnership::query()
            ->where('requester_id', $user->id)
            ->where('status', 'pending')
            ->first();

        if ($existing) {
            return response()->json([
                'id' => $existing->id,
                'invite_code' => $existing->invite_code,
                'status' => $existing->status,
            ]);
        }

        $partnership = Partnership::create([
            'requester_id' => $user->id,
            'invite_code' => strtoupper(Str::random(8)),
            'status' => 'pending',
        ]);

        return response()->json([
            'id' => $partnership->id,
            'invite_code' => $partnership->invite_code,
            'status' => $partnership->status,
        ], 201);
    }

    public function accept(Request $request): JsonResponse
    {
        $user = $request->user();
        $validated = $request->validate([
            'invite_code' => ['required', 'string', 'max:16'],
        ]);

        $partnership = Partnership::query()
            ->where('invite_code', strtoupper(trim($validated['invite_code'])))
            ->where('status', 'pending')
            ->firstOrFail();

        abort_if($partnership->requester_id === $user->id, 422, 'Cannot pair with yourself.');

        $partnership->update([
            'partner_id' => $user->id,
            'status' => 'active',
            'paired_at' => now(),
        ]);

        return response()->json([
            'id' => $partnership->id,
            'status' => $partnership->status,
            'paired_at' => $partnership->paired_at?->toIso8601String(),
        ]);
    }

    public function updatePrivacy(Request $request): JsonResponse
    {
        $user = $request->user();
        $validated = $request->validate([
            'share_milestones' => ['required', 'boolean'],
        ]);

        $partnership = Partnership::query()
            ->where('status', 'active')
            ->where(function ($q) use ($user): void {
                $q->where('requester_id', $user->id)
                    ->orWhere('partner_id', $user->id);
            })
            ->latest('id')
            ->firstOrFail();

        if ($partnership->requester_id === $user->id) {
            $partnership->update(['requester_share_milestones' => $validated['share_milestones']]);
        } else {
            $partnership->update(['partner_share_milestones' => $validated['share_milestones']]);
        }

        return response()->json([
            'share_my_milestones' => $validated['share_milestones'],
        ]);
    }

    public function sendCheckin(
        Request $request,
        Partnership $partnership,
        MilestoneService $milestoneService,
        NotificationService $notificationService
    ): JsonResponse {
        $user = $request->user();
        abort_unless($partnership->involvesUser($user->id) && $partnership->status === 'active', 403);

        $validated = $request->validate([
            'type' => ['required', 'string', Rule::in(['encouragement', 'weekly_checkin', 'help_me_return'])],
            'message' => ['required', 'string', 'max:500'],
        ]);

        $recipient = $partnership->otherUserFor($user->id);
        abort_unless($recipient !== null, 422);

        $checkin = PartnerCheckin::create([
            'partnership_id' => $partnership->id,
            'sender_id' => $user->id,
            'recipient_id' => $recipient->id,
            'type' => $validated['type'],
            'message' => $validated['message'],
        ]);

        $milestoneService->unlockCommunityFirstCheckin($user);

        $notificationService->sendIfAllowed(
            $recipient,
            'partner_encouragement',
            "{$user->name} sent an encouragement",
            $validated['message']
        );

        return response()->json([
            'data' => $checkin,
        ], 201);
    }

    public function unpair(Request $request, Partnership $partnership): JsonResponse
    {
        abort_unless($partnership->involvesUser($request->user()->id), 403);
        $partnership->update(['status' => 'unpaired']);

        return response()->json(['status' => 'unpaired']);
    }

    public function block(Request $request, Partnership $partnership): JsonResponse
    {
        abort_unless($partnership->involvesUser($request->user()->id), 403);
        $validated = $request->validate([
            'reason' => ['nullable', 'string', 'max:255'],
        ]);

        $partnership->update([
            'status' => 'blocked',
            'blocked_by_id' => $request->user()->id,
            'report_reason' => $validated['reason'] ?? null,
        ]);

        return response()->json(['status' => 'blocked']);
    }

    /**
     * Strictly limited status:
     * - completed_session_today (bool)
     * - streak-free consistency summary
     * - milestones ONLY if partner explicitly opted in
     * NEVER exposes Salah data, recall quality, or surah/ayah details.
     *
     * @return array<string, mixed>
     */
    private function buildLimitedPartnerStatus(User $partner, bool $shareMilestones): array
    {
        $today = now()->toDateString();

        $completedToday = MemorizationSession::query()
            ->where('user_id', $partner->id)
            ->where('status', 'completed')
            ->whereDate('completed_at', $today)
            ->exists()
            || RevisionLog::query()
                ->where('user_id', $partner->id)
                ->whereDate('reviewed_at', $today)
                ->exists();

        $thirtyDaysAgo = now()->subDays(29)->startOfDay();
        $sevenDaysAgo = now()->subDays(6)->startOfDay();

        $sessionDates = MemorizationSession::query()
            ->where('user_id', $partner->id)
            ->where('status', 'completed')
            ->where('completed_at', '>=', $thirtyDaysAgo)
            ->pluck('completed_at')
            ->map(fn ($dt) => $dt->toDateString());

        $revisionDates = RevisionLog::query()
            ->where('user_id', $partner->id)
            ->where('reviewed_at', '>=', $thirtyDaysAgo)
            ->pluck('reviewed_at')
            ->map(fn ($dt) => $dt->toDateString());

        $activeDates = $sessionDates->merge($revisionDates)->unique();

        $activeLast7 = $activeDates
            ->filter(fn (string $d) => $d >= $sevenDaysAgo->toDateString())
            ->count();

        $milestones = $shareMilestones
            ? Milestone::query()
                ->where('user_id', $partner->id)
                ->orderByDesc('unlocked_at')
                ->get(['key', 'category', 'title', 'unlocked_at'])
            : [];

        return [
            'completed_session_today' => $completedToday,
            'consistency_summary' => [
                'active_days_last_7' => $activeLast7,
                'active_days_last_30' => $activeDates->count(),
            ],
            'shared_milestones' => $milestones,
        ];
    }
}
