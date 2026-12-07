<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\Api\V1\AyahResource;
use App\Http\Resources\Api\V1\PortionResource;
use App\Models\Ayah;
use App\Models\Portion;
use App\Models\Reciter;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class PortionController extends Controller
{
    public function suggest(Request $request): JsonResponse
    {
        $query = Portion::query()->with('surah')->orderBy('sequence_order');

        if ($request->filled('surah_id')) {
            $query->where('surah_id', $request->integer('surah_id'));
        }

        if ($request->filled('after_portion_id')) {
            $afterOrder = Portion::query()
                ->where('id', $request->integer('after_portion_id'))
                ->value('sequence_order');

            if ($afterOrder !== null) {
                $query->where('sequence_order', '>', $afterOrder);
            }
        }

        $portion = $query->first() ?? Portion::query()->with('surah')->orderBy('sequence_order')->firstOrFail();

        $reciterId = Reciter::query()->where('slug', 'alafasy')->value('id');

        $ayahsQuery = Ayah::query()
            ->where('surah_id', $portion->surah_id)
            ->whereBetween('number_in_surah', [$portion->start_ayah, $portion->end_ayah])
            ->orderBy('number_in_surah');

        if ($reciterId) {
            $ayahsQuery->with(['audios' => fn ($q) => $q->where('reciter_id', $reciterId)]);
        }

        return response()->json([
            'data' => new PortionResource($portion),
            'ayahs' => AyahResource::collection($ayahsQuery->get()),
        ]);
    }
}
