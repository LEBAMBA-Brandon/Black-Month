<!DOCTYPE html>
<html lang="fr">
<body style="margin:0;padding:24px;background:#f4f6f5;font-family:Arial,Helvetica,sans-serif;color:#1b1f1d;">
  <div style="max-width:480px;margin:0 auto;background:#ffffff;border-radius:12px;padding:32px;">
    <h1 style="margin:0 0 16px;font-size:20px;color:#007a4a;">Bienvenue à {{ $eventName }} !</h1>
    <p>Bonjour {{ $firstName }},</p>
    <p>Votre inscription est confirmée : une place vous est réservée.</p>
    <table role="presentation" style="width:100%;margin:16px 0;font-size:15px;">
      <tr><td style="color:#5a625e;padding:4px 0;">Billet</td><td style="font-weight:bold;">{{ $ticketNumber }}</td></tr>
      <tr><td style="color:#5a625e;padding:4px 0;">Date</td><td>{{ $dateLabel }}</td></tr>
      <tr><td style="color:#5a625e;padding:4px 0;">Lieu</td><td>{{ $venue }}</td></tr>
    </table>
    <p style="text-align:center;margin:24px 0;">
      <img src="{{ $message->embedData($qrPng, 'billet-'.$ticketNumber.'.png', 'image/png') }}" alt="QR code du billet {{ $ticketNumber }}" width="240" height="240">
    </p>
    <p>Présentez ce QR code à l'entrée (il est aussi en pièce jointe et dans l'application). En cas de souci, le numéro <strong>{{ $ticketNumber }}</strong> suffit.</p>
  </div>
</body>
</html>
