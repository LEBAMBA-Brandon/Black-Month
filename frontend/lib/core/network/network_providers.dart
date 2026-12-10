import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../config/app_config.dart';
import '../preferences/preferences_controller.dart';
import 'access_token_store.dart';
import 'http_adapter_stub.dart'
    if (dart.library.js_interop) 'http_adapter_web.dart';
import 'interceptors.dart';
import 'token_refresher.dart';

part 'network_providers.g.dart';

// Note pédagogique : `keepAlive: true` = un singleton pour toute l'appli,
// comme `Get.put(..., permanent: true)` en GetX ou un `singleton` dans le
// conteneur de Laravel. Sans keepAlive, Riverpod libère le provider dès que
// plus personne ne l'écoute.

@Riverpod(keepAlive: true)
AccessTokenStore accessTokenStore(Ref ref) => AccessTokenStore();

@Riverpod(keepAlive: true)
SessionEvents sessionEvents(Ref ref) {
  final SessionEvents events = SessionEvents();
  ref.onDispose(events.dispose);
  return events;
}

BaseOptions _baseOptions() => BaseOptions(
  baseUrl: AppConfig.apiBaseUrl,
  connectTimeout: AppConfig.connectTimeout,
  receiveTimeout: AppConfig.receiveTimeout,
  contentType: Headers.jsonContentType,
  responseType: ResponseType.json,
  headers: <String, String>{'Accept': 'application/json'},
);

/// Langue courante, lue à chaque requête (pas de reconstruction du client).
String _languageOf(Ref ref) =>
    ref.read(preferencesControllerProvider).language.name;

@Riverpod(keepAlive: true)
TokenRefresher tokenRefresher(Ref ref) {
  final Dio bare = Dio(_baseOptions());
  configureHttpAdapter(bare);
  bare.interceptors.add(LanguageInterceptor(() => _languageOf(ref)));
  ref.onDispose(bare.close);
  return TokenRefresher(
    bareDio: bare,
    tokenStore: ref.watch(accessTokenStoreProvider),
  );
}

/// Client HTTP unique de l'appli : base URL, délais, jeton, erreurs.
@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final Dio dio = Dio(_baseOptions());
  configureHttpAdapter(dio);
  dio.interceptors.addAll(<Interceptor>[
    LanguageInterceptor(() => _languageOf(ref)),
    AuthInterceptor(
      dio: dio,
      tokenStore: ref.watch(accessTokenStoreProvider),
      refresher: ref.watch(tokenRefresherProvider),
      sessionEvents: ref.watch(sessionEventsProvider),
    ),
    // En dernier : toute erreur qui sort est déjà une AppFailure.
    ErrorMappingInterceptor(),
  ]);
  ref.onDispose(dio.close);
  return dio;
}
