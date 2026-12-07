<?php

namespace App\Http\Requests\Api\V1;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateHifzPlanRequest extends FormRequest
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
            'has_teacher' => ['sometimes', 'boolean'],
            'social_mode' => ['sometimes', 'string', Rule::in(['independent', 'partner', 'group'])],
            'daily_minutes' => ['sometimes', 'integer', Rule::in([10, 15, 20])],
            'daily_lines' => ['sometimes', 'integer', Rule::in([3, 4, 5])],
            'session_time' => ['sometimes', 'string', Rule::in(['fajr', 'dhuhr', 'asr', 'maghrib', 'isha', 'custom'])],
            'custom_session_time' => ['nullable', 'string', 'max:16'],
            'revision_preference' => ['sometimes', 'string', Rule::in(['light', 'balanced', 'intensive'])],
        ];
    }
}
