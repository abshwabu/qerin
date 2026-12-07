# Quran Data Sources & Licensing

Hifz Companion never edits Quranic text by hand. All Quranic text, metadata, Mushaf line mappings, and audio URLs are imported reproducibly via `php artisan quran:import`.

## 1. Quranic Text & Mushaf Layout

- **Provider:** Quran.com API v4 (`https://api.quran.com/api/v4`)
  - Chapters metadata: `/api/v4/chapters?language=en`
  - Uthmani script & 15-line Medina Mushaf word-line mapping: `/api/v4/verses/by_juz/{1..30}` (or `/api/v4/verses/by_page/{1..604}`)
- **Script:** Uthmani script with full diacritics (Tashkeel), sourced from the King Fahd Glorious Quran Printing Complex (KFGQPC) / Medina Mushaf standard.
- **License / Terms:** Openly available for Islamic, educational, and non-commercial Quran applications via Quran.com API v4 and KFGQPC open Quran text initiative.
- **Canonical Archive:** `backend/database/data/quran_uthmani_v4.json.gz`
- **Checksum File:** `backend/database/data/quran_uthmani_v4.sha256` (SHA-256 over `verse_key|text_uthmani` for all 6,236 ayahs ordered by `global_number`).
- **Expected Counts:**
  - Surahs: `114`
  - Ayahs: `6,236`
  - Mushaf pages: `604` (15-line layout)

## 2. Per-Ayah Audio Recitations

- **Provider:** EveryAyah (`https://everyayah.com`)
- **Format:** Deterministic per-ayah MP3 URLs `{base_url}/{SSS}{AAA}.mp3` (3-digit zero-padded surah number + 3-digit zero-padded ayah number).
- **Reciters Included:**
  1. Mishary Rashid Alafasy (`Alafasy_128kbps`) — Murattal
  2. Mahmoud Khalil Al-Husary (`Husary_128kbps`) — Murattal
  3. AbdulBaset AbdulSamad (`Abdul_Basit_Murattal_192kbps`) — Murattal
- **License / Terms:** Freely provided by EveryAyah.com for non-commercial Quran learning and memorization applications with attribution.

## 3. Reproducibility

To re-verify and import from the canonical archive:

```bash
cd backend
php artisan quran:import
```

To re-fetch directly from Quran.com API v4 and regenerate the mobile offline SQLite bundle (`mobile/assets/quran/quran.sqlite`):

```bash
cd backend
php artisan quran:import --fetch --export-mobile
```
