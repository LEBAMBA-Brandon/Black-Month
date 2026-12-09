import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/network/network_providers.dart';
import '../../../core/storage/local_database.dart';
import '../../legal/domain/legal_documents.dart';
import '../domain/registration.dart';
import 'auth_data_sources.dart';
import 'auth_dtos.dart';
import 'registration_dtos.dart';
import 'registration_remote_data_source.dart';

part 'registration_repository_impl.g.dart';

class RegistrationRepositoryImpl implements RegistrationRepository {
  RegistrationRepositoryImpl({
    required this._remote,
    required this._authRemote,
    required this._authLocal,
    this.termsVersion = LegalDocuments.termsVersion,
  });

  final RegistrationRemoteDataSource _remote;
  final AuthRemoteDataSource _authRemote;
  final AuthLocalDataSource _authLocal;

  /// Version des CGU acceptée, enregistrée côté serveur (section 12.3).
  final String termsVersion;

  @override
  Future<CodeSent> register(RegistrationForm form) async {
    final CodeSentDto dto = await _remote.register(
      RegisterRequestDto.fromForm(form, termsVersion: termsVersion),
    );
    return dto.toEntity();
  }

  @override
  Future<VerificationOutcome> verifyEmail({
    required String email,
    required String code,
    bool joinWaitlist = false,
  }) async {
    final VerifyEmailResponseDto response = await _remote.verifyEmail(
      VerifyEmailRequestDto(
        email: email.trim().toLowerCase(),
        code: code.trim(),
        joinWaitlist: joinWaitlist,
      ),
    );

    switch (response.status) {
      case 'verified':
        if (response.accessToken == null) throw const UnknownFailure();
        // La session est ouverte : on charge le profil comme après un login.
        final MeDto me = await _authRemote.fetchMe();
        await _authLocal.saveUser(me);
        return VerifiedOutcome(me.toEntity());
      case 'waitlisted':
        return WaitlistedOutcome(position: response.waitlistPosition);
      default:
        throw const UnknownFailure();
    }
  }

  @override
  Future<CodeSent> resendCode({required String email}) async {
    final CodeSentDto dto = await _remote.resendCode(
      ResendCodeRequestDto(email: email.trim().toLowerCase()),
    );
    return dto.toEntity();
  }
}

@Riverpod(keepAlive: true)
RegistrationRepository registrationRepository(Ref ref) {
  return RegistrationRepositoryImpl(
    remote: RegistrationRemoteDataSource(
      dio: ref.watch(dioProvider),
      tokenStore: ref.watch(accessTokenStoreProvider),
    ),
    authRemote: AuthRemoteDataSource(
      dio: ref.watch(dioProvider),
      refresher: ref.watch(tokenRefresherProvider),
      tokenStore: ref.watch(accessTokenStoreProvider),
    ),
    authLocal: AuthLocalDataSource(ref.watch(keyValueCacheProvider)),
  );
}
