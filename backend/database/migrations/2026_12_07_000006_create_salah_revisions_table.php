<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('salah_revisions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->cascadeOnDelete();
            $table->foreignId('portion_id')->nullable()->constrained('portions')->nullOnDelete();
            $table->foreignId('surah_id')->constrained('surahs')->cascadeOnDelete();
            $table->unsignedSmallInteger('start_ayah');
            $table->unsignedSmallInteger('end_ayah');
            $table->string('prayer', 20);
            $table->string('type', 30);
            $table->date('date');
            $table->softDeletes();
            $table->timestamps();

            $table->index(['user_id', 'date', 'prayer']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('salah_revisions');
    }
};
