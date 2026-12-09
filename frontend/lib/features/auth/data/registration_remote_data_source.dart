import 'package:dio/dio.dart';

import '../../../core/network/access_token_store.dart';
import '../../../core/network/api_call.dart';
import 'registration_dtos.dart';

/// Appels HTTP de l'inscription. Ne lève que des `AppFailure`.
class RegistrationRemoteDataSource {
  RegistrationRemoteDataSource({required this._dio, required this._tokenStore});

  final Dio _dio;
  final AccessTokenStore _tokenStore;

  Future<CodeSentDto> register(RegisterRequestDto request) =>
      guardApiCall(() async {
        final Response<Object?> response = await _dio.post<Object?>(
          '/auth/register',
          data: request.toJson(),
        );
        return CodeSentDto.fromJson(_objectOrEmpty(response.data));
      });

  /// Si la réponse contient un jeton d'accès, il est gardé en mémoire : la
  /// session est ouverte (le cookie de rafraîchissement est posé par le
  /// serveur, invisible pour Dart).
  Future<VerifyEmailResponseDto> verifyEmail(VerifyEmailRequestDto request) =>
      guardApiCall(() async {
        final Response<Object?> response = await _dio.post<Object?>(
          '/auth/verify-email',
          data: request.toJson(),
        );
        final VerifyEmailResponseDto dto = VerifyEmailResponseDto.fromJson(
          requireJsonObject(response.data),
        );
        final String? token = dto.accessToken;
        if (token != null && token.isNotEmpty) _tokenStore.save(token);
        return dto;
      });

  Future<CodeSentDto> resendCode(ResendCodeRequestDto request) =>
      guardApiCall(() async {
        final Response<Object?> response = await _dio.post<Object?>(
          '/auth/resend-code',
          data: request.toJson(),
        );
        return CodeSentDto.fromJson(_objectOrEmpty(response.data));
      });

  /// Une réponse 202 sans corps reste valide : on prend les valeurs par défaut.
  Map<String, Object?> _objectOrEmpty(Object? body) =>
      body == null || body == ''
      ? const <String, Object?>{}
      : requireJsonObject(body);
}
