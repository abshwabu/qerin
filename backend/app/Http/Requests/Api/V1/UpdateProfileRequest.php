<?php

namespace App\Http\Requests\Api\V1;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateProfileRequest extends FormRequest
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
            'name' => ['sometimes', 'string', 'max:255'],
            'preferred_language' => ['sometimes', 'string', Rule::in(['en', 'ar', 'am'])],
            'daily_goal_minutes' => ['sometimes', 'integer', 'min:5', 'max:120'],
        ];
    }
}
