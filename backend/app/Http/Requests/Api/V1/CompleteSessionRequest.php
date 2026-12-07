<?php

namespace App\Http\Requests\Api\V1;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class CompleteSessionRequest extends FormRequest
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
            'client_session_id' => ['required', 'string', 'max:64'],
            'surah_id' => ['required', 'integer', 'exists:surahs,id'],
            'portion_id' => ['nullable', 'integer', 'exists:portions,id'],
            'start_ayah' => ['required', 'integer', 'min:1'],
            'end_ayah' => ['required', 'integer', 'gte:start_ayah'],
            'line_reference' => ['nullable', 'string', 'max:64'],
            'checklist_state' => ['nullable', 'array'],
            'confirmed_attempted' => ['required', 'accepted'],
            'confirmed_self_tested' => ['required', 'accepted'],
            'recall_quality' => ['required', 'string', Rule::in(['strong', 'moderate', 'weak', 'not_memorized'])],
            'completed_at' => ['nullable', 'date'],
        ];
    }
}
