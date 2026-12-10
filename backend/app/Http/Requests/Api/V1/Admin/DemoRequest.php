<?php

namespace App\Http\Requests\Api\V1\Admin;

use Illuminate\Foundation\Http\FormRequest;

final class DemoRequest extends FormRequest
{
    /** @return array<string, list<string>> */
    public function rules(): array
    {
        return [
            'minutes' => ['sometimes', 'integer', 'between:0,1440'],
            'duration' => ['sometimes', 'integer', 'between:5,1440'],
        ];
    }
}
