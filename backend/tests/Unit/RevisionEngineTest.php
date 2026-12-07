<?php

use App\Services\RevisionEngine;
use Carbon\Carbon;

it('adjusts spaced-repetition intervals by recall quality', function () {
    $engine = new RevisionEngine();

    // Strong recall lengthens along default intervals: 0 -> 1 -> 3 -> 7 -> 14 -> 30
    $s1 = $engine->calculateNext(0, 2.0, 0, 0, 'strong');
    expect($s1['interval_days'])->toBe(1)->and($s1['category'])->toBe('new_hifz');

    $s2 = $engine->calculateNext(1, $s1['ease_factor'], 0, 1, 'strong');
    expect($s2['interval_days'])->toBe(3)->and($s2['category'])->toBe('recent_revision');

    $s3 = $engine->calculateNext(3, $s2['ease_factor'], 0, 2, 'strong');
    expect($s3['interval_days'])->toBe(7);

    $s4 = $engine->calculateNext(7, $s3['ease_factor'], 0, 3, 'strong');
    expect($s4['interval_days'])->toBe(14)->and($s4['category'])->toBe('long_term_revision');

    $s5 = $engine->calculateNext(14, $s4['ease_factor'], 0, 4, 'strong');
    expect($s5['interval_days'])->toBe(30);

    // Weak recall shortens interval and increments lapse_count
    $weak = $engine->calculateNext(14, 2.0, 0, 2, 'weak');
    expect($weak['interval_days'])->toBe(7)
        ->and($weak['lapse_count'])->toBe(1)
        ->and($weak['consecutive_strong'])->toBe(0);

    // Not memorized resets interval to 1 day
    $notMem = $engine->calculateNext(14, 2.0, 1, 0, 'not_memorized');
    expect($notMem['interval_days'])->toBe(1)
        ->and($notMem['lapse_count'])->toBe(2)
        ->and($notMem['category'])->toBe('new_hifz');
});

it('prioritizes repeatedly forgotten > due > recent > older maintenance', function () {
    $engine = new RevisionEngine();
    $today = Carbon::parse('2026-12-07');

    $olderMaintenance = $engine->priorityScoreForValues(
        0,
        'moderate',
        $today->copy()->addDays(2),
        'long_term_revision',
        $today
    );

    $recentDue = $engine->priorityScoreForValues(
        0,
        'moderate',
        $today->copy(),
        'recent_revision',
        $today
    );

    $repeatedlyForgotten = $engine->priorityScoreForValues(
        3,
        'weak',
        $today->copy(),
        'recent_revision',
        $today
    );

    expect($repeatedlyForgotten)
        ->toBeGreaterThan($recentDue)
        ->and($recentDue)
        ->toBeGreaterThan($olderMaintenance);
});
