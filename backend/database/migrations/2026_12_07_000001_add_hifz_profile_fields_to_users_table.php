<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->string('preferred_language', 5)->default('en')->after('password');
            $table->unsignedSmallInteger('daily_goal_minutes')->default(15)->after('preferred_language');
            $table->boolean('is_admin')->default(false)->after('daily_goal_minutes');
            $table->softDeletes();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropSoftDeletes();
            $table->dropColumn(['preferred_language', 'daily_goal_minutes', 'is_admin']);
        });
    }
};
