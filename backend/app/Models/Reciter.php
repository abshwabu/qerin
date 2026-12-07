<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Reciter extends Model
{
    protected $fillable = [
        'slug',
        'name',
        'name_arabic',
        'style',
        'base_url',
        'is_active',
    ];

    protected function casts(): array
    {
        return [
            'is_active' => 'boolean',
        ];
    }

    public function ayahAudios(): HasMany
    {
        return $this->hasMany(AyahAudio::class);
    }
}
