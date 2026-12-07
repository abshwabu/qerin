<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('memorization_sessions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->foreignId('surah_id')->constrained('surahs')->cascadeOnDelete();
            $table->foreignId('portion_id')->nullable()->constrained('portions')->nullOnDelete();
            $table->unsignedSmallInteger('start_ayah');
            $table->unsignedSmallInteger('end_ayah');
            $table->string('line_reference', 64)->nullable();
            $table->unsignedTinyInteger('current_step')->default(1);
            $table->json('checklist_state')->nullable();
            $table->boolean('confirmed_attempted')->default(false);
            $table->boolean('confirmed_self_tested')->default(false);
            $table->string('recall_quality', 20)->nullable();
            $table->string('status', 20)->default('in_progress');
            $table->string('client_session_id', 64);
            $table->timestamp('completed_at')->nullable();
            $table->softDeletes();
            $table->timestamps();

            $table->unique(['user_id', 'client_session_id'], 'memorization_sessions_user_client_unique');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('memorization_sessions');
    }
};
