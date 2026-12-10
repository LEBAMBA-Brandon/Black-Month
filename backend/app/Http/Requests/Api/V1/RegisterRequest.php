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
            'first_name.required' => 'Le prénom est obligatoire.',
            'first_name.max' => 'Le prénom : 60 caractères au maximum.',
            'first_name.regex' => 'Le prénom : lettres, espaces, tirets et apostrophes uniquement.',
            'last_name.required' => 'Le nom est obligatoire.',
            'last_name.max' => 'Le nom : 60 caractères au maximum.',
            'last_name.regex' => 'Le nom : lettres, espaces, tirets et apostrophes uniquement.',
            'email.required' => 'L\'adresse email est obligatoire.',
            'email.email' => 'Adresse email invalide.',
            'email.max' => 'Adresse email trop longue.',
            'password.required' => 'Le mot de passe est obligatoire.',
            'password.min' => 'Le mot de passe doit contenir au moins :min caractères.',
            'password.max' => 'Le mot de passe : 128 caractères au maximum.',
            'password.uncompromised' => 'Ce mot de passe est trop courant ou a déjà fuité. Choisissez-en un autre.',
            'phone.regex' => 'Numéro invalide (exemple : +241 77 12 34 56).',
            'organization.max' => '120 caractères au maximum.',
            'age_group.required' => 'Indiquez votre tranche d\'âge.',
            'age_group.in' => 'Tranche d\'âge invalide.',
            'accept_terms.accepted' => 'Vous devez accepter les conditions pour vous inscrire.',
            'parental_consent.accepted_if' => 'L\'accord d\'un parent ou d\'un tuteur est obligatoire.',
            'terms_version.in' => 'Les conditions d\'utilisation ont été mises à jour : rechargez la page puis acceptez-les de nouveau.',
            'turnstile_token.required' => 'Validez la vérification anti-robot.',
            '*.string' => 'Valeur invalide.',
            '*.boolean' => 'Valeur invalide.',
        ];
    }
}
