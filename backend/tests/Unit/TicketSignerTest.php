<?php

namespace Tests\Unit;

use App\Services\Tickets\TicketSigner;
use App\Support\EmailCipher;
use PHPUnit\Framework\TestCase;

class TicketSignerTest extends TestCase
{
    public function test_signature_valide_et_qr_falsifie(): void
    {
        $signer = new TicketSigner(str_repeat('k', 32));
        $id = '0b5f8c2e-6a1d-4d55-9f2a-3c7e1b9d4a10';

        $payload = $signer->payload($id);

        $this->assertMatchesRegularExpression('/^BM1\.[0-9a-f-]{36}\.[A-Za-z0-9_-]{22}$/', $payload);
        $this->assertSame($id, $signer->verify($payload));

        // Un seul caractère modifié dans la signature : refusé (alerte rouge).
        $last = substr($payload, -1);
        $tampered = substr($payload, 0, -1).($last === 'A' ? 'B' : 'A');
        $this->assertNull($signer->verify($tampered));
        $this->assertNull((new TicketSigner(str_repeat('x', 32)))->verify($payload), 'autre clé');
        $this->assertNull($signer->verify('n-importe-quoi'));
    }

    public function test_chiffrement_et_masquage_des_emails(): void
    {
        $cipher = new EmailCipher(str_repeat('d', 32), str_repeat('h', 32));

        $a = $cipher->encrypt('awa@example.com');
        $b = $cipher->encrypt('awa@example.com');

        $this->assertNotSame($a, $b, 'nonce unique par valeur');
        $this->assertSame('awa@example.com', $cipher->decrypt($a));
        $this->assertSame($cipher->hash(' AWA@Example.com '), $cipher->hash('awa@example.com'));
        $this->assertSame('a••••@e•••.com', EmailCipher::mask('Awa@Example.com'));
    }
}
