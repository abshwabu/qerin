<?php

namespace App\Console\Commands;

use App\Models\Ayah;
use App\Models\AyahAudio;
use App\Models\MushafLine;
use App\Models\Portion;
use App\Models\Reciter;
use App\Models\Surah;
use Illuminate\Console\Command;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use RuntimeException;

class QuranImportCommand extends Command
{
    protected $signature = 'quran:import
        {--fetch : Fetch fresh data from Quran.com API v4 instead of using local archive}
        {--export-mobile : Export compact read-only SQLite database for the Flutter app}';

    protected $description = 'Import verified Uthmani Quran text, Mushaf lines, 3–5 line portions, and reciter audio URLs';

    public const EXPECTED_SURAHS = 114;

    public const EXPECTED_AYAHS = 6236;

    public function handle(): int
    {
        $archivePath = database_path('data/quran_uthmani_v4.json.gz');

        if ($this->option('fetch') || ! file_exists($archivePath)) {
            $this->info('Fetching verified Uthmani Quran data from Quran.com API v4...');
            $this->fetchArchive($archivePath);
        }

        $raw = gzdecode((string) file_get_contents($archivePath));
        if ($raw === false) {
            throw new RuntimeException('Failed to decompress Quran archive.');
        }

        /** @var array{chapters: array<int, array<string, mixed>>, verses: array<int, array<string, mixed>>} $payload */
        $payload = json_decode($raw, true, 512, JSON_THROW_ON_ERROR);

        $chapters = $payload['chapters'];
        $verses = $payload['verses'];

        if (count($chapters) !== self::EXPECTED_SURAHS) {
            throw new RuntimeException('Expected 114 surahs, got '.count($chapters));
        }

        if (count($verses) !== self::EXPECTED_AYAHS) {
            throw new RuntimeException('Expected 6236 ayahs, got '.count($verses));
        }

        $checksum = $this->computeTextChecksum($verses);
        $expectedChecksumPath = database_path('data/quran_uthmani_v4.sha256');
        if (file_exists($expectedChecksumPath)) {
            $expected = trim((string) file_get_contents($expectedChecksumPath));
            if ($expected !== '' && ! hash_equals($expected, $checksum)) {
                throw new RuntimeException("Quran text checksum mismatch! Expected {$expected}, got {$checksum}");
            }
        }

        $this->info("Verified 114 surahs, 6,236 ayahs (SHA-256: {$checksum}). Importing...");

        DB::transaction(function () use ($chapters, $verses): void {
            $this->importSurahs($chapters);
            $surahMap = Surah::query()->pluck('id', 'number')->all();

            $this->importAyahs($verses, $surahMap);
            $ayahsByKey = Ayah::query()->get()->keyBy('verse_key');

            $this->importMushafLines($verses, $surahMap, $ayahsByKey);
            $this->generatePortions($surahMap);
            $this->importRecitersAndAudio();
        });

        if ($this->option('export-mobile')) {
            $this->exportMobileSqlite($verses);
        }

        $this->info('Quran data import completed successfully.');

        return self::SUCCESS;
    }

    /**
     * Compute deterministic SHA-256 over all 6,236 ayahs ordered by global number.
     *
     * @param  array<int, array<string, mixed>>  $verses
     */
    public static function computeTextChecksum(array $verses): string
    {
        usort($verses, fn (array $a, array $b) => $a['id'] <=> $b['id']);
        $lines = array_map(
            fn (array $v) => $v['verse_key'].'|'.$v['text_uthmani'],
            $verses
        );

        return hash('sha256', implode("\n", $lines));
    }

