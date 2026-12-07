<?php

namespace App\Http\Requests\Api\V1;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class CompleteRevisionRequest extends FormRequest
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
            'quality' => ['required', 'string', Rule::in(['strong', 'moderate', 'weak', 'not_memorized'])],
            'client_log_id' => ['nullable', 'string', 'max:64'],
            'reviewed_at' => ['nullable', 'date'],
        ];
    }
}
