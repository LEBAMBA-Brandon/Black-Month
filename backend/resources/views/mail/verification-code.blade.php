<!DOCTYPE html>
<html lang="fr">
<body style="margin:0;padding:24px;background:#f4f6f5;font-family:Arial,Helvetica,sans-serif;color:#1b1f1d;">
  <div style="max-width:480px;margin:0 auto;background:#ffffff;border-radius:12px;padding:32px;">
    <h1 style="margin:0 0 16px;font-size:20px;color:#007a4a;">Black Month Science</h1>
    <p>Bonjour {{ $firstName }},</p>
    <p>Voici votre code pour terminer votre inscription :</p>
    <p style="font-size:32px;letter-spacing:8px;font-weight:bold;text-align:center;margin:24px 0;color:#1b1f1d;">{{ $code }}</p>
    <p>Il est valable {{ $validMinutes }} minutes. Ne le communiquez à personne.</p>
    <p style="color:#5a625e;font-size:13px;">Vous n'avez pas demandé ce code ? Ignorez simplement cet email : sans le code, aucun compte n'est créé.</p>
  </div>
</body>
</html>
