<?php

namespace App\Providers;

use App\Models\HifzPlan;
use App\Models\MemorizationRecord;
use App\Models\MemorizationSession;
use App\Models\Partnership;
use App\Models\RevisionSchedule;
use App\Models\SalahRevision;
use App\Policies\HifzPlanPolicy;
use App\Policies\MemorizationRecordPolicy;
use App\Policies\MemorizationSessionPolicy;
use App\Policies\PartnershipPolicy;
use App\Policies\RevisionSchedulePolicy;
use App\Policies\SalahRevisionPolicy;
use Illuminate\Auth\Notifications\ResetPassword;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        ResetPassword::createUrlUsing(function (object $notifiable, string $token): string {
            return config('app.url').'/reset-password?token='.$token.'&email='.urlencode($notifiable->email);
        });

        Gate::policy(HifzPlan::class, HifzPlanPolicy::class);
        Gate::policy(MemorizationRecord::class, MemorizationRecordPolicy::class);
        Gate::policy(MemorizationSession::class, MemorizationSessionPolicy::class);
        Gate::policy(RevisionSchedule::class, RevisionSchedulePolicy::class);
        Gate::policy(SalahRevision::class, SalahRevisionPolicy::class);
        Gate::policy(Partnership::class, PartnershipPolicy::class);

        RateLimiter::for('api', function (Request $request) {
            return Limit::perMinute(60)->by($request->user()?->id ?: $request->ip());
        });

        RateLimiter::for('auth', function (Request $request) {
            return Limit::perMinute(10)->by($request->ip());
        });
    }
}
