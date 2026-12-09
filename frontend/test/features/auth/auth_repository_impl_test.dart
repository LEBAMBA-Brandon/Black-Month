import 'package:black_month/core/errors/app_failure.dart';
import 'package:black_month/features/auth/data/auth_data_sources.dart';
import 'package:black_month/features/auth/data/auth_dtos.dart';
import 'package:black_month/features/auth/data/auth_repository_impl.dart';
import 'package:black_month/features/auth/domain/auth_user.dart';
import 'package:test/test.dart';
import 'package:mocktail/mocktail.dart';

class MockRemote extends Mock implements AuthRemoteDataSource {}

class MockLocal extends Mock implements AuthLocalDataSource {}

void main() {
  late MockRemote remote;
  late MockLocal local;
  late AuthRepositoryImpl repository;

  const MeDto me = MeDto(
    id: 'u-1',
    firstName: 'Brandon',
    lastName: 'Lebamba',
    emailMasked: 'b••••@g•••.com',
    role: 'participant',
  );

  setUpAll(() {
    registerFallbackValue(me);
    registerFallbackValue(const LoginRequestDto(email: 'x@y.z', password: 'x'));
  });

  setUp(() {
    remote = MockRemote();
    local = MockLocal();
    repository = AuthRepositoryImpl(remote: remote, local: local);
    when(() => local.saveUser(any())).thenAnswer((_) async {});
    when(() => local.clear()).thenAnswer((_) async {});
  });

  group('restoreSession', () {
    test(
      'session valide : rafraîchit, charge le profil et le met en cache',
      () async {
        when(() => remote.refreshToken()).thenAnswer((_) async {});
        when(() => remote.fetchMe()).thenAnswer((_) async => me);

        final AuthUser? user = await repository.restoreSession();

        expect(user?.firstName, 'Brandon');
        expect(user?.role, UserRole.participant);
        verify(() => local.saveUser(me)).called(1);
      },
    );

    test('session expirée : efface le cache et renvoie null', () async {
      when(() => remote.refreshToken())
          .thenThrow(const UnauthenticatedFailure());

      expect(await repository.restoreSession(), isNull);
      verify(() => local.clear()).called(1);
    });

    test('hors ligne : garde le dernier profil connu', () async {
      when(() => remote.refreshToken()).thenThrow(const NetworkFailure());
      when(() => local.readUser()).thenAnswer((_) async => me);

      final AuthUser? user = await repository.restoreSession();

      expect(user?.id, 'u-1');
      verifyNever(() => local.clear());
    });

    test('compte refusé (403) : l\'erreur remonte, sans planter', () async {
      when(() => remote.refreshToken()).thenThrow(const ForbiddenFailure());

      expect(repository.restoreSession(), throwsA(isA<ForbiddenFailure>()));
    });
  });

  test('login normalise l\'email avant envoi', () async {
    when(() => remote.login(any())).thenAnswer((_) async {});
    when(() => remote.fetchMe()).thenAnswer((_) async => me);

    await repository.login(
      email: '  Brandon@Gmail.COM ',
      password: 'secret-1234',
    );

    final LoginRequestDto sent =
        verify(() => remote.login(captureAny())).captured.single
            as LoginRequestDto;
    expect(sent.email, 'brandon@gmail.com');
  });

  test(
    'logout ferme la session locale même si le serveur est injoignable',
    () async {
      when(() => remote.logout()).thenThrow(const NetworkFailure());

      await repository.logout();

      verify(() => local.clear()).called(1);
    },
  );
}
