import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_user.freezed.dart';

/// Les cinq rôles de la section 2 (le « visiteur » est simplement non connecté).
enum UserRole {
  participant,
  scanner,
  editor,
  superAdmin;

  /// Valeur de l'API (`super_admin`) vers l'enum. Inconnu => participant,
  /// le rôle le moins privilégié (le serveur reste seul juge des droits).
  static UserRole fromApi(String value) => switch (value) {
    'scanner' => UserRole.scanner,
    'editor' => UserRole.editor,
    'super_admin' => UserRole.superAdmin,
    _ => UserRole.participant,
  };

  String get apiValue => switch (this) {
    UserRole.participant => 'participant',
    UserRole.scanner => 'scanner',
    UserRole.editor => 'editor',
    UserRole.superAdmin => 'super_admin',
  };

  bool get isStaff => this != UserRole.participant;

  String get label => switch (this) {
    UserRole.participant => 'Participant',
    UserRole.scanner => 'Scanner',
    UserRole.editor => 'Éditeur',
    UserRole.superAdmin => 'Super-admin',
  };
}

/// Utilisateur connecté, tel que l'interface a besoin de le connaître.
///
/// Entité immuable du domaine : aucune annotation JSON ici, le format de
/// l'API reste dans la couche `data/` (DTO).
@freezed
abstract class AuthUser with _$AuthUser {
  const AuthUser._();

  const factory AuthUser({
    required String id,
    required String firstName,
    required String lastName,
    String? displayName,

    /// Toujours masqué (`b••••@g•••.com`) : l'API n'envoie jamais l'email
    /// complet (F-38).
    required String emailMasked,
    required UserRole role,
  }) = _AuthUser;

  /// Nom affiché : pseudo s'il existe, sinon « Prénom N. » (F-29).
  String get publicName {
    final String? pseudo = displayName?.trim();
    if (pseudo != null && pseudo.isNotEmpty) return pseudo;
    final String initial = lastName.isEmpty ? '' : ' ${lastName[0]}.';
    return '$firstName$initial';
  }
}
