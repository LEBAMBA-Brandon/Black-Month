import 'package:dio/dio.dart';

import '../../../core/network/api_call.dart';
import '../../../core/network/json_reader.dart';

/// Appels HTTP bruts des jeux (contrat : backend/routes/api.php).
/// Renvoie le JSON validé comme objet ; le dépôt le transforme en entités.
class GamesRemoteDataSource {
  const GamesRemoteDataSource(this._dio);

  final Dio _dio;

  Future<JsonReader> _get(String path) async {
    final Response<Object?> r = await _dio.get<Object?>(path);
    return JsonReader(requireJsonObject(r.data));
  }

  Future<JsonReader> _post(String path, [Map<String, Object?>? body]) async {
    final Response<Object?> r = await _dio.post<Object?>(path, data: body);
    return JsonReader(requireJsonObject(r.data));
  }

  Future<JsonReader> games() => _get('/games');

  Future<JsonReader> start(String code) =>
      _post('/games/${Uri.encodeComponent(code)}/sessions');

  Future<void> ready(String sessionId) =>
      _dio.post<Object?>('/game-sessions/$sessionId/ready');

  Future<JsonReader> answer(
    String sessionId,
    String questionId,
    String? choiceId,
  ) => _post('/game-sessions/$sessionId/answers', <String, Object?>{
    'question_id': questionId,
    'choice_id': choiceId,
  });

  Future<JsonReader> finish(String sessionId) =>
      _post('/game-sessions/$sessionId/finish');

  Future<JsonReader> stats() => _get('/me/stats');

  Future<JsonReader> leaderboard() => _get('/leaderboard');
}
