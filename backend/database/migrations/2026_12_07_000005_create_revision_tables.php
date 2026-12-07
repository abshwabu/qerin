<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('revision_schedules', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->foreignId('memorization_record_id')->nullable()->constrained('memorization_records')->nullOnDelete();
            $table->foreignId('surah_id')->constrained('surahs')->cascadeOnDelete();
            $table->unsignedSmallInteger('start_ayah');
            $table->unsignedSmallInteger('end_ayah');
            $table->string('category', 30)->default('new_hifz');
            $table->date('due_date');
            $table->unsignedSmallInteger('interval_days')->default(1);
            $table->decimal('ease_factor', 4, 2)->default(2.00);
            $table->unsignedSmallInteger('lapse_count')->default(0);
            $table->unsignedSmallInteger('consecutive_strong')->default(0);
            $table->string('last_quality', 20)->nullable();
            $table->string('completion_status', 20)->default('pending');
            $table->timestamp('last_reviewed_at')->nullable();
            $table->softDeletes();
            $table->timestamps();

            $table->unique(['user_id', 'surah_id', 'start_ayah', 'end_ayah'], 'revision_schedules_user_surah_range_unique');
            $table->index(['user_id', 'due_date']);
        });

        Schema::create('revision_logs', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->foreignId('revision_schedule_id')->constrained('revision_schedules')->cascadeOnDelete();
            $table->foreignId('surah_id')->constrained('surahs')->cascadeOnDelete();
            $table->unsignedSmallInteger('start_ayah');
            $table->unsignedSmallInteger('end_ayah');
            $table->string('quality', 20);
            $table->unsignedSmallInteger('previous_interval_days');
            $table->unsignedSmallInteger('new_interval_days');
            $table->string('client_log_id', 64)->nullable();
            $table->timestamp('reviewed_at');
            $table->softDeletes();
            $table->timestamps();

            $table->unique(['user_id', 'client_log_id'], 'revision_logs_user_client_unique');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('revision_logs');
        Schema::dropIfExists('revision_schedules');
    }
};
