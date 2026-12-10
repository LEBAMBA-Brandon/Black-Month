<?php

namespace App\Http\Requests\Api\V1;

use Illuminate\Foundation\Http\FormRequest;

/** Corps de POST /auth/resend-code. */
class EmailOnlyRequest extends FormRequest
{
    protected function prepareForValidation(): void
    {
        $this->merge(['email' => is_string($this->email) ? mb_strtolower(trim($this->email)) : $this->email]);
    }

    /** @return array<string, mixed> */
    public function rules(): array
    {
        return ['email' => ['required', 'string', 'max:254', 'email:rfc']];
    }

    /** @return array<string, string> */
    public function messages(): array
    {
        return [
            'email.required' => __('The email address is required.'),
            'email.email' => __('Invalid email address.'),
            'email.string' => __('Invalid value.'),
        ];
    }
}
