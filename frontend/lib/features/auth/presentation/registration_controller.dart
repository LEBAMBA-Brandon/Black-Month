import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/app_failure.dart';
import '../data/registration_repository_impl.dart';
import '../domain/registration.dart';
import 'auth_controller.dart';

part 'registration_controller.g.dart';

/// Étapes du parcours d'inscription (section 3 du cahier des charges).
sealed class RegistrationStep {
  const RegistrationStep();
}

/// Saisie du formulaire (F-01).
final class FormStep extends RegistrationStep {
  const FormStep();
}

/// Saisie du code à 6 chiffres reçu par email (F-03).
final class CodeStep extends RegistrationStep {
  const CodeStep({
    required this.email,
    required this.resendAvailableAt,
    this.info,
  });

  final String email;

  /// Heure (locale) à partir de laquelle « Renvoyer le code » est actif.
  final DateTime resendAvailableAt;

  /// Message informatif (« Un nouveau code a été envoyé »).
  final String? info;
}

/// Code juste mais plus de place : on propose la liste d'attente (F-06, F-07).
/// Le code reste valable côté serveur, on le garde en mémoire.
final class SeatsFullStep extends RegistrationStep {
  const SeatsFullStep({required this.email, required this.code});

  final String email;
  final String code;
}

/// Inscrit sur la liste d'attente.
final class WaitlistedStep extends RegistrationStep {
  const WaitlistedStep({this.position});

  final int? position;
}

/// Email vérifié, place attribuée, session ouverte : le router emmène vers la
/// salle d'attente.
final class CompletedStep extends RegistrationStep {
  const CompletedStep();
}

class RegistrationState {
  const RegistrationState({
    this.step = const FormStep(),
    this.isSubmitting = false,
    this.failure,
    this.turnstileResetCount = 0,
  });

  final RegistrationStep step;
  final bool isSubmitting;

  /// Dernière erreur, affichée sous le formulaire ou sous le champ concerné.
  final AppFailure? failure;

  /// Incrémenté pour demander un nouveau défi Turnstile (un jeton ne sert
  /// qu'une fois).
  final int turnstileResetCount;

  RegistrationState copyWith({
    RegistrationStep? step,
    bool? isSubmitting,
    AppFailure? failure,
    bool clearFailure = false,
    int? turnstileResetCount,
  }) {
    return RegistrationState(
      step: step ?? this.step,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      failure: clearFailure ? null : (failure ?? this.failure),
      turnstileResetCount: turnstileResetCount ?? this.turnstileResetCount,
    );
  }
}

/// Horloge injectable (tests du délai de renvoi du code).
@riverpod
DateTime Function() registrationClock(Ref ref) => DateTime.now;

/// Logique du parcours d'inscription. L'UI ne fait qu'afficher [state].
///
/// Note pédagogique : en Laravel, ce serait un contrôleur avec plusieurs
/// actions (`store`, `verify`, `resend`). Ici, un `Notifier` regroupe ces
/// actions ET l'état de l'écran ; les widgets n'ont aucune logique métier.
@riverpod
class RegistrationController extends _$RegistrationController {
  @override
  RegistrationState build() => const RegistrationState();

  RegistrationRepository get _repository =>
      ref.read(registrationRepositoryProvider);

  DateTime _now() => ref.read(registrationClockProvider)();

  /// Envoie le formulaire. En cas de succès, passe à la saisie du code.
  Future<void> submitForm(RegistrationForm form) async {
    if (state.isSubmitting) return;
    state = state.copyWith(isSubmitting: true, clearFailure: true);
    try {
      final CodeSent sent = await _repository.register(form);
      if (!ref.mounted) return;
      state = state.copyWith(
        isSubmitting: false,
        step: CodeStep(
          email: form.email.trim().toLowerCase(),
          resendAvailableAt: _now().add(sent.resendAvailableIn),
          info: sent.message,
        ),
      );
    } on AppFailure catch (failure) {
      if (!ref.mounted) return;
      // Le jeton Turnstile a été consommé : il en faut un nouveau.
      state = state.copyWith(
        isSubmitting: false,
        failure: failure,
        turnstileResetCount: state.turnstileResetCount + 1,
      );
    }
  }

