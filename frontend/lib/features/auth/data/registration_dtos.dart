import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/registration.dart';

part 'registration_dtos.freezed.dart';
part 'registration_dtos.g.dart';

/// Corps de `POST /auth/register` (docs/api/inscription.md).
@freezed
abstract class RegisterRequestDto with _$RegisterRequestDto {
  const factory RegisterRequestDto({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? phone,
    String? organization,
    required String ageGroup,
    required bool acceptTerms,
    required bool parentalConsent,
    required String termsVersion,
    required String turnstileToken,
  }) = _RegisterRequestDto;

  factory RegisterRequestDto.fromJson(Map<String, Object?> json) =>
      _$RegisterRequestDtoFromJson(json);

  /// Nettoie les saisies : espaces superflus, email en minuscules, champs
  /// facultatifs vides envoyés à `null`.
  factory RegisterRequestDto.fromForm(
    RegistrationForm form, {
    required String termsVersion,
  }) {
    String? optional(String? value) {
      final String? trimmed = value?.trim();
      return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
    }

    return RegisterRequestDto(
      firstName: form.firstName.trim(),
      lastName: form.lastName.trim(),
      email: form.email.trim().toLowerCase(),
      password: form.password,
      phone: optional(form.phone)?.replaceAll(RegExp(r'[\s.-]'), ''),
      organization: optional(form.organization),
      ageGroup: form.ageGroup.apiValue,
      acceptTerms: form.acceptTerms,
      parentalConsent:
          form.ageGroup == AgeGroup.under18 && form.parentalConsent,
      termsVersion: termsVersion,
      turnstileToken: form.turnstileToken,
    );
  }
}

/// Réponse 202 de `register` et `resend-code`.
@freezed
abstract class CodeSentDto with _$CodeSentDto {
  const CodeSentDto._();

  const factory CodeSentDto({
    @Default('Si ce compte existe, un email a été envoyé.') String message,
    @Default(60) int resendAvailableIn,
  }) = _CodeSentDto;

  factory CodeSentDto.fromJson(Map<String, Object?> json) =>
      _$CodeSentDtoFromJson(json);

  CodeSent toEntity() => CodeSent(
    message: message,
    resendAvailableIn: Duration(seconds: resendAvailableIn.clamp(0, 3600)),
  );
}

/// Corps de `POST /auth/verify-email`.
@freezed
abstract class VerifyEmailRequestDto with _$VerifyEmailRequestDto {
  const factory VerifyEmailRequestDto({
    required String email,
    required String code,
    @Default(false) bool joinWaitlist,
  }) = _VerifyEmailRequestDto;

  factory VerifyEmailRequestDto.fromJson(Map<String, Object?> json) =>
      _$VerifyEmailRequestDtoFromJson(json);
}

/// Réponse 200 de `verify-email` : `verified` (avec jeton) ou `waitlisted`.
@freezed
abstract class VerifyEmailResponseDto with _$VerifyEmailResponseDto {
  const factory VerifyEmailResponseDto({
    required String status,
    String? accessToken,
    int? waitlistPosition,
  }) = _VerifyEmailResponseDto;

  factory VerifyEmailResponseDto.fromJson(Map<String, Object?> json) =>
      _$VerifyEmailResponseDtoFromJson(json);
}

/// Corps de `POST /auth/resend-code`.
@freezed
abstract class ResendCodeRequestDto with _$ResendCodeRequestDto {
  const factory ResendCodeRequestDto({required String email}) =
      _ResendCodeRequestDto;

  factory ResendCodeRequestDto.fromJson(Map<String, Object?> json) =>
      _$ResendCodeRequestDtoFromJson(json);
}
