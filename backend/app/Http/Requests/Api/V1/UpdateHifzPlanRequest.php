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
            'daily_minutes' => ['sometimes', 'integer', 'min:5', 'max:240'],
            'daily_lines' => ['sometimes', 'integer', 'min:1', 'max:15'],
            'is_revision_only' => ['sometimes', 'boolean'],
            'daily_pages' => ['nullable', 'integer', 'min:1', 'max:60'],
            'session_time' => ['sometimes', 'string', Rule::in(['fajr', 'dhuhr', 'asr', 'maghrib', 'isha', 'custom'])],
            'custom_session_time' => ['nullable', 'string', 'max:16'],
            'revision_preference' => ['sometimes', 'string', Rule::in(['light', 'balanced', 'intensive'])],
        ];
    }
}
