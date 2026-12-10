# Contrat d'API : inscription (lot « Inscription »)

Contrat implémenté par le back Laravel (`backend/`). Le cahier des charges (sections
4.1, 5.1, 8, 10) fixe les règles ; ce document précise les corps JSON que le
front envoie et attend. **Une fois validé, il doit être reporté dans
les tests de `backend/tests/Feature/Auth`, qui font foi.**

Toutes les routes sont sous `/api/v1`, en JSON `snake_case`. Les erreurs ont
la forme unique de la section 8.1 :
`{ "error": { "code", "message", "fields" } }`.

## 1. `POST /auth/register`

Crée un compte `pending` et met un code à 6 chiffres en file d'envoi.
**Aucune place n'est attribuée ici** (F-04).

Requête :

```json
{
  "first_name": "Awa",
  "last_name": "Mba",
  "email": "awa.mba@example.com",
  "password": "au-moins-10-caracteres",
  "phone": "+24177123456",
  "organization": "Université Omar Bongo",
  "age_group": "adult",
  "accept_terms": true,
  "parental_consent": false,
  "terms_version": "2026-12-09-brouillon",
  "turnstile_token": "<jeton Cloudflare Turnstile>"
}
```

- `phone`, `organization` : facultatifs (`null` ou absents).
- `age_group` : `under_18` ou `adult`.
- `parental_consent` : obligatoirement `true` si `age_group = under_18`
  (déclaration d'accord d'un parent ou tuteur, section 12.1, point 9).
- `email` : le front l'envoie déjà en minuscules et sans espaces ; le back
  normalise quand même avant de calculer `email_hash`.

Réponses :

| HTTP | Corps | Cas |
|---|---|---|
| 202 | `{ "message": "Si ce compte existe, un email a été envoyé.", "resend_available_in": 60 }` | **Toujours la même réponse**, que l'email soit nouveau ou déjà inscrit (F-09) |
| 422 | `VALIDATION_ERROR` + `fields` (`email`, `password`, `first_name`...) | Champs invalides, mot de passe trop court ou trop courant |
| 400 | `TURNSTILE_FAILED` | Jeton Turnstile absent ou refusé |
| 403 | `REGISTRATION_CLOSED` | Inscriptions fermées par l'admin (F-46) |
| 429 | `RATE_LIMITED` + en-tête `Retry-After` | Plus de 5 inscriptions par IP et par heure |

## 2. `POST /auth/verify-email`

Vérifie le code. S'il est bon, **attribue la place dans la même transaction**
(`SELECT ... FOR UPDATE SKIP LOCKED`, section 5.1), émet le billet, met
l'email du billet en file, puis ouvre la session.

Requête :

```json
{ "email": "awa.mba@example.com", "code": "482913", "join_waitlist": false }
```

Réponses :

| HTTP | Corps | Cas |
|---|---|---|
| 200 | `{ "status": "verified", "access_token": "...", "token_type": "bearer", "expires_in": 900 }` + cookie de rafraîchissement `HttpOnly` | Place attribuée, session ouverte |
| 200 | `{ "status": "waitlisted", "waitlist_position": 12 }` (sans jeton) | Complet ET `join_waitlist = true` : compte passé en liste d'attente |
| 409 | `SEATS_FULL` | Complet et `join_waitlist = false`. **Le code n'est pas consommé** : le front propose la liste d'attente et renvoie le même code avec `join_waitlist = true` |
| 422 | `VALIDATION_ERROR`, `fields.code` = « Code incorrect. Il vous reste 3 essais. » | Mauvais code |
| 410 | `OTP_EXPIRED` | Code de plus de 10 minutes |
| 429 | `RATE_LIMITED` + `Retry-After` | 5 essais ratés : blocage de 15 minutes |
| 404 | `NOT_FOUND` | Aucun compte en attente pour cet email (compte purgé après 24 h) |

Après un `200 verified`, le front appelle `GET /me` pour charger le profil.

## 3. `POST /auth/resend-code`

```json
{ "email": "awa.mba@example.com" }
```

| HTTP | Corps | Cas |
|---|---|---|
| 202 | `{ "message": "Si ce compte existe, un nouveau code a été envoyé.", "resend_available_in": 60 }` | Toujours la même réponse (F-09) |
| 429 | `RATE_LIMITED` + `Retry-After` | Moins de 60 s depuis le dernier envoi, ou plus de 5 envois par heure |

## 4. `GET /event/status` (déjà utilisé)

Le formulaire s'appuie sur `seats_remaining` (compteur F-05, relu toutes les
20 s) et `registration_open`. À `seats_remaining = 0`, le front affiche
« Inscriptions complètes » avec la liste d'attente (F-06, F-07).

## Ce que le front ne fait jamais

- Il ne décide pas si une place est libre : seul `verify-email` fait foi.
- Il ne stocke ni le mot de passe ni le code : ils ne vivent que dans le
  formulaire en mémoire.
- Il ne met jamais l'email dans une URL.
