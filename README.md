# Hifz Companion

A free, calm Quran memorization app built around small daily commitments (3–5 lines, 10–20 min), spaced-repetition revision, Salah-based revision, and gentle accountability partners. No deadlines, no shame, and progress is never deleted.

## Monorepo Structure

```text
.
├── backend/   # Laravel 11 API (Sanctum), PostgreSQL, Filament (/admin), Pest
├── mobile/    # Flutter (Android-first), Riverpod, go_router, Drift (SQLite), Dio, l10n (ar/en/am)
├── Makefile
├── .env.example
└── README.md
```

## Design System

- **Colors:** Deep Forest `#173F3A`, Warm Sand `#E8D5B0`, Off-white `#F8F6F0`
- **Typography:**
  - Quranic Arabic: `Noto Naskh Arabic`
  - Headings: `Cormorant Garamond`
  - Body: `DM Sans`
- **Languages & RTL:** English (`en`), Arabic (`ar`, automatic RTL), Amharic (`am`)

---

## Setup

### Prerequisites
- PHP 8.2+ with `pdo_pgsql`, `pdo_sqlite`, `intl`, `mbstring`
- Composer
- PostgreSQL 15+
- Flutter 3.24+ & Android SDK

### 1. Backend (`/backend`)

```bash
cd backend
composer install
cp .env.example .env
php artisan key:generate
```

Update `backend/.env` with your PostgreSQL credentials (`DB_CONNECTION=pgsql`, `DB_DATABASE=hifz_companion`, etc.), then run migrations and start the server:

```bash
php artisan migrate
php artisan serve --host=0.0.0.0 --port=8000
```

- **API v1 base URL:** `http://localhost:8000/api/v1`
- **Filament Admin Panel:** `http://localhost:8000/admin` (users with `is_admin = true` can access)

Run the Pest test suite:

```bash
make backend-test
```

### 2. Mobile (`/mobile`)

```bash
cd mobile
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
flutter run
```

To point the mobile app at a custom API URL:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

---

## API Endpoints (`/api/v1`)

| Method | Endpoint | Auth | Description |
| --- | --- | --- | --- |
| `POST` | `/api/v1/auth/register` | Public | Register & receive Sanctum token |
| `POST` | `/api/v1/auth/login` | Public | Login & receive Sanctum token |
| `POST` | `/api/v1/auth/forgot-password` | Public | Request password reset link |
| `POST` | `/api/v1/auth/reset-password` | Public | Reset password with token |
| `POST` | `/api/v1/auth/logout` | Bearer | Revoke current Sanctum token |
| `GET` | `/api/v1/profile` | Bearer | Fetch authenticated user profile |
| `PATCH` | `/api/v1/profile` | Bearer | Update name, language (`en`/`ar`/`am`), or daily goal |
