<?php

namespace App\Support;

use RuntimeException;

/**
 * Protection des emails et téléphones (section 10.1).
 *
 * - encrypt/decrypt : AES-256-GCM, nonce aléatoire de 12 octets par valeur.
 *   Format stocké : base64(nonce . tag . texte chiffré).
 * - hash : HMAC-SHA256 de l'email normalisé, avec une SECONDE clé. Sert
 *   d'index aveugle pour l'unicité et la connexion.
 * - mask : seule forme envoyée au client (b••••@g•••.com).
 */
final class EmailCipher
{
    private const CIPHER = 'aes-256-gcm';

    private const NONCE_BYTES = 12;

    private const TAG_BYTES = 16;

    public function __construct(
        private readonly string $dataKey,
        private readonly string $hashKey,
    ) {
        if (strlen($dataKey) !== 32 || strlen($hashKey) < 32) {
            throw new RuntimeException('Clés de chiffrement absentes ou invalides : lancez php artisan blackmonth:keys.');
        }
    }

    /** Minuscules, sans espaces (avant hachage et chiffrement). */
    public static function normalize(string $email): string
    {
        return mb_strtolower(preg_replace('/\s+/u', '', $email) ?? '');
    }

    public function encrypt(string $plain): string
    {
        $nonce = random_bytes(self::NONCE_BYTES);
        $tag = '';
        $cipher = openssl_encrypt($plain, self::CIPHER, $this->dataKey, OPENSSL_RAW_DATA, $nonce, $tag, '', self::TAG_BYTES);
        if ($cipher === false) {
            throw new RuntimeException('Chiffrement impossible.');
        }

        return base64_encode($nonce.$tag.$cipher);
    }

    public function decrypt(string $stored): string
    {
        $raw = base64_decode($stored, true);
        if ($raw === false || strlen($raw) <= self::NONCE_BYTES + self::TAG_BYTES) {
            throw new RuntimeException('Valeur chiffrée illisible.');
        }
        $nonce = substr($raw, 0, self::NONCE_BYTES);
        $tag = substr($raw, self::NONCE_BYTES, self::TAG_BYTES);
        $cipher = substr($raw, self::NONCE_BYTES + self::TAG_BYTES);
        $plain = openssl_decrypt($cipher, self::CIPHER, $this->dataKey, OPENSSL_RAW_DATA, $nonce, $tag);
        if ($plain === false) {
            throw new RuntimeException('Déchiffrement impossible (clé ou donnée altérée).');
        }

        return $plain;
    }

    public function hash(string $email): string
    {
        return hash_hmac('sha256', self::normalize($email), $this->hashKey);
    }

    /** awa.mba@example.com -> a••••@e•••.com */
    public static function mask(string $email): string
    {
        $email = self::normalize($email);
        [$local, $domain] = array_pad(explode('@', $email, 2), 2, '');
        $dot = strrpos($domain, '.');
        $host = $dot === false ? $domain : substr($domain, 0, $dot);
        $tld = $dot === false ? '' : substr($domain, $dot);

        return mb_substr($local, 0, 1).'••••@'.mb_substr($host, 0, 1).'•••'.$tld;
    }
}