    private function fetchArchive(string $archivePath): void
    {
        $chaptersResp = Http::timeout(30)->get('https://api.quran.com/api/v4/chapters', [
            'language' => 'en',
        ])->throw()->json('chapters');

        $allVerses = [];
        for ($page = 1; $page <= 604; $page++) {
            $pageVerses = Http::timeout(30)->get("https://api.quran.com/api/v4/verses/by_page/{$page}", [
                'words' => 'true',
                'word_fields' => 'line_number,text_uthmani,char_type_name',
                'fields' => 'text_uthmani,juz_number,hizb_number,rub_el_hizb_number,page_number,sajdah_number',
                'per_page' => 50,
            ])->throw()->json('verses');

            foreach ($pageVerses as $v) {
                $segmentsByLine = [];
                foreach ($v['words'] ?? [] as $word) {
                    $lineNum = (int) ($word['line_number'] ?? 0);
                    if ($lineNum <= 0) {
                        continue;
                    }
                    if (! isset($segmentsByLine[$lineNum])) {
                        $segmentsByLine[$lineNum] = [
                            'line' => $lineNum,
                            'words' => [],
                            'end' => false,
                        ];
                    }
                    if (($word['char_type_name'] ?? 'word') === 'end') {
                        $segmentsByLine[$lineNum]['end'] = true;
                    } else {
                        $wordText = trim((string) ($word['text_uthmani'] ?? $word['text'] ?? ''));
                        if ($wordText !== '') {
                            $segmentsByLine[$lineNum]['words'][] = $wordText;
                        }
                    }
                }
                ksort($segmentsByLine);
                $lines = array_keys($segmentsByLine);
                $lineSegments = array_values(array_map(
                    fn (array $seg) => [
                        'line' => $seg['line'],
                        'text' => implode(' ', $seg['words']),
                        'end' => $seg['end'],
                    ],
                    $segmentsByLine
                ));

                $allVerses[] = [
                    'id' => $v['id'],
                    'verse_key' => $v['verse_key'],
                    'verse_number' => $v['verse_number'],
                    'text_uthmani' => $v['text_uthmani'],
                    'juz_number' => $v['juz_number'],
                    'hizb_number' => $v['hizb_number'],
                    'rub_el_hizb_number' => $v['rub_el_hizb_number'],
                    'page_number' => $v['page_number'],
                    'sajdah_number' => $v['sajdah_number'],
                    'line_numbers' => $lines,
                    'line_segments' => $lineSegments,
                ];
            }
        }

        if (! is_dir(dirname($archivePath))) {
            mkdir(dirname($archivePath), 0755, true);
        }

        $json = json_encode([
            'source' => 'Quran.com API v4 (Uthmani script, King Fahd Complex Medina Mushaf 15-line layout)',
            'chapters' => $chaptersResp,
            'verses' => $allVerses,
        ], JSON_UNESCAPED_UNICODE | JSON_THROW_ON_ERROR);

        file_put_contents($archivePath, gzencode($json, 9));
    }

    /**
     * @param  array<int, array<string, mixed>>  $chapters
     */
    private function importSurahs(array $chapters): void
    {
        $now = now();
        $rows = [];
        foreach ($chapters as $chapter) {
            $pages = $chapter['pages'] ?? [1, 1];
            $rows[] = [
                'number' => $chapter['id'],
                'name_arabic' => $chapter['name_arabic'],
                'name_english' => $chapter['translated_name']['name'] ?? $chapter['name_simple'],
                'name_transliteration' => $chapter['name_simple'],
                'revelation_place' => $chapter['revelation_place'],
                'ayah_count' => $chapter['verses_count'],
                'page_start' => $pages[0],
                'page_end' => $pages[1],
                'created_at' => $now,
                'updated_at' => $now,
            ];
        }

        Surah::query()->upsert(
            $rows,
            ['number'],
            ['name_arabic', 'name_english', 'name_transliteration', 'revelation_place', 'ayah_count', 'page_start', 'page_end', 'updated_at']
        );
    }

    /**
     * @param  array<int, array<string, mixed>>  $verses
     * @param  array<int, int>  $surahMap
     */
    private function importAyahs(array $verses, array $surahMap): void
    {
        $now = now();
        $rows = [];

        foreach ($verses as $v) {
            [$surahNumber] = array_map('intval', explode(':', $v['verse_key']));
            $lines = $v['line_numbers'] ?? [];
            $rows[] = [
                'surah_id' => $surahMap[$surahNumber],
                'number_in_surah' => $v['verse_number'],
                'global_number' => $v['id'],
                'verse_key' => $v['verse_key'],
                'text_uthmani' => $v['text_uthmani'],
                'juz_number' => $v['juz_number'],
                'hizb_number' => $v['hizb_number'],
                'rub_el_hizb_number' => $v['rub_el_hizb_number'],
                'page_number' => $v['page_number'],
                'line_start' => $lines !== [] ? min($lines) : null,
                'line_end' => $lines !== [] ? max($lines) : null,
                'sajda' => $v['sajdah_number'] !== null,
                'created_at' => $now,
                'updated_at' => $now,
            ];
        }

        foreach (array_chunk($rows, 500) as $chunk) {
            Ayah::query()->upsert(
                $chunk,
                ['global_number'],
                ['surah_id', 'number_in_surah', 'verse_key', 'text_uthmani', 'juz_number', 'hizb_number', 'rub_el_hizb_number', 'page_number', 'line_start', 'line_end', 'sajda', 'updated_at']
            );
        }
    }

