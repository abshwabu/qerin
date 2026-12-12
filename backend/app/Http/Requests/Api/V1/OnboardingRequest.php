<?php

namespace App\Http\Requests\Api\V1;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class OnboardingRequest extends FormRequest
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
            'level' => ['required', 'string', Rule::in(['beginner', 'intermediate', 'advanced'])],
            'has_teacher' => ['required', 'boolean'],
            'social_mode' => ['required', 'string', Rule::in(['independent', 'partner', 'group'])],
            'memorized_surah_ids' => ['sometimes', 'array'],
            'memorized_surah_ids.*' => ['integer', 'exists:surahs,id'],
            'daily_minutes' => ['required', 'integer', 'min:5', 'max:240'],
            'daily_lines' => ['required', 'integer', 'min:1', 'max:15'],
            'is_revision_only' => ['sometimes', 'boolean'],
            'daily_pages' => ['nullable', 'integer', 'min:1', 'max:60'],
            'session_time' => ['required', 'string', Rule::in(['fajr', 'dhuhr', 'asr', 'maghrib', 'isha', 'custom'])],
            'custom_session_time' => ['nullable', 'string', 'max:16'],
            'revision_preference' => ['required', 'string', Rule::in(['light', 'balanced', 'intensive'])],
            'starting_surah_id' => ['nullable', 'integer', 'exists:surahs,id'],
        ];
    }
}
