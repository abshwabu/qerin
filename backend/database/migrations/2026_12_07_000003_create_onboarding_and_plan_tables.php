<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->string('level', 20)->default('beginner')->after('preferred_language');
            $table->timestamp('onboarding_completed_at')->nullable()->after('is_admin');
        });

        Schema::create('hifz_plans', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->string('level', 20)->default('beginner');
            $table->boolean('has_teacher')->default(false);
            $table->string('social_mode', 20)->default('independent');
            $table->unsignedSmallInteger('daily_minutes')->default(15);
            $table->unsignedTinyInteger('daily_lines')->default(3);
            $table->string('session_time', 20)->default('fajr');
            $table->string('custom_session_time', 16)->nullable();
            $table->string('revision_preference', 20)->default('balanced');
            $table->foreignId('starting_surah_id')->nullable()->constrained('surahs')->nullOnDelete();
            $table->json('pathway_surah_ids');
            $table->boolean('is_active')->default(true);
            $table->softDeletes();
            $table->timestamps();
        });

        Schema::create('memorization_records', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->foreignId('surah_id')->constrained('surahs')->cascadeOnDelete();
            $table->unsignedSmallInteger('start_ayah');
            $table->unsignedSmallInteger('end_ayah');
            $table->string('status', 20)->default('memorized');
            $table->string('quality', 20)->default('moderate');
            $table->timestamp('next_review_at')->nullable();
            $table->timestamp('last_reviewed_at')->nullable();
            $table->unsignedInteger('review_count')->default(0);
            $table->softDeletes();
            $table->timestamps();

            $table->unique(['user_id', 'surah_id', 'start_ayah', 'end_ayah'], 'memorization_records_user_surah_range_unique');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('memorization_records');
        Schema::dropIfExists('hifz_plans');

        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn(['level', 'onboarding_completed_at']);
        });
    }
};
