.PHONY: help setup backend-install backend-serve backend-test backend-migrate backend-lint mobile-get mobile-codegen mobile-run mobile-test

help:
	@echo "Hifz Companion — Monorepo Commands"
	@echo "  make setup          Install backend & mobile dependencies"
	@echo "  make backend-serve  Start Laravel API & Filament admin (/admin)"
	@echo "  make backend-test   Run Pest test suite"
	@echo "  make backend-migrate Run database migrations"
	@echo "  make mobile-codegen Generate Drift & l10n files"
	@echo "  make mobile-run     Run Flutter app on Android"
	@echo "  make mobile-test    Run Flutter tests"

setup: backend-install mobile-get mobile-codegen

backend-install:
	cd backend && composer install && cp -n .env.example .env || true
	cd backend && php artisan key:generate --ansi

backend-migrate:
	cd backend && php artisan migrate

backend-serve:
	cd backend && php artisan serve --host=0.0.0.0 --port=8000

backend-test:
	cd backend && ./vendor/bin/pest

backend-lint:
	cd backend && ./vendor/bin/pint --test

mobile-get:
	cd mobile && flutter pub get

mobile-codegen:
	cd mobile && flutter gen-l10n && dart run build_runner build --delete-conflicting-outputs

mobile-run:
	cd mobile && flutter run

mobile-test:
	cd mobile && flutter test
