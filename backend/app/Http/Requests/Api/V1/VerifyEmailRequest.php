<?php

namespace App\Http\Requests\Api\V1;

use Illuminate\Foundation\Http\FormRequest;

/** Corps de POST /auth/verify-email (F-03). */
class VerifyEmailRequest extends FormRequest
{
    protected function prepareForValidation(): void
    {
        $this->merge([
            'email' => is_string($this->email) ? mb_strtolower(trim($this->email)) : $this->email,
            'code' => is_string($this->code) ? trim($this->code) : $this->code,
        ]);
    }

    /** @return array<string, mixed> */
    public function rules(): array
    {
        return [
            'email' => ['required', 'string', 'max:254', 'email:rfc'],
            'code' => ['required', 'string', 'regex:/^[0-9]{6}$/'],
            'join_waitlist' => ['sometimes', 'boolean'],
        ];
    }

    /** @return array<string, string> */
    public function messages(): array
    {
        return [
            'email.required' => __('The email address is required.'),
            'email.email' => __('Invalid email address.'),
            'code.required' => __('Enter the code you received by email.'),
            'code.regex' => __('The code has 6 digits.'),
            '*.string' => __('Invalid value.'),
            '*.boolean' => __('Invalid value.'),
        ];
    }
}
