<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Surah extends Model
{
    protected $fillable = [
        'number',
        'name_arabic',
        'name_english',
        'name_transliteration',
        'revelation_place',
        'ayah_count',
        'page_start',
        'page_end',
    ];

    public function ayahs(): HasMany
    {
        return $this->hasMany(Ayah::class)->orderBy('number_in_surah');
    }

    public function mushafLines(): HasMany
    {
        return $this->hasMany(MushafLine::class)->orderBy('page_number')->orderBy('line_number');
    }

    public function portions(): HasMany
    {
        return $this->hasMany(Portion::class)->orderBy('sequence_order');
    }
}
