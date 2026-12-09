import 'auth_user.dart';

/// Contrat d'authentification, indépendant de Dio et du stockage.
///
/// Toutes les méthodes lèvent uniquement des `AppFailure`.
abstract interface class AuthRepository {
  /// Rétablit la session au démarrage avec le cookie de rafraîchissement.
  ///
  /// - session valide : renvoie l'utilisateur à jour ;
  /// - session expirée : renvoie `null` ;
  /// - pas de réseau : renvoie le dernier utilisateur connu (mode hors ligne),
  ///   ou `null` s'il n'y en a pas.
  Future<AuthUser?> restoreSession();

  /// Connecte l'utilisateur et renvoie son profil.
  Future<AuthUser> login({required String email, required String password});

  /// Déconnecte côté serveur (révoque le cookie) puis efface les données
  /// locales de session, même si le serveur est injoignable.
  Future<void> logout();
}
