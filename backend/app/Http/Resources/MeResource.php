<?php

namespace App\Http\Resources;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Réponse de GET /me : aligné sur MeDto côté Flutter. Seul l'email MASQUÉ
 * est exposé (section 10.1, vérifié par un test).
 *
 * @mixin User
 */
class MeResource extends JsonResource
{
    public static $wrap = null;

    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'first_name' => $this->first_name,
            'last_name' => $this->last_name,
            'display_name' => $this->display_name,
            'email_masked' => $this->email_masked,
            'role' => $this->role,
        ];
    }
}
