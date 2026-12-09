import 'package:dio/browser.dart';
import 'package:dio/dio.dart';

/// Sur le web, `withCredentials` laisse le navigateur envoyer le cookie
/// `HttpOnly` de rafraîchissement, même quand l'API de développement tourne
/// sur un autre port. En production (même domaine) il est envoyé de toute façon.
void configureHttpAdapter(Dio dio) {
  dio.httpClientAdapter = BrowserHttpClientAdapter(withCredentials: true);
}