    /**
     * @param  array<int, array<string, mixed>>  $verses
     * @param  array<int, int>  $surahMap
     * @param  Collection<string, Ayah>  $ayahsByKey
     */
    private function importMushafLines(array $verses, array $surahMap, $ayahsByKey): void
    {
        MushafLine::query()->delete();

        $grouped = [];
        foreach ($verses as $v) {
            [$surahNumber] = array_map('intval', explode(':', $v['verse_key']));
            $surahId = $surahMap[$surahNumber];
            $ayah = $ayahsByKey->get($v['verse_key']);
            if (! $ayah) {
                continue;
            }

            foreach ($v['line_numbers'] ?? [] as $lineNum) {
                $key = "{$v['page_number']}:{$lineNum}:{$surahId}";
                if (! isset($grouped[$key])) {
                    $grouped[$key] = [
                        'page_number' => $v['page_number'],
                        'line_number' => $lineNum,
                        'surah_id' => $surahId,
                        'start_ayah_id' => $ayah->id,
                        'end_ayah_id' => $ayah->id,
                        'start_ayah_number' => $ayah->number_in_surah,
                        'end_ayah_number' => $ayah->number_in_surah,
                    ];
                } else {
                    if ($ayah->number_in_surah < $grouped[$key]['start_ayah_number']) {
                        $grouped[$key]['start_ayah_id'] = $ayah->id;
                        $grouped[$key]['start_ayah_number'] = $ayah->number_in_surah;
                    }
                    if ($ayah->number_in_surah > $grouped[$key]['end_ayah_number']) {
                        $grouped[$key]['end_ayah_id'] = $ayah->id;
                        $grouped[$key]['end_ayah_number'] = $ayah->number_in_surah;
                    }
                }
            }
        }

        $now = now();
        $rows = array_map(fn (array $row) => $row + ['created_at' => $now, 'updated_at' => $now], array_values($grouped));

        foreach (array_chunk($rows, 500) as $chunk) {
            MushafLine::query()->insert($chunk);
        }
    }

    /**
     * Group ayahs in each surah into gentle 3–5 line portions.
     *
     * @param  array<int, int>  $surahMap
     */
    private function generatePortions(array $surahMap): void
    {
        Portion::query()->delete();

        $now = now();
        $sequence = 1;
        $rows = [];

        foreach ($surahMap as $surahId) {
            $ayahs = Ayah::query()
                ->where('surah_id', $surahId)
                ->orderBy('number_in_surah')
                ->get();

            $count = $ayahs->count();
            $index = 0;

            while ($index < $count) {
                $first = $ayahs[$index];
                $startLine = $first->line_start ?? 1;
                $page = $first->page_number;

                $endIdx = $index;
                $linesCovered = ($first->line_end ?? $startLine) - $startLine + 1;

                while ($endIdx + 1 < $count && $linesCovered < 3) {
                    $next = $ayahs[$endIdx + 1];
                    if ($next->page_number !== $page) {
                        break;
                    }
                    $candidateLines = ($next->line_end ?? $startLine) - $startLine + 1;
                    if ($candidateLines > 5 && $endIdx > $index) {
                        break;
                    }
                    $endIdx++;
                    $linesCovered = $candidateLines;
                }

                $last = $ayahs[$endIdx];
                $endLine = $last->line_end ?? $startLine;
                $lineCount = max(1, min(5, $endLine - $startLine + 1));

                $rows[] = [
                    'surah_id' => $surahId,
                    'start_ayah' => $first->number_in_surah,
                    'end_ayah' => $last->number_in_surah,
                    'line_reference' => $startLine === $endLine
                        ? "Page {$page}, Line {$startLine}"
                        : "Page {$page}, Lines {$startLine}–{$endLine}",
                    'page_number' => $page,
                    'line_count' => $lineCount,
                    'sequence_order' => $sequence++,
                    'created_at' => $now,
                    'updated_at' => $now,
                ];

                $index = $endIdx + 1;
            }
        }

        foreach (array_chunk($rows, 500) as $chunk) {
            Portion::query()->insert($chunk);
        }
    }

