import 'package:freezed_annotation/freezed_annotation.dart';

import 'auth_user.dart';

part 'registration.freezed.dart';

/// Tranche d'âge demandée à l'inscription (F-01).
enum AgeGroup {
  under18,
  adult;

  String get apiValue => switch (this) {
    AgeGroup.under18 => 'under_18',
    AgeGroup.adult => 'adult',
  };

  String get label => switch (this) {
    AgeGroup.under18 => 'Moins de 18 ans',
    AgeGroup.adult => '18 ans et plus',
  };
}

/// Données saisies dans le formulaire d'inscription. Le mot de passe ne vit
/// qu'en mémoire, le temps de l'envoi : il n'est jamais stocké sur l'appareil.
@freezed
abstract class RegistrationForm with _$RegistrationForm {
  const factory RegistrationForm({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? phone,
    String? organization,
    required AgeGroup ageGroup,
    required bool acceptTerms,
    @Default(false) bool parentalConsent,
    required String turnstileToken,
  }) = _RegistrationForm;
}

/// Accusé de réception de `POST /auth/register` et `POST /auth/resend-code`.
/// Le message est volontairement neutre (F-09).
@freezed
abstract class CodeSent with _$CodeSent {
  const factory CodeSent({
    required String message,

    /// Délai avant de pouvoir redemander un code (60 s, F-03).
    required Duration resendAvailableIn,
  }) = _CodeSent;
}

/// Issue d'une vérification de code réussie.
sealed class VerificationOutcome {
  const VerificationOutcome();
}

/// Place attribuée, billet émis, session ouverte.
final class VerifiedOutcome extends VerificationOutcome {
  const VerifiedOutcome(this.user);
  final AuthUser user;
}

/// Complet : la personne est inscrite sur la liste d'attente (F-07).
final class WaitlistedOutcome extends VerificationOutcome {
  const WaitlistedOutcome({this.position});
  final int? position;
}

/// Inscription en deux temps : formulaire puis code reçu par email.
///
/// Toutes les méthodes lèvent uniquement des `AppFailure`. Un
/// `ConflictFailure` `SEATS_FULL` à la vérification signifie « complet, la
/// liste d'attente est possible » : le code reste valable.
abstract interface class RegistrationRepository {
  Future<CodeSent> register(RegistrationForm form);

  Future<VerificationOutcome> verifyEmail({
    required String email,
    required String code,
    bool joinWaitlist = false,
  });

  Future<CodeSent> resendCode({required String email});
}
