<?php

namespace App\Http\Requests\Api\V1;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;
use Illuminate\Validation\Rules\Password;

/**
 * Corps de POST /auth/register (F-01, F-02). Les mêmes règles sont vérifiées
 * côté Flutter ; ici elles font foi. Messages en français, champ par champ.
 */
class RegisterRequest extends FormRequest
{
    private const NAME = "/^[\p{L}][\p{L}\p{M}' \-]*$/u";

    protected function prepareForValidation(): void
    {
        $this->merge([
            'first_name' => is_string($this->first_name) ? trim($this->first_name) : $this->first_name,
            'last_name' => is_string($this->last_name) ? trim($this->last_name) : $this->last_name,
            'email' => is_string($this->email) ? mb_strtolower(trim($this->email)) : $this->email,
            'phone' => is_string($this->phone) ? (preg_replace('/[\s.\-()]/', '', $this->phone) ?: null) : $this->phone,
            'organization' => is_string($this->organization) ? (trim($this->organization) ?: null) : $this->organization,
        ]);
    }

    /** @return array<string, mixed> */
    public function rules(): array
    {
        return [
            'first_name' => ['required', 'string', 'max:60', 'regex:'.self::NAME],
            'last_name' => ['required', 'string', 'max:60', 'regex:'.self::NAME],
            'email' => ['required', 'string', 'max:254', 'email:rfc'],
            'password' => ['required', 'string', 'max:128', Password::min((int) config('blackmonth.login.participant_password_min'))->uncompromised()],
            'phone' => ['nullable', 'string', 'regex:/^\+?[0-9]{8,15}$/'],
            'organization' => ['nullable', 'string', 'max:120'],
            'age_group' => ['required', Rule::in(['under_18', 'adult'])],
            'accept_terms' => ['accepted'],
            'parental_consent' => ['boolean', 'accepted_if:age_group,under_18'],
            'terms_version' => ['required', 'string', Rule::in([config('blackmonth.registration.terms_version')])],
            'turnstile_token' => ['required', 'string', 'max:2048'],
        ];
    }

    /** @return array<string, string> */
    public function messages(): array
    {
        return [
            'first_name.required' => __('The first name is required.'),
            'first_name.max' => __('First name: 60 characters maximum.'),
            'first_name.regex' => __('First name: letters, spaces, hyphens and apostrophes only.'),
            'last_name.required' => __('The last name is required.'),
            'last_name.max' => __('Last name: 60 characters maximum.'),
            'last_name.regex' => __('Last name: letters, spaces, hyphens and apostrophes only.'),
            'email.required' => __('The email address is required.'),
            'email.email' => __('Invalid email address.'),
            'email.max' => __('The email address is too long.'),
            'password.required' => __('The password is required.'),
            'password.min' => __('The password must be at least :min characters long.'),
            'password.max' => __('Password: 128 characters maximum.'),
            'password.uncompromised' => __('This password is too common or has leaked before. Choose another one.'),
            'phone.regex' => __('Invalid number (example: +241 77 12 34 56).'),
            'organization.max' => __('120 characters maximum.'),
            'age_group.required' => __('Select your age group.'),
            'age_group.in' => __('Invalid age group.'),
            'accept_terms.accepted' => __('You must accept the terms to register.'),
            'parental_consent.accepted_if' => __('Consent from a parent or guardian is required.'),
            'terms_version.in' => __('The terms of use have been updated: reload the page and accept them again.'),
            'turnstile_token.required' => __('Complete the anti-bot check.'),
            '*.string' => __('Invalid value.'),
            '*.boolean' => __('Invalid value.'),
        ];
    }
}
