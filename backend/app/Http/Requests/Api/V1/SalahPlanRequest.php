<?php

namespace App\Http\Requests\Api\V1;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class SalahPlanRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'prayer' => ['required', 'string', Rule::in(['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'])],
            'portion_id' => ['nullable', 'integer', 'exists:portions,id'],
            'surah_id' => ['required', 'integer', 'exists:surahs,id'],
            'start_ayah' => ['required', 'integer', 'min:1'],
            'end_ayah' => ['required', 'integer', 'gte:start_ayah'],
            'date' => ['nullable', 'date'],
        ];
    }
}
