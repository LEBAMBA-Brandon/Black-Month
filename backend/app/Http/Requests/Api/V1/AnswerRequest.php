<?php

namespace App\Http\Requests\Api\V1;

use Illuminate\Foundation\Http\FormRequest;

final class AnswerRequest extends FormRequest
{
    /** @return array<string, list<string>> */
    public function rules(): array
    {
        return [
            'question_id' => ['required', 'uuid'],
            // null : le temps est écoulé sans réponse.
            'choice_id' => ['present', 'nullable', 'string', 'max:8'],
        ];
    }
}
