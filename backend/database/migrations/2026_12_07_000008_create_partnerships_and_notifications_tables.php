<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('partnerships', function (Blueprint $table) {
            $table->id();
            $table->foreignId('requester_id')->constrained('users')->cascadeOnDelete();
            $table->foreignId('partner_id')->nullable()->constrained('users')->nullOnDelete();
            $table->string('invite_code', 16)->unique();
            $table->string('status', 20)->default('pending');
            $table->foreignId('blocked_by_id')->nullable()->constrained('users')->nullOnDelete();
            $table->string('report_reason')->nullable();
            $table->boolean('requester_share_milestones')->default(false);
            $table->boolean('partner_share_milestones')->default(false);
            $table->timestamp('paired_at')->nullable();
            $table->softDeletes();
            $table->timestamps();
        });

        Schema::create('partner_checkins', function (Blueprint $table) {
            $table->id();
            $table->foreignId('partnership_id')->constrained('partnerships')->cascadeOnDelete();
            $table->foreignId('sender_id')->constrained('users')->cascadeOnDelete();
            $table->foreignId('recipient_id')->constrained('users')->cascadeOnDelete();
            $table->string('type', 30);
            $table->string('message', 500);
            $table->softDeletes();
            $table->timestamps();
        });

        Schema::create('notification_preferences', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->unique()->constrained('users')->cascadeOnDelete();
            $table->string('fcm_token')->nullable();
            $table->boolean('session_reminder_enabled')->default(true);
            $table->boolean('revision_reminder_enabled')->default(true);
            $table->boolean('partner_encouragement_enabled')->default(true);
            $table->string('quiet_hours_start', 5)->default('22:00');
            $table->string('quiet_hours_end', 5)->default('05:00');
            $table->unsignedTinyInteger('max_non_partner_daily')->default(2);
            $table->timestamps();
        });

        Schema::create('notification_logs', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->string('type', 40);
            $table->string('title');
            $table->string('body');
            $table->timestamp('sent_at');
            $table->timestamps();

            $table->index(['user_id', 'sent_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('notification_logs');
        Schema::dropIfExists('notification_preferences');
        Schema::dropIfExists('partner_checkins');
        Schema::dropIfExists('partnerships');
    }
};