  /// Vérifie le code. À `SEATS_FULL`, propose la liste d'attente.
  Future<void> verifyCode(String code) async {
    final RegistrationStep step = state.step;
    if (step is! CodeStep || state.isSubmitting) return;
    await _verify(email: step.email, code: code, joinWaitlist: false);
  }

  /// Accepte la liste d'attente avec le code déjà validé.
  Future<void> joinWaitlist() async {
    final RegistrationStep step = state.step;
    if (step is! SeatsFullStep || state.isSubmitting) return;
    await _verify(email: step.email, code: step.code, joinWaitlist: true);
  }

  Future<void> _verify({
    required String email,
    required String code,
    required bool joinWaitlist,
  }) async {
    state = state.copyWith(isSubmitting: true, clearFailure: true);
    try {
      final VerificationOutcome outcome = await _repository.verifyEmail(
        email: email,
        code: code,
        joinWaitlist: joinWaitlist,
      );
      if (!ref.mounted) return;
      switch (outcome) {
        case VerifiedOutcome(:final user):
          state = state.copyWith(
            isSubmitting: false,
            step: const CompletedStep(),
          );
          // Le router voit la session et emmène vers la salle d'attente.
          ref.read(authControllerProvider.notifier).setUser(user);
        case WaitlistedOutcome(:final position):
          state = state.copyWith(
            isSubmitting: false,
            step: WaitlistedStep(position: position),
          );
      }
    } on ConflictFailure catch (failure) {
      if (!ref.mounted) return;
      state = failure.isSeatsFull
          ? state.copyWith(
              isSubmitting: false,
              step: SeatsFullStep(email: email, code: code),
            )
          : state.copyWith(isSubmitting: false, failure: failure);
    } on AppFailure catch (failure) {
      if (!ref.mounted) return;
      state = state.copyWith(isSubmitting: false, failure: failure);
    }
  }

  /// Redemande un code (au plus une fois par minute, F-03).
  Future<void> resendCode() async {
    final RegistrationStep step = state.step;
    if (step is! CodeStep || state.isSubmitting) return;
    if (_now().isBefore(step.resendAvailableAt)) return;

    state = state.copyWith(isSubmitting: true, clearFailure: true);
    try {
      final CodeSent sent = await _repository.resendCode(email: step.email);
      if (!ref.mounted) return;
      state = state.copyWith(
        isSubmitting: false,
        step: CodeStep(
          email: step.email,
          resendAvailableAt: _now().add(sent.resendAvailableIn),
          // Message du serveur, déjà dans la langue choisie.
          info: sent.message,
        ),
      );
    } on RateLimitedFailure catch (failure) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isSubmitting: false,
        failure: failure,
        step: CodeStep(
          email: step.email,
          resendAvailableAt: _now().add(
            failure.retryAfter ?? const Duration(seconds: 60),
          ),
        ),
      );
    } on AppFailure catch (failure) {
      if (!ref.mounted) return;
      state = state.copyWith(isSubmitting: false, failure: failure);
    }
  }

  /// Retour au formulaire (erreur dans l'email, par exemple).
  void restart() {
    state = RegistrationState(
      turnstileResetCount: state.turnstileResetCount + 1,
    );
  }

  /// L'utilisateur a déjà un code (onglet fermé entre-temps) : on passe
  /// directement à sa saisie.
  void enterExistingCode(String email) {
    state = state.copyWith(
      clearFailure: true,
      step: CodeStep(
        email: email.trim().toLowerCase(),
        resendAvailableAt: _now(),
      ),
    );
  }
}
