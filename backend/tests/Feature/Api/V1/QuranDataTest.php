<?php

use App\Console\Commands\QuranImportCommand;
use App\Models\Ayah;
use App\Models\AyahAudio;
use App\Models\MushafLine;
use App\Models\Portion;
use App\Models\Reciter;
use App\Models\Surah;

it('imports 114 surahs, 6236 ayahs, consistent mushaf lines, portions, and verified checksum', function () {
    $this->artisan('quran:import')->assertSuccessful();

    expect(Surah::count())->toBe(114)
        ->and(Ayah::count())->toBe(6236)
        ->and(MushafLine::count())->toBeGreaterThan(6000)
        ->and(Portion::count())->toBeGreaterThan(1000)
        ->and(Reciter::count())->toBe(3)
        ->and(AyahAudio::count())->toBe(6236 * 3);

    $expectedChecksum = trim((string) file_get_contents(database_path('data/quran_uthmani_v4.sha256')));

    $actualLines = Ayah::query()
        ->orderBy('global_number')
        ->get(['verse_key', 'text_uthmani'])
        ->map(fn (Ayah $a) => "{$a->verse_key}|{$a->text_uthmani}")
        ->implode("\n");

    expect(hash('sha256', $actualLines))->toBe($expectedChecksum);

    $inconsistentAyahs = Ayah::query()
        ->whereColumn('number_in_surah', '<', \Illuminate\Support\Facades\DB::raw('1'))
        ->count();
    expect($inconsistentAyahs)->toBe(0);
});

it('lists all 114 surahs and returns ayahs and suggested 3-5 line portions via API', function () {
    $this->artisan('quran:import')->assertSuccessful();

    $surahsResponse = $this->getJson('/api/v1/surahs');
    $surahsResponse->assertOk()
        ->assertJsonCount(114, 'data')
        ->assertJsonPath('data.0.number', 1)
        ->assertJsonPath('data.0.name_transliteration', 'Al-Fatihah');

    $fatihahResponse = $this->getJson('/api/v1/surahs/1/ayahs');
    $fatihahResponse->assertOk()
        ->assertJsonCount(7, 'data')
        ->assertJsonPath('data.0.verse_key', '1:1');

    expect($fatihahResponse->json('data.0.audio_url'))
        ->toStartWith('https://everyayah.com/data/Alafasy_128kbps/001001.mp3');

    $rangeResponse = $this->getJson('/api/v1/surahs/2/ayahs?start_ayah=1&end_ayah=5');
    $rangeResponse->assertOk()
        ->assertJsonCount(5, 'data')
        ->assertJsonPath('data.0.verse_key', '2:1')
        ->assertJsonPath('data.4.verse_key', '2:5');

    $suggestResponse = $this->getJson('/api/v1/portions/suggest');
    $suggestResponse->assertOk()
        ->assertJsonStructure([
            'data' => ['id', 'surah_id', 'start_ayah', 'end_ayah', 'line_reference', 'line_count'],
            'ayahs',
        ]);

    $firstPortionId = $suggestResponse->json('data.id');
    expect($suggestResponse->json('data.line_count'))->toBeGreaterThanOrEqual(3)
        ->toBeLessThanOrEqual(5);

    $nextSuggest = $this->getJson("/api/v1/portions/suggest?after_portion_id={$firstPortionId}");
    $nextSuggest->assertOk();
    expect($nextSuggest->json('data.id'))->not->toBe($firstPortionId);
});
