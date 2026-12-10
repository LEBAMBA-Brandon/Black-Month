import 'package:black_month/core/errors/app_failure.dart';
import 'package:black_month/features/auth/data/auth_repository_impl.dart';
import 'package:black_month/features/auth/data/registration_repository_impl.dart';
import 'package:black_month/features/auth/domain/auth_repository.dart';
import 'package:black_month/features/auth/domain/auth_user.dart';
import 'package:black_month/features/auth/domain/registration.dart';
import 'package:black_month/features/auth/presentation/auth_controller.dart';
import 'package:black_month/features/auth/presentation/registration_controller.dart';
import 'package:black_month/core/network/network_providers.dart';
import 'package:black_month/core/network/access_token_store.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test/test.dart';

class MockRegistrationRepository extends Mock
    implements RegistrationRepository {}

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockRegistrationRepository repository;
  late MockAuthRepository authRepository;
  late ProviderContainer container;
  DateTime now = DateTime.utc(2027, 1, 10, 9);

  const RegistrationForm form = RegistrationForm(
    firstName: 'Awa',
    lastName: 'Mba',
    email: 'Awa@Example.com',
    password: 'mot-de-passe-solide',
    ageGroup: AgeGroup.adult,
    acceptTerms: true,
    turnstileToken: 'jeton',
  );

  const AuthUser user = AuthUser(
    id: 'u-1',
    firstName: 'Awa',
    lastName: 'Mba',
    emailMasked: 'a••••@e•••.com',
    role: UserRole.participant,
  );

  RegistrationController controller() =>
      container.read(registrationControllerProvider.notifier);
  RegistrationState state() => container.read(registrationControllerProvider);

  setUpAll(() => registerFallbackValue(form));

  setUp(() async {
    repository = MockRegistrationRepository();
    authRepository = MockAuthRepository();
    now = DateTime.utc(2027, 1, 10, 9);
    when(() => authRepository.restoreSession()).thenAnswer((_) async => null);
    container = ProviderContainer(
      overrides: [
        registrationRepositoryProvider.overrideWithValue(repository),
        authRepositoryProvider.overrideWithValue(authRepository),
        sessionEventsProvider.overrideWithValue(SessionEvents()),
        registrationClockProvider.overrideWithValue(() => now),
      ],
    );
    // Garde les providers auto-libérés en vie pendant le test.
    container.listen(registrationControllerProvider, (_, _) {});
    await container.read(authControllerProvider.future);
  });

  tearDown(() => container.dispose());

  test(
    'formulaire envoyé : passe à la saisie du code, renvoi dans 60 s',
    () async {
      when(() => repository.register(any())).thenAnswer(
        (_) async => const CodeSent(
          message: 'Si ce compte existe, un email a été envoyé.',
          resendAvailableIn: Duration(seconds: 60),
        ),
      );

      await controller().submitForm(form);

      final RegistrationStep step = state().step;
      expect(step, isA<CodeStep>());
      expect((step as CodeStep).email, 'awa@example.com');
      expect(step.resendAvailableAt, now.add(const Duration(seconds: 60)));
    },
  );

  test(
    'échec du formulaire : erreur affichée et nouveau défi Turnstile',
    () async {
      when(() => repository.register(any())).thenThrow(
        const ValidationFailure(
          message: 'Champs invalides',
          fields: <String, String>{'password': 'Mot de passe trop courant'},
        ),
      );

      await controller().submitForm(form);

      expect(state().step, isA<FormStep>());
      expect(
        (state().failure! as ValidationFailure).fieldError('password'),
        'Mot de passe trop courant',
      );
      expect(state().turnstileResetCount, 1);
      expect(state().isSubmitting, isFalse);
    },
  );

  test('bon code : place attribuée, session ouverte', () async {
    controller().enterExistingCode('awa@example.com');
    when(
      () => repository.verifyEmail(
        email: 'awa@example.com',
        code: '482913',
        joinWaitlist: false,
      ),
    ).thenAnswer((_) async => const VerifiedOutcome(user));

    await controller().verifyCode('482913');

    expect(state().step, isA<CompletedStep>());
    expect(container.read(authControllerProvider).value, user);
  });

  test(
    'complet : propose la liste d\'attente, puis l\'accepte avec le même code',
    () async {
      controller().enterExistingCode('awa@example.com');
      when(
        () => repository.verifyEmail(
          email: 'awa@example.com',
          code: '482913',
          joinWaitlist: false,
        ),
      ).thenThrow(
        const ConflictFailure(code: 'SEATS_FULL', message: 'Complet'),
      );
      when(
        () => repository.verifyEmail(
          email: 'awa@example.com',
          code: '482913',
          joinWaitlist: true,
        ),
      ).thenAnswer((_) async => const WaitlistedOutcome(position: 3));

      await controller().verifyCode('482913');
      expect(state().step, isA<SeatsFullStep>());

      await controller().joinWaitlist();
      expect((state().step as WaitlistedStep).position, 3);
      expect(container.read(authControllerProvider).value, isNull);
    },
  );

  test(
    'mauvais code : reste sur la saisie avec le message du serveur',
    () async {
      controller().enterExistingCode('awa@example.com');
      when(
        () => repository.verifyEmail(
          email: any(named: 'email'),
          code: any(named: 'code'),
          joinWaitlist: any(named: 'joinWaitlist'),
        ),
      ).thenThrow(
        const ValidationFailure(
          message: 'Code incorrect',
          fields: <String, String>{
            'code': 'Code incorrect. Il vous reste 3 essais.',
          },
        ),
      );

      await controller().verifyCode('000000');

      expect(state().step, isA<CodeStep>());
      expect(
        (state().failure! as ValidationFailure).fieldError('code'),
        contains('3 essais'),
      );
    },
  );

  test('renvoi du code bloqué avant 60 s, autorisé après', () async {
    when(() => repository.register(any())).thenAnswer(
      (_) async => const CodeSent(
        message: 'ok',
        resendAvailableIn: Duration(seconds: 60),
      ),
    );
    when(() => repository.resendCode(email: 'awa@example.com')).thenAnswer(
      (_) async => const CodeSent(
        message: 'A new code has been sent.',
        resendAvailableIn: Duration(seconds: 60),
      ),
    );
    await controller().submitForm(form);

    now = now.add(const Duration(seconds: 30));
    await controller().resendCode();
    verifyNever(() => repository.resendCode(email: any(named: 'email')));

    now = now.add(const Duration(seconds: 31));
    await controller().resendCode();
    verify(() => repository.resendCode(email: 'awa@example.com')).called(1);
    expect((state().step as CodeStep).info, 'A new code has been sent.');
  });

  test(
    '429 au renvoi : le délai du serveur (Retry-After) est respecté',
    () async {
      controller().enterExistingCode('awa@example.com');
      when(
        () => repository.resendCode(email: 'awa@example.com'),
      ).thenThrow(const RateLimitedFailure(retryAfter: Duration(seconds: 45)));

      await controller().resendCode();

      expect(
        (state().step as CodeStep).resendAvailableAt,
        now.add(const Duration(seconds: 45)),
      );
      expect(state().failure, isA<RateLimitedFailure>());
    },
  );
}
