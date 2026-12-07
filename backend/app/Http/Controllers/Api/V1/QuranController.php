<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\Api\V1\AyahResource;
use App\Http\Resources\Api\V1\SurahResource;
use App\Models\Reciter;
use App\Models\Surah;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class QuranController extends Controller
{
    public function surahs(): AnonymousResourceCollection
    {
        $surahs = Surah::query()->orderBy('number')->get();

        return SurahResource::collection($surahs);
    }

    public function ayahs(Request $request, int $id): AnonymousResourceCollection
    {
        $surah = Surah::query()
            ->where('number', $id)
            ->orWhere('id', $id)
            ->firstOrFail();

        $reciterSlug = $request->string('reciter', 'alafasy')->toString();
        $reciterId = Reciter::query()
            ->where('slug', $reciterSlug)
            ->value('id');

        $query = $surah->ayahs();

        if ($request->filled('start_ayah')) {
            $query->where('number_in_surah', '>=', $request->integer('start_ayah'));
        }

        if ($request->filled('end_ayah')) {
            $query->where('number_in_surah', '<=', $request->integer('end_ayah'));
        }

        if ($reciterId) {
            $query->with(['audios' => fn ($q) => $q->where('reciter_id', $reciterId)]);
        }

        return AyahResource::collection($query->get());
    }
}
