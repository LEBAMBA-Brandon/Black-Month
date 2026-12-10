import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_call.dart';
import '../../../core/network/json_reader.dart';
import '../../../core/network/network_providers.dart';
import '../domain/game_models.dart';
import '../domain/games_repository.dart';
import '../../../core/l10n/localized_text.dart';
import '../domain/player_models.dart';
import 'games_remote_data_source.dart';

part 'games_repository_impl.g.dart';

/// Implémentation REST. Chaque appel passe par [guardApiCall] : toute erreur
/// (HTTP, JSON inattendu) devient une `AppFailure` typée.
///
/// Note pédagogique : c'est l'équivalent d'un `Repository` Laravel qui
/// cacherait Eloquent ; ici il cache Dio et le format JSON. Les écrans ne
/// voient que des entités du domaine.
class GamesRepositoryImpl implements GamesRepository {
  const GamesRepositoryImpl(this._remote);

  final GamesRemoteDataSource _remote;

  @override
  Future<List<GameInfo>> fetchGames() => guardApiCall(() async {
    final JsonReader json = await _remote.games();
    return <GameInfo>[
      for (final JsonReader g in json.objects('data')) _game(g),
    ];
  });

  @override
  Future<GameRound> start(String gameCode) => guardApiCall(() async {
    final JsonReader json = await _remote.start(gameCode);
    return GameRound(
      sessionId: json.str('session_id'),
      gameCode: json.str('game'),
      secondsPerQuestion: json.integer('seconds_per_question'),
      questions: <GameQuestion>[
        for (final JsonReader q in json.objects('questions'))
          GameQuestion(
            id: q.str('id'),
            prompt: LocalizedText.fromJson(q.object('prompt')),
            choices: <GameChoice>[
              for (final JsonReader c in q.objects('choices'))
                GameChoice(
                  id: c.str('id'),
                  label: LocalizedText.fromJson(c.object('label')),
                ),
            ],
          ),
      ],
    );
  });

  @override
  Future<void> markReady(String sessionId) =>
      guardApiCall(() => _remote.ready(sessionId));

  @override
  Future<AnswerOutcome> answer({
    required String sessionId,
    required String questionId,
    required String? choiceId,
  }) => guardApiCall(() async {
    final JsonReader json = await _remote.answer(
      sessionId,
      questionId,
      choiceId,
    );
    return AnswerOutcome(
      correct: json.boolean('correct'),
      timedOut: json.boolean('timed_out'),
      correctChoiceId: json.str('correct_choice_id'),
      explanation: LocalizedText.fromJson(json.object('explanation')),
      points: json.integer('points'),
      score: json.integer('score'),
      streak: json.integer('streak'),
      answered: json.integer('answered'),
      total: json.integer('total'),
    );
  });

  @override
  Future<GameResult> finish(String sessionId) => guardApiCall(() async {
    final JsonReader json = await _remote.finish(sessionId);
    return GameResult(
      score: json.integer('score'),
      correct: json.integer('correct'),
      answered: json.integer('answered'),
      total: json.integer('total'),
      bestStreak: json.integer('best_streak'),
      duration: Duration(milliseconds: json.integer('duration_ms')),
      previousBest: json.integer('previous_best'),
      isNewBest: json.boolean('is_new_best'),
      rank: json.integerOrNull('rank'),
    );
  });

  @override
  Future<PlayerStats> fetchStats() => guardApiCall(() async {
    final JsonReader json = await _remote.stats();
    return PlayerStats(
      totalScore: json.integer('total_score'),
      rank: json.integerOrNull('rank'),
      players: json.integer('players'),
      gamesPlayed: json.integer('games_played'),
      playTime: Duration(milliseconds: json.integer('play_time_ms')),
      correct: json.integer('correct'),
      answered: json.integer('answered'),
      accuracy: json.integer('accuracy'),
      bestStreak: json.integer('best_streak'),
      games: <GameStats>[
        for (final JsonReader g in json.objects('games'))
          GameStats(
            code: g.str('code'),
            title: LocalizedText.fromJson(g.object('title')),
            bestScore: g.integer('best_score'),
            averageScore: g.integer('average_score'),
            plays: g.integer('plays'),
            playTime: Duration(milliseconds: g.integer('play_time_ms')),
            correct: g.integer('correct'),
            answered: g.integer('answered'),
            bestStreak: g.integer('best_streak'),
          ),
      ],
      recent: <RecentGame>[
        for (final JsonReader r in json.objects('recent'))
          RecentGame(
            gameCode: r.str('game'),
            score: r.integer('score'),
            correct: r.integer('correct'),
            total: r.integer('total'),
            duration: Duration(milliseconds: r.integer('duration_ms')),
            finishedAt: r.dateTimeOrNull('finished_at'),
          ),
      ],
      ticketNumber: json.strOrNull('ticket_number'),
      memberSince: json.dateTimeOrNull('member_since'),
    );
  });

  @override
  Future<Leaderboard> fetchLeaderboard() => guardApiCall(() async {
    final JsonReader json = await _remote.leaderboard();
    final JsonReader? me = json.objectOrNull('me');
    return Leaderboard(
      entries: <LeaderboardEntry>[
        for (final JsonReader e in json.objects('entries')) _entry(e),
      ],
      me: me == null ? null : _entry(me),
      players: json.integer('players'),
    );
  });

  static GameInfo _game(JsonReader g) => GameInfo(
    code: g.str('code'),
    title: LocalizedText.fromJson(g.object('title')),
    description: LocalizedText.fromJson(g.object('description')),
    secondsPerQuestion: g.integer('seconds_per_question'),
    questionsPerSession: g.integer('questions_per_session'),
    bestScore: g.integer('best_score'),
    plays: g.integer('plays'),
    bestStreak: g.integer('best_streak'),
  );

  static LeaderboardEntry _entry(JsonReader e) => LeaderboardEntry(
    rank: e.integer('rank'),
    name: e.str('name'),
    score: e.integer('score'),
    isMe: e.boolean('is_me'),
  );
}

@Riverpod(keepAlive: true)
GamesRepository gamesRepository(Ref ref) =>
    GamesRepositoryImpl(GamesRemoteDataSource(ref.watch(dioProvider)));