    private function importRecitersAndAudio(): void
    {
        $recitersData = [
            [
                'slug' => 'alafasy',
                'name' => 'Mishary Rashid Alafasy',
                'name_arabic' => 'مشاري راشد العفاسي',
                'style' => 'Murattal',
                'base_url' => 'https://everyayah.com/data/Alafasy_128kbps',
                'is_active' => true,
            ],
            [
                'slug' => 'husary',
                'name' => 'Mahmoud Khalil Al-Husary',
                'name_arabic' => 'محمود خليل الحصري',
                'style' => 'Murattal',
                'base_url' => 'https://everyayah.com/data/Husary_128kbps',
                'is_active' => true,
            ],
            [
                'slug' => 'abdul_basit',
                'name' => 'AbdulBaset AbdulSamad',
                'name_arabic' => 'عبد الباسط عبد الصمد',
                'style' => 'Murattal',
                'base_url' => 'https://everyayah.com/data/Abdul_Basit_Murattal_192kbps',
                'is_active' => true,
            ],
        ];

        $now = now();
        foreach ($recitersData as $r) {
            Reciter::query()->updateOrCreate(['slug' => $r['slug']], $r);
        }

        $reciters = Reciter::query()->get();
        $ayahs = Ayah::query()->with('surah:id,number')->get(['id', 'surah_id', 'number_in_surah']);

        AyahAudio::query()->delete();

        $rows = [];
        foreach ($reciters as $reciter) {
            foreach ($ayahs as $ayah) {
                $sss = str_pad((string) $ayah->surah->number, 3, '0', STR_PAD_LEFT);
                $aaa = str_pad((string) $ayah->number_in_surah, 3, '0', STR_PAD_LEFT);
                $rows[] = [
                    'reciter_id' => $reciter->id,
                    'ayah_id' => $ayah->id,
                    'audio_url' => "{$reciter->base_url}/{$sss}{$aaa}.mp3",
                    'created_at' => $now,
                    'updated_at' => $now,
                ];

                if (count($rows) >= 1000) {
                    AyahAudio::query()->insert($rows);
                    $rows = [];
                }
            }
        }

        if ($rows !== []) {
            AyahAudio::query()->insert($rows);
        }
    }

