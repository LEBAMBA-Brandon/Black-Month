/// Toutes les erreurs que l'interface peut rencontrer, alignées sur le
/// format d'erreur unique de l'API (cahier des charges, section 8.1) :
///
/// ```json
/// { "error": { "code": "SEATS_FULL", "message": "...", "fields": {} } }
/// ```
///
/// Une `sealed class` permet un `switch` exhaustif : si on ajoute un cas, le
/// compilateur signale chaque écran qui ne le gère pas encore.
///
/// Note pédagogique : avec GetX on aurait souvent un `RxString error` dans le
/// controller. Ici l'erreur voyage dans `AsyncValue.error` (Riverpod) et l'UI
/// fait `switch (failure)` : un seul endroit pour traduire les erreurs.
sealed class AppFailure implements Exception {
  const AppFailure();

  const factory AppFailure.network() = NetworkFailure;
  const factory AppFailure.unauthenticated() = UnauthenticatedFailure;
  const factory AppFailure.unknown() = UnknownFailure;

  /// Message de repli (journaux, tests). L'interface passe par
  /// `AppStrings.failure`, qui suit la langue choisie.
  String get message;

  /// Code d'erreur de l'API (`SEATS_FULL`, `GAMES_NOT_OPEN`...), ou code local.
  String get code;

  /// Vrai si une action « compatible hors ligne » peut être remise en file
  /// et réessayée plus tard (réseau coupé, panne serveur).
  bool get isRetryable => false;

  /// Message envoyé par le serveur (déjà dans la langue demandée par
  /// l'en-tête Accept-Language), ou `null` : l'interface affiche alors son
  /// propre texte traduit (`AppStrings.failure`).
  String? get serverMessage => null;

  @override
  String toString() => 'AppFailure($code): $message';
}

/// 400 : requête mal formée.
final class BadRequestFailure extends AppFailure {
  const BadRequestFailure([this._message]);
  final String? _message;

  @override
  String? get serverMessage => _message;

  @override
  String get code => 'BAD_REQUEST';
  @override
  String get message =>
      _message ?? 'La demande n\'a pas pu être traitée. Réessayez.';
}

/// 401 : jeton absent ou expiré, après échec du rafraîchissement automatique.
final class UnauthenticatedFailure extends AppFailure {
  const UnauthenticatedFailure();

  @override
  String get code => 'UNAUTHENTICATED';
  @override
  String get message => 'Votre session a expiré. Reconnectez-vous.';
}

/// 403 : rôle insuffisant.
final class ForbiddenFailure extends AppFailure {
  const ForbiddenFailure([this._message]);
  final String? _message;

  @override
  String? get serverMessage => _message;

  @override
  String get code => 'FORBIDDEN';
  @override
  String get message => _message ?? 'Vous n\'avez pas accès à cette page.';
}

/// 403 `GAMES_NOT_OPEN` : hors de la fenêtre d'ouverture (section 5.3).
final class GamesNotOpenFailure extends AppFailure {
  const GamesNotOpenFailure([this._message]);
  final String? _message;

  @override
  String? get serverMessage => _message;

  @override
  String get code => 'GAMES_NOT_OPEN';
  @override
  String get message => _message ?? 'Les jeux ne sont pas ouverts.';
}

/// 404 : ressource inconnue.
final class NotFoundFailure extends AppFailure {
  const NotFoundFailure([this._message]);
  final String? _message;

  @override
  String? get serverMessage => _message;

  @override
  String get code => 'NOT_FOUND';
  @override
  String get message => _message ?? 'Élément introuvable.';
}

/// 409 : conflit métier (`SEATS_FULL`, `ALREADY_ANSWERED`, `ALREADY_COLLECTED`).
/// Jamais réessayé automatiquement.
final class ConflictFailure extends AppFailure {
  const ConflictFailure({required this.code, required this.message});

  @override
  final String code;
  @override
  final String message;

  @override
  String? get serverMessage => message;

  bool get isSeatsFull => code == 'SEATS_FULL';
}

/// 410 `OTP_EXPIRED` : le code email a expiré.
final class OtpExpiredFailure extends AppFailure {
  const OtpExpiredFailure([this._message]);
  final String? _message;

  @override
  String? get serverMessage => _message;

  @override
  String get code => 'OTP_EXPIRED';
  @override
  String get message => _message ?? 'Ce code a expiré. Demandez-en un nouveau.';
}

/// 422 : champs invalides, un message par champ (clé `snake_case` de l'API).
final class ValidationFailure extends AppFailure {
  const ValidationFailure({
    required this.message,
    this.fields = const <String, String>{},
  });

  @override
  final String message;

  /// Message d'erreur par champ, à afficher sous chaque `TextFormField`.
  final Map<String, String> fields;

  @override
  String? get serverMessage => message;

  @override
  String get code => 'VALIDATION_ERROR';

  /// Message d'un champ, ou `null` s'il est valide.
  String? fieldError(String field) => fields[field];
}

/// 429 : trop de requêtes. `retryAfter` vient de l'en-tête `Retry-After`.
final class RateLimitedFailure extends AppFailure {
  const RateLimitedFailure({this.retryAfter});

  final Duration? retryAfter;

  @override
  String get code => 'RATE_LIMITED';
  @override
  String get message {
    final int? seconds = retryAfter?.inSeconds;
    if (seconds == null || seconds <= 0) {
      return 'Trop de tentatives. Patientez un instant avant de réessayer.';
    }
    return 'Trop de tentatives. Réessayez dans $seconds secondes.';
  }
}

/// 500 / 503 : panne ou maintenance du serveur.
final class ServerFailure extends AppFailure {
  const ServerFailure({this.isMaintenance = false});

  final bool isMaintenance;

  @override
  String get code => isMaintenance ? 'MAINTENANCE' : 'SERVER_ERROR';
  @override
  String get message => isMaintenance
      ? 'La plateforme est en maintenance. Vos actions de jeu sont gardées et '
            'seront envoyées dès son retour.'
      : 'Le serveur rencontre un souci. Rien n\'est perdu : réessayez dans '
            'un instant.';
  @override
  bool get isRetryable => true;
}

/// Pas de réponse : réseau coupé, délai dépassé.
final class NetworkFailure extends AppFailure {
  const NetworkFailure();

  @override
  String get code => 'NETWORK';
  @override
  String get message =>
      'Pas de connexion. Vos actions de jeu seront envoyées au retour du réseau.';
  @override
  bool get isRetryable => true;
}

/// Toute autre erreur imprévue : on affiche un message rassurant, jamais un
/// crash.
final class UnknownFailure extends AppFailure {
  const UnknownFailure();

  @override
  String get code => 'UNKNOWN';
  @override
  String get message => 'Une erreur inattendue est survenue. Réessayez.';
}
