<?php

namespace App\Http\Requests\Api\V1\Admin;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Validator;

final class UpdateEventRequest extends FormRequest
{
    /** @return array<string, list<string>> */
    public function rules(): array
    {
        return [
            'registration_open' => ['sometimes', 'boolean'],
            // null : retour au calendrier automatique.
            'manual_state' => ['sometimes', 'nullable', 'in:waiting,open,closed'],
            'opens_at' => ['sometimes', 'date'],
            'closes_at' => ['sometimes', 'date'],
        ];
    }

    /** @return list<callable(Validator): void> */
    public function after(): array
    {
        return [function (Validator $validator): void {
            $opens = $this->input('opens_at');
            $closes = $this->input('closes_at');
            if (is_string($opens) && is_string($closes) && strtotime($closes) <= strtotime($opens)) {
                $validator->errors()->add('closes_at', __('The closing time must be after the opening time.'));
            }
        }];
    }
}