    /**
     * @param  array<int, array<string, mixed>>  $verses
     */
    private function exportMobileSqlite(array $verses): void
    {
        $targetDir = base_path('../mobile/assets/quran');
        if (! is_dir($targetDir)) {
            mkdir($targetDir, 0755, true);
        }

        $sqlitePath = "{$targetDir}/quran.sqlite";
        if (file_exists($sqlitePath)) {
            unlink($sqlitePath);
        }

        $pdo = new \PDO("sqlite:{$sqlitePath}");
        $pdo->setAttribute(\PDO::ATTR_ERRMODE, \PDO::ERRMODE_EXCEPTION);

        $pdo->exec('
            CREATE TABLE surahs (
                id INTEGER PRIMARY KEY,
                number INTEGER NOT NULL UNIQUE,
                name_arabic TEXT NOT NULL,
                name_english TEXT NOT NULL,
                name_transliteration TEXT NOT NULL,
                revelation_place TEXT NOT NULL,
                ayah_count INTEGER NOT NULL,
                page_start INTEGER NOT NULL,
                page_end INTEGER NOT NULL
            );
            CREATE TABLE ayahs (
                id INTEGER PRIMARY KEY,
                surah_id INTEGER NOT NULL,
                number_in_surah INTEGER NOT NULL,
                global_number INTEGER NOT NULL UNIQUE,
                verse_key TEXT NOT NULL UNIQUE,
                text_uthmani TEXT NOT NULL,
                juz_number INTEGER NOT NULL,
                hizb_number INTEGER NOT NULL,
                rub_el_hizb_number INTEGER NOT NULL,
                page_number INTEGER NOT NULL,
                line_start INTEGER,
                line_end INTEGER,
                sajda INTEGER NOT NULL DEFAULT 0
            );
            CREATE INDEX idx_ayahs_surah ON ayahs(surah_id, number_in_surah);
            CREATE INDEX idx_ayahs_page ON ayahs(page_number);
            CREATE TABLE portions (
                id INTEGER PRIMARY KEY,
                surah_id INTEGER NOT NULL,
                start_ayah INTEGER NOT NULL,
                end_ayah INTEGER NOT NULL,
                line_reference TEXT NOT NULL,
                page_number INTEGER NOT NULL,
                line_count INTEGER NOT NULL,
                sequence_order INTEGER NOT NULL
            );
            CREATE TABLE mushaf_line_segments (
                id INTEGER PRIMARY KEY,
                page_number INTEGER NOT NULL,
                line_number INTEGER NOT NULL,
                segment_order INTEGER NOT NULL,
                line_type TEXT NOT NULL,
                surah_number INTEGER NOT NULL,
                ayah_id INTEGER,
                number_in_surah INTEGER,
                text_uthmani TEXT NOT NULL,
                has_ayah_end INTEGER NOT NULL DEFAULT 0
            );
            CREATE INDEX idx_mushaf_line_segments_page ON mushaf_line_segments(page_number, line_number, segment_order);
        ');

        $pdo->beginTransaction();

        $surahNamesByNumber = [];
        $surahStmt = $pdo->prepare('INSERT INTO surahs VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)');
        foreach (Surah::query()->orderBy('number')->cursor() as $s) {
            $surahNamesByNumber[$s->number] = $s->name_arabic;
            $surahStmt->execute([
                $s->id, $s->number, $s->name_arabic, $s->name_english,
                $s->name_transliteration, $s->revelation_place,
                $s->ayah_count, $s->page_start, $s->page_end,
            ]);
        }

        $ayahIdByKey = [];
        $ayahStmt = $pdo->prepare('INSERT INTO ayahs VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)');
        foreach (Ayah::query()->orderBy('global_number')->cursor() as $a) {
            $ayahIdByKey[$a->verse_key] = $a->id;
            $ayahStmt->execute([
                $a->id, $a->surah_id, $a->number_in_surah, $a->global_number,
                $a->verse_key, $a->text_uthmani, $a->juz_number, $a->hizb_number,
                $a->rub_el_hizb_number, $a->page_number, $a->line_start,
                $a->line_end, $a->sajda ? 1 : 0,
            ]);
        }

        $portionStmt = $pdo->prepare('INSERT INTO portions VALUES (?, ?, ?, ?, ?, ?, ?, ?)');
        foreach (Portion::query()->orderBy('sequence_order')->cursor() as $p) {
            $portionStmt->execute([
                $p->id, $p->surah_id, $p->start_ayah, $p->end_ayah,
                $p->line_reference, $p->page_number, $p->line_count,
                $p->sequence_order,
            ]);
        }

        $this->populateMushafLineSegments($pdo, $verses, $surahNamesByNumber, $ayahIdByKey);

        $pdo->commit();
        $this->info("Exported compact offline Quran SQLite bundle to {$sqlitePath}");
    }

    /**
     * Build exact Medina Mushaf 15-line page segments (surah_header, basmalah, and text).
     *
     * @param  array<int, array<string, mixed>>  $verses
     * @param  array<int, string>  $surahNamesByNumber
     * @param  array<string, int>  $ayahIdByKey
     */
    private function populateMushafLineSegments(
        \PDO $pdo,
        array $verses,
        array $surahNamesByNumber,
        array $ayahIdByKey,
    ): void {
        $basmalah = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ';
        $byPageLine = [];

        foreach ($verses as $v) {
            [$surahNumber] = array_map('intval', explode(':', $v['verse_key']));
            $pageNumber = (int) $v['page_number'];
            $ayahId = $ayahIdByKey[$v['verse_key']] ?? null;
            $numberInSurah = (int) $v['verse_number'];
            $segments = $v['line_segments'] ?? [];

            // Fallback if archive lacks word-level line_segments
            if ($segments === []) {
                $lineNumbers = $v['line_numbers'] ?? [1];
                $firstLine = (int) ($lineNumbers[0] ?? 1);
                $segments = [[
                    'line' => $firstLine,
                    'text' => (string) $v['text_uthmani'],
                    'end' => true,
                ]];
            }

            // Place surah title header and Basmalah right before verse 1 of each surah.
            if ($numberInSurah === 1) {
                $firstLine = (int) $segments[0]['line'];
                $surahArabic = $surahNamesByNumber[$surahNumber] ?? '';
                $hasBasmalah = $surahNumber !== 1 && $surahNumber !== 9;

                if (! $hasBasmalah) {
                    // Surah 1 (Al-Fatiha) and Surah 9 (At-Tawbah): only surah header on line before verse 1
                    $headerPage = $firstLine >= 2 ? $pageNumber : $pageNumber - 1;
                    $headerLine = $firstLine >= 2 ? $firstLine - 1 : 15;
                    $byPageLine[$headerPage][$headerLine][] = [
                        'line_type' => 'surah_header',
                        'surah_number' => $surahNumber,
                        'ayah_id' => null,
                        'number_in_surah' => null,
                        'text_uthmani' => $surahArabic,
                        'has_ayah_end' => 0,
                    ];
                } else {
                    // Standard surah: Basmalah 1 line before verse 1, surah header 2 lines before verse 1.
                    if ($firstLine >= 3) {
                        $headerPage = $pageNumber;
                        $headerLine = $firstLine - 2;
                        $basmalahPage = $pageNumber;
                        $basmalahLine = $firstLine - 1;
                    } elseif ($firstLine === 2) {
                        // Surah header sits on line 15 of previous page, Basmalah on line 1 of this page
                        $headerPage = $pageNumber - 1;
                        $headerLine = 15;
                        $basmalahPage = $pageNumber;
                        $basmalahLine = 1;
                    } else {
                        // Edge case: verse 1 on line 1 => header on line 14, Basmalah on line 15 of previous page
                        $headerPage = $pageNumber - 1;
                        $headerLine = 14;
                        $basmalahPage = $pageNumber - 1;
                        $basmalahLine = 15;
                    }

                    $byPageLine[$headerPage][$headerLine][] = [
                        'line_type' => 'surah_header',
                        'surah_number' => $surahNumber,
                        'ayah_id' => null,
                        'number_in_surah' => null,
                        'text_uthmani' => $surahArabic,
                        'has_ayah_end' => 0,
                    ];
                    $byPageLine[$basmalahPage][$basmalahLine][] = [
                        'line_type' => 'basmalah',
                        'surah_number' => $surahNumber,
                        'ayah_id' => null,
                        'number_in_surah' => null,
                        'text_uthmani' => $basmalah,
                        'has_ayah_end' => 0,
                    ];
                }
            }

            foreach ($segments as $seg) {
                $lineNum = (int) $seg['line'];
                $byPageLine[$pageNumber][$lineNum][] = [
                    'line_type' => 'text',
                    'surah_number' => $surahNumber,
                    'ayah_id' => $ayahId,
                    'number_in_surah' => $numberInSurah,
                    'text_uthmani' => (string) $seg['text'],
                    'has_ayah_end' => ! empty($seg['end']) ? 1 : 0,
                ];
            }
        }

        ksort($byPageLine);
        $stmt = $pdo->prepare(
            'INSERT INTO mushaf_line_segments (id, page_number, line_number, segment_order, line_type, surah_number, ayah_id, number_in_surah, text_uthmani, has_ayah_end) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)'
        );

        $id = 1;
        foreach ($byPageLine as $pageNum => $lines) {
            ksort($lines);
            foreach ($lines as $lineNum => $segments) {
                foreach ($segments as $order => $seg) {
                    $stmt->execute([
                        $id++,
                        $pageNum,
                        $lineNum,
                        $order,
                        $seg['line_type'],
                        $seg['surah_number'],
                        $seg['ayah_id'],
                        $seg['number_in_surah'],
                        $seg['text_uthmani'],
                        $seg['has_ayah_end'],
                    ]);
                }
            }
        }
    }
}
