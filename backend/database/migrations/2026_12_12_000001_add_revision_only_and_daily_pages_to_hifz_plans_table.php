<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('hifz_plans', function (Blueprint $table) {
            $table->boolean('is_revision_only')->default(false)->after('daily_lines');
            $table->unsignedSmallInteger('daily_pages')->nullable()->after('is_revision_only');
        });
    }

    public function down(): void
    {
        Schema::table('hifz_plans', function (Blueprint $table) {
            $table->dropColumn(['is_revision_only', 'daily_pages']);
        });
    }
};
