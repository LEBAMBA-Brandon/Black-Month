<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Support\Carbon;

/**
 * Compte participant ou staff.
 *
 * L'email n'existe en base que chiffré (email_encrypted), sous forme
 * d'empreinte (email_hash) et masqué (email_masked) : aucun attribut ne
 * contient l'email en clair (section 10.1).
 *
 * @property string $id
 * @property string $email_encrypted
 * @property string $email_hash
 * @property string $email_masked
 * @property string $password_hash
 * @property string $first_name
 * @property string $last_name
 * @property string|null $display_name
 * @property string|null $organization
 * @property string $age_group
 * @property string $role
 * @property string $status
 * @property Carbon|null $verified_at
 */
class User extends Authenticatable
{
    use HasUuids;

    public const STATUS_PENDING = 'pending';

    public const STATUS_VERIFIED = 'verified';

    public const STATUS_WAITLISTED = 'waitlisted';

    public const STATUS_DISABLED = 'disabled';

    public const STAFF_ROLES = ['scanner', 'editor', 'super_admin'];

    public $timestamps = false;

    protected $fillable = [
        'email_encrypted', 'email_hash', 'email_masked', 'password_hash',
        'first_name', 'last_name', 'display_name', 'phone_encrypted',
        'organization', 'age_group', 'role', 'status', 'terms_version',
        'terms_accepted_at', 'parental_consent', 'verified_at',
    ];

    /** Jamais sérialisés, même par erreur dans une réponse. */
    protected $hidden = ['email_encrypted', 'email_hash', 'password_hash', 'phone_encrypted'];

    protected function casts(): array
    {
        return [
            'terms_accepted_at' => 'datetime',
            'verified_at' => 'datetime',
            'created_at' => 'datetime',
            'parental_consent' => 'boolean',
        ];
    }

    public function getAuthPassword(): string
    {
        return $this->password_hash;
    }

    /** Pas de « remember me » : l'authentification passe par JWT. */
    public function getRememberTokenName(): string
    {
        return '';
    }

    public function isStaff(): bool
    {
        return in_array($this->role, self::STAFF_ROLES, true);
    }

    public function verification(): HasOne
    {
        return $this->hasOne(EmailVerification::class);
    }

    public function seat(): HasOne
    {
        return $this->hasOne(Seat::class);
    }

    public function tickets(): HasMany
    {
        return $this->hasMany(Ticket::class);
    }
}
