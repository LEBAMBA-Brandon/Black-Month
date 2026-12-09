import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/auth_user.dart';

part 'auth_dtos.freezed.dart';
part 'auth_dtos.g.dart';

/// Réponse de `GET /api/v1/me` (schéma Pydantic côté FastAPI).
///
/// Le contrat qui fait foi est `/api/docs` : si le back renomme un champ,
/// on modifie ce DTO puis on relance `build_runner`.
@freezed
abstract class MeDto with _$MeDto {
  const MeDto._();

  const factory MeDto({
    required String id,
    required String firstName,
    required String lastName,
    String? displayName,
    required String emailMasked,
    required String role,
  }) = _MeDto;

  factory MeDto.fromJson(Map<String, Object?> json) => _$MeDtoFromJson(json);

  AuthUser toEntity() => AuthUser(
    id: id,
    firstName: firstName,
    lastName: lastName,
    displayName: displayName,
    emailMasked: emailMasked,
    role: UserRole.fromApi(role),
  );

  static MeDto fromEntity(AuthUser user) => MeDto(
    id: user.id,
    firstName: user.firstName,
    lastName: user.lastName,
    displayName: user.displayName,
    emailMasked: user.emailMasked,
    role: user.role.apiValue,
  );
}

/// Réponse de `POST /auth/login` et `POST /auth/refresh`.
@freezed
abstract class AccessTokenDto with _$AccessTokenDto {
  const factory AccessTokenDto({
    required String accessToken,
    @Default('bearer') String tokenType,
    @Default(900) int expiresIn,
  }) = _AccessTokenDto;

  factory AccessTokenDto.fromJson(Map<String, Object?> json) =>
      _$AccessTokenDtoFromJson(json);
}

/// Corps de `POST /auth/login`.
@freezed
abstract class LoginRequestDto with _$LoginRequestDto {
  const factory LoginRequestDto({
    required String email,
    required String password,
  }) = _LoginRequestDto;

  factory LoginRequestDto.fromJson(Map<String, Object?> json) =>
      _$LoginRequestDtoFromJson(json);
}
