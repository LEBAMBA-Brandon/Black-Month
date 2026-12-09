import 'package:black_month/core/errors/app_failure.dart';
import 'package:black_month/features/auth/data/auth_data_sources.dart';
import 'package:black_month/features/auth/data/auth_dtos.dart';
import 'package:black_month/features/auth/data/registration_dtos.dart';
import 'package:black_month/features/auth/data/registration_remote_data_source.dart';
import 'package:black_month/features/auth/data/registration_repository_impl.dart';
import 'package:black_month/features/auth/domain/registration.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockRegistrationRemote extends Mock
    implements RegistrationRemoteDataSource {}

class MockAuthRemote extends Mock implements AuthRemoteDataSource {}

class MockAuthLocal extends Mock implements AuthLocalDataSource {}

void main() {
  late MockRegistrationRemote remote;
  late MockAuthRemote authRemote;
  late MockAuthLocal authLocal;
  late RegistrationRepositoryImpl repository;

  const MeDto me = MeDto(
    id: 'u-42',
    firstName: 'Awa',
    lastName: 'Mba',
    emailMasked: 'a••••@e•••.com',
    role: 'participant',
  );

  const RegistrationForm form = RegistrationForm(
    firstName: '  Awa ',
    lastName: 'Mba',
    email: ' Awa.Mba@Example.COM ',
    password: 'mot-de-passe-solide',
    phone: '+241 77 12 34 56',
    organization: '   ',
    ageGroup: AgeGroup.adult,
    acceptTerms: true,
    parentalConsent: true,
    turnstileToken: 'jeton',
  );

  setUpAll(() {
    registerFallbackValue(me);
    registerFallbackValue(RegisterRequestDto.fromForm(form, termsVersion: 'v'));
    registerFallbackValue(const VerifyEmailRequestDto(email: 'a', code: 'b'));
  });

  setUp(() {
    remote = MockRegistrationRemote();
    authRemote = MockAuthRemote();
    authLocal = MockAuthLocal();
    repository = RegistrationRepositoryImpl(
      remote: remote,
      authRemote: authRemote,
      authLocal: authLocal,
      termsVersion: '2026-12-09-test',
    );
    when(() => authLocal.saveUser(any())).thenAnswer((_) async {});
  });

  test('register nettoie les saisies avant envoi', () async {
    when(() => remote.register(any()))
        .thenAnswer((_) async => const CodeSentDto(resendAvailableIn: 60));

    final CodeSent sent = await repository.register(form);

    final RegisterRequestDto request =
        verify(() => remote.register(captureAny())).captured.single
            as RegisterRequestDto;
    expect(request.firstName, 'Awa');
    expect(request.email, 'awa.mba@example.com');
    expect(request.phone, '+24177123456');
    expect(request.organization, isNull, reason: 'champ vide => null');
    expect(request.ageGroup, 'adult');
    expect(request.termsVersion, '2026-12-09-test');
    expect(
      request.parentalConsent,
      isFalse,
      reason: 'l\'accord parental ne concerne que les moins de 18 ans',
    );
    expect(sent.resendAvailableIn, const Duration(seconds: 60));
  });

  test('verified : charge et met en cache le profil', () async {
    when(() => remote.verifyEmail(any())).thenAnswer(
      (_) async =>
          const VerifyEmailResponseDto(status: 'verified', accessToken: 'jwt'),
    );
    when(() => authRemote.fetchMe()).thenAnswer((_) async => me);

    final VerificationOutcome outcome = await repository.verifyEmail(
      email: 'Awa.Mba@example.com',
      code: ' 482913 ',
    );

    expect(outcome, isA<VerifiedOutcome>());
    expect((outcome as VerifiedOutcome).user.firstName, 'Awa');
    verify(() => authLocal.saveUser(me)).called(1);
    final VerifyEmailRequestDto sent =
        verify(() => remote.verifyEmail(captureAny())).captured.single
            as VerifyEmailRequestDto;
    expect(sent.email, 'awa.mba@example.com');
    expect(sent.code, '482913');
    expect(sent.joinWaitlist, isFalse);
  });

  test('waitlisted : renvoie la position, sans ouvrir de session', () async {
    when(() => remote.verifyEmail(any())).thenAnswer(
      (_) async => const VerifyEmailResponseDto(
        status: 'waitlisted',
        waitlistPosition: 7,
      ),
    );

    final VerificationOutcome outcome = await repository.verifyEmail(
      email: 'a@b.cd',
      code: '123456',
      joinWaitlist: true,
    );

    expect((outcome as WaitlistedOutcome).position, 7);
    verifyNever(() => authRemote.fetchMe());
  });

  test('SEATS_FULL remonte tel quel pour proposer la liste d\'attente', () {
    when(
      () => remote.verifyEmail(any()),
    ).thenThrow(const ConflictFailure(code: 'SEATS_FULL', message: 'Complet'));

    expect(
      repository.verifyEmail(email: 'a@b.cd', code: '123456'),
      throwsA(
        isA<ConflictFailure>().having(
          (ConflictFailure f) => f.isSeatsFull,
          'isSeatsFull',
          isTrue,
        ),
      ),
    );
  });

  test('statut inconnu : erreur propre, pas de plantage', () {
    when(
      () => remote.verifyEmail(any()),
    ).thenAnswer((_) async => const VerifyEmailResponseDto(status: 'bizarre'));

    expect(
      repository.verifyEmail(email: 'a@b.cd', code: '123456'),
      throwsA(isA<UnknownFailure>()),
    );
  });
}
