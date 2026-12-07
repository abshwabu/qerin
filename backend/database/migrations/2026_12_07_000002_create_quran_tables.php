<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('surahs', function (Blueprint $table) {
            $table->id();
            $table->unsignedSmallInteger('number')->unique();
            $table->string('name_arabic');
            $table->string('name_english');
            $table->string('name_transliteration');
            $table->string('revelation_place', 20);
            $table->unsignedSmallInteger('ayah_count');
            $table->unsignedSmallInteger('page_start');
            $table->unsignedSmallInteger('page_end');
            $table->timestamps();
        });

        Schema::create('ayahs', function (Blueprint $table) {
            $table->id();
            $table->foreignId('surah_id')->constrained('surahs')->cascadeOnDelete();
            $table->unsignedSmallInteger('number_in_surah');
            $table->unsignedInteger('global_number')->unique();
            $table->string('verse_key', 10)->unique();
            $table->text('text_uthmani');
            $table->unsignedTinyInteger('juz_number');
            $table->unsignedSmallInteger('hizb_number');
            $table->unsignedSmallInteger('rub_el_hizb_number');
            $table->unsignedSmallInteger('page_number')->index();
            $table->unsignedTinyInteger('line_start')->nullable();
            $table->unsignedTinyInteger('line_end')->nullable();
            $table->boolean('sajda')->default(false);
            $table->timestamps();

            $table->unique(['surah_id', 'number_in_surah']);
        });

        Schema::create('mushaf_lines', function (Blueprint $table) {
            $table->id();
            $table->unsignedSmallInteger('page_number');
            $table->unsignedTinyInteger('line_number');
            $table->foreignId('surah_id')->constrained('surahs')->cascadeOnDelete();
            $table->foreignId('start_ayah_id')->constrained('ayahs')->cascadeOnDelete();
            $table->foreignId('end_ayah_id')->constrained('ayahs')->cascadeOnDelete();
            $table->unsignedSmallInteger('start_ayah_number');
            $table->unsignedSmallInteger('end_ayah_number');
            $table->timestamps();

            $table->unique(['page_number', 'line_number', 'surah_id']);
        });

        Schema::create('portions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('surah_id')->constrained('surahs')->cascadeOnDelete();
            $table->unsignedSmallInteger('start_ayah');
            $table->unsignedSmallInteger('end_ayah');
            $table->string('line_reference', 64);
            $table->unsignedSmallInteger('page_number');
            $table->unsignedTinyInteger('line_count');
            $table->unsignedInteger('sequence_order')->unique();
            $table->timestamps();
        });

        Schema::create('reciters', function (Blueprint $table) {
            $table->id();
            $table->string('slug', 64)->unique();
            $table->string('name');
            $table->string('name_arabic')->nullable();
            $table->string('style', 64)->nullable();
            $table->string('base_url');
            $table->boolean('is_active')->default(true);
            $table->timestamps();
        });

        Schema::create('ayah_audios', function (Blueprint $table) {
            $table->id();
            $table->foreignId('reciter_id')->constrained('reciters')->cascadeOnDelete();
            $table->foreignId('ayah_id')->constrained('ayahs')->cascadeOnDelete();
            $table->string('audio_url');
            $table->timestamps();

            $table->unique(['reciter_id', 'ayah_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('ayah_audios');
        Schema::dropIfExists('reciters');
        Schema::dropIfExists('portions');
        Schema::dropIfExists('mushaf_lines');
        Schema::dropIfExists('ayahs');
        Schema::dropIfExists('surahs');
    }
};
